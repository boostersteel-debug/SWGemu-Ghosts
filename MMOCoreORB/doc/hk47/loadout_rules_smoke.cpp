#include "server/zone/objects/manufactureschematic/ingredientslots/CombatDroidLoadoutPreview.h"
#include "server/zone/objects/manufactureschematic/ingredientslots/CombatDroidHam.h"
#include <cassert>
#include <limits>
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
  assert(hk47CraftedHam(0.10f, 0) == 4500);
  assert(hk47CraftedHam(0.10f, 1) == 4800);
  assert(hk47CraftedHam(0.55f, 0) == 6100);
  assert(hk47CraftedHam(1.f, 0) == 7700);
  assert(hk47CraftedHam(1.f, 6) == 9500);
  assert(hk47CraftedHam(2.f, 99) == 9500);
  assert(hk47CraftedHam(-1.f, -1) == 4500);
  assert(hk47CraftedHam(std::numeric_limits<float>::quiet_NaN(), 6) == 6300);
  for (int q = 11; q <= 100; ++q)
    assert(hk47CraftedHam(q / 100.f, 0) > hk47CraftedHam((q - 1) / 100.f, 0));

}
