#include "templates/tangible/SharedWeaponObjectTemplate.h"
/*
 * DroidDeedImplementation.cpp
 *
 *  Created on: October 23, 2013
 *      Author: Klivian
 */

#include "server/zone/objects/tangible/deed/droid/DroidDeed.h"
#include "server/zone/ZoneServer.h"
#include "server/zone/packets/object/ObjectMenuResponse.h"
#include "server/zone/objects/manufactureschematic/ManufactureSchematic.h"
#include "server/zone/managers/creature/CreatureTemplateManager.h"
#include "server/zone/managers/creature/CreatureManager.h"
#include "server/zone/managers/creature/PetManager.h"
#include "server/zone/managers/stringid/StringIdManager.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/objects/creature/ai/CreatureTemplate.h"
#include "templates/tangible/DroidDeedTemplate.h"
#include "server/zone/objects/intangible/PetControlDevice.h"
#include "server/zone/objects/creature/ai/DroidObject.h"
#include "templates/customization/CustomizationIdManager.h"
#include "server/zone/objects/scene/variables/CustomizationVariables.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/IngredientSlot.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/ComponentSlot.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/CombatDroidHam.h"
#include "server/zone/objects/tangible/components/droid/BaseDroidModuleComponent.h"
#include "server/zone/objects/tangible/component/droid/DroidComponent.h"
#include "server/zone/managers/crafting/labratories/DroidMechanics.h"
#include <cmath>
#include <memory>
#include "server/zone/objects/tangible/weapon/WeaponObject.h"
#include "server/zone/objects/tangible/wearables/ArmorObject.h"

namespace {

int getHk47CraftedHam(float quality, DroidComponent* armourModule) {
	const float rating = armourModule != nullptr && armourModule->hasKey("armor_module")
			? armourModule->getAttributeValue("armor_module") : 0.f;
	const int armourLevel = !std::isfinite(rating) || rating <= 0.f ? 0
			: rating >= ghosts::combat_droid::hk47MaxArmourLevel ? ghosts::combat_droid::hk47MaxArmourLevel
			: static_cast<int>(rating);
	return ghosts::combat_droid::hk47CraftedHam(quality, armourLevel);
}

}

void DroidDeedImplementation::loadTemplateData(SharedObjectTemplate* templateData) {
	DeedImplementation::loadTemplateData(templateData);

	DroidDeedTemplate* deedData = dynamic_cast<DroidDeedTemplate*>(templateData);

	if (deedData == nullptr)
		return;

	controlDeviceObjectTemplate = deedData->getControlDeviceObjectTemplate();
	mobileTemplate = deedData->getMobileTemplate();
	species = deedData->getSpecies();
}

void DroidDeedImplementation::onCloneObject(SceneObject* objectToClone) {
	DeedImplementation::onCloneObject(objectToClone);

	ManagedReference<DroidDeed*> deed = cast<DroidDeed*>(objectToClone);

	if (deed == nullptr) {
		error("Invalid object type used in DroidDeedImplementation::onCloneObject");
		return;
	}

	//clear old modules
	modules.removeAll();

	// Insert our stacked droid modules into the droid's crafted components container
	String key;
	ManagedReference<DroidComponent*> comp = nullptr;

	auto modulesTable = deed->getModules();

	if (modulesTable != nullptr) {
		HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modulesTable->iterator();

		while (iterator.hasNext()) {
			iterator.getNextKeyAndValue(key, comp);

			if (comp != nullptr) {
				ManagedReference<DroidComponent*> cloneComponent = cast<DroidComponent*>(ObjectManager::instance()->cloneObject(comp));
				cloneComponent->setParent(nullptr);
				modules.put(key, cloneComponent);
			}
		}
	}
}

