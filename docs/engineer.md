# Turn Battle

Three steps north enter a fight. Primary strikes. Leap guards. An action on the other side is skipped.

This is a starter, not a full game. The opener stays the main scene. The follow-on scene is scenes/fight.tscn. Advance only when the new rule allows it.

## Files

- scenes/opener.tscn is the main scene. The layout lives here so the editor is not empty.
- scenes/fight.tscn is the follow-on scene.
- scripts/rules.gd holds the loop and the reject. Autowork tests this file. It does not need a window.
- scripts/presenter.gd reads opener input and calls the rules. It looks up nodes in the scene.
- scripts/follow.gd runs the fight. You play side a; side b is the foe and strikes on its own after a short delay. Input on the foe's turn is skipped and shown in the HUD. After a win, primary starts a fresh fight. It also drives the HUD (HP bars, turn banner, arrow) and the effects: `_paint` compares the points with the last shown values, so any rule change that moves points gets a hit or heal effect for free.
- scenes/hud_theme.tres is the project theme (m5x7 font, panel and bar styles). scenes/veil.tscn and scripts/veil.gd show "Paused" while BootGuard halts the tree.
- assets/ holds the CC0 art, sounds and font, listed in assets/CREDITS.md. FighterA and FighterB are AnimatedSprite2D nodes whose animations live in the `*_frames.tres` files. Pixel art uses nearest filtering (project setting).
- tools/capture holds a scripted demo that drives both scenes and prints DEMO PASS / FAIL lines.
- autoload/boot_guard.gd checks the input map, clamps volume to 0..1, and pauses on halt.
- autoload/launch_events.gd sends session_start, boot_ok, first_input, session_end, and quit only after app_id and build_id are both set.
- mcp/register.gd registers the game MCP tools.
- tests/gdscript holds the Autowork tests.
- tools/check_names.py fails if a gameplay declaration matches the source template.
- docs/crash-reporting.md explains the sidecar.

## Extend

`use_vial(who)` heals on your side and is skipped on the other side. `scenes/fight.tscn` uses the vial once. After that, add a second vial the fight can spend.

Change the rule first, then the scene, then the presenter. Add an Autowork test for the new reject. Run the name check before you save a new declaration.

## Editor MCP

http://127.0.0.1:6506/mcp

This is the engine catalog. Use it to inspect the scene, scripts, and Autowork tools. The project sets blazium/justamcp/server_enabled and override_editor_settings so the editor listens on 6506. Autowork tools are enabled. Headless Autowork still needs --enable-mcp or the editor host stays off. Do not dump the whole catalog. Call blazium_list_toolsets, then one toolset.

## Game MCP

http://127.0.0.1:6507/mcp

This host only exposes tools from res://mcp/register.gd:

- read_turn reads the live rules on /root/Opener, or /root/Follow once the fight is running. If neither scene is running, the tool returns scene_down.
- reset_turn resets those live rules.
- set_halt pauses through BootGuard. Pass halted, or omit it to toggle.
- exercise_turn calls one rule function. Pass action and an args array. Actions: act, reset_fight. Names that start with an underscore are rejected. This is not eval.
- starter_brief is a prompt with this same guidance.

.cursor/mcp.json points Cursor at both hosts when this folder is the workspace.

Only one starter can listen at a time. Every starter uses ports 6506 and 6507.

## Tests

```
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Autowork can print a missing-camera line because the test runner is the main loop, and that line must not fail the process.
