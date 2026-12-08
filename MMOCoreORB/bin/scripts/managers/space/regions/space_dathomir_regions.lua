-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_dathomir_regions = {
	{"space_dathomir_traffic_1", 4842.19, -5316.32, -4222.79, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_dathomir_station_clear_1", 4842.19, -5316.32, -4222.79, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dathomir_traffic_2", 6092.23, 6223.58, -6731.9, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_dathomir_station_clear_2", 6092.23, 6223.58, -6731.9, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dathomir_traffic_3", 4000, 200, -4700, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_dathomir_station_clear_3", 4000, 200, -4700, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dathomir_traffic_4", -7078.75, 2879, -4293.75, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_dathomir_station_clear_4", -7078.75, 2879, -4293.75, {SPHERE, 1024}, NOSPAWNAREA},
}
