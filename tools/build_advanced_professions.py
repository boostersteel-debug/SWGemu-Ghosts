#!/usr/bin/env python3
"""Build the complete TRE-ready Ghosts advanced-profession skill assets."""

from pathlib import Path
import struct


ROOT = Path("/root/Desktop/SWGGhosts")
SKILLS_IN = Path("/root/.codex/attachments/3e534ac4-d0a9-43b5-b4b3-73b748ffb7c7/skills.iff")
STF_IN = Path("/root/.codex/attachments/f9ecb249-8562-4afd-90a4-7294f054b44b")
OUT = ROOT / "client_assets/advanced_professions"
BRANCHES = ("accuracy", "speed", "ability", "support")
COSTS = (1_000_000, 1_250_000, 1_500_000, 1_750_000)
CAPS = tuple(cost * 2 for cost in COSTS)

# key, display name, tree parent, required master, XP type, trainer, existing mods
PROFESSIONS = (
    ("social_dancer_advanced", "Exotic Dancer", "social", "social_dancer_master", "dance", "trainer_dancer", ("healing_dance_ability", "healing_dance_wound", "healing_dance_shock", "healing_dance_mind", "melee_defense")),
    ("social_musician_advanced", "Rock Star", "social", "social_musician_master", "music", "trainer_musician", ("healing_music_ability", "healing_music_wound", "healing_music_shock", "healing_music_mind", "instrument_assembly")),
    ("crafting_artisan_advanced", "Prospector", "crafting", "crafting_artisan_master", "resource_harvesting_inorganic", "trainer_artisan", ("surveying", "general_assembly", "general_experimentation", "manage_vendor", "vendor_item_limit")),
    ("crafting_droidengineer_advanced", "Robotics Engineer", "crafting", "crafting_droidengineer_master", "crafting_droid_general", "trainer_droidengineer", ("droid_assembly", "droid_experimentation", "droid_customization")),
    ("crafting_weaponsmith_advanced", "Master Artificer", "crafting", "crafting_weaponsmith_master", "crafting_weapons_general", "trainer_weaponsmith", ("weapon_assembly", "weapon_experimentation")),
    ("crafting_armorsmith_advanced", "Armor Architect", "crafting", "crafting_armorsmith_master", "crafting_clothing_armor", "trainer_armorsmith", ("armor_assembly", "armor_experimentation", "armor_customization")),
    ("crafting_chef_advanced", "Gourmet Chef", "crafting", "crafting_chef_master", "crafting_food_general", "trainer_chef", ("food_assembly", "food_experimentation")),
    ("science_doctor_advanced", "Chief Medical Officer", "science", "science_doctor_master", "medical", "trainer_doctor", ("healing_wound_treatment", "healing_wound_speed", "medicine_assembly", "medicine_experimentation", "healing_ability")),
    ("combat_bountyhunter_advanced", "Mandalorian Hunter", "combat", "combat_bountyhunter_master", "bountyhunter", "trainer_bountyhunter", ("pistol_accuracy", "heavy_lightning_beam_accuracy", "carbine_accuracy")),
    ("combat_unarmed_advanced", "Echani Master", "combat", "combat_unarmed_master", "combat_meleespecialize_unarmed", "trainer_unarmed", ("unarmed_accuracy", "unarmed_speed", "unarmed_damage", "melee_defense", "ranged_defense")),
    ("combat_carbine_advanced", "Vanguard", "combat", "combat_carbine_master", "combat_rangedspecialize_carbine", "trainer_carbine", ("carbine_accuracy", "carbine_speed", "carbine_hit_while_moving", "counterattack", "ranged_defense")),
    ("combat_commando_advanced", "Shock Trooper", "combat", "combat_commando_master", "combat_rangedspecialize_heavy", "trainer_commando", ("heavy_flame_thrower_accuracy", "heavy_rifle_acid_accuracy", "thrown_accuracy", "heavy_rocket_launcher_accuracy", "ranged_defense")),
    ("combat_pistol_advanced", "Gunslinger", "combat", "combat_pistol_master", "combat_rangedspecialize_pistol", "trainer_pistol", ("pistol_accuracy", "pistol_speed", "dodge", "pistol_hit_while_moving", "melee_defense")),
    ("combat_rifleman_advanced", "Sniper", "combat", "combat_rifleman_master", "combat_rangedspecialize_rifle", "trainer_rifleman", ("rifle_accuracy", "rifle_speed", "block", "rifle_concealment_chance", "ranged_defense")),
    ("combat_1hsword_advanced", "Duelist", "combat", "combat_1hsword_master", "combat_meleespecialize_onehand", "trainer_1hsword", ("onehandmelee_accuracy", "onehandmelee_speed", "dodge", "melee_defense", "onehandmelee_toughness")),
    ("combat_2hsword_advanced", "Blademaster", "combat", "combat_2hsword_master", "combat_meleespecialize_twohand", "trainer_2hsword", ("twohandmelee_accuracy", "twohandmelee_speed", "counterattack", "melee_defense", "twohandmelee_toughness")),
    ("combat_polearm_advanced", "Lancer", "combat", "combat_polearm_master", "combat_meleespecialize_polearm", "trainer_polearm", ("polearm_accuracy", "polearm_speed", "block", "melee_defense", "polearm_toughness")),
    ("combat_smuggler_advanced", "Underworld Kingpin", "combat", "combat_smuggler_master", "slicing", "trainer_smuggler", ("spice_assembly", "spice_experimentation", "feign_death")),
    ("outdoors_ranger_advanced", "Pathfinder", "outdoors", "outdoors_ranger_master", "scout", "trainer_ranger", ("camp", "foraging", "creature_knowledge", "creature_harvesting", "private_areatrack")),
    ("outdoors_creaturehandler_advanced", "Beastmaster", "outdoors", "outdoors_creaturehandler_master", "creaturehandler", "trainer_creaturehandler", ("stored_pets", "keep_creature", "tame_level", "tame_aggro", "private_creature_training")),
    ("outdoors_bio_engineer_advanced", "Geneticist", "outdoors", "outdoors_bio_engineer_master", "crafting_bio_engineer_creature", "trainer_bioengineer", ("bio_engineer_assembly", "bio_engineer_experimentation", "dna_harvesting")),
    ("crafting_merchant_advanced", "Trade Baron", "crafting", "crafting_merchant_master", "merchant", "trainer_merchant", ("manage_vendor", "hiring", "vendor_item_limit", "shop_sign")),
    ("crafting_architect_advanced", "Master Builder", "crafting", "crafting_architect_master", "crafting_structure_general", "trainer_architect", ("structure_assembly", "structure_experimentation")),
    ("crafting_tailor_advanced", "Master Couturier", "crafting", "crafting_tailor_master", "crafting_clothing_general", "trainer_tailor", ("clothing_assembly", "clothing_experimentation", "clothing_customization")),
    ("social_politician_advanced", "Senator", "social", "social_politician_master", "", "trainer_politician", ("player_lots",)),
)

