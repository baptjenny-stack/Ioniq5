#!/bin/bash
# Debug scenarios A+B du banc aa-navfocus, avec conservation du log du B.
set -u
T=/tmp/nftest
rm -rf "$T"
# le banc complet recree tout ; on le regenere puis on ne garde que A+B
tr -d '\r' < /mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio/aa-navfocus/test/test_arm.sh > /tmp/tfull.sh
awk '/^echo "== C\./{exit} {print}' /tmp/tfull.sh > /tmp/tab.sh
timeout 100 bash /tmp/tab.sh 2>&1 | grep -E '^==|^  (PASS|ECHEC)'

echo "===== copie de test : la couture nf_mapped ====="
grep -n "nf_mapped" "$T/arm.test.sh" | head -3
echo "===== arm.log final (= scenario B) ====="
cat "$T/mod/arm.log" 2>/dev/null
echo "===== fifo_b.log ====="
cat "$T/run_ndg/fifo_b.log" 2>/dev/null
echo "===== inject_calls.log ====="
cat "$T/inject_calls.log" 2>/dev/null
pkill -x sleeper 2>/dev/null
exit 0
