import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// 42-second resend countdown shared by the verification screens.
class ResendTimer extends StatefulWidget {
  const ResendTimer({
    required this.builder,
    this.seconds = 42,
    this.onResend,
    super.key,
  });

  final int seconds;
  final Future<void> Function()? onResend;
  final Widget Function(BuildContext context, int remaining, bool canResend)
      builder;

  @override
  State<ResendTimer> createState() => ResendTimerState();
}

class ResendTimerState extends State<ResendTimer> {
  Timer? _timer;
  late int _remaining = widget.seconds;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _remaining = widget.seconds;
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

  /// Restarts the countdown after a resend.
  void restart() => setState(_start);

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
