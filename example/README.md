# a11y_lints example

A small app with one instance of each issue that a11y_lints reports
(`Problems`), next to an accessible version (`Fixed`).

```sh
cd example
flutter pub get
flutter analyze
```

Open `lib/main.dart` in your IDE to see the diagnostics inline and try the
quick fixes. If nothing shows up, restart the Dart Analysis Server: it reads
the `plugins:` section of `analysis_options.yaml` only when it starts.
