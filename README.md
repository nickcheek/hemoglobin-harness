<div align="center">

<img src="docs/icon.svg" width="112" alt="Hemoglobin icon: a pale drop on dark red">

# Hemoglobin

**An AI harness for the Mac. Any model, one place to work.**

[![Created with Blood lang](https://img.shields.io/badge/created_with-Blood_lang-B4232E)](https://blood-lang.org/) ![macOS 15 or later](https://img.shields.io/badge/macOS-15%2B-333333) ![No analytics](https://img.shields.io/badge/analytics-none-2E7D4F)

**[Download](https://github.com/nickcheek/hemoglobin-harness/releases/latest)** · [Features](#features) · [Get started](#get-started) · [Security](#security) · [Guide](docs/guide.md)

</div>

> [!IMPORTANT]
> **NO ANALYTICS. None. Of any kind.**
> We do not track you, and we do not care enough to track anything you're doing. No telemetry, no usage statistics, no crash reports, and no server to send them to.

![The Hemoglobin window, with one conversation open in tabs for three models](docs/screenshot.png)

<p align="center"><sub>The project and conversation in this picture are made up.</sub></p>

A harness is the app around the models: it gives them tools, memory, permissions and a place to work. Hemoglobin is not tied to any one of them. **Start a task with Claude, carry on with GPT, and finish on a model running on your own Mac.** Your conversation, memory, rules and workflows stay with you.

It is a native Mac app with no web view, and all of its code is written in [Blood](https://blood-lang.org/).

## Features

### Any model

- **Subscriptions, API keys, or both.** Use a Claude or ChatGPT plan next to pay-as-you-go keys.
- **Switch mid-conversation** without starting over.
- **[A tab for each model](docs/guide.md#tabs)**, all able to work at the same time.
- **[Orchestration](docs/guide.md#orchestration)**, when you switch it on: one model plans and hands tasks to the others.

### Real work

- **Files and commands.** Reads, searches, edits and runs things in your project, or without one.
- **Mac apps and the screen**, when you allow it.
- **[Workflows](docs/guide.md#workflows).** Notices tasks you repeat and offers to turn them into steps any model can follow.
- **[Impact](docs/guide.md#impact).** Finds what a change could break across several projects, and checks the model's evidence.

### Memory you own

- **[Project memory](docs/guide.md#memory)** shared by every model: how to build it, past bugs, decisions, conventions, and things never to do.
- **[See what a model is sent](docs/guide.md#what-a-model-is-sent)**, with sizes and costs. Leave things out or pin files.

### You stay in control

- **[Four modes](docs/guide.md#what-a-thread-may-do)**, from Read only to Full access.
- **[Rules for each project](docs/guide.md#permissions-for-a-project).** Allow, ask or deny, down to single commands.
- **Sandboxed commands**, unless you allow more.
- **[Session check](docs/guide.md#session-check).** Points out repeated failures and claims nothing supports, asks a second model, or tries the request again on another one.
- **Undo** for deleted threads and closed tabs.

## Small and fast

| | |
|---|---|
| **Download** | 3.4 MB |
| **Installed app** | 6.6 MB, with no extra libraries to install |
| **Opens in** | about 0.25 seconds |
| **Memory when just opened** | 49 MB, after a brief peak of 279 MB during launch |
| **Processor use when idle** | none measured once it settles |
| **Delay added to each piece of a reply** | about 1 millisecond |

<sub>Version 1.0 on an M4 Max with macOS 27.3. Slower Macs will take longer, and memory grows with use. The reply delay leaves out the network and the model. Subscriptions also run a helper program, <code>claude</code> or <code>codex</code>, whose memory is not counted here.</sub>

## Get started

**[Download Hemoglobin](https://github.com/nickcheek/hemoglobin-harness/releases/latest)** for a Mac with Apple silicon and macOS 15 or later. Open the zip and move the app to your Applications folder. It is signed and notarized by Apple.

Then press <kbd>⌘</kbd> <kbd>,</kbd> to open Accounts:

| Account | How it signs in |
|---|---|
| Claude plan | Through the `claude` program, with your subscription's normal limits |
| ChatGPT plan | Through the `codex` program, with your subscription's normal limits |
| Claude API, OpenAI API, Experiential Labs, Obliteration AI | API key, kept in the macOS Keychain |
| Ollama | Nothing needed; runs on this Mac |

Any service that works like OpenAI's chat API can be added. Hemoglobin never reads the sign-in tokens of `claude` or `codex`; it only runs those programs.

The **[guide](docs/guide.md)** covers everything else.

### Build it yourself

You need a Mac with macOS 15 or later, Xcode, and Blood 0.0.28. Blood is young, so other versions may not build this. Then:

```bash
./build.sh install
```

This builds `Hemoglobin.app` here and copies it to `/Applications`. If `blood` is not on your PATH, set `BLOOD=/path/to/blood`.

## Security

This is a personal project. It has not had a professional security audit. Read this before you trust it with anything important.

**What protects your keys**

- API keys are stored in the macOS Keychain. They are not written to settings, saved threads, logs or "Copy the exact request", and are not passed to commands.
- Keys are sent only over https, to the address you set for that account. Redirects are not followed. Plain http works only for a server on this Mac.
- Subscriptions run through the official `claude` and `codex` programs. Hemoglobin does not read their sign-in tokens.
- For API accounts, the file tools and sandboxed commands cannot open common private places, such as `~/.ssh`, `~/.aws`, the Keychain folders, browser profiles, shell history and Hemoglobin's own data. This list cannot cover everything.

**Limits to know before using it**

- **What a model reads goes to its provider.** That includes files, command output and screen pictures.
- **A model can be misled** by text in a file or web page. Use Read only or Ask first for code you do not trust.
- **Full access has no walls.** Commands run as you, without the sandbox, and can reach anything you can.
- **The sandbox limits writing and the network more than reading.** In a project without rules, a sandboxed command can read most files on your Mac outside the private places above. Models with web tools could then send that out in a web request. To close this, set **Go outside the sandbox** to Deny for the project.
- **Subscription threads use the sandboxes of Claude Code and Codex**, which do not know Hemoglobin's list of private places. Claude Code runs without your own Claude Code settings, so deny rules and hooks you set there do not apply. MCP servers in your Codex settings may still run.
- **Allowing a command trusts the files it runs.** If a model can edit a script, allowing that script by name allows whatever the model puts in it.
- **Threads are saved as plain text** in a folder only your user account can open. If a command printed a password, it is in there.
- **Commands see what your shell's startup files set.** Hemoglobin removes variables that look like keys from its own environment, but `.zprofile` or `.zshenv` can set them again.

The model providers, and the `claude` and `codex` programs if you use a subscription, are separate from Hemoglobin and have their own privacy policies and settings.

If you find a security problem, please report it privately through the repository's Security tab, not in a public issue.

## License

[MIT](LICENSE). The app also includes other open source software, listed in [THIRD-PARTY.txt](THIRD-PARTY.txt).

---

<p align="center"><b>Created with <a href="https://blood-lang.org/">Blood lang</a>.</b></p>
