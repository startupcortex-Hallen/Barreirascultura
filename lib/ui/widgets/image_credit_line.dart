import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';

class ImageCreditLine extends StatelessWidget {
  const ImageCreditLine({
    super.key,
    this.credit,
    this.sourceUrl,
    this.align = TextAlign.start,
  });

  final String? credit;
  final String? sourceUrl;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    if (credit == null || credit!.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    final source = sourceUrl?.trim();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        alignment: align == TextAlign.center
            ? WrapAlignment.center
            : WrapAlignment.start,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Foto: $credit',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.hint,
                  fontSize: 9,
                ),
          ),
          if (source != null && source.isNotEmpty)
            TextButton(
              onPressed: () {
                final uri = Uri.tryParse(source);
                if (uri != null) {
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Ver fonte',
                style: TextStyle(
                  color: AppColors.brandGreenLight,
                  fontSize: 9,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
