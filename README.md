# Hermetic Rifts

2D dark-alchemy survivor-like (Vampire Survivors pacing x Risk of Rain 2 director) built in **Godot 4.7** with typed GDScript (`Godot/hermetic-rifts/`).

- Design and tech canon: [`knowledge/README.md`](knowledge/README.md)
- Agent rules and workflow: [`AGENTS.md`](AGENTS.md) and [`Godot/AGENTS.md`](Godot/AGENTS.md)

## Headless verification

```bash
godot --headless --path Godot/hermetic-rifts -s res://tests/qa_suite.gd
godot --headless --path Godot/hermetic-rifts -s res://src/smoke/loop_smoke.gd
godot --headless --path Godot/hermetic-rifts --quit-after 60
```

*(Note: `web/` contains the closed/archived legacy Phaser HTML5 prototype; all active development happens exclusively in `Godot/hermetic-rifts/`.)*
