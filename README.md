# Asterisk 20 LTS for Ubuntu 20.04 (focal)

Unofficial prebuilt `.deb` package of **Asterisk 20.19.0 LTS** for Ubuntu 20.04 LTS (focal).

Built from upstream sources via `checkinstall`. This repo exists because there is **no public place** to get a ready `.deb` of Asterisk 20 on `focal`:

- Official Ubuntu 20.04 repos: only `asterisk 16.2.1` (frozen when the distro was cut in 2020).
- Ubuntu 24.04 (noble) ships Asterisk 20 natively, but 20.04 users are left to `make install` themselves.
- Sangoma/Asterisk: only source tarballs and RHEL/CentOS-oriented distributions (PBXAct, FreePBX).
- Community PPAs (`sapian/asterisk`, etc.) are stuck on Asterisk 18.x from 2021 or 404-missing.

If you still run Ubuntu 20.04 and need **Asterisk 20**'s stable `ExternalMedia` API, proper PJSIP flow, or any 18+ feature — this package is for you.

---

## Install (2 commands)

```bash
wget https://github.com/Alnevis/asterisk20-focal-deb/releases/download/v20.19.0/asterisk-custom_20.19.0-1_amd64.deb
sudo apt install ./asterisk-custom_20.19.0-1_amd64.deb
```

The package name is `asterisk-custom` (not `asterisk`) — so it will **not** conflict with the stock `asterisk` 16.2 if both repos are enabled. You likely want to `apt remove asterisk asterisk-config asterisk-modules` first if the old one is installed.

### Verify checksum

```bash
sha256sum -c SHA256SUMS
```

## Uninstall

```bash
sudo apt remove asterisk-custom
```

The package is tracked by `dpkg` (built via `checkinstall`), so it uninstalls cleanly — no manual file cleanup.

---

## What's inside

- **Asterisk 20.19.0 LTS** (released upstream; see [downloads.asterisk.org](https://downloads.asterisk.org/pub/telephony/asterisk/)).
- Built with `--with-jansson-bundled --with-pjproject-bundled` so no version-pinning issues on focal.
- Default module set (you can `menuselect`-tune if you rebuild).
- Stock `/etc/asterisk/*.conf` sample configs from upstream (you will want to customise these).
- systemd service unit included (installed by `make config` phase).

## Supported platform

- Ubuntu 20.04 LTS (focal), `amd64` only.
- Tested on kernel 5.4 and 6.8 (HWE).
- Should also work on Debian 11 (bullseye) amd64, though not formally tested.

## Build it yourself

```bash
sudo bash build.sh```

## License

Asterisk is licensed under **GPL-2.0** (with OpenSSL exception). See `LICENSE` for the full text.

This repo distributes only binaries; upstream source is at:
  https://downloads.asterisk.org/pub/telephony/asterisk/asterisk-20-current.tar.gz

Per GPL-2, if you redistribute this `.deb` you must also make the source available. The upstream URL above satisfies that.

## Disclaimer

- This is an **unofficial** build. No warranty.
- For new greenfield deployments on Ubuntu 20.04, seriously consider either:
  - upgrading the base OS to 22.04 / 24.04 (`do-release-upgrade`), which ship Asterisk 20 in their own repos, or
  - running Asterisk in Docker (e.g. `anydict/asterisk20ubuntu22`) so the PBX is decoupled from the host OS lifecycle.
- This repo is maintained only when the maintainer personally needs a newer patch version. Security fixes are **not guaranteed** to land here promptly — subscribe to [Asterisk security advisories](https://www.asterisk.org/downloads/security-advisories/) and rebuild if needed.

## Changelog

See `CHANGELOG.md`.
