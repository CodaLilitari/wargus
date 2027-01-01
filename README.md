# Wargus · Coda Preview 5

**[Download Wargus for Windows x64](https://github.com/CodaLilitari/wargus/releases/download/coda-preview-5/Wargus-Coda-Preview-5-Windows-x64.zip)** · [Release notes and checksums](https://github.com/CodaLilitari/wargus/releases/tag/coda-preview-5) · [Installation and troubleshooting](doc/CodaPreview5.md)

This independent preview updates an existing Wargus installation. You need a working extraction from your own Warcraft II game. The ZIP includes the matching SDL3 build of Stratagus. Your game data, music and any media packs you generate stay on your machine.

1. Make a new folder. Copy your extracted files into its `data` subfolder. Look for `data/scripts/wc2-config.lua`.
2. Extract the ZIP **last** into the new parent folder. Merge the folders and replace files in this copy.
3. Run **Play Wargus.cmd**. For a graphics fallback, run **Play Wargus - Software.cmd**.

In a match, open **Options (F5) → Picture** to compare filters and colors. For 2× sprites and movies or 48 kHz audio, follow the [local media recipe](https://github.com/CodaLilitari/wargus/blob/coda-preview-5/recipes/README.md).

The [tagged game scripts](https://github.com/CodaLilitari/wargus/tree/coda-preview-5) go with the [tagged engine](https://github.com/CodaLilitari/stratagus/tree/coda-preview-5). The default branch keeps the upstream code baseline with these fork notes. Use the tags to build Preview 5.

In **Preview 5**, AI workers can retry interrupted builds. Land Attack also limits planned expansions and barracks. [Automatic updates](https://github.com/CodaLilitari/wargus/blob/coda-preview-5/tools/coda-update/README.md) are off by default. Open **Manage Updates.cmd** to opt in, check once or roll back.

---

## Upstream Wargus

![Build Status](https://github.com/Wargus/wargus/actions/workflows/build.yml/badge.svg)

<img src="./ico_alt.svg" width="200" align="right" />

Wargus is a Warcraft 2 mod that allows you to play Warcraft 2 with the Stratagus engine.
The game looks and sounds exactly like Warcraft 2.
The gameplay is very close to Warcraft 2's gameplay, with slight enhancements more similar to Starcraft.
You can find more details on Wargus at [stratagus.com](https://stratagus.com).

### Upstream downloads

See the original project for its available platforms and packages.

- [Latest stable release](https://github.com/Wargus/wargus/releases/latest)
- [Latest unstable build](https://github.com/Wargus/wargus/releases/tag/master-builds)

### Upstream macOS extraction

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
