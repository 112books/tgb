#!/usr/bin/env bash
# Bateria de proves de tgb contra un mock de la Bot API. No toca xarxa ni el token real.
set -uo pipefail

PORT=$(printenv PORT)
[ -z "$PORT" ] && PORT=8791
SRC="$(cd "$(dirname "$0")/.." && pwd)"
TGB="$SRC/tgb"
DIR="$(mktemp -d)"
export TGB_API_BASE="http://127.0.0.1:$PORT"
export TGB_CONFIG_DIR="$DIR/conf"
export TGB_STATE_DIR="$DIR/st"
mkdir -p "$TGB_CONFIG_DIR" "$TGB_STATE_DIR"
printf '{"token":"1:abc","chat_id":42,"allow_ids":[42]}' > "$TGB_CONFIG_DIR/config.json"
chmod 600 "$TGB_CONFIG_DIR/config.json"

python3 "$SRC/test/mock_telegram.py" "$PORT" & MOCK=$!
trap 'kill $MOCK 2>/dev/null; rm -rf "$DIR"' EXIT
sleep 0.8

pass=0; fail=0
ok() {
  if [ "$1" = "$2" ]; then pass=$((pass+1)); printf '  ok   %s\n' "$3"
  else fail=$((fail+1)); printf '  FAIL %s (esperat «%s», obtingut «%s»)\n' "$3" "$1" "$2"; fi
}
inject() { curl -s -X POST "localhost:$PORT/inject" -d "$1" >/dev/null; }

echo "tgb — proves"

MID=$("$TGB" send --quiet --project sbb "hola"); rc=$?
ok 0 "$rc" "send retorna 0"
ok 100 "$MID" "send retorna el message_id"

inject '{"message":{"text":"revisa els preus","message_id":900,"chat":{"id":42},"reply_to_message":{"message_id":100}}}'
OUT=$("$TGB" check --project sbb 2>/dev/null); rc=$?
ok 0 "$rc" "check troba la resposta"
ok "[sbb] revisa els preus" "$OUT" "la resposta va al projecte sbb"

"$TGB" check --project sbb >/dev/null 2>&1; ok 3 "$?" "segon check no repeteix"

inject '{"message":{"text":"només sbb","message_id":901,"chat":{"id":42},"reply_to_message":{"message_id":100}}}'
"$TGB" check --project altre >/dev/null 2>&1; ok 3 "$?" "un altre projecte no el veu"

inject '{"message":{"text":"#pocallum arregla el menu","message_id":902,"chat":{"id":42}}}'
OUT=$("$TGB" check --project pocallum 2>/dev/null)
ok "[pocallum] arregla el menu" "$OUT" "prefix #projecte enruta"

inject '{"message":{"text":"atura tot","message_id":903,"chat":{"id":42}}}'
"$TGB" check --project un >/dev/null 2>&1; ok 0 "$?" "projecte A veu el general"
"$TGB" check --project dos >/dev/null 2>&1; ok 0 "$?" "projecte B també"

inject '{"message":{"text":"intrus","message_id":904,"chat":{"id":999}}}'
inject '{"message":{"text":"general 2","message_id":906,"chat":{"id":42}}}'
"$TGB" check --project sbb >/dev/null 2>&1
"$TGB" check --project sbb >/dev/null 2>&1; ok 3 "$?" "xat no autoritzat ignorat"

( sleep 1.2; inject '{"callback_query":{"data":"sí","message":{"message_id":101,"chat":{"id":42}}}}' ) &
OUT=$("$TGB" ask --project sbb "Toco els preus?" -o "sí|no" -t 10 2>/dev/null); rc=$?
ok 0 "$rc" "ask obté resposta"
ok "sí" "$OUT" "ask imprimeix el text del botó"

"$TGB" ask --project sbb "silenci?" -t 2 >/dev/null 2>&1; ok 2 "$?" "ask sense resposta surt amb 2"

inject '{"message":{"text":"no facis push encara","message_id":905,"chat":{"id":42},"reply_to_message":{"message_id":100}}}'
OUT=$(printf '{"hook_event_name":"PostToolUse","cwd":"%s"}' "$DIR" | TGB_PROJECT=sbb "$TGB" hook-inject 2>/dev/null)
case "$OUT" in *'"decision": "block"'*'no facis push encara'*) r=si ;; *) r=no ;; esac
ok si "$r" "hook-inject injecta l'ordre com a JSON"

"$TGB" status "compilant" --project sbb >/dev/null
OUT=$("$TGB" status --project sbb 2>/dev/null); ok "compilant" "$OUT" "status es desa per projecte"
"$TGB" done --project sbb >/dev/null 2>&1
OUT=$("$TGB" status --project sbb 2>/dev/null); ok "(sense estat)" "$OUT" "done neteja l'estat"

CONF_MODE=$(stat -f '%Lp' "$TGB_CONFIG_DIR/config.json" 2>/dev/null || stat -c '%a' "$TGB_CONFIG_DIR/config.json")
ok 600 "$CONF_MODE" "config.json és 600"
INBOX_MODE=$(stat -f '%Lp' "$TGB_STATE_DIR/inbox.jsonl" 2>/dev/null || stat -c '%a' "$TGB_STATE_DIR/inbox.jsonl")
ok 600 "$INBOX_MODE" "inbox.jsonl és 600"
OUT=$("$TGB" config 2>/dev/null)
case "$OUT" in *"1:abc"*) r=leak ;; *) r=ok ;; esac
ok ok "$r" "tgb config no mostra el token"

echo
printf '  %d ok, %d fallides\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
