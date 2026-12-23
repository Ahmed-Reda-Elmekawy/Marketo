import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_header.dart';

/// Rounded 48 pt text field with the shared border, focus and error states.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    this.label,
    this.hint,
    this.error,
    this.ltr = false,
    this.keyboardType,
    this.obscure = false,
    this.suffix,
    this.prefixIcon,
    this.prefixText,
    this.enabled = true,
    this.maxLength,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.minLines = 1,
    this.maxLines = 1,
    this.formatters,
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? error;
  final bool ltr;
  final TextInputType? keyboardType;
  final bool obscure;
  final Widget? suffix;
  final IconData? prefixIcon;
  final String? prefixText;
  final bool enabled;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final int minLines;
  final int maxLines;
  final List<TextInputFormatter>? formatters;

  @override
  Widget build(BuildContext context) {
    final bool hasError = error != null && error!.isNotEmpty;
    final Widget field = TextField(
      controller: controller,
      enabled: enabled,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      inputFormatters: formatters,
      textDirection: ltr ? TextDirection.ltr : null,
      textAlign: ltr ? TextAlign.left : TextAlign.start,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      decoration: InputDecoration(
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        errorText: null,
        counterText: '',
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 20, color: AppColors.muted),
        prefixText: prefixText,
        prefixStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        suffixIcon: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        filled: true,
        fillColor: enabled ? AppColors.card : AppColors.soft,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(
            color: hasError ? AppColors.error : AppColors.border,
            width: hasError ? 1.5 : 1,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(
            color: hasError ? AppColors.error : AppColors.accent,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
    );

    final Widget directed = ltr
        ? Directionality(textDirection: TextDirection.ltr, child: field)
        : field;

    if (label == null && (error == null || error!.isEmpty)) {
      return SizedBox(height: AppSpacing.inputHeight, child: directed);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) FieldLabel(label!),
        SizedBox(height: AppSpacing.inputHeight, child: directed),
        if (hasError) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            error!,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}
