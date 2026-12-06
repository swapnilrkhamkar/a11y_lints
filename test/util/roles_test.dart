import 'package:a11y_lints/src/rules/rule_base.dart';
import 'package:a11y_lints/src/util/roles.dart';
import 'package:test/test.dart';

void main() {
  group('redundantRoleWord', () {
    test('finds a trailing button role', () {
      expect(redundantRoleWord('Close button', Role.button), 'button');
      expect(redundantRoleWord('Save btn', Role.button), 'btn');
      expect(redundantRoleWord('  Close   BUTTON ', Role.button), 'button');
    });

    test('ignores button in the middle of a label', () {
      expect(redundantRoleWord('Radio button settings', Role.button), isNull);
      expect(redundantRoleWord('Close', Role.button), isNull);
    });

    test('finds a trailing link role', () {
      expect(redundantRoleWord('Privacy policy link', Role.link), 'link');
      expect(redundantRoleWord('Privacy policy', Role.link), isNull);
    });

    test('finds "image of" and bare image nouns', () {
      expect(redundantRoleWord('Image of a dog', Role.image), 'image');
      expect(redundantRoleWord('photo of the team', Role.image), 'photo');
      expect(redundantRoleWord('Picture', Role.image), 'picture');
    });

    test('keeps image nouns that describe the content', () {
      expect(redundantRoleWord('Profile picture', Role.image), isNull);
      expect(redundantRoleWord('Image gallery', Role.image), isNull);
    });

    test('ignores blank labels', () {
      expect(redundantRoleWord('   ', Role.button), isNull);
      expect(redundantRoleWord('', Role.image), isNull);
    });
  });

  group('removeRoleWord', () {
    test('removes a trailing role', () {
      expect(removeRoleWord('Close button', Role.button), 'Close');
      expect(removeRoleWord('Docs link', Role.link), 'Docs');
    });

    test('removes a leading "image of" and keeps sentence case', () {
      expect(removeRoleWord('Image of a dog', Role.image), 'A dog');
      expect(removeRoleWord('image of a dog', Role.image), 'a dog');
    });

    test('keeps escapes in the source text', () {
      expect(
        removeRoleWord(r"Don\'t save button", Role.button),
        r"Don\'t save",
      );
    });

    test('returns null when only the role would remain', () {
      expect(removeRoleWord('Button', Role.button), isNull);
      expect(removeRoleWord('Picture', Role.image), isNull);
    });
  });

  group('formatNumber', () {
    test('drops a zero fraction', () {
      expect(formatNumber(48), '48');
      expect(formatNumber(40.5), '40.5');
      expect(formatNumber(double.infinity), 'Infinity');
    });
  });
}
