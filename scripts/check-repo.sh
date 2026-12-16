#!/usr/bin/env bash
# Verifie qu'aucun identifiant reel ni secret apparent n'est dans les fichiers suivis ou indexes.
# Usage : scripts/check-repo.sh          (fichiers suivis + indexes)
cd "$(dirname "$0")/.." || exit 1
FILES=$(git ls-files --cached --others --exclude-standard 2>/dev/null)
[ -z "$FILES" ] && FILES=$(find . -type f -not -path "./.git/*" -not -path "./exports-raw/*")
fail=0

scan() { # $1 = description, $2 = regex ERE, $3 = regex d'exceptions
  hits=$(echo "$FILES" | grep -vE '\.(png|jpg|jpeg|gif|pdf|zip)$' | xargs -r grep -InEi "$2" 2>/dev/null | grep -vE "$3")
  if [ -n "$hits" ]; then
    echo "!! $1"; echo "$hits" | head -20; echo; fail=1
  fi
}

scan "GUID reel detecte (abonnement, tenant, objet ?)" \
  '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}' \
  '00000000-0000-0000-0000-|check-repo.sh|sanitize.py'
scan "Adresse e-mail reelle" \
  '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' \
  '@example\.com|check-repo.sh|sanitize.py|LICENSE'
scan "IP publique (hors plages privees et de documentation)" \
  '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' \
  '\b(10\.|127\.|0\.0\.0\.0|169\.254\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.|203\.0\.113\.|198\.51\.100\.|192\.0\.2\.)|check-repo.sh|sanitize.py|[Vv]ersion'
scan "Motif de secret (mot de passe, jeton, cle, SAS)" \
  '(password|passwd|secret|token|apikey|api_key|client_secret|sig=|sv=20)"?[[:space:]]*[:=][[:space:]]*"?[A-Za-z0-9+/=_%-]{12,}' \
  'check-repo.sh|sanitize.py|<|TODO'

if [ $fail -ne 0 ]; then
  echo "Echec : corrige (ou pseudonymise) avant de commiter."; exit 1
fi
echo "OK : aucun identifiant ni secret apparent."
