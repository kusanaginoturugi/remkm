#!/bin/sh
# remkm-case.scad から STL（tray / lid / both）を書き出し、both.stl を OrcaSlicer の CLI でスライスする。
# スライスの設定は slicer/ の 3 つ（KP3S・0.2 mm・PLA。2026-12-08 に GUI で刷った G-code の設定を写したもの）。
# 2026-12-09 に蓋の反り対策で、ファンを最初の 3 層は止めて 5 層目で 100%、ベッド 60 °C、外周に 5 mm のブリムにした。
# 同日、天面の刻印の口が 1 層目のつぶれでふさがったので、象の足の補正を 0.2 → 0.3 mm にした。
# 出力は both_PLA_<推定時間>.gcode。前の both_PLA_*.gcode は消す。
#   ./build.sh          STL と G-code
#   ./build.sh stl      STL だけ
set -eu
cd "$(dirname "$0")"

for p in tray lid both; do
    openscad -q -D "part=\"$p\"" -o "$p.stl" remkm-case.scad
done
[ "${1:-}" = stl ] && exit 0

out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
orca-slicer --load-settings "slicer/machine.json;slicer/process.json" \
    --load-filaments slicer/filament.json --slice 0 --outputdir "$out" both.stl > "$out/log.txt" 2>&1 \
    || { tail -20 "$out/log.txt" >&2; exit 1; }

# "; estimated printing time (normal mode) = 53m 15s" → 53m15s
t=$(sed -n 's/^; estimated printing time (normal mode) = //p' "$out/plate_1.gcode" | head -1 | tr -d ' ')
rm -f both_PLA_*.gcode
mv "$out/plate_1.gcode" "both_PLA_$t.gcode"
echo "both_PLA_$t.gcode"
