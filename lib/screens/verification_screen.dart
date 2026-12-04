import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../components/auralyx_button.dart';
import '../components/back_arrow.dart';
import '../theme/app_colors.dart';

class VerificationScreen extends StatefulWidget {
  final String email;
  final VoidCallback onVerified;

  const VerificationScreen({super.key, required this.email, required this.onVerified});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = 45;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _onTick(Timer t) {
    if (_seconds <= 0) {
      t.cancel();
      return;
    }
    setState(() => _seconds--);
  }

  void _resend() {
    _timer?.cancel();
    setState(() => _seconds = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _verify() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    widget.onVerified();
  }

  @override
  Widget build(BuildContext context) {
    final code = _controller.text;
    final int current = code.length > 3 ? 3 : code.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BackArrow(),
              const SizedBox(height: 32),
              const Text(
                'Verification Code',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.4),
              ),
              const SizedBox(height: 10),
              const Text(
                'Enter the 4-digit code we sent to',
                style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                widget.email,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => _focus.requestFocus(),
                child: Stack(
                  children: [
                    Row(
                      children: List.generate(4, (i) {
                        final filled = i < code.length;
                        final isCurrent = i == current;
                        return Container(
                          width: 52,
                          height: 52,
                          margin: const EdgeInsets.only(right: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AuralyxColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isCurrent ? AuralyxColors.primary : Colors.transparent,
                              width: 1.2,
                            ),
                          ),
                          child: filled
                              ? Text(
                                  code[i],
                                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                                )
                              : (isCurrent
                                  ? Container(width: 1.5, height: 18, color: AuralyxColors.textMuted)
                                  : null),
                        );
                      }),
                    ),
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0,
                        child: TextField(
                          controller: _controller,
                          focusNode: _focus,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          decoration: const InputDecoration(counterText: '', border: InputBorder.none),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '00:${_seconds.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: AuralyxColors.error,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 18),
              AuralyxButton(
                label: 'Verify Account',
                onPressed: code.length == 4 ? _verify : null,
              ),
              const SizedBox(height: 26),
              const Center(
                child: Text(
                  "Didn't receive the code?",
                  style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 11),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: GestureDetector(
                  onTap: _resend,
                  child: const Text(
                    'Resend Code',
                    style: TextStyle(
                      color: AuralyxColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
