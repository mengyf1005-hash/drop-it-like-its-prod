#!/bin/sh
# Tests for Drop It Like It's Prod —
# u-cukimbekk-drop-it-like-it-s-prod-97590611
# Verifies: single line, 1-280 chars, deterministic output,
# output matches line.txt, no personal information.
set -eu
cd "$(dirname "$0")"

fail=0
check() { # check <name> <command...>
  name="$1"; shift
  if "$@"; then echo "PASS: $name"; else echo "FAIL: $name"; fail=1; fi
}

LINE=$(cat line.txt)
LEN=$(wc -c < line.txt | tr -d ' ')
NLINES=$(grep -c '' line.txt || true)

check "line.txt exists and is non-empty" test -s line.txt
check "single line (exactly 1 line)" test "$NLINES" -eq 1
check "no trailing newline" test "$(tail -c 1 line.txt | wc -l | tr -d ' ')" -eq 0
check "174 chars, within 1-280 gate" test "$LEN" -le 280
check "char count is 174" test "$LEN" -eq 174
check "at least 1 char" test "$LEN" -ge 1
check "no newline characters in line" test "$(wc -l < line.txt | tr -d ' ')" -eq 0
check "mentions the production database" grep -q "production database" line.txt
check "mentions 14 million rows" grep -q "14 million rows" line.txt
check "punch lands at the end" grep -q "the backup is from March" line.txt

# Determinism: run main.ts twice, compare bytes
rm -rf /tmp/drop-it-like-its-prod-out1 /tmp/drop-it-like-its-prod-out2
MAKEFUN_OUTPUT_DIR=/tmp/drop-it-like-its-prod-out1 node main.ts
MAKEFUN_OUTPUT_DIR=/tmp/drop-it-like-its-prod-out2 node main.ts
check "main.ts run 1 produced entry.txt" test -s /tmp/drop-it-like-its-prod-out1/entry.txt
check "two runs byte-identical" cmp -s /tmp/drop-it-like-its-prod-out1/entry.txt /tmp/drop-it-like-its-prod-out2/entry.txt
check "entry.txt matches line.txt byte-for-byte" cmp -s /tmp/drop-it-like-its-prod-out1/entry.txt line.txt
check "entry.txt is 174 bytes" test "$(wc -c < /tmp/drop-it-like-its-prod-out1/entry.txt | tr -d ' ')" -eq 174
check "entry.txt is a single line" test "$(grep -c '' /tmp/drop-it-like-its-prod-out1/entry.txt)" -eq 1

# No personal information in the deliverable files (test.sh itself is
# excluded: it contains the search patterns as literals).
check "no email addresses in deliverables" sh -c '! grep -E "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}" line.txt main.ts README.md LICENSE BRIEF.md'
check "no home paths in deliverables" sh -c '! grep -F "/home/hatch" line.txt main.ts README.md LICENSE BRIEF.md'
check "no phone-like strings in deliverables" sh -c '! grep -E "1[0-9]{10}" line.txt main.ts README.md LICENSE BRIEF.md'

if [ "$fail" -eq 0 ]; then echo "ALL TESTS PASSED"; else echo "SOME TESTS FAILED"; exit 1; fi