bool DroidDeedImplementation::deliverGhostsLoadout(CreatureObject* player, SceneObject* inventory, bool manual) {
	if (player == nullptr || inventory == nullptr)
		return false;
	if (ghostsPendingCrafter == 0)
		return manual ? inventory->transferObject(asSceneObject(), -1, true, true)
		              : inventory->transferObject(asSceneObject(), -1, true);

	if (player->getObjectID() != ghostsPendingCrafter || combatRating <= 0
			|| getServerObjectCRC() != String("object/tangible/deed/pet_deed/ghosts_hk47_deed_r01.iff").hashCode()
			|| (ghostsPendingWeapon == 0 && ghostsPendingArmour == 0)) {
		player->sendSystemMessage("HK-47 loadout delivery is unavailable; no gear was consumed.");
		return false;
	}
	const auto zone = player->getZoneServer();
	if (zone == nullptr)
		return false;

	ManagedReference<WeaponObject*> weapon;
	ManagedReference<ArmorObject*> armour;
	if (ghostsPendingWeapon != 0)
		weapon = zone->getObject(ghostsPendingWeapon).castTo<WeaponObject*>();
	if (ghostsPendingArmour != 0)
		armour = zone->getObject(ghostsPendingArmour).castTo<ArmorObject*>();

	// Hold donor locks through delivery so trade/transfer cannot invalidate the snapshot.
	Locker deedLock(asSceneObject(), player);
	std::unique_ptr<Locker> weaponLock, armourLock;
	if (weapon != nullptr)
		weaponLock.reset(new Locker(weapon.get(), player));
	if (armour != nullptr)
		armourLock.reset(new Locker(armour.get(), player));
	if ((ghostsPendingWeapon != 0 && (weapon == nullptr || !weapon->isASubChildOf(inventory)
			|| weapon->isDestroyed() || weapon->isNoTrade() || weapon->isJediWeapon()
			|| (!weapon->isRangedWeapon() && !weapon->isMeleeWeapon())))
			|| (ghostsPendingArmour != 0 && (armour == nullptr || !armour->isASubChildOf(inventory)
			|| armour->isDestroyed() || armour->isNoTrade()))) {
		player->sendSystemMessage("Put the selected tradeable gear back in your inventory, then collect the deed again.");
		return false;
	}

	float resists[9] = {};
	if (armour != nullptr) {
		const float values[9] = {armour->getKinetic(), armour->getEnergy(), armour->getElectricity(),
				armour->getStun(), armour->getBlast(), armour->getHeat(), armour->getCold(),
				armour->getAcid(), armour->getLightSaber()};
		const int types[9] = {SharedWeaponObjectTemplate::KINETIC, SharedWeaponObjectTemplate::ENERGY,
			SharedWeaponObjectTemplate::ELECTRICITY, SharedWeaponObjectTemplate::STUN,
			SharedWeaponObjectTemplate::BLAST, SharedWeaponObjectTemplate::HEAT,
			SharedWeaponObjectTemplate::COLD, SharedWeaponObjectTemplate::ACID, SharedWeaponObjectTemplate::LIGHTSABER};
		for (int i = 0; i < 9; ++i) {
			if (values[i] < 0.5f && armour->isVulnerable(types[i])) {
				resists[i] = -1.f;
				continue;
			}
			if (!std::isfinite(values[i]) || values[i] < -1.f)
				return false;
			resists[i] = values[i] > 85.f ? 85.f : values[i];
		}
	}
	if (weapon != nullptr) {
		const float lo = weapon->getMinDamage(false), hi = weapon->getMaxDamage(false);
		const float delay = weapon->getAttackSpeed(false);
		if (!std::isfinite(lo) || !std::isfinite(hi) || !std::isfinite(delay) || lo < 0 || hi < lo || delay <= 0
				|| weapon->getPointBlankRange(false) < 0 || weapon->getIdealRange(false) < 0 || weapon->getMaxRange(false) < 0
				|| weapon->getDamageType() < 0 || weapon->getArmorPiercing() < 0 || weapon->getArmorPiercing() > 3)
			return false;
	}

	// Populate the deed before inventory transfer can expose or save it.
	if (ghostsWeaponCrc != 0 || ghostsLoadoutResists.size() != 0)
		return false;
	if (weapon != nullptr) {
		ghostsWeaponCrc = weapon->getServerObjectCRC();
		ghostsWeaponMin = weapon->getMinDamage(false);
		ghostsWeaponMax = weapon->getMaxDamage(false);
		ghostsWeaponDelay = weapon->getAttackSpeed(false);
		ghostsWeaponPointBlank = weapon->getPointBlankRange(false);
		ghostsWeaponIdeal = weapon->getIdealRange(false);
		ghostsWeaponRange = weapon->getMaxRange(false);
		ghostsWeaponDamageType = weapon->getDamageType();
		ghostsWeaponPiercing = weapon->getArmorPiercing();
	}
	if (armour != nullptr) {
		for (float value : resists)
			ghostsLoadoutResists.add(value);
	}
	const auto pendingWeapon = ghostsPendingWeapon;
	const auto pendingArmour = ghostsPendingArmour;
	const auto pendingCrafter = ghostsPendingCrafter;
	ghostsPendingWeapon = 0;
	ghostsPendingArmour = 0;
	ghostsPendingCrafter = 0;
	const bool delivered = manual ? inventory->transferObject(asSceneObject(), -1, true, true)
			: inventory->transferObject(asSceneObject(), -1, true);
	if (!delivered) {
		ghostsWeaponCrc = 0;
		ghostsWeaponMin = 0;
		ghostsWeaponMax = 0;
		ghostsWeaponDelay = 0;
		ghostsWeaponPointBlank = 0;
		ghostsWeaponIdeal = 0;
		ghostsWeaponRange = 0;
		ghostsWeaponDamageType = 0;
		ghostsWeaponPiercing = 0;
		ghostsLoadoutResists.removeAll();
		ghostsPendingWeapon = pendingWeapon;
		ghostsPendingArmour = pendingArmour;
		ghostsPendingCrafter = pendingCrafter;
		return false;
	}
	if (weapon != nullptr) {
		weapon->destroyObjectFromWorld(true);
		weapon->destroyObjectFromDatabase(true);
	}
	if (armour != nullptr) {
		armour->destroyObjectFromWorld(true);
		armour->destroyObjectFromDatabase(true);
	}
	return true;
}

