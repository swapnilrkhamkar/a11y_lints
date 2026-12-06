import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/hint_text_without_label.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(HintTextWithoutLabelTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class HintTextWithoutLabelTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => HintTextWithoutLabel();

  Future<void> test_hintTextOnly() async {
    var code = src(r'''
Widget f() => TextField(decoration: InputDecoration(hintText: 'Email'));
''');
    await assertLints(code, [At("hintText: 'Email'", message: 'hintText')]);
  }

  Future<void> test_hintWidgetOnly() async {
    var code = src(r'''
Widget f() => TextField(decoration: InputDecoration(hint: Text('Email')));
''');
    await assertLints(code, [At("hint: Text('Email')")]);
  }

  Future<void> test_dotShorthand() async {
    var code = src(r'''
Widget f() => TextField(decoration: .new(hintText: 'Email'));
''');
    await assertLints(code, [At("hintText: 'Email'")]);
  }

  Future<void> test_labelText() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => TextField(
  decoration: InputDecoration(labelText: 'Email', hintText: 'ada@example.com'),
);
'''),
    );
  }

  Future<void> test_labelWidget() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => TextField(
  decoration: InputDecoration(label: Text('Email'), hintText: 'ada@example.com'),
);
'''),
    );
  }

  Future<void> test_nullLabelText() async {
    var code = src(r'''
Widget f() => TextField(
  decoration: InputDecoration(labelText: null, hintText: 'Email'),
);
''');
    await assertLints(code, [At("hintText: 'Email'")]);
  }

  Future<void> test_collapsed() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() =>
    TextField(decoration: InputDecoration.collapsed(hintText: 'Search'));
'''),
    );
  }

  Future<void> test_noHint() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => TextField(decoration: InputDecoration());
'''),
    );
  }

  Future<void> test_fix_hintTextToLabelText() async {
    var code = src(r'''
Widget f() => TextField(decoration: InputDecoration(hintText: 'Email'));
''');
    await assertLints(code, [At("hintText: 'Email'")]);
    expect(
      await applyFix(ConvertHintToLabel.new),
      src(r'''
Widget f() => TextField(decoration: InputDecoration(labelText: 'Email'));
'''),
    );
  }

  Future<void> test_fix_hintToLabel() async {
    var code = src(r'''
Widget f() => TextField(decoration: InputDecoration(hint: Text('Email')));
''');
    await assertLints(code, [At("hint: Text('Email')")]);
    expect(
      await applyFix(ConvertHintToLabel.new),
      src(r'''
Widget f() => TextField(decoration: InputDecoration(label: Text('Email')));
'''),
    );
  }
}
