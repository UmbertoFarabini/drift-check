#!/usr/bin/env bash
# DriftHunter — il guardiano (versione LOCALE).
# Fa un plan e ti dice se c'è drift.  Exit: 0 = ok · 2 = DRIFT · 1 = errore.
# Uso:  ./drift-check.sh
set -uo pipefail
cd "$(dirname "$0")/terraform" || { echo "❌ cartella terraform/ non trovata"; exit 1; }

echo "🔍 DriftHunter — controllo drift $(date '+%Y-%m-%d %H:%M')"
terraform plan -detailed-exitcode -no-color -input=false > /tmp/drift-plan.txt 2>&1
code=$?

case "$code" in
  0) echo "✅ Nessun drift: codice e cloud sono allineati." ;;
  2) echo "⚠️  DRIFT RILEVATO — qualcuno ha toccato l'infrastruttura a mano:"
     grep -E "will be updated|will be destroyed|must be replaced|forces replacement" \
       /tmp/drift-plan.txt | sed 's/^/    /' | head
     echo "    (piano completo in /tmp/drift-plan.txt)"
     exit 2 ;;
  *) echo "❌ Errore nel plan (credenziali/backend?). Vedi /tmp/drift-plan.txt"
     exit 1 ;;
esac
