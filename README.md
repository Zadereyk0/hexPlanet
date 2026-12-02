# hexPlanet

A [Claude Code](https://claude.com/claude-code) skill that turns your project's to-do list into a spinning
planet of hexagons. Every cell is a task: **green** when it's done, **red** when it isn't. Click a red cell and
a ready-made prompt for that task is copied, so you can paste it straight into Claude.

![hexPlanet showing an example project at 60% progress](docs/screenshot.png)

## What it does

Type `/hexplanet` in Claude Code.

- **First time in a project:** Claude reads the chat and the project (README, plans, TODO notes, recent git
  history) and works out what's done and what's left. Each open task gets a priority and a prompt you can send
  as-is. The planet is saved in your project and opened.
- **Every time after that:** it opens the saved planet, first updating any tasks the chat finished or added.

On the planet:

- **Progress** at the top, counted from done vs. all tasks
- **Priorities:** urgent tasks pulse bright red; normal ones are red; "later" ones are dark red
- **Category filters** to light up one area at a time
- **Task list** beside the planet; click a row to spin to its cell, or **Copy** to grab its prompt
- **+** to add your own task (kept in the browser, per project)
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

- **Claude Code desktop app:** in the built-in browser pane, next to the chat.
- **Claude Code in a terminal:** Claude starts the small local server and gives you a `http://localhost` link
  to open in your browser.

The page has to come from a local web server (`serve.ps1`) because browsers won't let a page read `tasks.json`
straight from your disk. The server only listens on `localhost`, so nothing is reachable from other computers.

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
  "done": [ { "name": "Login screen", "cat": "App" } ],
  "todo": [ { "name": "Fix crash on save", "cat": "Bug", "pri": 1,
              "prompt": "Let's fix the crash when saving a file with a very long name ..." } ]
}
```

`pri` is 1 (urgent), 2 (normal) or 3 (later). You can edit the file by hand; reload the page to see changes.
See [`example/tasks.json`](example/tasks.json) for a full example.

## Try the page without Claude

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File hexplanet/serve.ps1 -Root example -Port 8790
```

Copy `hexplanet/planet.html` to `example/index.html` first, then open http://localhost:8790/.

## License

[MIT](LICENSE)
