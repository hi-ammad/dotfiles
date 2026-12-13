# Spectral — System Security

Minimal workstation security for Arch Linux.

[Back to dotfiles](../README.md)

## Overview

- Stateful nftables firewall with default-deny input.
- Encrypted DNS through dnscrypt-proxy.
- Cloudflare Security malware and phishing filtering.
- Two encrypted upstream endpoints.
- Minimal kernel hardening.
- No custom kernel or unnecessary service overrides.

## Configuration files

| File | Purpose |
| --- | --- |
| `etc/nftables.conf` | Stateful firewall |
| `etc/dnscrypt-proxy/dnscrypt-proxy.toml` | Encrypted DNS |
| `etc/NetworkManager/conf.d/99-spectral-dns.conf` | Local DNS management |
| `etc/sysctl.d/99-spectral-security.conf` | Kernel hardening |
| `etc/resolv.conf` | Local resolver |

These files are not GNU Stow packages.

System configuration must be installed as root-owned
copies, not symlinked to a user-writable repository.

## Requirements

- Arch Linux with systemd.
- NetworkManager.
- Working internet connectivity.
- Local administrator access.
- No conflicting firewall or DNS resolver.

Install dependencies from the official repositories:

```bash
sudo pacman -Syu --needed nftables dnscrypt-proxy
```

Run subsequent commands from the repository root.

Use a local terminal, not a remote SSH session.
Inspect existing configuration before replacing anything.

The following procedure assumes a standalone workstation,
a regular /etc/resolv.conf file and no active
systemd-resolved service or competing DNS listener.

Do not use it unchanged on routers, container hosts,
VPN-managed networks or systems with custom DNS policies.

## Backup

Create a root-owned backup directory:

```bash
backup="/root/spectral-backup-$(date +%Y%m%d-%H%M%S)"

sudo install -d -m 700 "$backup"

for file in \
    /etc/nftables.conf \
    /etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    /etc/NetworkManager/conf.d/99-spectral-dns.conf \
    /etc/sysctl.d/99-spectral-security.conf \
    /etc/resolv.conf
do
    if [[ -e "$file" || -L "$file" ]]; then
        sudo cp -a --parents "$file" "$backup"
    fi
done

echo "$backup"
```

Record existing service states and firewall rules:

```bash
systemctl is-enabled nftables.service
systemctl is-enabled dnscrypt-proxy.service
systemctl is-active systemd-resolved.service
sudo nft list ruleset
```

Keep backups outside this repository.

## Firewall

Review existing firewall tables before proceeding.

The supplied configuration replaces the inet filter table.
Do not overwrite an existing table managed by another
firewall application.

```bash
sudo nft -c -f system/etc/nftables.conf

sudo install -o root -g root -m 644 \
    system/etc/nftables.conf \
    /etc/nftables.conf

sudo nft -f /etc/nftables.conf
sudo systemctl enable nftables.service
```

Verify:

```bash
sudo nft list ruleset
systemctl is-enabled nftables.service
```

The firewall permits established connections, loopback,
ICMP and DHCP replies. Unsolicited incoming traffic and
forwarded traffic are denied by this table.

Outgoing traffic is not restricted.

## Encrypted DNS

Check for existing DNS listeners:

```bash
sudo ss -lntup '( sport = :53 )'
systemctl is-active systemd-resolved.service
ls -l /etc/resolv.conf
```

Resolve conflicts before proceeding.

Validate and install the proxy configuration:

```bash
dnscrypt-proxy \
    -config system/etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    -check

sudo install -D -o root -g root -m 644 \
    system/etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    /etc/dnscrypt-proxy/dnscrypt-proxy.toml

sudo systemctl enable dnscrypt-proxy.service
sudo systemctl restart dnscrypt-proxy.service
```

Verify the local proxy before changing system DNS:

```bash
sudo journalctl -u dnscrypt-proxy.service \
    -b -n 30 --no-pager

dnscrypt-proxy \
    -config /etc/dnscrypt-proxy/dnscrypt-proxy.toml \
    -resolve example.com,127.0.0.1:53
```

Confirm both upstream endpoints are reported as live.
Do not continue if local DNS resolution fails.

For a regular resolv.conf file managed by NetworkManager:

