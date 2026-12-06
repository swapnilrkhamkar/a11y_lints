/// Detecting labels that repeat the role a screen reader already announces,
/// such as "Close button" on a button.
library;

import 'package:a11y_lints/src/util/semantics.dart';
import 'package:a11y_lints/src/util/values.dart';
import 'package:a11y_lints/src/util/widgets.dart';

/// A semantic role that screen readers announce after a node's label.
enum Role {
  /// Announced as "button".
  button,

  /// Announced as "link".
  link,

  /// Announced as "image".
  image,
}

const Set<String> _imageNouns = {'graphic', 'image', 'img', 'photo', 'picture'};

final RegExp _whitespace = RegExp(r'\s+');

/// Returns the role whose label is passed as the argument [argumentName] of
/// [call], or `null` if that argument isn't a label of a node with a role.
Role? roleOfLabel(WidgetCall call, String argumentName) {
  if (call.isFlutterClassIn(const {'IconButton', 'FloatingActionButton'})) {
    return argumentName == 'tooltip' ? Role.button : null;
  }
  if (isImage(call)) {
    return argumentName == labelParameterOf(call) ? Role.image : null;
  }
  if (call.isFlutterClass('Semantics') && argumentName == 'label') {
    if (truthOf(call.argument('button'), ifAbsent: false) == Truth.yes) {
      return Role.button;
    }
    if (truthOf(call.argument('link'), ifAbsent: false) == Truth.yes) {
      return Role.link;
    }
    if (truthOf(call.argument('image'), ifAbsent: false) == Truth.yes) {
      return Role.image;
    }
  }
  return null;
}

/// Returns the word of [label] that repeats [role], or `null`.
///
/// Only flags patterns that are redundant whatever the content: a trailing
/// "button" or "link", a leading "image of", or a label that is nothing but
/// the role. "Profile picture" names the content, so it isn't flagged.
String? redundantRoleWord(String label, Role role) {
  var words = label.trim().toLowerCase().split(_whitespace);
  if (words.first.isEmpty) {
    return null;
  }
  var first = words.first;
  var last = words.last;
  return switch (role) {
    Role.button => last == 'button' || last == 'btn' ? last : null,
    Role.link => last == 'link' ? last : null,
    Role.image =>
      _imageNouns.contains(first) && (words.length == 1 || words[1] == 'of')
          ? first
          : null,
  };
}

/// Removes the redundant role from [source], the source text between the
/// quotes of a string literal, or returns `null` if no meaningful label would
/// remain.
String? removeRoleWord(String source, Role role) {
  var pattern = switch (role) {
    Role.button => RegExp(r'\s+(button|btn)\s*$', caseSensitive: false),
    Role.link => RegExp(r'\s+link\s*$', caseSensitive: false),
    Role.image => RegExp(
      r'^\s*(graphic|image|img|photo|picture)\s+of\s+',
      caseSensitive: false,
    ),
  };
  var result = source.replaceFirst(pattern, '');
  if (result == source || result.trim().isEmpty) {
    return null;
  }
  // "Image of a dog" becomes "A dog", keeping the sentence case.
  var original = source.trimLeft();
  if (role == Role.image &&
      original.isNotEmpty &&
      original[0] != original[0].toLowerCase()) {
    result = result[0].toUpperCase() + result.substring(1);
  }
  return result;
}