# Player-facing names for the four rows of every advanced profession. Each
# tier receives I-IV, making all sixteen branch boxes uniquely named without
# exposing the shared internal accuracy/speed/ability/support identifiers.
PROFESSION_BRANCH_NAMES = {
    "social_dancer_advanced": ("Mesmerising Motion", "Rhythmic Allure", "Stage Presence", "Crowd Enchantment"),
    "social_musician_advanced": ("Anthemic Performance", "Sonic Precision", "Improvised Virtuosity", "Galactic Renown"),
    "crafting_artisan_advanced": ("Deep-Core Surveying", "Resource Appraisal", "Prospecting Technique", "Frontier Extraction"),
    "crafting_droidengineer_advanced": ("Synthetic Cognition", "Precision Robotics", "Adaptive Chassis", "Droid Innovation"),
    "crafting_weaponsmith_advanced": ("Artificer's Insight", "Weapon Harmonisation", "Masterwork Construction", "Legendary Forging"),
    "crafting_armorsmith_advanced": ("Defensive Architecture", "Composite Engineering", "Armor Calibration", "Fortress Design"),
    "crafting_chef_advanced": ("Refined Palate", "Culinary Chemistry", "Galactic Cuisine", "Legendary Banquet"),
    "science_doctor_advanced": ("Advanced Diagnosis", "Trauma Mastery", "Clinical Innovation", "Medical Command"),
    "combat_bountyhunter_advanced": ("Quickdraw Doctrine", "Lightning Cannon Doctrine", "Carbine Doctrine", "Mandalorian Arsenal"),
    "combat_unarmed_advanced": ("Echani Precision", "Flowing Form", "Decisive Striking", "Inner Discipline"),
    "combat_carbine_advanced": ("Vanguard Marksmanship", "Mobile Fire", "Counteroffensive", "Frontline Discipline"),
    "combat_commando_advanced": ("Incendiary Assault", "Heavy Ordnance", "Shock Deployment", "Battlefield Supremacy"),
    "combat_pistol_advanced": ("Deadeye Draw", "Fanfire Technique", "Gunslinger's Evasion", "Frontier Legend"),
    "combat_rifleman_advanced": ("Long-Range Precision", "Concealed Position", "Patient Trigger", "One Perfect Shot"),
    "combat_1hsword_advanced": ("Duelist's Precision", "Riposte Form", "Measured Footwork", "Unbroken Guard"),
    "combat_2hsword_advanced": ("Crushing Momentum", "Sweeping Form", "Titan's Counter", "Blade Dominion"),
    "combat_polearm_advanced": ("Lancer's Reach", "Phalanx Form", "Impaling Counter", "Unyielding Line"),
    "combat_smuggler_advanced": ("Underworld Connections", "Contraband Expertise", "Criminal Misdirection", "Syndicate Control"),
    "outdoors_ranger_advanced": ("Pathfinder's Instinct", "Wilderness Lore", "Master Tracker", "Frontier Survival"),
    "outdoors_creaturehandler_advanced": ("Beast Affinity", "Pack Discipline", "Alpha Command", "Primal Bond"),
    "outdoors_bio_engineer_advanced": ("Genetic Analysis", "Genome Sculpting", "Adaptive Mutation", "Living Masterpiece"),
    "crafting_merchant_advanced": ("Commercial Insight", "Vendor Empire", "Market Influence", "Galactic Monopoly"),
    "crafting_architect_advanced": ("Structural Vision", "Advanced Engineering", "Monumental Design", "Builder's Legacy"),
    "crafting_tailor_advanced": ("Couturier's Eye", "Textile Artistry", "Bespoke Design", "Galactic Fashion"),
    "social_politician_advanced": ("Civic Authority", "Legislative Influence", "Planetary Administration", "Galactic Statesmanship"),
}

