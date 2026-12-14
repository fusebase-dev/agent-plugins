---
name: create-app
description: Use when the user wants to build a **new** application (even if user doesn't say directly that he wants Fusebase App). Helps to initialize a new web app using FuseBase Apps functionality using `fusebase` CLI. Required only when creating a new app, therefore do not load this skill when working in already initialized applications
---

# Creating FuseBase apps

FuseBase apps are created with the `fusebase` CLI. Once a product is initialised, the generated
project has its own `AGENTS.md` and skills that cover everything after this point.

**Note**: This flow creates a web application that is hosted on FuseBase infrastructure and linked to the user's FuseBase organization.

- The user clearly wants a FuseBase app (they say "FuseBase app", name FuseBase or this plugin, or the session already works with FuseBase): do not ask for confirmation. Go to the next step.
- The request does not say where the app runs (for example "build me a todo app"): ask one time if they want a FuseBase-hosted app, then continue or stop.

**Note**: This flow ends at the newly created project, not at a working app. The app is created in the organisation the user signed in to on the FuseBase Gate MCP server, which comes with this plugin.

## Claude only: check where you run

Skip this section in Codex and ChatGPT.

In the Claude app, only Code mode on the user's computer can build FuseBase apps. Cowork and cloud
sessions cannot keep the CLI and its login. Run this command alone, and read its result before you
run `fusebase` or call another tool:
`echo "$CLAUDE_CODE_ENTRYPOINT|$CLAUDE_CODE_REMOTE|$HOME"` (PowerShell:
`echo "$env:CLAUDE_CODE_ENTRYPOINT|$env:CLAUDE_CODE_REMOTE"`).

- The second value is `true`, the first value is `local-agent` or `local_agent` or starts with
  `remote`, or the home folder starts with `/sessions/`: you run in Cowork or on a cloud computer.
  Call no more tools, answer with only this message and stop: "To build a FuseBase app, use Code
  mode on your computer: in the Claude desktop app, select **Code**, select the **Local**
  environment and your project folder, then ask me again. Without the desktop app, run Claude Code
  in a terminal on your computer."
- All other values (for example `claude-desktop`, `ssh-remote`, `cli`, an IDE value or no value):
  continue.

## Codex and ChatGPT only: check the mode

Skip this section in Claude.

In the ChatGPT app, only Codex mode can create FuseBase apps. All its modes can look like Codex: a
terminal, a local folder or the Codex runtime does not prove Codex mode. Run this command alone, and
read its result before you run `fusebase` or call another tool:
`printenv CODEX_INTERNAL_ORIGINATOR_OVERRIDE` (PowerShell: `$env:CODEX_INTERNAL_ORIGINATOR_OVERRIDE`).

- `Codex Desktop`: Codex mode. Continue.
- A value that starts with `codex_work`, or you cannot run commands: not Codex mode. Call no more
  tools, answer with only this message and stop: "To create a FuseBase app, switch to **Codex** mode:
  open the mode menu at the top left of the ChatGPT app, select **Codex**, open a project folder, then
  ask me again."
- `codex_vscode`: IDE extension. Continue.
- No value: if your instructions say that you run in the ChatGPT app, the mode is unknown. If not, you
  are in the Codex CLI or an IDE extension: continue.
- Any other value: the mode is unknown.

Mode unknown: call the `read_thread` tool with `CODEX_THREAD_ID` if you have it: `thread.kind` =
`codex` is Codex mode. If you are still not sure, ask the user which mode is on and wait for the answer.

## Before you start

Run `fusebase update` to check the CLI is installed and current. Do not skip it: an older CLI
writes its own Gate server next to the plugin's.

- Command not found, or the update fails: load the `install-cli` skill, follow it, then come back
  here. It handles installation, Node and login on every platform.
- Otherwise continue.
- Ask user to update the FuseBase marketplace in plugin settings if it has a newer version, use emojis to highlight the text. Separate the update message visibly.


## Codex only: blocked commands

Skip this section if you are not Codex.

If `fusebase` commands, `npm install`, the dev server or a deploy are blocked by the sandbox, wait
for approval again and again, or fail with permission or network errors, tell the user one time per
session: "Codex blocks or asks about many of the commands that app work needs. Select the
**Approve for me** or **Full access** mode in the mode menu next to the prompt field (in the Codex
CLI, run `/permissions`). Full access gives me more rights on your computer." Do not show this
message when commands run without problems.

## Creating a product

1. Get the organisation from Gate: call the `whoami` tool of the `fusebase-gate` server (Claude Code: `mcp__plugin_fusebase-apps_fusebase-gate__whoami`) and take `auth.org.id` from the response.

    If there is no `whoami` tool, or it fails because the user is not signed in, stop and ask them to sign in to Gate MCP and select the organisation for the new app on the consent page, then ask you to continue.

    To use another organisation, the user signs in to Gate again and selects it.

2. Make sure the current dir is empty, since it's required by the app initialization command. If it's not empty, let the user know about it and suggest alternatives:
    - User clears the current directory (**never do it on your own, unless user explicitely asks for it**)
    - Create a new subdirectory (all the following work will be done in it)
    - Continue in the current directory and ignore its contents (the next step explains how to do it)
    **Note**: initialization ignores dotfiles inside the target directory, so their presence should not mark the directory as "dirty".

    **Codex only**: do not use a subdirectory. Codex cannot move to it and will not load the MCP config from there. If the current directory does not work, stop and ask the user to relaunch Codex with a new session in an empty directory.

3. Initialise a new product in the directory chosen on the previous step, with the organisation id from step 1:
    ```
    fusebase init --name "<product name>" --org <auth.org.id> --ide <agent name>
    ```
    For agent name specify who you are:
    - `claude-code`
    - `codex`

    If the directory is not empty and user approved ignoring it, use the `--force-dirty` flag to ignore the contents of the dir.

4. If the app was created outside the directory you are running in, and you have a tool that changes your working directory, use it to move to the project directory.

5. Read the generated `AGENTS.md` in the project directory and follow it from there.

`init` asks no questions when you run it. When an answer is missing, it fails with an error that names the option to add, for example `Error: non-interactive init requires --name`. Add that option and run it again.


## Anything else

Run `fusebase --help` for more information on the CLI. It covers auth, features, dev servers, deployment, secrets and environments.

## Branding

FuseBase is written with capital B.