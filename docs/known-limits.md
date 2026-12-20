# Known limits

[Back to the README](../README.md#docs)

- Interrupting Claude with Escape in its own pane fires no hook, so the pane shows `●` until a sweep has seen its screen stand still for about 30s. A panel (popup or dock) sweeps on open and every 10s; with none open, moving to another pane, window or session sweeps, at most every 10s. `s` in the panel marks it idle as it interrupts.
- Answering Claude's permission dialog in its own pane fires no hook until the tool is done (a denial fires none), so the `▲` stays until a sweep sees the dialog change, on the next sweep after the first one that saw it waiting. An answer given before any sweep saw the dialog, or just after the pane was resized, goes unseen: the `▲` then stays until the tool is done, or after a denial until your next prompt. `y` and `Y` in the panel mark it working as they approve, and `N` idle as it denies.
- Pi has no permission prompts of its own, so its `▲` only shows while an extension asks you something.
- With two terminals attached, the docked panel follows whichever one switched windows last.
