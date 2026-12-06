# Contributing

## Development

```sh
dart pub get --no-example
dart test
dart analyze --fatal-infos lib test
dart format lib test
```

`--no-example` skips the Flutter app in `example/`, so the Dart SDK is enough.
With Flutter installed, plain `dart pub get` works too.

To try a change in an app, point the app's `analysis_options.yaml` at your
checkout and restart the analysis server:

```yaml
plugins:
  a11y_lints:
    path: /path/to/a11y_lints
```

The `example/` app is set up this way. If diagnostics don't appear, the
analysis server's diagnostics page lists plugin errors; `print` doesn't work
in plugin code.

## Principles

1. **Precision over recall.** A false positive teaches people to ignore or
   disable the plugin. Report only what the code proves; when a value is only
   known at run time, stay silent.
2. **Identify classes by name and package**, using `WidgetCall` and
   `isClassType`, never by name alone.
3. **Never throw.** Wrap visitor bodies in `guard`, and plan fix edits in
   `planEdits` before anything is written.
4. **Constant cost.** Register only the node types you need, check cheap
   properties first, and keep tree searches bounded (see `semantics.dart`).
5. **No I/O and no new dependencies.** The security tests enforce both.

## Adding a rule

1. Write the rule in `lib/src/rules/<name>.dart`, extending `A11yRule`, with a
   `static const LintCode code` (`DiagnosticSeverity.WARNING` if it will be on
   by default). The problem message ends with a period; the correction message
   starts with "Try". A rule with more than one message extends
   `A11yMultiRule` instead, with one code per message: all of them share the
   rule's name and each has its own `uniqueName`.
2. Add quick fixes in `lib/src/fixes/`, extending `A11yFix`, with a fix kind id
   starting with `a11y_lints.fix.`.
3. Add a `RuleEntry` to `lib/src/catalog.dart`. Turn a rule on by default only
   if it reports a WCAG level A or AA failure with certainty.
4. Test it in `test/rules/<name>_test.dart`: what it reports, what it must not
   report (including code from other packages, run-time values and dot
   shorthands), and each fix. Add any Flutter API you need to
   `test/support/flutter_stubs.dart`, matching the real signature.
5. Document it in `doc/rules/<name>.md`, add a row to the README table, and,
   if it's opt-in, enable it in `example/analysis_options.yaml`.
   `test/catalog_test.dart` checks all of these.
6. Add an entry to `CHANGELOG.md`.

## Releasing

1. Update the version in `pubspec.yaml`, in `CHANGELOG.md`, and in the
   README's configuration snippets.
2. Merge to `main`, then push a tag such as `v0.2.0`. The publish workflow
   validates the package and publishes it to pub.dev after approval in the
   `pub.dev` environment.
