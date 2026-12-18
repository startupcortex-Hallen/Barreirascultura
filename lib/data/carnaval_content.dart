import '../models/carnaval.dart';

const String carnavalOfficialSourceUrl =
    'https://barreiras.ba.gov.br/barreiras-folia-2027-tera-programacao-concentrada-no-centro-historico-da-cidade/';
const String carnavalTributeSourceUrl =
    'https://barreiras.ba.gov.br/nota-de-pesar-pelo-falecimento-do-carnavalesco-bene-setenta/';
const String carnavalOfficialLabel =
    'Anúncio oficial • Prefeitura de Barreiras';
const String carnavalLastUpdated = '10/12/2026';

const String carnavalHeroImage =
    'https://rudmeztnxsxipmfytuem.supabase.co/storage/v1/object/public/cultura-media/seed/carnaval_raparigas_1_banner.jpg';
const String carnavalHeroCredit =
    'Bloco As Raparigas • Turismo Bahia / Ronaldo Carvalho • CC BY-SA 2.0';

const String carnavalSecondaryImage =
    'https://rudmeztnxsxipmfytuem.supabase.co/storage/v1/object/public/cultura-media/seed/carnaval_raparigas_2_banner.jpg';
const String carnavalSecondaryCredit =
    'Carnaval de Barreiras • Turismo Bahia / Ronaldo Carvalho • CC BY-SA 2.0';

const String carnavalCenterImage =
    'https://rudmeztnxsxipmfytuem.supabase.co/storage/v1/object/public/cultura-media/seed/barreiras_centro_banner.jpg';
const String carnavalCaisImage =
    'https://rudmeztnxsxipmfytuem.supabase.co/storage/v1/object/public/cultura-media/seed/cais_panorama_banner.jpg';
const String carnavalCatedralImage =
    'https://rudmeztnxsxipmfytuem.supabase.co/storage/v1/object/public/cultura-media/seed/catedral_barreiras_banner.jpg';

const List<CarnavalBlock> carnavalBlocks = [
  CarnavalBlock(name: 'Allanbick'),
  CarnavalBlock(name: 'Pilek'),
  CarnavalBlock(name: 'Universitários'),
  CarnavalBlock(name: 'Nigrinhas'),
  CarnavalBlock(name: 'Bloco da Rôla', note: 'Tradição desde os anos 1960'),
  CarnavalBlock(name: 'Príncipes e Princesas'),
  CarnavalBlock(name: 'Happy Kids'),
  CarnavalBlock(name: 'Gatto'),
  CarnavalBlock(name: 'Beijou Pegou'),
  CarnavalBlock(name: 'Tio Emílio'),
];

