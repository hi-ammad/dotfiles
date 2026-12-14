# Changelog

Notable changes to Spectral Glass are documented here.

## [1.5.0] - 2026-12-14

### Added

- Optional Arche AI local inference environment.
- Hardware-tuned CPU inference with 32K context.
- Hardened systemd service with restricted networking.
- Spectral Glass customization for the local AI WebUI.
- Model integrity verification and benchmark documentation.

### Verified

- Model SHA-256 integrity.
- CPU thread and GPU offloading benchmarks.
- Manual service startup and shutdown.
- Direct external network restriction.
- Repository service matches the live configuration.

### Limitations

- Full-context inference performance remains unverified.
- Browser networking is outside the service sandbox.
- Other permitted localhost services remain accessible.
- Fresh installation has not been reproduced independently.
- Runtime and model weights are installed separately.

## [1.4.0] - 2026-12-13

### Added

- Arche BTW workstation identity.
- Standard kill-switch support for Proton VPN CLI.
- Cached VPN configuration detection.
- Site-specific LibreWolf canvas permission prompts.

### Improved

- Cached Waybar temperature, disk and network sampling.
- Reuse unchanged resource gauge SVG files.
- Reduced redundant VPN CLI invocations.
- Updated component documentation and privacy limitations.

### Fixed

- Persistent idle I/O pressure observed with Ghostty's
  previous asynchronous backend by selecting epoll.
- Striped screenshot uploads caused by restricted canvas
  extraction on trusted websites.

### Verified

- Arch Linux LTS kernel operation.
- CPU idle states and AMD P-state management.
- Hardware-accelerated graphics.
- Storage SMART health and SATA extended self-test.
- Negligible sustained idle CPU and I/O pressure.
- 21 Python regression tests passed.
- 569 static checks passed, 91 skipped, no failures or warnings.
- Six native configuration checks passed.
- 100 valid relative deployment symlinks.
- Installer idempotency and existing file protection.
- All required dependency and external asset checks passed.
- Hyprland and GTK portal initialization after reboot.

### Limitations

- Full-load hardware stability remains untested.
- AMDGPU boot-time REG_WAIT warning remains unresolved.
- Manual VPN disconnection permits non-VPN traffic.
- Unexpected tunnel failure protection remains unverified.
- Canvas permissions reduce fingerprinting protection
  for approved websites.
- Interactive screen sharing remains untested.
- Complete fresh Arch Linux installation remains unverified.
- Disk encryption and Secure Boot remain separate tasks.

## [1.3.0] - 2026-12-13

### Added

- Proton VPN status indicator for Waybar.
- Local Arche Search deployment based on SearXNG.
- Spectral search theme overlay.
- Portable SearXNG configuration template.
- Hardened systemd user service configuration.

### Changed

- Hide inactive Sidebery panel tabs.
- Exclude unverified search engine icon assets.
- Document third-party licensing requirements.

### Verified

- Firewall persistence after reboot.
- Proton VPN routing and permanent kill switch.
- IPv4, IPv6 and WebRTC leak tests.
- Expected Cloudflare DNS resolver detection.
- Localhost-only SearXNG binding.
- Strong browser tracker blocking.
- 21 regression tests passed.

### Limitations

- Browser fingerprint remains unique in the EFF test.
- Letterboxing intentionally disabled.
- Fresh-machine Arche Search deployment remains untested.
- Complete DNS tunnel verification remains pending.
- Disk encryption and Secure Boot remain deferred.

## [1.2.0] - 2026-12-12

### Added

- Optional stateful nftables workstation firewall.
- Encrypted DNS using dnscrypt-proxy.
- Two Cloudflare Security DoH endpoints.
- Local DNS caching and malware domain filtering.
- Minimal kernel pointer and ICMP redirect hardening.
- Version-controlled system security configuration.
- Manual security deployment and rollback documentation.

### Changed

- Simplified LibreWolf configuration.
- Restored browser fingerprinting protection defaults.
- Retained Sidebery and Vimium integration.
- Refined native website typography.
- Disabled remote custom scriptlet resources.
- Excluded timestamped configuration backups from Git.

### Removed

- Custom DuckDuckGo search stylesheet.
- Unnecessary search autocomplete scriptlets.
- Custom fingerprinting protection exceptions.

### Verified

- Firewall and initial encrypted DNS after reboot.
- Both encrypted DNS upstream endpoints.
- Malware filtering and HTTPS connectivity.
- Kernel hardening runtime values after reboot.
- System service and package configuration audits.
- Desktop installer integration and conflict protection.
- Static configuration validation and regression tests.

### Limitations

- System security deployment remains manual and optional.
- Fresh-machine security deployment is not independently tested.
- Comprehensive DNS leak and failover testing remains pending.
- Disk encryption and Secure Boot are outside this release.
- Comprehensive package vulnerability assessment remains pending.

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
