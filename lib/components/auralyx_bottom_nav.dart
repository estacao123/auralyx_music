import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Bottom navigation do Figma: Home / Search / Library / Profile.
class AuralyxBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AuralyxBottomNav({super.key, required this.currentIndex, required this.onTap});

  static const _labels = ['Home', 'Search', 'Library', 'Profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0B0C0E),
        border: Border(top: BorderSide(color: AuralyxColors.border, width: 0.8)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_labels.length, (i) {
              final active = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _NavShape(index: i, active: active),
                      const SizedBox(height: 5),
                      Text(
                        _labels[i],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                          color: active ? AuralyxColors.primary : AuralyxColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavShape extends StatelessWidget {
  final int index;
  final bool active;

  const _NavShape({required this.index, required this.active});

  @override
  Widget build(BuildContext context) {
    final color = active ? AuralyxColors.primary : const Color(0xFF4A4D58);

    switch (index) {
      case 0: // Home: quadrado preenchido
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: active ? AuralyxColors.primary : const Color(0xFF2E3036),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      case 2: // Library: retângulo vazado
        return Container(
          width: 16,
          height: 20,
          decoration: BoxDecoration(
            border: Border.all(color: color, width: 1.6),
            borderRadius: BorderRadius.circular(3),
          ),
        );
      default: // Search / Profile: círculo vazado
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 1.6),
          ),
        );
    }
  }
}
