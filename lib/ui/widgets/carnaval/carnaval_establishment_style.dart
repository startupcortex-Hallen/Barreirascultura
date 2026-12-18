import 'package:flutter/material.dart';

import '../../../core/theme/carnaval_colors.dart';

class CarnivalEstablishmentStyle {
  CarnivalEstablishmentStyle._();

  static IconData iconFor(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('compra')) return Icons.storefront_rounded;
    if (normalized.contains('artesan')) return Icons.palette_rounded;
    if (normalized.contains('bar') || normalized.contains('restaur')) {
      return Icons.restaurant_rounded;
    }
    if (normalized.contains('servi')) return Icons.local_pharmacy_rounded;
    if (normalized.contains('cafe') || normalized.contains('cafet')) {
      return Icons.local_cafe_rounded;
    }
    if (normalized.contains('foto') || normalized.contains('qr')) {
      return Icons.qr_code_2_rounded;
    }
    return Icons.store_rounded;
  }

  static List<Color> colorsFor(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('compra')) {
      return const [CarnavalColors.magenta, CarnavalColors.orange];
    }
    if (normalized.contains('artesan')) {
      return const [CarnavalColors.gold, CarnavalColors.orange];
    }
    if (normalized.contains('bar') || normalized.contains('restaur')) {
      return const [CarnavalColors.orange, CarnavalColors.magenta];
    }
    if (normalized.contains('servi')) {
      return const [CarnavalColors.teal, Color(0xFF2FB7FF)];
    }
    if (normalized.contains('cafe') || normalized.contains('cafet')) {
      return const [Color(0xFFFFB35C), CarnavalColors.orange];
    }
    if (normalized.contains('foto') || normalized.contains('qr')) {
      return const [CarnavalColors.gold, CarnavalColors.teal];
    }
    return const [CarnavalColors.magenta, CarnavalColors.orange];
  }

  static IconData serviceIcon(String service) {
    final normalized = service.toLowerCase();
    if (normalized.contains('pix')) return Icons.pix_rounded;
    if (normalized.contains('cart')) return Icons.credit_card_rounded;
    if (normalized.contains('wi-fi') || normalized.contains('wifi')) {
      return Icons.wifi_rounded;
    }
    if (normalized.contains('banheiro')) return Icons.wc_rounded;
    if (normalized.contains('delivery') || normalized.contains('entrega')) {
      return Icons.delivery_dining_rounded;
    }
    if (normalized.contains('pet')) return Icons.pets_rounded;
    if (normalized.contains('caf')) return Icons.local_cafe_rounded;
    if (normalized.contains('água') || normalized.contains('agua')) {
      return Icons.water_drop_rounded;
    }
    if (normalized.contains('protetor')) return Icons.wb_sunny_rounded;
    if (normalized.contains('foto') || normalized.contains('qr')) {
      return Icons.qr_code_2_rounded;
    }
    if (normalized.contains('download')) return Icons.download_rounded;
    if (normalized.contains('impress')) return Icons.print_rounded;
    if (normalized.contains('dinheiro')) return Icons.payments_rounded;
    if (normalized.contains('encomenda')) return Icons.inventory_2_rounded;
    if (normalized.contains('logo')) return Icons.auto_awesome_rounded;
    if (normalized.contains('sacola') ||
        normalized.contains('provador') ||
        normalized.contains('vitrine') ||
        normalized.contains('embalagem')) {
      return Icons.shopping_bag_rounded;
    }
    return Icons.check_circle_outline_rounded;
  }
}
