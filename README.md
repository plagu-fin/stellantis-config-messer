# Stellantis Config Messer

A Windows / Linux app for reading and writing (telecoding) configuration **zones** on
PSA/Stellantis ECUs (Peugeot, Citroën, DS, Opel on the PSA platform), Diagbox-style —
with human-readable field names, toggles and drop-downs instead of raw hex.

It talks to the car over the diagnostic CAN bus through a cheap **Arduino + MCP2515** cable
running the [ludwig-v/arduino-psa-diag](https://github.com/ludwig-v/arduino-psa-diag)
firmware, or runs in **Demo** mode (browse every ECU and zone with no car attached).
Windows version also supports diagbox vci, uses VCIACCESS.dll and proper drivers

> **Linux port:** the Diagbox / Evolution XS VCI, ADP186/Autocom, J2534 and ELM327 interfaces
> and the K-line tool were removed — the VCIs only work through Windows driver DLLs
> (`VCIAccess.dll`, WinUSB, PassThru). The Diagbox DataRipper (needs a Windows Diagbox
> install) is gone too. Only the Arduino serial cable is supported.

![Stellantis Config Messer — dark UI reading BSI config zones in Demo mode](screenshot.png)

> ☕ If this saved you a trip to the dealer: **https://www.buymeacoffee.com/plagufin**

---

## What it does

- **Browse & edit config zones** of many ECUs (BSI, ESP/ABS, instrument cluster,
  VCU, parking-assist, steering, radar, camera, RCC/NAC infotainment, engine/INJ,
  gearbox, airbag, climate, …) with decoded fields:
  - on/off settings → **toggle buttons**
  - multi-value settings → **drop-downs**
  - everything else → guarded **hex** field (raw hex is always shown)
- **53 ECUs auto-discovered** from the open PyPSADiag field maps (petrol & diesel variants
  included); 9 are car-verified, the rest are read-anywhere with best-effort write keys.
- **Bus probe on connect** — only the ECUs that actually answer are listed, so you don't
  scroll past 53 modules that aren't in your car.
- **Read all zones** of a module in one click (fast, non-blocking).
- **Scan** — discover hidden zones (2100–23FF) on any ECU.
- **Automatic seed→key unlock** (ludwig-v / prototux algorithm) — no need to know the key.
- **Read-before-write guard**, verify-after-write, and **Secured Traceability (2901)**
  stamping in the same session.
- **Automatic backup** of the current configuration before every write
  (`~/.local/share/stellantis-config-messer/backup/<VIN>/<ECU>/<timestamp>.csv`).
- **Restore from backup** (Tools menu) — load a backup CSV, diff against the live config and
  write back the differing zones in one go.
- **DTC read / clear** with decoded fault codes (Bxxxx / Uxxxx + FTB + status) from the
  open DTC description set; unknown codes fall back to the bare number.
- **Interfaces**: Arduino (serial) or Demo — pick from the top bar.
- Reads and shows the **VIN** in the title bar.
- **Modern dark UI**, English / Finnish, and settings (language, interface, port) are
  remembered across restarts in `StellantisConfigMesser.ini`.
- **Search box** to filter zones/fields by name, plus a **decoded-only** toggle that hides
  raw-hex zones.

## 2004–2010 support (KWP2000 / KWP-on-CAN)

Older PSA ECUs (AEE2004) speak KWP2000 over CAN rather than UDS. The app handles both:

- Full KWP2000 module definitions for **BSI2004** (body control), **CMB2004** (instrument
  cluster), **EMF2004** (multifunction display), **RD4_2004** (radio/AUX), **CLIM_2004**
  (climate), **AAS_2004** (parking aid) and **BSM_2004** (engine fusebox), with English &
  Finnish field descriptions, plus their fault-code descriptions and Demo-mode support.
- **KWP-on-CAN** read/write (session `10C0`, 2-hex zones via `21`/`3B`, configuration
  security `27 83`/`27 84`).
- **Classic BSI (2004)** tool (Tools menu) — pick the make (auto-detected from the VIN) and
  model, and the app builds a KWP-on-CAN BSI2004 module, preferring the open PSA-RE field
  layout for decoding.

## Open telecoding data (PSA-RE)

Alongside the PyPSADiag maps, the app bundles **open, GPL-licensed** AEE2004 BSI telecoding
maps converted from [prototux/PSA-RE](https://github.com/prototux/PSA-RE):

- `bsi-open-zones.json` — fixed-bit config zones (80/81/82/B1/BA/FE).
- `bsi-mapped-params.json` — the mapped parameter tables (84/87/B2–B9/BD/C0–CD/D2/D3).
- **Build mapped zones (35-table)** tool (Tools menu) — reads the ECU's own parameter-presence
  table (`35 <root> …`) and packs the supported parameters in the ECU's index order (sub-byte
  params from the LSB, byte-aligned above), so only the fields the car actually supports are
  shown. Offline it falls back to a best-effort pack-all.

No proprietary Diagbox data is bundled.

## Requirements

- A 64-bit Linux desktop (X11 or Wayland with XWayland), glibc 2.35+ (Ubuntu 22.04,
  Debian 12, Fedora 36, Mint 21 or newer). The AppImage bundles the Mono runtime — nothing
  to install. If AppImages don't start, install FUSE 2 (`sudo apt install libfuse2t64` or
  `libfuse2`) or run it with `--appimage-extract-and-run`.
