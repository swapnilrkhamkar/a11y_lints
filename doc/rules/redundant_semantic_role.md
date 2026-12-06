# redundant_semantic_role

**Opt-in** · info · Quick fix: *Remove the role from the label*

Best practice supporting WCAG 2.2
[4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A)

## What it reports

String labels that repeat the role that screen readers already announce:

- A `tooltip` of `IconButton` or `FloatingActionButton`, or the `label` of
  `Semantics(button: true)`, that ends with "button" or "btn".
- The `label` of `Semantics(link: true)` that ends with "link".
- An image label (or the `label` of `Semantics(image: true)`) that starts with
  "image of", "picture of", "photo of" or "graphic of", or that is nothing but
  one of those words.

## Why it matters

Screen readers announce the role after the label, so "Close button" is read as
"Close button, button". It's noise for screen reader users, and a label like
"Image" gives them no information at all.

Labels that name the content are left alone: "Profile picture" describes what
the picture is, so it isn't reported.

## Examples

```dart
// Reported.
IconButton(tooltip: 'Close button', onPressed: close, icon: const Icon(Icons.close));
Image.asset('dog.png', semanticLabel: 'Image of a dog');
```

```dart
// OK.
IconButton(tooltip: 'Close', onPressed: close, icon: const Icon(Icons.close));
Image.asset('dog.png', semanticLabel: 'A golden retriever catching a ball');
```

## Quick fix

**Remove the role from the label** turns "Close button" into "Close" and
"Image of a dog" into "A dog". It isn't offered when nothing meaningful would
remain, such as for a label that is only "Image".

## Why it's opt-in

It reports noise rather than a barrier.

```yaml
plugins:
  a11y_lints:
    diagnostics:
      redundant_semantic_role: true
```

Suppress one occurrence with `// ignore: a11y_lints/redundant_semantic_role`.
