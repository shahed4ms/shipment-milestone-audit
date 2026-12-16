#!/bin/sh
set -eu
cd "$(dirname "$0")"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc audit.swift -o "$work/shipment-audit"
"$work/shipment-audit" demo.json > "$work/actual"
cat > "$work/expected" <<'DEMO'
PKG-01: complete
PKG-02: awaiting shipped
PKG-03: review milestone sequence
DEMO
diff -u "$work/expected" "$work/actual"
echo 'PASS: complete, pending and out-of-sequence shipments'
cat > "$work/duplicate.json" <<'DEMO'
[{"id":"PKG-01","milestones":[]},{"id":"PKG-01","milestones":["packed"]}]
DEMO
if "$work/shipment-audit" "$work/duplicate.json" > "$work/out" 2> "$work/err"; then
    echo 'FAIL: duplicate shipment was accepted' >&2
    exit 1
fi
test ! -s "$work/out"
grep -q 'duplicate shipment ID: PKG-01' "$work/err"
echo 'PASS: duplicate shipment rejected without partial output'
