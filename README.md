# FuseBase agent plugins

The **FuseBase** plugin (id `fusebase-apps`) lets you create FuseBase apps by asking your coding agent, without
opening a terminal. It works with Claude Code and Codex.

In the ChatGPT app, apps are created only in **Codex** mode. In Work or Chat mode the agent asks you
to switch to Codex mode (mode menu at the top left) and does nothing else.

In the Claude app, apps are built only in **Code** mode with the Local or SSH environment, as in the
Claude Code CLI and the IDE extensions. In Cowork and in cloud sessions the agent asks you to switch to
Code mode on your computer and does nothing else. Chat mode does not load plugins.

## Install

Three ways to install. The first two need your agent's CLI on your `PATH`. The third does not, so
it works everywhere.

### Ask your agent

Paste this into Claude Code or Codex:

```
Install the fusebase-dev/agent-plugins marketplace and the fusebase-apps plugin from it.
```

The agent runs its own CLI to do this. That only works if the CLI is on your `PATH`, which it
often is not when you installed the desktop app alone. If the agent reports that its command was
not found, skip to [installing from the app itself](#install-from-the-app-itself).

### Run the commands yourself

These are the same commands the agent would run, so if asking the agent failed because the CLI was
not found, these will fail the same way. Use the next method instead.

For Claude Code:

```
claude plugin marketplace add fusebase-dev/agent-plugins
claude plugin install fusebase-apps@fusebase
```

For Codex:

```
codex plugin marketplace add fusebase-dev/agent-plugins
codex plugin add fusebase-apps@fusebase
```

### Install from the app itself

Both Claude Code and Codex can add the marketplace from their own interface. This needs no CLI, so
it works when the other two methods do not.

**Claude Code desktop**

1. Click **+** next to the prompt box and pick **Add plugins...**.
2. In the **Plugins** directory, click **+** (*Add marketplace*) at the top right.
3. Choose **Add from a repository**, enter `fusebase-dev/agent-plugins`, and press **Sync**.
4. Open the **Code** tab, select the `fusebase` marketplace, and install **FuseBase**.

**Codex**

1. Open **Settings -> Plugins**.
2. Click **Add -> Add a marketplace**.
3. Enter `fusebase-dev/agent-plugins` as the source and press **Add marketplace**.
4. Find **FuseBase** under the **Personal** tab and press **Install**.

Claude Code needs `/reload-plugins` or a restart before a plugin installed mid-session becomes
active.

## What the plugin contributes

Three skills, one MCP server and one safety hook. No agents, and nothing written to your
`CLAUDE.md` or `AGENTS.md`.

| Skill | What it does |
| --- | --- |
| `create-app` | Creates a FuseBase app. Picks your organisation, makes a directory, runs `fusebase init`, then hands off to the generated project's own skills. |
| `existing-fusebase-app` | Updates the CLI and the project's own agent instructions when you open an app that already exists. |
| `install-cli` | Installs, updates and authenticates the FuseBase CLI. Loads only when the CLI is missing or out of date. |

| MCP server | What it does |
| --- | --- |
| `fusebase-gate` | FuseBase Gate at `https://gate-mcp.thefusebase.com/mcp/schemas`. Gate lists every tool you may use, with its input schema, not only the tool search meta tools. Lets the agent read and change your FuseBase data (organisations, apps, data stores, files) as you, in the organisation you pick when you sign in. No token is stored in the plugin. |

| Hook | What it does |
| --- | --- |
| `confirm-dangerous` | Claude Code only. Holds a FuseBase MCP call that confirms an irreversible operation until you approve it. |

Installing the plugin installs nothing else. The CLI and the login happen the first time you
actually ask for an app.

Until you sign in to `fusebase-gate`, each session shows a warning about it, also outside FuseBase
work: Claude Code shows "Needs authentication", Codex shows "MCP startup incomplete (failed:
fusebase-gate)". Sign in once to stop the warning.

## Signing in to FuseBase Gate

You sign in to the `fusebase-gate` server once. On the consent page you pick one
organisation: the agent then works only in that organisation. Pick the organisation of the app you
work on.

