# Changelog

## v20.19.0 (2026-04-22)

First public release.

- Upstream: **Asterisk 20.19.0 LTS**
- Built on: Ubuntu 20.04.6 LTS (focal), kernel 6.8.0-110-generic, amd64, 1 vCPU / 965 MB RAM VPS
- Build date: 2026-04-22 UTC
- Built with: `--with-jansson-bundled --with-pjproject-bundled`, default module set
- Packaging: `checkinstall 1.6.3`
- Built by: manually on a production server during Asterisk 16 → 20 migration session; no CI yet.

### Notes

- Took ~45 minutes on 1-vCPU VPS with 1 GB RAM and 2 GB swap. `make -j1` was forced — parallel builds OOM.
- The resulting package is **functional** on the same host (verified with a live ARI / PJSIP + ExternalMedia + OpenAI Realtime voice-agent pipeline talking to a SunSim SIP trunk).
- No known issues on install / remove cycle.

### Open TODO

- Set up GitHub Actions to auto-rebuild on new Asterisk 20.x releases (currently 20.20+ tested elsewhere, not rebuilt here).
- Add Debian 11 / 12 test targets.
- Consider adding a `postinst` hook to create the `asterisk` user automatically (currently `build.sh` does it, but the standalone `.deb` install relies on `make config` semantics from the build).
