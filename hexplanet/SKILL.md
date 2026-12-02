---
name: hexplanet
description: Create or open the "progress planet" for the current project - a spinning planet of hexagon cells, one per task, green for done, blue for in progress and red for to do, where clicking a blue or red cell copies a ready-made prompt. Use when the user types /hexplanet or asks to see or make the progress planet / hexagon task map. If the project already has one, open it (updating tasks first); otherwise build one from this chat and the project, then open it.
---

# /hexplanet: the progress planet

Each project gets its own planet in `<project>/.claude/hexplanet/`:
- `tasks.json` — the task list (the only file with project content)
- `index.html` — the page, copied from this skill's `planet.html`

The page is served over `http://localhost` by this skill's `serve.ps1`, because browsers (and Claude Code's
browser pane) can't load the task list from a file on disk. The page also **writes** `tasks.json` through
that server when the user adds a task, writes a prompt or removes a task, and it reloads by itself when the file
changes. So always read `tasks.json` fresh right before you change it, and never bring back a task the user removed.

## 0. A request from the planet page

The page's **Generate prompt** button copies a request like
`/hexplanet Write the prompt for the new task "Offline mode" (priority: Normal).` When you get one:

1. Find that task in `todo` in `<project>/.claude/hexplanet/tasks.json` (it has no `prompt` yet). If it isn't
   there (it was saved only in the user's browser), add it to `todo`.
2. Read enough of the project to understand the task, then give it a `prompt` (rules in step 2), the priority
   the request names as `pri` (Urgent 1, Normal 2, Low 3), and a fitting `cat` from the planet's existing
   categories in place of `New`. Change nothing else in the file.
3. Reply in one or two lines with the prompt you wrote. The open page picks the change up within a few seconds,
   so don't reopen it unless the user asks.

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
`prompt` is grey: tasks the user added on the page start that way. Hovering a cell shows its finished or started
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

## 3. Pick the port and the launcher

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

- **Browser pane:** call `mcp__Claude_Browser__preview_start` with name `hexplanet`. If it reports the server
  was reused, call `mcp__Claude_Browser__navigate` to `http://localhost:<port>/` so the latest tasks show.
- **No browser pane (terminal Claude Code):** if nothing is listening on `<port>` yet, start the server in the
  background (`<runtime> -NoProfile -ExecutionPolicy Bypass -File <skill>/serve.ps1 -Root <project>/.claude/hexplanet -Port <port>`,
  run in the background), then tell the user to open `http://localhost:<port>/` in their browser.

## 5. Reply

One or two short lines: where the planet is open (say if it was just created and how many tasks are done
out of the total); clicking a blue or red cell copies its prompt to paste into the chat. Mention tasks you updated.
Don't commit anything; if asked, `.claude/hexplanet/` can be committed or added to `.gitignore`.
