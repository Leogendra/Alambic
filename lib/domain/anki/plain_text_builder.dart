/// A text written piece by piece, with the spacing a browser would show: runs
/// of spaces and line breaks count as one space, and lines are ended by hand.
class PlainTextBuilder {
  final StringBuffer _lines = StringBuffer();
  final StringBuffer _line = StringBuffer();
  String _bullet = '';

  /// Keeps the spaces and the line breaks of what is added, as for code.
  bool isPreformatted = false;

  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _emptyLines = RegExp(r'\n{3,}');

  void add(String text) {
    if (isPreformatted) {
      for (final (index, line) in text.split('\n').indexed) {
        if (index > 0) {
          breakLine();
        }
        _line.write(line);
      }
    } else {
      _line.write(text);
    }
  }

  /// Puts [bullet] before the next text written.
  void addBullet(String bullet) => _bullet = '$bullet ';

  void breakLine() {
    final line = _currentLine;
    _lines.writeln(line);
    _line.clear();
    if (line.isNotEmpty) {
      _bullet = '';
    }
  }

  /// Ends the current line, unless nothing is written on it yet.
  void startLine() {
    if (_currentLine.isEmpty) {
      _line.clear();
    } else {
      breakLine();
    }
  }

  String get _currentLine {
    final line = _line.toString();
    final text = isPreformatted
        ? line.replaceAll('\u00a0', ' ').trimRight()
        : line.replaceAll(_spaces, ' ').trim();
    return text.isEmpty ? '' : '$_bullet$text';
  }

  /// At most one empty line in a row, and none at either end.
  @override
  String toString() =>
      '$_lines$_currentLine'.replaceAll(_emptyLines, '\n\n').trim();
}
