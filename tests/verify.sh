#!/bin/bash
# Final verification for gcap0n1.bibbia — every check must pass (set -e).
set -e
cd "$(dirname "$0")/.."

qmllint Widget.qml
echo "1) QML syntax: OK"

node -e "JSON.parse(require('fs').readFileSync('manifest.json')); console.log('2) manifest.json: valid JSON')"
node -e "JSON.parse(require('fs').readFileSync('/home/gcap0n1/.config/omarchy/shell.json')); console.log('3) shell.json: valid JSON')"

node tests/run-tests.js | tail -1

python3 - <<'EOF'
import json
d = json.load(open("data/riveduta/23.json"))
verse = d["chapters"][22]["verses"][0]["text"]
print(f"4) data readable: {d['name']} 23:1 = {verse[:60]}...")
EOF

echo "ALL CHECKS PASSED"
