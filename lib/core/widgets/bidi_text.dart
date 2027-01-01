import 'package:material_ui/material_ui.dart';

/// Direction of [text] from its first strong character, or null when the
/// text has no strong character (numbers and punctuation only).
///
/// Catalogue content does not always follow the interface language: in
/// English mode most product names and every bundled description are
/// still Arabic, and in Arabic mode some names are Latin only. Rendering
/// those with the page direction puts mixed Arabic + Latin/number names
/// in the wrong reading order and aligns Arabic text to the left.
TextDirection? bidiTextDirection(String text) {
  for (final int rune in text.runes) {
    // Hebrew, Arabic, Arabic Supplement/Extended, presentation forms.
    if ((rune >= 0x0590 && rune <= 0x08FF) ||
        (rune >= 0xFB1D && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF)) {
      return TextDirection.rtl;
    }
    // Latin and other left-to-right letters.
    if ((rune >= 0x0041 && rune <= 0x005A) ||
        (rune >= 0x0061 && rune <= 0x007A) ||
        (rune >= 0x00C0 && rune <= 0x024F) ||
        (rune >= 0x0370 && rune <= 0x052F)) {
      return TextDirection.ltr;
    }
  }
  return null;
}

/// [Text] that takes its direction from the content itself instead of
/// the surrounding interface direction. Use for catalogue/user content
/// (product names, descriptions, category names), not for interface
/// strings, which already follow the selected language.
///
/// With [expand] the text fills the available width so start alignment
/// follows the content direction (Arabic aligns right even inside the
/// English interface).
class BidiText extends StatelessWidget {
  const BidiText(
    this.data, {
    this.style,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textAlign,
    this.expand = false,
    super.key,
  });

  final String data;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextAlign? textAlign;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget text = Text(
      data,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textAlign: textAlign ?? TextAlign.start,
      textDirection: bidiTextDirection(data),
    );
    if (!expand) {
      return text;
    }
    return SizedBox(width: double.infinity, child: text);
  }
}
