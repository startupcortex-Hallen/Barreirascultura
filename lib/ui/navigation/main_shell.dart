import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/carnaval_colors.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/navigation_provider.dart';
import '../screens/archive/archive_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/profile/profile_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final navigation = context.watch<NavigationProvider>();
    final auth = context.watch<AuthProvider>();
    final screens = [
      const HomeScreen(),
      const ExploreScreen(),
      const MapScreen(),
      const ArchiveScreen(),
      ProfileScreen(key: ValueKey(auth.profile?.id ?? 'guest')),
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBody: true,
      body: IndexedStack(index: navigation.index, children: screens),
      bottomNavigationBar: _BottomBar(
        currentIndex: navigation.index,
        onTap: (index) {
          if (index == 4 && !auth.isAuthenticated) {
            context.read<NavigationProvider>().goToTab(index);
            return;
          }
          context.read<NavigationProvider>().goToTab(index);
        },
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isCarnaval = context.select<ThemeProvider, bool>(
      (provider) => provider.isCarnaval,
    );
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    const items = [
      (Icons.home_outlined, Icons.home_rounded, 'Inicio'),
      (Icons.explore_outlined, Icons.explore_rounded, 'Explorar'),
      (Icons.storefront_outlined, Icons.storefront_rounded, 'Comércio'),
      (Icons.video_library_outlined, Icons.video_library_rounded, 'Acervo'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Perfil'),
    ];
    return Padding(
      padding: EdgeInsets.fromLTRB(14, 0, 14, 10 + bottomInset),
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          gradient: AppColors.menuGradient,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isCarnaval
                ? CarnavalColors.gold.withValues(alpha: 0.32)
                : Colors.white.withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: isCarnaval
                  ? CarnavalColors.magenta.withValues(alpha: 0.35)
                  : AppColors.brandBlueDeep.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final item = items[index];
            final selected = index == currentIndex;
            return Expanded(
              child: InkWell(
                onTap: () => onTap(index),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: selected && isCarnaval
                        ? [
                            BoxShadow(
                              color: CarnavalColors.gold.withValues(
                                alpha: 0.38,
                              ),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? item.$2 : item.$1,
                        size: selected ? 22 : 20,
                        color: selected
                            ? AppColors.brandBlueDeep
                            : Colors.white70,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: selected
                              ? AppColors.brandBlueDeep
                              : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
