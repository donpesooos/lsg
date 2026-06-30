#!/bin/bash
# sync-wiki.sh — Détecte les changements dans les fichiers sources LSG
# Usage : bash sync-wiki.sh
# Si un hash a changé : affiche un avertissement pour déclencher un INGEST dans Cowork

WIKI="/Users/pierre/haha/wiki"
VITRINE_SRC="/Users/pierre/haha/sources-brute/lsg_vitrine_mobile.html"
DATA_SRC="/Users/pierre/haha/lsg-data.json"
VITRINE_HASH="$WIKI/.vitrine-hash"
DATA_HASH="$WIKI/.data-hash"

CHANGED=0

# --- Vérification vitrine ---
VITRINE_CURRENT=$(md5sum "$VITRINE_SRC" 2>/dev/null | awk '{print $1}')
VITRINE_STORED=$(cat "$VITRINE_HASH" 2>/dev/null)

if [ "$VITRINE_CURRENT" = "$VITRINE_STORED" ]; then
  echo "✅ lsg_vitrine_mobile.html — aucun changement."
else
  echo "⚠️  CHANGEMENT DÉTECTÉ : lsg_vitrine_mobile.html"
  echo "   Hash précédent : $VITRINE_STORED"
  echo "   Hash actuel    : $VITRINE_CURRENT"
  CHANGED=1
fi

# --- Vérification lsg-data.json ---
DATA_CURRENT=$(md5sum "$DATA_SRC" 2>/dev/null | awk '{print $1}')
DATA_STORED=$(cat "$DATA_HASH" 2>/dev/null)

if [ "$DATA_CURRENT" = "$DATA_STORED" ]; then
  echo "✅ lsg-data.json — aucun changement."
else
  echo "⚠️  CHANGEMENT DÉTECTÉ : lsg-data.json"
  echo "   Hash précédent : $DATA_STORED"
  echo "   Hash actuel    : $DATA_CURRENT"
  CHANGED=1
fi

# --- Résultat global ---
echo ""
if [ "$CHANGED" = "1" ]; then
  echo "→ Ouvre Cowork et demande à Claude : 'ingest lsg data'"
else
  echo "✅ Tout est à jour — wiki synchronisé."
fi
