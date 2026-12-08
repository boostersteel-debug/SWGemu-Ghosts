-- Ghosts TC: ambient space spawns. Existing fixed patrols are separate.
require("scripts.managers.space.regions.regions")

space_light1_regions = {
	{"space_light1_central_patrol", 0, 0, 0, {CUBOID, 6144, 6144, 6144}, SPAWNAREA, {"imperial_easy", "rebel_easy"}, 6},
}
