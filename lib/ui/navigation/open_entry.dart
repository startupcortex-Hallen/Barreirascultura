import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../models/catalog_entry.dart';
import '../../models/enums.dart';

void openCatalogEntry(BuildContext context, CatalogEntry entry) {
  switch (entry.type) {
    case ContentType.media:
      context.push('/midia/${entry.id}');
      break;
    case ContentType.entity:
      context.push('/entidade/${entry.id}');
      break;
    case ContentType.project:
      context.push('/projeto/${entry.id}');
      break;
    case ContentType.artist:
      context.push('/artista/${entry.id}');
      break;
    case ContentType.space:
      context.push('/espaco/${entry.id}');
      break;
    case ContentType.event:
      context.push('/evento/${entry.id}');
      break;
  }
}
