import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/redundant_semantic_role.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RedundantSemanticRoleTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class RedundantSemanticRoleTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => RedundantSemanticRole();

  Future<void> test_tooltip_endsWithButton() async {
    var code = src(r'''
Widget f() => IconButton(
  tooltip: 'Close button',
  onPressed: () {},
  icon: Icon(Icons.close),
);
''');
    await assertLints(code, [At("'Close button'", message: "('button')")]);
  }

  Future<void> test_tooltip_plain() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() =>
    IconButton(tooltip: 'Close', onPressed: () {}, icon: Icon(Icons.close));
'''),
    );
  }

  Future<void> test_tooltip_buttonInTheMiddle() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => IconButton(
  tooltip: 'Radio button settings',
  onPressed: () {},
  icon: Icon(Icons.menu),
);
'''),
    );
  }

  Future<void> test_image_imageOf() async {
    var code = src(r'''
Widget f() => Image.asset('dog.png', semanticLabel: 'Image of a dog');
''');
    await assertLints(code, [At("'Image of a dog'")]);
  }

  Future<void> test_image_onlyTheRole() async {
    var code = src(r'''
Widget f() => Image.asset('dog.png', semanticLabel: 'Picture');
''');
    await assertLints(code, [At("'Picture'")]);
  }

  Future<void> test_image_contentNoun() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Image.asset('me.png', semanticLabel: 'Profile picture');
'''),
    );
  }

  Future<void> test_semanticsButton() async {
    var code = src(r'''
Widget f() => Semantics(button: true, label: 'Submit button', child: Text('Go'));
''');
    await assertLints(code, [At("'Submit button'")]);
  }

  Future<void> test_semanticsWithoutRole() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(label: 'Submit button', child: Text('Go'));
'''),
    );
  }

  Future<void> test_semanticsLink() async {
    var code = src(r'''
Widget f() =>
    Semantics(link: true, label: 'Privacy policy link', child: Text('Privacy'));
''');
    await assertLints(code, [At("'Privacy policy link'", message: "('link')")]);
  }

  Future<void> test_fix_removeTrailingRole() async {
    var code = src(r'''
Widget f() => IconButton(
  tooltip: 'Close button',
  onPressed: () {},
  icon: Icon(Icons.close),
);
''');
    await assertLints(code, [At("'Close button'")]);
    expect(
      await applyFix(RemoveRedundantRole.new),
      src(r'''
Widget f() => IconButton(
  tooltip: 'Close',
  onPressed: () {},
  icon: Icon(Icons.close),
);
'''),
    );
  }

  Future<void> test_fix_removeLeadingRole() async {
    var code = src(r'''
Widget f() => Image.asset('dog.png', semanticLabel: 'Image of a dog');
''');
    await assertLints(code, [At("'Image of a dog'")]);
    expect(
      await applyFix(RemoveRedundantRole.new),
      src(r'''
Widget f() => Image.asset('dog.png', semanticLabel: 'A dog');
'''),
    );
  }

  Future<void> test_fix_notOfferedWhenNothingRemains() async {
    var code = src(r'''
Widget f() => Image.asset('dog.png', semanticLabel: 'Picture');
''');
    await assertLints(code, [At("'Picture'")]);
    expect(await applyFix(RemoveRedundantRole.new), isNull);
  }
}
