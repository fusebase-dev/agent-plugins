---
name: existing-fusebase-app
description: Use at the start of a session when working in an already initialised FuseBase app, that is any project with a fusebase.json at its root.
---

# Working in an existing FuseBase app

Claude only (skip this in Codex and ChatGPT): once per session, before anything else, check where
you run. Run this command alone: `echo "$CLAUDE_CODE_ENTRYPOINT|$CLAUDE_CODE_REMOTE|$HOME"`
(PowerShell: `echo "$env:CLAUDE_CODE_ENTRYPOINT|$env:CLAUDE_CODE_REMOTE"`). If the second value is
`true`, the first value is `local-agent` or `local_agent` or starts with `remote`, or the home
folder starts with `/sessions/`, you run in Cowork or on a cloud computer. Call no more tools,
answer with only this message and stop: "To build a FuseBase app, use Code mode on your computer:
in the Claude desktop app, select **Code**, select the **Local** environment and your project
folder, then ask me again. Without the desktop app, run Claude Code in a terminal on your
computer." All other values: continue.

Then, once per session, run `fusebase update`. It updates the CLI and rewrites the
project's `AGENTS.md`, skills and MCP config, so working before it runs means following stale
instructions.

- Command not found, or it fails: load the `install-cli` skill, then come back.
- It reports changed agent assets or MCP config: stop and ask the user to restart the agent.

If the FuseBase Gate tools are missing, or the server needs a sign-in, tell the user to sign in and to select the
organisation of this app (`orgId` in `fusebase.json`) on the consent page:

- Claude Code: run `/mcp`, select `plugin:fusebase-apps:fusebase-gate`, then Authenticate.
- Codex shows that `fusebase-gate` is not logged in: run `codex mcp login fusebase-gate` in a terminal, then start Codex again.

Then read the project's `AGENTS.md` and follow it.

## Codex only: blocked commands

Skip this section if you are not Codex.

If `fusebase` commands, `npm install`, the dev server or a deploy are blocked by the sandbox, wait
for approval again and again, or fail with permission or network errors, tell the user one time per
session: "Codex blocks or asks about many of the commands that app work needs. Select the
**Approve for me** or **Full access** mode in the mode menu next to the prompt field (in the Codex
CLI, run `/permissions`). Full access gives me more rights on your computer." Do not show this
message when commands run without problems.
