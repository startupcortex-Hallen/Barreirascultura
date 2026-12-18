enum CarnavalEventKind {
  abertura,
  cortejo,
  palco,
  bloco,
  cultural,
  inclusao,
  encerramento,
}

class CarnavalEvent {
  const CarnavalEvent({
    required this.time,
    required this.title,
    required this.description,
    required this.location,
    required this.attractions,
    required this.kind,
    this.imageUrl,
    this.imageAsset,
    this.imageCredit,
    this.highlight = false,
    this.aConfirmar = false,
  });

  final String time;
  final String title;
  final String description;
  final String location;
  final String attractions;
  final CarnavalEventKind kind;
  final String? imageUrl;
  final String? imageAsset;
  final String? imageCredit;
  final bool highlight;
  final bool aConfirmar;

  bool get hasImage =>
      (imageUrl?.isNotEmpty ?? false) || (imageAsset?.isNotEmpty ?? false);
}

class CarnavalDay {
  const CarnavalDay({
    required this.day,
    required this.weekday,
    required this.title,
    required this.events,
    this.aConfirmar = false,
  });

  final int day;
  final String weekday;
  final String title;
  final List<CarnavalEvent> events;
  final bool aConfirmar;

  String get shortDate => day.toString().padLeft(2, '0');
}

class CarnavalBlock {
  const CarnavalBlock({required this.name, this.note = 'Bloco anunciado'});

  final String name;
  final String note;
}

class CarnavalPhoto {
  const CarnavalPhoto({
    required this.title,
    required this.caption,
    required this.image,
    required this.credit,
    required this.sourceUrl,
  });

  final String title;
  final String caption;
  final String image;
  final String credit;
  final String sourceUrl;

  bool get isAsset => !image.startsWith('http');
}

class CarnavalCoveragePhoto {
  const CarnavalCoveragePhoto({
    required this.id,
    required this.day,
    required this.title,
    required this.caption,
    required this.image,
    required this.credit,
    required this.poloName,
  });

  final String id;
  final int day;
  final String title;
  final String caption;
  final String image;
  final String credit;
  final String poloName;

  bool get isAsset => !image.startsWith('http');
}

class CarnavalEstablishment {
  const CarnavalEstablishment({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.editorial,
    required this.address,
    required this.neighborhood,
    required this.lat,
    required this.lng,
    required this.image,
    required this.hours,
    required this.services,
    this.tag = 'Aberto',
    this.featured = false,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String editorial;
  final String address;
  final String neighborhood;
  final double lat;
  final double lng;
  final String image;
  final String hours;
  final List<String> services;
  final String tag;
  final bool featured;

  String get location => '$neighborhood • Barreiras';
  bool get hasPhotoService => services.any(
    (service) =>
        service.toLowerCase().contains('foto') ||
        service.toLowerCase().contains('qr'),
  );
}

class CarnavalSponsor {
  const CarnavalSponsor({required this.name, required this.role});

  final String name;
  final String role;
}

class CarnavalPolo {
  const CarnavalPolo({
    required this.name,
    required this.kicker,
    required this.description,
    required this.location,
    required this.mapUrl,
    required this.imageUrl,
    required this.credit,
  });

  final String name;
  final String kicker;
  final String description;
  final String location;
  final String mapUrl;
  final String imageUrl;
  final String credit;
}
