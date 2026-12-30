import 'package:material_ui/material_ui.dart';

import '../widgets/otp_code_page.dart';

/// Email OTP (06 — Approved Email OTP, section 55:299): the
/// six-digit code sent to the shopper's email after sign-up / verify
/// email, with auto-advance and paste, the 60-second resend
/// countdown, the 5-attempt limit with its remaining-attempts
/// message, the 15-minute lock and the 10-minute expiry. Success
/// continues to the shopping home. The shared approved layout and
/// counters live in [OtpCodePage]; this page keeps the existing
/// verification-code route working.
class VerificationCodePage extends StatelessWidget {
  const VerificationCodePage({this.target = '', this.subtitleKey, super.key});

  final String target;

  /// Kept for callers of the old generic code screen; the approved
  /// email OTP copy always wins on this screen.
  final String? subtitleKey;

  @override
  Widget build(BuildContext context) {
    return OtpCodePage(purpose: OtpPurpose.email, target: target);
  }
}
