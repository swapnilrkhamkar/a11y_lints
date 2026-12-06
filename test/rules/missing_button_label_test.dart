import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/missing_button_label.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MissingButtonLabelTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class MissingButtonLabelTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => MissingButtonLabel();

  Future<void> test_iconButton_noTooltip() async {
    var code = src(r'''
Widget f() => IconButton(onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton', message: 'IconButton')]);
  }

  Future<void> test_iconButton_tooltip() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() =>
    IconButton(tooltip: 'Close', onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_iconButton_tooltipFromVariable() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(String label) =>
    IconButton(tooltip: label, onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_iconButton_tooltipNull() async {
    var code = src(r'''
Widget f() =>
    IconButton(tooltip: null, onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton')]);
  }

  Future<void> test_iconButton_tooltipBlank() async {
    var code = src(r'''
Widget f() =>
    IconButton(tooltip: ' ', onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton')]);
  }

  Future<void> test_iconButton_labeledIcon() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => IconButton(
  onPressed: () {},
  icon: Icon(Icons.close, semanticLabel: 'Close'),
);
'''),
    );
  }

  Future<void> test_iconButton_textIcon() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => IconButton(onPressed: () {}, icon: Text('Close'));
'''),
    );
  }

  Future<void> test_iconButton_named() async {
    var code = src(r'''
Widget f() => IconButton.filled(onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [
      At('IconButton.filled', message: 'IconButton.filled'),
    ]);
  }

  Future<void> test_iconButton_dotShorthand() async {
    var code = src(r'''
IconButton f() => .new(onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('.new')]);
  }

  Future<void> test_iconButton_const() async {
    var code = src(r'''
Widget f() => const IconButton(onPressed: null, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton')]);
  }

  Future<void> test_iconButton_inAppBarActions() async {
    var code = src(r'''
Widget f() => AppBar(
  actions: [IconButton(onPressed: () {}, icon: Icon(Icons.menu))],
);
''');
    await assertLints(code, [At('IconButton')]);
  }

  Future<void> test_iconButton_labeledBySemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(
  label: 'Close',
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_iconButton_labeledByTooltipThroughPadding() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Tooltip(
  message: 'Close',
  child: Padding(
    padding: EdgeInsets.zero,
    child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
  ),
);
'''),
    );
  }

  Future<void> test_iconButton_mergedWithText() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => MergeSemantics(
  child: Row(
    children: [
      Text('Volume'),
      IconButton(onPressed: () {}, icon: Icon(Icons.add)),
    ],
  ),
);
'''),
    );
  }

  Future<void> test_iconButton_mergedWithoutText() async {
    var code = src(r'''
Widget f() => MergeSemantics(
  child: IconButton(onPressed: () {}, icon: Icon(Icons.add)),
);
''');
    await assertLints(code, [At('IconButton')]);
  }

  Future<void> test_iconButton_otherPackage() async {
    await assertNoDiagnostics(r'''
class IconButton {
  IconButton({Object? icon});
}

Object f() => IconButton(icon: 1);
''');
  }

  Future<void> test_iconButton_inTestDirectory() async {
    var path = '$testPackageTestPath/button_test.dart';
    newFile(
      path,
      src(r'''
Widget f() => IconButton(onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
    await assertNoDiagnosticsInFile(path);
  }

  Future<void> test_floatingActionButton_icon() async {
    var code = src(r'''
Widget f() => FloatingActionButton(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('FloatingActionButton')]);
  }

  Future<void> test_floatingActionButton_small() async {
    var code = src(r'''
Widget f() =>
    FloatingActionButton.small(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('FloatingActionButton.small')]);
  }

  Future<void> test_floatingActionButton_tooltip() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => FloatingActionButton(
  tooltip: 'Add',
  onPressed: () {},
  child: Icon(Icons.add),
);
'''),
    );
  }

  Future<void> test_floatingActionButton_extended() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => FloatingActionButton.extended(
  onPressed: () {},
  icon: Icon(Icons.add),
  label: Text('Add'),
);
'''),
    );
  }

  Future<void> test_floatingActionButton_textChild() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => FloatingActionButton(onPressed: () {}, child: Text('+'));
'''),
    );
  }

  Future<void> test_elevatedButton_iconChild() async {
    var code = src(r'''
Widget f() => ElevatedButton(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('ElevatedButton', message: 'ElevatedButton')]);
  }

  Future<void> test_elevatedButton_textChild() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => ElevatedButton(onPressed: () {}, child: Text('Add'));
'''),
    );
  }

  Future<void> test_elevatedButton_customChild() async {
    await assertNoDiagnostics(
      src(r'''
class Label extends StatelessWidget {
  const Label();

  @override
  Widget build(BuildContext context) => Text('Add');
}

Widget f() => ElevatedButton(onPressed: () {}, child: Label());
'''),
    );
  }

  Future<void> test_filledButton_tonal() async {
    var code = src(r'''
Widget f() => FilledButton.tonal(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('FilledButton.tonal')]);
  }

  Future<void> test_filledButton_icon() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => FilledButton.icon(
  onPressed: () {},
  icon: Icon(Icons.add),
  label: Text('Add'),
);
'''),
    );
  }

  Future<void> test_cupertinoButton_iconChild() async {
    var code = src(r'''
Widget f() => CupertinoButton(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('CupertinoButton')]);
  }

  Future<void> test_fix_addTooltip() async {
    var code = src(r'''
Widget f() => IconButton(onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton')]);
    expect(
      await applyFix(AddTooltip.new),
      src(r'''
Widget f() => IconButton(tooltip: 'Describe the action', onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_fix_addTooltip_multiline() async {
    var code = src(r'''
Widget f() => IconButton(
  onPressed: () {},
  icon: Icon(Icons.close),
);
''');
    await assertLints(code, [At('IconButton')]);
    expect(
      await applyFix(AddTooltip.new),
      src(r'''
Widget f() => IconButton(
  tooltip: 'Describe the action',
  onPressed: () {},
  icon: Icon(Icons.close),
);
'''),
    );
  }

  Future<void> test_fix_addTooltip_replacesNull() async {
    var code = src(r'''
Widget f() =>
    IconButton(tooltip: null, onPressed: () {}, icon: Icon(Icons.close));
''');
    await assertLints(code, [At('IconButton')]);
    expect(
      await applyFix(AddTooltip.new),
      src(r'''
Widget f() =>
    IconButton(tooltip: 'Describe the action', onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_fix_addTooltip_notOfferedForTextButtons() async {
    var code = src(r'''
Widget f() => ElevatedButton(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('ElevatedButton')]);
    expect(await applyFix(AddTooltip.new), isNull);
  }

  Future<void> test_fix_addSemanticLabel_toIconChild() async {
    var code = src(r'''
Widget f() => ElevatedButton(onPressed: () {}, child: Icon(Icons.add));
''');
    await assertLints(code, [At('ElevatedButton')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => ElevatedButton(onPressed: () {}, child: Icon(Icons.add, semanticLabel: 'Describe the action'));
'''),
    );
  }
}