NOVICE_NAME_OVERRIDES = {
    "crafting_weaponsmith_advanced": "Artificer Initiate",
    "combat_unarmed_advanced": "Echani Initiate",
    "crafting_architect_advanced": "Master Builder Apprentice",
}

MASTER_NAME_OVERRIDES = {
    "crafting_weaponsmith_advanced": "Grand Master Artificer",
    "combat_unarmed_advanced": "Master of Echani Arts",
    "crafting_architect_advanced": "Grand Master Builder",
}


def unpack_chunks(data, start=0):
    chunks, offset = [], start
    while offset < len(data):
        tag = data[offset:offset + 4]
        size = struct.unpack_from(">I", data, offset + 4)[0]
        chunks.append((tag, data[offset + 8:offset + 8 + size]))
        offset += 8 + size
    if offset != len(data):
        raise ValueError("invalid IFF chunk boundary")
    return chunks


def pack_chunk(tag, payload):
    return tag + struct.pack(">I", len(payload)) + payload


def read_cstrings(data, offset=0):
    values = []
    while offset < len(data):
        end = data.index(0, offset)
        values.append(data[offset:end].decode("utf-8"))
        offset = end + 1
    return values


def parse_datatable(path):
    data = path.read_bytes()
    outer_tag, outer = unpack_chunks(data)[0]
    if outer_tag != b"FORM" or outer[:4] != b"DTII":
        raise ValueError("not a DTII IFF")
    form_tag, form = unpack_chunks(outer, 4)[0]
    if form_tag != b"FORM":
        raise ValueError("missing DTII version form")
    version = form[:4]
    chunks = dict(unpack_chunks(form, 4))
    column_count = struct.unpack_from("<I", chunks[b"COLS"])[0]
    columns = read_cstrings(chunks[b"COLS"], 4)
    types = read_cstrings(chunks[b"TYPE"])
    if len(columns) != column_count or len(types) != column_count:
        raise ValueError("invalid datatable columns")
    payload = chunks[b"ROWS"]
    count, offset = struct.unpack_from("<I", payload)[0], 4
    rows = []
    for _ in range(count):
        row = []
        for type_name in types:
            if type_name[0] == "s":
                end = payload.index(0, offset)
                row.append(payload[offset:end].decode("utf-8"))
                offset = end + 1
            elif type_name[0] == "f":
                row.append(struct.unpack_from("<f", payload, offset)[0]); offset += 4
            else:
                row.append(struct.unpack_from("<i", payload, offset)[0]); offset += 4
        rows.append(row)
    if offset != len(payload):
        raise ValueError("unparsed datatable row data")
    return version, chunks[b"COLS"], chunks[b"TYPE"], columns, types, rows


