import 'package:html/dom.dart';
import 'package:html/parser.dart';

import 'card_face_content.dart';
import 'plain_text_builder.dart';

/// Reads the HTML of a face as plain text, with its line breaks, and picks its
/// first usable image, since a face of Alambic takes one.
class HtmlFaceReader {
  const HtmlFaceReader({required this._hasImage});

  /// Whether the file being imported holds a usable image of that name.
  final bool Function(String name) _hasImage;

  /// Sounds, played or spoken, which a card of Alambic does not have.
  static final RegExp _sound = RegExp(
    r'\[sound:[^\]]*\]'
    r'|\[anki:tts\b[^\]]*\].*?\[/anki:tts\]'
    r'|\[anki:play:[^\]]*\]',
    dotAll: true,
  );

  CardFaceContent read(String html) {
    final source = html.replaceAll(_sound, '');
    final text = PlainTextBuilder();
    if (!source.contains('<') && !source.contains('&')) {
      text.add(source);
      return CardFaceContent(text: text.toString());
    } else {
      final content = parseFragment(source);
      _writeAll(content.nodes, text);
      return CardFaceContent(
        text: text.toString(),
        image: _firstImage(content.nodes),
      );
    }
  }

  void _writeAll(Iterable<Node> nodes, PlainTextBuilder text) {
    for (final node in nodes) {
      if (node is Text) {
        text.add(node.data);
      } else if (node is Element && !_isHidden(node)) {
        _write(node, text);
      }
    }
  }

  void _write(Element element, PlainTextBuilder text) {
    switch (element.localName) {
      case 'br':
        text.breakLine();
      case 'pre':
        text
          ..startLine()
          ..isPreformatted = true;
        _writeAll(element.nodes, text);
        text
          ..startLine()
          ..isPreformatted = false;
      case 'li':
        text
          ..startLine()
          ..addBullet(_bulletOf(element));
        _writeAll(element.nodes, text);
        text.startLine();
      case 'td' || 'th':
        text.add(' ');
        _writeAll(element.nodes, text);
      case 'sup' when element.children.isEmpty:
        text.add(_superscript(element.text));
      case 'rt':
        text.add('(${element.text})');
      case final name when _blocks.contains(name):
        text.startLine();
        _writeAll(element.nodes, text);
        text.startLine();
      default:
        _writeAll(element.nodes, text);
    }
  }

  String? _firstImage(Iterable<Node> nodes) {
    for (final node in nodes) {
      if (node is Element && !_isHidden(node)) {
        final image = node.localName == 'img'
            ? _nameOf(node)
            : _firstImage(node.nodes);
        if (image != null) {
          return image;
        }
      }
    }
    return null;
  }

  /// The name of an image in the file, which its `src` may write with percent
  /// signs. `null` when the file has no such image.
  String? _nameOf(Element image) {
    final source = image.attributes['src']?.trim() ?? '';
    return [source, ?_decoded(source)].where(_hasImage).firstOrNull;
  }

  static String? _decoded(String source) {
    try {
      return Uri.decodeComponent(source);
    } on ArgumentError {
      return null;
    } on FormatException {
      return null;
    }
  }

  static bool _isHidden(Element element) =>
      _ignored.contains(element.localName) ||
      _displayNone.hasMatch(element.attributes['style'] ?? '');

  static final RegExp _displayNone = RegExp(
    r'display\s*:\s*none',
    caseSensitive: false,
  );

  static String _bulletOf(Element item) {
    final list = item.parent;
    return list != null && list.localName == 'ol'
        ? '${list.children.indexOf(item) + 1}.'
        : '-';
  }

  /// `10<sup>-7</sup>` reads `10⁻⁷`: written flat, it would be another number.
  /// A text without a raised form stays as it is, as in "1er".
  static String _superscript(String text) {
    final raised = [for (final char in text.trim().split('')) _raised[char]];
    return raised.contains(null) ? text : raised.join();
  }

  static const Map<String, String> _raised = {
    '0': '⁰',
    '1': '¹',
    '2': '²',
    '3': '³',
    '4': '⁴',
    '5': '⁵',
    '6': '⁶',
    '7': '⁷',
    '8': '⁸',
    '9': '⁹',
    '+': '⁺',
    '-': '⁻',
    '−': '⁻',
    'n': 'ⁿ',
  };

  /// Elements whose text is not part of the card.
  static const Set<String> _ignored = {
    'script',
    'style',
    'title',
    'template',
    'button',
    'audio',
    'video',
    'svg',
    'rp',
  };

  /// Elements that stand on lines of their own.
  static const Set<String> _blocks = {
    'address',
    'article',
    'aside',
    'blockquote',
    'dd',
    'details',
    'div',
    'dl',
    'dt',
    'figcaption',
    'figure',
    'footer',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'header',
    'hr',
    'main',
    'nav',
    'ol',
    'p',
    'section',
    'summary',
    'table',
    'tr',
    'ul',
  };
}
