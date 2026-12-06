# restricted_text_scaling

**On by default** · warning · Quick fix: *Raise 'maxScaleFactor' to 2.0*

WCAG 2.2: [1.4.4 Resize Text](https://www.w3.org/WAI/WCAG22/Understanding/resize-text.html) (AA)

## What it reports

Code that stops text from following the user's font size setting:

- `TextScaler.noScaling` passed as an argument, such as
  `textScaler: TextScaler.noScaling` or `.noScaling`.
- A fixed `TextScaler.linear(x)` with a constant `x`, passed as an argument.
- `textScaler.clamp(maxScaleFactor: x)` with a constant `x` below 2.0.
- `MediaQuery.withNoTextScaling(...)`.
- `MediaQuery.withClampedTextScaling(maxScaleFactor: x, ...)` with a constant
  `x` below 2.0.

## Why it matters

People with low vision rely on the system font size. WCAG 1.4.4 asks that text
can grow to 200% without losing content or function. Disabling or capping
scaling to protect a layout moves the cost onto the people who need large
text.

## Examples

```dart
// Reported.
MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: app);
Text('Total', textScaler: TextScaler.noScaling);
```

```dart
// OK: text can reach 200%; test the layout at that size.
MediaQuery.withClampedTextScaling(maxScaleFactor: 2.0, child: app);
```

## Quick fix

**Raise 'maxScaleFactor' to 2.0** for the clamping forms. For the others,
remove the override and fix the layout, for example with `Flexible`, wrapping,
or scrolling.

## When it stays silent

The value is computed at run time, the scaler is compared rather than applied
(`scaler == TextScaler.noScaling`), or `clamp` is called on a number rather
than a `TextScaler`.

## Configuration

Use `restricted_text_scaling: false` (or a severity) under
`plugins: a11y_lints: diagnostics:`, or
`// ignore: a11y_lints/restricted_text_scaling`.
