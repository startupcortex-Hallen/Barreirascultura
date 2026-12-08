-- =============================================================================
-- Aprofundamento das telas de detalhe: artistas, coletivos e acervo audiovisual
-- Fontes: Prefeitura de Barreiras, TVE Bahia, YouTube publico dos coletivos.
-- Imagens indisponiveis usam registros ja publicados no bucket cultura-media.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Artistas e agentes culturais (hip-hop, batalhas e capoeira)
-- -----------------------------------------------------------------------------
insert into cultura.artists (id, name, artistic_name, biography, category_id, photo_url, contact, instagram_url, status, image_credit, source_url) values
('12000000-0000-4000-8000-000000000005', 'NEIU', 'NEIU', 'MC finalista da 4a edicao da Batalha dos Independentes, no oeste baiano. Disputou a final contra KINHAS e integra a cena de rima de Barreiras.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'),
('12000000-0000-4000-8000-000000000006', 'KINHAS', 'KINHAS', 'MC finalista da 4a edicao da Batalha dos Independentes, no oeste baiano. Representa a nova geracao de rimadores que ocupa pracas e anfiteatros de Barreiras.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'),
('12000000-0000-4000-8000-000000000007', 'Eduarda Leonardo', 'Duda', 'MC barreirense do bairro Sao Paulo. Foi a unica mulher a competir e venceu, ao lado de Lucas Lima, a primeira Batalha de Rimas realizada pela BDI em Barreiras, em 2023.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/slam_poesia_poster.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('12000000-0000-4000-8000-000000000008', 'Lucas Lima', 'Lucas Lima', 'MC barreirense do bairro Santa Luzia. Campeao da primeira Batalha de Rimas da BDI em Barreiras ao lado de Eduarda Leonardo, em 2023.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/hiphop_graffiti_sp_poster.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('12000000-0000-4000-8000-000000000009', 'Vitor Carvalho', 'Vitor Carvalho', 'Organizador da Batalha dos Independentes (BDI). A frente do coletivo, articula encontros de rima com jovens de 16 a 30 anos de diversos bairros de Barreiras e de Luis Eduardo Magalhaes.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('12000000-0000-4000-8000-000000000010', 'Itamar Oliveira', 'Mestre Itamar Oliveira', 'Mestre de capoeira responsavel pelas oficinas de capoeira do projeto A Cor da Cultura: Ogunhe, da Casa de Pai Ogum, no bairro Santa Luzia. Formou jovens de 8 a 16 anos em tecnica, gingado e musicalidade.', '00000000-0000-4000-8000-000000000102', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/capoeira_roda_angola_poster.jpg', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/projeto-a-cor-da-cultura-ogunhe-finaliza-oficinas-com-roda-de-capoeira/')
on conflict (id) do update set
  name = excluded.name,
  artistic_name = excluded.artistic_name,
  biography = excluded.biography,
  category_id = excluded.category_id,
  photo_url = excluded.photo_url,
  contact = excluded.contact,
  instagram_url = excluded.instagram_url,
  status = excluded.status,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Coletivo Batalha dos Independentes
-- -----------------------------------------------------------------------------
insert into cultura.entities (id, name, slug, description, history, category_id, logo_url, cover_url, contact, email, instagram_url, youtube_url, whatsapp, address, neighborhood, district, latitude, longitude, status, image_credit, source_url) values
('11000000-0000-4000-8000-000000000008', 'Batalha dos Independentes (BDI)', 'batalha-dos-independentes', 'Coletivo de batalha de rimas de Barreiras que reune MCs de diversos bairros e tambem de Luis Eduardo Magalhaes.', 'A BDI completou um ano de existencia em 2023 e organizou, com apoio da Prefeitura, a primeira batalha de rimas no Anfiteatro da Praca da Juventude Esmail Figueiredo, no bairro Morada da Lua. O coletivo chegou a reunir 16 MCs e encontros semanais com cerca de 500 jovens.', '00000000-0000-4000-8000-000000000104', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg', NULL, NULL, NULL, NULL, NULL, 'Anfiteatro da Praca da Juventude Esmail Figueiredo', 'Morada da Lua', 'Barreiras', NULL, NULL, 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/')
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  description = excluded.description,
  history = excluded.history,
  category_id = excluded.category_id,
  logo_url = excluded.logo_url,
  cover_url = excluded.cover_url,
  address = excluded.address,
  neighborhood = excluded.neighborhood,
  district = excluded.district,
  status = excluded.status,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Projetos que sustentam as telas de detalhe
-- -----------------------------------------------------------------------------
insert into cultura.projects (id, title, slug, description, objectives, category_id, entity_id, cover_url, location, neighborhood, latitude, longitude, start_date, end_date, collaborators, status, image_credit, source_url) values
('13000000-0000-4000-8000-000000000012', 'Batalha dos Independentes - 1a Batalha de Rimas de Barreiras', 'batalha-dos-independentes-2023', 'Primeira batalha de rimas organizada pela BDI em Barreiras, no Anfiteatro da Praca da Juventude Esmail Figueiredo, com oito duplas, apresentacoes de poesia e danca e apoio da Prefeitura.', 'Demonstrar a riqueza do hip-hop local, abrir espaco para a juventude e consolidar encontros regulares de rima na cidade.', '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg', 'Anfiteatro da Praca da Juventude Esmail Figueiredo', 'Morada da Lua', NULL, NULL, '2023-08-05', NULL, '{"Vitor Carvalho","Eduarda Leonardo","Lucas Lima"}', 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('13000000-0000-4000-8000-000000000013', 'Roda do Cais - capoeira em Barreiras', 'roda-do-cais', 'Encontro de capoeira realizado no Cais do Rio Grande, reunindo rodas, mestres e praticantes da cidade.', 'Ocupar o cais com capoeira e fortalecer o encontro entre grupos e comunidade.', '00000000-0000-4000-8000-000000000102', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/capoeira_roda_angola_banner.jpg', 'Cais do Rio Grande', 'Centro', NULL, NULL, NULL, NULL, '{}', 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://www.youtube.com/watch?v=r0DFluvD1e8'),
('13000000-0000-4000-8000-000000000014', 'FaraOeste - Batalhas de MCs do Oeste', 'faraoeste-batalhas-de-mcs', 'Batalhas de MCs realizadas no oeste baiano, com duelos de improviso, seletivas e finais que circulam pela regiao.', 'Fortalecer a cultura hip-hop regional e dar palco a rimadores do oeste da Bahia.', '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/hiphop_graffiti_sp_banner.jpg', 'Barreiras e regiao oeste', 'Barreiras', NULL, NULL, NULL, NULL, '{}', 'approved', 'Imagem ilustrativa do acervo Barreiras Cultura', 'https://www.youtube.com/@FAR%C3%81OESTE-BatalhadeMCs')
on conflict (id) do update set
  title = excluded.title,
  slug = excluded.slug,
  description = excluded.description,
  objectives = excluded.objectives,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  cover_url = excluded.cover_url,
  location = excluded.location,
  neighborhood = excluded.neighborhood,
  start_date = excluded.start_date,
  end_date = excluded.end_date,
  collaborators = excluded.collaborators,
  status = excluded.status,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Acervo audiovisual real: hip-hop e batalhas
-- -----------------------------------------------------------------------------
insert into cultura.media (id, title, description, kind, youtube_video_id, thumbnail_url, storage_path, external_url, category_id, entity_id, project_id, artist_id, author, recorded_at, duration_seconds, tags, visibility, status, featured, display_order, image_credit, source_url) values
('14000000-0000-4000-8000-000000000019', 'FaraOeste 259a - Menegasse vs PH21', 'Primeira fase da pre-seletiva do Duelo Nacional Regional Barreiro, na 259a edicao da FaraOeste, batalha de MCs do oeste baiano.', 'video', 'whlXzvd-Jtk', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', '13000000-0000-4000-8000-000000000014', NULL, 'FaraOeste - Batalha de MCs', NULL, NULL, '{"hip-hop","batalha de rima","faraoeste"}', 'public', 'approved', true, 19, 'YouTube / FaraOeste', 'https://www.youtube.com/watch?v=whlXzvd-Jtk'),
('14000000-0000-4000-8000-000000000020', 'FaraOeste 261a - SAYD vs CK do AC (final)', 'Final da 261a FaraOeste, edicao das reliquias #3, com SAYD enfrentando CK do AC.', 'video', 'b6EFz4_6ucU', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', '13000000-0000-4000-8000-000000000014', NULL, 'FaraOeste - Batalha de MCs', NULL, NULL, '{"hip-hop","batalha de rima","final"}', 'public', 'approved', true, 20, 'YouTube / FaraOeste', 'https://www.youtube.com/watch?v=b6EFz4_6ucU'),
('14000000-0000-4000-8000-000000000021', 'FaraOeste 261a - HG vs CK do AC (semifinal)', 'Semifinal da 261a FaraOeste, edicao das reliquias #3.', 'video', 'lYd6jMJikXM', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', '13000000-0000-4000-8000-000000000014', NULL, 'FaraOeste - Batalha de MCs', NULL, NULL, '{"hip-hop","batalha de rima"}', 'public', 'approved', false, 21, 'YouTube / FaraOeste', 'https://www.youtube.com/watch?v=lYd6jMJikXM'),
('14000000-0000-4000-8000-000000000022', 'FaraOeste 261a - SAYD vs VEENE (semifinal)', 'Semifinal da 261a FaraOeste, edicao das reliquias #3.', 'video', 'zA6leJdb0k0', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', '13000000-0000-4000-8000-000000000014', NULL, 'FaraOeste - Batalha de MCs', NULL, NULL, '{"hip-hop","batalha de rima"}', 'public', 'approved', false, 22, 'YouTube / FaraOeste', 'https://www.youtube.com/watch?v=zA6leJdb0k0'),
('14000000-0000-4000-8000-000000000023', 'FaraOeste 261a - HG vs MAIA (primeira fase)', 'Primeira fase da 261a FaraOeste, edicao das reliquias #3.', 'video', 'rcroszn76Go', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', '11000000-0000-4000-8000-000000000005', '13000000-0000-4000-8000-000000000014', NULL, 'FaraOeste - Batalha de MCs', NULL, NULL, '{"hip-hop","batalha de rima"}', 'public', 'approved', false, 23, 'YouTube / FaraOeste', 'https://www.youtube.com/watch?v=rcroszn76Go'),
('14000000-0000-4000-8000-000000000024', 'Batalha dos Independentes - NEIU x KINHAS (final)', 'Final da 4a edicao da Batalha dos Independentes, com NEIU e KINHAS disputando o titulo no oeste baiano.', 'video', '5zWMyV5mOyQ', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000005', 'Batalha dos Independentes', NULL, NULL, '{"batalha de rima","hip-hop","bdi"}', 'public', 'approved', true, 24, 'YouTube / Batalha dos Independentes', 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'),
('14000000-0000-4000-8000-000000000025', 'Batalha de rap em Barreiras', 'Registro de batalha de rap realizada em Barreiras, com rimas improvisadas e participacao da juventude local.', 'video', 'R3WbI_RW7xY', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', NULL, 'Lynn_domar', NULL, NULL, '{"batalha de rima","barreiras"}', 'public', 'approved', false, 25, 'YouTube / Lynn_domar', 'https://www.youtube.com/watch?v=R3WbI_RW7xY'),
('14000000-0000-4000-8000-000000000026', 'Hungria Hip Hop Show em Barreiras', 'Registro do show de Hungria Hip Hop em Barreiras, um dos grandes nomes do rap nacional a passar pela cidade.', 'video', '4ZLfofoV7eE', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000103', NULL, NULL, NULL, 'Smart Tube', NULL, NULL, '{"hip-hop","show","barreiras"}', 'public', 'approved', false, 26, 'YouTube / Smart Tube', 'https://www.youtube.com/watch?v=4ZLfofoV7eE')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  kind = excluded.kind,
  youtube_video_id = excluded.youtube_video_id,
  thumbnail_url = excluded.thumbnail_url,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  artist_id = excluded.artist_id,
  author = excluded.author,
  tags = excluded.tags,
  visibility = excluded.visibility,
  status = excluded.status,
  featured = excluded.featured,
  display_order = excluded.display_order,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- Fotografias de cena para os artistas do hip-hop e da capoeira
insert into cultura.media (id, title, description, kind, youtube_video_id, thumbnail_url, storage_path, external_url, category_id, entity_id, project_id, artist_id, author, recorded_at, duration_seconds, tags, visibility, status, featured, display_order, image_credit, source_url) values
('14000000-0000-4000-8000-000000000027', 'NEIU na final da Batalha dos Independentes', 'Registro de referencia do MC NEIU na final da 4a edicao da Batalha dos Independentes.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000005', 'Acervo Barreiras Cultura', NULL, NULL, '{"neiu","bdi","batalha de rima"}', 'public', 'approved', false, 27, 'Imagem ilustrativa do acervo', 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'),
('14000000-0000-4000-8000-000000000028', 'KINHAS na final da Batalha dos Independentes', 'Registro de referencia do MC KINHAS na final da 4a edicao da Batalha dos Independentes.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000006', 'Acervo Barreiras Cultura', NULL, NULL, '{"kinhas","bdi","batalha de rima"}', 'public', 'approved', false, 28, 'Imagem ilustrativa do acervo', 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'),
('14000000-0000-4000-8000-000000000029', 'Duda e Lucas Lima campeoes da 1a Batalha de Rimas', 'Eduarda Leonardo (Duda) e Lucas Lima venceram a primeira Batalha de Rimas realizada pela BDI em Barreiras, em 2023.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000007', 'Acervo Barreiras Cultura', NULL, NULL, '{"duda","lucas lima","campeoes"}', 'public', 'approved', false, 29, 'Imagem ilustrativa do acervo', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('14000000-0000-4000-8000-000000000030', 'Lucas Lima na Batalha de Rimas de Barreiras', 'Registro de referencia do MC Lucas Lima, campeao da primeira Batalha de Rimas da BDI em Barreiras.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_poster.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000008', 'Acervo Barreiras Cultura', NULL, NULL, '{"lucas lima","batalha de rima"}', 'public', 'approved', false, 30, 'Imagem ilustrativa do acervo', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('14000000-0000-4000-8000-000000000031', 'Vitor Carvalho e a organizacao da BDI', 'Registro de referencia do organizador da Batalha dos Independentes e da articulacao com a juventude de Barreiras.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000104', '11000000-0000-4000-8000-000000000008', '13000000-0000-4000-8000-000000000012', '12000000-0000-4000-8000-000000000009', 'Acervo Barreiras Cultura', NULL, NULL, '{"vitor carvalho","bdi","juventude"}', 'public', 'approved', false, 31, 'Imagem ilustrativa do acervo', 'https://barreiras.ba.gov.br/cultura-do-hip-hop-e-batalha-de-rimas-foram-destaques-no-final-de-semana-em-barreiras/'),
('14000000-0000-4000-8000-000000000032', 'Mestre Itamar Oliveira e a roda do Ogunhe', 'Registro de referencia da roda de capoeira do projeto A Cor da Cultura: Ogunhe, na Praca Castro Alves.', 'photo', NULL, 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/capoeira_roda_angola_poster.jpg', NULL, NULL, '00000000-0000-4000-8000-000000000102', '11000000-0000-4000-8000-000000000006', '13000000-0000-4000-8000-000000000004', '12000000-0000-4000-8000-000000000010', 'Acervo Barreiras Cultura', NULL, NULL, '{"capoeira","ogunhe","mestre itamar"}', 'public', 'approved', false, 32, 'Imagem ilustrativa do acervo', 'https://barreiras.ba.gov.br/projeto-a-cor-da-cultura-ogunhe-finaliza-oficinas-com-roda-de-capoeira/')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  kind = excluded.kind,
  youtube_video_id = excluded.youtube_video_id,
  thumbnail_url = excluded.thumbnail_url,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  artist_id = excluded.artist_id,
  author = excluded.author,
  tags = excluded.tags,
  visibility = excluded.visibility,
  status = excluded.status,
  featured = excluded.featured,
  display_order = excluded.display_order,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Acervo audiovisual real: capoeira
-- -----------------------------------------------------------------------------
insert into cultura.media (id, title, description, kind, youtube_video_id, thumbnail_url, storage_path, external_url, category_id, entity_id, project_id, artist_id, author, recorded_at, duration_seconds, tags, visibility, status, featured, display_order, image_credit, source_url) values
('14000000-0000-4000-8000-000000000033', 'Roda do Cais em Barreiras', 'Roda de capoeira realizada no Cais do Rio Grande, em Barreiras, registrada como um dos encontros de sucesso da capoeira local.', 'video', 'r0DFluvD1e8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', NULL, '13000000-0000-4000-8000-000000000013', NULL, 'Dream Cursos Br', NULL, NULL, '{"capoeira","roda do cais","barreiras"}', 'public', 'approved', true, 33, 'YouTube / Dream Cursos Br', 'https://www.youtube.com/watch?v=r0DFluvD1e8'),
('14000000-0000-4000-8000-000000000034', 'Mestre Gilvan em Barreiras', 'Registro de Mestre Gilvan em Barreiras, com roda e musicalidade da capoeira.', 'video', '4nbIlO6rRrU', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', NULL, NULL, NULL, 'Mestre Gilvan Camarada', NULL, NULL, '{"capoeira","mestre gilvan"}', 'public', 'approved', false, 34, 'YouTube / Mestre Gilvan Camarada', 'https://www.youtube.com/watch?v=4nbIlO6rRrU'),
('14000000-0000-4000-8000-000000000035', 'Capoeira Esquiva em Barreiras', 'Registro de capoeira do Grupo Esquiva em Barreiras, com roda e participacao da comunidade.', 'video', 'Y2N8DnB19u8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', '11000000-0000-4000-8000-000000000001', NULL, NULL, 'Luigi Lima de Souza', NULL, NULL, '{"capoeira","grupo esquiva","barreiras"}', 'public', 'approved', true, 35, 'YouTube / Luigi Lima de Souza', 'https://www.youtube.com/watch?v=Y2N8DnB19u8'),
('14000000-0000-4000-8000-000000000036', 'Roda de capoeira no centro de Barreiras', 'Roda de capoeira realizada no centro da cidade, em Barreiras.', 'video', 'JeypXv6i7X0', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', NULL, NULL, NULL, 'Historia de Barreiras', NULL, NULL, '{"capoeira","centro","barreiras"}', 'public', 'approved', false, 36, 'YouTube / Historia de Barreiras', 'https://www.youtube.com/watch?v=JeypXv6i7X0'),
('14000000-0000-4000-8000-000000000037', 'Encontro de capoeira no clube ABCD', 'Encontro de capoeira e roda realizada no clube ABCD, em Barreiras.', 'video', 'Dc0le8rrXPY', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', NULL, '13000000-0000-4000-8000-000000000013', NULL, 'EDS Divulgacoes', NULL, NULL, '{"capoeira","encontro","roda"}', 'public', 'approved', false, 37, 'YouTube / EDS Divulgacoes', 'https://www.youtube.com/watch?v=Dc0le8rrXPY'),
('14000000-0000-4000-8000-000000000038', 'Capoeira Arte Dende - roda na sede', 'Roda de capoeira na sede da Escola de Capoeira Arte Dende, com Mestre Jorge, em Barreiras.', 'video', 'HLXqlZbndAA', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000102', NULL, NULL, NULL, 'Canal Capoeira Arte Dende', NULL, NULL, '{"capoeira","arte dende","mestre jorge"}', 'public', 'approved', false, 38, 'YouTube / Capoeira Arte Dende', 'https://www.youtube.com/watch?v=HLXqlZbndAA')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  kind = excluded.kind,
  youtube_video_id = excluded.youtube_video_id,
  thumbnail_url = excluded.thumbnail_url,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  artist_id = excluded.artist_id,
  author = excluded.author,
  tags = excluded.tags,
  visibility = excluded.visibility,
  status = excluded.status,
  featured = excluded.featured,
  display_order = excluded.display_order,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Acervo audiovisual real: literatura, skate, patins, musica, artes e memoria
-- -----------------------------------------------------------------------------
insert into cultura.media (id, title, description, kind, youtube_video_id, thumbnail_url, storage_path, external_url, category_id, entity_id, project_id, artist_id, author, recorded_at, duration_seconds, tags, visibility, status, featured, display_order, image_credit, source_url) values
('14000000-0000-4000-8000-000000000039', 'Festival Literario Ancestralidade acontece em Barreiras', 'Reportagem da TVE Bahia sobre o Festival Literario Ancestralidade, Fazeres e Expressoes Afro-Brasileiras, realizado em Barreiras.', 'documentary', 'au99M22eJn8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000101', NULL, '13000000-0000-4000-8000-000000000003', NULL, 'TVE Bahia', NULL, NULL, '{"literatura","ancestralidade","festival"}', 'public', 'approved', true, 39, 'YouTube / TVE Bahia', 'https://www.youtube.com/watch?v=au99M22eJn8'),
('14000000-0000-4000-8000-000000000040', 'Viva a Literatura de Barreiras e Cotegipe', 'Registro sobre a literatura e a memoria cultural de Barreiras e Cotegipe.', 'documentary', 'w2-db1z28S8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000101', NULL, NULL, NULL, 'Sol do Oeste', NULL, NULL, '{"literatura","barreiras","cotegipe"}', 'public', 'approved', false, 40, 'YouTube / Sol do Oeste', 'https://www.youtube.com/watch?v=w2-db1z28S8'),
('14000000-0000-4000-8000-000000000041', 'Manual na borda do cais - skate em Barreiras', 'Skatista mandando manobra na borda do Cais do Rio Grande, em Barreiras.', 'video', 'OvOwbdrU_as', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000105', NULL, '13000000-0000-4000-8000-000000000006', NULL, 'Siriguela_sk8', NULL, NULL, '{"skate","cais","barreiras"}', 'public', 'approved', true, 41, 'YouTube / Siriguela_sk8', 'https://www.youtube.com/watch?v=OvOwbdrU_as'),
('14000000-0000-4000-8000-000000000042', 'Roller de patins na City Barreiras', 'Registro de rolê de patins pelas ruas de Barreiras, com a cena de patinacao local.', 'video', 'VjoM4PKpCn0', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000106', NULL, NULL, NULL, 'Roller na City Barreiras Bahia', NULL, NULL, '{"patins","roller","barreiras"}', 'public', 'approved', true, 42, 'YouTube / Roller na City Barreiras', 'https://www.youtube.com/watch?v=VjoM4PKpCn0'),
('14000000-0000-4000-8000-000000000043', 'Fernandinha, Rey Vaqueiro e Wesley Safadao em Barreiras', 'Registro do Forro So Presta Assim, em Barreiras, com Fernandinha, Rey Vaqueiro e Wesley Safadao.', 'video', 'yTdskZHA-Ic', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000107', NULL, '13000000-0000-4000-8000-000000000010', NULL, 'Fernandinha', NULL, NULL, '{"forro","musica","barreiras"}', 'public', 'approved', false, 43, 'YouTube / Fernandinha', 'https://www.youtube.com/watch?v=yTdskZHA-Ic'),
('14000000-0000-4000-8000-000000000044', 'Sao Joao na Bahia - Barreiras', 'Registro do Sao Joao de Barreiras, com apresentacao de Lauana Prado e a festa junina da cidade.', 'video', '9F5_sseP26I', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000107', NULL, '13000000-0000-4000-8000-000000000010', NULL, 'Lauana Prado', NULL, NULL, '{"sao joao","forro","barreiras"}', 'public', 'approved', true, 44, 'YouTube / Lauana Prado', 'https://www.youtube.com/watch?v=9F5_sseP26I'),
('14000000-0000-4000-8000-000000000045', 'Lavagem do Kimarrei em Barreiras', 'Registro da Lavagem do Kimarrei, festa que abre o calendario cultural de Barreiras no Cais do Rio Grande.', 'video', 'MaHDN8MmA3A', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000107', '11000000-0000-4000-8000-000000000003', '13000000-0000-4000-8000-000000000008', NULL, 'Marco Aurelio Regis', NULL, NULL, '{"lavagem do kimarrei","cais","cultura popular"}', 'public', 'approved', true, 45, 'YouTube / Marco Aurelio Regis', 'https://www.youtube.com/watch?v=MaHDN8MmA3A'),
('14000000-0000-4000-8000-000000000046', 'Carnaval de Barreiras 2026 - Igor Kannario', 'Registro do Carnaval de Barreiras 2026 com Igor Kannario, no circuito da festa.', 'video', 'VUGBN_AMEkM', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000107', NULL, '13000000-0000-4000-8000-000000000009', NULL, 'Jeansilveira', NULL, NULL, '{"carnaval","barreiras","2026"}', 'public', 'approved', false, 46, 'YouTube / Jeansilveira', 'https://www.youtube.com/watch?v=VUGBN_AMEkM'),
('14000000-0000-4000-8000-000000000047', 'Artesanato em Barreiras', 'Registro sobre o artesanato produzido em Barreiras e os saberes manuais da cidade.', 'documentary', 'vND6mawAGg8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000108', NULL, NULL, NULL, 'Lucas Daniel', NULL, NULL, '{"artesanato","artes","barreiras"}', 'public', 'approved', true, 47, 'YouTube / Lucas Daniel', 'https://www.youtube.com/watch?v=vND6mawAGg8'),
('14000000-0000-4000-8000-000000000048', 'Cais de Barreiras - fim de tarde', 'Registro do Cais do Rio Grande ao fim da tarde, paisagem e memoria de Barreiras.', 'video', 'WOfT6T041QE', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000109', NULL, NULL, NULL, 'Historia de Barreiras', NULL, NULL, '{"cais","memoria","barreiras"}', 'public', 'approved', false, 48, 'YouTube / Historia de Barreiras', 'https://www.youtube.com/watch?v=WOfT6T041QE'),
('14000000-0000-4000-8000-000000000049', 'Passeando pelo Cais e Centro Historico de Barreiras', 'Passeio pelo Cais e pelo centro historico de Barreiras, com olhar sobre o patrimonio da cidade.', 'documentary', 'MU8OF6BIbqg', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000109', NULL, NULL, NULL, 'Marcela Sevla', NULL, NULL, '{"centro historico","cais","patrimonio"}', 'public', 'approved', true, 49, 'YouTube / Marcela Sevla', 'https://www.youtube.com/watch?v=MU8OF6BIbqg'),
('14000000-0000-4000-8000-000000000050', 'Museu Napoleao Macedo', 'Registro do Museu Napoleao Macedo, na Rua Barao de Cotegipe, centro de Barreiras.', 'video', 'ArvQ36WuL7s', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000109', NULL, NULL, NULL, 'Historia de Barreiras', NULL, NULL, '{"museu","memoria","barreiras"}', 'public', 'approved', false, 50, 'YouTube / Historia de Barreiras', 'https://www.youtube.com/watch?v=ArvQ36WuL7s')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  kind = excluded.kind,
  youtube_video_id = excluded.youtube_video_id,
  thumbnail_url = excluded.thumbnail_url,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  artist_id = excluded.artist_id,
  author = excluded.author,
  tags = excluded.tags,
  visibility = excluded.visibility,
  status = excluded.status,
  featured = excluded.featured,
  display_order = excluded.display_order,
  image_credit = excluded.image_credit,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Fileiras da home (garante que as areas novas aparecem no inicio)
-- -----------------------------------------------------------------------------
update cultura.home_sections
set cover_url = 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg',
    image_credit = 'Imagem ilustrativa do acervo Barreiras Cultura',
    image_source_url = 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'
where id = '00000000-0000-4000-8000-000000000305';

update cultura.home_sections
set cover_url = 'https://kybqgnghxeyahdsgzvlx.supabase.co/storage/v1/object/public/cultura-media/seed/batalha_rap_banner.jpg',
    image_credit = 'Imagem ilustrativa do acervo Barreiras Cultura',
    image_source_url = 'https://www.youtube.com/watch?v=5zWMyV5mOyQ'
where id = '00000000-0000-4000-8000-000000000306';
