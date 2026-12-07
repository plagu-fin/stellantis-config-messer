#!/usr/bin/env bash
# Compile Stellantis Config Messer with Mono on Linux.
# Needs: mono-devel (mcs) — e.g. `sudo apt install mono-devel libgdiplus`
# Output: build/StellantisConfigMesser.exe + data files (run with `mono build/StellantisConfigMesser.exe`)
set -euo pipefail
cd "$(dirname "$0")"
OUT=build
mkdir -p "$OUT"
mcs -nologo -optimize+ -target:winexe -out:"$OUT/StellantisConfigMesser.exe" \
  -r:System.Windows.Forms.dll -r:System.Drawing.dll \
  -r:System.Web.Extensions.dll -r:System.Management.dll \
  ZoneTool.cs
cp zones.json dtc.json bsi-open-zones.json bsi-mapped-params.json "$OUT/"
[ -f logo.png ] && cp logo.png "$OUT/" || true
echo "Built $OUT/StellantisConfigMesser.exe"