const List<CarnavalDay> carnavalDays = [
  CarnavalDay(
    day: 5,
    weekday: 'SEX',
    title: 'Abertura do Carnaval Cultural',
    events: [
      CarnavalEvent(
        time: '16h',
        title: 'Centro Histórico em festa',
        description:
            'Recepção aos foliões, ativação dos polos culturais e abertura oficial do circuito no coração da cidade.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Blocos tradicionais e artistas locais',
        kind: CarnavalEventKind.abertura,
        imageUrl: carnavalSecondaryImage,
        imageCredit: carnavalSecondaryCredit,
        highlight: true,
      ),
      CarnavalEvent(
        time: '18h',
        title: 'Encontro de Blocos Tradicionais',
        description:
            'Os blocos anunciados no encontro com a Prefeitura se apresentam e convidam a cidade para o cortejo de abertura.',
        location: 'Centro Histórico',
        attractions: 'Allanbick, Pilek, Universitários, Nigrinhas e convidados',
        kind: CarnavalEventKind.cortejo,
        imageAsset: 'assets/carnaval/encontro_blocos_01.jpg',
        imageCredit: 'Dircom/PMB • Prefeitura de Barreiras',
        highlight: true,
      ),
      CarnavalEvent(
        time: '20h',
        title: 'Noite de axé e cultura baiana',
        description:
            'Shows e performances no palco principal do circuito, com a energia da música baiana e participações locais.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Atrações a confirmar',
        kind: CarnavalEventKind.palco,
        imageUrl: carnavalHeroImage,
        imageCredit: carnavalHeroCredit,
      ),
    ],
  ),
  CarnavalDay(
    day: 6,
    weekday: 'SÁB',
    title: 'Blocos, cores e cortejos',
    events: [
      CarnavalEvent(
        time: '15h',
        title: 'Cortejo pelos casarões',
        description:
            'Blocos tradicionais percorrem o Centro Histórico em um cortejo que celebra a memória e a alegria do Folia.',
        location: 'Centro Histórico',
        attractions: 'Bloco da Rôla, Gatto, Beijou Pegou e Tio Emílio',
        kind: CarnavalEventKind.cortejo,
        imageAsset: 'assets/carnaval/encontro_blocos_02.jpg',
        imageCredit: 'Dircom/PMB • Prefeitura de Barreiras',
        highlight: true,
      ),
      CarnavalEvent(
        time: '18h',
        title: 'Carnaval Cultural: encontros e saberes',
        description:
            'Rodas de conversa, oficinas, artesanato e apresentações que aproximam a cultura popular do público.',
        location: 'Centro Histórico',
        attractions: 'Mestres, coletivos e artistas locais',
        kind: CarnavalEventKind.cultural,
        imageUrl: carnavalCaisImage,
        imageCredit: 'Wesley Melo • CC BY-SA 4.0',
      ),
      CarnavalEvent(
        time: '21h',
        title: 'Palco Zé de Hermes',
        description:
            'Axé, samba e pagode para dançar até tarde no principal circuito do Barreiras Folia 2027.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Atrações musicais a confirmar',
        kind: CarnavalEventKind.palco,
        imageUrl: carnavalHeroImage,
        imageCredit: carnavalHeroCredit,
      ),
    ],
  ),
  CarnavalDay(
    day: 7,
    weekday: 'DOM',
    title: 'Folia para todas as idades',
    events: [
      CarnavalEvent(
        time: '15h',
        title: 'Folia da inclusão',
        description:
            'Blocos infantis, atividades acessíveis e programação para as famílias ocuparem o Centro Histórico com segurança.',
        location: 'Centro Histórico',
        attractions: 'Happy Kids, Príncipes e Princesas e convidados',
        kind: CarnavalEventKind.inclusao,
        imageAsset: 'assets/carnaval/encontro_blocos_03.jpg',
        imageCredit: 'Dircom/PMB • Prefeitura de Barreiras',
        highlight: true,
      ),
      CarnavalEvent(
        time: '18h',
        title: 'Desfile dos blocos culturais',
        description:
            'Os blocos tradicionais e culturais se encontram no circuito para uma apresentação conjunta.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Blocos anunciados do Carnaval Cultural',
        kind: CarnavalEventKind.bloco,
        imageUrl: carnavalSecondaryImage,
        imageCredit: carnavalSecondaryCredit,
      ),
      CarnavalEvent(
        time: '21h',
        title: 'Noite das vozes de Barreiras',
        description:
            'Artistas da terra sobem ao palco para mostrar a força da música e da cultura do oeste baiano.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Artistas locais a confirmar',
        kind: CarnavalEventKind.palco,
        imageUrl: carnavalCatedralImage,
        imageCredit: 'Wesley Melo • CC BY-SA 4.0',
      ),
    ],
  ),
  CarnavalDay(
    day: 8,
    weekday: 'SEG',
    title: 'Ritmo, encontro e memória',
    events: [
      CarnavalEvent(
        time: '16h',
        title: 'Folia de rua',
        description:
            'Blocos tradicionais e foliões espontâneos tomam as ruas do Centro Histórico em clima de encontro.',
        location: 'Centro Histórico',
        attractions: 'Blocos tradicionais e convidados',
        kind: CarnavalEventKind.cortejo,
        imageUrl: carnavalHeroImage,
        imageCredit: carnavalHeroCredit,
      ),
      CarnavalEvent(
        time: '19h',
        title: 'Percussão e dança popular',
        description:
            'Percussionistas, capoeiristas e grupos de dança se encontram em uma noite dedicada aos ritmos da Bahia.',
        location: 'Centro Histórico',
        attractions: 'Grupos culturais de Barreiras',
        kind: CarnavalEventKind.cultural,
        imageUrl: carnavalCaisImage,
        imageCredit: 'Wesley Melo • CC BY-SA 4.0',
      ),
      CarnavalEvent(
        time: '21h',
        title: 'Palco principal',
        description:
            'Shows, participações especiais e a energia do público no circuito oficial do Folia.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Programação em atualização',
        kind: CarnavalEventKind.palco,
        imageUrl: carnavalSecondaryImage,
        imageCredit: carnavalSecondaryCredit,
      ),
    ],
  ),
  CarnavalDay(
    day: 9,
    weekday: 'TER',
    title: 'Grande encontro de blocos',
    events: [
      CarnavalEvent(
        time: '16h',
        title: 'Tarde de blocos no circuito',
        description:
            'Último dia oficial do Barreiras Folia 2027 começa com os blocos ocupando o Centro Histórico.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Todos os blocos anunciados',
        kind: CarnavalEventKind.bloco,
        imageAsset: 'assets/carnaval/encontro_blocos_01.jpg',
        imageCredit: 'Dircom/PMB • Prefeitura de Barreiras',
      ),
      CarnavalEvent(
        time: '19h',
        title: 'Grande Encontro de Blocos',
        description:
            'Cortejo conjunto e apresentação dos blocos tradicionais, infantis e culturais no coração da cidade.',
        location: 'Centro Histórico',
        attractions: 'Blocos do Carnaval Cultural de Barreiras',
        kind: CarnavalEventKind.cortejo,
        imageUrl: carnavalSecondaryImage,
        imageCredit: carnavalSecondaryCredit,
        highlight: true,
      ),
      CarnavalEvent(
        time: '22h',
        title: 'Encerramento oficial',
        description:
            'A despedida do Folia 2027 celebra a cultura local, os encontros e a memória do Carnaval de Barreiras.',
        location: 'Circuito Zé de Hermes',
        attractions: 'Atrações a confirmar',
        kind: CarnavalEventKind.encerramento,
        imageUrl: carnavalHeroImage,
        imageCredit: carnavalHeroCredit,
        highlight: true,
      ),
    ],
  ),
  CarnavalDay(
    day: 10,
    weekday: 'QUA',
    title: 'Despedida do Folia',
    aConfirmar: true,
    events: [
      CarnavalEvent(
        time: 'A definir',
        title: 'Quarta-feira de Cinzas',
        description:
            'A Prefeitura confirmou a programação oficial entre 5 e 9 de fevereiro. O dia 10 aparece aqui como despedida cultural, sujeito a confirmação.',
        location: 'Centro Histórico',
        attractions: 'Programação a confirmar',
        kind: CarnavalEventKind.encerramento,
        imageAsset: 'assets/carnaval/encontro_blocos_03.jpg',
        imageCredit: 'Dircom/PMB • Prefeitura de Barreiras',
        aConfirmar: true,
      ),
    ],
  ),
];

