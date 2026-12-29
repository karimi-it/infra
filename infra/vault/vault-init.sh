#!/bin/sh
# Runs on every "docker compose up": init once, save keys, then unseal all nodes.
NODES="${NODES:-http://vault-1:8200 http://vault-2:8200 http://vault-3:8200}"
KEYS="${KEYS:-/keys/vault-keys.txt}"
LEADER="${NODES%% *}"
export VAULT_ADDR="$LEADER"

# wait until the first node answers (exit code 1 = not reachable)
until vault status >/dev/null 2>&1; [ $? -ne 1 ]; do sleep 2; done

vault operator init -status >/dev/null 2>&1
case $? in
  2)
    touch "$KEYS" || { echo "cannot write $KEYS"; exit 1; }
    if [ -s "$KEYS" ]; then
      mv "$KEYS" "$KEYS.old-$(date +%s)"
    fi
    out=$(vault operator init) || exit 1
    echo "$out" > "$KEYS"
    echo "keys saved to vault/keys/vault-keys.txt"
    ;;
  0) echo "already initialized" ;;
  *) echo "cannot read vault status"; exit 1 ;;
esac

[ "${AUTO_UNSEAL:-true}" = "true" ] || exit 0
[ -s "$KEYS" ] || { echo "no key file: unseal manually"; exit 1; }

for node in $NODES; do
  export VAULT_ADDR="$node"
  tries=0
  until vault status >/dev/null 2>&1; do
    for key in $(sed -n 's/^Unseal Key [0-9]*: *//p' "$KEYS" | tr -d '\r' | head -n 3); do
      vault operator unseal "$key" >/dev/null 2>&1
    done
    tries=$((tries + 1))
    [ $tries -ge 60 ] && { echo "could not unseal $node"; exit 1; }
    sleep 2
  done
  echo "unsealed $node"
done