def write_datatable(path, version, cols_chunk, types_chunk, types, rows):
    payload = bytearray(struct.pack("<I", len(rows)))
    for row in rows:
        for type_name, value in zip(types, row):
            if type_name[0] == "s": payload.extend(str(value).encode() + b"\0")
            elif type_name[0] == "f": payload.extend(struct.pack("<f", float(value)))
            else: payload.extend(struct.pack("<i", int(value)))
    body = version + pack_chunk(b"COLS", cols_chunk) + pack_chunk(b"TYPE", types_chunk) + pack_chunk(b"ROWS", bytes(payload))
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(pack_chunk(b"FORM", b"DTII" + pack_chunk(b"FORM", body)))


def read_stf(path):
    data = path.read_bytes()
    magic, version, unknown, count = struct.unpack_from("<IBII", data, 0)
    if magic != 0xABCD: raise ValueError(f"invalid STF: {path}")
    offset, descriptions, keys = 13, {}, {}
    for _ in range(count):
        number, key, length = struct.unpack_from("<III", data, offset); offset += 12
        descriptions[number] = data[offset:offset + length * 2].decode("utf-16le")
        keys[number] = key; offset += length * 2
    names = {}
    for _ in range(count):
        number, length = struct.unpack_from("<II", data, offset); offset += 8
        names[number] = data[offset:offset + length].decode(); offset += length
    if offset != len(data): raise ValueError(f"unparsed STF data: {path}")
    return version, unknown, {names[n]: (n, descriptions[n], keys[n]) for n in names}