const List<CarnavalPhoto> carnavalPhotos = [
  CarnavalPhoto(
    title: 'Bloco As Raparigas',
    caption: 'Carnaval de Barreiras, cores e foliões',
    image: carnavalHeroImage,
    credit: carnavalHeroCredit,
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Bloco_As_Raparigas_no_Carnaval_de_Barreiras_em_(20.02)._Foto-_Ronaldo_Carvalho_-_Ag_A_TARDE_(6916616465).jpg',
  ),
  CarnavalPhoto(
    title: 'Folia nas ruas',
    caption: 'A cidade inteira encontra o Carnaval',
    image: carnavalSecondaryImage,
    credit: carnavalSecondaryCredit,
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Bloco_As_Raparigas_no_Carnaval_de_Barreiras_em_(20.02)._Foto-_Ronaldo_Carvalho_-_Ag_A_TARDE_(6916619473).jpg',
  ),
  CarnavalPhoto(
    title: 'Blocos e comunidade',
    caption: 'Encontro de blocos com a Prefeitura',
    image: 'assets/carnaval/encontro_blocos_01.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    sourceUrl: carnavalOfficialSourceUrl,
  ),
  CarnavalPhoto(
    title: 'Carnaval se constrói junto',
    caption: 'Representantes dos blocos tradicionais',
    image: 'assets/carnaval/encontro_blocos_02.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    sourceUrl: carnavalOfficialSourceUrl,
  ),
  CarnavalPhoto(
    title: 'Memória e futuro',
    caption: 'O Folia acontece no Centro Histórico',
    image: 'assets/carnaval/encontro_blocos_03.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    sourceUrl: carnavalOfficialSourceUrl,
  ),
];

