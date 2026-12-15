# Barreiras Cultura - Relatorio de migracao

Data: 07/12/2026

## 1. Caminhos

| Item | Caminho absoluto |
| --- | --- |
| Projeto original O Pest | `D:\aplicativos\O Pest - Loja\o_pest_shop` |
| Projeto original (raiz Git) | `D:\aplicativos\O Pest - Loja` |
| Novo projeto | `D:\aplicativos\Barreiras_Cultura_02` |
| Destino preexistente preservado | `D:\aplicativos\Barreiras Cultura` |

## 2. Confirmacao sobre a origem

Toda a analise do O Pest foi feita em modo somente leitura. Nenhum arquivo do projeto original foi criado, alterado, renomeado, removido ou teve credenciais alteradas por esta operacao.

Foi observado que o repositorio Git do O Pest ja possuia alteracoes nao commitadas antes desta migracao. Essas alteracoes nao foram causadas, revertidas ou modificadas por este trabalho.

Como evidencia adicional, arquivos-chave do O Pest mantem datas de modificacao anteriores a esta sessao (por exemplo, `lib/main.dart` em 04/12/2026, `pubspec.yaml` em 04/12/2026 e `lib/core/helpers/youtube_url.dart` em 23/11/2026), enquanto o novo projeto foi criado em 07/12/2026.

A pasta `D:\aplicativos\Barreiras Cultura`, que ja existia e nao foi criada neste trabalho, tambem foi preservada e nao foi sobrescrita. Os arquivos verificados nela mantem datas de 04/12/2026 e 05/12/2026.

## 3. Arquivos e modulos reaproveitados do O Pest

Copiados para a nova base, com adaptacoes pontuais:

- `lib/core/helpers/scale_helper.dart`
- `lib/core/helpers/theme_colors.dart`
- `lib/core/helpers/youtube_url.dart`
- `lib/core/helpers/streaming_format.dart` -> `lib/core/helpers/format_helpers.dart`
- `lib/core/helpers/senha.dart`
- `lib/core/helpers/time_ago.dart`
- `lib/core/theme/app_spacing.dart`
- `lib/ui/widgets/app_states.dart`
- `lib/ui/widgets/animated_card_entry.dart`
- `lib/ui/widgets/custom_text_field.dart`
- `lib/ui/widgets/login_required.dart`

Reaproveitados como referencia de arquitetura e experiencia visual:

- Estrutura de tema com `ThemeColors` e `AppTheme`.
- Organizacao em `core`, `models`, `providers`, `services/data`, `router` e `ui`.
- Padrao de navegacao inferior com `IndexedStack`.
- Padrao de autenticacao com `ChangeNotifier` e repositorio.
- Padrao de telas de erro, vazio, loading e skeleton.
- Padrao de cards, fileiras horizontais, banners e detalhe de conteudo.
- Fluxo de player oficial do YouTube, progresso e retomada.
- Conceito de painel administrativo por abas, moderação e CRUD.
- Uso de `cached_network_image`, `flutter_map`, `url_launcher`, `image_picker` e `supabase_flutter`.

Nao foram copiados:

- Credenciais do Supabase do O Pest.
- Assets de marca, logo ou splash do O Pest.
- Configuracoes de Android/iOS/Web do O Pest.
- Tabelas, migrations, functions ou scripts do backend O Pest.

## 4. Modulos comerciais removidos (ausentes somente na copia)

O novo projeto foi criado com scaffold proprio e recebeu apenas os modulos necessarios. Portanto, os modulos abaixo nao existem na nova base e nao foram tocados no O Pest:

- loja, catalogo de produtos, categorias comerciais, marcas e estoque;
- carrinho, cupons, cartoes e checkout;
- pedidos, pagamentos, frete, entregas e rastreio;
- unidades/lojas parceiras e area do entregador;
- feed administrativo/comercial, chat e notificacoes ligadas a pedidos;
- O Pest+ (assinaturas, planos, pre-venda, codigos de acesso, rifas e sorteios);
- Edge Functions de pagamento, frete, Mercado Livre e pre-venda;
- testes e migrations dessas areas.

Nenhum componente compartilhado necessario ao acervo cultural foi removido.

## 5. Funcionalidades adaptadas

- Tema escuro preto/vermelho -> identidade cultural em azul, verde, vermelho e branco.
- Serie/temporada/episodio -> midia/colecao/categoria/entidade/projeto/artista/espaco.
- Catalogo de streaming -> acervo cultural vivo.
- Favoritos de series -> favoritos de registros culturais.
- Progresso de episodios -> progresso de videos/interviews/documentarios.
- Painel de loja -> painel de moderação e gestao cultural.
- Assinatura/paywall -> moderacao e papeis de acesso.
- Perfil de cliente -> perfil cultural, contribuicoes e entidade.
- Home comercial -> banners, fileiras e destaques culturais controlados pelo administrador.

## 6. Telas existentes no novo aplicativo

