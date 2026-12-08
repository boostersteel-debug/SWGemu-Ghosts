-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_dantooine_regions = {
	{"space_dantooine_traffic_1", -2629.72, 3585.8, 3269.39, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_dantooine_station_clear_1", -2629.72, 3585.8, 3269.39, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dantooine_traffic_2", 178.72, -4785.06, -6403.03, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "imperial_easy"}, 6},
	{"space_dantooine_station_clear_2", 178.72, -4785.06, -6403.03, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dantooine_traffic_3", 1358.93, -741.97, -5901.79, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic"}, 6},
	{"space_dantooine_station_clear_3", 1358.93, -741.97, -5901.79, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dantooine_traffic_4", -4200, -3000, -6000, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_dantooine_station_clear_4", -4200, -3000, -6000, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dantooine_traffic_5", 5522.87, 3202, 5997.74, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_dantooine_station_clear_5", 5522.87, 3202, 5997.74, {SPHERE, 1024}, NOSPAWNAREA},
	{"space_dantooine_traffic_6", -3979.37, 5423.26, -4565.81, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"corellia_traffic", "rebel_easy"}, 6},
	{"space_dantooine_station_clear_6", -3979.37, 5423.26, -4565.81, {SPHERE, 1024}, NOSPAWNAREA},
}
