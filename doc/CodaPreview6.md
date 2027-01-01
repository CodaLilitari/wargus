# Playing Wargus Coda Preview 6

[Windows download and release notes](https://github.com/CodaLilitari/wargus/releases/tag/coda-preview-6) · [Engine build instructions](https://github.com/CodaLilitari/stratagus/blob/coda-preview-6/doc/SDL3.md)

## Which download do I need?

| Starting point | Next step |
| --- | --- |
| You already play Wargus | Use the Wargus Windows x64 ZIP. It includes Stratagus, its MIDI helper, the pack builder, the updated scripts and two conversion tools. |
| You have a disc, an ISO or a Warcraft II installation | First make a working Wargus extraction from your own game. From the unpacked ZIP folder, run `.\tools\wartool.exe --help` for supported archive directories and conversion flags. A raw disc image cannot be passed to the launcher. |
| You want to compile the preview | Use the two `coda-preview-6` tags. The source kit in the release includes build instructions, dependency references and patches against the upstream commits. |

Preview 6 is an independent Windows x64 build. It includes changes to save and load behavior, campaign difficulty, vision, skirmish settings, multiplayer and Battle.net Edition imports. The changes to **For the Motherland** include [zzam’s contribution](https://github.com/Wargus/wargus/pull/536).

## Install without disturbing your existing game

1. Create a writable folder such as `C:\Games\Wargus-Preview6`. Create a folder named `data` inside it.
2. Copy the contents of the directory that contains your existing `scripts`, `graphics` and `maps` folders into the new `data` folder. Keep a separate copy of your old profile and saves.
3. Extract the Wargus ZIP into `Wargus-Preview6`. Allow it to merge the two `data` folders and replace files in this new copy. If you copy your old scripts over the preview scripts afterwards, the new menus can disappear.
4. Check your folder layout, then double-click **Play Wargus.cmd**.

~~~text
Wargus-Preview6/
  Play Wargus.cmd
  Play Wargus - Software.cmd
  Manage Updates.cmd
  START-HERE.md
  data/
    stratagus.exe
    stratagus-pack.exe
    scripts/
      stratagus.lua
      wc2-config.lua
    graphics/
    maps/
    recipes/
      hd-v1.properties
  profile/
    wc2/
      preferences.lua
~~~

The extraction supplies `wc2-config.lua` and game data. If that file is missing, look for a second nested `data` folder or an incomplete extraction. Keep generated configuration from the same edition as your maps and graphics.

## What changed in Preview 6

- **Scouting and trees.** If you see a tree fall, its tile changes on the minimap. A clearing hidden by fog appears when you scout it. Opening the map from a save follows the same visibility rules.
- **Building clicks.** Small drags can select one building. An exact hit on a worker still wins over the narrow edge of an adjacent building. The engine reads the button position even if there was no previous mouse movement.
- **Skirmish AI.** With the paired Wargus scripts, a Castle requires Stables, a Blacksmith and an Elven Lumber Mill. A Fortress requires an Ogre Mound, a Blacksmith and a Troll Lumber Mill. The computer can retry an upgrade when the last requirement is ready. Campaigns keep their existing setup.
- **Loading a save.** The engine restores the match rules recorded in the save. Use a new skirmish to try the stricter checks. Existing upgrades stay in place.

## Construction and saves

In a fresh **Custom Game**, choose **Land Attack** on **Normal**. The plan aims for two halls including the starting base and two barracks. With two completed halls it can request a third barracks later. Upgraded halls count. Long harvesting routes can still trigger extra depots.

If a worker loses its build order before placing a foundation, the AI can retry. An old save can still contain a stalled order. Load a save from before the interruption or start a fresh game. Keep multiplayer peers on matching previews.

## Optional updates and rollback

From Preview 5, choose **4** below to update once. From Preview 4 or earlier, install Preview 6 manually in a fresh folder. The Wargus package updates the game and the engine together. Close the game and open **Manage Updates.cmd** in the installation folder.

| Menu choice | What happens |
| --- | --- |
| **1** | Enable automatic updates for this folder. The included launchers check GitHub for a newer Coda preview before play. |
| **2** | Turn automatic updates off. This is the default for new installations. |
| **3** | Check for a new version without installing it. |
| **4** | Update once. |
| **5** | Restore the last version saved by the updater and disable automatic updates. |

Running the engine directly skips the check. The helper verifies the ZIP signature and managed files, preserves profiles and media, and stops if a managed file has local edits. It needs .NET Framework 4.8 or newer and a writable local folder. The executables have no Authenticode signature.

[Update instructions and public key](https://github.com/CodaLilitari/wargus/blob/coda-preview-6/tools/coda-update/README.md) · [Previous release](https://github.com/CodaLilitari/wargus/releases/tag/coda-preview-5)

## Choose the look

Start with **Options → Video Options**. The initial profile uses a 960 × 720 window and automatic renderer selection. For a larger view of the same area, try 640 × 480 with **Window on next launch → 2x**. Increasing the game resolution fits more of the map into view. Increasing the window scale enlarges the same area.

**Preview** temporarily applies changes. **Cancel** restores the previous picture. **OK** saves it. In the game menu, choose **Options (F5) → Picture** to compare filtering, colors and scanlines without leaving the match. Scanlines need at least 2× scale. Compatible GL shaders require OpenGL. Restart after selecting a new renderer.

## Build optional media

Run these PowerShell commands from the folder containing **Play Wargus.cmd**. This example builds only graphics, sound effects and voices. Start with a new output folder. The tool refuses to overwrite an existing pack.

~~~powershell
$pack = ".\profile\packs\hd-v1"
.\data\stratagus-pack.exe --data .\data --output $pack --recipe .\data\recipes\hd-v1.properties --textures --sounds
.\data\stratagus-pack.exe --data .\data --output $pack --verify
~~~

For a pack that also includes movies, follow the [full recipe](https://github.com/CodaLilitari/wargus/blob/coda-preview-6/recipes/README.md) with a local FFmpeg build that supports libtheora. Choose the desired groups in **Video Options → Media**, select **Done**, then confirm **OK** in Video Options. Restart. Original media remains the default and provides fallback for missing or changed files. These conversions interpolate existing material. Keep your media private.

## If something goes wrong

- **Blank screen or graphics crash.** Close the game and try **Play Wargus - Software.cmd**. Then try the Direct3D 11 launcher. OpenGL, Vulkan and Direct3D 12 availability depends on your driver.
- **Missing options.** Check that the matching engine and scripts were extracted together, and that the launcher is running from the new folder.
- **Pack appears inactive.** Verify the pack against the same data, confirm the parent dialog and restart. Try a 2× window for indexed detail. Some draws intentionally use the original pixels.
- **Multiplayer issues.** Use the same game scripts, engine build and map on every peer. Mixed builds and a complete campaign playthrough remain unverified.

For a useful report, include the game edition, map or mission, renderer, settings and shortest sequence of actions that reproduces the issue. Inspect log excerpts for private details. Leave game files and generated packs off public reports.