```bash
sudo install -D -o root -g root -m 644 \
    system/etc/NetworkManager/conf.d/99-spectral-dns.conf \
    /etc/NetworkManager/conf.d/99-spectral-dns.conf

sudo nmcli general reload

sudo install -o root -g root -m 644 \
    system/etc/resolv.conf \
    /etc/resolv.conf
```

Verify system resolution and malware filtering:

```bash
getent ahostsv4 example.com
getent ahostsv4 github.com
getent ahostsv4 malware.testcategory.com

curl -fsSL --max-time 20 \
    -o /dev/null https://archlinux.org/

sudo ss -tnp '( dport = :443 )' |
    grep dnscrypt-proxy
```

The malware test domain should resolve to 0.0.0.0
or otherwise be blocked.

### DNS architecture

- Local listener: 127.0.0.1:53 (TCP and UDP).
- Upstreams: 1.1.1.2 and 1.0.0.2.
- Transport: DNS over HTTPS, TCP port 443.
- Local caching: enabled.
- Plaintext fallback: not configured.
- IPv6 DNS records: supported.

## Kernel hardening

```bash
sudo install -D -o root -g root -m 644 \
    system/etc/sysctl.d/99-spectral-security.conf \
    /etc/sysctl.d/99-spectral-security.conf

sudo /usr/lib/systemd/systemd-sysctl \
    /etc/sysctl.d/99-spectral-security.conf
```

Verify:

```bash
sysctl kernel.kptr_restrict

for family in ipv4 ipv6; do
    for file in /proc/sys/net/"$family"/conf/*/accept_redirects; do
        printf '%s = %s\n' "$file" "$(cat "$file")"
    done
done
```

Expected values:

- kernel.kptr_restrict: 1
- ICMP accept_redirects: 0

Existing user namespaces, kernel module loading,
ASLR and distribution defaults are preserved.

## Rollback

Use the backup directory created before installation.

Restore only files that existed before deployment.
Remove Spectral-specific files that were newly created.

For DNS, restore the previous NetworkManager policy
and resolv.conf before stopping the proxy.

If NetworkManager previously managed a regular resolv.conf,
reload NetworkManager after restoring its configuration.

Restore the previous DNS service state.

For the firewall, restore the previous configuration
and service state. If no inet filter table existed
before installation, remove only the Spectral table:

```bash
sudo nft destroy table inet filter
```

Do not flush unrelated firewall tables.

For kernel hardening, remove the newly installed
Spectral sysctl file or restore its previous version.
Reboot to restore the previous boot-time settings.

Removing a sysctl configuration file does not
automatically restore its runtime values.

## Limitations

- This is a workstation baseline, not comprehensive
  endpoint protection.
- Applications with independent DNS settings may
  bypass the system resolver.
- Both DNS endpoints belong to the same provider.
- Startup connectivity probing uses one endpoint.
- Provider-wide outage protection is not provided.
- VPNs, captive portals, containers and local network
  discovery may require separate configuration.
- Malware DNS filtering does not replace antivirus
  or safe application practices.
- Secure Boot and disk encryption are separate tasks.
- Comprehensive DNS leak and failover testing remain
  outside the current verified baseline.

## Maintenance

Keep Arch Linux and AUR applications updated.
Review AUR PKGBUILDs before installation.
Never disable package signature verification.

```bash
sudo pacman -Syu
```

## References

- https://wiki.archlinux.org/title/Nftables
- https://wiki.archlinux.org/title/Dnscrypt-proxy
- https://wiki.archlinux.org/title/Security
- https://developers.cloudflare.com/1.1.1.1/ip-addresses/
- https://dnscrypt.info/stamps-specifications/
- https://networkmanager.dev/docs/api/latest/NetworkManager.conf.html
- https://www.freedesktop.org/software/systemd/man/latest/sysctl.d.html
- https://docs.kernel.org/admin-guide/sysctl/

## Optional Proton VPN

Install Proton VPN using the supported Arch Linux
installation method documented by Proton.

- Authenticate locally using the official client.
- Select WireGuard.
- For the Linux CLI, configure the standard kill switch:
  `protonvpn config set kill-switch standard`.
- Manual disconnection permits traffic outside the VPN.
- Advanced kill-switch protection requires a supported client.
- Verify effective routing and DNS resolution.
- Verify routing after manual disconnection.
- Test unexpected tunnel failure protection separately.
- Reboot and verify protection again.

VPN credentials, private keys and personal connection
profiles must never be committed.

See https://protonvpn.com/support/linux-vpn-setup/
