import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/carnaval_colors.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 40,
    this.showName = false,
    this.showTagline = false,
    this.onBlue = false,
  });

  final double size;
  final bool showName;
  final bool showTagline;
  final bool onBlue;

  @override
  Widget build(BuildContext context) {
    final carnaval = Theme.of(context).brightness == Brightness.dark;
    if (!showName) {
      if (carnaval) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            border: Border.all(
              color: CarnavalColors.gold.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: CarnavalColors.magenta.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/branding/logo_carnaval.png',
            fit: BoxFit.cover,
            semanticLabel: 'Barreiras Cultura',
            errorBuilder: (_, _, _) =>
                Icon(Icons.public_rounded, color: AppColors.brandWhite),
          ),
        );
      }
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.28),
          border: Border.all(
            color: onBlue
                ? Colors.white.withValues(alpha: 0.24)
                : AppColors.primary.withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/branding/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Icon(
            Icons.public_rounded,
            color: onBlue ? AppColors.brandWhite : AppColors.brandBlue,
          ),
        ),
      );
    }

    final wordmark = carnaval
        ? Image.asset(
            'assets/branding/logo_wordmark_carnaval.png',
            height: size * 0.92,
            fit: BoxFit.contain,
            semanticLabel: 'Barreiras Cultura',
            errorBuilder: (_, _, _) => Text(
              'BARREIRAS CULTURA',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.2,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
              ),
            ),
          )
        : Container(
            padding: EdgeInsets.symmetric(
              horizontal: size * 0.12,
              vertical: size * 0.14,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(size * 0.18),
              border: Border.all(
                color: onBlue
                    ? Colors.white.withValues(alpha: 0.4)
                    : AppColors.outline,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandBlueDeep.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Image.asset(
              'assets/branding/logo_wordmark.png',
              height: size * 0.68,
              fit: BoxFit.contain,
              semanticLabel: 'Barreiras Cultura',
              errorBuilder: (_, _, _) => Text(
                'BARREIRAS CULTURA',
                style: TextStyle(
                  color: AppColors.brandBlueDeep,
                  fontSize: size * 0.12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          );

    if (!showTagline) return wordmark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wordmark,
        SizedBox(height: size * 0.12),
        Text(
          'Acervo cultural vivo de Barreiras',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: carnaval || onBlue
                ? Colors.white70
                : AppColors.secondaryText,
            fontSize: 10,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
