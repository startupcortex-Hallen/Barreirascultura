import '../models/artist.dart';
import '../models/category.dart';
import '../models/collection.dart';
import '../models/cultural_entity.dart';
import '../models/cultural_event.dart';
import '../models/cultural_project.dart';
import '../models/cultural_space.dart';
import '../models/enums.dart';
import '../models/home_banner.dart';
import '../models/media_item.dart';

class DemoSeed {
  DemoSeed._();

  static const demoYoutubeId = 'M7lc1UVf-VE';

  static final List<CulturalCategory> categories = [
    const CulturalCategory(
      id: 'cat-literatura',
      name: 'Literatura e Feira de Livros',
      slug: 'literatura',
      description:
          'Escritores, leitores, editoras independentes e a tradicional feira '
          'de livros de Barreiras.',
      icon: 'book',
      color: '#1E88E5',
      coverUrl: 'assets/demo/hero_literatura.png',
      displayOrder: 1,
    ),
    const CulturalCategory(
      id: 'cat-capoeira',
      name: 'Capoeira e Cultura Popular',
      slug: 'capoeira',
      description:
          'Rodas, mestres, grupos e manifestacoes populares que mantem viva a '
          'memoria do corpo e da ancestralidade.',
      icon: 'capoeira',
      color: '#2E7D32',
      coverUrl: 'assets/demo/hero_capoeira.png',
      displayOrder: 2,
    ),
    const CulturalCategory(
      id: 'cat-hiphop',
      name: 'Hip-Hop',
      slug: 'hiphop',
      description:
          'MCs, DJs, grafiteiros, produtores e coletivos do movimento urbano '
          'de Barreiras.',
      icon: 'hiphop',
      color: '#6A1B9A',
      coverUrl: 'assets/demo/hero_hiphop.png',
      displayOrder: 3,
    ),
    const CulturalCategory(
      id: 'cat-batalhas',
      name: 'Batalhas de Rima e Poesia Urbana',
      slug: 'batalhas',
      description:
          'Encontros de rima, slams e saraus que transformam pracas e ruas em '
          'palco de expressao.',
      icon: 'mic',
      color: '#C62828',
      coverUrl: 'assets/demo/hero_batalhas.png',
      displayOrder: 4,
    ),
    const CulturalCategory(
      id: 'cat-skate',
      name: 'Skate',
      slug: 'skate',
      description:
          'Pistas, crews, projetos sociais e a cena do skate que ocupa a '
          'juventude de Barreiras.',
      icon: 'skate',
      color: '#455A64',
      coverUrl: 'assets/demo/hero_skate.png',
      displayOrder: 5,
    ),
    const CulturalCategory(
      id: 'cat-patins',
      name: 'Patins',
      slug: 'patins',
      description:
          'Grupos de patinacao, encontros e manifestacoes de rua que unem '
          'esporte, musica e comunidade.',
      icon: 'patins',
      color: '#00897B',
      coverUrl: 'assets/demo/hero_patins.png',
      displayOrder: 6,
    ),
    const CulturalCategory(
      id: 'cat-musica',
      name: 'Musica e Manifestacoes Culturais',
      slug: 'musica',
      description:
          'Bandas, cantores, dancas e festas populares que fazem o som do '
          'oeste baiano.',
      icon: 'music',
      color: '#AD1457',
      coverUrl: 'assets/demo/hero_musica.png',
      displayOrder: 7,
    ),
    const CulturalCategory(
      id: 'cat-artes',
      name: 'Artes e Artesanato',
      slug: 'artes',
      description:
          'Atelies, artistas visuais, ceramistas e artesaos que contam '
          'historias com as maos.',
      icon: 'palette',
      color: '#E65100',
      coverUrl: 'assets/demo/hero_artes.png',
      displayOrder: 8,
    ),
    const CulturalCategory(
      id: 'cat-memoria',
      name: 'Memoria e Patrimonio',
      slug: 'memoria',
      description:
          'Registros historicos, entrevistas, arquivos e lugares de memoria '
          'de Barreiras.',
      icon: 'heritage',
      color: '#283593',
      coverUrl: 'assets/demo/hero_memoria.png',
      displayOrder: 9,
    ),
    const CulturalCategory(
      id: 'cat-teatro',
      name: 'Teatro e Artes Cenicas',
      slug: 'teatro',
      description:
          'Espetaculos, mostras, oficinas e formacao teatral em Barreiras, com '
          'a Escola Municipal de Teatro e a Rede de Teatro do Velho Chico.',
      icon: 'theater',
      color: '#6D4C41',
      coverUrl: 'assets/demo/hero_batalhas.png',
      displayOrder: 10,
    ),
  ];

