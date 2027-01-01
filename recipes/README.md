# Build a local Wargus media pack

Use extracted game data from your own installation and a build of Stratagus
that includes `stratagus-pack`. The source tree includes only the recipe.
The program reads local files and writes to a new folder. It never downloads
game data or models. Keep the source files and generated media private.

## Build and check

For example, in PowerShell, use the actual directories for your installation,
profile and tools. The recipe is next to this file.

```powershell
$data = 'C:\Games\Wargus\data'
$profileRoot = 'C:\Games\Wargus\profile'
$pack = Join-Path $profileRoot 'packs\hd-v1'
$recipe = Join-Path $data 'recipes\hd-v1.properties'
$tool = Join-Path $data 'stratagus-pack.exe'
& $tool --data $data --output $pack --recipe $recipe --ffmpeg 'C:\Tools\ffmpeg.exe'
& $tool --data $data --output $pack --verify
& (Join-Path $data 'stratagus.exe') -d $data -u $profileRoot -v 640x480 -W 1280x960
```

If working from this checkout, supply `recipes/hd-v1.properties` directly.
For a build without movies, replace the FFmpeg argument with
`--textures --sounds`. Any combination of `--textures`, `--sounds` and
`--movies` selects just those groups. With no group flags the tool builds all
available groups. Movies require a local FFmpeg executable with the
`libtheora` encoder and a build of the tool with Ogg support.

From a POSIX shell with both executables on the path, a two-group build
from the Wargus source directory looks like this.

```sh
data="$HOME/Games/Wargus/data"
profile="$HOME/Games/Wargus/profile"
pack="$profile/packs/hd-v1"
stratagus-pack --data "$data" --output "$pack" --recipe recipes/hd-v1.properties --textures --sounds
stratagus-pack --data "$data" --output "$pack" --verify
stratagus -d "$data" -u "$profile" -v 640x480 -W 1280x960
```

## Compare and revert

1. Open **Options → Video Options → Media**. Choose the installed groups
   and click **Done**, then **OK** in Video Options. Cancel in Video Options
   discards the draft.
2. Restart. Use a window larger than the logical game resolution to see
   the additional sprite samples. Integer scaling at 2× is a good first test.
3. To compare, launch with `-H off`. To use a different pack add
   `-H "path/to/pack"`. A path selects a pack. The checkboxes still control
   which groups are used.
4. To return to the original assets, clear the checkboxes, click **Done**
   and **OK**, and restart. You can keep the pack for later.

## Recipe and limitations

| Group | Inputs | Processing |
| --- | --- | --- |
| Textures | PNG files under `graphics/` | Scale2x doubles both dimensions. Indexed images keep their palette and transparency. Eligible indexed draws use the current player colors. |
| Sounds | WAV and gzipped WAV under `sounds/` and `campaigns/` | Resample to 48 kHz, 16-bit PCM. Preserve the number of channels and duration to the nearest sample. Includes briefings. |
| Movies | Theora Ogg video under `videos/` | Double both dimensions with Lanczos interpolation, retain the frame rate and copy the compressed audio. |

The recipe interpolates existing details. It cannot recover missing frequencies
or recreate detail lost in the original recording. Music, scripts, saves and
maps stay in their normal locations. The game keeps its original tile grid,
hit tests and sprite dimensions. Unsupported draws use the base picture.
A pack from another edition may contain different files.

A successful build writes `media-v1.tsv` and verifies the listed inputs and
outputs before renaming the temporary directory. The tool refuses to
overwrite a pack. For updates use a new folder and test it with `-H`.
After an interrupted build, the unfinished `.building-…` folder is separate
from the installed pack. A source or output mismatch makes the engine use
the original for that entry. Run `--verify` to check the entire index.