void DroidDeedImplementation::fillAttributeList(AttributeListMessage* alm, CreatureObject* object) {
	DeedImplementation::fillAttributeList(alm, object);

	// Use species to set challenge_level
	if (species == DroidObject::PROBOT) {
		level = 19;
	} else if (species == DroidObject::LE_REPAIR || species == DroidObject::DZ70 || (species == DroidObject::R_SERIES && combatRating > 0)) {
		level = 18;
	} else if (species == DroidObject::R_SERIES) {
		level = 7;
	} else {
		level = 1;
	}

	alm->insertAttribute("challenge_level", level);
	if (ghostsWeaponCrc != 0) {
		alm->insertAttribute("creature_damage", String::valueOf(ghostsWeaponMin) + " - " + String::valueOf(ghostsWeaponMax));
		alm->insertAttribute("creature_attack", String::valueOf(ghostsWeaponDelay));
	}
	if (ghostsLoadoutResists.size() == 9) {
		// Stock armour examine labels for the HK-47 loadout.
		const char* keys[9] = {"armor_eff_kinetic", "armor_eff_energy", "armor_eff_elemental_electrical",
			"armor_eff_stun", "armor_eff_blast", "armor_eff_elemental_heat", "armor_eff_elemental_cold",
			"armor_eff_elemental_acid", "armor_eff_restraint"};
		for (int i = 0; i < 9; ++i) {
			const float value = ghostsLoadoutResists.get(i);
			if (value < 0.f) {
				alm->insertAttribute(String("cat_armor_vulnerability.") + keys[i], "-");
			} else {
				StringBuffer txt;
				txt << Math::getPrecision(value, 1) << "%";
				alm->insertAttribute(String("cat_armor_effectiveness.") + keys[i], txt.toString());
			}
		}
	}

	// HAM
	const bool isHk47 = getServerObjectCRC() == String("object/tangible/deed/pet_deed/ghosts_hk47_deed_r01.iff").hashCode();
	const int maxHam = isHk47
			? getHk47CraftedHam(overallQuality, modules.containsKey("armor_module") ? modules.get("armor_module").get() : nullptr)
			: DroidMechanics::determineHam(overallQuality, species);
	alm->insertAttribute("creature_health", maxHam);
	alm->insertAttribute("creature_action", maxHam);
	alm->insertAttribute("creature_mind", maxHam);

    // Check for combat rating and apply attack, to-hit, and damage range attributes
	if (combatRating > 0) {
		// Do not feed upgraded HAM into the stock Probot combat formulas.
		const int combatHam = isHk47 ? ghosts::combat_droid::hk47BaseHam : maxHam;
		float attackSpeed = DroidMechanics::determineSpeed(species, combatHam);
		float chanceHit = DroidMechanics::determineHit(species, combatHam);
		float damageMin = DroidMechanics::determineMinDamage(species,combatRating);
		float damageMax = DroidMechanics::determineMaxDamage(species,combatRating);

		StringBuffer attdisplayValue;
		StringBuffer hitdisplayValue;

		attdisplayValue << Math::getPrecision(attackSpeed, 2);
		hitdisplayValue << Math::getPrecision(chanceHit, 2);

		if (ghostsWeaponCrc == 0)
			alm->insertAttribute("creature_attack", attdisplayValue);
		alm->insertAttribute("creature_tohit", hitdisplayValue);
		if (ghostsWeaponCrc == 0)
			alm->insertAttribute("creature_damage", String::valueOf(damageMin) + " - " + String::valueOf(damageMax));
	}

	String key;
	ManagedReference<DroidComponent*> comp = nullptr;
	HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modules.iterator();

	for (int i = 0; i < modules.size(); ++i) {
		iterator.getNextKeyAndValue(key, comp);

		if (comp != nullptr) {
			DataObjectComponentReference* data = comp->getDataObjectComponent();
			BaseDroidModuleComponent* module = nullptr;

			if(data != nullptr && data->get() != nullptr && data->get()->isDroidModuleData() ){
				module = cast<BaseDroidModuleComponent*>(data->get());
			}

			if (module == nullptr) {
				continue;
			}

			module->fillAttributeList(alm,object);
		}
	}
}