  static const List<CulturalEntity> entities = [
    CulturalEntity(
      id: 'ent-feira-livros',
      name: 'Associacao Feira de Livros de Barreiras',
      categoryId: 'cat-literatura',
      categoryName: 'Literatura e Feira de Livros',
      description:
          'Rede de escritores, livreiros e educadores que organiza a feira '
          'literaria anual e rodas de leitura nas escolas.',
      history:
          'Criada por professores e livreiros locais, a associacao aproximou '
          'autores do oeste baiano do publico estudantil e fortaleceu a '
          'circulacao do livro independente.',
      logoUrl: 'assets/demo/poster_literatura.png',
      coverUrl: 'assets/demo/hero_literatura.png',
      contact: 'feiradelivros@barreirascultura.demo',
      email: 'feiradelivros@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      address: 'Praca da Cultura, Centro',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1446,
      longitude: -44.9968,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-raizes-oeste',
      name: 'Coletivo Raizes do Oeste',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      description:
          'Grupo de capoeira que reune criancas, jovens e mestres em rodas '
          'abertas e oficinas de cultura popular.',
      history:
          'Nasceu em um quintal de terra no bairro Vila Brasil e hoje mantem '
          'encontros semanais, batizados e apresentacoes em escolas.',
      logoUrl: 'assets/demo/poster_capoeira.png',
      coverUrl: 'assets/demo/hero_capoeira.png',
      contact: 'raizesdooeste@barreirascultura.demo',
      whatsapp: '+5577999990001',
      instagramUrl: 'https://instagram.com/',
      address: 'Rua da Capoeira, Vila Brasil',
      neighborhood: 'Vila Brasil',
      district: 'Barreiras',
      latitude: -12.1495,
      longitude: -44.9901,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-crew-oeste',
      name: 'Crew Oeste em Movimento',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      description:
          'Coletivo de MCs, DJs e grafiteiros que promove cyphers, oficinas '
          'e intervencoes artisticas na cidade.',
      history:
          'Formado em 2018 por jovens de diferentes bairros, o coletivo ocupa '
          'pracas e escolas com rodas culturais e formacao de novos artistas.',
      logoUrl: 'assets/demo/poster_hiphop.png',
      coverUrl: 'assets/demo/hero_hiphop.png',
      contact: 'crew.oeste@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      neighborhood: 'Bairro Novo',
      district: 'Barreiras',
      latitude: -12.1388,
      longitude: -44.9864,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-batalha-palavra',
      name: 'Batalha da Palavra',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      description:
          'Encontro de rima improvisada e poesia falada que acontece na Praca '
          'do Mercado.',
      history:
          'Comecou como encontro informal de amigos e cresceu para uma das '
          'principais rodas de rima do oeste baiano.',
      logoUrl: 'assets/demo/poster_batalhas.png',
      coverUrl: 'assets/demo/hero_batalhas.png',
      contact: 'batalhadapalavra@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      address: 'Praca do Mercado, Centro',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1431,
      longitude: -44.9939,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-skate-vida',
      name: 'Skate Viva',
      categoryId: 'cat-skate',
      categoryName: 'Skate',
      description:
          'Projeto social que ensina skate para criancas e adolescentes e '
          'cuida da pista municipal.',
      history:
          'O projeto surgiu da uniao de skatistas que queriam um espaco seguro '
          'para praticar e ensinar o esporte.',
      logoUrl: 'assets/demo/poster_skate.png',
      coverUrl: 'assets/demo/hero_skate.png',
      contact: 'skateviva@barreirascultura.demo',
      whatsapp: '+5577999990002',
      neighborhood: 'Morada da Lua',
      district: 'Barreiras',
      latitude: -12.1552,
      longitude: -45.0021,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-rodas-oeste',
      name: 'Rodas do Oeste',
      categoryId: 'cat-patins',
      categoryName: 'Patins',
      description:
          'Grupo de patinacao que promove encontros noturnos, aulas iniciantes '
          'e passeios culturais pela cidade.',
      history:
          'Comecou com quatro amigas patinadoras e hoje reune dezenas de '
          'participantes em encontros abertos.',
      logoUrl: 'assets/demo/poster_patins.png',
      coverUrl: 'assets/demo/hero_patins.png',
      contact: 'rodasdooeste@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      neighborhood: 'Jardim Oeste',
      district: 'Barreiras',
      latitude: -12.1517,
      longitude: -45.0112,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-som-cerrado',
      name: 'Som do Cerrado',
      categoryId: 'cat-musica',
      categoryName: 'Musica e Manifestacoes Culturais',
      description:
          'Coletivo de musicos e produtores que valoriza a musica autoral e a '
          'danca popular do oeste baiano.',
      history:
          'Reune bandas, cantores e produtores em uma rede de colaboracao para '
          'circulacao de shows e gravacoes.',
      logoUrl: 'assets/demo/poster_musica.png',
      coverUrl: 'assets/demo/hero_musica.png',
      contact: 'somdocerrado@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1468,
      longitude: -44.9979,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-atelie-cerrado',
      name: 'Atelie Cerrado Arte',
      categoryId: 'cat-artes',
      categoryName: 'Artes e Artesanato',
      description:
          'Atelie coletivo de artesaos, ceramistas e artistas visuais que '
          'trabalham com materiais do cerrado.',
      history:
          'O atelie funciona em uma casa antiga do centro e oferece oficinas '
          'abertas a comunidade.',
      logoUrl: 'assets/demo/poster_artes.png',
      coverUrl: 'assets/demo/hero_artes.png',
      contact: 'ateliecerrado@barreirascultura.demo',
      address: 'Rua das Artes, Centro',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1422,
      longitude: -44.9951,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-memoria-oeste',
      name: 'Instituto Memoria do Oeste',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      description:
          'Instituto dedicado a preservacao de arquivos, fotografias e '
          'depoimentos sobre a historia de Barreiras.',
      history:
          'Criado por pesquisadores e moradores antigos, mantem um acervo '
          'aberto para consulta e exposicoes.',
      logoUrl: 'assets/demo/poster_memoria.png',
      coverUrl: 'assets/demo/hero_memoria.png',
      contact: 'memoriadooeste@barreirascultura.demo',
      address: 'Casa da Memoria, Centro',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1412,
      longitude: -44.9987,
      status: ContentStatus.approved,
    ),
    CulturalEntity(
      id: 'ent-esmute',
      name: 'Escola Municipal de Teatro de Barreiras (ESMUTE)',
      categoryId: 'cat-teatro',
      categoryName: 'Teatro e Artes Cenicas',
      description:
          'Escola de teatro da Secretaria Municipal de Cultura e Turismo, com '
          'curso livre, oficinas e montagens com criancas, jovens e adultos.',
      history:
          'A ESMUTE e pioneira no ensino tecnico de artes cenicas na Bacia do '
          'Rio Grande e realiza mostras artisticas e apresentacoes em escolas '
          'e espacos culturais de Barreiras.',
      logoUrl: 'assets/demo/poster_batalhas.png',
      coverUrl: 'assets/demo/hero_batalhas.png',
      contact: 'esmute@barreirascultura.demo',
      instagramUrl: 'https://www.instagram.com/esmutebarreiras/',
      address: 'Centro Cultural Rivelino Silva de Carvalho',
      neighborhood: 'Centro',
      district: 'Barreiras',
      latitude: -12.1478658,
      longitude: -44.9975388,
      status: ContentStatus.approved,
    ),
  ];

