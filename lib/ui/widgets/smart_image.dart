import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class SmartImage extends StatelessWidget {
  const SmartImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.landscape_outlined,
    this.alignment = Alignment.center,
  });

  final String? url;
  final BoxFit fit;
  final IconData fallbackIcon;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final address = url?.trim();
    if (address == null || address.isEmpty) return _fallback();
    if (address.startsWith('assets/')) {
      return Image.asset(
        address,
        fit: fit,
        alignment: alignment,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    return CachedNetworkImage(
      imageUrl: address,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 240),
      placeholder: (_, _) => Container(
        color: AppColors.surfaceVariant,
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorWidget: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandBlueDeep, AppColors.brandBlue],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(fallbackIcon, color: AppColors.brandWhite, size: 34),
    );
  }
}
