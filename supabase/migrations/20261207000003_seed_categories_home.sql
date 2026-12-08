-- =============================================================================
-- BARREIRAS CULTURA - SEED DAS NOVE AREAS CULTURAIS E FILEIRAS DA HOME
-- =============================================================================

insert into cultura.categories (
  id, name, slug, description, icon, color, display_order, active
)
values
  (
    '00000000-0000-4000-8000-000000000101',
    'Literatura e Feira de Livros',
    'literatura',
    'Escritores, leitores, editoras independentes e a tradicional feira de livros de Barreiras.',
    'book',
    '#1E88E5',
    1,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000102',
    'Capoeira e Cultura Popular',
    'capoeira',
    'Rodas, mestres, grupos e manifestacoes populares que mantem viva a memoria do corpo e da ancestralidade.',
    'capoeira',
    '#2E7D32',
    2,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000103',
    'Hip-Hop',
    'hiphop',
    'MCs, DJs, grafiteiros, produtores e coletivos do movimento urbano de Barreiras.',
    'hiphop',
    '#6A1B9A',
    3,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000104',
    'Batalhas de Rima e Poesia Urbana',
    'batalhas',
    'Encontros de rima, slams e saraus que transformam pracas e ruas em palco de expressao.',
    'mic',
    '#C62828',
    4,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000105',
    'Skate',
    'skate',
    'Pistas, crews, projetos sociais e a cena do skate que ocupa a juventude de Barreiras.',
    'skate',
    '#455A64',
    5,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000106',
    'Patins',
    'patins',
    'Grupos de patinacao, encontros e manifestacoes de rua que unem esporte, musica e comunidade.',
    'patins',
    '#00897B',
    6,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000107',
    'Musica e Manifestacoes Culturais',
    'musica',
    'Bandas, cantores, dancas e festas populares que fazem o som do oeste baiano.',
    'music',
    '#AD1457',
    7,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000108',
    'Artes e Artesanato',
    'artes',
    'Atelies, artistas visuais, ceramistas e artesaos que contam historias com as maos.',
    'palette',
    '#E65100',
    8,
    true
  ),
  (
    '00000000-0000-4000-8000-000000000109',
    'Memoria e Patrimonio',
    'memoria',
    'Registros historicos, entrevistas, arquivos e lugares de memoria de Barreiras.',
    'heritage',
    '#283593',
    9,
    true
  )
on conflict (slug) do update set
  name = excluded.name,
  description = excluded.description,
  icon = excluded.icon,
  color = excluded.color,
  display_order = excluded.display_order,
  active = excluded.active;

insert into cultura.collections (
  id, title, description, collection_type, display_order, active
)
values (
  '00000000-0000-4000-8000-000000000201',
  'Skate e Patins',
  'Rodas, manobras e encontros que ocupam as ruas de Barreiras.',
  'rail',
  1,
  true
)
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  active = excluded.active;

insert into cultura.home_sections (
  id, title, subtitle, section_type, category_id, collection_id,
  display_order, active, max_items
)
values
  (
    '00000000-0000-4000-8000-000000000301',
    'Destaques da cultura de Barreiras',
    'Um acervo vivo feito por muitas maos',
    'hero',
    null,
    null,
    0,
    true,
    6
  ),
  (
    '00000000-0000-4000-8000-000000000302',
    'Nossa Cultura',
    'Nove areas para descobrir, aprender e participar',
    'category_rail',
    null,
    null,
    1,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000303',
    'Feira de Livros de Barreiras',
    'Literatura, leitura e encontros',
    'media_rail',
    '00000000-0000-4000-8000-000000000101',
    null,
    2,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000304',
    'Capoeira em Barreiras',
    'Ginga, ancestralidade e comunidade',
    'media_rail',
    '00000000-0000-4000-8000-000000000102',
    null,
    3,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000305',
    'Hip-Hop e Movimento Urbano',
    'A voz dos bairros e da juventude',
    'media_rail',
    '00000000-0000-4000-8000-000000000103',
    null,
    4,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000306',
    'Batalhas de Rima',
    'A palavra ocupa a cidade',
    'media_rail',
    '00000000-0000-4000-8000-000000000104',
    null,
    5,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000307',
    'Skate e Patins',
    'Rodas, pistas e encontros',
    'media_rail',
    null,
    '00000000-0000-4000-8000-000000000201',
    6,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000308',
    'Musica e Danca',
    'O som e o corpo do oeste baiano',
    'media_rail',
    '00000000-0000-4000-8000-000000000107',
    null,
    7,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000309',
    'Artistas em Destaque',
    'Quem faz a cultura acontecer',
    'artist_rail',
    null,
    null,
    8,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000310',
    'Projetos Culturais',
    'Iniciativas que transformam a cidade',
    'project_rail',
    null,
    null,
    9,
    true,
    12
  ),
  (
    '00000000-0000-4000-8000-000000000311',
    'Memorias de Barreiras',
    'Patrimonio, arquivo e historia viva',
    'media_rail',
    '00000000-0000-4000-8000-000000000109',
    null,
    10,
    true,
    12
  )
on conflict (id) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  section_type = excluded.section_type,
  category_id = excluded.category_id,
  collection_id = excluded.collection_id,
  display_order = excluded.display_order,
  active = excluded.active,
  max_items = excluded.max_items;
