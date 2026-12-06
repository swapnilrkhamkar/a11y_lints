/// Minimal stand-ins for the Flutter and flutter_svg APIs that the rules
/// inspect.
///
/// The rules identify classes by name and declaring package, so these stubs
/// live in packages named `flutter` and `flutter_svg`. Signatures mirror the
/// real ones for every parameter the rules or tests use; bodies are omitted.
library;

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';

/// Adds the `flutter` and `flutter_svg` stub packages to [test].
///
/// Must be called in `setUp`, before `super.setUp()`.
void addFlutterStubs(AnalysisRuleTest test) {
  var flutter = test.newPackage('flutter');
  flutter.addFile('lib/src/stubs.dart', _flutterStubs);
  for (var name in const [
    'cupertino',
    'material',
    'painting',
    'services',
    'widgets',
  ]) {
    flutter.addFile('lib/$name.dart', "export 'src/stubs.dart';\n");
  }
  test.newPackage('flutter_svg').addFile('lib/svg.dart', _svgStubs);
}

const String _svgStubs = r'''
import 'package:flutter/widgets.dart';

class SvgPicture extends Widget {
  const SvgPicture.asset(
    String assetName, {
    super.key,
    double? width,
    double? height,
    String? semanticsLabel,
    bool excludeFromSemantics = false,
  });

  const SvgPicture.network(
    String url, {
    super.key,
    double? width,
    double? height,
    String? semanticsLabel,
    bool excludeFromSemantics = false,
  });
}
''';

