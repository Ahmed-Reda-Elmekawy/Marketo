import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Resend countdown shared by the verification screens.
///
/// By default the countdown starts as soon as the widget is shown
/// (the code was just sent). Screens whose approved design starts
/// with resend enabled — verify email — pass [autostart] false and
/// call [ResendTimerState.restart] after each resend instead.
class ResendTimer extends StatefulWidget {
  const ResendTimer({
    required this.builder,
    this.seconds = 42,
    this.autostart = true,
    this.onResend,
    super.key,
  });

  final int seconds;
  final bool autostart;
  final Future<void> Function()? onResend;
  final Widget Function(BuildContext context, int remaining, bool canResend)
  builder;

  @override
  State<ResendTimer> createState() => ResendTimerState();
}

class ResendTimerState extends State<ResendTimer> {
  Timer? _timer;
  late int _remaining = widget.autostart ? widget.seconds : 0;

  @override
  void initState() {
    super.initState();
    if (widget.autostart) {
      _start(widget.seconds);
    }
  }

  void _start(int seconds) {
    _timer?.cancel();
    _remaining = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        } else {
          timer.cancel();
        }
      });
    });
  }

  /// Restarts the countdown after a resend, optionally for a
  /// different duration than the widget was built with.
  void restart([int? seconds]) =>
      setState(() => _start(seconds ?? widget.seconds));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool canResend = _remaining <= 0;
    return widget.builder(context, _remaining, canResend);
  }
}

/// Formats a countdown as `0:42`.
String formatCountdown(int seconds) {
  final int minutes = seconds ~/ 60;
  final int rest = seconds % 60;
  return '$minutes:${rest.toString().padLeft(2, '0')}';
}

/// Formats a countdown as `00:45`, the mm:ss form the approved
/// verify-email design shows inside its resend button.
String formatCountdownMmSs(int seconds) {
  final int minutes = seconds ~/ 60;
  final int rest = seconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${rest.toString().padLeft(2, '0')}';
}
