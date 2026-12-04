import 'package:flutter/material.dart';
import '../components/auralyx_button.dart';
import '../theme/app_colors.dart';

/// Tela "Playback Error".
class ErrorScreen extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onGoToDownloads;

  const ErrorScreen({super.key, required this.onRetry, required this.onGoToDownloads});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AuralyxColors.error.o(0.12),
                  ),
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AuralyxColors.error, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AuralyxColors.error,
                        size: 26,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Playback Error',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3),
                ),
                const SizedBox(height: 10),
                const Text(
                  "We couldn't connect to the server.\nPlease check your internet connection\nand try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AuralyxColors.textSecondary, fontSize: 11.5, height: 1.5),
                ),
                const SizedBox(height: 30),
                AuralyxButton(label: 'Try Again', onPressed: onRetry, height: 42),
                const SizedBox(height: 10),
                AuralyxButton(
                  label: 'Go to Downloads',
                  onPressed: onGoToDownloads,
                  style: AuralyxButtonStyle.outline,
                  height: 42,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
