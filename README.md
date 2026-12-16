# Shipment Milestone Audit

Warehouse staff can use this CLI to spot shipments whose tracking records skip or repeat a milestone. It also shows the next expected milestone for each unfinished shipment.

## Skills demonstrated

Swift JSON decoding and validation of ordered state transitions. The tool compares each history with the expected sequence of packed, shipped, and delivered.

## Setup and example

With Swift 5.7 or later installed, run these commands in the project directory.

```sh
swiftc audit.swift -o shipment-audit
./shipment-audit demo.json
sh test.sh
```

The demo contains synthetic shipments. One example entry is {"id":"PKG-02","milestones":["packed"]}. The full demo prints the following report.

```text
PKG-01: complete
PKG-02: awaiting shipped
PKG-03: review milestone sequence
```

## Limitations

The sequence is fixed and assumes records arrive in chronological order. The tool reads local JSON, with no carrier integration, tracking timestamps, or delivery estimates.

## Resume bullet

Built a Swift CLI that decodes shipment histories and detects skipped milestones. Tested complete, pending, and out-of-sequence shipments and verified that duplicate IDs abort the report before output.
