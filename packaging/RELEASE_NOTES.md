## Stellantis Config Messer for Linux (AppImage)

**v2.0.1 fixes the v2.0.0 AppImage, which crashed on start** (`DllNotFoundException: /libmono-native.so`). The AppImage is now tested on clean Ubuntu 22.04, Ubuntu 24.04 and Debian 12 systems, without Mono, before every release.

First Linux release. A single self-contained AppImage with the Mono runtime bundled, so
nothing else needs installing.

**Arduino only.** The Diagbox/Evolution XS VCI, ADP186/Autocom, J2534 and ELM327 transports,
the K-line tool and the Diagbox DataRipper were removed, because the VCIs only work through
Windows driver DLLs. Supported: an **Arduino + MCP2515** running
[arduino-psa-diag](https://github.com/ludwig-v/arduino-psa-diag), and **Demo** mode.

### Run
```bash
chmod +x StellantisConfigMesser-*-x86_64.AppImage
./StellantisConfigMesser-*-x86_64.AppImage
```
- Serial access: `sudo usermod -aG dialout $USER`, then log out and back in.
- If a CH340 clone's port vanishes: `sudo apt remove brltty`.
- Settings: `~/.config/stellantis-config-messer/`. Backups and logs: `~/.local/share/stellantis-config-messer/`.
- Needs glibc 2.35+ (Ubuntu 22.04 / Debian 12 / Fedora 36 or newer) and FUSE 2 (`libfuse2`).

⚠️ Telecoding can misconfigure ECUs. Use at your own risk, on your own car, with a stable power supply.
