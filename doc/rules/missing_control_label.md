# missing_control_label

**On by default** · warning · Quick fix: *Add a semantic label* (checkboxes)

WCAG 2.2: [4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) (A),
[1.3.1 Info and Relationships](https://www.w3.org/WAI/WCAG22/Understanding/info-and-relationships.html) (A)

## What it reports

`Checkbox`, `Radio` and `Switch` (including their `.adaptive` constructors),
and `CupertinoCheckbox`, `CupertinoRadio` and `CupertinoSwitch`, when nothing
gives them an accessible label: no `semanticLabel` (only the checkboxes have
one), and no labeled `Semantics`, or `MergeSemantics` that merges them with
text, around them.

## Why it matters

Text next to a control doesn't label it. Screen readers announce the control
on its own, as only its state, such as "checkbox, not checked", so people
can't tell what they're agreeing to or turning on.

A plain `ListTile` doesn't merge its title with a control in `leading` or
`trailing` either. `CheckboxListTile`, `RadioListTile` and `SwitchListTile`
do, and they also make the whole tile the tap target.

## Examples

```dart
// Reported: announced as "checkbox, not checked".
Row(
  children: [
    Checkbox(value: remember, onChanged: setRemember),
    const Text('Remember me'),
  ],
);
```

```dart
// OK: the list tile labels the checkbox with its title.
CheckboxListTile(
  value: remember,
  onChanged: setRemember,
  title: const Text('Remember me'),
);

// OK: the checkbox has its own label, for example when the text next to it
// contains links.
Checkbox(
  value: accepted,
  onChanged: setAccepted,
  semanticLabel: 'I agree to the terms and the privacy policy',
);

// OK: MergeSemantics announces the switch and its text together.
MergeSemantics(
  child: Row(
    children: [
      const Text('Notifications'),
      Switch(value: notify, onChanged: setNotify),
    ],
  ),
);
```

## Quick fix

**Add a semantic label** adds `semanticLabel` to a `Checkbox` or
`CupertinoCheckbox`, with the text selected. Radio buttons and switches have no
label parameter: use a list tile or `MergeSemantics` instead.

## When it stays silent

The control has a `semanticLabel` (including one computed at run time), or a
labeled `Semantics` or `Tooltip`, or a `MergeSemantics` that also contains
text, wraps it, looking through layout widgets such as `Padding` and `Row`.
Controls hidden by `ExcludeSemantics` are reported by
[excluded_interactive_semantics](excluded_interactive_semantics.md) instead.

## Limitations

The rule only sees the code where the control is built. If callers label your
widget from outside, for example by wrapping it in `MergeSemantics` where it's
used, move the label into the widget, or suppress the diagnostic there.

## Configuration

Use `missing_control_label: false` (or a severity) under
`plugins: a11y_lints: diagnostics:`, or
`// ignore: a11y_lints/missing_control_label`.
