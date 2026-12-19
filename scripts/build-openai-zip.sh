#!/usr/bin/env bash
# Builds the ZIP for the OpenAI plugin upload: dist/fusebase-apps-openai-<version>.zip
# OpenAI app setup rejects host-only MCP keys and needs the auth in extensions["com.openai"].auth,
# so the ZIP gets its own .mcp.json. Claude-only parts (.claude-plugin, hooks) are left out.
set -euo pipefail
cd "$(dirname "$0")/.."
src=plugins/fusebase-apps
version=$(node -p "require('./$src/.codex-plugin/plugin.json').version")
out="$PWD/dist/fusebase-apps-openai-$version.zip"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git archive HEAD:"$src" | tar -x -C "$tmp"
rm -rf "$tmp/.claude-plugin" "$tmp/hooks"

node - "$tmp/.mcp.json" <<'JS'
const fs = require("fs");
const file = process.argv[2];
const mcp = JSON.parse(fs.readFileSync(file, "utf8"));
for (const server of Object.values(mcp.mcpServers)) {
  const origin = new URL(server.url).origin;
  for (const key of Object.keys(server)) if (key !== "type" && key !== "url") delete server[key];
  server.extensions = {
    "com.openai": {
      auth: {
        type: "oauth",
        authorizationUrl: `${origin}/authorize`,
        tokenUrl: `${origin}/token`,
        registrationUrl: `${origin}/register`,
        client: { mode: "dcr" },
      },
    },
  };
}
fs.writeFileSync(file, JSON.stringify(mcp, null, 2) + "\n");
JS

mkdir -p dist
rm -f "$out"
(cd "$tmp" && zip -qr -X "$out" .)
echo "$out"
