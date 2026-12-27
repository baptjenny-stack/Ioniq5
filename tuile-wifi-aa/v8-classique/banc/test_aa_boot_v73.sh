#!/bin/bash
# Banc PC (WSL) aa-boot v7.3 — la preuve reelle d'association (ping passerelle).
# 3 scenarios : (1) faux OK bloque (status client mais ping KO) -> retry puis vrai OK ;
# (2) vrai OK direct ; (3) jamais de lien reel -> 3 essais -> filet AP honnete.
# Le mock aa-http repond always client+applying=false ; le mock ping echoue les
# LIMIT premiers appels puis passe (compteur + fichier pinglimit).
set -u
S=/mnt/c/Users/kme88/.vibe/scratch/1a832fad-8b6e-4a41-a054-75c66aa33bbc/car-wifi/navprio/aa-boot
F="$S/aa-boot.v73.sh"
fail=0
check(){ if [ "$1" = "$2" ]; then echo "  PASS $3"; else echo "  ECHEC $3 (attendu=[$2] obtenu=[$1])"; fail=1; fi; }
has(){ if echo "$2" | grep -q "$1"; then echo "  PASS $3"; else echo "  ECHEC $3 (manquant [$1])"; fail=1; fi; }
setup(){
  T=/tmp/aab73; rm -rf "$T"; mkdir -p "$T/aa/bin" "$T/wifi" "$T/pbin"
  echo "BOOTMODE=client" > "$T/aa/bootmode.conf"
  echo "static_gw=192.168.1.254" > "$T/wifi/config.conf"
  printf "#!/bin/sh\necho FAUX-AP-FILET\n" > "$T/wifi/ap-up.sh"; chmod 755 "$T/wifi/ap-up.sh"
  cat > "$T/aa/bin/aa-http" <<EOF2
#!/bin/sh
case "\$1 \$2" in
  "POST /mode?value=client") echo "\$(date +%s.%N) POST" >> "$T/posts.log"; echo '{"ok":true}';;
  "GET /status") echo '{"mode":"client","applying":false}';;
  *) echo '{}';;
esac
EOF2
  chmod 755 "$T/aa/bin/aa-http"
  cat > "$T/pbin/ping" <<EOF2
#!/bin/sh
C=\$(cat "$T/pingcount" 2>/dev/null || echo 0); C=\$((C+1)); echo \$C > "$T/pingcount"
L=\$(cat "$T/pinglimit" 2>/dev/null || echo 0)
[ "\$C" -gt "\$L" ] && exit 0
exit 1
EOF2
  chmod 755 "$T/pbin/ping"; echo 0 > "$T/pingcount"
}
echo "== 1. faux OK bloque : status client mais ping KO x2, puis OK =="
setup; echo 2 > "$T/pinglimit"
AA_BOOT_DIR="$T/aa" AA_WIFI_DIR="$T/wifi" AA_BOOT_SETTLE_POLLS=6 AA_BOOT_POLL_S=1 PATH="$T/pbin:$PATH" sh "$F"
check "$?" "0" "exit 0 apres la preuve reelle"
check "$(grep -c POST "$T/posts.log")" "1" "un seul essai (POST)"
check "$(grep -c "lien reel absent" "$T/aa/boot.log")" "2" "2 sondages bloques"
has "ping 192.168.1.254 OK" "$(cat "$T/aa/boot.log")" "client OK avec preuve ping"
echo "== 2. vrai OK direct =="
setup; echo 0 > "$T/pinglimit"
AA_BOOT_DIR="$T/aa" AA_WIFI_DIR="$T/wifi" AA_BOOT_SETTLE_POLLS=6 AA_BOOT_POLL_S=1 PATH="$T/pbin:$PATH" sh "$F"
check "$?" "0" "exit 0"; check "$(grep -c POST "$T/posts.log")" "1" "un seul essai"
echo "== 3. jamais de lien reel : 3 essais -> filet =="
setup; echo 999999 > "$T/pinglimit"
AA_BOOT_DIR="$T/aa" AA_WIFI_DIR="$T/wifi" AA_BOOT_SETTLE_POLLS=2 AA_BOOT_POLL_S=1 PATH="$T/pbin:$PATH" sh "$F"
check "$?" "1" "exit 1"; check "$(grep -c POST "$T/posts.log")" "3" "3 essais (3 POST)"
has "AP de secours (filet)" "$(cat "$T/aa/boot.log")" "filet applique"
echo; [ $fail -eq 0 ] && echo "RESULTAT : TOUS PASS" || echo "RESULTAT : ECHECS"; exit $fail
