# Barreiras Cultura - Auditoria das telas de detalhe, plano de melhoria e evolucao

Data: 08/12/2026
Escopo: telas de detalhe (categoria, artista, entidade, projeto, espaco e midia), acervo audiovisual, CRUD de conteudo e experiencia de reproducao.

## 1. Sumario executivo

O aplicativo ja tinha uma base solida: tema proprio, home com banners, navegacao, moderacao, RLS no Supabase, acervo e modais de envio. Porem, as telas de detalhe estavam rasas: eram, em boa parte, uma foto de fundo com uma camada azul/cinza de sombreamento, titulo, texto curto e fileiras de cards. Faltava o principal: dar ao usuario a experiencia de **assistir aos eventos e registros dentro do app**, com player do YouTube embutido e conteudo suficiente para sustentar cada area cultural.

O diagnostico do banco confirmou o problema: antes desta rodada existiam **18 registros no acervo, nenhum video reproduzivel**, apenas **4 artistas** (nenhum na area de Hip-Hop), **0 eventos** e **1 registro de midia no Hip-Hop** (uma foto). A tela de Hip-Hop era exatamente o exemplo mais critico: uma unica foto, nenhum artista e nenhum video.

Nesta rodada foram implementadas mudancas estruturais:

- carrossel de imagens nas telas de detalhe, no padrao da home, sem camada de sombreamento sobre a foto;
- player do YouTube embutido nas telas de categoria, artista, entidade, projeto, espaco e midia;
- secao "Assista agora" com troca de video sem sair da tela;
- enriquecimento real do acervo com 26 videos reproduziveis e 6 artistas de Hip-Hop/Batalhas/Capoeira;
- criacao do coletivo Batalha dos Independentes e de projetos de ponte (FaraOeste, Roda do Cais);
- CRUD completo para colaboradores: criar, ler no perfil, editar e excluir as proprias contribuicoes;
- botoes de edicao direto nas telas de detalhe para quem tem permissao;
- correcao do fluxo de edicao para administradores nao rebaixarem conteudo aprovado para pendente.

## 2. Metodologia

1. Leitura de todas as telas de detalhe e widgets compartilhados.
2. Consulta ao banco Supabase real via API REST, no schema `cultura`, para medir volume, categorias, artistas, midias e videos.
3. Pesquisa na internet sobre a cultura de Barreiras, priorizando fontes publicas:
   - Prefeitura de Barreiras: materia sobre a Batalha dos Independentes (BDI) e a primeira Batalha de Rimas de Barreiras (2023);
   - Prefeitura de Barreiras: materia sobre o projeto "A Cor da Cultura: Ogunhe", da Casa de Pai Ogum, com o Mestre Itamar Oliveira;
   - TVE Bahia: reportagem sobre o Festival Literario Ancestralidade em Barreiras;
   - canais publicos do YouTube: FaraOeste, Batalha dos Independentes, Prefeitura/TVE, Historia de Barreiras, Dream Cursos, entre outros.
4. Validacao tecnica com `flutter analyze`, `flutter test` e `flutter build web --release`.
5. Aplicacao da migration `20261207000010_enrich_detail_content.sql` no projeto Supabase configurado.

## 3. Diagnostico das telas de detalhe (antes)

### 3.1 Categoria (ex.: Hip-Hop)

- Hero era uma unica imagem de capa com gradiente azul profundo por cima.
- Nao havia player embutido.
- A tela dependia de fileiras de cards; o usuario precisava abrir cada card para ver qualquer coisa.
- Hip-Hop tinha 1 foto e nenhum video; Batalhas tinha 2 fotos e nenhum video.
- Nao existia chamada clara para "assistir", nem resumo do que havia na area.

### 3.2 Artista

- Foto de fundo + gradiente.
- Biografia curta, contatos e uma fileira de midias.
- Nao havia video do artista embutido.
- Quando o artista nao tinha midia vinculada, a tela ficava praticamente vazia.
- Nenhum artista de Hip-Hop existia no banco.

### 3.3 Entidade

- Foto de capa com gradiente, logo pequena, descricao e historia.
- Fileiras de projetos e midias, mas sem reproducao no local.
- Nao havia relacao visual entre a entidade, seus artistas e seus videos.
- Batalha dos Independentes, coletivo central do Hip-Hop local, nao existia no banco.

