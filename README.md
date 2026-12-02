# hexPlanet

A [Claude Code](https://claude.com/claude-code) skill that turns your project's to-do list into a spinning
planet of hexagons. Every cell is a task: **green** when it's done, **blue** while it's in progress, **red** when
it's still to do. Click a blue or red cell and a ready-made prompt for that task is copied, so you can paste it
straight into Claude.

![hexPlanet showing an example project at 60% progress](docs/screenshot.png)

## What it does

Type `/hexplanet` in Claude Code.

- **First time in a project:** Claude reads the chat and the project (README, plans, TODO notes, recent git
  history) and works out what's done and what's left. Each open task gets a priority and a prompt you can send
  as-is. The planet is saved in your project and opened.
- **Every time after that:** it opens the saved planet, first updating any tasks the chat finished or added.

On the planet:

- **Progress** at the top, counted from done vs. all tasks
- **Priorities:** urgent tasks pulse bright red, normal ones are orange, low ones are plum
- **Hover a cell** to see when it was finished (green), when it was started (blue), or its priority (to-do cells)
- **Category filters** to light up one area at a time (click the lit one again to go back to All)
- **Task list** beside the planet: click a row to open it (its dates or priority and the full prompt) and spin to
  its cell, click it again to close it; **Copy** grabs the prompt
- **+** to add your own task. It starts **grey**; click it (on the planet or in the list) to choose how it gets its prompt:
  - **Generate prompt** copies a request; paste it into the Claude chat and Claude writes the prompt (and picks a
    category). The cell turns into a normal to-do by itself a few seconds later.
  - **Manual prompt** lets you type it yourself.
- **×** next to any task removes it from the planet for good (click twice to confirm)
- The page saves these changes straight into `tasks.json`, and picks up changes Claude makes to it without a reload
- Drag to spin (the surface follows your mouse); the spin slows while you hover over the planet

## Install

You need Claude Code and PowerShell (built into Windows; on macOS or Linux install
[PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell), `pwsh`).

Copy the `hexplanet` folder into your personal skills folder, so it works in every project:

```powershell
git clone https://github.com/Zadereyk0/hexPlanet.git
Copy-Item -Recurse hexPlanet/hexplanet "$HOME/.claude/skills/"
```

```bash
git clone https://github.com/Zadereyk0/hexPlanet.git
cp -r hexPlanet/hexplanet ~/.claude/skills/
```

Or copy it into one project's `.claude/skills/` folder to use it only there. Start a new Claude Code session
and `/hexplanet` is available.

## Where it opens

- **In the chat (always, in the desktop app):** Claude shows the planet right in the conversation, with a table
  of task cards under it, 3 rows at a time. Clicking a hexagon opens its card with the full prompt; clicking a
  card spins the planet to it, and the pencil next to an open task's name renames it. The fullscreen icon shows it bigger
  right in the chat; the window icon copies the planet's local address to paste into any browser (Claude starts its small local server). New tasks appear on the planet
  as soon as you add them. The chat view can't save
  files, so its buttons (start a task, save a prompt, add or remove a task) copy a `/hexplanet` request (and show it in a box);
  paste it into the chat and send it, and Claude updates `tasks.json` and shows the planet again.
- **In the browser (only if you ask, e.g. `/hexplanet browser`):** the built-in browser pane in the desktop app.
  This view saves changes to `tasks.json` itself and updates live.
- **Claude Code in a terminal** (no chat view there): Claude starts the small local server and gives you a
  `http://localhost` link to open in your browser.

The browser page has to come from a local web server (`serve.ps1`) because browsers won't let a page read `tasks.json`
straight from your disk. The server only listens on `localhost`, so nothing is reachable from other computers.
It can write exactly one file, `tasks.json`, and only when the request comes from the planet page itself (other
websites open in your browser can't). The previous version is kept as `tasks.json.bak`.

## What it adds to a project

```
your-project/
  .claude/
    hexplanet/
      index.html    the page (a copy of planet.html, no project data)
      tasks.json    the task list
    launch.json     a "hexplanet" entry so the browser pane can start the server
```

`tasks.json` describes your project's work. Commit it if you're happy to share that, or add
`.claude/hexplanet/` to `.gitignore` if the project is private.

### tasks.json

```json
{
  "title": "Example app",
  "done":  [ { "name": "Login screen", "cat": "App", "finished": "2026-11-28" } ],
  "doing": [ { "name": "Export to PDF", "cat": "Core", "started": "2026-12-01",
               "prompt": "Let's continue adding export to PDF ..." } ],
  "todo":  [ { "name": "Fix crash on save", "cat": "Bug", "pri": 1,
               "prompt": "Let's fix the crash when saving a file with a very long name ..." } ]
}
```

`pri` is 1 (urgent), 2 (normal) or 3 (low). Dates are `YYYY-MM-DD` and optional; `doing` can be left out. A to-do without a `prompt` shows grey. You can edit the file by hand; the open page updates within a few seconds.
See [`example/tasks.json`](example/tasks.json) for a full example.

## Try the page without Claude

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File hexplanet/serve.ps1 -Root example -Port 8790
```

Copy `hexplanet/planet.html` to `example/index.html` first, then open http://localhost:8790/.

## License

[MIT](LICENSE)