- Inicio com carrossel de banners, resumo do acervo com contadores e fotos, "Nossa Cultura", fileiras dinamicas e chamada de contribuicao.
- Explorar com busca, categorias e filtros por tipo.
- Mapa cultural com marcadores de espacos, entidades e projetos.
- Acervo com filtros de video, entrevista, documentario, fotografia, registro historico, audio e documento.
- Paginas de listagem `/areas`, `/entidades`, `/artistas`, `/projetos`, `/espacos`, `/midias` e `/colecao/:id`.
- Pagina de categoria cultural.
- Detalhe de midia com player YouTube, favoritos, denuncia e relacionados.
- Detalhe de entidade, projeto, artista e espaco cultural.
- Login e cadastro.
- Perfil com papeis, contribuicoes, favoritos e logout.
- Hub de contribuicao cultural.
- Formularios de entidade, projeto, midia, espaco e artista.
- Painel administrativo com banners, visao geral, moderacao, categorias, home, colecoes, acervo, entidades, projetos, artistas, espacos e usuarios.

## 7. Estrutura de banco criada

Schema isolado: `cultura`.

Tabelas:

- `profiles`
- `categories`
- `entities`
- `entity_members`
- `artists`
- `projects`
- `project_collaborators`
- `events`
- `media`
- `cultural_spaces`
- `collections`
- `collection_items`
- `home_sections`
- `home_banners`
- `moderation_logs`
- `reports`
- `favorites`
- `watch_progress`

Enums:

- `user_role`: admin, moderator, entity_manager, contributor, user.
- `content_status`: draft, pending, approved, rejected, archived.
- `media_kind`: video, photo, interview, documentary, audio, document, historic.
- `media_visibility`: public, unlisted, private.
- `collection_type`: hero, rail, category, historic.
- `home_section_type`: hero, media_rail, entity_rail, artist_rail, project_rail, space_rail, category_rail, editorial.
- `content_type`: media, entity, project, artist, space, event.
- `report_status`: open, under_review, resolved, dismissed.

Recursos:

- Triggers de `updated_at`.
- Perfil criado automaticamente no cadastro do Auth.
- Protecao contra auto-promocao de papel.
- Status de conteudo enviado por usuario comum forçado para rascunho/pendente.
- `created_by` forcado para o usuario autenticado.
- Funcoes de permissao `bc_is_admin`, `bc_is_moderator`, `bc_is_contributor`, `bc_can_manage_entity`, `bc_can_contribute_to_entity`, `bc_can_manage_project`.
- RLS em todas as tabelas.
- Midias privadas nao sao publicas; midias nao listadas continuam acessiveis pelo link.
- Bucket publico `cultura-media` com limite de 10 MB e policies por pasta do usuario.
- Indices de busca, categoria, status, localizacao e relacionamento.
- `home_banners` com destino por categoria, entidade, projeto, artista, espaco, midia, colecao ou rota livre.
- Campos `image_credit`, `image_source_url` e `source_url` para atribuicao de imagens e fontes publicas.
- Seed com as nove areas culturais e decoracao inicial da home.
- Tabela de eventos preparada, mas ainda sem tela dedicada no app.
- Nenhuma Edge Function foi necessaria nesta fase: as regras de escrita e moderacao sao aplicadas por RLS e triggers.

## 8. Supabase

Projeto usado atualmente: `rudmeztnxsxipmfytuem` (migrado em 15/12/2026; anteriormente `kybqgnghxeyahdsgzvlx`).

- As dez migrations foram aplicadas com sucesso via API de gerenciamento.
- Foram criados `home_banners`, campos de credito/origem de imagem e fontes publicas dos registros.
- Foram aplicados conteudo cultural real e imagens livres do Wikimedia Commons, com autor e licenca registrados. A lista completa esta em docs/IMAGENS_CREDITOS.md; as fontes do conteudo estao em docs/FONTES_CONTEUDO.md.
- O schema `cultura` foi exposto no PostgREST sem remover `public`, `storage` e `graphql_public`.
- Teste anonimo por REST confirmou leitura de categorias, banners, fileiras, colecoes e conteudo publicado.
- Teste de RLS confirmou que conteudo pendente nao aparece para `anon`.
- Teste de relacionamento confirmou `media -> categories/entities`.
- `.env` local contem a URL e a chave anonima publica; `.env.example` contem apenas placeholders.
- Nenhuma chave `service_role` foi colocada no app.
- O token de gerenciamento usado nas operacoes nao foi gravado em arquivo do projeto.

### Pendencias de configuracao

1. Criar/promover o primeiro usuario administrador (SQL no README).
2. Revisar envio de e-mail de confirmacao e recuperacao de senha no Supabase Auth.
3. Publicar conteudo real ou executar `supabase/seed_demo.sql` apenas em ambiente de testes.
4. Configurar dominio/redirects de autenticacao se for publicado na web.
5. Decidir se o app continuara no projeto Supabase compartilhado ou migrara para um projeto dedicado.
6. Revogar o token de gerenciamento compartilhado durante a operacao, por seguranca.

## 9. Testes realizados