void DroidDeedImplementation::initializeTransientMembers() {
	DeedImplementation::initializeTransientMembers();
	setLoggingName("DroidDeed");
}

void DroidDeedImplementation::processModule(BaseDroidModuleComponent* module, uint32 crc) {
	if (module == nullptr)
		return;

	if (module->isStackable()) {
		if (modules.containsKey(module->getModuleName())) {
			// add to the stack if stackable.
			DroidComponent* comp = modules.get(module->getModuleName());
			BaseDroidModuleComponent* bmodule = cast<BaseDroidModuleComponent*>(comp->getDataObjectComponent()->get());

			if (bmodule != nullptr)
				bmodule->addToStack(module);
		} else {
			ManagedReference<DroidComponent*> dcomp = (this->getZoneServer()->createObject(crc, 1)).castTo<DroidComponent*>();
			dcomp->setParent(nullptr);

			BaseDroidModuleComponent* bmodule = cast<BaseDroidModuleComponent*>(dcomp->getDataObjectComponent()->get());

			if (bmodule != nullptr) {
				bmodule->copy(module);
				bmodule->setSpecies(species);
			}

			modules.put(module->getModuleName(), dcomp);
		}
	} else {
		ManagedReference<DroidComponent*> dcomp = (this->getZoneServer()->createObject(crc, 1)).castTo<DroidComponent*>();
		dcomp->setParent(nullptr);

		BaseDroidModuleComponent* bmodule = cast<BaseDroidModuleComponent*>(dcomp->getDataObjectComponent()->get());

		if (bmodule != nullptr) {
			bmodule->copy(module);
			bmodule->setSpecies(species);
		}

		modules.put(module->getModuleName(), dcomp);
	}
}

void DroidDeedImplementation::destroyObjectFromDatabase(bool destroyContainedObjects) {
	HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modules.iterator();
	while(iterator.hasNext()) {
		ManagedReference<DroidComponent*> comp = iterator.getNextValue();
		if (comp != nullptr)
			comp->destroyObjectFromDatabase(true);
	}

	modules.removeAll();

	DeedImplementation::destroyObjectFromDatabase(destroyContainedObjects);
}