const List<CarnavalPolo> carnavalPolos = [
  CarnavalPolo(
    name: 'Circuito Zé de Hermes',
    kicker: 'Palco principal',
    description:
        'Principal cenário do Barreiras Folia 2027. Recebe cortejos, encontros de blocos e a programação cultural no coração da cidade.',
    location: 'Centro Histórico • Barreiras-BA',
    mapUrl:
        'https://www.openstreetmap.org/search?query=Circuito%20Z%C3%A9%20de%20Hermes%2C%20Barreiras%20-%20BA',
    imageUrl: carnavalCenterImage,
    credit: 'Wesley Melo • CC BY-SA 4.0',
  ),
  CarnavalPolo(
    name: 'Centro Histórico',
    kicker: 'Carnaval Cultural',
    description:
        'Casarões, praças e ruas históricas recebem a edição especial do Carnaval Cultural, valorizando artistas e manifestações locais.',
    location: 'Centro • Barreiras-BA',
    mapUrl:
        'https://www.openstreetmap.org/search?query=Centro%20Hist%C3%B3rico%2C%20Barreiras%20-%20BA',
    imageUrl: carnavalCatedralImage,
    credit: 'Wesley Melo • CC BY-SA 4.0',
  ),
  CarnavalPolo(
    name: 'Cais do Rio Grande',
    kicker: 'Memória e tradição',
    description:
        'Berço da Lavagem do Kimarrei e de encontros culturais, o Cais lembra que o Carnaval de Barreiras nasce da cidade e do rio.',
    location: 'Cais do Rio Grande • Centro',
    mapUrl:
        'https://www.openstreetmap.org/?mlat=-12.1463257&mlon=-44.9997382#map=16/-12.1463257/-44.9997382',
    imageUrl: carnavalCaisImage,
    credit: 'Wesley Melo • CC BY-SA 4.0',
  ),
];

const String carnavalPublicBaseUrl =
    'https://startupcortex-hallen.github.io/Barreirascultura';

String carnavalPhotoUrl(String id) =>
    '$carnavalPublicBaseUrl/#/carnaval/foto/$id';

const List<CarnavalCoveragePhoto> carnavalCoveragePhotos = [
  CarnavalCoveragePhoto(
    id: 'abertura-no-circuito-05',
    day: 5,
    title: 'Abertura no circuito',
    caption: 'Foliões chegando para a primeira noite do Barreiras Folia.',
    image: carnavalHeroImage,
    credit: carnavalHeroCredit,
    poloName: 'Circuito Zé de Hermes',
  ),
  CarnavalCoveragePhoto(
    id: 'encontro-de-blocos-05',
    day: 5,
    title: 'Encontro de blocos',
    caption: 'Registro do encontro que abriu o Carnaval Cultural.',
    image: 'assets/carnaval/encontro_blocos_01.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    poloName: 'Centro Histórico',
  ),
  CarnavalCoveragePhoto(
    id: 'cortejo-pelos-casaroes-06',
    day: 6,
    title: 'Cortejo pelos casarões',
    caption: 'Blocos tradicionais tomando as ruas do Centro Histórico.',
    image: carnavalSecondaryImage,
    credit: carnavalSecondaryCredit,
    poloName: 'Centro Histórico',
  ),
  CarnavalCoveragePhoto(
    id: 'noite-do-palco-06',
    day: 6,
    title: 'Noite no palco principal',
    caption: 'Público reunido no circuito para dançar até tarde.',
    image: carnavalHeroImage,
    credit: carnavalHeroCredit,
    poloName: 'Circuito Zé de Hermes',
  ),
  CarnavalCoveragePhoto(
    id: 'folia-da-inclusao-07',
    day: 7,
    title: 'Folia da inclusão',
    caption: 'Famílias e blocos infantis ocupando o Centro Histórico.',
    image: 'assets/carnaval/encontro_blocos_03.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    poloName: 'Centro Histórico',
  ),
  CarnavalCoveragePhoto(
    id: 'vozes-de-barreiras-07',
    day: 7,
    title: 'Noite das vozes de Barreiras',
    caption: 'Artistas da terra no palco do Circuito Zé de Hermes.',
    image: carnavalCatedralImage,
    credit: 'Wesley Melo • CC BY-SA 4.0',
    poloName: 'Circuito Zé de Hermes',
  ),
  CarnavalCoveragePhoto(
    id: 'percussoes-da-bahia-08',
    day: 8,
    title: 'Percussão e dança popular',
    caption: 'Ritmos da Bahia reunidos em uma noite de encontro.',
    image: 'assets/carnaval/encontro_blocos_02.jpg',
    credit: 'Dircom/PMB • Prefeitura de Barreiras',
    poloName: 'Centro Histórico',
  ),
  CarnavalCoveragePhoto(
    id: 'grande-encontro-09',
    day: 9,
    title: 'Grande encontro de blocos',
    caption: 'A despedida do Folia 2027 no coração da cidade.',
    image: carnavalHeroImage,
    credit: carnavalHeroCredit,
    poloName: 'Circuito Zé de Hermes',
  ),
];

