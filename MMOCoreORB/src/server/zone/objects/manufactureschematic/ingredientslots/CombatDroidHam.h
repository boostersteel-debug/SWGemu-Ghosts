#ifndef GHOSTS_COMBAT_DROID_HAM_H
#define GHOSTS_COMBAT_DROID_HAM_H

#include <cmath>

namespace ghosts { namespace combat_droid {

constexpr int hk47BaseHam = 4500;
constexpr int hk47MaxQualityBonus = 3200;
constexpr int hk47HamPerArmourLevel = 300;
constexpr int hk47MaxArmourLevel = 6;

inline int hk47CraftedHam(float quality, int armourLevel) {
	// The legacy uncrafted/fallback deed quality is 0.10. It earns no bonus.
	float scaled = 0.f;
	if (std::isfinite(quality) && quality > 0.10f)
		scaled = quality >= 1.f ? 1.f : (quality - 0.10f) / 0.90f;

	if (armourLevel < 0)
		armourLevel = 0;
	if (armourLevel > hk47MaxArmourLevel)
		armourLevel = hk47MaxArmourLevel;

	return hk47BaseHam + static_cast<int>(std::lround(scaled * hk47MaxQualityBonus))
			+ armourLevel * hk47HamPerArmourLevel;
}

}}

#endif
