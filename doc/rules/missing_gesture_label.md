# missing_gesture_label

**On by default** · warning · Quick fix: *Add a semantic label* (icons and images)

WCAG 2.2: [4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A),
[1.1.1 Non-text Content](https://www.w3.org/WAI/WCAG22/Understanding/non-text-content.html) (A)

## What it reports

`GestureDetector`, `InkWell` and `InkResponse` with an activation callback
(`onTap`, `onTapDown`, `onTapUp`, `onDoubleTap`, `onLongPress` and its
variants, `onSecondaryTap`) that screen readers can't name, because:

- their only content is an unlabeled `Icon`, `ImageIcon`, `AnimatedIcon`,
  `Image`, `FadeInImage` or `SvgPicture`, or
- they have no content to announce at all: no child, or only layout and
  decoration, such as an empty `Container` or `SizedBox`. Color swatches and
  the segments of a step indicator are typical.

Both checks look through layout widgets such as `Padding` and `Center`.

## Why it matters

A tappable icon or empty tap area built from a gesture widget has nothing for
a screen reader to announce. Unlike `IconButton`, a `GestureDetector` also
doesn't expose the button role, so the control is easy to miss entirely.

## Examples

```dart
// Reported.
GestureDetector(onTap: share, child: const Icon(Icons.share));

// Reported: a tappable step segment with nothing to announce.
GestureDetector(
  onTap: () => goToStep(2),
  child: Container(height: 4, color: stepColor),
);
```

```dart
// OK: the icon is labeled.
GestureDetector(
  onTap: share,
  child: const Icon(Icons.share, semanticLabel: 'Share'),
);

// Better: a real button, with a label and the button role.
IconButton(tooltip: 'Share', onPressed: share, icon: const Icon(Icons.share));

// OK: Semantics names the segment and gives it the button role.
Semantics(
  label: 'Step 2 of 4',
  button: true,
  child: GestureDetector(
    onTap: () => goToStep(2),
    child: Container(height: 4, color: stepColor),
  ),
);
```

## Quick fix

**Add a semantic label** adds `semanticLabel` (or the image's equivalent) to
the unlabeled icon or image, with the text selected. If the image was marked
decorative, the label replaces `excludeFromSemantics: true`. A widget with no
content has nothing to add a label to, so wrap it in `Semantics` yourself.

## When it stays silent

The gesture widget has no activation callback (for example only `onPanUpdate`),
its content includes text or a custom widget, or a labeled `Semantics`,
`Tooltip` or text-merging `MergeSemantics` wraps it. A widget with no content
is also skipped when its `excludeFromSemantics` is `true` or decided at run
time: use that for a tap area that only repeats another, accessible control.

## Configuration

Use `missing_gesture_label: false` (or a severity) under
`plugins: a11y_lints: diagnostics:`, or
`// ignore: a11y_lints/missing_gesture_label`.
