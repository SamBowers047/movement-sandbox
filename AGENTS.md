\# movement-sandbox



Godot 4.8 learning project, GDScript only. The owner is a beginner, so keep code simple and readable.



\## Rules

\- Use Godot 4.8 syntax and APIs only. No Godot 3 leftovers (KinematicBody, yield, export/onready without @, string-based connect).

\- Statically type every variable, parameter and return value.

\- One responsibility per script. Signals go up, calls go down. A child never reaches up to its parent.

\- Reference nodes with @export or %UniqueName, never long get\_node paths.

\- Don't use call\_deferred or zero-second timer workarounds. Fix the underlying order problem.

\- Put tunable numbers in @export vars or a custom Resource, not magic numbers.

\- Don't allocate or look up nodes inside \_process or \_physics\_process.

\- Comments explain why, not what. Delete stale comments.

\- Don't create markdown files unless asked.

\- Before finishing, run the scene and confirm it works with no errors or new warnings.



\## Layout

\- res://assets/environment/ holds the kit .glb files (each has -col collision).

\- res://levels/ holds level scenes. test\_level.tscn is the main scene.

\- res://addons/ holds plugins. Don't edit anything there.



\## Checks

Run both before finishing and fix every error:

\- gdformat player levels test

\- gdlint player levels test

\- Run the GUT tests in res://test and have them all pass.

