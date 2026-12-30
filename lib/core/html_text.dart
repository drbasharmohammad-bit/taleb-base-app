/// تحويل HTML الخفيف القادم من بنك «طالب» (b / br / span) إلى مقاطع نصية
/// مع إبراز الغامق، دون مكتبة HTML كاملة.
library;

class TextSegment {
  const TextSegment(this.text, {this.bold = false});
  final String text;
  final bool bold;
}

final _tagRe = RegExp(r'<[^>]+>');
final _entityRe = RegExp(r'&(amp|lt|gt|quot|#39|nbsp);');

String _decodeEntities(String s) => s.replaceAllMapped(_entityRe, (m) {
      return switch (m.group(1)) {
        'amp' => '&',
        'lt' => '<',
        'gt' => '>',
        'quot' => '"',
        '#39' => "'",
        'nbsp' => ' ',
        _ => m.group(0)!,
      };
    });

/// نص عادي بلا وسوم — للبحث والمعاينة.
String plainText(String? html) {
  if (html == null || html.isEmpty) return '';
  final withBreaks = html.replaceAll(RegExp(r'<br\s*/?>'), '\n');
  return _decodeEntities(withBreaks.replaceAll(_tagRe, ''))
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .trim();
}

/// مقاطع مع غامق من وسوم <b>/<strong>.
List<TextSegment> richSegments(String? html) {
  if (html == null || html.isEmpty) return const [];
  final normalized = html.replaceAll(RegExp(r'<br\s*/?>'), '\n');
  final segments = <TextSegment>[];
  var bold = false;
  var last = 0;
  for (final m in _tagRe.allMatches(normalized)) {
    if (m.start > last) {
      final text = _decodeEntities(normalized.substring(last, m.start));
      if (text.isNotEmpty) segments.add(TextSegment(text, bold: bold));
    }
    final tag = m.group(0)!.toLowerCase();
    if (tag.startsWith('<b') || tag.startsWith('<strong')) bold = true;
    if (tag.startsWith('</b') || tag.startsWith('</strong')) bold = false;
    last = m.end;
  }
  if (last < normalized.length) {
    final text = _decodeEntities(normalized.substring(last));
    if (text.isNotEmpty) segments.add(TextSegment(text, bold: bold));
  }
  return segments;
}
