import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/carnaval_colors.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/theme_provider.dart';
import 'brand_logo.dart';
import 'theme_mode_sheet.dart';

class AppBrandBar extends StatelessWidget {
  const AppBrandBar({
    super.key,
    this.onSearch,
    this.transparent = false,
    this.showAdmin = false,
  });

  final VoidCallback? onSearch;
  final bool transparent;
  final bool showAdmin;

  @override
  Widget build(BuildContext context) {
    final isCarnaval = context.select<ThemeProvider, bool>(
      (provider) => provider.isCarnaval,
    );
    return Container(
      decoration: transparent
          ? null
          : BoxDecoration(
              color: isCarnaval ? null : AppColors.brandBlueDeep,
              gradient: isCarnaval
                  ? const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF100514),
                        Color(0xFF2B0C3A),
                        Color(0xFF4A0F32),
                      ],
                    )
                  : null,
              border: Border(
                bottom: BorderSide(
                  color: isCarnaval
                      ? CarnavalColors.gold.withValues(alpha: 0.38)
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.viewPaddingOf(context).top + 8,
              8,
              8,
            ),
            child: Row(
              children: [
                const BrandLogo(size: 46, showName: true, onBlue: true),
                const Spacer(),
                const ThemeToggleButton(),
                IconButton(
                  onPressed:
                      onSearch ??
                      () => context.read<NavigationProvider>().goToTab(1),
                  icon: const Icon(Icons.search_rounded, color: Colors.white),
                  tooltip: 'Pesquisar',
                ),
                if (showAdmin)
                  IconButton(
                    onPressed: () => context.push('/admin'),
                    icon: Icon(
                      Icons.dashboard_customize_outlined,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                    tooltip: 'Painel administrativo',
                  ),
              ],
            ),
          ),
          if (!transparent && isCarnaval) const _CarnivalRibbon(),
        ],
      ),
    );
  }
}

class _CarnivalRibbon extends StatefulWidget {
  const _CarnivalRibbon();

  @override
  State<_CarnivalRibbon> createState() => _CarnivalRibbonState();
}

class _CarnivalRibbonState extends State<_CarnivalRibbon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.6 + t * 3.2, 0),
                end: Alignment(-0.6 + t * 3.2, 0),
                colors: const [
                  CarnavalColors.magenta,
                  CarnavalColors.orange,
                  CarnavalColors.gold,
                  CarnavalColors.teal,
                  CarnavalColors.magenta,
                ],
                stops: const [0, 0.28, 0.5, 0.72, 1],
              ),
            ),
          );
        },
      ),
    );
  }
}

class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Buscar entidades, projetos, artistas, videos...',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged?.call('');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
      ),
    );
  }
}
