#!/usr/bin/env bash
# Prints the install section of a release's notes (after the "What's new"
# part from scripts/release-notes.sh). release.yml uses it for new releases,
# release-notes.yml when asked to rewrite an older release's section.
#
# Usage: scripts/install-notes.sh VERSION UPSTREAM LAUNCHER_SHA256 [X86_64_LAUNCHER_SHA256]
#
# Without the x86_64 launcher's SHA-256 (releases before 0.3.2 had no x86_64
# build) only the ARM64 steps are written.
set -euo pipefail

version="$1" upstream="$2" sha256="$3" sha256_x86_64="${4:-}"
if [ -z "$sha256_x86_64" ]; then
cat <<NOTES
## Hitting the streets of LA

Launcher $version comes with [Rusty MCLA $upstream](https://github.com/holdmysocks/rusty-mcla), the open source Midnight Club: Los Angeles engine, already compiled for ARM64 (RustyMCLA-game-linux-arm64.tar.gz; the launcher downloads it for you).

1. In Desktop Mode, unpack RustyMCLA-Launcher-linux-arm64.tar.gz and start RustyMCLA/rusty-mcla-launcher.
2. Point it at your Xbox 360 ISO of Midnight Club: Los Angeles, Complete Edition, pick resolution, frame cap and render scale, and press **Install**. The game data is built from the disc: about 16 GB free, on the charger.
3. Play from Steam. The entry has no artwork: set it with SteamGridDB, and later updates keep it.

1280 x 720 capped at 60 fps is the default; Shadows are the first setting to lower if the city drops frames. New Rusty MCLA versions land here every week or so, and **Update** picks them up.

RustyMCLA-source.tar.gz is the exact source of this build (GPL-3.0). Launcher SHA-256: \`$sha256\`; no game data included.
NOTES
exit 0
fi
cat <<NOTES
## Hitting the streets of LA

Launcher $version comes with [Rusty MCLA $upstream](https://github.com/holdmysocks/rusty-mcla), the open source Midnight Club: Los Angeles engine, already compiled for Linux on two kinds of handheld: ARM64 (Retroid Pocket 6 with ArmadaOS) and x86_64 (Steam Deck, ROG Ally, Legion Go with SteamOS or Bazzite). The launcher downloads the right game build (RustyMCLA-game-linux-arm64.tar.gz or RustyMCLA-game-linux-x86_64.tar.gz) for you.

| Handheld | Launcher |
| --- | --- |
| ARM64 (Retroid Pocket 6, ArmadaOS) | RustyMCLA-Launcher-linux-arm64.tar.gz |
| x86_64 (Steam Deck, ROG Ally, Legion Go) | RustyMCLA-Launcher-linux-x86_64.tar.gz |

1. In Desktop Mode, unpack the launcher for your handheld and start RustyMCLA/rusty-mcla-launcher.
2. Point it at your Xbox 360 ISO of Midnight Club: Los Angeles, Complete Edition, pick resolution, frame cap and render scale, and press **Install**. The game data is built from the disc: about 16 GB free, on the charger.
3. Play from Steam. The entry has no artwork: set it with SteamGridDB, and later updates keep it.

1280 x 720 capped at 60 fps is the default; Shadows are the first setting to lower if the city drops frames, and an x86_64 handheld can take 1920 x 1080. New Rusty MCLA versions land here every week or so, and **Update** picks them up.

RustyMCLA-source.tar.gz is the exact source of both builds (GPL-3.0). Launcher SHA-256: ARM64 \`$sha256\`, x86_64 \`$sha256_x86_64\`; no game data included.
NOTES
