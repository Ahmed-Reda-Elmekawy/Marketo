import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/design_tokens.dart';

/// Six digit verification boxes backed by one hidden field so typing,
/// pasting and backspace behave naturally: typing advances the
/// focused box, backspace on an empty box moves back and clears,
/// and pasting the whole code fills every box at once (the hidden
/// field carries the one-time-code autofill hint, and a long press
/// on the boxes pastes from the clipboard).
///
/// By default the boxes run left to right with LTR digits, as the
/// verify-email and verify-phone screens use them. With
/// [directionalBoxes] — the approved email OTP and reset OTP
/// screens — the first box sits at the start edge (the right in
/// Arabic, the left in English) and the sequence follows the
/// reading direction, filled boxes take the success border and the
/// focused box the `focus` border at 2 dp.
class CodeInput extends StatefulWidget {
  const CodeInput({
    required this.value,
    required this.onChanged,
    this.hasError = false,
    this.enabled = true,
    this.boxHeight = 58,
    this.spacing = 8,
    this.directionalBoxes = false,
    this.boxRadius,
    this.semanticsLabel,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool hasError;
  final bool enabled;
  final double boxHeight;
  final double spacing;

  /// Mirror the box order with the reading direction and use the
  /// approved filled/focused border states.
  final bool directionalBoxes;

  /// Box corner radius; defaults to the shared field radius.
  final double? boxRadius;

  /// Screen-reader label for the hidden code field.
  final String? semanticsLabel;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.text = widget.value;
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(covariant CodeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
      _controller.selection = TextSelection.collapsed(
        offset: widget.value.length,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String digits = (data?.text ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty || !mounted) {
      return;
    }
    final String next = digits.length > 6 ? digits.substring(0, 6) : digits;
    _controller.text = next;
    _controller.selection = TextSelection.collapsed(offset: next.length);
    _focusNode.requestFocus();
    widget.onChanged(next);
    setState(() {});
  }

  Widget _box(int index, String value, bool focused) {
    final bool filled = index < value.length;
    final bool isFocusBox = focused && index == value.length;
    final Color borderColor;
    final double borderWidth;
    if (widget.hasError) {
      borderColor = AppColors.error;
      borderWidth = 1.5;
    } else if (isFocusBox) {
      borderColor = widget.directionalBoxes
          ? AppColors.tokens.focus
          : AppColors.accent;
      borderWidth = widget.directionalBoxes ? 2 : 1.5;
    } else if (widget.directionalBoxes && filled && widget.enabled) {
      borderColor = AppColors.success;
      borderWidth = 1.5;
    } else {
      borderColor = AppColors.border;
      borderWidth = 1;
    }
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: widget.boxHeight,
        decoration: BoxDecoration(
          color: widget.enabled ? AppColors.card : AppColors.soft,
          borderRadius: BorderRadius.circular(
            widget.boxRadius ?? AppSpacing.radius,
          ),
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        alignment: Alignment.center,
        child: Text(
          filled ? value[index] : '',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: TypographyTokens.englishFamily,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: widget.enabled ? AppColors.ink : AppColors.muted,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String value = widget.value;
    final bool focused = _focusNode.hasFocus;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    // In Arabic the first box is at the right, so the visual order
    // reverses while the typed sequence stays the same.
    final List<int> order = widget.directionalBoxes && rtl
        ? const <int>[5, 4, 3, 2, 1, 0]
        : const <int>[0, 1, 2, 3, 4, 5];
    return Stack(
      children: <Widget>[
        Opacity(
          opacity: 0,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              autofillHints: const <String>[AutofillHints.oneTimeCode],
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              onChanged: (String next) {
                widget.onChanged(next);
                setState(() {});
              },
              decoration: InputDecoration(
                counterText: '',
                labelText: widget.semanticsLabel,
              ),
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
          onLongPress: widget.enabled ? _paste : null,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: <Widget>[
                for (int slot = 0; slot < 6; slot++) ...<Widget>[
                  if (slot > 0) SizedBox(width: widget.spacing),
                  _box(order[slot], value, focused),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
