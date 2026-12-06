# HK-47 loadout

HK Model 47 uses the normal Core3 executable. No HK-47 launch flags, wrapper or alternate server binary are required. Build from source and regenerate the generated IDL code with the regular build.

The normal droid recipe and loot-schematic template are already registered. The HK-47 draft adds optional Weapon and Armour equipment slots; the ten-slot layout keeps one defensive module socket. Gear requires a fitted combat module. Practice and factory production of these custom loadouts are not supported. The finished deed carries the equipment profile and grants 4,500 each in Health, Action and Mind to the new pet. Other droid deeds retain their native stats.

## Assets and rollout

The Git commit supplies server source and uses the existing HK-47 Lua registrations. Game archives are separate:

- Server: the six HK-47 shared IFFs from the HK-47 Rebuild R01 package. The release TRE must preserve the destination's active object CRC table and add the HK-47 entries. Do not use a Test Centre CRC table as a replacement for Live's table. Retain the installed HK-47 STF name entry used by the Lua templates.
- Client: the HK-47 model archive, the existing HK name strings, and `ghosts_droid_loadout` STF labels (included in the tested HK-47 client archive). Merge entries with the destination asset baseline if the archives overlap existing client strings. Do not replace the character-select STF or other custom entries with a different environment's baseline.

Before installing a Live build, prove the exact build and matching asset set on Test Centre with no launch flags. Check empty and fitted Combat Module, both slots, item removal, normal craft completion, full inventory and cancellation without donor loss, trade then redeem, 4,500 HAM, all nine resistance values, and weapon stats after recall and restart. Test save interruption with disposable data before releasing to Live; donor deletion and deed delivery must not cause loss or duplication. Keep the prior executable and matching assets for rollback. Do not copy a database or config from Test Centre onto Live.
