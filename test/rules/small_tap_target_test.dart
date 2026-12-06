import 'package:a11y_lints/src/fixes/sizing_fixes.dart';
import 'package:a11y_lints/src/rules/small_tap_target.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SmallTapTargetTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class SmallTapTargetTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => SmallTapTarget();

  Future<void> test_sizedBox_iconButton() async {
    var code = src(r'''
Widget f() => SizedBox(
  width: 32,
  height: 32,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('SizedBox', message: '32×32')]);
  }

  Future<void> test_sizedBox_largeEnough() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => SizedBox(
  width: 48,
  height: 48,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_sizedBox_heightOnly() async {
    var code = src(r'''
Widget f() => SizedBox(
  height: 40,
  child: TextButton(onPressed: () {}, child: Text('OK')),
);
''');
    await assertLints(code, [At('SizedBox', message: 'a height of 40')]);
  }

  Future<void> test_sizedBox_infiniteWidth() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => SizedBox(
  width: double.infinity,
  height: 56,
  child: ElevatedButton(onPressed: () {}, child: Text('Continue')),
);
'''),
    );
  }

  Future<void> test_sizedBox_notInteractive() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => SizedBox(width: 24, height: 24, child: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_sizedBox_constantSize() async {
    var code = src(r'''
const double iconSize = 32;

Widget f() => SizedBox(
  width: iconSize,
  height: iconSize,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('SizedBox')]);
  }

  Future<void> test_sizedBox_square() async {
    var code = src(r'''
Widget f() => SizedBox.square(
  dimension: 24,
  child: Checkbox(value: true, onChanged: null),
);
''');
    await assertLints(code, [At('SizedBox.square', message: '24×24')]);
  }

  Future<void> test_container_throughCenter() async {
    var code = src(r'''
Widget f() => Container(
  width: 40,
  height: 40,
  child: Center(
    child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
  ),
);
''');
    await assertLints(code, [At('Container')]);
  }

  Future<void> test_constrainedBox_maxHeight() async {
    var code = src(r'''
Widget f() => ConstrainedBox(
  constraints: BoxConstraints(maxHeight: 36),
  child: Switch(value: true, onChanged: null),
);
''');
    await assertLints(code, [At('ConstrainedBox', message: 'a height of 36')]);
  }

  Future<void> test_tappableGestureDetector() async {
    var code = src(r'''
Widget f() => SizedBox(
  width: 20,
  height: 20,
  child: GestureDetector(onTap: () {}, child: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('SizedBox')]);
  }

  Future<void> test_cupertino_minimumIs44() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => SizedBox(
  width: 44,
  height: 44,
  child: CupertinoButton(onPressed: () {}, child: Icon(Icons.add)),
);
'''),
    );
  }

  Future<void> test_cupertino_below44() async {
    var code = src(r'''
Widget f() => SizedBox(
  width: 40,
  height: 40,
  child: CupertinoButton(onPressed: () {}, child: Icon(Icons.add)),
);
''');
    await assertLints(code, [At('SizedBox', message: '44×44')]);
  }

  Future<void> test_fix_increase() async {
    var code = src(r'''
Widget f() => SizedBox(
  width: 32,
  height: 32.0,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('SizedBox')]);
    expect(
      await applyFix(IncreaseTapTarget.new),
      src(r'''
Widget f() => SizedBox(
  width: 48,
  height: 48.0,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
'''),
    );
  }

  Future<void> test_fix_increase_onlyTooSmallSide() async {
    var code = src(r'''
Widget f() => SizedBox(
  width: 120,
  height: 36,
  child: TextButton(onPressed: () {}, child: Text('OK')),
);
''');
    await assertLints(code, [At('SizedBox')]);
    expect(
      await applyFix(IncreaseTapTarget.new),
      src(r'''
Widget f() => SizedBox(
  width: 120,
  height: 48,
  child: TextButton(onPressed: () {}, child: Text('OK')),
);
'''),
    );
  }

  Future<void> test_fix_increase_notOfferedForConstants() async {
    var code = src(r'''
const double iconSize = 32;

Widget f() => SizedBox(
  width: iconSize,
  height: iconSize,
  child: IconButton(onPressed: () {}, icon: Icon(Icons.close)),
);
''');
    await assertLints(code, [At('SizedBox')]);
    expect(await applyFix(IncreaseTapTarget.new), isNull);
  }
}
