# excluded_interactive_semantics

**On by default** · warning · Quick fixes: *Remove the 'ExcludeSemantics' wrapper*, *Remove 'excludeSemantics: true'*

WCAG 2.2: [4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A),
[2.1.1 Keyboard](https://www.w3.org/WAI/WCAG22/Understanding/keyboard.html) (A)

## What it reports

- `ExcludeSemantics` (with `excluding` absent or `true`) that wraps an
  interactive widget.
- `Semantics(excludeSemantics: true)` that wraps an interactive widget and
  doesn't declare its own `onTap` or `onLongPress` action.

Interactive widgets include buttons, text fields, checkboxes, radios,
switches, sliders, chips, dropdowns, list tiles with `onTap`, and gesture
widgets with an activation callback. The search looks through `child` and
`children`, and the slots of list tiles, a few levels deep.

## Why it matters

Excluding semantics removes the control from the semantics tree. Screen
readers, switch access and voice control can no longer find or activate it,
even though it is visible and works with touch.

## Examples

```dart
// Reported: the checkbox can't be reached with a screen reader.
ExcludeSemantics(
  child: Row(children: [const Text('Remember me'), Checkbox(value: on, onChanged: toggle)]),
);
```

```dart
// OK: one control with a merged label.
MergeSemantics(
  child: Row(children: [const Text('Remember me'), Checkbox(value: on, onChanged: toggle)]),
);

// OK: the Semantics node replaces the control and keeps its action.
Semantics(
  excludeSemantics: true,
  button: true,
  label: 'Play',
  onTap: play,
  child: PlayButtonArtwork(onPressed: play),
);
```

## Quick fixes

- **Remove the 'ExcludeSemantics' wrapper**: replaces the wrapper with its
  child, re-indented.
- **Remove 'excludeSemantics: true'**: deletes the argument from `Semantics`.

## When it stays silent

`excluding` or `excludeSemantics` is computed at run time, the excluded subtree
has no interactive widget, or a `Semantics` (the excluding one, or one around
it) declares its own `onTap` or `onLongPress` action and so stands in for the
hidden control.

## Configuration

Use `excluded_interactive_semantics: false` (or a severity) under
`plugins: a11y_lints: diagnostics:`, or
`// ignore: a11y_lints/excluded_interactive_semantics`.
