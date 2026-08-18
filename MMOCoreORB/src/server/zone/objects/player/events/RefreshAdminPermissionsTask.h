#ifndef REFRESHADMINPERMISSIONSTASK_H_
#define REFRESHADMINPERMISSIONSTASK_H_

#include "server/zone/objects/creature/CreatureObject.h"
#include "server/zone/objects/player/PlayerObject.h"
#include "server/zone/managers/player/PlayerManager.h"
#include "server/zone/managers/objectcontroller/ObjectController.h"
#include "server/zone/objects/creature/commands/QueueCommand.h"
#include "server/login/account/Account.h"

class RefreshAdminPermissionsTask : public Task {
	ManagedReference<CreatureObject*> player;
	int adminLevel;

public:
	RefreshAdminPermissionsTask(CreatureObject* creature, int level) : player(creature), adminLevel(level) {
		setCustomTaskQueue("slowQueue");
	}

	void run() {
		if (player == nullptr || player->getClient() == nullptr)
			return;

		PlayerObject* ghost = player->getPlayerObject();
		ZoneServer* zoneServer = player->getZoneServer();

		if (ghost == nullptr || zoneServer == nullptr || !ghost->isOnline())
			return;

		zoneServer->getPlayerManager()->updatePermissionLevel(player, adminLevel);

		Account* account = ghost->getAccount();
		ObjectController* controller = zoneServer->getObjectController();
		QueueCommand* objectCommand = controller != nullptr ? controller->getQueueCommand("object") : nullptr;
		QueueCommand* teleportCommand = controller != nullptr ? controller->getQueueCommand("teleport") : nullptr;
		String objectRequired = objectCommand != nullptr ? objectCommand->getCharacterAbility() : "<unregistered>";
		String teleportRequired = teleportCommand != nullptr ? teleportCommand->getCharacterAbility() : "<unregistered>";

		StringBuffer audit;
		audit << "ADMIN ABILITY AUDIT player=" << player->getFirstName()
			<< " requestedLevel=" << adminLevel
			<< " ghostLevel=" << ghost->getAdminLevel()
			<< " accountLevel=" << (account != nullptr ? account->getAdminLevel() : -1)
			<< " godMode=" << ghost->hasGodMode()
			<< " skill_base=" << player->hasSkill("admin_base")
			<< " skill_general01=" << player->hasSkill("admin_general_admin_01")
			<< " skill_general03=" << player->hasSkill("admin_general_admin_03")
			<< " ability_admin=" << ghost->hasAbility("admin")
			<< " ability_object=" << ghost->hasAbility("object")
			<< " ability_teleport=" << ghost->hasAbility("teleport")
			<< " ability_teleportto=" << ghost->hasAbility("teleportto")
			<< " objectRequired='" << objectRequired << "'"
			<< " objectRequiredHeld=" << (objectRequired.isEmpty() || ghost->hasAbility(objectRequired))
			<< " teleportRequired='" << teleportRequired << "'"
			<< " teleportRequiredHeld=" << (teleportRequired.isEmpty() || ghost->hasAbility(teleportRequired));

		player->info(audit.toString(), true);
		player->sendSystemMessage("Administrator command list refreshed. Audit: object=" +
			String::valueOf(ghost->hasAbility("object")) + ", teleport=" +
			String::valueOf(ghost->hasAbility("teleport")) + ", godMode=" +
			String::valueOf(ghost->hasGodMode()) + ".");
	}
};

#endif /* REFRESHADMINPERMISSIONSTASK_H_ */