const String _flutterStubs = r'''
// Foundation, painting and services.

typedef VoidCallback = void Function();

abstract class Key {
  const Key();
}

abstract class BuildContext {}

class Color {
  const Color(int value);
}

class Colors {
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);
}

class IconData {
  const IconData(int codePoint);
}

class Icons {
  static const IconData add = IconData(1);
  static const IconData close = IconData(2);
  static const IconData menu = IconData(3);
}

abstract class ImageProvider {
  const ImageProvider();
}

class AssetImage extends ImageProvider {
  const AssetImage(String assetName);
}

class EdgeInsets {
  const EdgeInsets.all(double value);
  static const EdgeInsets zero = EdgeInsets.all(0);
}

class BoxConstraints {
  const BoxConstraints({
    double minWidth = 0.0,
    double maxWidth = double.infinity,
    double minHeight = 0.0,
    double maxHeight = double.infinity,
  });

  const BoxConstraints.tightFor({double? width, double? height});
}

abstract class TextScaler {
  const TextScaler();

  const factory TextScaler.linear(double textScaleFactor) = _LinearTextScaler;

  static const TextScaler noScaling = _LinearTextScaler(1.0);

  TextScaler clamp({
    double minScaleFactor = 0,
    double maxScaleFactor = double.infinity,
  }) => this;
}

class _LinearTextScaler extends TextScaler {
  const _LinearTextScaler(this.textScaleFactor);

  final double textScaleFactor;
}

enum DeviceOrientation { portraitUp, landscapeLeft, portraitDown, landscapeRight }

abstract final class SystemChrome {
  static Future<void> setPreferredOrientations(
    List<DeviceOrientation> orientations,
  ) async {}
}

// Widgets.

abstract class Widget {
  const Widget({Key? key});
}

abstract class StatelessWidget extends Widget {
  const StatelessWidget({super.key});

  Widget build(BuildContext context);
}

class Text extends Widget {
  const Text(String data, {super.key, TextScaler? textScaler});
}

class RichText extends Widget {
  const RichText({super.key, required Object text});
}

class Icon extends Widget {
  const Icon(
    IconData? icon, {
    super.key,
    double? size,
    Color? color,
    String? semanticLabel,
  });
}

class ImageIcon extends Widget {
  const ImageIcon(ImageProvider? image, {super.key, String? semanticLabel});
}

class Image extends Widget {
  const Image({
    super.key,
    required ImageProvider image,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? width,
    double? height,
  });

  const Image.asset(
    String name, {
    super.key,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? width,
    double? height,
  });

  const Image.network(
    String src, {
    super.key,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? width,
    double? height,
  });
}

class FadeInImage extends Widget {
  const FadeInImage({
    super.key,
    required ImageProvider placeholder,
    required ImageProvider image,
    String? imageSemanticLabel,
    bool excludeFromSemantics = false,
  });
}

class Padding extends Widget {
  const Padding({super.key, required EdgeInsets padding, Widget? child});
}

class Center extends Widget {
  const Center({super.key, Widget? child});
}

class SizedBox extends Widget {
  const SizedBox({super.key, double? width, double? height, Widget? child});

  const SizedBox.square({super.key, double? dimension, Widget? child});

  const SizedBox.shrink({super.key, Widget? child});
}

class Container extends Widget {
  const Container({
    super.key,
    double? width,
    double? height,
    BoxConstraints? constraints,
    Color? color,
    Widget? child,
  });
}

class ConstrainedBox extends Widget {
  const ConstrainedBox({
    super.key,
    required BoxConstraints constraints,
    Widget? child,
  });
}

class Row extends Widget {
  const Row({super.key, List<Widget> children = const []});
}

class Column extends Widget {
  const Column({super.key, List<Widget> children = const []});
}

class Semantics extends Widget {
  const Semantics({
    super.key,
    Widget? child,
    bool container = false,
    bool excludeSemantics = false,
    bool? button,
    bool? link,
    bool? image,
    String? label,
    String? tooltip,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  });
}

class ExcludeSemantics extends Widget {
  const ExcludeSemantics({super.key, bool excluding = true, Widget? child});
}

class MergeSemantics extends Widget {
  const MergeSemantics({super.key, Widget? child});
}

class GestureDetector extends Widget {
  const GestureDetector({
    super.key,
    Widget? child,
    VoidCallback? onTap,
    VoidCallback? onDoubleTap,
    VoidCallback? onLongPress,
    Object? onPanUpdate,
    bool excludeFromSemantics = false,
  });
}

class MediaQueryData {
  const MediaQueryData({TextScaler textScaler = TextScaler.noScaling});

  MediaQueryData copyWith({TextScaler? textScaler}) => this;
}

class MediaQuery extends Widget {
  const MediaQuery({super.key, required MediaQueryData data, Widget? child});

  static MediaQueryData of(BuildContext context) => const MediaQueryData();

  static TextScaler textScalerOf(BuildContext context) => TextScaler.noScaling;

  static Widget withNoTextScaling({Key? key, required Widget child}) => child;

  static Widget withClampedTextScaling({
    Key? key,
    double minScaleFactor = 0.0,
    double maxScaleFactor = double.infinity,
    required Widget child,
  }) => child;
}

// Material.

enum MaterialTapTargetSize { padded, shrinkWrap }

class ThemeData {
  const ThemeData({MaterialTapTargetSize? materialTapTargetSize});
}

class ButtonStyle {
  const ButtonStyle({MaterialTapTargetSize? tapTargetSize});
}

class Tooltip extends Widget {
  const Tooltip({super.key, String? message, Object? richMessage, Widget? child});
}

class InkWell extends Widget {
  const InkWell({
    super.key,
    Widget? child,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
    bool excludeFromSemantics = false,
  });
}

class InkResponse extends Widget {
  const InkResponse({super.key, Widget? child, VoidCallback? onTap});
}

class IconButton extends Widget {
  const IconButton({
    super.key,
    required VoidCallback? onPressed,
    required Widget icon,
    String? tooltip,
    BoxConstraints? constraints,
    ButtonStyle? style,
  });

  const IconButton.filled({
    super.key,
    required VoidCallback? onPressed,
    required Widget icon,
    String? tooltip,
  });
}

class FloatingActionButton extends Widget {
  const FloatingActionButton({
    super.key,
    required VoidCallback? onPressed,
    String? tooltip,
    Widget? child,
    MaterialTapTargetSize? materialTapTargetSize,
  });

  const FloatingActionButton.small({
    super.key,
    required VoidCallback? onPressed,
    String? tooltip,
    Widget? child,
  });

  const FloatingActionButton.extended({
    super.key,
    required VoidCallback? onPressed,
    String? tooltip,
    Widget? icon,
    required Widget label,
  });
}

class TextButton extends Widget {
  const TextButton({
    super.key,
    required VoidCallback? onPressed,
    ButtonStyle? style,
    required Widget? child,
  });

  const TextButton.icon({
    super.key,
    required VoidCallback? onPressed,
    Widget? icon,
    required Widget label,
  });

  static ButtonStyle styleFrom({MaterialTapTargetSize? tapTargetSize}) =>
      ButtonStyle(tapTargetSize: tapTargetSize);
}

class ElevatedButton extends Widget {
  const ElevatedButton({
    super.key,
    required VoidCallback? onPressed,
    required Widget? child,
  });
}

class FilledButton extends Widget {
  const FilledButton({
    super.key,
    required VoidCallback? onPressed,
    required Widget? child,
  });

  const FilledButton.tonal({
    super.key,
    required VoidCallback? onPressed,
    required Widget? child,
  });

  const FilledButton.icon({
    super.key,
    required VoidCallback? onPressed,
    Widget? icon,
    required Widget label,
  });
}

class Checkbox extends Widget {
  const Checkbox({
    super.key,
    required bool? value,
    required Object? onChanged,
    MaterialTapTargetSize? materialTapTargetSize,
    String? semanticLabel,
  });

  const Checkbox.adaptive({
    super.key,
    required bool? value,
    required Object? onChanged,
    String? semanticLabel,
  });
}

class Radio<T> extends Widget {
  const Radio({super.key, required T value, Object? onChanged});

  const Radio.adaptive({super.key, required T value, Object? onChanged});
}

class Switch extends Widget {
  const Switch({super.key, required bool value, required Object? onChanged});

  const Switch.adaptive({
    super.key,
    required bool value,
    required Object? onChanged,
  });
}

class CheckboxListTile extends Widget {
  const CheckboxListTile({
    super.key,
    required bool? value,
    required Object? onChanged,
    Widget? title,
    MaterialTapTargetSize? materialTapTargetSize,
  });

  const CheckboxListTile.adaptive({
    super.key,
    required bool? value,
    required Object? onChanged,
    Widget? title,
    MaterialTapTargetSize? materialTapTargetSize,
  });
}

class RadioListTile<T> extends Widget {
  const RadioListTile({
    super.key,
    required T value,
    Widget? title,
    MaterialTapTargetSize? materialTapTargetSize,
  });
}

class SwitchListTile extends Widget {
  const SwitchListTile({
    super.key,
    required bool value,
    required Object? onChanged,
    Widget? title,
    MaterialTapTargetSize? materialTapTargetSize,
  });
}

class InputDecoration {
  const InputDecoration({
    Widget? icon,
    Widget? label,
    String? labelText,
    String? hintText,
    Widget? hint,
  });

  const InputDecoration.collapsed({required String? hintText});
}

class TextField extends Widget {
  const TextField({
    super.key,
    InputDecoration? decoration = const InputDecoration(),
  });
}

class ListTile extends Widget {
  const ListTile({
    super.key,
    Widget? leading,
    Widget? title,
    Widget? trailing,
    VoidCallback? onTap,
  });
}

class AppBar extends Widget {
  const AppBar({super.key, Widget? title, List<Widget>? actions});
}

// Cupertino.

class CupertinoCheckbox extends Widget {
  const CupertinoCheckbox({
    super.key,
    required bool? value,
    required Object? onChanged,
    String? semanticLabel,
  });
}

class CupertinoRadio<T> extends Widget {
  const CupertinoRadio({super.key, required T value, Object? onChanged});
}

class CupertinoSwitch extends Widget {
  const CupertinoSwitch({
    super.key,
    required bool value,
    required Object? onChanged,
  });
}

class CupertinoButton extends Widget {
  const CupertinoButton({
    super.key,
    required VoidCallback? onPressed,
    required Widget child,
  });
}
''';
