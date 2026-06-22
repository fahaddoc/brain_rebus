import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class HintButton extends StatelessWidget {
  const HintButton({
    super.key,
    required this.hintsUsed,
    required this.onPressed,
  });

  final int hintsUsed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = hintsUsed < 2;
    final label = hintsUsed == 0
        ? 'Hint · 10'
        : hintsUsed == 1
            ? 'Hint · 20'
            : 'No hints';

    return _GameSecondaryButton(
      label: label,
      icon: Icons.lightbulb_rounded,
      enabled: enabled,
      onPressed: onPressed,
      accentColor: AppTheme.yellowDark,
    );
  }
}

class SkipButton extends StatelessWidget {
  const SkipButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _GameSecondaryButton(
      label: 'Skip',
      icon: Icons.skip_next_rounded,
      enabled: true,
      onPressed: onPressed,
      accentColor: AppTheme.textSecondary,
    );
  }
}

class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryLight, AppTheme.primary, AppTheme.primaryDark],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x667C3AED), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 26),
            SizedBox(width: 8),
            Text(
              'SUBMIT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GameSecondaryButton extends StatelessWidget {
  const _GameSecondaryButton({
    required this.label,
    required this.icon,
    required this.enabled,
    required this.onPressed,
    required this.accentColor,
  });

  final String label;
  final IconData icon;
  final bool enabled;
  final VoidCallback onPressed;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 200),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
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
