# Changelog

## System security — 2026-12-12

### Added

- Minimal stateful nftables workstation firewall.
- Encrypted DNS using dnscrypt-proxy.
- Redundant Cloudflare Security DoH endpoints.
- Local DNS caching and malware domain filtering.
- Minimal kernel pointer and ICMP redirect hardening.
- Version-controlled system configuration.
- Manual deployment and rollback documentation.

### Changed

- Excluded timestamped configuration backups from Git.

### Verified

- Firewall and initial DNS configuration after reboot.
- Both encrypted DNS upstream endpoints.
- Malware filtering and HTTPS connectivity.
- Kernel hardening runtime values.
- System service and package configuration audits.

### Deferred

- Disk and swap encryption.
- Secure Boot.
- Comprehensive DNS leak and failover testing.
- Kernel hardening reboot verification.
- Comprehensive package vulnerability assessment.


Notable changes to Spectral Glass are documented here.

## [1.1.0] - 2026-12-11

### Added

- Static configuration validation infrastructure.
- Python validator regression tests.
- Native application configuration validation.
- Isolated Arch installer integration tests.
- Eight Neovim behavioural regression tests.
- GitHub Actions continuous integration.
- Spectral Aurora DuckDuckGo theme.
- Native website typography stylesheet.
- Modular LibreWolf profile deployment.
- Semantic Tokyo Night design system documentation.

### Improved

#### Terminal

- Shared Bash history across standalone terminals and Tmux.
- Consistent FZF and Zoxide integration.
- Application-aware Tmux pane navigation.
- Tokyo Night terminal appearance.

#### Neovim

- Shared buffer validation utilities.
- Protected picker resource initialization.
- Debounce timer cancellation.
- Asynchronous finder process cancellation.
- Stale search callback protection.
- Statusline cache lifecycle.
- Queued Git refresh requests.
- Shared language-server executable resolution.
- Coalesced Netrw rendering.
- Tmux navigation error handling.
- Square floating window borders.

#### Installer

- Package manifest error propagation.
- Dependency prerequisite checks.
- Empty manifest handling.
- CLI argument validation.
- Shared GNU Stow implementation.
- Atomic fallback wallpaper publication.
- Conflict-free deployment of locally available wallpapers.
- Deployment conflict protection.
- Repeated installation verification.

#### LibreWolf

- Independent Spectral Aurora typography.
- Native browser typography management.
- DuckDuckGo domain and subdomain exclusions.
- Synchronized uBlock Origin settings.
- Required source file validation.
- Accurate deployment status reporting.
- Optional private stylesheet deployment.
- Relative profile symlink verification.

#### Desktop

- Consistent square geometry.
- Square Hyprlock password input.
- Preserved Tokyo Night color palette.
- Native application theme configuration.

### Fixed

- Compatibility with the removed Neovim BufModifiedSet event.
- Vimium and YouTube keyboard conflicts.
- DuckDuckGo typography overrides.
- Invalid trailing Sidebery CSS characters.
- Installer error handling.
- Missing source file handling.
- Stale asynchronous search results.

### Security

- Immutable GitHub Actions checkout commit.
- Reviewed workflow permissions.
- Disabled checkout credential persistence.
- Commit-pinned browser scriptlet resources.
- Historical credential-pattern screening.
- Private asset protection.
- File permission screening.
- Relative symlink verification.

### Documentation

- Updated installation instructions.
- Native editor architecture documentation.
- Validation and regression test instructions.
- Canonical Tokyo Night design reference.
- Security and privacy policy documentation.
- Explicit testing boundaries and known limitations.

### Known Limitations

- Full fresh Arch Linux installation remains unverified.
- Hardware-specific display issues remain unresolved.
- Tree-sitter archive availability depends on upstream.
- Browser customizations depend on upstream selectors and APIs.
- Large-project Neovim performance is not comprehensively tested.
- Actual LSP attachment requires project-level verification.
- Security screening is not a comprehensive vulnerability audit.

## [1.0.0]

- Initial public release of Spectral Glass.