| Verificacao | Resultado |
| --- | --- |
| `flutter analyze` | Sem erros ou warnings |
| `flutter test` | 25 testes aprovados |
| `flutter build web --release` | Build concluido com sucesso, conectado ao Supabase |
| `flutter build apk --release` | APK release dividido por ABI gerado e validado no emulador |
| REST `categories`, `home_sections`, `collections` | 200 OK |
| REST de conteudo publicado | 200 OK |
| RLS de conteudo pendente para `anon` | Bloqueado corretamente |
| Relacionamento de midia com categoria/entidade | OK |
| Migrations no Supabase | Aplicadas com sucesso |
| Cadastro real de usuario de teste no Auth | Perfil criado automaticamente com papel `user` |
| Envio de entidade por usuario `user` | Bloqueado pela RLS |
| Envio de entidade por `contributor` | Permitido, com status forcado para `pending` |
| Tentativa de auto-aprovacao por `contributor` | Status mantido em `pending` |
| Aprovacao por `moderator` | Permitida |
| Registro em `moderation_logs` | Permitido para moderador |
| Favoritos e progresso do proprio usuario | Permitido; anonimo bloqueado |
| Limpeza dos dados de teste | Auth, perfil, entidades, midias e logs removidos |
| Execucao no emulador `Pixel_8_Fresh` | Home conectada, carrossel, resumo, mapa e listagens validados |
| Card do mapa | Exibido acima do menu flutuante, com botoes Criar rota e Detalhes |
| Rota interna | Polilinha calculada via OSRM e desenhada no proprio mapa, com distancia e duracao no card |\n| Fallback de rota | Em caso de falha/permissao negada, trajeto em linha reta a partir do centro de Barreiras |
| Conteudo e imagens | 9 categorias, 12 banners, 8 entidades, 10 artistas, 14 projetos, 50 midias e 8 espacos, sem registros publicos sem imagem efetiva |
| Instalacao e abertura do APK release | `app-x86_64-release.apk` instalado e iniciado |

Nao foi executado teste em aparelho fisico nem em emulador iOS. O APK release x86_64 foi instalado e navegado no emulador Android 12 `Pixel_8_Fresh`; a home, as cinco abas, listagens, detalhes e o card de rota do mapa foram verificados. O login Supabase foi testado por REST com usuario temporario, removido em seguida.

Artefatos gerados:

- Web: `D:\aplicativos\Barreiras_Cultura_02\build\web`
- Android debug: `D:\aplicativos\Barreiras_Cultura_02\build\app\outputs\flutter-apk\app-debug.apk`
- Android release dividido por ABI: `app-armeabi-v7a-release.apk`, `app-arm64-v8a-release.apk` e `app-x86_64-release.apk` na mesma pasta.

Os artefatos atuais foram compilados com `--dart-define-from-file=.env` e apontam para o schema `cultura`.

## 10. Problemas encontrados

- O projeto Supabase informado e compartilhado com outro aplicativo que usa o schema `public`. O isolamento por schema evita colisao, mas nao separa Auth/Storage/projeto como um todo.
- O O Pest possui credenciais embutidas no codigo original; elas nao foram copiadas.
- O O Pest ja tinha alteracoes nao commitadas no Git antes desta operacao.
- O primeiro administrador precisa ser promovido manualmente.
- Eventos existem no banco, mas ainda nao possuem tela de agenda/detalhe no aplicativo.
- A interface de colecoes administra apenas midias, nao projetos/artistas dentro da mesma colecao.
- Conteudo nao listado no YouTube nao e privado; isso deve ser comunicado aos administradores.
- A identidade visual e propria e nao usa brasao oficial; uso institucional depende de autorizacao.
- A compilacao Android emitiu avisos do cache incremental do Kotlin sobre caminhos de origem no Windows, mas o APK debug foi gerado com sucesso.
- Novos usuários entram como `user` (somente leitura). A promoção para colaborador, gestor ou moderador é feita pelo administrador.
- Durante o teste no emulador, foi corrigida uma exceção de `CustomScrollView` causada por um widget comum usado diretamente na lista de slivers da home.
- Foi corrigida a ordenação do PostgREST no client Dart: o parâmetro `ascending` é `false` por padrão. Categorias, fileiras, coleções, perfis e listas alfabéticas agora pedem ordenação ascendente explicitamente.
- O emulador `Pixel_8_Fresh` tinha pouco armazenamento livre; foi usado o APK release dividido por ABI (`x86_64`, 24,1 MB) para instalar e abrir o aplicativo.

## 11. Proximas etapas recomendadas

1. Criar o primeiro administrador e validar login real no aplicativo.
2. Cadastrar uma entidade, um projeto e uma midia de teste; aprovar e verificar na home, busca, mapa e acervo.
3. Implementar a tela de agenda de eventos e vincular eventos a projetos/entidades.
4. Permitir colecoes mistas (midias, projetos e artistas) e ordenacao manual dos itens.
5. Configurar um projeto Supabase dedicado para producao.
6. Revisar as policies RLS com testes autenticados por papel.
7. Configurar backup, monitoramento e alertas do Supabase.
8. Adicionar Termos de Uso, Politica de Privacidade e fluxo LGPD para contribuidores.
9. Validar direitos de uso de imagens, depoimentos, videos e marcas.
10. Rodar testes em Android, iOS e Web reais antes da publicacao.
