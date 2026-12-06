import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/missing_control_label.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MissingControlLabelTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class MissingControlLabelTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => MissingControlLabel();

  Future<void> test_checkbox_besideText() async {
    var code = src(r'''
Widget f(bool on) => Row(
  children: [
    Checkbox(value: on, onChanged: null),
    Text('Remember me'),
  ],
);
''');
    await assertLints(code, [
      At(
        'Checkbox',
        message: 'The Checkbox has no accessible label',
        correction: "Try adding a 'semanticLabel', or wrapping the Checkbox",
      ),
    ]);
  }

  Future<void> test_checkbox_inSizedBox_besideRichText() async {
    // A terms-of-service checkbox whose text has links.
    var code = src(r'''
Widget f(bool on) => Row(
  children: [
    SizedBox(width: 20, height: 20, child: Checkbox(value: on, onChanged: null)),
    RichText(text: 'I agree to the terms'),
  ],
);
''');
    await assertLints(code, [At('Checkbox')]);
  }

  Future<void> test_checkbox_semanticLabel() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) =>
    Checkbox(value: on, onChanged: null, semanticLabel: 'Remember me');
'''),
    );
  }

  Future<void> test_checkbox_semanticLabelAtRunTime() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on, String label) =>
    Checkbox(value: on, onChanged: null, semanticLabel: label);
'''),
    );
  }

  Future<void> test_checkbox_emptySemanticLabel() async {
    var code = src(r'''
Widget f(bool on) => Checkbox(value: on, onChanged: null, semanticLabel: '');
''');
    await assertLints(code, [At('Checkbox')]);
  }

  Future<void> test_checkbox_adaptive() async {
    var code = src(r'''
Widget f(bool on) => Checkbox.adaptive(value: on, onChanged: null);
''');
    await assertLints(code, [
      At('Checkbox.adaptive', message: 'The Checkbox.adaptive has no'),
    ]);
  }

  Future<void> test_radio_inTappableRow() async {
    // The row is tappable, but the radio button is still announced on its
    // own, without a label.
    var code = src(r'''
Widget f(void Function() select) => InkWell(
  onTap: select,
  child: Row(children: [Radio<String>(value: 'Yes'), Text('Yes')]),
);
''');
    await assertLints(code, [
      At(
        'Radio<String>',
        message: 'The Radio has no accessible label',
        correction: 'Try using a RadioListTile, or wrapping the Radio',
      ),
    ]);
  }

  Future<void> test_switch() async {
    var code = src(r'''
Widget f(bool on) => Row(
  children: [Text('Notifications'), Switch(value: on, onChanged: null)],
);
''');
    await assertLints(code, [
      At('Switch', correction: 'Try using a SwitchListTile'),
    ]);
  }

  Future<void> test_switch_adaptive() async {
    var code = src(r'''
Widget f(bool on) => Switch.adaptive(value: on, onChanged: null);
''');
    await assertLints(code, [At('Switch.adaptive')]);
  }

  Future<void> test_cupertinoSwitch() async {
    var code = src(r'''
Widget f(bool on) => CupertinoSwitch(value: on, onChanged: null);
''');
    await assertLints(code, [
      At(
        'CupertinoSwitch',
        correction:
            'Try wrapping the CupertinoSwitch and its label text in '
            "'MergeSemantics'.",
      ),
    ]);
  }

  Future<void> test_cupertinoRadio() async {
    var code = src(r'''
Widget f() => CupertinoRadio<int>(value: 1);
''');
    await assertLints(code, [At('CupertinoRadio<int>')]);
  }

  Future<void> test_cupertinoCheckbox_semanticLabel() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) =>
    CupertinoCheckbox(value: on, onChanged: null, semanticLabel: 'Agree');
'''),
    );
  }

  Future<void> test_mergeSemanticsWithText() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) => MergeSemantics(
  child: Row(
    children: [
      Switch(value: on, onChanged: null),
      Padding(padding: EdgeInsets.zero, child: Text('Notifications')),
    ],
  ),
);
'''),
    );
  }

  Future<void> test_mergeSemanticsWithoutText() async {
    var code = src(r'''
Widget f(bool on) => MergeSemantics(child: Switch(value: on, onChanged: null));
''');
    await assertLints(code, [At('Switch')]);
  }

  Future<void> test_labeledBySemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) => Semantics(
  label: 'Notifications',
  child: Switch(value: on, onChanged: null),
);
'''),
    );
  }

  Future<void> test_listTileSlot() async {
    // A plain ListTile doesn't merge its title with its leading widget.
    var code = src(r'''
Widget f(bool on) => ListTile(
  leading: Checkbox(value: on, onChanged: null),
  title: Text('Wi-Fi'),
);
''');
    await assertLints(code, [At('Checkbox')]);
  }

  Future<void> test_checkboxListTile() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) =>
    CheckboxListTile(value: on, onChanged: null, title: Text('Wi-Fi'));
'''),
    );
  }

  Future<void> test_excludedByAncestor() async {
    // Reported by excluded_interactive_semantics instead.
    await assertNoDiagnostics(
      src(r'''
Widget f(bool on) =>
    ExcludeSemantics(child: Checkbox(value: on, onChanged: null));
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel() async {
    var code = src(r'''
Widget f(bool on) => Checkbox(value: on, onChanged: null);
''');
    await assertLints(code, [At('Checkbox')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f(bool on) => Checkbox(semanticLabel: 'Describe the option', value: on, onChanged: null);
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_replacesEmptyLabel() async {
    var code = src(r'''
Widget f(bool on) => Checkbox(value: on, onChanged: null, semanticLabel: '');
''');
    await assertLints(code, [At('Checkbox')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f(bool on) => Checkbox(value: on, onChanged: null, semanticLabel: 'Describe the option');
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_notOfferedForSwitch() async {
    var code = src(r'''
Widget f(bool on) => Switch(value: on, onChanged: null);
''');
    await assertLints(code, [At('Switch')]);
    expect(await applyFix(AddSemanticLabel.new), isNull);
  }
}
