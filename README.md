# DeskStat 0.4.0

A native macOS desktop monitor with independent text widgets, terminal-style meters, and a monochrome monitor icon in the menu bar. Requires macOS 13 or later. This build is for Apple silicon.

## What’s new in 0.4.0

- Optional widget shadows, outer glow, and adjustable borders.
- Global font family and weight with per-widget overrides and a font preview in Settings.

## Changes in 0.3.9

- Now Playing reads the active macOS media session, including compatible browser and music apps. Shows title, artist, source app, playback state and progress when supplied.
- A small read-only BSD-licensed mediaremote adapter is bundled; no Homebrew package, account, network service or background daemon is required.
- Apple Music remains a fallback when system metadata is absent. Idle and unavailable states clear the previous track.

## Changes in 0.3.8

- Disk now shows available capacity, actual free space and an estimated purgeable amount, refreshed once a minute.
- Available capacity uses macOS's important-usage budget; estimated purgeable space is the difference from actual free space. Finder may report a different estimate or update at a different time. Unsupported capacity queries show free space with “Purgeable unavailable”.
- The disk breakdown fits the existing system widget without changing your configuration.

## Changes in 0.3.7

- Refreshed system, weather, markets, battery, network and Now Playing typography to complement the world clock.
- Thin system and battery meters, prominent weather temperature, aligned market quotes, and quieter status text.
- Compact left-biased reset layout with 20-point gaps, charcoal blocks at 50% opacity and 14-point corners. Text color remains configurable globally.
- Command output retains its terminal layout; provider refresh and cache behavior are unchanged.

## Changes in 0.3.6

- Removed the Ask ChatGPT widget from the desktop and reset layout.
- Older config files still load, with retired ChatGPT sections omitted.

## Changes in 0.3.5

- Battery & Power shows charge, power source, and estimated time remaining when available.
- Network Activity shows upload and download rates with sparklines.
- Now Playing shows track, artist, and progress from Apple Music. macOS may request Automation permission.
- The in-app settings editor validates edits and saves them to the same config file. The config comments list supported settings, ranges, and theme colors.

