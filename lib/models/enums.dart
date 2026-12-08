enum UserRole {
  admin('admin', 'Administrador'),
  moderator('moderator', 'Moderador'),
  entityManager('entity_manager', 'Gestor de entidade'),
  contributor('contributor', 'Colaborador'),
  user('user', 'Visitante');

  const UserRole(this.wire, this.label);

  final String wire;
  final String label;

  static UserRole fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return UserRole.values.firstWhere(
      (role) => role.wire == text,
      orElse: () => UserRole.user,
    );
  }

  bool get isAdmin => this == UserRole.admin;
  bool get canModerate => this == UserRole.admin || this == UserRole.moderator;
  bool get canManageContent => canModerate || this == UserRole.entityManager;
  bool get canContribute =>
      canManageContent || this == UserRole.contributor;
}

enum ContentStatus {
  draft('draft', 'Rascunho'),
  pending('pending', 'Aguardando moderacao'),
  approved('approved', 'Publicado'),
  rejected('rejected', 'Rejeitado'),
  archived('archived', 'Arquivado');

  const ContentStatus(this.wire, this.label);

  final String wire;
  final String label;

  static ContentStatus fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return ContentStatus.values.firstWhere(
      (status) => status.wire == text,
      orElse: () => ContentStatus.pending,
    );
  }

  bool get isPublic => this == ContentStatus.approved;
  bool get isPending => this == ContentStatus.pending;
}

enum MediaKind {
  video('video', 'Video', 'video'),
  photo('photo', 'Fotografia', 'photo'),
  interview('interview', 'Entrevista', 'interview'),
  documentary('documentary', 'Documentario', 'documentary'),
  audio('audio', 'Audio', 'audio'),
  document('document', 'Documento', 'document'),
  historic('historic', 'Registro historico', 'historic');

  const MediaKind(this.wire, this.label, this.iconKey);

  final String wire;
  final String label;
  final String iconKey;

  static MediaKind fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return MediaKind.values.firstWhere(
      (kind) => kind.wire == text,
      orElse: () => MediaKind.video,
    );
  }

  bool get isPlayable =>
      this == MediaKind.video ||
      this == MediaKind.interview ||
      this == MediaKind.documentary;
}

enum MediaVisibility {
  public('public', 'Publico'),
  unlisted('unlisted', 'Nao listado'),
  private('private', 'Privado');

  const MediaVisibility(this.wire, this.label);

  final String wire;
  final String label;

  static MediaVisibility fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return MediaVisibility.values.firstWhere(
      (visibility) => visibility.wire == text,
      orElse: () => MediaVisibility.public,
    );
  }
}

enum CollectionType {
  hero('hero', 'Destaque principal'),
  rail('rail', 'Fileira'),
  category('category', 'Categoria'),
  historic('historic', 'Memoria');

  const CollectionType(this.wire, this.label);

  final String wire;
  final String label;

  static CollectionType fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return CollectionType.values.firstWhere(
      (type) => type.wire == text,
      orElse: () => CollectionType.rail,
    );
  }
}

enum HomeSectionType {
  hero('hero', 'Banner principal'),
  mediaRail('media_rail', 'Fileira de midias'),
  entityRail('entity_rail', 'Fileira de entidades'),
  artistRail('artist_rail', 'Fileira de artistas'),
  projectRail('project_rail', 'Fileira de projetos'),
  spaceRail('space_rail', 'Fileira de espacos'),
  categoryRail('category_rail', 'Fileira de categorias'),
  editorial('editorial', 'Chamada cultural');

  const HomeSectionType(this.wire, this.label);

  final String wire;
  final String label;

  static HomeSectionType fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return HomeSectionType.values.firstWhere(
      (type) => type.wire == text,
      orElse: () => HomeSectionType.mediaRail,
    );
  }
}

enum ContentType {
  media('media', 'Midia'),
  entity('entity', 'Entidade'),
  project('project', 'Projeto'),
  artist('artist', 'Artista'),
  space('space', 'Espaco cultural'),
  event('event', 'Evento');

  const ContentType(this.wire, this.label);

  final String wire;
  final String label;

  static ContentType fromWire(dynamic value) {
    final text = value?.toString().toLowerCase();
    return ContentType.values.firstWhere(
      (type) => type.wire == text,
      orElse: () => ContentType.media,
    );
  }
}
