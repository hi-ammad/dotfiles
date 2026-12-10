# LibreWolf

A minimal, keyboard-driven LibreWolf configuration designed
for Arch Linux and Hyprland, using the Tokyo Night color palette.

## Features

- Tokyo Night browser appearance
- Spectral Aurora DuckDuckGo theme
- Compact search interface with glass effects
- Native browser session restoration
- Square corners and consistent typography
- Sidebery vertical tabs and container-based panels
- Vimium keyboard navigation
- Native browser website typography
- Native YouTube keyboard controls and seek animations
- Configurable fingerprinting protection
- No additional userscript extensions

## Dependencies

- LibreWolf
- Sidebery
- Vimium
- uBlock Origin
- SF Compact
- SF Pro (DuckDuckGo)
- Maple Mono

## Directory Structure

    librewolf/
    ├── install.sh
    ├── extensions/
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
    │   │   ├── userContent.css
    │   │   └── spectral-search.css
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

Provides content filtering and YouTube-specific keyboard controls.

Website typography is managed natively through `typography.css`.
DuckDuckGo uses its independent `spectral-search.css` theme.

The filters.txt file mirrors the exported custom filters.

## YouTube Keyboard Controls

| Shortcut | Action |
| --- | --- |
| Alt+h | Seek backward 10 seconds |
| Alt+l | Seek forward 10 seconds |
| Alt+j | Decrease volume by 5% |
| Alt+k | Increase volume by 5% |
| j/k | Vimium scrolling |
| J/K | Vimium tab switching |
| Ctrl+j/k | Search suggestion navigation (verify locally) |

The scriptlet reuses YouTube's native seek animations.
No custom animation, overlay or recurring timer is used.

Native player APIs and event listener ordering may
change with browser, extension or YouTube updates.

## Custom Scriptlet Loading

Enable custom filters and the required trusted-filter
option in uBlock Origin.

To verify the remote scriptlet, run:

    cd ~/Developer/dotfiles/librewolf/extensions/ublock
    curl -fsSL "https://raw.githubusercontent.com/hi-ammad/dotfiles/534494730344db8eb7f0579d57afedd7bed29dcb/librewolf/extensions/ublock/scriptlets.js" -o /dev/null

Set the following uBlock Origin advanced preference:

    userResourcesLocation https://raw.githubusercontent.com/hi-ammad/dotfiles/534494730344db8eb7f0579d57afedd7bed29dcb/librewolf/extensions/ublock/scriptlets.js

Ensure My Filters contains:

    www.youtube.com##+js(youtube-vim-controls)

Refresh uBlock Origin resources and reload YouTube
after modifying the scriptlet.

Only load scriptlets from sources you control and trust.

Custom resources are loaded directly from a reviewed,
commit-pinned GitHub Raw URL.

## Privacy

This configuration uses Fingerprinting Protection (FPP)
instead of Resist Fingerprinting (RFP).

    privacy.resistFingerprinting = false
    privacy.fingerprintingProtection = true
    privacy.fingerprintingProtection.overrides = +AllTargets,-KeyboardEvents

Keyboard event protection is disabled to preserve
Alt-based shortcuts.

FPP is not equivalent to RFP. This configuration
prioritizes keyboard compatibility while retaining
other available FPP protections.

## Validation

    node --check profile/user.js
    node --check extensions/ublock/scriptlets.js

    for file in extensions/*/settings.json; do
        jq empty "$file"
    done

Run these commands from the librewolf directory.

## Known Limitations

- DuckDuckGo navigation edge-fade selectors depend on upstream class names.
- Global typography excludes DuckDuckGo and its subdomains.

- Extension shortcut registration may require manual setup.
- YouTube internal player APIs may change.
- Fresh-profile restoration has not yet been fully tested.

## Design

- Theme: Tokyo Night
- Interface font: SF Compact
- Monospace font: Maple Mono
- Geometry: Square corners
- Navigation: Keyboard-first

## Permanent scriptlet resource

Custom scriptlets are hosted through a commit-pinned GitHub Raw URL.
No local HTTP server, Python runtime or authentication token is required
for browser integration.

The resource URL is preserved in the uBlock Origin settings backup.
Update the pinned commit deliberately when modifying scriptlets.