### 3.4 Projeto

- Capa com gradiente, periodo, local, descricao, objetivos e colaboradores.
- Nenhum video do projeto era reproduzido ali.
- Projetos ligados a batalhas, capoeira e festivais nao tinham midia audiovisual vinculada.

### 3.5 Espaco

- Imagem do espaco com gradiente, localizacao e descricao.
- Midias vinham por categoria, nao por relacao direta com o espaco.
- Nao havia cartao de mapa, nem secao de vivencias/eventos no local.
- Nenhum video era reproduzido na tela.

### 3.6 Midia

- Midia de video tinha player, mas era o unico ponto de reproducao do app.
- Midias de foto/registro historico usavam uma imagem de fundo com gradiente escuro.
- Nao havia galeria/carrossel para registros visuais.
- Faltava contexto: "sobre este registro", autor, data, tags e relacoes.

## 4. Diagnostico do banco (antes)

| Indicador | Antes | Depois |
| --- | --- | --- |
| Registros no acervo | 18 | 56 |
| Videos reproduziveis | 0 | 32 |
| Categorias culturais | 9 | 10 |
| Artistas | 4 | 10 |
| Artistas de Hip-Hop/Batalhas | 0 | 5 |
| Entidades | 7 | 10 |
| Projetos | 11 | 16 |
| Temporadas/eventos | 0 | 25 |
| Midias no Hip-Hop | 1 (foto) | 7 (6 videos + 1 foto) |
| Midias em Capoeira | 1 (foto) | 8 (6 videos + fotos) |
| Midias em Batalhas | 2 (fotos) | 9 (2 videos + fotos) |

O banco tambem nao tinha video em Literatura, Skate, Patins, Musica, Artes e Memoria. Todos esses buracos foram cobertos com registros publicos e reproduziveis.

## 5. O que foi implementado nesta rodada

### 5.1 Experiencia de detalhe

- Novo widget `DetailHeroCarousel`:
  - carrossel de imagens com autoplay, indicador de paginas e cantos arredondados;
  - usado dentro das telas de detalhe, no lugar da foto unica com gradiente;
  - sem camada azul/cinza de sombreamento sobre a imagem;
  - pequeno selo de contexto no canto, sem cobrir a foto.
- Nova secao `DetailVideoSection`:
  - player do YouTube embutido;
  - titulo e descricao do video em reproducao;
  - fileira de miniaturas para trocar de video sem sair da tela;
  - estados de erro e tentativa novamente.
- Novo widget `EmbeddedYoutubePlayer`:
  - player reutilizavel com retomada de progresso, tela cheia e tratamento de erros;
  - usado tambem na tela de midia.
- Telas reformuladas:
  - categoria: carrossel + resumo + videos da area + acervo + entidades + projetos + artistas + espacos;
  - artista: carrossel + biografia em cartao + videos do artista ou da cena + registros visuais + outros artistas;
  - entidade: carrossel + historia em cartao + videos da entidade e de seus projetos + artistas ligados;
  - projeto: carrossel + sobre/objetivos em cartoes + videos do projeto + registros visuais;
  - espaco: carrossel + sobre o espaco + cartao de mapa + vivencias/videos + registros visuais + outros espacos;
  - midia: player ou carrossel de registros visuais, contexto completo e relacoes.

### 5.2 Conteudo real e vinculos

- Hip-Hop:
  - videos de batalhas FaraOeste (5 registros) e do show Hungria Hip Hop em Barreiras;
  - artistas NEIU e KINHAS, finalistas da 4a Batalha dos Independentes;
  - projeto "FaraOeste - Batalhas de MCs do Oeste".
- Batalhas:
  - coletivo Batalha dos Independentes (BDI), com historia e local;
  - projeto da 1a Batalha de Rimas de Barreiras (2023);
  - artistas Eduarda Leonardo (Duda), Lucas Lima e Vitor Carvalho;
  - video da final NEIU x KINHAS e registro de batalha de rap em Barreiras.
