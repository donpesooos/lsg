#!/bin/bash
# server.sh — Serveur local LSG
# Usage : bash server.sh
# Puis ouvre http://localhost:8080/lsg_vitrine_mobile.html
#       ou  http://localhost:8080/lsg-admin.html

PORT=8080
DIR="$(cd "$(dirname "$0")" && pwd)"

echo ""
echo "  🎵 LSG — Serveur local"
echo "  ────────────────────────────────"
echo "  📁 Dossier : $DIR"
echo "  🌐 Port    : $PORT"
echo ""
echo "  Vitrine  → http://localhost:$PORT/lsg_vitrine_mobile.html"
echo "  Admin    → http://localhost:$PORT/lsg-admin.html"
echo ""
echo "  CTRL+C pour arrêter"
echo ""

cd "$DIR"

# Python 3 (préféré)
if command -v python3 &>/dev/null; then
  python3 -m http.server $PORT
# Python 2 fallback
elif command -v python &>/dev/null; then
  python -m SimpleHTTPServer $PORT
else
  echo "❌ Python non trouvé. Installe Python 3 depuis python.org"
  exit 1
fi
