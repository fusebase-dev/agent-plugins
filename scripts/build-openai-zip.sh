#!/usr/bin/env bash
# Builds the ZIP for the OpenAI plugin upload from the committed HEAD:
# dist/fusebase-apps-openai-<version>.zip
# OpenAI app setup rejects host-only MCP keys and needs the auth in extensions["com.openai"].auth,
# so the ZIP gets its own .mcp.json. Claude-only parts (.claude-plugin, hooks) are left out.
set -euo pipefail
cd "$(dirname "$0")/.."
src=plugins/fusebase-apps
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

git archive HEAD:"$src" | tar -x -C "$tmp"
rm -rf "$tmp/.claude-plugin" "$tmp/hooks"

# OpenAI listing rules: fail here, not in the upload findings.
node -e '
const manifest = require(process.argv[1]);
const i = manifest.interface;
const errors = [];
const cases = manifest.extensions?.["com.openai"]?.review?.test_cases ?? {};
const positive = cases.positive ?? [];
const negative = cases.negative ?? [];
if (positive.length !== 5) errors.push(`review.test_cases.positive must have 5 cases, it has ${positive.length}`);
if (negative.length !== 3) errors.push(`review.test_cases.negative must have 3 cases, it has ${negative.length}`);
for (const c of positive)
  for (const k of ["description", "prompt", "tools_triggered", "expected_behavior"])
    if (typeof c[k] !== "string" || !c[k].trim()) errors.push(`positive case "${c.prompt}" needs ${k} as a string`);
for (const c of negative)
  for (const k of ["description", "prompt"])
    if (typeof c[k] !== "string" || !c[k].trim()) errors.push(`negative case "${c.prompt}" needs ${k} as a string`);
if (i.shortDescription.length > 30) errors.push("interface.shortDescription must be 30 characters or fewer");
if (i.displayName.length > 30) errors.push("interface.displayName must be 30 characters or fewer");
for (const k of ["websiteURL", "supportURL", "privacyPolicyURL", "termsOfServiceURL"])
  if (!/^https:\/\//.test(i[k] || "")) errors.push(`interface.${k} must be an https URL`);
if (errors.length) { console.error(errors.join("\n")); process.exit(1); }
' "$tmp/.codex-plugin/plugin.json"

node - "$tmp/.mcp.json" <<'JS'
const fs = require("fs");
const file = process.argv[2];
const mcp = JSON.parse(fs.readFileSync(file, "utf8"));
for (const server of Object.values(mcp.mcpServers)) {
  const origin = new URL(server.url).origin;
  // No headers here: Gate gives the full tool list on <MCP path>/schemas. The token
  // resource stays the plain MCP URL, the only resource Gate accepts.
  const resource = server.url;
  server.url = `${server.url.replace(/\/+$/, "")}/schemas`;
  for (const key of Object.keys(server)) if (key !== "type" && key !== "url") delete server[key];
  server.extensions = {
    "com.openai": {
      auth: {
        type: "oauth",
        authorizationUrl: `${origin}/authorize`,
        tokenUrl: `${origin}/token`,
        registrationUrl: `${origin}/register`,
        resource,
        client: { mode: "dcr" },
      },
    },
  };
}
fs.writeFileSync(file, JSON.stringify(mcp, null, 2) + "\n");
JS

version=$(node -p "require('$tmp/.codex-plugin/plugin.json').version")
out="$PWD/dist/fusebase-apps-openai-$version.zip"
mkdir -p dist
rm -f "$out"
(cd "$tmp" && zip -qr -X "$out" .)
echo "$out"
