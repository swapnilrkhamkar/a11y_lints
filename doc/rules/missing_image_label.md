# missing_image_label

**On by default** · warning · Quick fixes: *Add a semantic label*, *Mark the image as decorative*

WCAG 2.2: [1.1.1 Non-text Content](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content.html) (A)

## What it reports

`Image` (all constructors), `FadeInImage`, and flutter_svg's `SvgPicture` that
have neither a label (`semanticLabel`, `imageSemanticLabel`, or
`semanticsLabel`) nor `excludeFromSemantics: true`. A blank label counts as no
label.

## Why it matters

Flutter exposes such an image to assistive technologies as an image with an
empty label, so screen reader users hear "image" and nothing more. Every image
should either describe its content, or be hidden because it's decorative.

## Examples

```dart
// Reported.
Image.asset('assets/team.jpg');
SvgPicture.asset('assets/chart.svg');
```

```dart
// OK: meaningful content is described.
Image.asset('assets/team.jpg', semanticLabel: 'The team at the 2026 offsite');

// OK: decoration is hidden from screen readers.
Image.asset('assets/divider.png', excludeFromSemantics: true);
```

## Quick fixes

- **Add a semantic label**: inserts the right label parameter for the widget,
  with the text selected. Replaces a blank label if there is one.
- **Mark the image as decorative**: adds `excludeFromSemantics: true`, flips an
  explicit `false`, or replaces a blank label.

## When it stays silent

- The image is the icon or child of a button or a tappable gesture widget;
  [missing_button_label](missing_button_label.md) and
  [missing_gesture_label](missing_gesture_label.md) report the control instead,
  since its label is what matters.
- An ancestor labels it (`Semantics(label: ...)`, `Tooltip`) or hides it
  (`ExcludeSemantics`, `Semantics(excludeSemantics: true)`), looking through
  layout widgets.
- `excludeFromSemantics` is computed at run time.
- The file is in a test directory.

## Configuration

Disable it, or change its severity, under `plugins: a11y_lints: diagnostics:`
with `missing_image_label: false` or `missing_image_label: info`. Suppress one
occurrence with `// ignore: a11y_lints/missing_image_label`.
