# LibreWolf

A minimal, keyboard-driven LibreWolf configuration designed
for Arch Linux and Hyprland, using the Tokyo Night color palette.

## Features

- Tokyo Night browser appearance
- Native browser session restoration
- Square corners and consistent typography
- Sidebery vertical tabs and container-based panels
- Vimium C keyboard navigation and website launchers
- Automatic website-to-container routing
- Focus-or-launch shortcuts using the z prefix
- Local SearXNG through Vimium C
- Global website typography via userContent CSS
- Optional YouTube scriptlet retained for future development
- Resist Fingerprinting (RFP) enabled
- No additional userscript extensions

## Dependencies

- LibreWolf
- Sidebery
- Vimium C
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
    │   │   ├── settings.json
    │   │   └── theme.css
    │   ├── ublock/
    │   │   ├── filters.txt
    │   │   ├── scriptlets.js
    │   │   └── settings.json
    │   ├── vimium/
    │   │   └── settings.json
    │   └── vimium-c/
    │       ├── settings.json
    │       ├── theme.css
    │       └── keymaps.txt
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

Install Sidebery, Vimium C and uBlock Origin.

The legacy Vimium configuration is retained for rollback.
Do not enable Vimium and Vimium C simultaneously.

Import each extension's settings.json using its
built-in backup and restore interface.

Browser-registered extension shortcuts may require
manual configuration through about:addons.

### Sidebery

Provides vertical tabs and five dedicated containers.

| Panel | Container | Purpose |
| --- | --- | --- |
| Tabs | Default | General browsing |
| Development | Development | Engineering and documentation |
| Work | Work | Design and professional services |
| AI | AI | AI platforms |
| Personal | Personal | Communication and personal accounts |
| Streaming | Streaming | Video and music services |

Known websites are assigned through container reopening
rules. Panel movement is configured separately.

Containers isolate cookies and website storage, but do not
provide separate IP addresses or complete fingerprint isolation.

Shared authentication domains are not globally assigned.
Unknown websites have no explicit forced domain assignment.

Banking is intentionally excluded from this configuration.

Import the configuration using Sidebery's built-in interface.
Verify existing container identities, reopening rules and panel
movement after import. Importing settings into an existing
profile may not apply all container rules automatically.

The standalone theme.css mirrors the sidebarCSS setting.

Browsing snapshots and favicon caches are excluded
from the repository.

### Vimium C

Provides native Vim-style navigation, Tokyo Night styling,
and focus-or-launch website shortcuts.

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
| o | Vomnibar, open in new tab |
| O | Vomnibar, open in current tab |
| ge | Edit current URL |
| Ctrl+j | Next Vomnibar suggestion |
| Ctrl+k | Previous Vomnibar suggestion |
| t | Open local SearXNG |

Website launchers use the z prefix. Press both keys
sequentially in normal browsing mode.

Matching existing URL prefixes are reused where supported.
Otherwise, a new tab is created and Sidebery handles routing.

The complete shortcut reference is available in:

    extensions/vimium-c/keymaps.txt

Settings synchronization is disabled.
The standalone CSS and keymaps mirror the importable JSON.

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
- Vimium C scrolling remains available on YouTube.
- Use Vimium C Insert Mode (i) for native playback controls.
- Press Escape to resume Vimium C navigation.
- Website typography and square corners may not apply to
  every isolated or canvas-rendered component.
- Dark Reader does not guarantee identical colors on every website.
- Browser customization may increase fingerprintability.
- Extension settings require manual import.
- Website launchers require normal browsing mode.
- URL-prefix matching may not reuse tabs on alternate subdomains.
- Container reopening is not a network firewall.
- Workspace colors depend on the configured panel order.
- Native Ctrl+T behavior is unchanged.
- Local Ollama and llama.cpp launchers are deferred.
- Custom CSS uses locally installed fonts without remote imports.

Security and privacy take priority over custom keyboard controls.
Resist Fingerprinting remains enabled.
