-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_lok_regions = {
	{"space_lok_traffic_1", -1798.64, 2649.25, 400.89, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_lok_station_clear_1", -1798.64, 2649.25, 400.89, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_lok_traffic_2", -6235.21, -5341.59, 113.86, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_lok_station_clear_2", -6235.21, -5341.59, 113.86, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_lok_traffic_3", 1799.13, -2458.57, -3680.29, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_lok_station_clear_3", 1799.13, -2458.57, -3680.29, {SPHERE, 1024}, NOSPAWNAREA},
}
