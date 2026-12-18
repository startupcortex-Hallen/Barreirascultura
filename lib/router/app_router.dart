import 'package:go_router/go_router.dart';

import '../models/cultural_entity.dart';
import '../models/cultural_event.dart';
import '../models/cultural_project.dart';
import '../models/artist.dart';
import '../models/cultural_space.dart';
import '../models/enums.dart';
import '../models/media_item.dart';
import '../providers/auth_provider.dart';
import '../ui/navigation/main_shell.dart';
import '../ui/screens/admin/admin_screen.dart';
import '../ui/screens/artist/artist_detail_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/auth/register_screen.dart';
import '../ui/screens/carnaval/carnaval_photo_screen.dart';
import '../ui/screens/carnaval/carnaval_screen.dart';
import '../ui/screens/catalog/catalog_list_screen.dart';
import '../ui/screens/catalog/categories_screen.dart';
import '../ui/screens/catalog/collection_screen.dart';
import '../ui/screens/category/category_screen.dart';
import '../ui/screens/contribution/artist_form_screen.dart';
import '../ui/screens/contribution/contribution_hub_screen.dart';
import '../ui/screens/contribution/entity_form_screen.dart';
import '../ui/screens/contribution/event_form_screen.dart';
import '../ui/screens/contribution/media_form_screen.dart';
import '../ui/screens/contribution/project_form_screen.dart';
import '../ui/screens/contribution/space_form_screen.dart';
import '../ui/screens/entity/entity_detail_screen.dart';
import '../ui/screens/establishment/establishment_detail_screen.dart';
import '../ui/screens/establishment/establishment_purchase_screen.dart';
import '../ui/screens/event/event_detail_screen.dart';
import '../ui/screens/errors/route_not_found_screen.dart';
import '../ui/screens/event/event_route_screen.dart';
import '../ui/screens/media/media_detail_screen.dart';
import '../ui/screens/project/project_detail_screen.dart';
import '../ui/screens/space/space_detail_screen.dart';

class AppRouter {
  AppRouter._();

