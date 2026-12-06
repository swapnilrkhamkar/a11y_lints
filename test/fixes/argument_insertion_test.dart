import 'package:a11y_lints/src/fixes/fix_base.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:test/test.dart';

/// Tests the layout logic of [planArgumentInsertion] on parsed code, without
/// resolution: where the argument goes, and how commas, spaces and line
/// breaks are written around it.
void main() {
  test('into empty arguments', () {
    expect(_insert('f() => Foo();'), "f() => Foo(label: 'x');");
  });

  test('after the only positional argument', () {
    expect(
      _insert('f() => Icon(Icons.close);'),
      "f() => Icon(Icons.close, label: 'x');",
    );
  });

  test('after the last positional argument, before named arguments', () {
    expect(
      _insert("f() => Image.asset('a.png', width: 20);"),
      "f() => Image.asset('a.png', label: 'x', width: 20);",
    );
  });

  test('first, when all arguments are named', () {
    expect(
      _insert('f() => IconButton(onPressed: null, icon: icon);'),
      "f() => IconButton(label: 'x', onPressed: null, icon: icon);",
    );
  });

  test('on its own line in a multiline argument list', () {
    expect(
      _insert('''
f() => IconButton(
  onPressed: null,
  icon: icon,
);'''),
      '''
f() => IconButton(
  label: 'x',
  onPressed: null,
  icon: icon,
);''',
    );
  });

  test('after a positional argument with a trailing comma', () {
    expect(
      _insert('''
f() => Icon(
  Icons.close,
  size: 20,
);'''),
      '''
f() => Icon(
  Icons.close,
  label: 'x',
  size: 20,
);''',
    );
  });

  test('after a last positional argument with a trailing comma', () {
    expect(
      _insert('''
f() => Icon(
  Icons.close,
);'''),
      '''
f() => Icon(
  Icons.close,
  label: 'x',
);''',
    );
  });

  test('with a literal value', () {
    expect(
      _insert("f() => Image.asset('a.png');", value: 'true'),
      "f() => Image.asset('a.png', label: true);",
    );
  });
}

/// Inserts `label: 'x'` (or `label: value`) into the first argument list of
/// [code], as a quick fix would.
String _insert(String code, {String? value}) {
  var unit = parseString(content: code).unit;
  var finder = _ArgumentListFinder();
  unit.accept(finder);
  var arguments = finder.first;
  if (arguments == null) {
    fail('No argument list in: $code');
  }
  var edit = planArgumentInsertion(
    arguments,
    content: code,
    endOfLine: '\n',
    linePrefix: (offset) => _linePrefix(code, offset),
    name: 'label',
    value: value,
    placeholder: value == null ? 'x' : null,
  );
  var written = edit.placeholder == null
      ? '${edit.name}: ${edit.value}'
      : "${edit.name}: '${edit.placeholder}'";
  return code.substring(0, edit.offset) +
      edit.before +
      written +
      edit.after +
      code.substring(edit.offset + edit.length);
}

/// The leading whitespace of the line of [code] containing [offset].
String _linePrefix(String code, int offset) {
  var start = offset == 0 ? 0 : code.lastIndexOf('\n', offset - 1) + 1;
  var end = start;
  while (end < code.length && (code[end] == ' ' || code[end] == '\t')) {
    end++;
  }
  return code.substring(start, end);
}

class _ArgumentListFinder extends RecursiveAstVisitor<void> {
  ArgumentList? first;

  @override
  void visitArgumentList(ArgumentList node) {
    first ??= node;
    super.visitArgumentList(node);
  }
}