def write_stf(path, version, unknown, entries):
    ordered = sorted(entries.items(), key=lambda item: item[1][0])
    data = bytearray(struct.pack("<IBII", 0xABCD, version, unknown, len(ordered)))
    for _, (number, description, key) in ordered:
        encoded = description.encode("utf-16le")
        data.extend(struct.pack("<III", number, key, len(encoded) // 2)); data.extend(encoded)
    for name, (number, _, _) in ordered:
        encoded = name.encode(); data.extend(struct.pack("<II", number, len(encoded))); data.extend(encoded)
    path.parent.mkdir(parents=True, exist_ok=True); path.write_bytes(data)


def add_stf_entries(source_name, additions):
    version, unknown, entries = read_stf(STF_IN / source_name)
    next_id = max(number for number, _, _ in entries.values()) + 1
    for name, text in additions.items():
        if name in entries: raise ValueError(f"STF entry already exists: {name}")
        entries[name] = (next_id, text, 0xFFFFFFFF); next_id += 1
    write_stf(OUT / "string/en" / source_name, version, unknown, entries)


def split_total(mods, total):
    quotient, remainder = divmod(total, len(mods))
    return ",".join(f"{mod}={quotient + int(i < remainder)}" for i, mod in enumerate(mods))


def skill_keys(base):
    keys = [base, f"{base}_novice"]
    for branch in BRANCHES: keys.extend(f"{base}_{branch}_{tier:02d}" for tier in range(1, 5))
    return keys + [f"{base}_master"]


def build_skills(columns, types, rows):
    index = {name: i for i, name in enumerate(columns)}
    names = {row[index["NAME"]] for row in rows}
    existing_mods = set()
    for original in rows:
        for entry in str(original[index["SKILL_MODS"]]).split(","):
            if "=" in entry: existing_mods.add(entry.split("=", 1)[0])

    def make_row(name, parent, required="", cost=0, cap=0, mods="", title=0, profession=0, xp_type=""):
        result = ["" if type_name[0] == "s" else 0 for type_name in types]
        values = {"NAME": name, "PARENT": parent, "GRAPH_TYPE": 4, "IS_TITLE": title,
                  "IS_PROFESSION": profession, "POINTS_REQUIRED": 0, "SKILLS_REQUIRED_COUNT": 0,
                  "SKILLS_REQUIRED": required, "XP_TYPE": xp_type if cost else "", "XP_COST": cost,
                  "XP_CAP": cap, "SKILL_MODS": mods, "SEARCHABLE": 1, "ENDER": 0}
        for key, value in values.items(): result[index[key]] = value
        return result

    added, display, descriptions = [], {}, {}
    for base, label, parent, master, xp_type, _, mods in PROFESSIONS:
        duplicates = names.intersection(skill_keys(base))
        if duplicates: raise ValueError(f"advanced skills already present: {sorted(duplicates)}")
        missing = set(mods) - existing_mods - {"player_lots"}
        if missing: raise ValueError(f"{label} uses unknown skill mods: {sorted(missing)}")
        added.append(make_row(base, parent, profession=1))
        no_xp = base == "social_politician_advanced"
        added.append(make_row(f"{base}_novice", base, master, 0 if no_xp else 750_000, 0 if no_xp else 1_500_000,
                              split_total(mods[:min(3, len(mods))], 15), title=1, xp_type=xp_type))
        for branch_index, branch in enumerate(BRANCHES):
            previous = f"{base}_novice"
            branch_mod = mods[branch_index % len(mods)]
            for tier, (cost, cap) in enumerate(zip(COSTS, CAPS), 1):
                name = f"{base}_{branch}_{tier:02d}"
                added.append(make_row(name, base if tier == 1 else previous, previous,
                                      0 if no_xp else cost, 0 if no_xp else cap,
                                      f"{branch_mod}=10", title=int(tier == 4), xp_type=xp_type))
                previous = name
        required = ",".join(f"{base}_{branch}_04" for branch in BRANCHES)
        added.append(make_row(f"{base}_master", base, required, 0 if no_xp else 2_000_000, 0 if no_xp else 4_000_000,
                              split_total(mods, 50), title=1, xp_type=xp_type))

        display[base] = label
        display[f"{base}_novice"] = NOVICE_NAME_OVERRIDES.get(base, f"{label} Novice")
        display[f"{base}_master"] = MASTER_NAME_OVERRIDES.get(base, f"Master {label}")
        branch_labels = PROFESSION_BRANCH_NAMES[base]
        for branch, branch_label in zip(BRANCHES, branch_labels):
            for tier in range(1, 5): display[f"{base}_{branch}_{tier:02d}"] = f"{branch_label} {tier}"
        for key in skill_keys(base):
            descriptions[key] = f"Advanced {label} training using established skills and techniques."
    return rows + added, display, descriptions


def validate(columns, rows, original_count, display):
    idx = {name: i for i, name in enumerate(columns)}
    added = rows[original_count:]
    assert len(added) == len(PROFESSIONS) * 19 and len(display) == len(PROFESSIONS) * 19
    by_name = {row[idx["NAME"]]: row for row in added}
    for base, _, _, master, _, _, _ in PROFESSIONS:
        learnable = [by_name[key] for key in skill_keys(base)[1:]]
        assert by_name[f"{base}_novice"][idx["SKILLS_REQUIRED"]] == master
        assert all(row[idx["POINTS_REQUIRED"]] == 0 for row in learnable)
        assert all(not row[idx["COMMANDS"]] and not row[idx["SCHEMATICS_GRANTED"]] for row in learnable)
        assert sum(sum(int(item.split("=")[1]) for item in row[idx["SKILL_MODS"]].split(",")) for row in learnable) == 225
        if base == "social_politician_advanced":
            assert all(row[idx["XP_COST"]] == 0 and row[idx["XP_CAP"]] == 0 and row[idx["XP_TYPE"]] == "" for row in learnable)


def main():
    version, cols, type_chunk, columns, types, original = parse_datatable(SKILLS_IN)
    rows, display, descriptions = build_skills(columns, types, original)
    validate(columns, rows, len(original), display)
    write_datatable(OUT / "datatables/skill/skills.iff", version, cols, type_chunk, types, rows)
    add_stf_entries("skl_n.stf", display)
    add_stf_entries("skl_d.stf", descriptions)
    add_stf_entries("skl_t.stf", display)
    print(f"Built {len(PROFESSIONS)} advanced professions, {len(PROFESSIONS) * 18} learnable boxes")
    print(f"Output: {OUT}")


if __name__ == "__main__":
    main()
