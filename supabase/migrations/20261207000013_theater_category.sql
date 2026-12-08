-- =============================================================================
-- Teatro e Artes Cenicas de Barreiras
-- Fontes: Prefeitura de Barreiras, Portal do Cerrado, Mostra de Teatro do
-- Velho Chico, Rede de Teatro do Velho Chico, A Tarde e YouTube publico.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Nova area cultural
-- -----------------------------------------------------------------------------
insert into cultura.categories (id, name, slug, description, icon, color, cover_url, image_credit, image_source_url, source_url, display_order, active) values
('00000000-0000-4000-8000-000000000110', 'Teatro e Artes Cenicas', 'teatro', 'Teatro, artes cenicas, mostras, espetaculos e formacao teatral em Barreiras. A cena local reune a Escola Municipal de Teatro (ESMUTE), a Rede de Teatro do Velho Chico e grupos convidados de toda a Bahia, com programacao gratuita e formacao de publico.', 'theater', '#6D4C41', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/11/capa-38.jpg', 'Erica Daniela | Cena de Dentro - Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/12a-mostra-de-teatro-do-velho-chico-inicia-etapa-de-espetaculos-e-reune-festivais-baianos-em-barreiras/', 'https://mostra.teatrovelhochico.com.br/', 10, true)
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  description = excluded.description,
  icon = excluded.icon,
  color = excluded.color,
  cover_url = excluded.cover_url,
  image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url,
  source_url = excluded.source_url,
  display_order = excluded.display_order,
  active = excluded.active;

-- -----------------------------------------------------------------------------
-- Entidades e coletivos de teatro
-- -----------------------------------------------------------------------------
insert into cultura.entities (id, name, slug, description, history, category_id, logo_url, cover_url, contact, email, instagram_url, youtube_url, whatsapp, address, neighborhood, district, latitude, longitude, status, image_credit, image_source_url, source_url) values
('11000000-0000-4000-8000-000000000009', 'Escola Municipal de Teatro de Barreiras (ESMUTE)', 'escola-municipal-de-teatro-de-barreiras', 'Equipamento artistico-pedagogico da Secretaria Municipal de Cultura e Turismo, pioneiro no ensino tecnico de artes cenicas no territorio da Bacia do Rio Grande. Oferece curso livre de teatro, oficinas e montagens com criancas, jovens e adultos.', 'A Escola Municipal de Teatro de Barreiras e uma politica publica de formacao continuada em teatro. Em 2023 completou sete anos de atuacao e segue formando artistas e publico, com mostra artistica anual e apresentacoes em escolas e espacos culturais da cidade.', '00000000-0000-4000-8000-000000000110', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', NULL, NULL, 'https://www.instagram.com/esmutebarreiras/', NULL, NULL, 'Centro', 'Centro', 'Barreiras', -12.1478658, -44.9975388, 'approved', 'Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'https://barreiras.ba.gov.br/escola-municipal-de-teatro-promove-mostra-artistica-e-valoriza-novos-talentos-da-cena-cultural-de-barreiras/'),
('11000000-0000-4000-8000-000000000010', 'Rede de Teatro do Velho Chico', 'rede-de-teatro-do-velho-chico', 'Articulacao de grupos, artistas e coletivos de teatro do territorio do Velho Chico. Realiza a Mostra de Teatro do Velho Chico, um dos principais encontros de artes cenicas do interior da Bahia.', 'A Mostra nasceu em 2015 da articulacao da Rede de Teatro do Velho Chico e chega a 12a edicao em 2026, realizada em Barreiras com espetaculos, oficinas, palestras e o 4o Coloquio de Mostras e Festivais de Teatro da Bahia. A programacao e gratuita e reune grupos de diversas cidades e estados.', '00000000-0000-4000-8000-000000000110', 'https://mostra.teatrovelhochico.com.br/wp-content/uploads/2026/10/site-12-logo-solo-scaled.png', 'https://mostra.teatrovelhochico.com.br/wp-content/uploads/2026/10/12a-MOSTRA-fotos-espetaculos-scaled.png', NULL, 'contato@teatrovelhochico.com.br', 'https://www.instagram.com/rededeteatrovelhochico/', 'https://www.youtube.com/watch?v=2uG_onr7l0w', NULL, 'Barreiras', 'Centro', 'Barreiras', -12.1446, -44.9968, 'approved', 'Rede de Teatro do Velho Chico', 'https://mostra.teatrovelhochico.com.br/', 'https://mostra.teatrovelhochico.com.br/')
on conflict (id) do update set
  name = excluded.name,
  slug = excluded.slug,
  description = excluded.description,
  history = excluded.history,
  category_id = excluded.category_id,
  logo_url = excluded.logo_url,
  cover_url = excluded.cover_url,
  contact = excluded.contact,
  email = excluded.email,
  instagram_url = excluded.instagram_url,
  youtube_url = excluded.youtube_url,
  address = excluded.address,
  neighborhood = excluded.neighborhood,
  district = excluded.district,
  latitude = excluded.latitude,
  longitude = excluded.longitude,
  status = excluded.status,
  image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Projetos de teatro
-- -----------------------------------------------------------------------------
insert into cultura.projects (id, title, slug, description, objectives, category_id, entity_id, cover_url, location, neighborhood, latitude, longitude, start_date, end_date, collaborators, status, image_credit, image_source_url, source_url) values
('13000000-0000-4000-8000-000000000015', 'Mostra de Teatro do Velho Chico - A Margem do Agora', 'mostra-de-teatro-do-velho-chico-2026', '12a edicao da Mostra de Teatro do Velho Chico, realizada em Barreiras entre 16 e 29 de novembro de 2026. A programacao reune espetaculos, oficinas, palestras e o 4o Coloquio de Mostras e Festivais de Teatro da Bahia, com 20 espetaculos, 8 atividades formativas, 117 artistas e 19 cidades e territorios.', 'Democratizar o acesso as artes cenicas, promover o intercambio entre grupos baianos e nacionais e fortalecer a formacao de publico no oeste baiano.', '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/11/capa-38.jpg', 'Auditorio do CETEP Bacia do Rio Grande e UNEB Campus IX', 'Flamengo', -12.1420834, -44.9663984, '2026-11-16', '2026-11-29', '{"Rede de Teatro do Velho Chico","Escola Municipal de Teatro de Barreiras","Cia de Teatro Mistura","Cia Asa","Coletivo Dupla de Dois","Shico do Mamulengo"}', 'approved', 'Erica Daniela | Cena de Dentro - Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/11/capa-38.jpg', 'https://mostra.teatrovelhochico.com.br/'),
('13000000-0000-4000-8000-000000000016', 'Escola Municipal de Teatro de Barreiras - formacao e mostra artistica', 'escola-municipal-de-teatro-formacao-e-mostra', 'Programa de formacao teatral gratuita da Secretaria Municipal de Cultura e Turismo, com curso livre de teatro, oficinas e mostra artistica com criancas, jovens e adultos.', 'Ampliar o acesso as artes cenicas, estimular a criacao teatral e revelar novos talentos em Barreiras.', '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000009', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'Centro Cultural Rivelino Silva de Carvalho', 'Centro', -12.1478658, -44.9975388, NULL, NULL, '{"Secretaria Municipal de Cultura e Turismo"}', 'approved', 'Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'https://barreiras.ba.gov.br/escola-municipal-de-teatro-promove-mostra-artistica-e-valoriza-novos-talentos-da-cena-cultural-de-barreiras/')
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
  latitude = excluded.latitude,
  longitude = excluded.longitude,
  start_date = excluded.start_date,
  end_date = excluded.end_date,
  collaborators = excluded.collaborators,
  status = excluded.status,
  image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Temporadas/eventos de teatro
-- -----------------------------------------------------------------------------
insert into cultura.events (id, title, description, category_id, entity_id, project_id, cover_url, location, neighborhood, latitude, longitude, start_at, end_at, status, image_credit, image_source_url, source_url) values
('18000000-0000-4000-8000-000000000001', '12a Mostra de Teatro do Velho Chico - CETEP Bacia do Rio Grande', 'Etapa de espetaculos da 12a Mostra de Teatro do Velho Chico no auditorio do CETEP Bacia do Rio Grande. A programacao inclui as linhas O Riso e a Crianca, Protagonismo Feminino e Corpo em Cena, alem do 4o Coloquio de Mostras e Festivais de Teatro da Bahia.', '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', '13000000-0000-4000-8000-000000000015', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/11/capa-38.jpg', 'Auditorio do CETEP Bacia do Rio Grande - Av. Antonio Carlos Magalhaes, 2600', 'Flamengo', -12.1420834, -44.9663984, '2026-11-16 16:00:00-03', '2026-11-29 22:00:00-03', 'approved', 'Erica Daniela | Cena de Dentro - Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/11/capa-38.jpg', 'https://barreiras.ba.gov.br/12a-mostra-de-teatro-do-velho-chico-inicia-etapa-de-espetaculos-e-reune-festivais-baianos-em-barreiras/'),
('18000000-0000-4000-8000-000000000002', '12a Mostra de Teatro do Velho Chico - UNEB Campus IX', 'Sessoes da 12a Mostra de Teatro do Velho Chico no auditorio e na Sala de Video da UNEB Campus IX, em Barreiras, com espetaculos da programacao oficial e atividades formativas.', '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', '13000000-0000-4000-8000-000000000015', 'https://mostra.teatrovelhochico.com.br/wp-content/uploads/2026/10/12a-MOSTRA-fotos-espetaculos-scaled.png', 'Auditorio da UNEB Campus IX - Av. Antonio Carlos Magalhaes, 3774', 'Flamengo', -12.1429497, -44.9626093, '2026-11-16 16:00:00-03', '2026-11-29 22:00:00-03', 'approved', 'Rede de Teatro do Velho Chico', 'https://mostra.teatrovelhochico.com.br/', 'https://mostra.teatrovelhochico.com.br/'),
('18000000-0000-4000-8000-000000000003', 'Mostra Artistica da Escola Municipal de Teatro de Barreiras', 'Mostra artistica da Escola Municipal de Teatro no Centro Cultural Rivelino Silva de Carvalho, com as cenas teatrais Um fio de nos, Marias em cena, Terra em transe e A menina e o pote magico do futuro, construidas por criancas e jovens durante o processo formativo.', '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000009', '13000000-0000-4000-8000-000000000016', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'Centro Cultural Rivelino Silva de Carvalho', 'Centro', -12.1478658, -44.9975388, '2026-06-16 18:00:00-03', NULL, 'approved', 'Prefeitura de Barreiras', 'https://barreiras.ba.gov.br/wp-content/uploads/2026/06/capa-34.jpg', 'https://barreiras.ba.gov.br/escola-municipal-de-teatro-promove-mostra-artistica-e-valoriza-novos-talentos-da-cena-cultural-de-barreiras/'),
('18000000-0000-4000-8000-000000000004', 'Sesc Encena - Os Ossos da Casa de Minha Mae', 'Performance da Cia de Teatro Mistura, de Ibotirama, com encenacao de Rafaella Tuxa e atuacao de Vania Nogueira, apresentada na programacao cultural do Sesc Barreiras.', '00000000-0000-4000-8000-000000000110', NULL, NULL, 'https://i.ytimg.com/vi/HxRGDMq3YLU/hqdefault.jpg', 'Sesc Barreiras - Rua Porto Velho, 137', 'Santo Antonio', -12.1186110, -44.9973155, NULL, NULL, 'approved', 'YouTube / Cia de Teatro Mistura', 'https://www.youtube.com/watch?v=HxRGDMq3YLU', 'https://falabarreiras.com/no-oeste/em-barreiras/sesc-encerra-programacao-cultural-2023-com-performances-impactantesos-ossos-da-casa-de-minha-mae-e-casa-dos-a-voz/'),
('18000000-0000-4000-8000-000000000005', 'Teatro Geracao Jovem de Barreiras - Lifehouse', 'Registro audiovisual do grupo Teatro Geracao Jovem de Barreiras apresentando o espetaculo Lifehouse - Everything.', '00000000-0000-4000-8000-000000000110', NULL, NULL, 'https://i.ytimg.com/vi/6XsXPxEDpKU/hqdefault.jpg', 'Barreiras', 'Centro', -12.1446, -44.9968, NULL, NULL, 'approved', 'YouTube / Maymme Sobreira', 'https://www.youtube.com/watch?v=6XsXPxEDpKU', 'https://www.youtube.com/watch?v=6XsXPxEDpKU')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  cover_url = excluded.cover_url,
  location = excluded.location,
  neighborhood = excluded.neighborhood,
  latitude = excluded.latitude,
  longitude = excluded.longitude,
  start_at = excluded.start_at,
  end_at = excluded.end_at,
  status = excluded.status,
  image_credit = excluded.image_credit,
  image_source_url = excluded.image_source_url,
  source_url = excluded.source_url;

-- -----------------------------------------------------------------------------
-- Acervo audiovisual de teatro
-- -----------------------------------------------------------------------------
insert into cultura.media (id, title, description, kind, youtube_video_id, thumbnail_url, storage_path, external_url, category_id, entity_id, project_id, event_id, artist_id, author, recorded_at, duration_seconds, tags, visibility, status, featured, display_order, image_credit, source_url) values
('14000000-0000-4000-8000-000000000051', 'Mostra de Teatro do Velho Chico vai ate o dia 29', 'Reportagem sobre a 12a Mostra de Teatro do Velho Chico em Barreiras, com espetaculos gratuitos, oficinas e o 4o Coloquio de Mostras e Festivais de Teatro da Bahia.', 'interview', 'Y3siXJ12KH8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', '13000000-0000-4000-8000-000000000015', '18000000-0000-4000-8000-000000000001', NULL, 'Voz do Oeste, com Jose Luis', NULL, NULL, '{"teatro","mostra","velho chico","barreiras"}', 'public', 'approved', true, 51, 'YouTube / Voz do Oeste', 'https://www.youtube.com/watch?v=Y3siXJ12KH8'),
('14000000-0000-4000-8000-000000000052', 'Rede de Teatro do Velho Chico - TV UESB', 'Reportagem da TV UESB sobre a Rede de Teatro do Velho Chico e a articulacao de grupos e artistas do territorio.', 'documentary', 'JT6L8EX1828', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', '13000000-0000-4000-8000-000000000015', '18000000-0000-4000-8000-000000000002', NULL, 'TV UESB', NULL, NULL, '{"teatro","rede","velho chico","bahia"}', 'public', 'approved', false, 52, 'YouTube / TV UESB', 'https://www.youtube.com/watch?v=JT6L8EX1828'),
('14000000-0000-4000-8000-000000000053', 'Carranca - Bando Velho Chico (videoclipe oficial)', 'Videoclipe oficial da trilha da Mostra de Teatro do Velho Chico, interpretado pelo Bando Velho Chico.', 'video', '2uG_onr7l0w', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000010', '13000000-0000-4000-8000-000000000015', '18000000-0000-4000-8000-000000000001', NULL, 'Igor Trovanova / Bando Velho Chico', NULL, NULL, '{"teatro","trilha","mostra","velho chico"}', 'public', 'approved', false, 53, 'YouTube / Igor Trovanova', 'https://www.youtube.com/watch?v=2uG_onr7l0w'),
('14000000-0000-4000-8000-000000000054', 'Os Ossos da Casa de Minha Mae - performance', 'Performance da Cia de Teatro Mistura com encenacao de Rafaella Tuxa e atuacao de Vania Nogueira, apresentada na programacao cultural do Sesc Barreiras.', 'video', 'HxRGDMq3YLU', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', NULL, NULL, '18000000-0000-4000-8000-000000000004', NULL, 'Cia de Teatro Mistura', NULL, NULL, '{"teatro","performance","sesc","barreiras"}', 'public', 'approved', false, 54, 'YouTube / Cia de Teatro Mistura', 'https://www.youtube.com/watch?v=HxRGDMq3YLU'),
('14000000-0000-4000-8000-000000000055', 'Teatro Geracao Jovem de Barreiras - Lifehouse', 'Registro do grupo Teatro Geracao Jovem de Barreiras apresentando o espetaculo Lifehouse - Everything.', 'video', '6XsXPxEDpKU', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', NULL, NULL, '18000000-0000-4000-8000-000000000005', NULL, 'Maymme Sobreira', NULL, NULL, '{"teatro","grupo jovem","barreiras"}', 'public', 'approved', false, 55, 'YouTube / Maymme Sobreira', 'https://www.youtube.com/watch?v=6XsXPxEDpKU'),
('14000000-0000-4000-8000-000000000056', 'Escola Municipal de Teatro na Mostra do Velho Chico', 'Reportagem sobre a Mostra de Teatro do Velho Chico, da qual a Escola Municipal de Teatro de Barreiras participou com apresentacoes na programacao oficial.', 'interview', 'Y3siXJ12KH8', NULL, NULL, NULL, '00000000-0000-4000-8000-000000000110', '11000000-0000-4000-8000-000000000009', '13000000-0000-4000-8000-000000000016', '18000000-0000-4000-8000-000000000003', NULL, 'Voz do Oeste, com Jose Luis', NULL, NULL, '{"teatro","esmute","escola","mostra"}', 'public', 'approved', false, 56, 'YouTube / Voz do Oeste', 'https://www.youtube.com/watch?v=Y3siXJ12KH8')
on conflict (id) do update set
  title = excluded.title,
  description = excluded.description,
  kind = excluded.kind,
  youtube_video_id = excluded.youtube_video_id,
  category_id = excluded.category_id,
  entity_id = excluded.entity_id,
  project_id = excluded.project_id,
  event_id = excluded.event_id,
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
-- Fileira da home
-- -----------------------------------------------------------------------------
insert into cultura.home_sections (id, title, subtitle, section_type, category_id, collection_id, display_order, active, max_items) values
('00000000-0000-4000-8000-000000000316', 'Teatro e Artes Cenicas', 'Espetaculos, mostras e a cena teatral de Barreiras', 'media_rail', '00000000-0000-4000-8000-000000000110', null, 15, true, 12)
on conflict (id) do update set
  title = excluded.title,
  subtitle = excluded.subtitle,
  section_type = excluded.section_type,
  category_id = excluded.category_id,
  collection_id = excluded.collection_id,
  display_order = excluded.display_order,
  active = excluded.active,
  max_items = excluded.max_items;
