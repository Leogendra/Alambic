/// The gaps of an Anki text: `{{c1::Paris::city}}` hides "Paris" on the card
/// of gap 1, behind its hint "city". A gap may hold another one, and belong
/// to several cards (`{{c1,2::Paris}}`).
abstract final class AnkiCloze {
  static final RegExp _mark = RegExp(r'\{\{c([\d,]+)::|\}\}');
  static final RegExp _imageOcclusion = RegExp(
    r'\{\{c[\d,]+::image-occlusion:',
  );

  /// Whether [text] hides areas of an image rather than words.
  static bool isImageOcclusion(String text) => _imageOcclusion.hasMatch(text);

  /// [text] with the gaps of the card [number] hidden and the others filled.
  /// Empty when [text] has no gap for that card.
  static String question(String text, int number) =>
      _render(text, number, hidden: true);

  /// [text] with every gap filled. Empty when [text] has no gap for the card
  /// [number].
  static String answer(String text, int number) =>
      _render(text, number, hidden: false);

  static String _render(String text, int number, {required bool hidden}) {
    final open = <_Gap>[];
    final output = _Gap(const {}, '');
    var isAsked = false;
    var position = 0;
    void write(String part) => (open.isEmpty ? output : open.last).write(part);

    for (final mark in _mark.allMatches(text)) {
      write(text.substring(position, mark.start));
      position = mark.end;
      final numbers = mark.group(1);
      if (numbers != null) {
        final gap = _Gap(_parse(numbers), mark.group(0)!);
        isAsked = isAsked || gap.numbers.contains(number);
        open.add(gap);
      } else if (open.isEmpty) {
        write(mark.group(0)!);
      } else {
        final gap = open.removeLast();
        write(gap.render(hidden: hidden && gap.numbers.contains(number)));
      }
    }
    write(text.substring(position));
    while (open.isNotEmpty) {
      final unclosed = open.removeLast();
      write('${unclosed.mark}${unclosed.content}');
    }
    return isAsked ? output.content : '';
  }

  static Set<int> _parse(String numbers) => {
    for (final number in numbers.split(',')) ?int.tryParse(number),
  };
}

/// A gap being read: the cards it belongs to, the [mark] that opened it and
/// its content so far.
class _Gap {
  _Gap(this.numbers, this.mark);

  final Set<int> numbers;
  final String mark;
  final StringBuffer _content = StringBuffer();

  void write(String part) => _content.write(part);

  String get content => _content.toString();

  String render({required bool hidden}) {
    final parts = content.split('::');
    if (hidden) {
      return '[${parts.length > 1 ? parts[1] : '...'}]';
    } else {
      return parts.first;
    }
  }
}
