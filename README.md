# Speed Slider

A Skyrim Special Edition / Anniversary Edition mod: press a hotkey and a Wait menu
style window opens where you drag a bar to set your running speed (SpeedMult).
It does what the console command `player.setav speedmult <value>` does, without the
console.

![Header](docs/SpeedSlider_Header_1920x400.png)

## Features
- Wait menu style window with a draggable bar
- Keyboard: A / D or Left / Right arrows step the value; E apply, R reset to 100, Tab cancel
- Gamepad: Left / Right adjust, A apply, X reset, B cancel
- MCM (SkyUI): language (English default, Turkish), hotkey (default X), minimum and
  maximum speed (default 100 to 500), step type (unit, default 50, or percent of range)
- Opens only while moving around freely: not in menus, dialogue, crafting stations or
  other furniture
- No SKSE DLL, ESL flagged plugin

## Requirements
- [SKSE64](https://www.nexusmods.com/skyrimspecialedition/mods/30379)
- [SkyUI](https://www.nexusmods.com/skyrimspecialedition/mods/12604)

## Install
Download from Nexus Mods and install with Vortex or MO2, or copy the contents of
`Data/` into your game's Data folder.

## Repository layout
| Path | Content |
|---|---|
| `Data/` | Built mod files (ESP, compiled script, window SWF, fomod info, README) |
| `src/Scripts/SpeedSliderConfig.psc` | Papyrus source (quest script, extends SKI_ConfigBase) |
| `src/Interface/speedslider_frame1.as` | ActionScript 2 source of the slider window |
| `tools/` | Build scripts: Papyrus compile (Caprica), SWF build (JPEXS FFDec), ESP generator, packager |
| `docs/` | Nexus page texts, header image, screenshots |

## Building
The mod is built on Linux with a patched build of the open source Caprica Papyrus
compiler and JPEXS Free Flash Decompiler; the toolchain setup lives in the
`skyrim-mod-creator` skill. With the toolchain in `/tmp/skyrim-toolchain`:

```bash
export TC=/tmp/skyrim-toolchain
bash tools/compile_papyrus.sh out/Scripts ibexinlowlands src/Scripts/SpeedSliderConfig.psc
bash tools/build_swf.sh src/Interface/speedslider_frame1.as out/Interface/SpeedSlider/speedslider.swf
python3 tools/make_esp.py tools/esp_spec.json out/SpeedSlider.esp
python3 tools/package_mod.py out SpeedSlider.zip --name "Speed Slider" --version 1.0.4 --author ibexinlowlands
```

## Credits
- SKSE team (custom menu and UI functions)
- schlangster and the SkyUI team (MCM API)
- Caprica (MIT) and JPEXS Free Flash Decompiler, used as build tools

## AI disclosure
The script, the window and the plugin were generated with an AI assistant (Claude by
Anthropic), designed, directed and tested in game by the author.

## Changelog
- 1.0.4: New defaults: hotkey X, step 50 units
- 1.0.3: Window only opens while moving around freely
- 1.0.2: Default language English
- 1.0.1: A / Left arrow / gamepad Left now decrease the value
- 1.0.0: First release

## Author
ibexinlowlands on Nexus Mods. All rights reserved unless stated otherwise; see the
Nexus page for permissions.
