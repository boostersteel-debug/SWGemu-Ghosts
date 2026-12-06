#include "server/zone/objects/manufactureschematic/ingredientslots/CombatDroidLoadoutPreview.h"
#include <cassert>
#include <cstring>

using namespace ghosts::combat_droid;
int main() {
  const ItemTraits melee{true, true, false, true, false, false};
  const ItemTraits heavy{true, true, true, false, false, false};
  const ItemTraits saber{true, true, false, true, false, true};
  const ItemTraits armour{true, false, false, false, true, false};
  assert(std::strstr(hk47Deed, "ghosts_hk47_deed_r01.iff"));
  assert(std::strcmp(previewLabelFile, "ghosts_droid_loadout") == 0);
  assert(mayInsert(EquipmentSlot::Weapon, true, false, melee) == Decision::Accepted);
  assert(mayInsert(EquipmentSlot::Weapon, true, false, heavy) == Decision::Accepted);
  assert(mayInsert(EquipmentSlot::Weapon, true, false, saber) == Decision::Lightsaber);
  assert(mayInsert(EquipmentSlot::Armour, false, false, armour) == Decision::NeedsCombatModule);
  assert(mayInsert(EquipmentSlot::Armour, true, false, armour) == Decision::Accepted);
  assert(!mayRemoveCombatModule(1, false, true));
  assert(!mayCreate(true, false, false, true));
  assert(!validAssembly(false, true, false));
  const Resistances base{15, 15, 15, 15, 15, 15, 15, 15, 15};
  const Resistances fitted{91, -1, 0, 18, 67, 58, 3, 8, -1};
  const Resistances expected{85, -1, 0, 18, 67, 58, 3, 8, -1};
  assert(resolveResistances(base, &fitted) == expected);
  assert(resolveResistances(base, nullptr) == base);
}