- Capoeira:
  - videos da Roda do Cais, do Grupo Esquiva, de Mestre Gilvan, do centro da cidade, do clube ABCD e da escola Arte Dende;
  - Mestre Itamar Oliveira, responsavel pelas oficinas do projeto Ogunhe;
  - projeto Roda do Cais.
- Literatura:
  - reportagem da TVE Bahia sobre o Festival Literario Ancestralidade;
  - registro sobre a literatura de Barreiras e Cotegipe.
- Skate e Patins:
  - manobra na borda do Cais e roler de patins na cidade.
- Musica:
  - Forro So Presta Assim, Sao Joao de Barreiras, Lavagem do Kimarrei e Carnaval 2026.
- Artes:
  - documentario sobre artesanato em Barreiras.
- Memoria:
  - Cais ao fim da tarde, passeio pelo centro historico e Museu Napoleao Macedo.

As imagens de artistas sem foto publica disponivel usam registros ja publicados no bucket `cultura-media`, com credito de imagem ilustrativa e link da fonte no banco. Onde havia imagem publica real, ela foi usada.

### 5.3 CRUD para quem tem permissao de postar

- Colaboradores (`contributor`, `entity_manager`, `moderator`, `admin`) ja podiam criar.
- Agora tambem podem:
  - ver as proprias contribuicoes no perfil com status;
  - editar pelo menu da contribuicao ou pelo botao de lapis na tela de detalhe;
  - excluir com confirmacao;
  - administradores e moderadores continuam usando o painel administrativo completo.
- A edicao por colaborador reenvia o conteudo para moderacao, como esperado.
- A edicao por administrador/moderador preserva o status e evita rebaixamento acidental.

### 5.4 Temporadas e eventos no padrao Netflix

- O carrossel de detalhe passou a aceitar **apenas fotos**. Thumbnails de video nao entram mais no hero.
- Os videos foram organizados em **temporadas/eventos**, com nome do evento, capa, data, local, descricao e lista de episodios numerados.
- A tela de detalhe mostra:
  - seletor horizontal de temporadas;
  - cartao da temporada selecionada;
  - player do episodio escolhido;
  - lista de episodios com o player integrado.
- Foi criada a rota `/evento/:id` com tela propria de evento/temporada.
- O modelo `CulturalEvent`, o repositorio e os providers passaram a carregar os eventos.
- Cada midia ganhou `event_id`; o formulario de midia permite escolher a temporada.
- O painel administrativo ganhou a aba **Temporadas**, com criar, listar, editar e excluir eventos.
- O fluxo de contribuicao ganhou o card **Evento ou temporada**.
- O perfil do colaborador permite editar e excluir tambem as temporadas enviadas.
- Foram criadas 20 temporadas iniciais ligando os 26 videos do acervo.

### 5.5 Mapa do evento e tela de rota

- Todos os 20 eventos foram georreferenciados com latitude e longitude.
- A tela do evento ganhou um mapa com pino, endereco e botao **Ir ate la**.
- Foi criada a tela `/evento/:id/rota`, no estilo de aplicativo de mobilidade:
  - localizacao atual do usuario por GPS;
  - linha da rota no mapa, com origem e destino;
  - distancia, tempo estimado e instrucoes passo a passo;
  - botao **Iniciar rota**, com acompanhamento da posicao em tempo real;
  - lista completa de etapas;
  - atalho para abrir a rota no Google Maps.
- A rota de carro e calculada por OSRM/FOSSGIS. Se o servico estiver indisponivel, o app mostra um traçado aproximado em linha reta com distancia e tempo estimados.
- O mapa principal tambem passou a listar os eventos e a abrir a tela de rota interna ao tocar em **Criar rota**.
- Permissoes de localizacao foram adicionadas no Android e no iOS.

### 5.6 Teatro e Artes Cenicas

- Nova area cultural **Teatro e Artes Cenicas**, com descricao propria e fileira na home.
- Entidades criadas:
  - Escola Municipal de Teatro de Barreiras (ESMUTE), pioneira no ensino tecnico de artes cenicas na Bacia do Rio Grande;
  - Rede de Teatro do Velho Chico, articulacao que realiza a Mostra de Teatro do Velho Chico desde 2015.
