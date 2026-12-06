#ifndef GHOSTS_COMBAT_DROID_LOADOUT_RULES_H
#define GHOSTS_COMBAT_DROID_LOADOUT_RULES_H

#include <array>
#include <cstddef>

namespace ghosts { namespace combat_droid {
enum class EquipmentSlot { Weapon, Armour };
enum class Decision { Accepted, NeedsCombatModule, Occupied, WrongItemType, Lightsaber, NotOwned };

struct ItemTraits {
	bool ownerInventory;
	bool weapon;
	bool ranged;
	bool melee;
	bool armour;
	bool lightsaber;
};

constexpr Decision mayInsert(EquipmentSlot slot, bool combatModuleFitted, bool occupied, ItemTraits item) {
	if (!combatModuleFitted) return Decision::NeedsCombatModule;
	if (occupied) return Decision::Occupied;
	if (!item.ownerInventory) return Decision::NotOwned;
	if (slot == EquipmentSlot::Armour) return item.armour ? Decision::Accepted : Decision::WrongItemType;
	if (item.lightsaber) return Decision::Lightsaber;
	return item.weapon && (item.ranged || item.melee) ? Decision::Accepted : Decision::WrongItemType;
}

constexpr bool mayRemoveCombatModule(unsigned installedCombatModules, bool weaponFilled, bool armourFilled) {
	return installedCombatModules > 1 || (!weaponFilled && !armourFilled);
}

constexpr bool validAssembly(bool combatModuleFitted, bool weaponFilled, bool armourFilled) {
	return combatModuleFitted || (!weaponFilled && !armourFilled);
}

constexpr bool mayCreate(bool practice, bool factory, bool weaponFilled, bool armourFilled) {
	// Until stock factory blueprints can express the exact equipment input.
	return !(practice || factory) || (!weaponFilled && !armourFilled);
}

using Resistances = std::array<float, 9>;

inline Resistances resolveResistances(const Resistances& chassis, const Resistances* armour) {
	Resistances result = armour != nullptr ? *armour : chassis;
	for (std::size_t i = 0; i < result.size(); ++i) {
		auto value = result[i];
		if (!(value >= -1.0f)) result[i] = -1.0f;
		else if (value > 85.0f) result[i] = 85.0f;
	}
	return result;
}
}}

#endif
