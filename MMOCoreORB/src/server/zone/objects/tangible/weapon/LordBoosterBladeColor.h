#pragma once

#include "engine/engine.h"

namespace LordBoosterBladeColor {
	constexpr int RED = 0; // Ghosts palette: saber_color_0
	constexpr int BLUE = 4; // Ghosts palette: saber_color_4
	constexpr int NO_COLOR = 31;

	inline int withoutCrystal(uint32 serverObjectCRC) {
		static const auto boosterCRC = String("object/weapon/melee/2h_sword/crafted_saber/sword_lightsaber_lord_booster.iff").hashCode();
		static const auto xixxCRC = String("object/weapon/melee/sword/crafted_saber/sword_lightsaber_xixx.iff").hashCode();
		if (serverObjectCRC == boosterCRC) return RED;
		return serverObjectCRC == xixxCRC ? BLUE : NO_COLOR;
	}
}
