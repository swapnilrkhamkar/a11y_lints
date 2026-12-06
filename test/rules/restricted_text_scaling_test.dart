import 'package:a11y_lints/src/fixes/sizing_fixes.dart';
import 'package:a11y_lints/src/rules/restricted_text_scaling.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RestrictedTextScalingTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class RestrictedTextScalingTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => RestrictedTextScaling();

  Future<void> test_noScaling() async {
    var code = src(r'''
Widget f() => Text('Hi', textScaler: TextScaler.noScaling);
''');
    await assertLints(code, [At('TextScaler.noScaling', message: 'noScaling')]);
  }

  Future<void> test_noScaling_dotShorthand() async {
    var code = src(r'''
Widget f() => Text('Hi', textScaler: .noScaling);
''');
    await assertLints(code, [At('.noScaling')]);
  }

  Future<void> test_noScaling_inMediaQueryData() async {
    var code = src(r'''
Widget f(BuildContext context, Widget child) => MediaQuery(
  data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
  child: child,
);
''');
    await assertLints(code, [At('TextScaler.noScaling')]);
  }

  Future<void> test_noScaling_comparison() async {
    await assertNoDiagnostics(
      src(r'''
bool f(TextScaler scaler) => scaler == TextScaler.noScaling;
'''),
    );
  }

  Future<void> test_linear_fixed() async {
    var code = src(r'''
Widget f() => Text('Hi', textScaler: TextScaler.linear(1.0));
''');
    await assertLints(code, [
      At('TextScaler.linear(1.0)', message: 'linear(1.0)'),
    ]);
  }

  Future<void> test_linear_dotShorthand() async {
    var code = src(r'''
Widget f() => Text('Hi', textScaler: .linear(1.2));
''');
    await assertLints(code, [At('.linear(1.2)')]);
  }

  Future<void> test_linear_computed() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(double factor) => Text('Hi', textScaler: TextScaler.linear(factor));
'''),
    );
  }

  Future<void> test_clamp_belowRequired() async {
    var code = src(r'''
Widget f(BuildContext context) => Text(
  'Hi',
  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
);
''');
    await assertLints(code, [At('maxScaleFactor: 1.3', message: '1.3')]);
  }

  Future<void> test_clamp_constantMaximum() async {
    var code = src(r'''
const double maxTextScale = 1.5;

Widget f(BuildContext context) => Text(
  'Hi',
  textScaler: MediaQuery.textScalerOf(
    context,
  ).clamp(maxScaleFactor: maxTextScale),
);
''');
    await assertLints(code, [At('maxScaleFactor: maxTextScale')]);
  }

  Future<void> test_clamp_atRequired() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(BuildContext context) => Text(
  'Hi',
  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2.0),
);
'''),
    );
  }

  Future<void> test_clamp_minimumOnly() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(BuildContext context) => Text(
  'Hi',
  textScaler: MediaQuery.textScalerOf(context).clamp(minScaleFactor: 1.0),
);
'''),
    );
  }

  Future<void> test_clamp_onNumber() async {
    // No Flutter import: nothing from it is used, and an unused import
    // would add a diagnostic of its own.
    await assertNoDiagnostics(r'''
num f(double scale) => scale.clamp(1.0, 1.3);
''');
  }

  Future<void> test_withNoTextScaling() async {
    var code = src(r'''
Widget f() => MediaQuery.withNoTextScaling(child: Text('Hi'));
''');
    await assertLints(code, [At('MediaQuery.withNoTextScaling')]);
  }

  Future<void> test_withClampedTextScaling_belowRequired() async {
    var code = src(r'''
Widget f() =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: Text('Hi'));
''');
    await assertLints(code, [At('maxScaleFactor: 1.5')]);
  }

  Future<void> test_withClampedTextScaling_aboveRequired() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 3, child: Text('Hi'));
'''),
    );
  }

  Future<void> test_fix_raiseMaxScaleFactor() async {
    var code = src(r'''
Widget f() =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.5, child: Text('Hi'));
''');
    await assertLints(code, [At('maxScaleFactor: 1.5')]);
    expect(
      await applyFix(RaiseMaxScaleFactor.new),
      src(r'''
Widget f() =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 2.0, child: Text('Hi'));
'''),
    );
  }

  Future<void> test_fix_raiseMaxScaleFactor_notOfferedForNoScaling() async {
    var code = src(r'''
Widget f() => Text('Hi', textScaler: TextScaler.noScaling);
''');
    await assertLints(code, [At('TextScaler.noScaling')]);
    expect(await applyFix(RaiseMaxScaleFactor.new), isNull);
  }
}
