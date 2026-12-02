---
name: hexplanet
description: Create or open the "progress planet" for the current project - a spinning planet of hexagon cells, one per task, green for done, blue for in progress and red for to do, where clicking a cell gives a ready-made prompt. Always opens in the chat (planet plus task table); the browser pane only when asked. Use when the user types /hexplanet (also /hexplanet browser) or asks to see or make the progress planet / hexagon task map, or sends a /hexplanet request from the planet (write, add, update or remove a task). If the project already has one, open it (updating tasks first); otherwise build one from this chat and the project, then open it.
---

# /hexplanet: the progress planet

Each project gets its own planet in `<project>/.claude/hexplanet/`:
- `tasks.json` — the task list (the only file with project content)
- `index.html` — the browser page, copied from this skill's `planet.html` (the chat view uses `widget.html` and
  needs no file in the project)

The page is served over `http://localhost` by this skill's `serve.ps1`, because browsers (and Claude Code's
browser pane) can't load the task list from a file on disk. The page also **writes** `tasks.json` through
that server when the user adds a task, writes a prompt or removes a task, and it reloads by itself when the file
changes. So always read `tasks.json` fresh right before you change it, and never bring back a task the user removed.

## 0. A request from the planet

The planet's buttons copy requests like these (and show them to copy by hand); the user pastes and sends them. Do what the request says to
`<project>/.claude/hexplanet/tasks.json` (read it fresh first), change nothing else, and skip steps 1–5:

Tasks the user adds on the planet carry `"added": true`. Keep that flag on them for good (the planet always draws
them grey, with a border in their priority colour once they have a prompt), and never set it on tasks you add
yourself in steps 1–2. Priority words map to `pri`: Urgent 1, Normal 2, Low 3; **"no priority"** means leave
`pri` out (remove it if present).

- `Write the prompt for the (new) task "X" (priority: P / no priority)`: find X in `todo` (it has no `prompt`
  yet; if it isn't there, it was saved only in the user's browser, so add it with `"added": true`). Read enough
  of the project to understand it, then give it a `prompt` (rules in step 2), `pri` as above, and a fitting
  `cat` from the planet's existing categories in place of `New`.
- `Add the task "X" (priority: P / no priority) to the chat planet` followed by **"and write its prompt"**,
  **"with this prompt: ..."** or **"without a prompt"**: add X to `todo` with `"added": true` and `pri` as above;
  then write its prompt and pick a `cat` as above, or use the given prompt exactly as written (and pick a `cat`),
  or leave the prompt out and use `cat` `New`.
- `Update the task "X" (priority: P / no priority). New prompt: ...`: set that task's `prompt` to the text after
  "New prompt:" exactly as given, and its `pri` as above if a priority is named.
- `Rename the task "X" to "Y"`: change that task's `name` from X to Y and change nothing else about it.
- `Remove the task "X"`: delete it from whichever list holds it.

Reply in one or two lines (for a written prompt, show it). Then:
- If the request says **"chat planet"**, show the planet in the chat again (chat mode, step 4) so the user sees
  the change.
- A bare `/hexplanet browser` (the chat planet's **Open in window** button) means: open the browser view (steps 3
  and 4), updating tasks first as in step 1.
- Otherwise it came from the browser page, which picks the change up within a few seconds: don't reopen it.

`<project>` is the session's working directory. `<skill>` is the folder holding this file
(usually `~/.claude/skills/hexplanet`). Use absolute paths in launch.json.

## 1. Does a planet exist?

Check for `<project>/.claude/hexplanet/tasks.json`.

