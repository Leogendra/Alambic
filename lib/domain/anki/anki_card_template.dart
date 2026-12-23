/// How a note type lays out one of its cards: the HTML of the question and of
/// the answer, with `{{Field}}` marks.
class AnkiCardTemplate {
  const AnkiCardTemplate({required this.front, required this.back});

  final String front;
  final String back;
}