- **Arduino Uno + MCP2515 CAN shield** flashed with
  [arduino-psa-diag](https://github.com/ludwig-v/arduino-psa-diag) (115200 baud) — or none,
  for **Demo** mode.
- An OBD adapter wiring the correct CAN-DIAG pins (3/8 on older PSA, 6/14 on newer).

### Serial port access

The Arduino shows up as `/dev/ttyACM0` (genuine Uno) or `/dev/ttyUSB0` (CH340 / FTDI clones).
**Autodetect** finds it from its USB id. Your user must be allowed to open it:

```bash
sudo usermod -aG dialout $USER   # then log out and back in
```

Two common gotchas:
- **brltty** (Ubuntu/Mint) grabs CH340 clones, so the port disappears right after plugging in.
  Fix it with `sudo apt remove brltty`.
- **ModemManager** probes new `ttyACM` ports for a few seconds after plugging in. Wait a moment
  before Connect, or stop it with `sudo systemctl stop ModemManager`.

## Run

```bash
chmod +x StellantisConfigMesser-*-x86_64.AppImage
./StellantisConfigMesser-*-x86_64.AppImage
```

## Settings and data

- Settings: `~/.config/stellantis-config-messer/StellantisConfigMesser.ini`
- Backups, change log, logs: `~/.local/share/stellantis-config-messer/`
- Your own copies of `zones.json`, `dtc.json`, `diagbox_overlay.json` or `can2004-zones.json`
  in `~/.local/share/stellantis-config-messer/` override the bundled ones.

```
[settings]
lang=fi|en
transport=Arduino|Demo
port=/dev/ttyACM0
pin=0|1      ; 1 shows the immobiliser PIN-read button (your own car only); default 0
```

## Build

With Mono (`sudo apt install mono-devel libgdiplus`):

```bash
./build-linux.sh                       # -> build/StellantisConfigMesser.exe
mono build/StellantisConfigMesser.exe  # run without packaging
```

The AppImage is built by `packaging/build-appimage.sh` (mkbundle + bundled libgdiplus),
which CI runs in an Ubuntu 22.04 container (`.github/workflows/linux-appimage.yml`). Pushing a
`v*` tag publishes the AppImage as a GitHub release.

The source is pure-ASCII (non-ASCII text is `\uXXXX`-escaped). It still compiles on Windows
with the .NET Framework `csc.exe` (same references, without `/platform:x86`).

## Zone map (`zones.json`)

The app is data-driven: it reads `zones.json` describing modules, keys, zones and fields,
plus `dtc.json` for fault-code descriptions. Generate both with:

```
pwsh build-zones.ps1   # PowerShell 7 (Linux: snap/apt package 'powershell')
```

`build-zones.ps1` is **self-contained**: it downloads every field map from
[Barracuda09/PyPSADiag](https://github.com/Barracuda09/PyPSADiag) — including the BSI2010
body-control map and the TELEMAT/RCC infotainment map — and the DTC description set, then
converts them to the app's schema. **No Diagbox required**, and every field map ships from
open sources. (Pre-built releases ship a ready-made `zones.json` / `dtc.json`.)

## ⚠️ Disclaimer

Telecoding ECUs can misconfigure or, in rare cases, brick modules, and can enable features
your car's hardware does not support. **Use entirely at your own risk**, on a vehicle you
own, with a stable power supply. Always keep the automatic backups. The authors take no
responsibility for any damage. This project is not affiliated with Stellantis/PSA.

## Credits

This project stands on the shoulders of the PSA reverse-engineering community:

- **[Barracuda09/PyPSADiag](https://github.com/Barracuda09/PyPSADiag)** — zone/field JSON
  maps, DTC descriptions and overall reference. (GPL)
- **[ludwig-v/arduino-psa-diag](https://github.com/ludwig-v/arduino-psa-diag)** — the Arduino
  diagnostic firmware and ECU zone/key documentation.
- **[ludwig-v/psa-seedkey-algorithm](https://github.com/ludwig-v/psa-seedkey-algorithm)** —
  seed/key algorithm and ECU key list.
- **[prototux/PSA-RE](https://github.com/prototux/PSA-RE)** — the UDS security (seed/key)
  algorithm source and constants.

## License

GPL-3.0 — see [LICENSE](LICENSE). (Derived in part from GPL-licensed PyPSADiag.)
