-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_endor_regions = {
	{"space_endor_traffic_1", 5773.37, -6359.57, 6976.04, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_endor_station_clear_1", 5773.37, -6359.57, 6976.04, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_endor_traffic_2", 6200, 5000, 6000, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_endor_station_clear_2", 6200, 5000, 6000, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_endor_traffic_3", -5716.48, 7198.22, 2009.09, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_endor_station_clear_3", -5716.48, 7198.22, 2009.09, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_endor_traffic_4", -5268.23, -1500.23, 5209.39, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_endor_station_clear_4", -5268.23, -1500.23, 5209.39, {SPHERE, 1024}, NOSPAWNAREA},
}
