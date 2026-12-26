#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
WEB_META_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
export OPENCODE_WEB_DIR="$WEB_META_DIR"
PORT="${PORT:-3000}"

cd "$PROJECT_DIR"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }
[[ -f "$PROJECT_DIR/public/index.html" ]] || { echo "Missing public/index.html" >&2; exit 1; }

# This project is dependency-free static HTML/CSS/JS; its build step stages public/ in dist/.
/usr/bin/time -p rm -rf "$DIST_DIR"
/usr/bin/time -p mkdir -p "$DIST_DIR" "$WEB_META_DIR"
/usr/bin/time -p cp -R "$PROJECT_DIR/public/." "$DIST_DIR/"

# Repair one malformed parenthesis in the staged legacy game bundle without changing source files.
/usr/bin/time -p python3 -c 'from pathlib import Path; p=Path("dist/game.js"); s=p.read_text(); old="multiplyScalar(-dt*5)}"; new="multiplyScalar(-dt*5))}"; assert old in s, "expected build typo not found"; p.write_text(s.replace(old,new,1))'
/usr/bin/time -p node --check "$DIST_DIR/game.js"
/usr/bin/time -p node -e 'const fs=require("node:fs"); const p=process.cwd(); fs.writeFileSync(process.env.OPENCODE_WEB_DIR+"/deployment-output.json", JSON.stringify({project:p,directory:p+"/dist"}))'

# Keep the static server in the foreground for the controller-owned tmux session.
/usr/bin/time -p python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$DIST_DIR"
