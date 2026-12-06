/// Recognizing Flutter widget constructor calls in a resolved syntax tree.
library;

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

/// The package that declares Flutter's widgets.
const String flutterPackage = 'flutter';

/// The package that declares `SvgPicture`.
const String svgPackage = 'flutter_svg';

/// Returns the name of the package that declares [element], such as `flutter`
/// for an element of `package:flutter/src/material/icon_button.dart`, or
/// `null` for elements outside of packages, such as those of `dart:` libraries.
String? declaringPackage(Element? element) {
  var uri = element?.library?.uri;
  if (uri == null || !uri.isScheme('package')) {
    return null;
  }
  var segments = uri.pathSegments;
  return segments.isEmpty ? null : segments.first;
}

/// Whether [type] is the class named [className] declared in [package].
bool isClassType(
  DartType? type,
  String className, {
  String package = flutterPackage,
}) {
  if (type is! InterfaceType) {
    return false;
  }
  var element = type.element;
  return element.name == className && declaringPackage(element) == package;
}

/// A resolved constructor call, such as `IconButton(...)`,
/// `const Image.asset(...)` or the dot shorthand `.new(...)`.
///
/// Classes are identified by name and declaring package, never by name alone,
/// so that an app's own class named `Image` is not mistaken for Flutter's.
/// Unresolved code yields no call, so rules stay silent on broken code instead
/// of guessing.
final class WidgetCall {
  WidgetCall._({
    required this.node,
    required this.className,
    required this.constructorName,
    required this.package,
    required this.argumentList,
    required this.nameOffset,
    required this.nameLength,
  });

  /// The constructor call expression.
  final Expression node;

  /// The name of the constructed class, such as `Image`.
  final String className;

  /// The name of the constructor, such as `asset`, or `null` for the unnamed
  /// constructor.
  final String? constructorName;

  /// The package that declares the class, such as `flutter`.
  final String package;

  /// The arguments of the call.
  final ArgumentList argumentList;

  /// The offset of the constructor name, which is the range to highlight.
  final int nameOffset;

  /// The length of the constructor name, which is the range to highlight.
  final int nameLength;

  /// Returns the call that [node] represents, or `null` if [node] is not a
  /// resolved constructor call of a class declared in a package.
  ///
  /// When [classNames] is given, also returns `null` unless the class name is
  /// one of them; this cheap check runs before any other work.
  static WidgetCall? of(AstNode? node, [Set<String>? classNames]) {
    if (node is InstanceCreationExpression) {
      var element = _classElement(node.staticType, classNames);
      if (element == null) {
        return null;
      }
      var package = declaringPackage(element);
      if (package == null) {
        return null;
      }
      var constructorName = node.constructorName;
      return WidgetCall._(
        node: node,
        className: element.name!,
        constructorName: constructorName.name?.name,
        package: package,
        argumentList: node.argumentList,
        nameOffset: constructorName.offset,
        nameLength: constructorName.length,
      );
    }
    if (node is DotShorthandConstructorInvocation) {
      var element = _classElement(node.staticType, classNames);
      if (element == null) {
        return null;
      }
      var package = declaringPackage(element);
      if (package == null) {
        return null;
      }
      var name = node.constructorName.name;
      return WidgetCall._(
        node: node,
        className: element.name!,
        constructorName: name == 'new' ? null : name,
        package: package,
        argumentList: node.argumentList,
        nameOffset: node.period.offset,
        nameLength: node.constructorName.end - node.period.offset,
      );
    }
    return null;
  }

  static InterfaceElement? _classElement(DartType? type, Set<String>? names) {
    if (type is! InterfaceType) {
      return null;
    }
    var element = type.element;
    var name = element.name;
    if (name == null || (names != null && !names.contains(name))) {
      return null;
    }
    return element;
  }

  /// Whether the class is declared by Flutter.
  bool get isFlutter => package == flutterPackage;

  /// Whether this constructs the Flutter class named [name].
  bool isFlutterClass(String name) => isFlutter && className == name;

  /// Whether this constructs a Flutter class named in [names].
  bool isFlutterClassIn(Set<String> names) =>
      isFlutter && names.contains(className);

  /// The name to show in messages, such as `Image.asset`.
  String get displayName =>
      constructorName == null ? className : '$className.$constructorName';

  /// The named argument called [name], if passed.
  NamedArgument? namedArgument(String name) {
    for (var argument in argumentList.arguments) {
      if (argument is NamedArgument && argument.name.lexeme == name) {
        return argument;
      }
    }
    return null;
  }

  /// The value of the named argument called [name], if passed.
  Expression? argument(String name) => namedArgument(name)?.argumentExpression;

  /// Whether the named argument called [name] is passed.
  bool hasArgument(String name) => namedArgument(name) != null;
}
