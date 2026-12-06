import 'package:a11y_lints/src/fixes/semantics_fixes.dart';
import 'package:a11y_lints/src/rules/excluded_interactive_semantics.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ExcludedInteractiveSemanticsTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class ExcludedInteractiveSemanticsTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => ExcludedInteractiveSemantics();

  Future<void> test_excludeSemantics_button() async {
    var code = src(r'''
Widget f() => ExcludeSemantics(
  child: IconButton(tooltip: 'Close', onPressed: () {}, icon: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('ExcludeSemantics', message: 'IconButton')]);
  }

  Future<void> test_excludeSemantics_notExcluding() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => ExcludeSemantics(
  excluding: false,
  child: IconButton(tooltip: 'Close', onPressed: () {}, icon: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_excludeSemantics_excludingAtRunTime() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool hidden) => ExcludeSemantics(
  excluding: hidden,
  child: IconButton(tooltip: 'Close', onPressed: () {}, icon: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_excludeSemantics_decorative() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => ExcludeSemantics(child: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_excludeSemantics_nestedControl() async {
    var code = src(r'''
Widget f() => ExcludeSemantics(
  child: Row(
    children: [
      Text('Remember me'),
      Checkbox(value: true, onChanged: null),
    ],
  ),
);
''');
    await assertLints(code, [At('ExcludeSemantics', message: 'Checkbox')]);
  }

  Future<void> test_excludeSemantics_tappableGesture() async {
    var code = src(r'''
Widget f() => ExcludeSemantics(
  child: GestureDetector(onTap: () {}, child: Text('Open')),
);
''');
    await assertLints(code, [At('ExcludeSemantics')]);
  }

  Future<void> test_excludeSemantics_gestureWithoutTap() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => ExcludeSemantics(
  child: GestureDetector(onPanUpdate: (_) {}, child: Text('Drag')),
);
'''),
    );
  }

  Future<void> test_semanticsExcludeSemantics_button() async {
    var code = src(r'''
Widget f() => Semantics(
  excludeSemantics: true,
  child: TextButton(onPressed: () {}, child: Text('Save')),
);
''');
    await assertLints(code, [At('Semantics', message: 'TextButton')]);
  }

  Future<void> test_semanticsExcludeSemantics_withOwnAction() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(VoidCallback play) => Semantics(
  excludeSemantics: true,
  button: true,
  label: 'Play',
  onTap: play,
  child: IconButton(onPressed: play, icon: Icon(Icons.add)),
);
'''),
    );
  }

  Future<void> test_excludeSemantics_replacedByOuterSemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(VoidCallback play) => Semantics(
  button: true,
  label: 'Play',
  onTap: play,
  child: ExcludeSemantics(
    child: IconButton(onPressed: play, icon: Icon(Icons.add)),
  ),
);
'''),
    );
  }

  Future<void> test_semantics_notExcluding() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(
  label: 'Save',
  child: TextButton(onPressed: () {}, child: Text('Save')),
);
'''),
    );
  }

  Future<void> test_fix_removeExcludeSemantics() async {
    var code = src(r'''
Widget f() => ExcludeSemantics(
  child: IconButton(
    tooltip: 'Close',
    onPressed: () {},
    icon: Icon(Icons.close),
  ),
);
''');
    await assertLints(code, [At('ExcludeSemantics')]);
    expect(
      await applyFix(RemoveExcludeSemantics.new),
      src(r'''
Widget f() => IconButton(
  tooltip: 'Close',
  onPressed: () {},
  icon: Icon(Icons.close),
);
'''),
    );
  }

  Future<void> test_fix_removeExcludeSemanticsArgument() async {
    var code = src(r'''
Widget f() => Semantics(
  label: 'Save',
  excludeSemantics: true,
  child: TextButton(onPressed: () {}, child: Text('Save')),
);
''');
    await assertLints(code, [At('Semantics')]);
    expect(
      await applyFix(RemoveExcludeSemanticsArgument.new),
      src(r'''
Widget f() => Semantics(
  label: 'Save',
  child: TextButton(onPressed: () {}, child: Text('Save')),
);
'''),
    );
  }
}
