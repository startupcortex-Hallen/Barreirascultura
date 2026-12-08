import 'package:flutter/material.dart';

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.iconKey,
    this.size = 20,
    this.color,
  });

  final String iconKey;
  final double size;
  final Color? color;

  static IconData iconFor(String key) {
    switch (key.toLowerCase()) {
      case 'book':
      case 'literatura':
        return Icons.menu_book_rounded;
      case 'capoeira':
        return Icons.sports_martial_arts_rounded;
      case 'hiphop':
        return Icons.music_note_rounded;
      case 'mic':
      case 'batalhas':
        return Icons.mic_rounded;
      case 'skate':
        return Icons.skateboarding_rounded;
      case 'patins':
        return Icons.roller_skating_rounded;
      case 'music':
      case 'musica':
        return Icons.queue_music_rounded;
      case 'palette':
      case 'artes':
        return Icons.palette_rounded;
      case 'heritage':
      case 'memoria':
        return Icons.account_balance_rounded;
      case 'theater':
      case 'teatro':
        return Icons.theater_comedy_rounded;
      default:
        return Icons.museum_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Icon(iconFor(iconKey), size: size, color: color ?? Colors.white);
  }
}
