# shrink_wrapped_tap_target

**Opt-in** · info · Quick fix: *Use 'MaterialTapTargetSize.padded'*

WCAG 2.2: [2.5.8 Target Size (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) (AA),
and the Android (48dp) platform guideline

## What it reports

`MaterialTapTargetSize.shrinkWrap` (or `.shrinkWrap`) passed as an argument,
for example to `ThemeData`, `ButtonStyle`, `styleFrom`, `Checkbox` or a chip.
Comparisons and `switch` cases are ignored.

`CheckboxListTile`, `RadioListTile` and `SwitchListTile` aren't reported.
Tapping anywhere on the tile toggles its control, so the tile is the tap
target, and Flutter shrink-wraps the control by default. A `Checkbox` in a
plain `ListTile` is still reported.

## Why it matters

`shrinkWrap` removes the padding that makes Material controls' tap targets
48×48, shrinking them to their visual size, which is often 40 or less.
`padded` keeps the same look and a comfortable tap area.

## Examples

```dart
// Reported.
ThemeData(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap);
```

```dart
// OK.
ThemeData(materialTapTargetSize: MaterialTapTargetSize.padded);
```

## Quick fix

**Use 'MaterialTapTargetSize.padded'** swaps the value, keeping any prefix or
dot shorthand.

## Why it's opt-in

Like [small_tap_target](small_tap_target.md), it applies the 48×48 platform
guideline, which some dense layouts trade away on purpose.

```yaml
plugins:
  a11y_lints:
    diagnostics:
      shrink_wrapped_tap_target: true
```

Suppress one occurrence with `// ignore: a11y_lints/shrink_wrapped_tap_target`.
