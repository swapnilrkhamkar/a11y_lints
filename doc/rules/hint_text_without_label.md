# hint_text_without_label

**Opt-in** · info · Quick fix: *Use the hint as a persistent label*

WCAG 2.2: [3.3.2 Labels or Instructions](https://www.w3.org/WAI/WCAG22/Understanding/labels-or-instructions.html) (A),
[1.3.1 Info and Relationships](https://www.w3.org/WAI/WCAG22/Understanding/info-and-relationships.html) (A)

## What it reports

An `InputDecoration` with `hintText` (or a `hint` widget) and no `labelText`
or `label`. `InputDecoration.collapsed` is ignored, since it can't have a
label.

## Why it matters

Hint text disappears as soon as the user types, so the field loses its name
for anyone who forgets what it was for, which is common for people with
cognitive or memory impairments. A label stays visible, floats above the
input, and is the field's name for screen readers.

A visible text widget placed above the field doesn't fix this: it isn't
associated with the field in the semantics tree.

## Examples

```dart
// Reported.
TextField(decoration: InputDecoration(hintText: 'Email'));
```

```dart
// OK: a persistent label, and an example as the hint.
TextField(
  decoration: InputDecoration(labelText: 'Email', hintText: 'ada@example.com'),
);
```

## Quick fix

**Use the hint as a persistent label** renames `hintText` to `labelText`, or
`hint` to `label`.

## Why it's opt-in

Some designs, such as a search field with a search icon, deliberately use only
hint text. Enable the rule where your design system requires labels:

```yaml
plugins:
  a11y_lints:
    diagnostics:
      hint_text_without_label: true
```

Suppress one occurrence with `// ignore: a11y_lints/hint_text_without_label`.