  static GoRouter create(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: auth,
      errorBuilder: (context, state) =>
          RouteNotFoundScreen(location: state.uri.toString()),
      redirect: (context, state) {
        final authenticated = auth.isAuthenticated;
        final path = state.uri.path;
        final protected =
            path.startsWith('/contribuir') || path.startsWith('/admin');
        if (!authenticated && protected) {
          return '/login?from=${Uri.encodeComponent(state.uri.toString())}';
        }
        if (authenticated && path.startsWith('/admin/') && !auth.canModerate) {
          return '/admin';
        }
        if (authenticated &&
            path.startsWith('/contribuir/') &&
            !auth.canContribute) {
          return '/contribuir';
        }
        if (authenticated && (path == '/login' || path == '/registro')) {
          final from = state.uri.queryParameters['from'];
          if (from != null && from.isNotEmpty) {
            final decoded = Uri.decodeComponent(from);
            if (decoded.startsWith('/') &&
                !decoded.startsWith('//') &&
                !decoded.contains('\\') &&
                decoded != '/login' &&
                decoded != '/registro') {
              return decoded;
            }
          }
          return '/';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (context, state) => const MainShell()),
        GoRoute(
          path: '/carnaval',
          builder: (context, state) => CarnavalScreen(
            initialDay: int.tryParse(state.uri.queryParameters['dia'] ?? ''),
            initialSection: state.uri.queryParameters['secao'],
          ),
        ),
        GoRoute(
          path: '/carnaval/foto/:id',
          builder: (context, state) =>
              CarnavalPhotoScreen(photoId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/carnaval/estabelecimento/:id',
          builder: (context, state) => EstablishmentDetailScreen(
            establishmentId: state.pathParameters['id'] ?? '',
          ),
        ),
        GoRoute(
          path: '/carnaval/anuncie',
          builder: (context, state) => EstablishmentPurchaseScreen(
            initialName: state.uri.queryParameters['nome'],
            initialCategory: state.uri.queryParameters['categoria'],
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/registro',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/areas',
          builder: (context, state) => const CategoriesScreen(),
        ),
        GoRoute(
          path: '/entidades',
          builder: (context, state) =>
              const CatalogListScreen(type: ContentType.entity),
        ),
        GoRoute(
          path: '/artistas',
          builder: (context, state) =>
              const CatalogListScreen(type: ContentType.artist),
        ),
        GoRoute(
          path: '/projetos',
          builder: (context, state) =>
              const CatalogListScreen(type: ContentType.project),
        ),
        GoRoute(
          path: '/espacos',
          builder: (context, state) =>
              const CatalogListScreen(type: ContentType.space),
        ),
        GoRoute(
          path: '/midias',
          builder: (context, state) =>
              const CatalogListScreen(type: ContentType.media),
        ),
        GoRoute(
          path: '/colecao/:id',
          builder: (context, state) =>
              CollectionScreen(collectionId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/categoria/:id',
          builder: (context, state) =>
              CategoryScreen(categoryId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/entidade/:id',
          builder: (context, state) =>
              EntityDetailScreen(entityId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/projeto/:id',
          builder: (context, state) =>
              ProjectDetailScreen(projectId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/artista/:id',
          builder: (context, state) =>
              ArtistDetailScreen(artistId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/espaco/:id',
          builder: (context, state) =>
              SpaceDetailScreen(spaceId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/midia/:id',
          builder: (context, state) =>
              MediaDetailScreen(mediaId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/evento/:id',
          builder: (context, state) =>
              EventDetailScreen(eventId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/evento/:id/rota',
          builder: (context, state) =>
              EventRouteScreen(eventId: state.pathParameters['id'] ?? ''),
        ),
        GoRoute(
          path: '/contribuir',
          builder: (context, state) => const ContributionHubScreen(),
        ),
        GoRoute(
          path: '/contribuir/entidade',
          builder: (context, state) => EntityFormScreen(
            entity: state.extra is CulturalEntity
                ? state.extra as CulturalEntity
                : null,
          ),
        ),
        GoRoute(
          path: '/contribuir/projeto',
          builder: (context, state) => ProjectFormScreen(
            project: state.extra is CulturalProject
                ? state.extra as CulturalProject
                : null,
          ),
        ),
        GoRoute(
          path: '/contribuir/midia',
          builder: (context, state) => MediaFormScreen(
            media: state.extra is MediaItem ? state.extra as MediaItem : null,
          ),
        ),
        GoRoute(
          path: '/contribuir/espaco',
          builder: (context, state) => SpaceFormScreen(
            space: state.extra is CulturalSpace
                ? state.extra as CulturalSpace
                : null,
          ),
        ),
        GoRoute(
          path: '/contribuir/artista',
          builder: (context, state) => ArtistFormScreen(
            artist: state.extra is CulturalArtist
                ? state.extra as CulturalArtist
                : null,
          ),
        ),
        GoRoute(
          path: '/contribuir/evento',
          builder: (context, state) => EventFormScreen(
            event: state.extra is CulturalEvent
                ? state.extra as CulturalEvent
                : null,
          ),
        ),
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminScreen(),
        ),
        GoRoute(
          path: '/admin/entidade',
          builder: (context, state) => EntityFormScreen(
            entity: state.extra is CulturalEntity
                ? state.extra as CulturalEntity
                : null,
            adminMode: true,
          ),
        ),
        GoRoute(
          path: '/admin/projeto',
          builder: (context, state) => ProjectFormScreen(
            project: state.extra is CulturalProject
                ? state.extra as CulturalProject
                : null,
            adminMode: true,
          ),
        ),
        GoRoute(
          path: '/admin/midia',
          builder: (context, state) => MediaFormScreen(
            media: state.extra is MediaItem ? state.extra as MediaItem : null,
            adminMode: true,
          ),
        ),
        GoRoute(
          path: '/admin/espaco',
          builder: (context, state) => SpaceFormScreen(
            space: state.extra is CulturalSpace
                ? state.extra as CulturalSpace
                : null,
            adminMode: true,
          ),
        ),
        GoRoute(
          path: '/admin/artista',
          builder: (context, state) => ArtistFormScreen(
            artist: state.extra is CulturalArtist
                ? state.extra as CulturalArtist
                : null,
            adminMode: true,
          ),
        ),
        GoRoute(
          path: '/admin/evento',
          builder: (context, state) => EventFormScreen(
            event: state.extra is CulturalEvent
                ? state.extra as CulturalEvent
                : null,
            adminMode: true,
          ),
        ),
      ],
    );
  }
}
