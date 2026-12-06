/// The entry point that the Dart Analysis Server loads.
///
/// Don't depend on this package from an app's `pubspec.yaml`. Enable it in
/// `analysis_options.yaml` instead:
///
/// ```yaml
/// plugins:
///   a11y_lints: ^0.1.0
/// ```
library;

import 'package:a11y_lints/src/plugin.dart';
import 'package:analysis_server_plugin/plugin.dart';

/// The plugin instance. The analysis server looks it up by this name.
final Plugin plugin = A11yLintsPlugin();
