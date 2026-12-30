import 'package:material_ui/material_ui.dart';

import '../widgets/otp_code_page.dart';

/// Reset OTP (08 — Approved Reset OTP, section 55:660): the
/// six-digit password-reset code sent from the forgot-password
/// screen, with auto-advance and paste, the 60-second resend
/// countdown, the 5-attempt limit with its remaining-attempts
/// message, the 15-minute lock and the 10-minute expiry. Success
/// continues to the new-password screen; try another email returns
/// to forgot password to edit the address. The shared approved
/// layout and counters live in [OtpCodePage].
class ResetOtpPage extends StatelessWidget {
  const ResetOtpPage({this.target = '', super.key});

  final String target;

  @override
  Widget build(BuildContext context) {
    return OtpCodePage(purpose: OtpPurpose.reset, target: target);
  }
}
