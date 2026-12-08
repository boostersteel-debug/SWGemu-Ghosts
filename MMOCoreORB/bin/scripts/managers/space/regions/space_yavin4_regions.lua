-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_yavin4_regions = {
	{"space_yavin4_traffic_1", -6798.55, 4998.69, 4760.4, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_yavin4_station_clear_1", -6798.55, 4998.69, 4760.4, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_yavin4_traffic_2", -4190.56, 1539.35, 4596.82, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_yavin4_station_clear_2", -4190.56, 1539.35, 4596.82, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_yavin4_traffic_3", 85.21, -342.3, -57.62, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_yavin4_station_clear_3", 85.21, -342.3, -57.62, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_yavin4_traffic_4", -5570.46, -5168, -5234.88, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_yavin4_station_clear_4", -5570.46, -5168, -5234.88, {SPHERE, 1024}, NOSPAWNAREA},
}
