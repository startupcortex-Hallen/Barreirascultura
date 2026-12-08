import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../providers/catalog_provider.dart';
import '../../widgets/app_states.dart';
import '../../widgets/category_card.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Áreas culturais')),
      body: catalog.categories.isEmpty
          ? catalog.loading
                ? const Center(child: CircularProgressIndicator())
                : const AppEmptyState(
                    icon: Icons.category_outlined,
                    title: 'A?reas em construAA�o',
                    message: 'As categorias ativas aparecerA�o aqui.',
                  )
          : LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 42) / 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: width / 112,
                  ),
                  itemCount: catalog.categories.length,
                  itemBuilder: (context, index) {
                    final category = catalog.categories[index];
                    return CategoryCard(
                      category: category,
                      width: width,
                      height: 112,
                      onTap: () => context.push('/categoria/${category.id}'),
                    );
                  },
                );
              },
            ),
    );
  }
}
