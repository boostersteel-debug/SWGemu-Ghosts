-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_tatooine_regions = {
	{"space_tatooine_traffic_1", 2311.89, -5872.72, 1865.29, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_tatooine_station_clear_1", 2311.89, -5872.72, 1865.29, {SPHERE, 1024}, NOSPAWNAREA},
}