CarnavalCoveragePhoto? carnavalCoveragePhotoById(String id) {
  for (final photo in carnavalCoveragePhotos) {
    if (photo.id == id) return photo;
  }
  return null;
}

List<CarnavalCoveragePhoto> carnavalCoverageForDay(int? day) {
  if (day == null) return carnavalCoveragePhotos;
  return carnavalCoveragePhotos.where((photo) => photo.day == day).toList();
}

CarnavalDay? carnavalDayByNumber(int day) {
  for (final item in carnavalDays) {
    if (item.day == day) return item;
  }
  return null;
}

CarnavalPolo? carnavalPoloByName(String name) {
  for (final polo in carnavalPolos) {
    if (polo.name == name) return polo;
  }
  return null;
}

const List<CarnavalEstablishment> carnavalEstablishments = [
  CarnavalEstablishment(
    id: 'lojas-do-centro',
    name: 'Lojas do Centro',
    category: 'Compras',
    description:
        'Moda, presentes e artigos de folia nas vitrines do comércio local.',
    editorial:
        'As vitrines do Centro Histórico ganham clima de festa durante o Barreiras Folia. A editoria reúne sugestões de compras para quem quer chegar à folia com look novo, levar lembranças para casa ou encontrar aquele detalhe colorido que combina com o Carnaval.',
    address: 'Rua Barão de Cotegipe, Centro',
    neighborhood: 'Centro Histórico',
    lat: -12.1452,
    lng: -44.9962,
    image: carnavalCenterImage,
    hours: '05 a 10/fev • 09h às 20h',
    services: ['Pix', 'Cartão', 'Sacolas', 'Provador', 'Vitrine de rua'],
  ),
  CarnavalEstablishment(
    id: 'artesanato-barreirense',
    name: 'Artesanato Barreirense',
    category: 'Artesanato',
    description: 'Peças, lembranças e trabalhos de artesãos da cidade.',
    editorial:
        'Do barro ao tecido, o artesanato de Barreiras conta histórias do oeste baiano. A editoria destaca peças produzidas por artesãos locais, perfeitas para presentear ou guardar como memória do Folia.',
    address: 'Praça Castro Alves, Centro',
    neighborhood: 'Centro',
    lat: -12.1479,
    lng: -44.9975,
    image: carnavalCatedralImage,
    hours: '05 a 10/fev • 10h às 19h',
    services: ['Pix', 'Dinheiro', 'Encomendas', 'Embalagem para presente'],
  ),
  CarnavalEstablishment(
    id: 'gastronomia-da-praca',
    name: 'Gastronomia da Praça',
    category: 'Bares & restaurantes',
    description: 'Lanches, refeições e bebidas para curtir a folia.',
    editorial:
        'Entre um cortejo e outro, a gastronomia do entorno do circuito é parada obrigatória. A editoria reúne bares e restaurantes com horário especial para atender foliões antes, durante e depois dos desfiles.',
    address: 'Praça Landulfo Alves, Centro',
    neighborhood: 'Entorno do circuito',
    lat: -12.1441,
    lng: -44.9953,
    image: carnavalSecondaryImage,
    hours: '05 a 10/fev • 11h às 02h',
    services: [
      'Pix',
      'Cartão',
      'Wi-Fi',
      'Banheiro',
      'Delivery',
      'Pet friendly',
    ],
  ),
  CarnavalEstablishment(
    id: 'farmacias-conveniencia',
    name: 'Farmácias & Conveniência',
    category: 'Serviços',
    description: 'Água, protetor solar e itens de última hora para o folião.',
    editorial:
        'Hidratação e cuidado fazem parte da festa. Serviços de conveniência e farmácias do Centro funcionam em horário especial durante o Carnaval, com itens essenciais para quem vai passar o dia na rua.',
    address: 'Av. Marechal Deodoro, Centro',
    neighborhood: 'Centro',
    lat: -12.1448,
    lng: -44.9984,
    image: carnavalCatedralImage,
    hours: 'Todos os dias • 24h',
    services: [
      'Pix',
      'Cartão',
      'Entrega rápida',
      'Protetor solar',
      'Água gelada',
    ],
  ),
  CarnavalEstablishment(
    id: 'cafe-do-cais',
    name: 'Café do Cais',
    category: 'Cafeterias',
    description: 'Café, lanches leves e vista para o Rio Grande.',
    editorial:
        'Um respiro à beira do Rio Grande para recarregar as energias. A editoria indica cafeterias e pontos de pausa perto do Cais, com café passado na hora e vista para o fim de tarde de Barreiras.',
    address: 'Cais do Rio Grande, Centro',
    neighborhood: 'Cais do Rio Grande',
    lat: -12.1471,
    lng: -44.9995,
    image: carnavalCaisImage,
    hours: '05 a 10/fev • 08h às 22h',
    services: ['Wi-Fi', 'Café da manhã', 'Banheiro', 'Cartão', 'Pix'],
  ),
  CarnavalEstablishment(
    id: 'barreiras-cultura-na-rua',
    name: 'Barreiras Cultura na rua',
    category: 'Fotos com QR',
    description:
        'Registro na rua com a logo e QR code para abrir a foto e o destino do evento.',
    editorial:
        'A equipe Barreiras Cultura circula pelo Centro Histórico registrando foliões com a marca do acervo. Cada foto recebe um QR code que leva ao registro em alta resolução e ao destino do evento daquele dia.',
    address: 'Circuito Zé de Hermes, Centro',
    neighborhood: 'Centro Histórico',
    lat: -12.1449,
    lng: -44.9960,
    image: carnavalHeroImage,
    hours: '05 a 10/fev • durante a folia',
    services: [
      'Fotos com QR',
      'Download digital',
      'Impressão na hora',
      'Pix',
      'Logo Barreiras Cultura',
    ],
    tag: 'Na rua',
    featured: true,
  ),
];