  static const List<CulturalArtist> artists = [
    CulturalArtist(
      id: 'art-mestre-ze',
      name: 'Jose Carlos da Silva',
      artisticName: 'Mestre Ze do Oeste',
      biography:
          'Mestre de capoeira com mais de trinta anos de roda, formador de '
          'grupos e defensor da cultura popular.',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      photoUrl: 'assets/demo/poster_capoeira.png',
      contact: 'mestrezee@barreirascultura.demo',
      instagramUrl: 'https://instagram.com/',
      status: ContentStatus.approved,
    ),
    CulturalArtist(
      id: 'art-mc-rio',
      name: 'Rafael Nascimento',
      artisticName: 'MC Rio do Oeste',
      biography:
          'MC e compositor que retrata o cotidiano dos bairros perifericos de '
          'Barreiras em suas rimas.',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      photoUrl: 'assets/demo/poster_hiphop.png',
      contact: 'mcrio@barreirascultura.demo',
      status: ContentStatus.approved,
    ),
    CulturalArtist(
      id: 'art-poeta-cerrado',
      name: 'Ana Paula Cerrado',
      artisticName: 'Poeta Cerrado',
      biography:
          'Poetisa e slammer, mediadora de rodas de leitura e oficinas de '
          'escrita criativa.',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      photoUrl: 'assets/demo/poster_batalhas.png',
      status: ContentStatus.approved,
    ),
    CulturalArtist(
      id: 'art-bia',
      name: 'Beatriz Almeida',
      artisticName: 'Bia do Cerrado',
      biography:
          'Cantora e compositora que mistura forro, MPB e ritmos do cerrado.',
      categoryId: 'cat-musica',
      categoryName: 'Musica e Manifestacoes Culturais',
      photoUrl: 'assets/demo/poster_musica.png',
      status: ContentStatus.approved,
    ),
    CulturalArtist(
      id: 'art-dj-lu',
      name: 'Lucas Ferreira',
      artisticName: 'DJ Lu',
      biography:
          'DJ e produtor cultural responsavel por cyphers e festas de hip-hop '
          'em Barreiras.',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      photoUrl: 'assets/demo/poster_hiphop.png',
      status: ContentStatus.approved,
    ),
    CulturalArtist(
      id: 'art-grafite',
      name: 'Marcos Pintor',
      artisticName: 'Graffiti do Oeste',
      biography:
          'Artista visual e grafiteiro, autor de murais que contam a historia '
          'dos bairros.',
      categoryId: 'cat-artes',
      categoryName: 'Artes e Artesanato',
      photoUrl: 'assets/demo/poster_artes.png',
      status: ContentStatus.approved,
    ),
  ];

  static final List<CulturalProject> projects = [
    CulturalProject(
      id: 'proj-feira-2026',
      title: 'Feira de Livros de Barreiras 2026',
      description:
          'Tres dias de feira, lancamentos, rodas de conversa e atividades '
          'para criancas no centro da cidade.',
      objectives:
          'Fortalecer a cadeia do livro, aproximar autores e leitores e '
          'democratizar o acesso a leitura.',
      categoryId: 'cat-literatura',
      categoryName: 'Literatura e Feira de Livros',
      entityId: 'ent-feira-livros',
      entityName: 'Associacao Feira de Livros de Barreiras',
      coverUrl: 'assets/demo/hero_literatura.png',
      location: 'Praca da Cultura',
      neighborhood: 'Centro',
      latitude: -12.1446,
      longitude: -44.9968,
      startDate: DateTime(2026, 9, 18),
      endDate: DateTime(2026, 9, 20),
      collaborators: ['Poeta Cerrado', 'Bia do Cerrado'],
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-rodas-escola',
      title: 'Rodas de Capoeira nas Escolas',
      description:
          'Circuito de oficinas e apresentacoes em escolas publicas de '
          'Barreiras.',
      objectives:
          'Valorizar a capoeira como patrimonio cultural e promover '
          'convivencia entre estudantes.',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      entityId: 'ent-raizes-oeste',
      entityName: 'Coletivo Raizes do Oeste',
      coverUrl: 'assets/demo/hero_capoeira.png',
      location: 'Escolas publicas',
      neighborhood: 'Varios bairros',
      startDate: DateTime(2026, 3, 1),
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-cypher',
      title: 'Cypher Oeste',
      description:
          'Encontros mensais de rap, DJs, grafite e batalhas de rima na Praca '
          'do Mercado.',
      objectives:
          'Criar espaco permanente para a cultura hip-hop e formar novos '
          'artistas.',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      entityId: 'ent-crew-oeste',
      entityName: 'Crew Oeste em Movimento',
      coverUrl: 'assets/demo/hero_hiphop.png',
      location: 'Praca do Mercado',
      neighborhood: 'Centro',
      startDate: DateTime(2026, 2, 7),
      collaborators: ['MC Rio do Oeste', 'DJ Lu'],
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-slam',
      title: 'Slam da Palavra',
      description:
          'Campeonato de poesia falada com participacao de escolas e '
          'coletivos juvenis.',
      objectives:
          'Estimular a escrita, a leitura e a expressao publica de jovens.',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      entityId: 'ent-batalha-palavra',
      entityName: 'Batalha da Palavra',
      coverUrl: 'assets/demo/hero_batalhas.png',
      location: 'Centro Cultural',
      neighborhood: 'Centro',
      startDate: DateTime(2026, 4, 12),
      collaborators: ['Poeta Cerrado'],
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-skate-crianca',
      title: 'Skate para Criancas',
      description:
          'Aulas gratuitas de skate, oficinas de manutencao e rodas de '
          'convivencia na pista municipal.',
      objectives:
          'Inclusao social pelo esporte e cuidado com o espaco publico.',
      categoryId: 'cat-skate',
      categoryName: 'Skate',
      entityId: 'ent-skate-vida',
      entityName: 'Skate Viva',
      coverUrl: 'assets/demo/hero_skate.png',
      location: 'Pista Municipal de Skate',
      neighborhood: 'Morada da Lua',
      startDate: DateTime(2026, 1, 15),
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-rodas-noturnas',
      title: 'Rodas Noturnas',
      description:
          'Passeios de patins pela cidade com paradas culturais e encontros '
          'com artistas locais.',
      objectives: 'Ocupar a cidade com esporte, cultura e convivencia noturna.',
      categoryId: 'cat-patins',
      categoryName: 'Patins',
      entityId: 'ent-rodas-oeste',
      entityName: 'Rodas do Oeste',
      coverUrl: 'assets/demo/hero_patins.png',
      location: 'Saida da Praca da Cultura',
      neighborhood: 'Centro',
      startDate: DateTime(2026, 5, 10),
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-som-cerrado',
      title: 'Festival Som do Cerrado',
      description:
          'Festival de musica autoral com bandas de Barreiras e convidados do '
          'oeste baiano.',
      objectives:
          'Fortalecer a cena musical local e gerar circulacao para artistas.',
      categoryId: 'cat-musica',
      categoryName: 'Musica e Manifestacoes Culturais',
      entityId: 'ent-som-cerrado',
      entityName: 'Som do Cerrado',
      coverUrl: 'assets/demo/hero_musica.png',
      location: 'Parque da Cidade',
      neighborhood: 'Centro',
      startDate: DateTime(2026, 8, 22),
      endDate: DateTime(2026, 8, 23),
      collaborators: ['Bia do Cerrado'],
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-memoria-viva',
      title: 'Memoria Viva de Barreiras',
      description:
          'Colecao de entrevistas e fotografias com moradores antigos sobre a '
          'historia dos bairros.',
      objectives:
          'Preservar a memoria oral e ampliar o acesso ao acervo historico.',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      entityId: 'ent-memoria-oeste',
      entityName: 'Instituto Memoria do Oeste',
      coverUrl: 'assets/demo/hero_memoria.png',
      location: 'Casa da Memoria',
      neighborhood: 'Centro',
      startDate: DateTime(2025, 10, 1),
      status: ContentStatus.approved,
    ),
    CulturalProject(
      id: 'proj-teatro-mostra',
      title: 'Mostra de Teatro do Velho Chico - A Margem do Agora',
      description:
          'Mostra de teatro realizada em Barreiras com espetaculos, oficinas, '
          'palestras e o Coloquio de Mostras e Festivais de Teatro da Bahia.',
      objectives:
          'Democratizar o acesso as artes cenicas e fortalecer a formacao de '
          'publico no oeste baiano.',
      categoryId: 'cat-teatro',
      categoryName: 'Teatro e Artes Cenicas',
      entityId: 'ent-esmute',
      entityName: 'Escola Municipal de Teatro de Barreiras (ESMUTE)',
      coverUrl: 'assets/demo/hero_batalhas.png',
      location: 'CETEP Bacia do Rio Grande e UNEB Campus IX',
      neighborhood: 'Flamengo',
      latitude: -12.1420834,
      longitude: -44.9663984,
      startDate: DateTime(2026, 11, 16),
      endDate: DateTime(2026, 11, 29),
      collaborators: ['Rede de Teatro do Velho Chico', 'ESMUTE'],
      status: ContentStatus.approved,
    ),
  ];

