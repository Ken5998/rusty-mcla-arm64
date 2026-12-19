# rusty-mcla-arm64

*Midnight Club: Los Angeles* (Xbox 360, 2008) natively on ARM64 Linux
handhelds such as the Retroid Pocket 6 with ArmadaOS, through
[Rusty MCLA](https://github.com/holdmysocks/rusty-mcla), the unofficial PC
port written in Rust. Rusty MCLA is not an emulator or a recompilation: it is
a new engine that reads the game's data from your own disc and draws with
wgpu, which on Linux means Vulkan, straight onto the handheld's Turnip driver.
A launcher installs the ARM64 build of the game from this repository's
releases, builds the game data from your disc with the game's own install
tool and adds the game to Steam, like the launchers of
[pinyon-shift-arm64](https://github.com/Ken5998/pinyon-shift-arm64) and
[road-trip-arm64](https://github.com/Ken5998/road-trip-arm64).

**Status:** Rusty MCLA is in early development upstream (Windows only so far)
and this is its ARM64 Linux build, played on a Retroid Pocket 6 (Adreno 740,
ArmadaOS) at about 30 fps in 1280x720. CI builds it on an ARM64 runner and
checks in Fedora 44 (the base of ArmadaOS) that it finds every library, opens
a Vulkan window and that a real install gets ffmpeg with the Xbox audio
decoders. Expect the bugs upstream lists, and report ARM64-only ones here.

This repository holds scripts, six patches and the launcher. Releases carry the
ARM64 build of the game (GPL-3.0, with its source), never any game data: the
game data is built on the handheld from your disc, and none may be published
here.

## On x86_64 handhelds (Steam Deck, ROG Ally, Legion Go)

Upstream Rusty MCLA ships only for Windows, and its launcher needs WebView2,
which Proton does not have. Since launcher 0.3.2 the releases carry the same
Linux build for x86_64 too: `RustyMCLA-Launcher-linux-x86_64.tar.gz` and
`RustyMCLA-game-linux-x86_64.tar.gz`, built on an x86_64 runner and checked
in Fedora 44 like the ARM64 one. On SteamOS or Bazzite the steps below are the
same with the x86_64 launcher: no Proton, the game runs natively on the
handheld's Vulkan driver (RADV). SteamOS has `git`, `python3`, `curl` and
`tar` already. 1920x1080 is affordable there; the Adreno-only notes below
(UBWC, GPU preemption) do not apply.

## What you need

- Your own Xbox 360 disc image (`.iso`) of *Midnight Club: Los Angeles,
  Complete Edition (USA, Europe)*.
- About 16 GB free for the game data (13.7 GB once built).
- `git`, `python3`, `curl` and `tar` on the handheld, as ArmadaOS has.

## With the launcher

![The launcher with the disc image found in ROMs](docs/launcher-setup.png)

1. In Desktop Mode, download `RustyMCLA-Launcher-linux-arm64.tar.gz`
   (`RustyMCLA-Launcher-linux-x86_64.tar.gz` on a Steam Deck or ROG Ally) from
   [Releases](https://github.com/Ken5998/rusty-mcla-arm64/releases/latest)
   and unpack it.
2. Start `RustyMCLA/rusty-mcla-launcher`. It looks for Xbox 360 disc images in
   your home folder, Downloads, ROM and emulation folders and SD cards;
   **Browse...** picks others.
3. Choose the resolution and the frame rate cap, then press **Install**. It
   fetches this repository's scripts and runs `scripts/install.sh` (below):
   the game build and ffmpeg download, then the game data is built from your
   disc, with its progress on the bar; **Details** shows the output. Keep the
   handheld on the charger. When it is done, **Midnight Club: Los Angeles** is
   in the Steam library.

![The launcher after the game was added to Steam, with its details](docs/launcher-ready.png)

**Update** gets the newest build of the game from the releases, checks the
game data and applies changed settings. The launcher's log is
`~/.local/share/RustyMCLA-arm64/launcher.log`.

## From a terminal

In Desktop Mode:

```bash
git clone https://github.com/Ken5998/rusty-mcla-arm64
rusty-mcla-arm64/scripts/install.sh "/path/to/Midnight Club - Los Angeles.iso"
```

Everything goes to `~/.local/share/RustyMCLA-arm64`, the folder the launcher
uses too. Run it again with `-` for the disc to update the game and rewrite
the settings while keeping the disc and the data:

```bash
MCLA_RESOLUTION=1600x900 rusty-mcla-arm64/scripts/install.sh -
```

| Variable | Default | What it does |
| --- | --- | --- |
| `MCLA_RESOLUTION` | `1280x720` | The game's window. 1280x720 is the Xbox 360's own resolution and gives the most frames per second; Steam's Game Mode scales the window to the screen. |
| `MCLA_WINDOW_MODE` | `windowed` | `windowed`, `borderless` (full screen at the screen's resolution) or `fullscreen`. |
| `MCLA_FPS_CAP` | `60` | The frame rate cap, `0` for none (vsync stays on). |
| `MCLA_RENDER_SCALE` | `1` | The scene's size in the window, `0.5` to `1`: lower is faster, the HUD and overlays such as MangoHud keep the window's sharpness (the game's own menu offers only 100 % and up). |
| `MCLA_ADD_TO_STEAM` | `0` | `1` adds the game to Steam at the end (`scripts/add-to-steam.sh` does it later). |
| `MCLA_ARTWORK` | `0` | `1` draws Steam artwork from two screenshots of the game (a few minutes). |

The game starts with `~/.local/share/RustyMCLA-arm64/game/mcla.sh`.

## Playing

Start the game from Steam: on ArmadaOS the handheld's controls reach a game
only when Steam launches it. Steam adds it as a non-Steam game (native, no
Proton), without artwork: pick it with SteamGridDB (the Decky plugin), and an
Update keeps what you picked. With `MCLA_ARTWORK=1` the install draws its own
instead: the game takes two screenshots of itself from your data and
`steam-art` lays the title over them.
With Decky Loader installed the entry goes in through Steam itself, as a
Decky plugin adds one, at once and with no restart (through the debugging
port Decky opens, 127.0.0.1:8080). Without Decky, Steam is closed for a moment
and started again, since it would otherwise overwrite the new entry (in
SteamOS's Game Mode it starts again by itself).

- **Settings the install writes** into the game's own
  `~/.local/share/RustyMCLA/settings.toml`: the window mode and size, vsync,
  the frame rate cap and the data folder, and anti-aliasing off when the file
  does not set it yet (the game's own default, ORIGINAL, draws the scene with
  2 to 4 samples). Everything else stays as the game has it, with its saves
  and logs in the same folder.
- **Render scale** (the launcher's row, `MCLA_RENDER_SCALE`): below 100 % the
  scene is drawn at fewer pixels while the HUD, the menus and MangoHud stay at
  the window's size. 1920x1080 at 67 % costs about what 1280x720 does, with
  a sharp HUD. Shadows (OPTIONS > PERFORMANCE) are the next most costly thing
  on the Adreno.
- **Resolution:** 1280x720 is the lightest. Alt+Enter cycles the game between
  a window, borderless and full screen.
- **Speed on Adreno GPUs:** since 0.2x upstream draws the city's, the cars'
  and the props' opaque batches with one program per material
  (`MCLA_MODE_PIPES=0` turns it off), built behind the loading, which is what
  this port's own per-material city programs did before; the port no longer
  carries its own version. The game also prepares the
  next frame while the GPU draws the last one instead of waiting for the
  desktop to show each frame first; `MCLA_PRESENT_NOTIFY=1` waits as
  upstream does.
- **Overlay flicker:** with Turnip's UBWC compression on, MangoHud and Steam's
  side menus flicker in square tiles over this game even with the kernel
  option below, so the start script sets `TU_DEBUG=noubwc`; it costs next to
  nothing here (30-37 fps either way). `MCLA_UBWC=1 %command%` in Steam's
  launch options keeps the compression. If they still flicker, the launcher's
  **Turn it off** button adds the kernel option `msm.enable_preemption=0`
  (undo with `sudo rpm-ostree kargs --delete=msm.enable_preemption=0`).

## What is here

| Path | What it does |
| --- | --- |
| `upstream.json` | The Rusty MCLA commit the build is made from, and the Rust version. |
| `patches/` | Changes to Rusty MCLA for ARM64 Linux: SDL (used only for game pads) builds without X11 or Wayland; the city's programs built once per material, which Adreno GPUs need, those drawn before built at start; frames prepared while the GPU draws; game logs that stop growing at 64 MB; the pad's A answers the prompts over the drive (save boxes, tutorials) as Enter does; the 3-2-1-GO shows in a series' later races too. |
| `scripts/build-game.sh [OUT]` | Builds `mcla` (the game), `mcla-tool` (its install tool) and `steam-art`, and packs them with the patched source for a release. |
| `scripts/install.sh DISC\|- [DIR]` | Downloads the game build and ffmpeg ([BtbN/FFmpeg-Builds](https://github.com/BtbN/FFmpeg-Builds), checked against its SHA-256), builds the game data with `mcla-tool install`, writes the settings and `game/mcla.sh`, and with `MCLA_ARTWORK=1` draws the artwork. |
| `scripts/rebase-upstream.sh TAG` | Moves `patches/` onto a newer Rusty MCLA release and records it in `upstream.json`; stops and names the patch when one no longer applies. |
| `scripts/configure.py` | Sets keys of the game's `settings.toml`, keeping the rest. |
| `scripts/artwork.sh [DIR]`, `tools/steam-art/` | The game's screenshots and the artwork drawn over them. |
| `scripts/add-to-steam.sh [DIR]` | Adds the game to Steam (`scripts/add-to-steam.py` writes the entry; images already in Steam are kept). |
| `launcher/` | The launcher window (Rust, egui): runs `scripts/install.sh` from a fresh copy of this repository, then plays the game or adds it to Steam. |
| `tests/` | The install with a stand-in game build, and the Steam entry against a made-up Steam folder. |
| `.github/workflows/ci.yml` | The ARM64 and x86_64 builds, their checks in Fedora 44 and the launcher, each on a runner of its CPU. |
| `.github/workflows/release.yml` | Publishes the launcher and the game build for ARM64 and x86_64, and their source, as a release. |
| `.github/workflows/upstream-check.yml` | Every Monday: on a new Rusty MCLA release, rebases the patches, raises the launcher's version, runs the CI on `ci/upstream-vX.Y.Z` and, when green, merges into main and publishes the release; otherwise it opens an issue. |

## License

GPL-3.0-only, as Rusty MCLA (see `LICENSE` and `NOTICE`). This is an
unofficial fan project, not affiliated with, authorised or endorsed by
Rockstar Games or Take-Two Interactive; the game is yours.
