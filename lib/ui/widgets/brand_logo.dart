import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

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
    final logo = Container(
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
    if (!showName) return logo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        logo,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'BARREIRAS',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                    color: onBlue ? AppColors.brandWhite : AppColors.primaryText,
                  ),
            ),
            Text(
              'CULTURA',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4.8,
                    color: onBlue
                        ? const Color(0xFF90CAF9)
                        : AppColors.brandGreenLight,
                  ),
            ),
            if (showTagline)
              Text(
                'Acervo cultural vivo',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: onBlue
                          ? Colors.white70
                          : AppColors.secondaryText,
                      fontSize: 9,
                    ),
              ),
          ],
        ),
      ],
    );
  }
}
