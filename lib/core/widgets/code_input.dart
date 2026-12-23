import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Six digit verification boxes backed by one hidden field so typing,
/// pasting and backspace behave naturally. Digits are always LTR.
class CodeInput extends StatefulWidget {
  const CodeInput({
    required this.value,
    required this.onChanged,
    this.hasError = false,
    this.enabled = true,
    this.boxHeight = 58,
    this.spacing = 8,
    super.key,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final bool hasError;
  final bool enabled;
  final double boxHeight;
  final double spacing;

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
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String value = widget.value;
    final bool focused = _focusNode.hasFocus;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: <Widget>[
          Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              onChanged: (String next) {
                widget.onChanged(next);
                setState(() {});
              },
              decoration: const InputDecoration(counterText: ''),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < 6; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: widget.spacing),
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: widget.boxHeight,
                      decoration: BoxDecoration(
                        color: widget.enabled ? AppColors.card : AppColors.soft,
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                        border: Border.all(
                          color: widget.hasError
                              ? AppColors.error
                              : (focused && i == value.length
                                  ? AppColors.accent
                                  : AppColors.border),
                          width: (widget.hasError ||
                                  (focused && i == value.length))
                              ? 1.5
                              : 1,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        i < value.length ? value[i] : '',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
