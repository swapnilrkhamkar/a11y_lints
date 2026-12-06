import 'package:a11y_lints/main.dart' as entry_point;
import 'package:a11y_lints/src/catalog.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/error/error.dart';
import 'package:test/test.dart';

typedef _Generator = CorrectionProducer<ParsedUnitResult> Function({
  required CorrectionProducerContext context,
});

void main() {
  late _RecordingRegistry registry;

  setUp(() async {
    registry = _RecordingRegistry();
    await entry_point.plugin.register(registry);
  });

  test('registers on-by-default rules as warnings and the rest as lints', () {
    expect(registry.warningRules.map((rule) => rule.name), [
      for (var entry in ruleCatalog)
        if (entry.enabledByDefault) entry.create().name,
    ]);
    expect(registry.lintRules.map((rule) => rule.name), [
      for (var entry in ruleCatalog)
        if (!entry.enabledByDefault) entry.create().name,
    ]);
  });

  test('registers each rule once', () {
    var names = [
      for (var rule in [...registry.warningRules, ...registry.lintRules])
        rule.name,
    ];
    expect(names.toSet(), hasLength(names.length));
    expect(names, hasLength(ruleCatalog.length));
  });

  test('registers fixes only for codes of registered rules', () {
    var codes = {
      for (var rule in [...registry.warningRules, ...registry.lintRules])
        ...rule.diagnosticCodes,
    };
    expect(codes, containsAll(registry.fixes.keys));
  });

  test('every fix declares a unique, namespaced fix kind', () {
    // The analysis server builds each producer with a stub context to read
    // its fix kind when the plugin registers, so this must not throw.
    var messagesById = <String, String>{};
    for (var generators in registry.fixes.values) {
      for (var generator in generators) {
        final kind = generator(context: StubCorrectionProducerContext.instance)
            .fixKind;
        if (kind == null) {
          fail('A fix producer has no fix kind.');
        }
        expect(kind.id, startsWith('a11y_lints.fix.'));
        var previous = messagesById.putIfAbsent(kind.id, () => kind.message);
        expect(previous, kind.message, reason: 'Fix kind id ${kind.id}');
      }
    }
    expect(messagesById, isNotEmpty);
  });
}

/// Records what the plugin registers.
class _RecordingRegistry implements PluginRegistry {
  final List<AbstractAnalysisRule> warningRules = [];
  final List<AbstractAnalysisRule> lintRules = [];
  final Map<DiagnosticCode, List<_Generator>> fixes = {};

  @override
  void registerAssist(_Generator generator) {}

  @override
  void registerFixForRule(DiagnosticCode code, _Generator generator) =>
      (fixes[code] ??= []).add(generator);

  @override
  void registerLintRule(AbstractAnalysisRule rule) => lintRules.add(rule);

  @override
  void registerWarningRule(AbstractAnalysisRule rule) => warningRules.add(rule);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
