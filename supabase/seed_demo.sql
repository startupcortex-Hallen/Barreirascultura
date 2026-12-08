-- =============================================================================
-- SEED OPCIONAL DE DEMONSTRACAO (NAO E APLICADO AUTOMATICAMENTE)
-- Use apenas em ambiente de testes. As imagens apontam para assets do app.
-- Para producao, envie imagens reais pelo painel administrativo.
-- =============================================================================

insert into cultura.entities (
  id, name, description, history, category_id, logo_url, cover_url,
  neighborhood, latitude, longitude, status
)
values
  (
    '10000000-0000-4000-8000-000000000001',
    'Coletivo Raizes do Oeste',
    'Grupo de capoeira que reune criancas, jovens e mestres em rodas abertas.',
    'Nasceu em um quintal da Vila Brasil e hoje mantem encontros semanais.',
    '00000000-0000-4000-8000-000000000102',
    'assets/demo/poster_capoeira.png',
    'assets/demo/hero_capoeira.png',
    'Vila Brasil',
    -12.1495,
    -44.9901,
    'approved'
  ),
  (
    '10000000-0000-4000-8000-000000000002',
    'Associacao Feira de Livros de Barreiras',
    'Rede de escritores, livreiros e educadores que organiza a feira literaria.',
    'Criada por professores e livreiros locais para aproximar autores e leitores.',
    '00000000-0000-4000-8000-000000000101',
    'assets/demo/poster_literatura.png',
    'assets/demo/hero_literatura.png',
    'Centro',
    -12.1446,
    -44.9968,
    'approved'
  ),
  (
    '10000000-0000-4000-8000-000000000003',
    'Instituto Memoria do Oeste',
    'Instituto dedicado a preservacao de arquivos, fotografias e depoimentos.',
    'Mantem um acervo aberto para consulta e exposicoes sobre Barreiras.',
    '00000000-0000-4000-8000-000000000109',
    'assets/demo/poster_memoria.png',
    'assets/demo/hero_memoria.png',
    'Centro',
    -12.1412,
    -44.9987,
    'approved'
  )
on conflict (id) do nothing;

insert into cultura.projects (
  id, title, description, objectives, category_id, entity_id, cover_url,
  location, neighborhood, start_date, status
)
values
  (
    '20000000-0000-4000-8000-000000000001',
    'Feira de Livros de Barreiras 2026',
    'Tres dias de feira, lancamentos, rodas de conversa e atividades para criancas.',
    'Fortalecer a cadeia do livro e democratizar o acesso a leitura.',
    '00000000-0000-4000-8000-000000000101',
    '10000000-0000-4000-8000-000000000002',
    'assets/demo/hero_literatura.png',
    'Praca da Cultura',
    'Centro',
    '2026-09-18',
    'approved'
  ),
  (
    '20000000-0000-4000-8000-000000000002',
    'Rodas de Capoeira nas Escolas',
    'Circuito de oficinas e apresentacoes em escolas publicas de Barreiras.',
    'Valorizar a capoeira como patrimonio cultural.',
    '00000000-0000-4000-8000-000000000102',
    '10000000-0000-4000-8000-000000000001',
    'assets/demo/hero_capoeira.png',
    'Escolas publicas',
    'Varios bairros',
    '2026-03-01',
    'approved'
  ),
  (
    '20000000-0000-4000-8000-000000000003',
    'Memoria Viva de Barreiras',
    'Colecao de entrevistas e fotografias com moradores antigos.',
    'Preservar a memoria oral e ampliar o acesso ao acervo historico.',
    '00000000-0000-4000-8000-000000000109',
    '10000000-0000-4000-8000-000000000003',
    'assets/demo/hero_memoria.png',
    'Casa da Memoria',
    'Centro',
    '2025-10-01',
    'approved'
  )
on conflict (id) do nothing;

insert into cultura.media (
  id, title, description, kind, youtube_video_id, thumbnail_url,
  category_id, entity_id, project_id, author, duration_seconds, tags,
  status, featured, display_order
)
values
  (
    '30000000-0000-4000-8000-000000000001',
    'Abertura da Feira de Livros de Barreiras',
    'Registro demonstrativo da abertura da feira literaria.',
    'documentary',
    'M7lc1UVf-VE',
    'assets/demo/hero_literatura.png',
    '00000000-0000-4000-8000-000000000101',
    '10000000-0000-4000-8000-000000000002',
    '20000000-0000-4000-8000-000000000001',
    'Equipe Barreiras Cultura',
    240,
    array['feira de livros', 'literatura'],
    'approved',
    true,
    1
  ),
  (
    '30000000-0000-4000-8000-000000000002',
    'Roda de Capoeira Raizes do Oeste',
    'Roda aberta do coletivo na Vila Brasil.',
    'video',
    'M7lc1UVf-VE',
    'assets/demo/hero_capoeira.png',
    '00000000-0000-4000-8000-000000000102',
    '10000000-0000-4000-8000-000000000001',
    '20000000-0000-4000-8000-000000000002',
    'Coletivo Raizes do Oeste',
    315,
    array['capoeira', 'roda'],
    'approved',
    true,
    2
  ),
  (
    '30000000-0000-4000-8000-000000000003',
    'Memoria do rio Grande',
    'Entrevista demonstrativa com moradores antigos.',
    'interview',
    'M7lc1UVf-VE',
    'assets/demo/hero_memoria.png',
    '00000000-0000-4000-8000-000000000109',
    '10000000-0000-4000-8000-000000000003',
    '20000000-0000-4000-8000-000000000003',
    'Instituto Memoria do Oeste',
    410,
    array['memoria', 'patrimonio'],
    'approved',
    true,
    3
  ),
  (
    '30000000-0000-4000-8000-000000000004',
    'Fotografias da Feira de Livros',
    'Galeria demonstrativa do acervo da feira.',
    'photo',
    null,
    'assets/demo/poster_literatura.png',
    '00000000-0000-4000-8000-000000000101',
    '10000000-0000-4000-8000-000000000002',
    null,
    'Acervo Feira de Livros',
    null,
    array['fotografia', 'feira de livros'],
    'approved',
    false,
    4
  ),
  (
    '30000000-0000-4000-8000-000000000005',
    'Registro historico do centro',
    'Selecao demonstrativa de imagens antigas do centro de Barreiras.',
    'historic',
    null,
    'assets/demo/poster_memoria.png',
    '00000000-0000-4000-8000-000000000109',
    '10000000-0000-4000-8000-000000000003',
    null,
    'Instituto Memoria do Oeste',
    null,
    array['registro historico', 'centro'],
    'approved',
    false,
    5
  )
on conflict (id) do nothing;
