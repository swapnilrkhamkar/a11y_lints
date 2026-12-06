import 'package:a11y_lints/src/catalog.dart';
import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

/// The a11y_lints analyzer plugin.
class A11yLintsPlugin extends Plugin {
  @override
  String get name => 'a11y_lints';

  @override
  void register(PluginRegistry registry) {
    for (var entry in ruleCatalog) {
      var rule = entry.create();
      if (entry.enabledByDefault) {
        registry.registerWarningRule(rule);
      } else {
        registry.registerLintRule(rule);
      }
      for (var code in rule.diagnosticCodes) {
        for (var fix in entry.fixes) {
          registry.registerFixForRule(code, fix);
        }
      }
    }
  }
}
