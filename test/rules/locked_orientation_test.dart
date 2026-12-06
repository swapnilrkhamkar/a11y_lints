import 'package:a11y_lints/src/rules/locked_orientation.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LockedOrientationTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class LockedOrientationTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => LockedOrientation();

  Future<void> test_portraitOnly() async {
    var code = src(r'''
void f() {
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
}
''');
    await assertLints(code, [
      At('[DeviceOrientation.portraitUp]', message: 'portrait'),
    ]);
  }

  Future<void> test_landscapeOnly_dotShorthand() async {
    var code = src(r'''
void f() {
  SystemChrome.setPreferredOrientations([.landscapeLeft, .landscapeRight]);
}
''');
    await assertLints(code, [
      At('[.landscapeLeft, .landscapeRight]', message: 'landscape'),
    ]);
  }

  Future<void> test_constList() async {
    var code = src(r'''
Future<void> f() => SystemChrome.setPreferredOrientations(
  const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown],
);
''');
    await assertLints(code, [
      At(
        'const [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]',
        message: 'portrait',
      ),
    ]);
  }

  Future<void> test_bothOrientations() async {
    await assertNoDiagnostics(
      src(r'''
void f() {
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
  ]);
}
'''),
    );
  }

  Future<void> test_emptyList() async {
    await assertNoDiagnostics(
      src(r'''
void f() {
  SystemChrome.setPreferredOrientations([]);
}
'''),
    );
  }

  Future<void> test_allValues() async {
    await assertNoDiagnostics(
      src(r'''
void f() {
  SystemChrome.setPreferredOrientations(DeviceOrientation.values);
}
'''),
    );
  }

  Future<void> test_variableElement() async {
    await assertNoDiagnostics(
      src(r'''
void f(DeviceOrientation orientation) {
  SystemChrome.setPreferredOrientations([orientation]);
}
'''),
    );
  }

  Future<void> test_otherClass() async {
    await assertNoDiagnostics(r'''
class Chrome {
  static void setPreferredOrientations(List<String> values) {}
}

void f() {
  Chrome.setPreferredOrientations(['portraitUp']);
}
''');
  }
}