  static final List<CulturalEvent> events = [
    CulturalEvent(
      id: 'evt-teatro-mostra',
      title: 'Mostra de Teatro do Velho Chico - A Margem do Agora',
      description:
          '12a edicao da Mostra de Teatro do Velho Chico em Barreiras, com '
          'espetaculos gratuitos, oficinas e o 4o Coloquio de Mostras e '
          'Festivais de Teatro da Bahia.',
      categoryId: 'cat-teatro',
      categoryName: 'Teatro e Artes Cenicas',
      entityId: 'ent-esmute',
      entityName: 'Escola Municipal de Teatro de Barreiras (ESMUTE)',
      projectId: 'proj-teatro-mostra',
      projectName: 'Mostra de Teatro do Velho Chico - A Margem do Agora',
      coverUrl: 'assets/demo/hero_batalhas.png',
      location: 'Auditorio do CETEP Bacia do Rio Grande',
      neighborhood: 'Flamengo',
      latitude: -12.1420834,
      longitude: -44.9663984,
      startAt: DateTime(2026, 11, 16),
      endAt: DateTime(2026, 11, 29),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-feira-2026',
      title: 'Feira de Livros de Barreiras 2026',
      description:
          'Temporada da feira com lancamentos, rodas de conversa e atividades '
          'para criancas no centro da cidade.',
      categoryId: 'cat-literatura',
      categoryName: 'Literatura e Feira de Livros',
      entityId: 'ent-feira-livros',
      entityName: 'Associacao Feira de Livros de Barreiras',
      projectId: 'proj-feira-2026',
      projectName: 'Feira de Livros de Barreiras 2026',
      coverUrl: 'assets/demo/hero_literatura.png',
      location: 'Praca da Cultura',
      neighborhood: 'Centro',
      latitude: -12.1446,
      longitude: -44.9968,
      startAt: DateTime(2026, 9, 18),
      endAt: DateTime(2026, 9, 20),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-rodas-escola',
      title: 'Rodas de Capoeira nas Escolas',
      description:
          'Temporada de oficinas e apresentacoes em escolas publicas de '
          'Barreiras.',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      entityId: 'ent-raizes-oeste',
      entityName: 'Coletivo Raizes do Oeste',
      projectId: 'proj-rodas-escola',
      projectName: 'Rodas de Capoeira nas Escolas',
      coverUrl: 'assets/demo/hero_capoeira.png',
      location: 'Escolas publicas',
      neighborhood: 'Varios bairros',
      startAt: DateTime(2026, 3, 1),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-cypher',
      title: 'Cypher Oeste - temporada 2026',
      description:
          'Encontros mensais de rap, DJs, grafite e batalhas de rima na Praca '
          'do Mercado.',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      entityId: 'ent-crew-oeste',
      entityName: 'Crew Oeste em Movimento',
      projectId: 'proj-cypher',
      projectName: 'Cypher Oeste',
      coverUrl: 'assets/demo/hero_hiphop.png',
      location: 'Praca do Mercado',
      neighborhood: 'Centro',
      startAt: DateTime(2026, 2, 7),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-slam',
      title: 'Slam da Palavra 2026',
      description:
          'Campeonato de poesia falada com participacao de escolas e '
          'coletivos juvenis.',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      entityId: 'ent-batalha-palavra',
      entityName: 'Batalha da Palavra',
      projectId: 'proj-slam',
      projectName: 'Slam da Palavra',
      coverUrl: 'assets/demo/hero_batalhas.png',
      location: 'Centro Cultural',
      neighborhood: 'Centro',
      startAt: DateTime(2026, 4, 12),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-skate',
      title: 'Skate para Criancas',
      description:
          'Aulas gratuitas de skate, oficinas de manutencao e rodas de '
          'convivencia na pista municipal.',
      categoryId: 'cat-skate',
      categoryName: 'Skate',
      entityId: 'ent-skate-vida',
      entityName: 'Skate Viva',
      projectId: 'proj-skate-crianca',
      projectName: 'Skate para Criancas',
      coverUrl: 'assets/demo/hero_skate.png',
      location: 'Pista Municipal de Skate',
      neighborhood: 'Morada da Lua',
      startAt: DateTime(2026, 1, 15),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-patins',
      title: 'Rodas Noturnas',
      description:
          'Passeios de patins pela cidade com paradas culturais e encontros '
          'com artistas locais.',
      categoryId: 'cat-patins',
      categoryName: 'Patins',
      entityId: 'ent-rodas-oeste',
      entityName: 'Rodas do Oeste',
      projectId: 'proj-rodas-noturnas',
      projectName: 'Rodas Noturnas',
      coverUrl: 'assets/demo/hero_patins.png',
      location: 'Saida da Praca da Cultura',
      neighborhood: 'Centro',
      startAt: DateTime(2026, 5, 10),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-som',
      title: 'Festival Som do Cerrado',
      description:
          'Temporada de musica autoral com bandas de Barreiras e convidados '
          'do oeste baiano.',
      categoryId: 'cat-musica',
      categoryName: 'Musica e Manifestacoes Culturais',
      entityId: 'ent-som-cerrado',
      entityName: 'Som do Cerrado',
      projectId: 'proj-som-cerrado',
      projectName: 'Festival Som do Cerrado',
      coverUrl: 'assets/demo/hero_musica.png',
      location: 'Parque da Cidade',
      neighborhood: 'Centro',
      startAt: DateTime(2026, 8, 22),
      endAt: DateTime(2026, 8, 23),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-atelie',
      title: 'Oficina de Ceramica no Atelie Cerrado',
      description:
          'Temporada de oficinas abertas no atelie coletivo, com tecnicas de '
          'modelagem em barro.',
      categoryId: 'cat-artes',
      categoryName: 'Artes e Artesanato',
      entityId: 'ent-atelie-cerrado',
      entityName: 'Atelie Cerrado Arte',
      coverUrl: 'assets/demo/hero_artes.png',
      location: 'Atelie Cerrado Arte',
      neighborhood: 'Centro',
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-memoria',
      title: 'Memoria Viva de Barreiras',
      description:
          'Colecao de entrevistas e fotografias com moradores antigos sobre a '
          'historia dos bairros.',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      entityId: 'ent-memoria-oeste',
      entityName: 'Instituto Memoria do Oeste',
      projectId: 'proj-memoria-viva',
      projectName: 'Memoria Viva de Barreiras',
      coverUrl: 'assets/demo/hero_memoria.png',
      location: 'Casa da Memoria',
      neighborhood: 'Centro',
      startAt: DateTime(2025, 10, 1),
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
    CulturalEvent(
      id: 'evt-hiphop-doc',
      title: 'Vozes do Oeste - documentario',
      description:
          'Temporada do documentario sobre a historia do hip-hop em Barreiras, '
          'com relatos de MCs, DJs e grafiteiros.',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      entityId: 'ent-crew-oeste',
      entityName: 'Crew Oeste em Movimento',
      projectId: 'proj-cypher',
      projectName: 'Cypher Oeste',
      coverUrl: 'assets/demo/poster_hiphop.png',
      status: ContentStatus.approved,
      imageCredit: 'Arte Barreiras Cultura',
    ),
  ];

  static final List<MediaItem> media = [
    MediaItem(
      id: 'media-mostra-teatro',
      title: 'Mostra de Teatro do Velho Chico em Barreiras',
      description:
          'Registro audiovisual da Mostra de Teatro do Velho Chico, com '
          'espetaculos, oficinas e o Coloquio de Mostras e Festivais de Teatro '
          'da Bahia.',
      kind: MediaKind.interview,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_batalhas.png',
      categoryId: 'cat-teatro',
      categoryName: 'Teatro e Artes Cenicas',
      entityId: 'ent-esmute',
      entityName: 'Escola Municipal de Teatro de Barreiras (ESMUTE)',
      projectId: 'proj-teatro-mostra',
      projectName: 'Mostra de Teatro do Velho Chico - A Margem do Agora',
      eventId: 'evt-teatro-mostra',
      eventName: 'Mostra de Teatro do Velho Chico - A Margem do Agora',
      author: 'Rede de Teatro do Velho Chico',
      durationSeconds: 300,
      tags: ['teatro', 'mostra', 'velho chico', 'barreiras'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 0,
    ),
    MediaItem(
      id: 'media-feira-abertura',
      title: 'Abertura da Feira de Livros de Barreiras',
      description:
          'Registro da abertura da feira, com falas de escritores, livreiros '
          'e leitores que constroem a cena literaria da cidade.',
      kind: MediaKind.documentary,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_literatura.png',
      categoryId: 'cat-literatura',
      categoryName: 'Literatura e Feira de Livros',
      entityId: 'ent-feira-livros',
      entityName: 'Associacao Feira de Livros de Barreiras',
      projectId: 'proj-feira-2026',
      projectName: 'Feira de Livros de Barreiras 2026',
      eventId: 'evt-feira-2026',
      eventName: 'Feira de Livros de Barreiras 2026',
      author: 'Equipe Barreiras Cultura',
      durationSeconds: 240,
      tags: ['feira de livros', 'literatura', 'leitura'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 1,
    ),
    MediaItem(
      id: 'media-roda-raizes',
      title: 'Roda de Capoeira Raizes do Oeste',
      description:
          'Roda aberta do Coletivo Raizes do Oeste na Vila Brasil, com mestres, '
          'criancas e musicos da comunidade.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_capoeira.png',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      entityId: 'ent-raizes-oeste',
      entityName: 'Coletivo Raizes do Oeste',
      eventId: 'evt-rodas-escola',
      eventName: 'Rodas de Capoeira nas Escolas',
      author: 'Mestre Ze do Oeste',
      durationSeconds: 315,
      tags: ['capoeira', 'cultura popular', 'roda'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 2,
    ),
    MediaItem(
      id: 'media-cypher-oeste',
      title: 'Cypher Oeste: rap e resistencia',
      description:
          'MCs e DJs do coletivo Crew Oeste em Movimento apresentam rimas sobre '
          'a vida nos bairros de Barreiras.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_hiphop.png',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      entityId: 'ent-crew-oeste',
      entityName: 'Crew Oeste em Movimento',
      projectId: 'proj-cypher',
      projectName: 'Cypher Oeste',
      eventId: 'evt-cypher',
      eventName: 'Cypher Oeste - temporada 2026',
      author: 'MC Rio do Oeste',
      durationSeconds: 280,
      tags: ['hip-hop', 'rap', 'cypher'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 3,
    ),
    MediaItem(
      id: 'media-slam-final',
      title: 'Final do Slam da Palavra',
      description:
          'Poetas de Barreiras disputam a final do slam com textos sobre '
          'juventude, cidade e pertencimento.',
      kind: MediaKind.interview,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_batalhas.png',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      entityId: 'ent-batalha-palavra',
      entityName: 'Batalha da Palavra',
      projectId: 'proj-slam',
      projectName: 'Slam da Palavra',
      eventId: 'evt-slam',
      eventName: 'Slam da Palavra 2026',
      author: 'Poeta Cerrado',
      durationSeconds: 195,
      tags: ['poesia', 'slam', 'batalha de rima'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 4,
    ),
    MediaItem(
      id: 'media-skate-pista',
      title: 'Skate Viva na pista municipal',
      description:
          'Aulas, manobras e depoimentos de criancas e adolescentes que '
          'participam do projeto Skate Viva.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_skate.png',
      categoryId: 'cat-skate',
      categoryName: 'Skate',
      entityId: 'ent-skate-vida',
      entityName: 'Skate Viva',
      projectId: 'proj-skate-crianca',
      projectName: 'Skate para Criancas',
      eventId: 'evt-skate',
      eventName: 'Skate para Criancas',
      author: 'Equipe Skate Viva',
      durationSeconds: 260,
      tags: ['skate', 'esporte', 'juventude'],
      status: ContentStatus.approved,
      displayOrder: 5,
    ),
    MediaItem(
      id: 'media-patins-noturno',
      title: 'Rodas Noturnas de patins',
      description:
          'Passeio cultural de patins pelas ruas de Barreiras com paradas na '
          'Praca da Cultura e no mercado municipal.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_patins.png',
      categoryId: 'cat-patins',
      categoryName: 'Patins',
      entityId: 'ent-rodas-oeste',
      entityName: 'Rodas do Oeste',
      projectId: 'proj-rodas-noturnas',
      projectName: 'Rodas Noturnas',
      eventId: 'evt-patins',
      eventName: 'Rodas Noturnas',
      author: 'Rodas do Oeste',
      durationSeconds: 215,
      tags: ['patins', 'cidade', 'convivencia'],
      status: ContentStatus.approved,
      displayOrder: 6,
    ),
    MediaItem(
      id: 'media-som-cerrado',
      title: 'Som do Cerrado: especial de inverno',
      description:
          'Apresentacao de Bia do Cerrado e convidados no festival de musica '
          'autoral de Barreiras.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_musica.png',
      categoryId: 'cat-musica',
      categoryName: 'Musica e Manifestacoes Culturais',
      entityId: 'ent-som-cerrado',
      entityName: 'Som do Cerrado',
      projectId: 'proj-som-cerrado',
      projectName: 'Festival Som do Cerrado',
      eventId: 'evt-som',
      eventName: 'Festival Som do Cerrado',
      author: 'Bia do Cerrado',
      durationSeconds: 330,
      tags: ['musica', 'festival', 'autoral'],
      status: ContentStatus.approved,
      displayOrder: 7,
    ),
    MediaItem(
      id: 'media-atelie-oficina',
      title: 'Oficina de ceramica no Atelie Cerrado',
      description:
          'Artesaos ensinam tecnicas de modelagem em barro e contam a historia '
          'do atelie coletivo.',
      kind: MediaKind.documentary,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_artes.png',
      categoryId: 'cat-artes',
      categoryName: 'Artes e Artesanato',
      entityId: 'ent-atelie-cerrado',
      entityName: 'Atelie Cerrado Arte',
      eventId: 'evt-atelie',
      eventName: 'Oficina de Ceramica no Atelie Cerrado',
      author: 'Graffiti do Oeste',
      durationSeconds: 205,
      tags: ['artesanato', 'ceramica', 'oficina'],
      status: ContentStatus.approved,
      displayOrder: 8,
    ),
    MediaItem(
      id: 'media-memoria-rio',
      title: 'Memoria do rio Grande',
      description:
          'Entrevista com moradores antigos sobre a relacao de Barreiras com o '
          'rio Grande e as transformacoes da cidade.',
      kind: MediaKind.interview,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/hero_memoria.png',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      entityId: 'ent-memoria-oeste',
      entityName: 'Instituto Memoria do Oeste',
      projectId: 'proj-memoria-viva',
      projectName: 'Memoria Viva de Barreiras',
      eventId: 'evt-memoria',
      eventName: 'Memoria Viva de Barreiras',
      author: 'Instituto Memoria do Oeste',
      durationSeconds: 410,
      tags: ['memoria', 'rio grande', 'patrimonio'],
      status: ContentStatus.approved,
      featured: true,
      displayOrder: 9,
    ),
    MediaItem(
      id: 'media-foto-feira',
      title: 'Fotografias da Feira de Livros',
      description:
          'Galeria de fotografias do acervo da feira, com registros de edicoes '
          'anteriores e encontros de leitura.',
      kind: MediaKind.photo,
      thumbnailUrl: 'assets/demo/poster_literatura.png',
      categoryId: 'cat-literatura',
      categoryName: 'Literatura e Feira de Livros',
      entityId: 'ent-feira-livros',
      entityName: 'Associacao Feira de Livros de Barreiras',
      author: 'Acervo Feira de Livros',
      tags: ['fotografia', 'feira de livros'],
      status: ContentStatus.approved,
      displayOrder: 10,
    ),
    MediaItem(
      id: 'media-foto-capoeira',
      title: 'Retratos da roda de capoeira',
      description:
          'Fotografias de mestres e jovens capoeiristas durante o batizado do '
          'Coletivo Raizes do Oeste.',
      kind: MediaKind.photo,
      thumbnailUrl: 'assets/demo/poster_capoeira.png',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      entityId: 'ent-raizes-oeste',
      entityName: 'Coletivo Raizes do Oeste',
      author: 'Acervo Raizes do Oeste',
      tags: ['fotografia', 'capoeira'],
      status: ContentStatus.approved,
      displayOrder: 11,
    ),
    MediaItem(
      id: 'media-doc-hiphop',
      title: 'Documentario: vozes do Oeste',
      description:
          'Documentario sobre a historia do hip-hop em Barreiras, com relatos '
          'de MCs, DJs e grafiteiros.',
      kind: MediaKind.documentary,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/poster_hiphop.png',
      categoryId: 'cat-hiphop',
      categoryName: 'Hip-Hop',
      entityId: 'ent-crew-oeste',
      entityName: 'Crew Oeste em Movimento',
      eventId: 'evt-hiphop-doc',
      eventName: 'Vozes do Oeste - documentario',
      author: 'Crew Oeste em Movimento',
      durationSeconds: 620,
      tags: ['documentario', 'hip-hop', 'memoria'],
      status: ContentStatus.approved,
      displayOrder: 12,
    ),
    MediaItem(
      id: 'media-historia-barreiras',
      title: 'Registro historico: centro de Barreiras',
      description:
          'Selecao de imagens antigas do centro da cidade e depoimentos sobre '
          'as mudancas do comercio e das pracas.',
      kind: MediaKind.historic,
      thumbnailUrl: 'assets/demo/poster_memoria.png',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      entityId: 'ent-memoria-oeste',
      entityName: 'Instituto Memoria do Oeste',
      author: 'Instituto Memoria do Oeste',
      tags: ['registro historico', 'centro', 'patrimonio'],
      status: ContentStatus.approved,
      displayOrder: 13,
    ),
    MediaItem(
      id: 'media-poesia-sarau',
      title: 'Sarau Poesia na Praca',
      description:
          'Leituras e performances de poetas locais em um sarau aberto na '
          'Praca da Cultura.',
      kind: MediaKind.video,
      youtubeVideoId: demoYoutubeId,
      thumbnailUrl: 'assets/demo/poster_batalhas.png',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      entityId: 'ent-batalha-palavra',
      entityName: 'Batalha da Palavra',
      eventId: 'evt-slam',
      eventName: 'Slam da Palavra 2026',
      author: 'Poeta Cerrado',
      durationSeconds: 180,
      tags: ['poesia', 'sarau'],
      status: ContentStatus.approved,
      displayOrder: 14,
    ),
  ];

  static const List<CulturalSpace> spaces = [
    CulturalSpace(
      id: 'space-centro-cultural',
      name: 'Centro Cultural de Barreiras',
      description:
          'Espaco de exposicoes, oficinas e apresentacoes culturais no centro '
          'da cidade.',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      address: 'Praca da Cultura, Centro',
      neighborhood: 'Centro',
      latitude: -12.1446,
      longitude: -44.9968,
      imageUrl: 'assets/demo/hero_memoria.png',
      status: ContentStatus.approved,
    ),
    CulturalSpace(
      id: 'space-praca-mercado',
      name: 'Praca do Mercado',
      description:
          'Ponto de encontro de batalhas de rima, feiras e manifestacoes '
          'culturais.',
      categoryId: 'cat-batalhas',
      categoryName: 'Batalhas de Rima e Poesia Urbana',
      address: 'Centro',
      neighborhood: 'Centro',
      latitude: -12.1431,
      longitude: -44.9939,
      imageUrl: 'assets/demo/hero_batalhas.png',
      status: ContentStatus.approved,
    ),
    CulturalSpace(
      id: 'space-pista-skate',
      name: 'Pista Municipal de Skate',
      description:
          'Pista publica utilizada por crews e pelo projeto Skate Viva.',
      categoryId: 'cat-skate',
      categoryName: 'Skate',
      address: 'Morada da Lua',
      neighborhood: 'Morada da Lua',
      latitude: -12.1552,
      longitude: -45.0021,
      imageUrl: 'assets/demo/hero_skate.png',
      status: ContentStatus.approved,
    ),
    CulturalSpace(
      id: 'space-casa-memoria',
      name: 'Casa da Memoria',
      description:
          'Sede do Instituto Memoria do Oeste, com arquivo fotografico e '
          'biblioteca local.',
      categoryId: 'cat-memoria',
      categoryName: 'Memoria e Patrimonio',
      address: 'Rua da Memoria, Centro',
      neighborhood: 'Centro',
      latitude: -12.1412,
      longitude: -44.9987,
      imageUrl: 'assets/demo/hero_memoria.png',
      status: ContentStatus.approved,
    ),
    CulturalSpace(
      id: 'space-atelie',
      name: 'Atelie Cerrado Arte',
      description:
          'Casa-atelie aberta a visitacao com obras de artistas e artesaos '
          'locais.',
      categoryId: 'cat-artes',
      categoryName: 'Artes e Artesanato',
      address: 'Rua das Artes, Centro',
      neighborhood: 'Centro',
      latitude: -12.1422,
      longitude: -44.9951,
      imageUrl: 'assets/demo/hero_artes.png',
      status: ContentStatus.approved,
    ),
    CulturalSpace(
      id: 'space-quadra-vila',
      name: 'Quadra da Vila Brasil',
      description:
          'Espaco comunitario usado para rodas de capoeira e ensaios do '
          'coletivo Raizes do Oeste.',
      categoryId: 'cat-capoeira',
      categoryName: 'Capoeira e Cultura Popular',
      address: 'Vila Brasil',
      neighborhood: 'Vila Brasil',
      latitude: -12.1495,
      longitude: -44.9901,
      imageUrl: 'assets/demo/hero_capoeira.png',
      status: ContentStatus.approved,
    ),
  ];

  static final List<CulturalCollection> collections = [
    CulturalCollection(
      id: 'col-skate-patins',
      title: 'Skate e Patins',
      description:
          'Rodas, manobras e encontros que ocupam as ruas de Barreiras.',
      coverUrl: 'assets/demo/hero_skate.png',
      type: CollectionType.rail,
      displayOrder: 1,
      itemIds: const [
        'media-skate-pista',
        'media-patins-noturno',
        'proj-skate-crianca',
        'proj-rodas-noturnas',
      ],
    ),
    CulturalCollection(
      id: 'col-artistas',
      title: 'Artistas em destaque',
      description: 'Vozes, corpos e imagens que movem a cultura local.',
      coverUrl: 'assets/demo/hero_musica.png',
      type: CollectionType.rail,
      displayOrder: 2,
      itemIds: const [
        'art-mestre-ze',
        'art-mc-rio',
        'art-poeta-cerrado',
        'art-bia',
      ],
    ),
  ];

  static const List<HomeSection> homeSections = [
    HomeSection(
      id: 'home-hero',
      title: 'Destaques da cultura de Barreiras',
      subtitle: 'Um acervo vivo feito por muitas maos',
      type: HomeSectionType.hero,
      displayOrder: 0,
      maxItems: 6,
    ),
    HomeSection(
      id: 'home-nossa-cultura',
      title: 'Nossa Cultura',
      subtitle: 'Dez areas para descobrir, aprender e participar',
      type: HomeSectionType.categoryRail,
      displayOrder: 1,
    ),
    HomeSection(
      id: 'home-literatura',
      title: 'Feira de Livros de Barreiras',
      subtitle: 'Literatura, leitura e encontros',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-literatura',
      displayOrder: 2,
    ),
    HomeSection(
      id: 'home-capoeira',
      title: 'Capoeira em Barreiras',
      subtitle: 'Ginga, ancestralidade e comunidade',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-capoeira',
      displayOrder: 3,
    ),
    HomeSection(
      id: 'home-hiphop',
      title: 'Hip-Hop e Movimento Urbano',
      subtitle: 'A voz dos bairros e da juventude',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-hiphop',
      displayOrder: 4,
    ),
    HomeSection(
      id: 'home-batalhas',
      title: 'Batalhas de Rima',
      subtitle: 'A palavra ocupa a cidade',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-batalhas',
      displayOrder: 5,
    ),
    HomeSection(
      id: 'home-skate-patins',
      title: 'Skate e Patins',
      subtitle: 'Rodas, pistas e encontros',
      type: HomeSectionType.mediaRail,
      collectionId: 'col-skate-patins',
      displayOrder: 6,
    ),
    HomeSection(
      id: 'home-musica',
      title: 'Musica e Danca',
      subtitle: 'O som e o corpo do oeste baiano',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-musica',
      displayOrder: 7,
    ),
    HomeSection(
      id: 'home-artistas',
      title: 'Artistas em Destaque',
      subtitle: 'Quem faz a cultura acontecer',
      type: HomeSectionType.artistRail,
      displayOrder: 8,
    ),
    HomeSection(
      id: 'home-projetos',
      title: 'Projetos Culturais',
      subtitle: 'Iniciativas que transformam a cidade',
      type: HomeSectionType.projectRail,
      displayOrder: 9,
    ),
    HomeSection(
      id: 'home-memorias',
      title: 'Memorias de Barreiras',
      subtitle: 'Patrimonio, arquivo e historia viva',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-memoria',
      displayOrder: 10,
    ),
    HomeSection(
      id: 'home-teatro',
      title: 'Teatro e Artes Cenicas',
      subtitle: 'Espetaculos, mostras e a cena teatral de Barreiras',
      type: HomeSectionType.mediaRail,
      categoryId: 'cat-teatro',
      displayOrder: 11,
    ),
  ];

  static const List<HomeBanner> homeBanners = [
    HomeBanner(
      id: 'banner-nossa-cultura',
      title: 'Barreiras, cultura viva',
      subtitle: 'Um acervo feito por muitas mãos',
      imageUrl: 'assets/demo/hero_literatura.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-literatura',
      route: '/categoria/cat-literatura',
      displayOrder: 1,
    ),
    HomeBanner(
      id: 'banner-capoeira',
      title: 'Capoeira em Barreiras',
      subtitle: 'Ginga, ancestralidade e comunidade',
      imageUrl: 'assets/demo/hero_capoeira.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-capoeira',
      route: '/categoria/cat-capoeira',
      displayOrder: 2,
    ),
    HomeBanner(
      id: 'banner-hiphop',
      title: 'Hip-Hop e Batalhas de Rima',
      subtitle: 'A voz da juventude ocupa a cidade',
      imageUrl: 'assets/demo/hero_hiphop.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-hiphop',
      route: '/categoria/cat-hiphop',
      displayOrder: 3,
    ),
    HomeBanner(
      id: 'banner-skate',
      title: 'Skate e Patins',
      subtitle: 'Rodas, pistas e encontros de rua',
      imageUrl: 'assets/demo/hero_skate.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-skate',
      route: '/categoria/cat-skate',
      displayOrder: 4,
    ),
    HomeBanner(
      id: 'banner-memoria',
      title: 'Memória e Patrimônio',
      subtitle: 'Cais, catedral, casarões e história viva',
      imageUrl: 'assets/demo/hero_memoria.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-memoria',
      route: '/categoria/cat-memoria',
      displayOrder: 5,
    ),
    HomeBanner(
      id: 'banner-artes',
      title: 'Artes e Artesanato',
      subtitle: 'Mãos que contam histórias',
      imageUrl: 'assets/demo/hero_artes.png',
      imageCredit: 'Arte Barreiras Cultura',
      targetType: 'category',
      targetId: 'cat-artes',
      route: '/categoria/cat-artes',
      displayOrder: 6,
    ),
  ];
}