CarnavalEstablishment? carnavalEstablishmentById(String id) {
  for (final establishment in carnavalEstablishments) {
    if (establishment.id == id) return establishment;
  }
  return null;
}

List<CarnavalEstablishment> carnavalEstablishmentsByCategory(String category) {
  if (category == 'Todos') return carnavalEstablishments;
  return carnavalEstablishments
      .where((establishment) => establishment.category == category)
      .toList();
}

List<String> get carnavalEstablishmentCategories {
  final seen = <String>{};
  final categories = <String>['Todos'];
  for (final establishment in carnavalEstablishments) {
    if (seen.add(establishment.category)) {
      categories.add(establishment.category);
    }
  }
  return categories;
}

const List<CarnavalSponsor> carnavalSponsors = [
  CarnavalSponsor(
    name: 'Barreiras Cultura',
    role: 'Realização & cobertura com QR',
  ),
  CarnavalSponsor(name: 'Prefeitura de Barreiras', role: 'Apoio institucional'),
  CarnavalSponsor(name: 'Carnaval Cultural', role: 'Programação e blocos'),
];

const String carnavalTributeTitle = 'Memória do Folia';
const String carnavalTributeName = 'Bené Setenta';
const String carnavalTributeText =
    'Manoel Benevides Filho, um dos fundadores do Bloco da Rôla, foi referência do Carnaval Cultural de Barreiras. A edição 2027 celebra sua memória e a força dos blocos tradicionais.';
