/*
 				Copyright <SWGEmu>
		See file COPYING for copying conditions. */

#ifndef CREATEOBJECTTASK_H_
#define CREATEOBJECTTASK_H_

#include "server/zone/objects/transaction/TransactionLog.h"
#include "server/zone/objects/tangible/deed/droid/DroidDeed.h"
#include "server/zone/objects/player/sessions/crafting/events/CraftedPrototypeDelivery.h"

class CreateObjectTask : public Task {

	ManagedReference<CraftingTool*> craftingTool;
	ManagedReference<CreatureObject*> crafter;
	bool practice;

public:
	CreateObjectTask(CreatureObject* player, CraftingTool* tool, bool pract) : Task() {

		craftingTool = tool;
		crafter = player;
		practice = pract;
	}

	void run() {
		Locker locker(crafter);
		Locker clocker(craftingTool, crafter);

		craftingTool->setCountdownTimer(0, true);

		auto prototype = craftingTool->getPrototype();

		if (prototype == nullptr || practice) {
			craftingTool->removeAllContainerObjects();
			craftingTool->setReady();

			if (practice && prototype != nullptr)
				crafter->notifyObservers(ObserverEventType::PROTOTYPECREATED, prototype, 1);

			return;
		}

		ObjectManager* objectManager = crafter->getZoneServer()->getObjectManager();
		objectManager->persistSceneObjectsRecursively(prototype, 1);

		ManagedReference<SceneObject*> inventory = crafter->getInventory();

		// The check for space in the players inventory has to be done here instead of in isContainerFullRecursive due to the object being in the crafting tool already.
		if (inventory != nullptr && craftingTool->isASubChildOf(crafter)
				&& ghosts::crafting::tryDeliverPrototype(inventory.get(), [&] {
					TransactionLog trx(crafter, inventory, prototype, TrxCode::CRAFTINGSESSION);
					auto* deed = dynamic_cast<DroidDeed*>(prototype.get());
					return deed != nullptr ? deed->deliverGhostsLoadout(crafter.get(), inventory.get(), false)
					                       : inventory->transferObject(prototype, -1, true);
				})) {
			crafter->sendSystemMessage("@system_msg:prototype_transferred");
			crafter->notifyObservers(ObserverEventType::PROTOTYPECREATED, prototype, 0);
			craftingTool->setReady();
			return;
		}

		crafter->sendSystemMessage("@system_msg:prototype_not_transferred");
		craftingTool->setFinished();
	}
};

#endif /*CREATEOBJECTTASK_H_*/