void DroidDeedImplementation::updateCraftingValues(CraftingValues* values, bool firstUpdate) {
	/*
	 * Values available:	Range:
	 *
	 */
	if (values == nullptr) {
		error("null crafting values in DroidDeedImplementation::updateCraftingValues");
		return;
	}

	ManagedReference<ManufactureSchematic*> manufact = values->getManufactureSchematic();

	// Loot-created droid deeds do not have a manufacture schematic. Their
	// control-device and mobile data comes from the registered DroidDeedTemplate,
	// so there are no crafted component slots or modules to process here.
	if (manufact == nullptr) {
		if (overallQuality <= 0)
			overallQuality = 0.1f;

		if (combatRating < 0)
			combatRating = 0;

		return;
	}

	String key;
	ManagedReference<DroidComponent*> comp = nullptr;
	HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modules.iterator();
	for(int i = 0; i < modules.size(); ++i) {
		iterator.getNextKeyAndValue(key, comp);
		if (comp) {
			comp->destroyObjectFromWorld(true);
			comp->destroyObjectFromDatabase(true);
		}
	}
	modules.removeAll();

	overallQuality = values->getCurrentPercentage("power_level"); // effectiveness
	if (overallQuality < 0)
		overallQuality = 0.1f;

	combatRating = values->getCurrentValue("cmbt_module");
	if (combatRating < 0)
		combatRating = 0;

	if (combatRating > 600)
		combatRating = 600;

	// @TODO Add crafting values, this should adjust toHit and Speed based on droid ham, also
	// we need to stack modules if they are stackable.
	// walk all components and ensure we have all modules that are stackable there.

	for (int i = 0; i < manufact->getSlotCount(); ++i) {
		// Droid Component Slots
		Reference<IngredientSlot*> iSlot = manufact->getSlot(i);

		if (iSlot == nullptr || !iSlot->isComponentSlot())
			continue;

		ComponentSlot* componentSlot = cast<ComponentSlot*>(iSlot.get());

		if (componentSlot == nullptr)
			continue;

		ManagedReference<DroidComponent*> component = cast<DroidComponent*>(componentSlot->getPrototype());

		if (component == nullptr)
			continue;

		// only check modules
		if (component->isSocketCluster()) {
			// pull out the objects
			ManagedReference<SceneObject*> craftingComponents = component->getSlottedObject("crafted_components");

			if (craftingComponents != nullptr) {
				SceneObject* satchel = craftingComponents->getContainerObject(0);

				for (int i = 0; i < satchel->getContainerObjectsSize(); ++i) {
					ManagedReference<SceneObject*> sceno = satchel->getContainerObject(i);

					if (sceno != nullptr) {
						// now we have the component used in this socket item
						ManagedReference<DroidComponent*> sub = cast<DroidComponent*>( sceno.get());

						if (sub != nullptr) {
							DataObjectComponentReference* data = sub->getDataObjectComponent();
							BaseDroidModuleComponent* module = nullptr;

							if (data != nullptr && data->get() != nullptr && data->get()->isDroidModuleData()){
								module = cast<BaseDroidModuleComponent*>(data->get());
							}

							if (module == nullptr) {
								continue;
							}

							processModule(module, sceno->getServerObjectCRC());
						}
					}
				}
			}
		} else {
			DataObjectComponentReference* data = component->getDataObjectComponent();
			BaseDroidModuleComponent* module = nullptr;

			if (data != nullptr && data->get() != nullptr && data->get()->isDroidModuleData() ){
				module = cast<BaseDroidModuleComponent*>(data->get());
			}

			if (module == nullptr) {
				continue;
			}

			processModule(module, component->getServerObjectCRC());
		}

	}
	// module stacking is completed!
}

void DroidDeedImplementation::fillObjectMenuResponse(ObjectMenuResponse* menuResponse, CreatureObject* player) {
	DeedImplementation::fillObjectMenuResponse(menuResponse, player);

	if (!isASubChildOf(player)) {
		return;
	}

	menuResponse->addRadialMenuItem(RadialOptions::ITEM_USE, 3, "@pet/pet_menu:menu_unpack"); //"Ready Droid Unit"
}

