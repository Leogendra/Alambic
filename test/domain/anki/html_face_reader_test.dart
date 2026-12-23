import 'package:flutter_test/flutter_test.dart';
import 'package:alambic/domain/anki/card_face_content.dart';
import 'package:alambic/domain/anki/html_face_reader.dart';

void main() {
  final reader = HtmlFaceReader(hasImage: {'flag.png', 'red dot.png'}.contains);

  String text(String html) => reader.read(html).text;

  test('keeps a plain text, with the spaces a browser would show', () {
    expect(text('  hello \n world '), 'hello world');
    expect(text('a&nbsp;&amp;&nbsp;b &lt;c&gt;'), 'a & b <c>');
  });

  test('drops the formatting', () {
    expect(text('<b>he</b>l<i style="color:red">lo</i>'), 'hello');
  });

  test('breaks the lines at the blocks and the line breaks', () {
    expect(text('one<br>two<div>three</div>four'), 'one\ntwo\nthree\nfour');
    expect(text('<div>one</div><div>two</div>'), 'one\ntwo');
    expect(text('<div><div>one</div></div><p>two</p>'), 'one\ntwo');
  });

  test('keeps one empty line at most, and none at either end', () {
    expect(text('<br>a<br><br><br><br>b<br><br>'), 'a\n\nb');
  });

  test('writes the lists with a dash or their number', () {
    expect(text('<ul><li>a</li><li><p>b</p></li></ul>c'), '- a\n- b\nc');
    expect(text('<ol><li>a</li><li>b</li></ol>'), '1. a\n2. b');
  });

  test('puts the cells of a row on one line', () {
    expect(
      text('<table><tr><td>a</td><td>b</td></tr><tr><td>c</td></tr></table>'),
      'a b\nc',
    );
  });

  test('keeps the layout of code', () {
    expect(text('<pre>if a:\n    <b>b</b>\n</pre>end'), 'if a:\n    b\nend');
  });

  test('keeps an exponent readable', () {
    expect(text('10<sup>-7</sup> m<sup>2</sup>'), '10⁻⁷ m²');
    expect(text('1<sup>er</sup> H<sub>2</sub>O'), '1er H2O');
  });

  test('puts the reading of an ideogram in brackets', () {
    expect(text('<ruby>漢字<rp>(</rp><rt>かんじ</rt><rp>)</rp></ruby>'), '漢字(かんじ)');
  });

  test('leaves the sounds, the scripts and what is hidden out', () {
    expect(
      text(
        'hi [sound:hi.mp3][anki:tts lang=en]hi[/anki:tts]'
        '<style>.a{}</style><script>go()</script><button>Show</button>'
        '<div style="display: none">secret</div>',
      ),
      'hi',
    );
  });

  test('keeps a formula as it is written', () {
    expect(text(r'\(x^2\) [latex]y[/latex]'), r'\(x^2\) [latex]y[/latex]');
  });

  test('takes the first image the file holds', () {
    expect(
      reader.read('<img src="gone.png"><div><img src="flag.png"></div>'),
      const CardFaceContent(image: 'flag.png'),
    );
    expect(reader.read('<img src="red%20dot.png">').image, 'red dot.png');
    expect(reader.read('a <img src="100%.png">').image, isNull);
    expect(reader.read('<img src="http://x/flag.png">').image, isNull);
  });

  test('reads a broken markup without failing', () {
    expect(text('</div>a<b>b<div>c'), 'ab\nc');
  });
}