- **Yes → open mode.** If this conversation started or finished tasks or turned up new ones, update `tasks.json`:
  move started ones from `todo` to `doing` with `started` set to today, move finished ones to `done` with
  `finished` set to today (keep each task's name and category), add new
  to-dos (rules in step 2), and leave every other task as it is. Then copy `<skill>/planet.html` over `<project>/.claude/hexplanet/index.html`
  (it holds no project data, so this just picks up page improvements) and go to step 3.
- **No → create mode.** Go to step 2.

## 2. Create the task list

Work out what's done and what's left from **this conversation** and the **project**: README, plan or roadmap
files, TODO notes, recent `git log --oneline -30`, your memory notes for this project. Read before you guess.

Write `<project>/.claude/hexplanet/tasks.json` (UTF-8):

```json
{
  "title": "Project name",
  "done":  [ { "name": "Login screen", "cat": "App", "finished": "2026-11-28" } ],
  "doing": [ { "name": "Export to PDF", "cat": "Core", "started": "2026-12-01",
               "prompt": "Let's continue adding export to PDF in ..." } ],
  "todo":  [ { "name": "Fix crash on save", "cat": "Bug", "pri": 1,
               "prompt": "Let's fix the crash when saving a file in ..." } ]
}
```

On the planet `done` is green, `doing` blue, and `todo` red, orange or plum by priority. A `todo` without a
`prompt` is grey, and so is any task with `"added": true` (added by the user on the planet; see step 0). Hovering a cell shows its finished or started
date, or its priority (Urgent / Normal / Low).

Rules:
- **Size:** 20–60 tasks is ideal; at least 12 (the page pads smaller lists with grey cells), at most 160.
  A task is something a person would tick off (a feature, a fix, a release step), not a one-line edit.
- **done:** only work that is actually finished. Don't count plans or half-done work.
- **doing:** work that has started but isn't finished (half-built features, an open branch). Keep it short:
  usually 0–5 tasks. Give it a `prompt` that picks the work up where it stopped.
- **dates:** `finished` and `started` are `YYYY-MM-DD`. Take them from git history (the commit that finished or
  started the work), the conversation, or today for work done now. If you can't tell, leave the date out rather
  than guess.
- **todo:** `pri` 1 = urgent (blocking or next up), 2 = normal, 3 = low / nice to have.
- **cat:** 4–10 short category names shared across tasks (e.g. Core, Bug, Release, Docs).
- **prompt:** a ready-to-send message for that task, in plain words, starting with what to do. It must stand
  on its own in a new chat: name the project and the thing, and carry over constraints the user stated in this
  chat (e.g. "ask me before downloading anything"). Never put passwords, keys, emails, account or bank details in it.
- **title:** the project's name.

Then copy `<skill>/planet.html` to `<project>/.claude/hexplanet/index.html`.

## 3. Pick the port and the launcher (browser view only)

**The planet always opens in the chat** (step 4). Do this step only when the browser view is used: the user
asked for it ("in the browser", `/hexplanet browser`), or you have no `show_widget` tool. Otherwise skip to step 4.

Pick `<port>` once per project: 8700 + (sum of the character codes of the project path mod 100). If that port
is already listening for something else, use the next free one. The PowerShell runtime is `powershell` on
Windows and `pwsh` (PowerShell 7) on macOS or Linux.

**If you have Claude Code's browser pane tools** (`mcp__Claude_Browser__preview_start`): read
`<project>/.claude/launch.json` (create it as `{"version": "0.0.1", "configurations": []}` if missing).
If there's no configuration named `hexplanet`, add one and leave the others untouched:

```json
{
  "name": "hexplanet",
  "runtimeExecutable": "powershell",
  "runtimeArgs": ["-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "<skill>/serve.ps1",
                  "-Root", "<project>/.claude/hexplanet", "-Port", "<port>"],
  "port": <port>
}
```

If an older project command named `hexplanet` exists in `.claude/commands/`, it shadows this skill in that
project: tell the user and offer to remove it.

## 4. Open it

- **In the chat — always, by default.** Whenever you have the `show_widget` tool (visualize; call its `read_me`
  first if this conversation hasn't), show the planet in the chat, for every `/hexplanet` and every step 0
  request; never open the browser pane unless the user asks for the browser. Read `<skill>/widget.html` and
  `tasks.json`, replace the placeholder between `/*TASKS_JSON*/` and `/*END*/` (keep both markers) with the
  contents of `tasks.json` on one line, and call `show_widget` with the result as `widget_code` (title
  `hexplanet_<project>`). Send it unchanged otherwise: it is the planet with the task table under it, and they
  work together in one widget. The chat planet can't save: its buttons copy the step 0 requests for the user to paste into the chat (chat apps may block widgets from filling the message box or opening windows, so copying is the route that works). Its window button copies the browser view's address.
  **Its window button** opens the browser view in the user's browser, so before showing it: pick `<port>` as in
  step 3, make sure `<project>/.claude/hexplanet/index.html` is a fresh copy of `<skill>/planet.html`, and if
  nothing is listening on `<port>` yet, start the server in the background
  (`<runtime> -NoProfile -ExecutionPolicy Bypass -File <skill>/serve.ps1 -Root <project>/.claude/hexplanet -Port <port>`).
  Then also replace the `""` between `/*BROWSER_URL*/` and `/*URL_END*/` with `"http://localhost:<port>/"`.
  (Leave it `""` only if you can't run the server; the button then asks for `/hexplanet browser` instead.)
- **Browser view** — only when the user asks for it, or there's no `show_widget` (e.g. terminal Claude Code):
  - **Browser pane:** call `mcp__Claude_Browser__preview_start` with name `hexplanet`. If it reports the server
    was reused, call `mcp__Claude_Browser__navigate` to `http://localhost:<port>/` so the latest tasks show. If
    the port is already taken by the server you started for the chat planet, call `preview_start` with
    `url` `http://localhost:<port>/` instead.
  - **No browser pane (terminal Claude Code):** if nothing is listening on `<port>` yet, start the server in the
    background (`<runtime> -NoProfile -ExecutionPolicy Bypass -File <skill>/serve.ps1 -Root <project>/.claude/hexplanet -Port <port>`,
    run in the background), then tell the user to open `http://localhost:<port>/` in their browser.

## 5. Reply

One or two short lines (the planet itself is above them in the chat): say if it was just created and how many tasks are done
out of the total; clicking a cell opens its task card below the planet (in the browser view, it copies the prompt).
Mention tasks you updated.
Don't commit anything; if asked, `.claude/hexplanet/` can be committed or added to `.gitignore`.
