# DeskStat 0.4.0 build snapshot

Disk capacity breakdown added: available, actual free and estimated purgeable, refreshed every 60 seconds.

Visual refresh: consistent headings, thin meters, prominent weather temperature, aligned market quotes and quiet status text. The eight-widget reset layout uses 20-point gaps, green text, charcoal blocks at 50% opacity and 14-point corners.

The shared weather default is Washington DC (ZIP 20001). Git-ignored deskstat.local.conf supplies the personal reset layout when building locally. Both builds read active settings from ~/Library/Application Support/DeskStat/deskstat.conf.

Build with ./build.sh. README.md describes installation and configuration. The v0.4.0 GitHub release includes the Apple silicon application, matching source archive and SHA-256 checksums. Its bundled reset configuration uses the shared Washington DC default.

## Rollback

The local tag rollback/pre-visual-refresh-0.3.6 preserves source commit 7c26d73 before this refresh. A separate private DeskStat-rollback-0.3.6.zip archive preserves the previous application, source and personal active/reset configuration, with restoration instructions. Keep the archive local because it contains personal configuration.

## Validation

Compiled on macOS; packaged application signature verified. Shared and personal configurations validated. Native production views rendered at configured sizes. Compatibility and desktop panel checks cover old configuration files, click-through behavior, inability to take focus, negative window level and single-Space placement.

## System Now Playing update

Reads the active macOS media session through the bundled BSD-licensed adapter, with an Apple Music fallback. The local rollback/pre-system-now-playing-0.3.8 tag and separate DeskStat-0.3.8-before-system-now-playing.zip preserve the prior build.

## Widget appearance update

Version 0.4.0 adds optional shadows, glow, and borders. Global font family and weight support per-widget overrides and an in-app font preview.
