# missing_button_label

**On by default** · warning · Quick fixes: *Add a 'tooltip'*, *Add a semantic label*

WCAG 2.2: [1.1.1 Non-text Content](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content.html) (A),
[4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A)

## What it reports

Buttons whose only content is an icon or an image, and that have no other
accessible label:

- `IconButton` (and `IconButton.filled`, `.filledTonal`, `.outlined`) without a
  `tooltip`, unless its icon has a `semanticLabel` or is text.
- `FloatingActionButton`, `.small` and `.large` without a `tooltip`, whose
  `child` is an unlabeled `Icon`, `Image` or `SvgPicture` (or no child at all).
- `TextButton`, `ElevatedButton`, `FilledButton`, `FilledButton.tonal`,
  `OutlinedButton`, `MaterialButton`, `RawMaterialButton` and `CupertinoButton`
  whose `child` is an unlabeled icon or image.

A `tooltip: null` or a blank string counts as no label. A decorative image
(`excludeFromSemantics: true`) inside a button contributes no label either.

## Why it matters

A screen reader announces an unlabeled icon button as just "button". The user
can hear that there is a control, but not what it does, so they have to
guess, or give up.

## Examples

```dart
// Reported: announced as "button".
IconButton(onPressed: close, icon: const Icon(Icons.close));

// Reported: an icon-only ElevatedButton.
ElevatedButton(onPressed: add, child: const Icon(Icons.add));
```

```dart
// OK: announced as "Close, button", and shown on long press.
IconButton(tooltip: 'Close', onPressed: close, icon: const Icon(Icons.close));

// OK: the icon carries the label.
ElevatedButton(
  onPressed: add,
  child: const Icon(Icons.add, semanticLabel: 'Add item'),
);
```

## Quick fixes

- **Add a 'tooltip'** (IconButton, FloatingActionButton): inserts
  `tooltip: 'Describe the action'` with the text selected, ready to type over.
  A tooltip is the best fix: screen readers announce it, and sighted users see
  it on long press and hover.
- **Add a semantic label**: adds `semanticLabel` to the button's icon or image.
  If the image was marked decorative, the label replaces
  `excludeFromSemantics: true`.

## When it stays silent

The rule only reports what the code shows for certain. It doesn't report a
button that is the `child` of a labeled `Semantics` or `Tooltip`, or that is
merged with text by a `MergeSemantics` (looking through layout widgets such as
`Padding` and `Row`). It doesn't report text buttons whose child is a custom
widget, since that widget may contain text. It skips test directories.

## Configuration

```yaml
plugins:
  a11y_lints:
    diagnostics:
      missing_button_label: false   # disable
      # missing_button_label: error # or change the severity
```

Suppress one occurrence with `// ignore: a11y_lints/missing_button_label`.