int DroidDeedImplementation::handleObjectMenuSelect(CreatureObject* player, byte selectedID) {
	if (player == nullptr) {
		return 1;
	}

	if (selectedID == RadialOptions::ITEM_USE) {
		if (generated || ghostsPendingCrafter != 0 || !isASubChildOf(player)) {
			return 1;
		}

		bool bombDroid = isBombDroid();

		if (player->isDead()) {
			player->sendSystemMessage("@pet/pet_menu:cant_call"); // "You cannot call this pet right now."
			return 1;
		}

		if ((!bombDroid && player->isIncapacitated()) || (bombDroid && player->isIncapacitated() && !player->isFeigningDeath())) {
			player->sendSystemMessage("@pet/pet_menu:cant_call"); // "You cannot call this pet right now."
			return 1;
		}

		if (!bombDroid && (player->isInCombat() || player->isRidingMount() || player->isSwimming())) {
			player->sendSystemMessage("@pet/pet_menu:cant_call"); // "You cannot call this pet right now."
			return 1;
		}

		auto zoneServer = player->getZoneServer();

		if (zoneServer == nullptr) {
			return 1;
		}

		ManagedReference<SceneObject*> datapad = player->getDatapad();

		if (datapad == nullptr) {
			player->sendSystemMessage("Datapad doesn't exist when trying to generate droid");
			return 1;
		}

		// Check if this will exceed maximum number of droids allowed
		ManagedReference<PlayerManager*> playerManager = player->getZoneServer()->getPlayerManager();

		int droidsInDatapad = 0;
		int maxStoredDroids = playerManager->getBaseStoredDroids();

		for (int i = 0; i < datapad->getContainerObjectsSize(); i++) {
			Reference<SceneObject*> obj =  datapad->getContainerObject(i).castTo<SceneObject*>();

			if (obj != nullptr && obj->isPetControlDevice()) {
				Reference<PetControlDevice*> petDevice = cast<PetControlDevice*>(obj.get());
				if (petDevice != nullptr && petDevice->getPetType() == PetManager::DROIDPET) {
					droidsInDatapad++;
				}
			}
		}

		if (droidsInDatapad >= maxStoredDroids) {
			player->sendSystemMessage("You have too many droids in your datapad");
			return 1;
		}

		Reference<CreatureManager*> creatureManager = player->getZone()->getCreatureManager();\

		if (creatureManager == nullptr) {
			return 1;
		}

		CreatureTemplateManager* creatureTemplateManager = CreatureTemplateManager::instance();
		Reference<CreatureTemplate*> creatureTemplate =  creatureTemplateManager->getTemplate(mobileTemplate.hashCode());

		if (creatureTemplate == nullptr) {
			warning() << "Improper droid template: " << mobileTemplate;
			return 1;
		}

		Reference<PetControlDevice*> controlDevice = (server->getZoneServer()->createObject(controlDeviceObjectTemplate.hashCode(), 1)).castTo<PetControlDevice*>();

		if (controlDevice == nullptr) {
			warning() << "Improper droid control device template " << controlDeviceObjectTemplate;
			return 1;
		}

		Locker locker(controlDevice, player);

		Reference<CreatureObject*> creatureObject = creatureManager->createCreature(generatedObjectTemplate.hashCode(), true, mobileTemplate.hashCode());

		if (creatureObject == nullptr) {
			controlDevice->destroyObjectFromDatabase(true);

			warning() << "Improper droid templates -- mobileTemplate: " << mobileTemplate << " generatedObjectTemplate: " << generatedObjectTemplate;
			return 1;
		}

		Locker clocker(creatureObject, player);

		Reference<DroidObject*> droid = creatureObject.castTo<DroidObject*>();

		if (droid == nullptr) {
			controlDevice->destroyObjectFromDatabase(true);
			creatureObject->destroyObjectFromDatabase(true);
			return 1;
		}

		droid->loadTemplateData(creatureTemplate);
		droid->setCustomObjectName(StringIdManager::instance()->getStringId(*droid->getObjectName()), true);
		droid->createChildObjects();
		droid->setControlDevice(controlDevice);
		droid->setLevel(level);

		const bool isHk47 = getServerObjectCRC() == String("object/tangible/deed/pet_deed/ghosts_hk47_deed_r01.iff").hashCode();
		const float maxHam = isHk47
				? getHk47CraftedHam(overallQuality, modules.containsKey("armor_module") ? modules.get("armor_module").get() : nullptr)
				: DroidMechanics::determineHam(overallQuality, species);

		for (int i = 0; i < 9; ++i) {
			if (i % 3 == 0) {
				droid->setBaseHAM(i, maxHam, false);
				droid->setHAM(i, maxHam, false);
				droid->setMaxHAM(i, maxHam, false);
			} else {
				droid->setBaseHAM(i, maxHam / 10, false);
				droid->setHAM(i, maxHam / 10, false);
				droid->setMaxHAM(i, maxHam / 10, false);
			}
		}

		// Defaults are unchanged for unmodified deeds. Validate before moving any modules.
		const bool loadout = ghostsWeaponCrc != 0 || ghostsLoadoutResists.size() != 0;
		if (loadout && getServerObjectCRC() != String("object/tangible/deed/pet_deed/ghosts_hk47_deed_r01.iff").hashCode()) {
			controlDevice->destroyObjectFromDatabase(true);
			droid->destroyObjectFromDatabase(true);
			return 1;
		}
		bool validLoadout = ghostsLoadoutResists.size() == 0 || ghostsLoadoutResists.size() == 9;
		for (int i = 0; validLoadout && i < ghostsLoadoutResists.size(); ++i) {
			const float value = ghostsLoadoutResists.get(i);
			validLoadout = std::isfinite(value) && value >= -1.f && value <= 85.f;
			if (validLoadout)
				droid->addGhostsLoadoutResist(value);
		}
		if (validLoadout && ghostsWeaponCrc != 0) {
			validLoadout = droid->installGhostsWeapon(ghostsWeaponCrc, ghostsWeaponMin, ghostsWeaponMax,
					ghostsWeaponDelay, ghostsWeaponPointBlank, ghostsWeaponIdeal, ghostsWeaponRange,
					ghostsWeaponDamageType, ghostsWeaponPiercing);
		}
		if (!validLoadout) {
			controlDevice->destroyObjectFromDatabase(true);
			droid->destroyObjectFromDatabase(true);
			player->sendSystemMessage("HK-47 loadout could not be applied. Your deed was not used.");
			return 1;
		}

		// this will change to use stacked modules. we wont care about non droid modules as they aren't needed.
		ManagedReference<SceneObject*> craftingComponentsSatchel = droid->getCraftedComponentsSatchel();

		String key;
		ManagedReference<DroidComponent*> comp = nullptr;
		HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modules.iterator();

		for (int i = 0; i < modules.size(); ++i) {
			iterator.getNextKeyAndValue(key, comp);

			if (comp == nullptr) {
				continue;
			}

			if (!craftingComponentsSatchel->transferObject(comp, -1, false)) {
				error("Error transferring droid module from Deed to Object");
			}

			BaseDroidModuleComponent* data = cast<BaseDroidModuleComponent*>(comp->getDataObjectComponent()->get());

			if (data != nullptr) {
				data->initialize(droid);
			}
		}

		modules.removeAll();

		// Create our transient modules based on the stored physical components
		droid->initDroidModules();
		droid->initDroidWeapons();

		// Copy color customization from deed to droid
		CustomizationVariables* customVars = getCustomizationVariables();

		if (customVars != nullptr) {
			for (int i = 0; i < customVars->size(); ++i) {
				uint8 id = customVars->elementAt(i).getKey();
				int16 val = customVars->elementAt(i).getValue();

				String name = CustomizationIdManager::instance()->getCustomizationVariable(id);

				if (name != "/private/index_color_0" && name.contains("color")) {
					droid->setCustomizationVariable(name, val, true);
				}
			}

			droid->refreshPaint();
		}

		StringId s;
		s.setStringId(droid->getObjectName()->getFullPath());
		controlDevice->setObjectName(s, false);
		controlDevice->setPetType(PetManager::DROIDPET);
		controlDevice->setMaxVitality(100);
		controlDevice->setVitality(100);
		controlDevice->setControlledObject(droid);
		controlDevice->setDefaultCommands();

		if (!datapad->transferObject(controlDevice, -1)) {
			controlDevice->destroyObjectFromDatabase(true);
			return 1;
		}

		datapad->broadcastObject(controlDevice, true);

		controlDevice->callObject(player, true);

		//Remove the deed from its container.
		ManagedReference<SceneObject*> deedContainer = getParent().get();

		if (deedContainer != nullptr) {
			destroyObjectFromWorld(true);
		}

		generated = true;
		destroyObjectFromDatabase(true);

		player->sendSystemMessage("@pet/pet_menu:device_added"); // "A control device has been added to your datapad."
		return 0;
	}

	return DeedImplementation::handleObjectMenuSelect(player, selectedID);
}

bool DroidDeedImplementation::isBombDroid() {
	ManagedReference<DroidComponent*> droidComponent = nullptr;
	HashTableIterator<String, ManagedReference<DroidComponent*> > iterator = modules.iterator();

	for (int i = 0; i < modules.size(); ++i) {
		droidComponent = iterator.getNextValue();

		if (droidComponent == nullptr) {
			continue;
		}

		BaseDroidModuleComponent* data = cast<BaseDroidModuleComponent*>(droidComponent->getDataObjectComponent()->get());

		if (data == nullptr || !data->isDetonationModule()) {
			continue;
		}

		return true;
	}

	return false;
}
