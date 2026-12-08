-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_naboo_regions = {
	{"space_naboo_traffic_1", 3511.83, 1774.71, 944.36, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"naboo_traffic", "imperial_easy"}, 6},
	{"space_naboo_station_clear_1", 3511.83, 1774.71, 944.36, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_naboo_traffic_2", -2491.26, 905.49, -6460.67, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"naboo_traffic"}, 6},
	{"space_naboo_station_clear_2", -2491.26, 905.49, -6460.67, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_naboo_traffic_3", 6226.22, -4450.57, 484.75, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"naboo_traffic"}, 6},
	{"space_naboo_station_clear_3", 6226.22, -4450.57, 484.75, {SPHERE, 1024}, NOSPAWNAREA},
}