- **Claude Code**: run `/mcp`, select `plugin:fusebase-apps:fusebase-gate`, then **Authenticate**.
  Until then the server shows "Needs authentication".
- **Codex**: Codex shows that `fusebase-gate` is not logged in. Run `codex mcp login fusebase-gate`
  in a terminal, then start Codex again.

To change the organisation, sign in again: in Claude Code select the server in `/mcp` and clear the
authentication, in Codex run `codex mcp logout fusebase-gate` and then `codex mcp login fusebase-gate`.

Inside an app folder made by `fusebase init`, the CLI no longer adds its own Gate server when this
plugin gives it. An app that uses another FuseBase environment keeps the CLI server.

## The confirmation hook

FuseBase apps talk to two MCP servers, `fusebase-gate` and `fusebase-dashboards`. Those servers
refuse an irreversible operation, such as dropping a data store or deleting a file, unless the call
carries `confirm: true`. That protects you from an accident, but not from an agent that decides to
confirm by itself.

The hook closes that gap. Whenever a call to either server carries `confirm: true`, your agent has
to stop and get your answer, and the request tells you which server, which operation and which
arguments you are approving. Each argument is listed by its full path, for example
`body.allowAll=true`, so a flag deep inside the request is not missed. Very long values and long
lists are shortened, and the request says how much was left out. Every other call, including every
read, passes through untouched.

In **Claude Code** you get the usual permission prompt and choose. Pick **Yes, and don't ask
again** and irreversible calls to that server are no longer asked about in this project. To be
asked again, remove the rule with `/permissions` (it is saved in `.claude/settings.local.json`).
One exception: if you had already allowed that tool before, for example on a prompt for an
ordinary read, the choice cannot be told apart from a plain Yes, and the hook keeps asking.
Remove the rule once and pick the option on the hook's prompt. Only a choice made on the hook's
own prompt counts: a rule you add in `/permissions` does not switch the hook off. One narrow gap:
another prompt answered while the hook's prompt is open (a second session in the same project,
or a parallel call in the same session).

The hook asks in every permission mode, auto mode included, and **Yes, and don't ask again** is
the way to stop being asked. Only bypass permissions (`--dangerously-skip-permissions`) skips the
prompt: the hook stays silent there, as Claude does for every other tool. The servers still demand
`confirm: true` and still log every irreversible call, whatever mode you use.

**Codex** cannot prompt from a hook yet, so the hook does nothing there. The servers still refuse
an irreversible operation without `confirm: true`, and whether a confirmed call runs is up to
Codex's own approval settings. Codex may still list the hook under `/hooks` and ask you to trust
it; trusting it changes nothing.

## What it does to your machine

The first time `install-cli` runs:

- **macOS and Linux**: installs the `fusebase` binary to `~/.local/bin`, adding that directory to
  your `PATH` via your shell rc file if it is not there already. No `sudo`. Node is required, and
  the skill will help you install it if it is missing.
- **An older install at `/usr/local/bin/fusebase`** is removed first, because it would shadow the
  new one. That path needs root, so the installer stops and prints a single `sudo rm` line for you
  to run yourself.
- **Windows**: downloads and starts the signed FuseBase CLI installer. Windows shows the usual
  elevation prompt and you click Yes. The installer handles Node itself. Restart your agent
  afterwards so `fusebase` resolves.
- **Authentication**: `fusebase auth` opens your browser so you can log in to FuseBase.

Linux arm64 is not supported.

## Updates

Skills change as they are tuned, so keep the marketplace syncing. Codex does this by default.
Claude Code exposes a *Sync automatically* toggle when you add a marketplace, and `install-cli`
asks you to confirm it is on.

## Security

This plugin runs code on your machine with your privileges, as every plugin does. Everything it
runs is in this repository in readable form, with no build step, so you can check it before
installing. The installer scripts it invokes are published at `thefusebase.com/fusebase-cli/`.

## Support

Issues and questions: https://github.com/fusebase-dev/agent-plugins/issues
