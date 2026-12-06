# a11y_lints

Accessibility lint rules and quick fixes for Flutter, built on Dart's official
analyzer plugin system. They catch unlabeled controls, hidden controls,
blocked text scaling, locked orientation and small tap targets while you
type, in your IDE and in `flutter analyze`, and most come with a one-click
fix.

Each rule is mapped to the WCAG success criterion it checks, and reports only
what the code shows for certain: when a value is only known at run time, the
rule stays silent.

## Rules

| Rule | Reports | WCAG | Default | Quick fix |
| --- | --- | --- | --- | --- |
| [`missing_button_label`](doc/rules/missing_button_label.md) | Icon-only buttons without a tooltip or label | 1.1.1, 4.1.2 (A) | on | ✓ |
| [`missing_image_label`](doc/rules/missing_image_label.md) | Images that are neither labeled nor decorative | 1.1.1 (A) | on | ✓ |
| [`missing_gesture_label`](doc/rules/missing_gesture_label.md) | Tappable icons, and tap areas with nothing to announce, built with `GestureDetector` or `InkWell` | 4.1.2, 1.1.1 (A) | on | ✓ |
| [`missing_control_label`](doc/rules/missing_control_label.md) | Checkboxes, radio buttons and switches without a label | 4.1.2, 1.3.1 (A) | on | ✓ |
| [`excluded_interactive_semantics`](doc/rules/excluded_interactive_semantics.md) | `ExcludeSemantics` that hides a control | 4.1.2, 2.1.1 (A) | on | ✓ |
| [`restricted_text_scaling`](doc/rules/restricted_text_scaling.md) | Disabled or capped text scaling | 1.4.4 (AA) | on | ✓ |
| [`hint_text_without_label`](doc/rules/hint_text_without_label.md) | Text fields labeled only by hint text | 3.3.2, 1.3.1 (A) | opt-in | ✓ |
| [`locked_orientation`](doc/rules/locked_orientation.md) | Apps locked to portrait or landscape | 1.3.4 (AA) | opt-in | |
| [`small_tap_target`](doc/rules/small_tap_target.md) | Controls forced below 48×48 (44×44 Cupertino) | 2.5.8 (AA) | opt-in | ✓ |
| [`shrink_wrapped_tap_target`](doc/rules/shrink_wrapped_tap_target.md) | `MaterialTapTargetSize.shrinkWrap` | 2.5.8 (AA) | opt-in | ✓ |
| [`redundant_semantic_role`](doc/rules/redundant_semantic_role.md) | Labels such as "Close button" | 4.1.2 (best practice) | opt-in | ✓ |

Rules that are on by default report failures of WCAG level A or AA as
warnings. Opt-in rules report as infos, because whether they apply depends on
your design, such as a deliberately dense layout.

## Getting started

Requires Dart 3.13 or later (the Flutter release that ships it, or later).

1. Enable the plugin in your app's `analysis_options.yaml`. It's a top-level
   `plugins:` section, not the old `analyzer: plugins:`, and you don't add the
   package to `pubspec.yaml`:

   ```yaml
   plugins:
     a11y_lints: ^0.1.0
   ```

2. Restart the Dart Analysis Server (in VS Code: **Dart: Restart Analysis
   Server**; in Android Studio: the **Restart Dart Analysis Server** button).
   The analysis server reads the `plugins:` section only when it starts.

Diagnostics now appear in your editor, and `flutter analyze` and
`dart analyze` report them, so your CI checks them too.

### Enable the opt-in rules

```yaml
plugins:
  a11y_lints:
    version: ^0.1.0
    diagnostics:
      hint_text_without_label: true
      locked_orientation: true
      small_tap_target: true
      shrink_wrapped_tap_target: true
      redundant_semantic_role: true
```

### Change a severity, or disable a rule

Each entry under `diagnostics:` takes `true`, `false`, `info`, `warning` or
`error`:

```yaml
plugins:
  a11y_lints:
    version: ^0.1.0
    diagnostics:
      missing_image_label: info       # report, but don't fail CI
      restricted_text_scaling: error  # block merges
      locked_orientation: false
```

### Suppress one occurrence

Prefix the rule name with the plugin name:

```dart
// ignore: a11y_lints/locked_orientation
SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft]);
```

Use `// ignore_for_file: a11y_lints/<rule>` for a whole file.

## How it decides

- **Classes are matched by name and package.** `Image` means Flutter's
  `Image`; your own class named `Image` is never reported. flutter_svg's
  `SvgPicture` is recognized too.
- **Unknown means silent.** A label computed at run time, a custom widget whose
  contents can't be seen, or `excludeFromSemantics: someFlag` all get the
  benefit of the doubt. Broken, unresolved code is skipped.
- **Context counts.** A button or checkbox inside a labeled `Semantics` or
  `Tooltip`, or merged with text by `MergeSemantics`, isn't reported. The
  searches look through layout widgets such as `Padding`, `Center` and `Row`.
- **Each problem is reported once.** An unlabeled image inside an
  `IconButton` is reported as an unlabeled button, not also as an unlabeled
  image.
- **Test code is skipped.** Files in test directories build widgets to
  exercise them.
- **Dot shorthands are understood**, such as `.noScaling`, `.shrinkWrap` and
  `.new(...)`.

## What static analysis can't check

Some barriers only exist at run time: the contrast of themed colors, the
actual size of a laid-out tap target, or the reading order of a screen. Pair
this plugin with Flutter's accessibility guidelines in widget tests:

```dart
testWidgets('home screen meets accessibility guidelines', (tester) async {
  final handle = tester.ensureSemantics();
  await tester.pumpWidget(const MyApp());
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
});
```

And test with TalkBack and VoiceOver: no tool replaces trying the app the way
your users do.

## Reliability, performance and security

- **Contained failures.** The analysis server stops analyzing a file for all
  of a plugin's rules if one throws, so every rule and fix contains its own
  errors in production. Under `dart test`, the same errors fail loudly.
- **Fixes never half-apply.** Each fix plans its edits as plain data first,
  and only then writes them.
- **Constant cost.** Rules visit only the syntax nodes they need, check the
  cheap class name before anything else, and bound every tree search in depth
  and size.
- **No side effects.** The plugin runs inside your analysis server with your
  permissions, so it never touches the file system, the network, processes or
  native code, and depends only on packages published by the Dart team. Tests
  enforce these properties; see [SECURITY.md](SECURITY.md).

## Example

[`example/`](example/) is a small Flutter app with one instance of each issue,
next to the accessible version. Open it in your IDE to see the diagnostics and
try the quick fixes.

## Contributing

Bug reports with a code snippet are the most useful contribution: a false
positive is a bug. See [CONTRIBUTING.md](CONTRIBUTING.md) to add a rule.

## License

BSD 3-Clause; see [LICENSE](LICENSE).