[Download v0.4.0 and view the release notes](https://github.com/Grrck-Git/deskstat/releases/tag/v0.4.0)

## Start and upgrade

Quit the previous DeskStat, then open DeskStat.app. Existing settings continue to work. To enable the full layout, choose **Use New Widget Layout…** from the DeskStat menu. The app saves your existing settings in a uniquely named backup before replacing them.

The full layout contains system metrics, weather, an example market watchlist, Fastfetch, a four-zone world clock, Battery & Power, Network Activity, and Now Playing. The reset layout uses your saved positions and sizes from this version. The Fastfetch widget is enabled in the default layout. The shared weather default is Washington DC. Set your preferred location and market symbols with **Open Settings**, then choose **Save & Apply**.

**Open Settings** opens a plain-text editor inside DeskStat. **Save & Apply** validates the settings, writes the same config file, and refreshes the widgets. **Edit Config File…** opens the file in your external editor. After external edits, choose **Reload Settings** to refresh the widgets, or **Reload From File** in the panel to refresh the editor.

Settings live at `~/Library/Application Support/DeskStat/deskstat.conf`. An invalid file produces an error and leaves the active layout running. **Open Widget Guide** opens this guide.

## Widget appearance

Add these settings to your existing `[theme]` section in **Open Settings**. Select **Save & Apply** to see the effects.

```ini
widget_effect = both
shadow_opacity = 0.45
shadow_blur = 10
shadow_offset = 4
glow_opacity = 0.35
glow_blur = 10
border_width = 1
border_opacity = 0.6
font_family = "Menlo"
font_weight = medium
```

Choose `off`, `shadow`, `glow`, or `both` for `widget_effect`. Width (0–12 points), blur (0–32 points), vertical shadow offset (−24 to 24 points, positive moves down), and opacity (0–1) can be adjusted independently through the corresponding keys. A zero border width hides the outline. `shadow_color` defaults to black. `glow_color` and `border_color` follow the theme text color unless set. All three accept named colors or quoted RGB hex values.

Set `font_family` to `auto`, `system`, `monospace`, or an installed family. `font_weight` accepts `auto`, `light`, `regular`, `medium`, `semibold`, and `bold`. Both keys can be overridden under each widget alongside `font_size`. DeskStat uses a built-in fallback for missing fonts and retains fixed-width layout for terminal, system, network, and text clock widgets. **Preview Fonts** samples your editor settings before saving.

## Configuration format

The config is an INI-style text file. Each `[widget.name]` section creates an independently placed widget. Names must be unique. Use simple text, quoted strings, comma-separated lists, or JSON arrays of quoted strings as shown in the bundled deskstat.conf. Use `#` for comments. A `#` inside a quoted string is preserved. This is a small configuration format, rather than a full TOML parser.

All widgets accept these settings.

| Setting | Meaning |
| --- | --- |
| `type` | `metrics`, `command`, `weather`, `markets`, `clock`, `battery`, `network`, or `now_playing` |
| `enabled` | `true` or `false`, default true |
| `left`, `top` | Offset in points from the primary display's usable top-left corner |
| `width`, `height` | Fixed widget size in points |
| `font_size` | Monospace font size, 10–32 points |
| `refresh_seconds` | Independent refresh interval, 1–86400 seconds |

The usable desktop excludes the menu bar and Dock. Widgets are clamped to fit the primary display. Fixed-size output is clipped if it exceeds the widget bounds, so increase width or height for longer content. Monitoring widgets allow clicks through to the desktop. Widgets stay on the desktop Space where they are created and sit below normal application windows. Restart DeskStat on the desktop where you want the widgets.

Legacy single-widget settings remain supported. `right` is accepted as the older spelling of `left`. Existing files keep their offsets and metrics. Retired `type = chatgpt` sections are skipped when older files are loaded.

### System metrics

```ini
[widget.system]
type = metrics
left = 24
top = 24
width = 360
height = 150
refresh_seconds = 2
modules = cpu, memory, disk, uptime
```

Choose any order of `cpu`, `memory`, `disk`, and `uptime`. CPU samples aggregate tick deltas. RAM is an estimate based on internal, wired, compressed, and purgeable pages. Disk reports available capacity, actual free space and estimated purgeable space on the volume containing your home folder. Disk readings refresh once a minute; no files are purged or deleted.

### Command output

```ini
[widget.machine]
type = command
left = 395
top = 194
width = 620
height = 200
command = fastfetch
arguments = []
refresh_seconds = 300
timeout_seconds = 10
```

Install the command separately. Commands are looked up in `/opt/homebrew/bin`, `/usr/local/bin`, `/usr/bin`, and `/bin`, or use an absolute executable path. Arguments are passed directly to the executable. For a custom script, use its absolute path and an executable script with a shebang. Shell aliases, pipes, and shell substitutions are not interpreted in `command`.

Commands run asynchronously with a minimum five-second refresh, no overlapping runs per widget, a timeout of 1–60 seconds, and a 1 MB output limit. Reloading settings or quitting cancels a running command. Use commands that finish on their own. Output preserves spacing and interprets ANSI sequences. The global theme sets all widget text and logo colors, overriding foreground colors from commands. Interactive terminal applications require a terminal and are outside this widget's scope.

### Weather

```ini
[widget.weather]
type = weather
left = 24
top = 190
width = 360
height = 180
zip = "20001"
country = US
units = fahrenheit
refresh_seconds = 900
```

The example ZIP selects Washington DC. Replace it with your preferred ZIP/postal code. Keep it quoted to preserve leading zeros. `country` is a two-letter country code. `units` accepts `fahrenheit` or `celsius`. An empty ZIP shows a setup message and makes no request. The panel shows the resolved place so you can check the lookup.

Weather refreshes at most once every 15 minutes and shows current temperature and conditions, today's high/low, precipitation chance, and the source time in the location's timezone. It sends the configured postal code to Open-Meteo's geocoder, then requests weather for the returned coordinates. Location Services are a future addition.

Weather is supplied by [Open-Meteo](https://open-meteo.com/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The public endpoint is for non-commercial use. See the [forecast documentation](https://open-meteo.com/en/docs) and [geocoding documentation](https://open-meteo.com/en/docs/geocoding-api).

### Market watchlist

```ini
[widget.markets]
type = markets
left = 24
top = 566
width = 360
height = 220
symbols = ["^GSPC", "VTI"]
labels = ["S&P 500", "Total US market"]
refresh_seconds = 300
```

Use Yahoo Finance symbols for up to 12 items. `^GSPC` is the S&P 500 index. ETFs such as VTI and VOO and mutual fund symbols can also be requested. Labels match symbols by position and are optional. These are example watchlist entries, not a personalized selection.

The panel shows the latest regular-session quote or published NAV, currency, daily percentage change when available, and each quote's timestamp in your Mac's local timezone. Quotes may be delayed. Refreshes run at most once every five minutes. An unsupported symbol is marked unavailable and does not prevent other symbols from updating.

The prototype uses Yahoo Finance's unofficial chart endpoint with no API key. Service availability, symbol coverage, and response format can change. Weather and market widgets cache their last successful output under `~/Library/Caches/DeskStat`. Cached/stale readings and update failures are labeled. The quote timestamp is separate from the retrieval time.

## Global widget appearance

Add a theme section anywhere outside a widget section, then save and choose **Reload Settings**.

```ini
[theme]
text_color = green
background_color = charcoal
background_opacity = 0.75
corner_radius = 25
```

Named colors are `mint`, `white`, `black`, `green`, `cyan`, `blue`, `yellow`, `amber`, `orange`, `red`, `pink`, `purple`, and `gray` (`grey` also works), `charcoal`, `darkgray`, and `navy`. Names are case-insensitive. Use a quoted six-digit RGB hex code for an exact color.

```ini
[theme]
text_color = "#FFD600"
```

The color applies to all widget headings, content, and command output. It also overrides ANSI foreground colors from commands such as Fastfetch. The menu-bar icon uses the system's monochrome appearance. Invalid colors leave the active layout in place and report an error. Old configs without a theme use mint.

The background settings apply to every widget, including the clock. `background_color` accepts the same named colors or quoted six-digit hex codes as `text_color`.

| Setting | Values |
| --- | --- |
| `background_color` | Named color or a quoted hex value such as `"#182033"` |
| `background_opacity` | `0` for a fully transparent block through `1` for a solid block |
| `corner_radius` | Radius in points, from `0` for square corners to `2000` for maximum rounding |

Corner radii are capped at half the smaller widget dimension so large values produce rounded ends. Background opacity affects the surrounding block while text remains fully visible. Old configs default to charcoal, 0.88 opacity, and an 8-point corner radius. Save and choose **Reload Settings** to apply changes.

### Work clock

```ini
[widget.clock]
type = clock
left = 395
top = 24
width = 620
height = 150
refresh_seconds = 1
time_zones = ["America/Los_Angeles", "America/Chicago", "America/New_York", "GMT"]
cities = ["San Francisco", "Austin, TX", "Washington, DC", "GMT"]
time_format = 24h
clock_style = cards
```

The default order is west to east. The `cards` style shows four columns with large digital times, uppercase city labels, smaller zone/date lines, and fine dividers. It fits the default 620 × 150 panel and follows the global color and background theme. Wider zone lists wrap into a grid. Small panels automatically use a compact text layout when cards would not fit. Use `clock_style = text` for the original text rows. Each location includes its time-zone abbreviation, weekday, and date. The US cities follow daylight saving time automatically, while GMT remains fixed. Dates are calculated for each location so a next-day GMT reading is clear. The clock uses your Mac's system clock and time-zone database and requires no network access.

Use `12h` or `24h` for `time_format`. Edit the cities and time_zones lists together to choose 1–8 locations. Time zones use standard identifiers, such as `America/Chicago`. Invalid identifiers or mismatched lists report an error before applying the new layout.

## Build and diagnostics

Install Apple's Command Line Tools, then run these commands from this folder.

```sh
./build.sh
open DeskStat.app
```

The build script stages and signs a fresh application before replacing the generated DeskStat.app. It includes the config, app icon, and this guide. It does not change your active settings.

### Local and shared reset defaults

The tracked deskstat.conf contains the shared reset layout, with green text, 0.5 background opacity, 14-point corners, 20-point gaps, the clock above Fastfetch, Markets below Weather, and Washington DC weather.

For a personal reset layout, place a deskstat.local.conf beside build.sh. This file is ignored by Git. When present, the build script bundles it as the application's reset configuration. Otherwise the script uses deskstat.conf. Both **Use New Widget Layout…** and first-launch settings creation use the configuration bundled in that build.

GitHub release packages are built from the committed source archive, which contains the shared configuration. The local build can use its personal reset defaults independently.

```sh
./DeskStat.app/Contents/MacOS/DeskStat --check-config deskstat.conf
./DeskStat.app/Contents/MacOS/DeskStat --sample deskstat.conf
```

`--check-config` validates the layout without opening windows or running commands. `--sample` also prints live system metrics and clock rows.

Each metric implements the `Metric` protocol and is registered in `metricFactories`. The widget controller owns one desktop panel, refresh timer, and asynchronous job per widget. Network providers and command execution are separated from display and config parsing.

## Activity widgets

Use `type = battery` for charge, power source, and the Mac's estimated time remaining. Use `type = network` for aggregate upload and download rates on active Ethernet and Wi-Fi interfaces. Each sparkline shows the last 16 samples, scaled to its own peak.

Use `type = now_playing` for the active macOS Now Playing session. Compatible apps such as Safari, Spotify and Apple Music can supply a title, artist, source app, playback state and progress. Apps that do not publish media metadata (including many games and alerts) cannot be identified. Only the system-selected session is displayed. Missing duration, including live streams, omits the progress bar.

The bundled read-only adapter is loaded by the system Perl process for each refresh (minimum 3 seconds), with a 5-second timeout. It installs no service and sends no playback data over the network. Apple Music is queried only when it is already running and system metadata is absent; that fallback may request macOS Automation permission. The widget clears its track when no media is reported and displays an unavailable status if the reader fails.

The adapter uses Apple's private MediaRemote framework, which can change with macOS updates. Its BSD-3-Clause source, license, pinned upstream reference and DeskStat modifications are in `Vendor/MediaRemoteMini`. Based on [mediaremote-adapter](https://github.com/ungive/mediaremote-adapter), using the BSD subset from [nowplaying-cli](https://github.com/kirtan-shah/nowplaying-cli). The GPL CLI is not bundled.
