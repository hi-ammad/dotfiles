# LibreWolf

A minimal, keyboard-driven LibreWolf configuration designed
for Arch Linux and Hyprland, using the Tokyo Night color palette.

## Features

- Tokyo Night browser appearance
- Native browser session restoration
- Square corners and consistent typography
- Sidebery vertical tabs and container-based panels
- Vimium keyboard navigation
- Global website typography via userContent CSS
- Optional YouTube scriptlet retained for future development
- Resist Fingerprinting (RFP) enabled
- No additional userscript extensions

## Dependencies

- LibreWolf
- Sidebery
- Vimium
- uBlock Origin
- Dark Reader (optional)
- SF Compact
- Maple Mono

## Directory Structure

    librewolf/
    ├── install.sh
    ├── extensions/
    │   ├── darkreader/
    │   │   └── settings.json
    │   ├── sidebery/
    │   │   └── settings.json
    │   ├── ublock/
    │   │   ├── filters.txt
    │   │   ├── scriptlets.js
    │   │   └── settings.json
    │   └── vimium/
    │       └── settings.json
    ├── profile/
    │   ├── chrome/
    │   │   ├── tokens.css
    │   │   ├── typography.css
    │   │   ├── userChrome.css
    │   │   └── userContent.css
    │   └── user.js
    └── README.md

## Installation

Launch LibreWolf once to initialize a browser profile.

Open `about:profiles` and locate the active profile's
root directory. Close LibreWolf before deployment.

From the repository root, run:

    ./librewolf/install.sh "/path/to/active/profile"

The installer creates relative symlinks, preserves existing
files and supports repeated execution.

Existing unmanaged configuration files are preserved.
Incomplete deployments return a nonzero exit status.
Back them up before replacing them with repository files.

The optional `profile/chrome/local.css` stylesheet is
excluded from version control and linked only when present.

Restart LibreWolf after installation.

## Extensions

Install Sidebery, Vimium and uBlock Origin.

Import each extension's settings.json using its
built-in backup and restore interface.

Browser-registered extension shortcuts may require
manual configuration through about:addons.

### Sidebery

Provides vertical tabs and separate container-based panels:

- Development
- Work
- AI
- Personal
- Banking
- Shopping

Browsing snapshots and favicon caches are excluded
from the repository.

### Vimium

Uses native Vim-style navigation with customized
tab switching and Tokyo Night styling.

| Key | Action |
| --- | --- |
| h | Scroll left |
| j | Scroll down |
| k | Scroll up |
| l | Scroll right |
| J | Next tab |
| K | Previous tab |
| f | Link hints |
| / | Find |

No YouTube-specific exclusion rule is required
with the tested configuration.

### uBlock Origin

Provides content filtering, tracking protection and ad blocking.

Website typography is managed natively through `typography.css`.

The filters.txt file mirrors the exported custom filters.

## Dark Reader (Optional)

Dark Reader provides selective website theming using
the Tokyo Night color palette.

Install the extension from Mozilla Add-ons:

https://addons.mozilla.org/firefox/addon/darkreader/

Import the configuration from:

    extensions/darkreader/settings.json

Configuration:

- Dynamic theme engine
- Background: #1a1b26
- Foreground: #c0caf5
- Selective website activation
- Native dark theme detection enabled
- Browser theme and font overrides disabled
- Settings synchronization disabled
- Remote site fixes synchronization disabled
- News fetching disabled
- Protected pages and PDF theming disabled

Prefer native website themes whenever available.
Enable Dark Reader only when necessary.

Dark Reader requires website access permissions.
Selective activation does not revoke these permissions.

## Privacy

Resist Fingerprinting (RFP) is enabled.

    privacy.resistFingerprinting = true
    privacy.resistFingerprinting.autoDeclineNoUserInputCanvasPrompts = false

Canvas permission prompts are enabled for site-specific compatibility.
Grant access only to trusted websites when required.
Allowing canvas extraction reduces protection against canvas fingerprinting
for that website. Site permissions remain private browser profile data.

Reference: https://librewolf.net/docs/faq/

LibreWolf's default FPP settings are inherited.
No custom keyboard fingerprinting exception is configured.

Custom fonts, extensions and keyboard behavior may still
contribute to browser fingerprinting.

## Validation

    node --check profile/user.js
    node --check extensions/ublock/scriptlets.js

    for file in extensions/*/settings.json; do
        jq empty "$file"
    done

Run these commands from the librewolf directory.

## Design

- Theme: Tokyo Night
- Interface font: SF Compact
- Monospace font: Maple Mono
- Geometry: Square corners
- Navigation: Keyboard-first

## Known Limitations

- Custom YouTube keyboard controls are deferred.
- The reviewed scriptlet source is retained for future development.
- Remote scriptlet loading and trusted user filters are disabled.
- Vimium scrolling remains available on YouTube.
- Use Vimium Insert Mode (i) for native playback controls.
- Press Escape to resume Vimium navigation.
- Website typography and square corners may not apply to
  every isolated or canvas-rendered component.
- Dark Reader does not guarantee identical colors on every website.
- Browser customization may increase fingerprintability.
- Extension settings require manual import.

Security and privacy take priority over custom keyboard controls.
Resist Fingerprinting remains enabled.
