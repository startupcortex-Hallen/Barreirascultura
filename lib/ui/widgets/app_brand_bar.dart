import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/navigation_provider.dart';
import 'brand_logo.dart';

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
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.viewPaddingOf(context).top + 8,
        8,
        8,
      ),
      decoration: transparent
          ? null
          : const BoxDecoration(
              color: AppColors.brandBlueDeep,
              border: Border(
                bottom: BorderSide(color: Color(0x33FFFFFF)),
              ),
            ),
      child: Row(
        children: [
          const BrandLogo(size: 46, showName: true, onBlue: true),
          const Spacer(),
          IconButton(
            onPressed:
                onSearch ?? () => context.read<NavigationProvider>().goToTab(1),
            icon: const Icon(
              Icons.search_rounded,
              color: Colors.white,
            ),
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
