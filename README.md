# hexPlanet

A [Claude Code](https://claude.com/claude-code) skill that turns your project's to-do list into a spinning planet
of hexagons, right in the chat. Every cell is a task, and every unfinished one comes with a ready-made prompt to hand
back to Claude.

<p align="center"><img src="docs/planet.gif" alt="A spinning planet of glowing hexagon cells: green for done, blue for in progress, red, orange and plum for to-do tasks by priority" width="480"></p>

Type `/hexplanet` and Claude reads your project (README, plans, TODO notes, git history and the chat), works out
what's done and what's left, and shows it as a planet:

- 🟩 **green**: done
- 🟦 **blue**: in progress
- 🟥 🟧 🟪 **red, orange, plum**: to do, by priority (urgent, normal, low)
- ⬜ **grey**: tasks you added yourself that don't have a prompt yet

## In the chat

The planet opens inside the conversation, with your tasks laid out underneath as cards. Click a hexagon and its
card opens with the full prompt; click a card and the planet spins to it.

<p align="center"><img src="docs/chat-view.png" alt="The planet in the chat with the task cards below it; the urgent task 'Fix crash on save' is open, showing its prompt, priority and buttons" width="600"></p>

- **Start this task** copies the prompt, so you can paste it and get going.
- **Edit** a prompt or priority, **rename** a task with the pencil, **add** tasks (they appear on the planet at
  once) or **remove** them (click twice to confirm). These copy a short `/hexplanet` request; paste it into the chat
  and Claude updates the task list and shows the planet again.
- **Generate prompt** on a grey task lets Claude write the prompt for you.
- Hover a cell for its finish or start date or its priority, filter by category, drag to spin, and use the
  fullscreen icon for a bigger view.

## In the browser

Ask for `/hexplanet browser`, or click the window icon on the chat planet and paste the copied address into any
browser. The browser page saves your changes to the task list by itself and updates live while Claude works.

<p align="center"><img src="docs/browser-view.png" alt="The browser view: the planet on the left and the task list on the right, with 'Sync between devices' open and its prompt ready to edit" width="760"></p>

## Install

You need Claude Code and PowerShell (built into Windows; on macOS or Linux install
[PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/installing-powershell)).

Copy the `hexplanet` folder into your personal skills folder, so it works in every project:

```powershell
git clone https://github.com/Zadereyk0/hexPlanet.git
Copy-Item -Recurse hexPlanet/hexplanet "$HOME/.claude/skills/"
```

```bash
git clone https://github.com/Zadereyk0/hexPlanet.git
cp -r hexPlanet/hexplanet ~/.claude/skills/
```

Start a new Claude Code session and type `/hexplanet`. (To use it in one project only, copy the folder into that
project's `.claude/skills/` instead.)

Where it shows up:

- **Claude Code desktop app:** in the chat. `/hexplanet browser` opens the browser view in the built-in browser pane.
- **Claude Code in a terminal:** there's no chat view, so Claude starts the browser view and gives you a
  `http://localhost` link.

## How it works

The skill keeps everything for a project in `.claude/hexplanet/`:

```
your-project/
  .claude/
    hexplanet/
      tasks.json    the task list (the only file with project content)
      index.html    the browser page, a copy of planet.html with no project data
```

`tasks.json` describes your project's work, so commit it if you're happy to share that, or add `.claude/hexplanet/`
to `.gitignore` if the project is private.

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

- `pri` is 1 (urgent), 2 (normal) or 3 (low). Dates are `YYYY-MM-DD` and optional.
- A to-do without a `prompt` shows grey. Tasks you add on the planet are marked `"added": true` and stay grey,
  with a border in their priority colour once they have a prompt.
- See [`example/tasks.json`](example/tasks.json) for a full example. You can edit the file by hand.

**The chat view** is `widget.html` with your tasks filled in. Chat widgets can't write files, which is why its
buttons copy requests for Claude.

**The browser view** comes from a tiny local web server (`serve.ps1`), because browsers won't let a page read
`tasks.json` straight from disk. It only listens on `localhost`, it can write exactly one file (`tasks.json`, keeping
the previous version as `tasks.json.bak`), and only the planet page itself can ask it to; other websites can't.

## Try it without Claude

```powershell
Copy-Item hexplanet/planet.html example/index.html
powershell -NoProfile -ExecutionPolicy Bypass -File hexplanet/serve.ps1 -Root example -Port 8790
```

Then open http://localhost:8790/.

## License

[MIT](LICENSE)
