import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// Form pieces for the approved email screens (forgot password and
/// new password), following the sign-up field pattern: start-aligned
/// labels, 52 dp fields at radius 14 with surface fill, LTR values
/// (email, password dots) whose status marks and eye toggles sit at
/// the LTR end — the right of the field — in Arabic and English
/// alike, reserving their own space so they never overlap the typed
/// text. Border priority: error, then success, then focus, then the
/// resting border; the focused border is the `focus` token at 2 dp.

/// Start-aligned label above an auth field.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({required this.label, required this.family, super.key});

  final String label;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: family,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: AppColors.ink,
      ),
    );
  }
}

/// Inline validation message under an auth field, announced politely.
class AuthInlineError extends StatelessWidget {
  const AuthInlineError({
    required this.message,
    required this.family,
    super.key,
  });

  final String message;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: TextStyle(
          fontFamily: family,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 20 / 13,
          color: AppColors.error,
        ),
      ),
    );
  }
}

/// Small status mark at the LTR end of a field: a success check when
/// the value is valid, an error mark when it is not.
class AuthStatusIcon extends StatelessWidget {
  const AuthStatusIcon({required this.ok, super.key});

  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Icon(
        ok ? Icons.check_rounded : Icons.error_rounded,
        size: 22,
        color: ok ? AppColors.success : AppColors.error,
      ),
    );
  }
}

/// Password field suffix: the optional status mark, then the eye
/// toggle with its TalkBack show / hide label, both at the LTR end
/// of the field in a 48 x 48 target.
class AuthPasswordSuffix extends StatelessWidget {
  const AuthPasswordSuffix({
    required this.statusOk,
    required this.obscure,
    required this.showLabel,
    required this.hideLabel,
    required this.onToggle,
    super.key,
  });

  final bool? statusOk;
  final bool obscure;
  final String showLabel;
  final String hideLabel;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (statusOk != null) AuthStatusIcon(ok: statusOk!),
        SizedBox(
          width: SpacingTokens.touchTarget,
          height: SpacingTokens.touchTarget,
          child: IconButton(
            tooltip: obscure ? showLabel : hideLabel,
            onPressed: onToggle,
            icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 22,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

/// Confirm-password match line: a success check with the match copy,
/// or an error mark with the mismatch copy.
class AuthMatchMessage extends StatelessWidget {
  const AuthMatchMessage({
    required this.matches,
    required this.message,
    required this.family,
    super.key,
  });

  final bool matches;
  final String message;
  final String family;

  @override
  Widget build(BuildContext context) {
    final Color color = matches ? AppColors.successInk : AppColors.error;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: <Widget>[
          Icon(
            matches ? Icons.check_circle_rounded : Icons.error_rounded,
            size: 16,
            color: matches ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: family,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 20 / 13,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The four live password rules (8+ characters, a letter, a number,
/// a symbol), shown only while the new-password field is focused.
/// Each rule carries its own indicator: a filled success check once
/// it passes, a muted ring while it does not.
class AuthPasswordRules extends StatelessWidget {
  const AuthPasswordRules({
    required this.family,
    required this.lengthOk,
    required this.letterOk,
    required this.numberOk,
    required this.symbolOk,
    required this.lengthLabel,
    required this.letterLabel,
    required this.numberLabel,
    required this.symbolLabel,
    super.key,
  });

  final String family;
  final bool lengthOk;
  final bool letterOk;
  final bool numberOk;
  final bool symbolOk;
  final String lengthLabel;
  final String letterLabel;
  final String numberLabel;
  final String symbolLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: SpacingTokens.s12,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(RadiusTokens.r12),
          border: Border.all(color: AppColors.border),
        ),
        child: Wrap(
          spacing: SpacingTokens.s16,
          runSpacing: SpacingTokens.s8,
          children: <Widget>[
            _RuleItem(label: lengthLabel, ok: lengthOk, family: family),
            _RuleItem(label: letterLabel, ok: letterOk, family: family),
            _RuleItem(label: numberLabel, ok: numberOk, family: family),
            _RuleItem(label: symbolLabel, ok: symbolOk, family: family),
          ],
        ),
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  const _RuleItem({
    required this.label,
    required this.ok,
    required this.family,
  });

  final String label;
  final bool ok;
  final String family;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          ok ? Icons.check_circle_rounded : Icons.circle_outlined,
          size: 18,
          color: ok ? AppColors.success : AppColors.subtle,
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontFamily: family,
            fontSize: 13,
            fontWeight: ok ? FontWeight.w600 : FontWeight.w400,
            height: 20 / 13,
            color: ok ? AppColors.successInk : AppColors.muted,
          ),
        ),
      ],
    );
  }
}

/// 52 dp auth field, radius 14, surface fill. The value is always
/// LTR (email and password dots are typed in English): text starts
/// at the left and the suffix sits at the right even on the RTL
/// screen, reserving its own space so it never overlaps the text.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    required this.controller,
    required this.focusNode,
    this.hint,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.obscure = false,
    this.enabled = true,
    this.hasError = false,
    this.isSuccess = false,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscure;
  final bool enabled;
  final bool hasError;
  final bool isSuccess;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final bool focused = focusNode.hasFocus;
    final Color resting = hasError
        ? AppColors.error
        : isSuccess
        ? AppColors.success
        : AppColors.border;
    final Color focusedColor = hasError
        ? AppColors.error
        : isSuccess
        ? AppColors.success
        : AppColors.tokens.focus;
    final Color borderColor = focused ? focusedColor : resting;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: enabled ? AppColors.card : AppColors.soft,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: focused && !hasError && !isSuccess
                ? 2
                : hasError || isSuccess || focused
                ? 1.5
                : 1,
          ),
        ),
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontFamily: TypographyTokens.englishFamily,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 24 / 16,
            color: AppColors.ink,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: TypographyTokens.englishFamily,
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: AppColors.subtle,
            ),
            filled: false,
            contentPadding: EdgeInsetsDirectional.fromSTEB(
              16,
              14,
              suffix == null ? 16 : 8,
              14,
            ),
            suffixIcon: suffix,
            suffixIconConstraints: const BoxConstraints(
              minWidth: SpacingTokens.touchTarget,
              minHeight: SpacingTokens.touchTarget,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            disabledBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }
}
