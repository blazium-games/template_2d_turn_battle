# Turn Battle

![Turn Battle](https://raw.githubusercontent.com/blazium-games/template_2d_turn_battle/master/docs/media/header.png)

![Turn Battle screenshot](https://raw.githubusercontent.com/blazium-games/template_2d_turn_battle/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_2d_turn_battle/blob/master/docs/media/preview.mp4)

Three steps north enter a fight. Primary strikes. Leap guards. An action on the other side is skipped.

Follow-on scene: `scenes/fight.tscn`.

## What you get

- A tiny overworld (`scenes/opener.tscn`): you are the blue ninja, the red cyclops waits at the end of the dirt path. Walk north three steps and the fight starts.
- A one-on-one turn fight (`scenes/fight.tscn`). You are the ninja and move first. The cyclops takes its turn on its own after a short pause. Each side starts at 6 points; a vial at the start of the fight lifts you to 8.
- A HUD with a face, HP bar and points for each side, a turn banner (YOUR TURN / FOE'S TURN / VICTORY / DEFEAT), an arrow over whoever acts next, and a status line that says what happened and why an action was skipped.
- Feedback for every rule: slash and hit numbers on a strike, a smoke puff on guard, green numbers on a mend or the vial, a red "Not your turn" and a shaking status box on a skipped action, a short screen shake on hits, and a sound for each.
- Pixel art, sounds, a quiet battle loop and the m5x7 font, all CC0 (see Credits). A "Paused / Esc to resume" veil and a "Made with Blazium" line.
- Rules in plain GDScript with Autowork tests, plus a scripted demo in `tools/capture/`.

## How to play

- W (or d-pad up): walk north in the opener. Three steps start the fight.
- F, left click, or the west gamepad button: strike for 2.
- Space or the south gamepad button: guard. It passes your turn.
- D (or d-pad right): mend 1 point on your side. It also ends your turn.
- Acting while it is the foe's turn is skipped, and the status line says so.
- When one side reaches 0 the fight is won. Press F to fight again.
- Escape or Start pauses.

## Where to start editing

- `scripts/rules.gd`: turns, strikes, guard, mend, the vial and the three-step gate. Start here.
- `scripts/follow.gd`: fight input, the foe's turn, the HUD, and the hit / heal / skip effects.
- `scripts/presenter.gd`: opener input and the walk north.
- `scenes/opener.tscn` and `scenes/fight.tscn`: layout, sprites, cameras, sounds, and the HUD.
- `scenes/hud_theme.tres`: the project theme (m5x7 font, Hub colours #231C37 and #AD41DE). `scenes/veil.tscn` is the pause overlay.
- `assets/`: the CC0 art, sounds and font. Sprite animations are in the `*_frames.tres` files.
- `tests/gdscript/test_loop.gd`: rule tests. Add one for each new reject.
- `tools/capture/demo_driver.gd`: the scripted demo used for the preview. Run it with `blazium --path . res://tools/capture/capture.tscn`; it prints `DEMO PASS` / `DEMO FAIL` lines. Set `DEMO_NO_CAPTIONS=1` to hide the caption band.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the d-pad moves. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_turn, reset_turn, set_halt, exercise_turn`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). The docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

Art, sounds, music and font are CC0. The list of packs, authors and files is in [assets/CREDITS.md](assets/CREDITS.md).

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
