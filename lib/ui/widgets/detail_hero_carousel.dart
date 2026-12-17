import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'smart_image.dart';

class DetailHeroCarousel extends StatefulWidget {
  const DetailHeroCarousel({
    super.key,
    required this.images,
    this.badge,
    this.fallbackIcon = Icons.photo_library_outlined,
    this.aspectRatio = 16 / 10,
  });

  final List<String> images;
  final String? badge;
  final IconData fallbackIcon;
  final double aspectRatio;

  @override
  State<DetailHeroCarousel> createState() => _DetailHeroCarouselState();
}

class _DetailHeroCarouselState extends State<DetailHeroCarousel> {
  final _controller = PageController();
  Timer? _timer;
  int _index = 0;

  List<String> get _images {
    final seen = <String>{};
    return widget.images
        .where((url) => url.trim().isNotEmpty)
        .where((url) => seen.add(url.trim()))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant DetailHeroCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.images.join('|') != widget.images.join('|')) {
      _index = 0;
      if (_controller.hasClients) _controller.jumpToPage(0);
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (_images.length < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_index + 1) % _images.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = _images;
    return AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          color: Theme.of(context).colorScheme.surface,
          child: images.isEmpty
              ? Center(
                  child: Icon(
                    widget.fallbackIcon,
                    size: 46,
                    color: AppColors.hint,
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    PageView.builder(
                      controller: _controller,
                      itemCount: images.length,
                      onPageChanged: (index) => setState(() => _index = index),
                      itemBuilder: (context, index) => SmartImage(
                        url: images[index],
                        fallbackIcon: widget.fallbackIcon,
                      ),
                    ),
                    if (widget.badge != null && widget.badge!.isNotEmpty)
                      Positioned(
                        left: 12,
                        top: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.overlay.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.badge!.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    if (images.length > 1)
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Row(
                          children: List.generate(images.length, (index) {
                            final active = index == _index;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              width: active ? 18 : 6,
                              height: 6,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: BoxDecoration(
                                color: active
                                    ? AppColors.brandGreenSoft
                                    : Colors.white.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            );
                          }),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
