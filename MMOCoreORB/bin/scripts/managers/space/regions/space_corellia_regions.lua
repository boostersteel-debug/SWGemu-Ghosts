-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_corellia_regions = {
	{"space_corellia_traffic_1", -7132.79, 2340.4, 2013.98, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_corellia_station_clear_1", -7132.79, 2340.4, 2013.98, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_corellia_traffic_2", -6345.5, -5274.5, -3957.25, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_corellia_station_clear_2", -6345.5, -5274.5, -3957.25, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_corellia_traffic_3", -1463.42, 318.86, -1012.24, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_corellia_station_clear_3", -1463.42, 318.86, -1012.24, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_corellia_traffic_4", 6519.75, -5373.75, -2600.25, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_corellia_station_clear_4", 6519.75, -5373.75, -2600.25, {SPHERE, 1024}, NOSPAWNAREA},
}
