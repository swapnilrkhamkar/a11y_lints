import 'package:a11y_lints/src/fixes/sizing_fixes.dart';
import 'package:a11y_lints/src/rules/shrink_wrapped_tap_target.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ShrinkWrappedTapTargetTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class ShrinkWrappedTapTargetTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => ShrinkWrappedTapTarget();

  Future<void> test_widgetArgument() async {
    var code = src(r'''
Widget f() => Checkbox(
  value: true,
  onChanged: null,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
);
''');
    await assertLints(code, [At('MaterialTapTargetSize.shrinkWrap')]);
  }

  Future<void> test_dotShorthand() async {
    var code = src(r'''
ThemeData f() => ThemeData(materialTapTargetSize: .shrinkWrap);
''');
    await assertLints(code, [At('.shrinkWrap')]);
  }

  Future<void> test_buttonStyle() async {
    var code = src(r'''
Widget f() => TextButton(
  style: TextButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
  onPressed: () {},
  child: Text('OK'),
);
''');
    await assertLints(code, [At('MaterialTapTargetSize.shrinkWrap')]);
  }

  Future<void> test_conditional() async {
    var code = src(r'''
ThemeData f(bool dense) => ThemeData(
  materialTapTargetSize: dense
      ? MaterialTapTargetSize.shrinkWrap
      : MaterialTapTargetSize.padded,
);
''');
    await assertLints(code, [At('MaterialTapTargetSize.shrinkWrap')]);
  }

  Future<void> test_checkboxListTile() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) => CheckboxListTile(
  value: on,
  onChanged: null,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
);
'''),
    );
  }

  Future<void> test_checkboxListTile_adaptive_dotShorthand() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) => CheckboxListTile.adaptive(
  value: on,
  onChanged: null,
  materialTapTargetSize: .shrinkWrap,
);
'''),
    );
  }

  Future<void> test_radioListTile() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => RadioListTile<int>(
  value: 1,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
);
'''),
    );
  }

  Future<void> test_switchListTile() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) => SwitchListTile(
  value: on,
  onChanged: null,
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
);
'''),
    );
  }

  Future<void> test_controlInPlainListTile() async {
    var code = src(r'''
Widget f(bool on) => ListTile(
  title: Text('Subscribe'),
  trailing: Checkbox(
    value: on,
    onChanged: null,
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ),
);
''');
    await assertLints(code, [At('MaterialTapTargetSize.shrinkWrap')]);
  }

  Future<void> test_padded() async {
    await assertNoDiagnostics(
      src(r'''
ThemeData f() =>
    ThemeData(materialTapTargetSize: MaterialTapTargetSize.padded);
'''),
    );
  }

  Future<void> test_comparison() async {
    await assertNoDiagnostics(
      src(r'''
bool f(MaterialTapTargetSize size) => size == MaterialTapTargetSize.shrinkWrap;
'''),
    );
  }

  Future<void> test_switchCase() async {
    await assertNoDiagnostics(
      src(r'''
int f(MaterialTapTargetSize size) {
  switch (size) {
    case MaterialTapTargetSize.shrinkWrap:
      return 1;
    case MaterialTapTargetSize.padded:
      return 2;
  }
}
'''),
    );
  }

  Future<void> test_fix_usePadded() async {
    var code = src(r'''
ThemeData f() =>
    ThemeData(materialTapTargetSize: MaterialTapTargetSize.shrinkWrap);
''');
    await assertLints(code, [At('MaterialTapTargetSize.shrinkWrap')]);
    expect(
      await applyFix(UsePaddedTapTarget.new),
      src(r'''
ThemeData f() =>
    ThemeData(materialTapTargetSize: MaterialTapTargetSize.padded);
'''),
    );
  }

  Future<void> test_fix_usePadded_dotShorthand() async {
    var code = src(r'''
ThemeData f() => ThemeData(materialTapTargetSize: .shrinkWrap);
''');
    await assertLints(code, [At('.shrinkWrap')]);
    expect(
      await applyFix(UsePaddedTapTarget.new),
      src(r'''
ThemeData f() => ThemeData(materialTapTargetSize: .padded);
'''),
    );
  }
}
