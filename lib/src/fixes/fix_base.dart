/// Shared infrastructure for this plugin's quick fixes.
library;

import 'package:a11y_lints/src/util/guard.dart';
import 'package:a11y_lints/src/util/widgets.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';

/// The base class of this plugin's quick fixes.
///
/// A fix first plans its edits as plain data, without touching the
/// [ChangeBuilder], and only then applies them. If planning fails, nothing has
/// been written, so a bug can never produce a half-applied fix.
abstract class A11yFix extends ResolvedCorrectionProducer {
  A11yFix({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  /// Plans the edits of this fix, or returns `null` if it doesn't apply.
  List<PlannedEdit>? planEdits();

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var edits = guardValue(planEdits);
    if (edits == null || edits.isEmpty) {
      return;
    }
    await builder.addDartFileEdit(file, (fileBuilder) {
      for (var edit in edits) {
        edit.applyTo(fileBuilder);
      }
    });
  }

  /// The widget call whose constructor name the diagnostic highlights.
  WidgetCall? diagnosedCall() {
    for (AstNode? current = node; current != null; current = current.parent) {
      var call = WidgetCall.of(current);
      if (call != null) {
        return call;
      }
    }
    return null;
  }

  /// Plans inserting the named argument `name: value` into [arguments]; see
  /// [planArgumentInsertion].
  InsertArgument insertArgument(
    ArgumentList arguments, {
    required String name,
    String? value,
    String? placeholder,
  }) => planArgumentInsertion(
    arguments,
    content: unitResult.content,
    endOfLine: utils.endOfLine,
    linePrefix: utils.getLinePrefix,
    name: name,
    value: value,
    placeholder: placeholder,
  );
}

/// A text edit, computed before any change is made.
sealed class PlannedEdit {
  const PlannedEdit();

  /// Adds this edit to [builder].
  void applyTo(DartFileEditBuilder builder);
}

/// Replaces [range] with [text].
final class Replace extends PlannedEdit {
  const Replace(this.range, this.text);

  /// The range to replace.
  final SourceRange range;

  /// The replacement text.
  final String text;

  @override
  void applyTo(DartFileEditBuilder builder) =>
      builder.addSimpleReplacement(range, text);
}

/// Deletes [range].
final class Delete extends PlannedEdit {
  const Delete(this.range);

  /// The range to delete.
  final SourceRange range;

  @override
  void applyTo(DartFileEditBuilder builder) => builder.addDeletion(range);
}

/// Writes the named argument `name: value` at [offset], or replaces [range]
/// with it, between [before] and [after].
///
/// With a [placeholder], writes `name: 'placeholder'` and selects the
/// placeholder as a linked edit, so the developer can type the real label
/// right away.
final class InsertArgument extends PlannedEdit {
  const InsertArgument({
    required this.offset,
    required this.name,
    this.length = 0,
    this.before = '',
    this.after = '',
    this.value,
    this.placeholder,
  }) : assert(value != null || placeholder != null);

  /// Where to write the argument.
  final int offset;

  /// How many characters at [offset] the argument replaces.
  final int length;

  /// The argument name.
  final String name;

  /// Text to write before the argument, such as `, `.
  final String before;

  /// Text to write after the argument, such as `, `.
  final String after;

  /// The source of the argument value, such as `true`.
  final String? value;

  /// The text of a string value to select as a linked edit.
  final String? placeholder;

  /// The name of the linked edit group of placeholders.
  static const String linkedGroup = 'a11y_label';

  @override
  void applyTo(DartFileEditBuilder builder) {
    if (length == 0) {
      builder.addInsertion(offset, _write);
    } else {
      builder.addReplacement(SourceRange(offset, length), _write);
    }
  }

  void _write(DartEditBuilder edit) {
    edit.write('$before$name: ');
    var placeholder = this.placeholder;
    if (placeholder != null) {
      edit.write("'");
      edit.addSimpleLinkedEdit(linkedGroup, placeholder);
      edit.write("'");
    } else {
      edit.write(value ?? 'null');
    }
    edit.write(after);
  }
}

/// Plans inserting the named argument `name: value` into [arguments].
///
/// The argument goes after the last positional argument, as in
/// `Icon(Icons.close, semanticLabel: '...')`, or first if there are none, as
/// in `IconButton(tooltip: '...', onPressed: ...)`, which keeps `child` last.
/// The existing layout is followed: one line, or one argument per line.
InsertArgument planArgumentInsertion(
  ArgumentList arguments, {
  required String content,
  required String endOfLine,
  required String Function(int offset) linePrefix,
  required String name,
  String? value,
  String? placeholder,
}) {
  var all = arguments.arguments;
  if (all.isEmpty) {
    return InsertArgument(
      offset: arguments.leftParenthesis.end,
      name: name,
      value: value,
      placeholder: placeholder,
    );
  }

  Argument? lastPositional;
  for (var argument in all) {
    if (argument is! NamedArgument) {
      lastPositional = argument;
    }
  }

  if (lastPositional == null) {
    var first = all.first;
    var multiline = content
        .substring(arguments.leftParenthesis.end, first.offset)
        .contains('\n');
    return InsertArgument(
      offset: first.offset,
      name: name,
      after: multiline ? ',$endOfLine${linePrefix(first.offset)}' : ', ',
      value: value,
      placeholder: placeholder,
    );
  }

  var comma = lastPositional.endToken.next;
  if (comma != null && comma.lexeme == ',') {
    var following = comma.next;
    var end = following == null ? comma.end : following.offset;
    var multiline = content.substring(comma.end, end).contains('\n');
    return InsertArgument(
      offset: comma.end,
      name: name,
      before: multiline
          ? '$endOfLine${linePrefix(lastPositional.offset)}'
          : ' ',
      after: ',',
      value: value,
      placeholder: placeholder,
    );
  }
  return InsertArgument(
    offset: lastPositional.end,
    name: name,
    before: ', ',
    value: value,
    placeholder: placeholder,
  );
}

/// Plans replacing the whole [argument] with `name: value`.
InsertArgument planArgumentReplacement(
  NamedArgument argument, {
  required String name,
  String? value,
  String? placeholder,
}) => InsertArgument(
  offset: argument.offset,
  length: argument.length,
  name: name,
  value: value,
  placeholder: placeholder,
);