- Projetos: Mostra de Teatro do Velho Chico - A Margem do Agora e formacao/mostra artistica da ESMUTE.
- Cinco temporadas/eventos com localizacao e mapa:
  - 12a Mostra de Teatro do Velho Chico no CETEP Bacia do Rio Grande;
  - 12a Mostra de Teatro do Velho Chico na UNEB Campus IX;
  - Mostra Artistica da Escola Municipal de Teatro;
  - Sesc Encena - Os Ossos da Casa de Minha Mae;
  - Teatro Geracao Jovem de Barreiras - Lifehouse.
- Seis registros audiovisuais ligados ao teatro, incluindo reportagens da Mostra, a TV UESB, o videoclipe oficial Carranca e performances.
- Fontes usadas: Prefeitura de Barreiras, Portal do Cerrado, site oficial da Mostra, A Tarde, Sesc Bahia e YouTube publico.

### 5.7 Correcao global dos players de video

- O player foi padronizado no componente unico `AppVideoPlayer`.
- Diagnostico: no Android, o pacote do YouTube usa uma OverlayPortal na raiz da aplicacao para suportar tela cheia. Essa camada fica acima do conteudo da rota e podia atravessar a AppBar durante a rolagem.
- Correcao: o player monitora a posicao do Scrollable e, quando cruza a area da barra fixa, remove a overlay da arvore e exibe a miniatura no lugar. Ao voltar a area visivel, o player e restaurado.
- O componente tambem usa `ClipRect`, `ClipRRect`, `RepaintBoundary` e respeita o SafeArea da barra superior.
- Telas auditadas: detalhe de midia, categoria, artista, entidade, projeto, espaco, evento/temporada e as secoes de acervo e episodios.
- Nao havia players de WebView, video_player ou implementacoes duplicadas fora do componente padrao.
- Testes no emulador: rolagem, player passando pela AppBar, retorno do player e tela cheia em paisagem/retorno.

## 6. Plano de melhoria

### Curto prazo (1 a 2 sprints)

1. Agenda de eventos:
   - calendario cultural com eventos futuros e passados;
   - destaque de "acontecendo agora" e "proximos eventos";
   - compartilhamento de evento e adicao ao calendario do aparelho.
   - A base de temporadas/eventos e o CRUD ja estao implementados.
2. Galeria de fotos:
   - visualizador em tela cheia com zoom e legenda;
   - agrupamento por ensaio/evento, nao apenas por categoria.
3. Player:
   - retomada de progresso visivel na lista ("continuar assistindo");
   - fila de reproducao dentro da tela de detalhe;
   - botao "abrir no YouTube" quando o video nao permitir incorporacao.
4. Acessibilidade:
   - descricao semantica das imagens;
   - contraste e tamanhos minimos de toque;
   - legendas e transcricoes quando disponiveis.

### Medio prazo (3 a 6 sprints)

1. Upload proprio de video:
   - avaliar Supabase Storage para videos curtos ou integracao com provedor de video;
   - manter YouTube para acervo historico e eventos longos.
2. Colecoes editoriais:
   - colecoes mistas com midia, projeto, artista, entidade e espaco;
   - ordenacao manual e curadoria por area.
3. Perfil de gestor de entidade:
   - painel proprio para a entidade gerenciar seus artistas, eventos e midias;
   - convite de membros e permissoes por entidade.
4. Busca avancada:
   - busca por pessoa, bairro, periodo, tipo de manifestacao e tag;
   - sugestoes e historico de busca.
5. Mapa cultural:
   - filtros por area e tipo;
   - clusterizacao de marcadores;
   - rota e compartilhamento de espaco.

### Longo prazo (6 a 12 meses)

1. Memoria oral e acervo colaborativo:
   - entrevistas em audio com transcricao;
   - linha do tempo da cultura de Barreiras;
   - exposicoes digitais temporarias.
2. Programacao ao vivo:
   - transmissao de batalhas, rodas e festivais com aviso previo;
   - notificacoes e lembrete de evento.
3. Parcerias institucionais:
   - secretarias, escolas, universidades, coletivos e museus;
   - selo de acervo verificado e creditos institucionais.
4. Sustentabilidade:
   - edital, patrocinio e apoio cultural;
   - relatorios de impacto e audiencia para parceiros.

