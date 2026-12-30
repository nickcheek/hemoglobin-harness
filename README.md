# Hemoglobin

**An AI harness for the Mac, created with [Blood lang](https://blood-lang.org/).**

> [!IMPORTANT]
> **NO ANALYTICS. None. Of any kind.**
>
> We do not track you, and we do not care enough to track anything you're doing. Hemoglobin has no telemetry, no usage statistics, no crash reports and no server to send them to. It connects only to the model accounts you set up.
>
> Those providers, and the `claude` and `codex` programs if you use a subscription, are separate from Hemoglobin and have their own privacy policies and settings.

Hemoglobin is a personal AI harness: the app around the models, which gives them tools, memory, permissions and a place to work. It is not tied to any one model. Start a task with Claude, carry on with GPT and finish on a model running on your own Mac. The conversation, memory, permissions and workflows stay with you.

It is a native Mac app with no web view. All of the app's code is written in Blood, which is also where the name comes from.

![The Hemoglobin window, with one conversation open in tabs for three models](docs/screenshot.png)

*The project and conversation in this picture are made up.*

## Features

**Models and accounts**
- Use your Claude or ChatGPT subscription, API keys, or both
- Built-in accounts for Claude, OpenAI, Experiential Labs, Obliteration AI and Ollama, and you can add any service that works like OpenAI's chat API
- Switch model or account in the middle of a conversation without starting over
- A tab for each model, all able to work at the same time
- [Orchestration](#orchestration), when you switch it on: one model plans and hands tasks to the others

**Getting work done**
- Reads, searches and edits files, and runs commands
- Controls Mac apps and looks at the screen, when you allow it
- Works in a project folder, or without one
- [Workflows](#workflows): notices tasks you repeat and offers to turn them into steps any model can follow
- [Impact](#impact): finds what a change could break across several projects, and checks the model's evidence

**Memory and context**
- [Project memory](#memory) shared by every model: how to build it, past bugs, decisions, conventions and things never to do
- [A page showing what a model is sent](#what-a-model-is-sent), with sizes and costs, where you can leave things out or pin files

**Staying in control**
- [Four modes](#what-a-thread-may-do), from Read only to Full access
- [Rules for each project](#permissions-for-a-project): allow, ask or deny, down to single commands
- Commands run in a macOS sandbox unless you allow more
- [Session check](#session-check): points out repeated failures and claims nothing supports, asks a second model, or tries the request again on another one
- Delete threads and close tabs, with Undo

**Privacy**
- API keys stay in the macOS Keychain
- **No analytics of any kind**, no server and no account with us

## Security

This is a personal project. It has not had a professional security audit. Read this before you trust it with anything important.

**What protects your keys**
- API keys are stored in the macOS Keychain. They are not written to settings, saved threads, logs or "Copy the exact request", and are not passed to commands.
- Keys are sent only over https, to the address you set for that account. Redirects are not followed. Plain http works only for a server on this Mac.
- Subscriptions run through the official `claude` and `codex` programs. Hemoglobin does not read their sign-in tokens.
- For API accounts, the file tools and sandboxed commands cannot open common private places, such as `~/.ssh`, `~/.aws`, the Keychain folders, browser profiles, shell history and Hemoglobin's own data. This list cannot cover everything.

**What to know before using it**
- **What a model reads goes to its provider.** That includes files, command output and screen pictures.
- **A model can be misled** by text in a file or web page. Use Read only or Ask first for code you do not trust.
- **Full access has no walls.** Commands run as you, without the sandbox, and can reach anything you can.
- **The sandbox limits writing and the network more than reading.** In a project without rules, a sandboxed command can read most files on your Mac outside the private places above. Models with web tools could then send that out in a web request. To close this, set **Go outside the sandbox** to Deny for the project.
- **Subscription threads use the sandboxes of Claude Code and Codex**, which do not know Hemoglobin's list of private places. Claude Code runs without your own Claude Code settings, so deny rules and hooks you set there do not apply. MCP servers in your Codex settings may still run.
- **Allowing a command trusts the files it runs.** If a model can edit a script, allowing that script by name allows whatever the model puts in it.
- **Threads are saved as plain text** in a folder only your user account can open. If a command printed a password, it is in there.
- **Commands see what your shell's startup files set.** Hemoglobin removes variables that look like keys from its own environment, but `.zprofile` or `.zshenv` can set them again.

If you find a security problem, please report it privately through the repository's Security tab, not in a public issue.

## Build

You need a Mac with macOS 15 or later, Xcode, and Blood 0.0.28. Blood is young, so other versions may not build this. Then:

```bash
./build.sh install
```

This builds `Hemoglobin.app` here and copies it to `/Applications`. If `blood` is not on your PATH, set `BLOOD=/path/to/blood`.

## Accounts

Press Cmd+, to open Accounts.

| Account | How it signs in |
|---|---|
| Claude plan | Through the `claude` program, with your subscription's normal limits |
| ChatGPT plan | Through the `codex` program, with your subscription's normal limits |
| Claude API, OpenAI API, Experiential Labs, Obliteration AI | API key, kept in the macOS Keychain |
| Ollama | Nothing needed; runs on this Mac |

Any service that works like OpenAI's chat API can be added. Hemoglobin never reads the sign-in tokens of `claude` or `codex`; it only runs those programs.

## What a thread may do

| Mode | Files | Commands | Mac apps and screen |
|---|---|---|---|
| Read only | Reads | Read-only, sandboxed | Not allowed |
| Ask first | Asks before changes | Asks each time | API accounts ask each time |
| Work in folder | Changes files in the folder | Sandboxed to the folder, no network; asks to go further | API accounts ask each time |
| Full access | Anything | Anything, without asking | Without asking |

**Always allow** on an approval card covers that exact command in that folder, in every tab, until you remove it under Accounts. For a file it covers any later change to that file. Codex names file changes by one-off numbers, so those cards offer only Allow once.

**Work without a folder** is for anything that is not a project. The thread then gets a private work area, `~/Library/Application Support/Hemoglobin Files`, shared by all such threads. The same modes apply, with Work in folder shown as **Ask when needed**.

Full access is chosen per tab and never carried into a new one, apart from helpers while they work for a tab that has it (see Orchestration). The first time a thread controls another app or looks at the screen, macOS asks you to allow Hemoglobin under Privacy & Security (Automation, Accessibility, Screen Recording).

## Memory

**Memory and rules**, in the sidebar, shows what Hemoglobin knows about each project: how it is built, bugs and their fixes, decisions, conventions, things never to do, technical debt and related projects. You can add, edit, pin and delete notes. **About you** holds what is true in every project.

- The notes belong to Hemoglobin, not to a model. Every model that works in the project gets the same ones, and is told again when they change. A project is the Git repository around the thread's folder, or the folder itself.
- Models add what they learn at the end of a reply, and the thread shows each note they file. They cannot change your own notes or pinned notes, and only you can add or change anything under Never do. You can switch their adding off for a project.
- **Have a model study the project** starts a thread with a request ready to send.
- At most about 24 KB of notes go with a message, rules and pinned notes first, then the newest. Notes are sent to whichever provider you are using. Hemoglobin drops notes that look like keys or passwords, but this is only a simple check.

## What a model is sent

The button next to the folder name opens a page showing what your next message will carry: instructions, tools, project notes, memory, pinned files, every file read, tool result and message, with the size of each and the cost where Hemoglobin knows the price.

- The eye leaves a piece out for every model in the tab. **Pin a file** gives them all its current contents, and again when it changes. You can also switch off a section of AGENTS.md or CLAUDE.md, or one remembered note, for that tab. Permission rules cannot be switched off here.
- A model's history cannot be edited once sent. Leaving something out makes each model start again from the transcript, with long tool output cut to 4,000 characters, so that message is not cached. **Shorten old tool output** does only that.
- For API accounts Hemoglobin knows everything it sends, and **Copy the exact request** gives you the request. Sizes are estimates, corrected to the provider's own count. Claude Code reports how large its own instructions and tools are; Codex reports only a total. Neither shows their words.
- What a provider replaced with a summary is listed under **Replaced by a summary**.
- Hemoglobin will not pin files that usually hold keys, such as `.env` or `.pem`.

## Permissions for a project

**Permissions**, on the same page, sets Allow, Ask or Deny for changing files, running commands, going outside the sandbox and using Mac apps, and for commands you name. Hemoglobin checks them before anything runs, for its own tools and for the `claude` and `codex` programs. They come before the thread's mode, and Deny cannot be approved away.

- Ask and Deny catch a named command wherever it appears, for example `ssh` inside `bash -c "ssh …"`. They can catch too much.
- Allow covers a command only as written, with nothing joined to it. End it with ` *` to allow anything after it. To let agents read production logs and nothing else there, write a script that does only that, allow it by name, and deny `ssh`.
- Hemoglobin reads the command, not the files it runs. A script could hide a denied command, so for a firm wall set **Go outside the sandbox** to Deny. Then, on API accounts, only commands you allowed by name can reach the network or the rest of your home folder, apart from installed tools and shell settings, and the models' web tools are off. Subscription threads also lose their web tools, but Claude Code and Codex decide what their own sandboxes can read.
- **Always allow** still remembers a command that a rule asks about. Remove those under Accounts.
- With any rule set, ChatGPT plan threads ask more often, because Codex can run an approved command again without its sandbox. If going outside is denied and you also have rules for commands, those threads can run little beyond simple reading and the commands you allowed by name.
- Rules hold for what Hemoglobin starts. They do not guard your servers or GitHub against anything else, so keep protections there as well.

## Workflows

A workflow is a short list of steps for a task you do often. It belongs to Hemoglobin, so any model can follow it.

- **Noticing.** Hemoglobin compares your requests on this Mac. After three alike, in one project or across several, it offers to write a workflow. "Don't ask about this" stops the offer for that kind of request, and so does discarding or deleting the workflow.
- **Writing.** If you accept, the model in the open tab reads the last few of those requests and what was done, and writes a draft. It works read-only. That uses your key or plan like any other message, and sends those records to that model's provider. You can also make one from a tab's last request, or write one yourself.
- **Approving.** Drafts wait under Workflows in the sidebar. Edit, reorder or remove steps, choose this project or everywhere, then approve. Nothing is used before that. Hemoglobin refuses steps that look like they hold a password or key.
- **Using.** Type `/name` and anything particular to this time. Typing `/` lists matching workflows, and a request like an earlier one shows a button for its workflow. If another model takes over, it is told the steps too. A workflow never adds permissions.
- **Improving.** If a run had problems, or your next message corrects it, Hemoglobin offers to suggest a change. You see what would change and approve it. Earlier versions are kept, so you can go back.

Workflows are saved in `workflows.json` in Hemoglobin's data folder.

## Impact

Impact answers "if I change this, what else could break?" across several projects.

- **Choosing projects.** Tick the projects it may read, up to 12. None are ticked at first. Files that Git ignores and files that usually hold keys are left out.
- **Reading.** Hemoglobin copies those files into one folder and finds the names they share, treating spellings such as `device_settings` and `deviceSettings` as one. The open tab's model then reads the copy. It cannot change it, run commands on your projects, use the web, or read other folders of yours. Codex can still run its own read-only commands and read macOS's own files and temporary folders. The copy is deleted afterwards.
- **Checking.** Hemoglobin looks up every line the model quotes. A line it cannot find is marked "Not confirmed". Files that use the closest names but that the report never mentions are listed under "Not covered".
- **Using it.** "Use in this tab" sends the report with your next message, to any model. It gives no extra permissions.

A report is a model's reading of the code, so it can miss things that only show when the code runs. Files the model opens go to its provider, on your key or plan. Reports are saved in the `impact` folder in Hemoglobin's data folder.

## Session check

The stethoscope at the top of a thread, or the orange triangle when something looks wrong, opens a report on any request in that tab.

- **What looks wrong** comes from simple rules and costs nothing: a failing step repeated, claims such as "tests pass" that no run supports, stated guesses, files changed but not mentioned. They can miss things and cannot judge drift.
- **Second opinion** has a model you choose judge the work, including drift and changes nobody asked for. It can read the project but not change it. The record of the request goes to that model's provider and counts as normal use.
- **Which steps helped** looks for whether what a step found is used later. It is a guide, not proof.
- **Try it on another model** repeats the request in a new tab, in a copy of the project as it was before. Your files stay as they are, and nothing is copied back. The copy has no Git remotes, but it does include files such as `.env`. Commands in it can still reach databases and services outside the project. The copy goes to the Trash after you close the tab.
- **How your models are doing** adds up results, problems, times, reviews and your thumbs up or down.

When a step fails the same way three times, Hemoglobin says so in the thread, and also tells the model if it runs on an API account.

To know what changed, Hemoglobin saves the project's files before and after each request, in `snapshots` in its own folder, apart from the project's Git history. It skips what Git ignores and files that usually hold keys. Folders without Git and with more than 20,000 files are not saved. Each save is kept for at least two weeks, and older ones are cleared once many have piled up.

## Keys

Return sends. Shift+Return starts a new line. While a turn runs, Return adds to it. Cmd+N new thread, Cmd+O choose folder, Cmd+W close tab, Cmd+. stop.

## Where things are

Threads and settings are in `~/Library/Application Support/Hemoglobin`, readable only by you. `memory` there holds what Hemoglobin remembers, one file for each project. A deleted thread waits in `deleted` there until you delete something else or open Hemoglobin again, then goes to the macOS Trash.

Hemoglobin was called Tack before it was published. If Tack's data is on your Mac, the first launch copies it and leaves the original alone.

`src/agent.blood` is the agent loop, `src/plans.blood` runs the subscription programs, `src/crew.blood` is orchestration, `src/tools.blood` has the tools and sandbox, `src/rules.blood` decides what a project allows, `src/attack_tests.blood` tries ways around it, `src/memory.blood` keeps what is known about it, `src/flows.blood` notices repeated work and keeps workflows, `src/flow_page.blood` shows them, `src/links.blood` finds names that projects share, `src/impact.blood` studies a change and checks the report, `src/impact_page.blood` shows it, `src/debug.blood` finds problems in a request, `src/session.blood` keeps its record, `src/replay.blood` saves and copies project files, and `src/view.blood` draws the window. Run `blood test` after a change.

## Tabs

**+** opens a new tab for the model you pick, with the conversation so far. After that the tabs are separate, and they can work at the same time. The menus under the message box change an empty tab where it is; once a tab has messages, they open the tab for that model, making it if needed.

Every tab has a close button, and Cmd+W closes the open one. Stop a working tab first. Closing a thread's only tab keeps the thread in the list.

To delete a thread with all its tabs, click the trash icon beside it in the sidebar. Undo appears at the bottom of the sidebar, for the last thread deleted or the last of several tabs closed. A working thread has to be stopped first.

Tabs in a thread share one folder, so two models changing the same files at once can overwrite each other.

## Orchestration

**Orchestrate**, under the message box, is off until you switch it on, and it applies only to that tab. While it is off, only the model you picked works.

While it is on, the tab's model leads. For each message it either does the work itself or splits it into tasks and picks a model for each, from the accounts you have set up. Tasks that do not depend on each other run at the same time, up to six turns at once. The lead then reads the results and hands out more or answers you, for at most six rounds.

- Each helper works in a tab marked with an arrow, where you can watch it or add to its task. Later tasks for the same model reuse a free tab, starting with a clean memory.
- Helpers get the lead tab's permission mode for the length of the task. That includes Full access, if you gave it. Their questions appear in the lead tab too.
- **Stop** in the lead tab stops everything. **Stop** in a helper's tab stops only that task.
- The lead is told each model's price level and whether a subscription covers it, not how good it is at a given subject. To steer it, say what you prefer in your message, or ask Hemoglobin to remember it.
- The cost shown in the lead tab includes its helpers. Orchestration uses more tokens than one model working alone.
- Under Accounts, **Orchestrator: allowed** can be switched off for any account that should not be given work.
