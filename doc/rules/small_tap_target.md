# small_tap_target

**Opt-in** · info · Quick fix: *Increase the size to the minimum tap target*

WCAG 2.2: [2.5.8 Target Size (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) (AA),
and the Android (48dp) and Apple (44pt) platform guidelines

## What it reports

A `SizedBox`, `SizedBox.square`, `SizedBox.shrink`, `Container` (with a width,
height or constraints) or `ConstrainedBox` whose constant size forces an
interactive child below the minimum tap target: 48×48 logical pixels, or
44×44 for Cupertino widgets. It looks through widgets that pass constraints
on, such as `Center`, `Padding` and `Semantics`.

## Why it matters

Small targets are hard to hit for people with tremors or limited dexterity,
and for everyone on the move. Material buttons pad their tap area to 48×48,
but a tight parent size clips that padding away.

## Examples

```dart
// Reported: the IconButton's tap area is 32×32.
SizedBox(
  width: 32,
  height: 32,
  child: IconButton(tooltip: 'Close', onPressed: close, icon: const Icon(Icons.close)),
);
```

```dart
// OK: let the button keep its 48×48 tap area.
IconButton(tooltip: 'Close', onPressed: close, icon: const Icon(Icons.close));
```

## Quick fix

**Increase the size to the minimum tap target** raises the literal width,
height or dimension values that are too small. It isn't offered when the size
comes from a constant variable, which may be shared.

## Why it's opt-in

The 48×48 threshold follows Flutter's `kMinInteractiveDimension` and Android
guidance. That is stricter than WCAG 2.2's 24×24 level AA minimum, and WCAG
2.1 (the version that EN 301 549 v3.2.1 references) has no level AA target
size requirement at all. Dense desktop layouts sometimes trade size for
density on purpose.

```yaml
plugins:
  a11y_lints:
    diagnostics:
      small_tap_target: true
```

Suppress one occurrence with `// ignore: a11y_lints/small_tap_target`.
