# locked_orientation

**Opt-in** · info · No quick fix

WCAG 2.2: [1.3.4 Orientation](https://www.w3.org/WAI/WCAG22/Understanding/orientation.html) (AA)

## What it reports

`SystemChrome.setPreferredOrientations` with a list of `DeviceOrientation`
values that are all portrait or all landscape. An empty list (which restores
the default) and lists that mix both are fine.

## Why it matters

Some people have their device mounted in a fixed orientation, for example on a
wheelchair. An app locked to the other orientation is unusable for them.

## Examples

```dart
// Reported.
SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
```

```dart
// OK.
SystemChrome.setPreferredOrientations(DeviceOrientation.values);
```

## Why it's opt-in

WCAG makes an exception when an orientation is essential, such as for a piano
app or a check deposit camera. Enable the rule if your app has no such screen,
and suppress justified cases with `// ignore: a11y_lints/locked_orientation`.

```yaml
plugins:
  a11y_lints:
    diagnostics:
      locked_orientation: true
```

## Limits

Orientation can also be locked in `AndroidManifest.xml`
(`android:screenOrientation`) and `Info.plist`
(`UISupportedInterfaceOrientations`). Analyzer plugins only see Dart code, so
check those files too.
