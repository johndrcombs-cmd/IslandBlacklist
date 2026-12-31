# IslandBlacklist · Crab Champions

Choose upgrades you don't want to see, and stop them from appearing as loot in your runs. Works in solo play or as the **host**.

**Version:** 0.1.0 alpha

**Co-authors:** [johndrcombs-cmd](https://github.com/johndrcombs-cmd) and **Hermes Agent** (AI co-author) · [Report a bug](https://github.com/johndrcombs-cmd/IslandBlacklist/issues)

[Download the v0.1.0 alpha Vortex ZIP](https://github.com/johndrcombs-cmd/IslandBlacklist/releases/download/v0.1.0-alpha/IslandBlacklist-0.1.0-alpha-Vortex.zip)

## Install

Install [UE4SS for Crab Champions](https://www.nexusmods.com/crabchampions/mods/39) first. The loader is not bundled.

**Vortex:** Close the game. In your Crab Champions profile, choose **Install From File** and select `IslandBlacklist-0.1.0-alpha-Vortex.zip`, not GitHub's source archive. Enable it and deploy. If prompted for the mod type, use **Engine Injector**.

**Manual:**

1. Close the game.
2. Download the ZIP above and extract it.
3. Copy the `CrabChampions` folder into the folder containing `CrabChampions.exe`.
4. Check that `CrabChampions/Binaries/Win64/ue4ss/Mods/IslandBlacklist/` contains `enabled.txt` and `Scripts/main.lua`.

`vortex_override_instructions.json` is for Vortex only.

To remove the mod, disable it in Vortex and deploy. For a manual install, delete just the `IslandBlacklist` folder and leave the shared loader in place.

## Use it

1. On your Home Island, press **Ctrl + F3** to open the menu.
2. Search or filter by type and rarity, then click an item to block or unblock it.
3. Pick one of the three sets, then choose **Apply & close**. All three sets are saved, but only the selected one is used.

The menu is locked once you leave the Home Island.

## Slots

You start with 10 block slots and can unlock up to 40. Slots unlock permanently as you spend keys at the Home Island key totem. You keep the totem's loot and pay nothing extra.

| Slots | Keys per slot |
| --- | --- |
| 11-15 | 3 |
| 16-20 | 5 |
| 21-25 | 10 |
| 26-30 | 20 |
| 31-40 | 30 |

A set can't block so many items that a reward pool runs short: up to three base items must stay available in each pool.

## What it changes

Blocked items have their spawn weight set to zero in memory during a run, and the original weights are put back on the Home Island. Game files and game saves are not edited. Your sets and slot progress are kept in `IslandBlacklist.a` and `IslandBlacklist.b` under `%LOCALAPPDATA%\CrabChampions\Saved\Config\`.

## Troubleshooting

Check `ue4ss/UE4SS.log` for lines starting with `[IslandBlacklist]`. For bug reports, include the game version, whether you were solo or hosting, and the relevant log lines. Remove private information before sharing.
