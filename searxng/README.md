# Arche Search

A self-hosted SearXNG instance integrated with Spectral Glass.

[Back to dotfiles](../README.md)

## Features

- Localhost-only deployment.
- Spectral Tokyo Night theme.
- POST-based search requests.
- Proxied result images.
- Curated search engines.
- User-level systemd service.
- Filesystem sandbox restrictions.
- No public instance exposure.

## Architecture

Browser -> Local SearXNG -> Search engines

Network traffic follows the host routing policy.
Proton VPN is configured separately using the Linux CLI
with WireGuard and the standard kill switch.

SearXNG does not enforce VPN-only routing independently.
Manual VPN disconnection may expose search-engine requests
through the host's regular internet connection.

Unexpected tunnel failure protection has not been independently
verified with the current configuration.

## Requirements

- Arch Linux
- Python
- Git
- uWSGI
- uWSGI Python plugin
- systemd user session

## Source

See UPSTREAM for the exact SearXNG source commit.

The upstream source and Python virtual environment
are maintained outside this repository.

Expected source directory:

    ~/Developer/openSource-tools/searxng

## Configuration

settings.yml.example contains the portable settings template.

Before deployment:

1. Install the pinned upstream source and its dependencies.
2. Create a compatible Python virtual environment.
3. Generate a cryptographically secure server secret.
4. Replace __GENERATE_LOCALLY__ in the settings template.
5. Replace __CONFIG_DIR__ with the absolute configuration path.
6. Copy upstream templates and static assets.
7. Apply the supplied overlay.
8. Create ~/.cache/searxng.
9. Install the supplied user service and security drop-in.

Keep the generated settings.yml private.

## Service management

    systemctl --user daemon-reload
    systemctl --user enable --now searxng.service
    systemctl --user status searxng.service

## Access

    http://localhost:8080

## Verification

    curl -I http://localhost:8080
    ss -lntp 'sport = :8080'
    journalctl --user -u searxng.service -b
    systemd-analyze --user security searxng.service

The service must listen only on 127.0.0.1:8080.

## Privacy limitations

- Search engines receive search queries.
- Network privacy depends on host routing.
- Websites opened from search results can fingerprint browsers.
- Localhost binding does not guarantee complete anonymity.
- Fresh-machine deployment has not yet been independently tested.

## Licensing

SearXNG-derived files retain their applicable upstream
licenses and copyright notices.

See LICENSE and UPSTREAM.

Upstream: https://github.com/searxng/searxng
