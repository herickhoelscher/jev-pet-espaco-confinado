#!/usr/bin/env bash
# Desliga as VMs e o DHCP do laboratorio (a bridge fica, nao atrapalha).
AQUI=$(cd "$(dirname "$0")" && pwd)
ESTADO=${ESTADO:-$AQUI/estado}
for f in "$ESTADO"/*.pid; do
  [ -f "$f" ] || continue
  kill "$(cat "$f")" 2>/dev/null && echo "parou: $(basename "$f" .pid)"
  rm -f "$f"
done
rm -f /tmp/rex.mon /tmp/bob.mon /tmp/xlm.mon /tmp/rex.ser /tmp/bob.ser /tmp/xlm.ser
