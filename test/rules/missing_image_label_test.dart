import 'package:a11y_lints/src/fixes/label_fixes.dart';
import 'package:a11y_lints/src/rules/missing_image_label.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../support/rule_test_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(MissingImageLabelTest);
  });
}

String src(String body) => '$flutterImport$body';

@reflectiveTest
class MissingImageLabelTest extends A11yRuleTest {
  @override
  AbstractAnalysisRule createRule() => MissingImageLabel();

  Future<void> test_asset_unlabeled() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png');
''');
    await assertLints(code, [At('Image.asset', message: 'semanticLabel')]);
  }

  Future<void> test_asset_labeled() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: 'Acme logo');
'''),
    );
  }

  Future<void> test_asset_blankLabel() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: '');
''');
    await assertLints(code, [At('Image.asset')]);
  }

  Future<void> test_asset_constantBlankLabel() async {
    var code = src(r'''
const String noLabel = '';

Widget f() => Image.asset('logo.png', semanticLabel: noLabel);
''');
    await assertLints(code, [At('Image.asset')]);
  }

  Future<void> test_asset_decorative() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: true);
'''),
    );
  }

  Future<void> test_asset_notExcluded() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: false);
''');
    await assertLints(code, [At('Image.asset')]);
  }

  Future<void> test_asset_excludedAtRunTime() async {
    await assertNoDiagnostics(
      src(r'''
Widget f(bool decorative) =>
    Image.asset('logo.png', excludeFromSemantics: decorative);
'''),
    );
  }

  Future<void> test_unnamedConstructor() async {
    var code = src(r'''
Widget f() => Image(image: AssetImage('logo.png'));
''');
    await assertLints(code, [At('Image')]);
  }

  Future<void> test_fadeInImage() async {
    var code = src(r'''
Widget f() => FadeInImage(
  placeholder: AssetImage('placeholder.png'),
  image: AssetImage('photo.png'),
);
''');
    await assertLints(code, [At('FadeInImage', message: 'imageSemanticLabel')]);
  }

  Future<void> test_fadeInImage_labeled() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => FadeInImage(
  placeholder: AssetImage('placeholder.png'),
  image: AssetImage('photo.png'),
  imageSemanticLabel: 'Team photo',
);
'''),
    );
  }

  Future<void> test_svgPicture() async {
    var code = '''
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

Widget f() => SvgPicture.asset('logo.svg');
''';
    await assertLints(code, [
      At('SvgPicture.asset', message: 'semanticsLabel'),
    ]);
  }

  Future<void> test_svgPicture_labeled() async {
    await assertNoDiagnostics('''
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

Widget f() => SvgPicture.asset('logo.svg', semanticsLabel: 'Acme logo');
''');
  }

  Future<void> test_insideExcludeSemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => ExcludeSemantics(child: Image.asset('logo.png'));
'''),
    );
  }

  Future<void> test_labeledBySemantics() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => Semantics(
  label: 'Acme logo',
  image: true,
  child: Center(child: Image.asset('logo.png')),
);
'''),
    );
  }

  Future<void> test_iconOfButton_leftToButtonRule() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => IconButton(onPressed: () {}, icon: Image.asset('close.png'));
'''),
    );
  }

  Future<void> test_childOfGesture_leftToGestureRule() async {
    await assertNoDiagnostics(
      src(r'''
Widget f() => GestureDetector(onTap: () {}, child: Image.asset('close.png'));
'''),
    );
  }

  Future<void> test_listTileLeading() async {
    var code = src(r'''
Widget f() => ListTile(leading: Image.asset('avatar.png'), title: Text('Ada'));
''');
    await assertLints(code, [At('Image.asset')]);
  }

  Future<void> test_fix_addSemanticLabel() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', width: 20);
''');
    await assertLints(code, [At('Image.asset')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: 'Describe the image', width: 20);
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_replacesBlank() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: '');
''');
    await assertLints(code, [At('Image.asset')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: 'Describe the image');
'''),
    );
  }

  Future<void> test_fix_addSemanticLabel_namedOnly() async {
    var code = src(r'''
Widget f() => Image(image: AssetImage('logo.png'));
''');
    await assertLints(code, [At('Image')]);
    expect(
      await applyFix(AddSemanticLabel.new),
      src(r'''
Widget f() => Image(semanticLabel: 'Describe the image', image: AssetImage('logo.png'));
'''),
    );
  }

  Future<void> test_fix_markDecorative() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png');
''');
    await assertLints(code, [At('Image.asset')]);
    expect(
      await applyFix(MarkImageDecorative.new),
      src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: true);
'''),
    );
  }

  Future<void> test_fix_markDecorative_flipsFalse() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: false);
''');
    await assertLints(code, [At('Image.asset')]);
    expect(
      await applyFix(MarkImageDecorative.new),
      src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: true);
'''),
    );
  }

  Future<void> test_fix_markDecorative_replacesBlankLabel() async {
    var code = src(r'''
Widget f() => Image.asset('logo.png', semanticLabel: '');
''');
    await assertLints(code, [At('Image.asset')]);
    expect(
      await applyFix(MarkImageDecorative.new),
      src(r'''
Widget f() => Image.asset('logo.png', excludeFromSemantics: true);
'''),
    );
  }
}
