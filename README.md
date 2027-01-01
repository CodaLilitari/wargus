# About Wargus

![Build Status](https://github.com/Wargus/wargus/actions/workflows/build.yml/badge.svg)

<img src="./ico_alt.svg" width="200" align="right" />

Wargus is a Warcraft 2 mod that allows you to play Warcraft 2 with the Stratagus engine.
The game looks and sounds exactly like Warcraft 2.
The gameplay is very close to Warcraft 2's gameplay, with slight enhancements more similar to Starcraft.
You can find more details on Wargus at [stratagus.com](https://stratagus.com).

### Optional picture controls

With the matching SDL3 build of Stratagus, open **Options → Video Options**.
Start with **Classic pixels** for the original look. Try **Crisp pixel art**
if pixels look uneven when your window size falls between whole multiples of
the game resolution. **Smooth** blends neighboring pixels. Color profiles,
integer scaling, VSync, scanlines and movie aspect correction can be changed
independently. Scanlines appear at 2× scale or higher.

For a larger window with the same field of view, choose **Window on next
launch** and select **2x** or **Largest whole size**. A saved zoom is limited
by the desktop work area. The `-W` command-line option overrides it.

**Preview** applies picture settings for comparison. **Cancel** restores the
previous image. **OK** saves your choices. A renderer change takes effect
the next time you launch. For an in-game comparison press **F5**, choose
**Picture** and leave the map visible beside the panel. The renderer and
game resolution stay fixed during play. Engines without the new display API
use the existing video menu.

### Local media packs

The companion `stratagus-pack` tool can prepare **2× sprites and tiles**,
**48 kHz sound effects and voices** and **2× cinematics** from an existing
installation. See the [build recipe](recipes/README.md). Enable each group
separately under **Video Options → Media**. The game defaults to the original
files. Keep your generated packs outside the repository.

### Downloads

Every release of Wargus comes with a Windows installer, a macOS `dmg` and a Linux AppImage:

- [Latest stable release](https://github.com/Wargus/wargus/releases/latest)
- [Latest unstable build](https://github.com/Wargus/wargus/releases/tag/master-builds)

### Extracting data for macOS

In order to play Wargus on macOS you first need to extract the game data from your Warcraft 2 installer. The built-in extractor tool is currently not working correctly, but you can use
[this third-party script](https://github.com/shinra-electric/Stratagus-Data-Extractor-Script) for now. <br>

Run the script in the same folder as your game data and the Wargus app. 

It will not be needed in the future when all the bugs are fixed. 

### Join the community
[![Join the chat at https://gitter.im/Wargus](https://badges.gitter.im/Join%20Chat.svg)](https://gitter.im/Wargus?utm_source=badge&utm_medium=badge&utm_campaign=pr-badge&utm_content=badge)

[![Discord](https://img.shields.io/discord/780082494447288340?style=flat-square&logo=discord&label=discord)](https://discord.gg/dQGxaw3QfB)

### Translations:
To help with translations, visit these pages:
* Engine strings: https://poeditor.com/join/project?hash=BVo8MAZuys
* Game strings: https://poeditor.com/join/project?hash=7myZPTmcqq
