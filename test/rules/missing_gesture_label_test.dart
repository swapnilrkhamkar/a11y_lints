import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/missing_gesture_label.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MissingGestureLabelTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class MissingGestureLabelTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => MissingGestureLabel();

  Future<void> test_gestureDetector_icon() async {
    var code = src(r'''
Widget f() => GestureDetector(onTap: () {}, child: Icon(Icons.close));
''');
    await assertLints(code, [At('GestureDetector', message: 'unlabeled Icon')]);
  }

  Future<void> test_gestureDetector_iconThroughPadding() async {
    var code = src(r'''
Widget f() => GestureDetector(
  onLongPress: () {},
  child: Padding(padding: EdgeInsets.zero, child: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('GestureDetector')]);
  }

  Future<void> test_inkWell_image() async {
    var code = src(r'''
Widget f() => InkWell(onTap: () {}, child: Image.asset('close.png'));
''');
    await assertLints(code, [At('InkWell', message: 'unlabeled Image')]);
  }

  Future<void> test_inkResponse_decorativeImage() async {
    var code = src(r'''
Widget f() => InkResponse(
  onTap: () {},
  child: Image.asset('close.png', excludeFromSemantics: true),
);
''');
    await assertLints(code, [At('InkResponse')]);
  }

  Future<void> test_noActivationHandler() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(onPanUpdate: (_) {}, child: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_nullHandler() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(onTap: null, child: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_labeledIcon() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(
  onTap: () {},
  child: Icon(Icons.close, semanticLabel: 'Close'),
);
'''),
    );
  }

  Future<void> test_textChild() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => InkWell(onTap: () {}, child: Text('Close'));
'''),
    );
  }

  Future<void> test_iconAndText() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => InkWell(
  onTap: () {},
  child: Row(children: [Icon(Icons.close), Text('Close')]),
);
'''),
    );
  }

  Future<void> test_labeledBySemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(
  label: 'Close',
  button: true,
  child: GestureDetector(onTap: () {}, child: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_noContent_emptyContainer() async {
    var code = src(r'''
Widget f() => GestureDetector(
  onTap: () {},
  child: Container(width: 48, height: 48, color: Colors.black),
);
''');
    await assertLints(code, [
      At(
        'GestureDetector',
        message: 'The GestureDetector has no content that screen readers',
        correction: "'excludeFromSemantics: true'",
      ),
    ]);
  }

  Future<void> test_noContent_progressSegment() async {
    // A tappable segment of a step indicator: decoration and nothing else.
    var code = src(r'''
Widget f(void Function()? onStep) => InkWell(
  onTap: onStep == null ? null : () => onStep(),
  child: Padding(
    padding: EdgeInsets.zero,
    child: Container(height: 4),
  ),
);
''');
    await assertLints(code, [At('InkWell', message: 'has no content')]);
  }

  Future<void> test_noContent_noChild() async {
    var code = src(r'''
Widget f() => GestureDetector(onTap: () {});
''');
    await assertLints(code, [At('GestureDetector', message: 'has no content')]);
  }

  Future<void> test_noContent_excludedFromSemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(
  onTap: () {},
  excludeFromSemantics: true,
  child: SizedBox(width: 48, height: 48),
);
'''),
    );
  }

  Future<void> test_noContent_exclusionDecidedAtRunTime() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool hidden) => InkWell(
  onTap: () {},
  excludeFromSemantics: hidden,
  child: SizedBox(width: 48, height: 48),
);
'''),
    );
  }

  Future<void> test_noContent_labeledBySemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(
  label: 'Step 2',
  button: true,
  child: InkWell(onTap: () {}, child: Container(height: 4)),
);
'''),
    );
  }

  Future<void> test_noContent_noActivationHandler() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(onPanUpdate: (_) {}, child: Container(height: 4));
'''),
    );
  }

  Future<void> test_customWidgetContent() async {
    await assertNoDiagnostics(
      src(r'''
class Swatch extends Widget {
  const Swatch({super.key});
}

Widget f() => InkWell(onTap: () {}, child: const Swatch());
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_notOfferedWithoutContent() async {
    var code = src(r'''
Widget f() => GestureDetector(onTap: () {}, child: SizedBox(width: 48));
''');
    await assertLints(code, [At('GestureDetector')]);
    expect(await applyFix(AddSemanticLabel.new), isNull);
  }

  Future<void> test_fix_addSemanticLabel() async {
    var code = src(r'''
Widget f() => GestureDetector(onTap: () {}, child: Icon(Icons.close));
''');
    await assertLints(code, [At('GestureDetector')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => GestureDetector(onTap: () {}, child: Icon(Icons.close, semanticLabel: 'Describe the action'));
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_replacesExclusion() async {
    var code = src(r'''
Widget f() => InkResponse(
  onTap: () {},
  child: Image.asset('close.png', excludeFromSemantics: true),
);
''');
    await assertLints(code, [At('InkResponse')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => InkResponse(
  onTap: () {},
  child: Image.asset('close.png', semanticLabel: 'Describe the action'),
);
'''),
    );
  }
}
