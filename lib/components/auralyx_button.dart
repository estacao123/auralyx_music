import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AuralyxButtonStyle { primary, outline }

/// Botões do Design System: "Criar Conta" (primary) e "Login" (outline).
class AuralyxButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AuralyxButtonStyle style;
  final double height;

  const AuralyxButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AuralyxButtonStyle.primary,
    this.height = 46,
  });

  @override
  State<AuralyxButton> createState() => _AuralyxButtonState();
}

class _AuralyxButtonState extends State<AuralyxButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final primary = widget.style == AuralyxButtonStyle.primary;
    final enabled = widget.onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                widget.onPressed!();
              }
            : null,
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: Container(
            width: double.infinity,
            height: widget.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: primary ? AuralyxColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: primary ? null : Border.all(color: AuralyxColors.border),
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                color: primary ? AuralyxColors.voidBlack : AuralyxColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