## 7. Plano de evolucao do app

### Visao

O Barreiras Cultura deve deixar de ser um catalogo de cards e passar a ser uma **plataforma viva de memoria, difusao e encontro**: o usuario descobre a area cultural, assiste ao registro dentro do app, conhece os artistas e coletivos, entende o contexto historico e pode contribuir com novos registros.

### Fases

- **Fase 1 - Assistir e entender (concluida nesta rodada)**
  - carrossel, player embutido, conteudo real, artistas, entidades e projetos conectados.
- **Fase 2 - Agenda e participacao**
  - eventos, programacao, mapa, compartilhamento, notificacoes e "como participar".
- **Fase 3 - Gestao e curadoria**
  - painel por entidade, membros, colecoes editoriais, moderacao assistida e relatorios.
- **Fase 4 - Memoria e formacao**
  - acervo de entrevistas, trilhas de aprendizagem, exposicoes digitais e oficinas.
- **Fase 5 - Rede e sustentabilidade**
  - parcerias, editais, transmissao ao vivo, dados de impacto e governanca.

### Indicadores para acompanhar

- tempo medio de reproducao por sessao;
- videos iniciados e concluidos;
- artistas e entidades visitados por sessao;
- contribuicoes enviadas, aprovadas e rejeitadas;
- tempo de moderacao;
- eventos com registro audiovisual publicado;
- cobertura de videos por area cultural;
- usuarios recorrentes e favoritos.

## 8. Riscos e conformidade

1. **Direitos de imagem e audio**: os videos incorporados sao do YouTube e continuam hospedados na plataforma. O app nao baixa nem retransmite. Ainda assim, e preciso revisar autorizacoes de imagem, depoimentos e trilhas.
2. **Imagens de noticia**: os registros do Wikimedia Commons possuem licenca e credito. Imagens de materia da Prefeitura foram usadas apenas como referencia de fonte; quando nao havia foto publica do artista, foi usado um registro ilustrativo do proprio bucket com credito explicito.
3. **Videos nao listados**: nao sao privados. Quem tem o link acessa. Isso deve ser comunicado aos administradores.
4. **Moderacao**: colaboradores precisam continuar entrando como pendentes; a edicao tambem deve voltar para moderacao.
5. **Dados sensiveis**: nao gravar token de gerenciamento no app nem no repositorio. A chave anonima e publica; a service role nunca deve ir para o cliente.

## 9. Validacao realizada

| Verificacao | Resultado |
| --- | --- |
| `flutter analyze` | Sem erros ou warnings |
| `flutter test` | 25 testes aprovados |
| `flutter build web --release --dart-define-from-file=.env` | Build concluido |
| `flutter build apk --debug --dart-define-from-file=.env` | Build concluido |
| Migration `20261207000010_enrich_detail_content.sql` | Aplicada no Supabase |
| Migration `20261207000011_events_and_seasons.sql` | Aplicada no Supabase |
| Migration `20261207000012_event_locations.sql` | Aplicada no Supabase (20 eventos com coordenadas) |
| Migration `20261207000013_theater_category.sql` | Aplicada no Supabase (teatro com 5 eventos e 6 videos) |
| Rota no emulador | Tela aberta com rota, 2,1 km, 5 min e instrucoes passo a passo |
| Instalacao no emulador | `app-x86_64-release.apk` instalado e aberto |
| REST `media` | 56 registros, 32 reproduziveis |
| REST `events` | 25 temporadas com episodios |
| REST `artists` | 10 registros |
| REST `entities` | 10 registros |
| REST `projects` | 16 registros |

## 10. Proximos passos recomendados

1. Revisar os videos incorporados e o seletor de temporadas em aparelho real (Android e iOS).
2. Criar o calendario cultural sobre a base de temporadas/eventos ja existente.
3. Revisar os creditos e autorizacoes das imagens ilustrativas usadas nos novos artistas.
4. Publicar novos registros de hip-hop e capoeira com fotos autorizadas dos coletivos.
5. Configurar notificacoes para novos videos e eventos.
6. Medir reproducao e contribuicoes com analytics respeitando a LGPD.
7. Criar projeto Supabase dedicado para producao e backups automaticos.
