# Barreiras Cultura

Aplicativo Flutter de documentação, preservação, organização e divulgação da cultura de Barreiras, Bahia.

O projeto foi criado de forma independente a partir de uma cópia seletiva do projeto O Pest. Nenhum arquivo do O Pest foi alterado. A auditoria está em `AUDITORIA_O_PEST.md` e o relatório de migração em `BARREIRAS_CULTURA_MIGRACAO.md`.

## Estado atual

- Interface em português do Brasil, com tema claro institucional.
- Identidade própria em azul, verde, vermelho e branco.
- Home com carrossel de banners, resumo do acervo, fileiras horizontais e categorias com foto.
- Área temporária do Carnaval 2027 com atalho na home, programação por dia, blocos, galeria, polos e memória do Folia.
- Todos os cards da home possuem imagem, crédito e rota direta.
- Navegação: Início, Explorar, Mapa, Acervo e Perfil.
- Listagens próprias para áreas, entidades, artistas, projetos, espaços e acervo.
- Busca e filtros por área cultural e tipo de conteúdo.
- Entidades, artistas, projetos, espaços culturais e acervo audiovisual.
- Conteúdo inicial real com fontes públicas e imagens livres do Wikimedia Commons.
- Telas de detalhe com carrossel de fotos no padrão da home, sem camada de sombreamento sobre a imagem.
- Player oficial do YouTube embutido em categoria, artista, entidade, projeto, espaço, temporada e mídia.
- Player padronizado em `AppVideoPlayer`, com proteção contra sobreposição da AppBar durante a rolagem.
- Vídeos organizados em temporadas/eventos no padrão de série, com lista de episódios e player integrado.
- CRUD de temporadas/eventos no painel administrativo, com vínculo de cada vídeo a um evento.
- Acervo audiovisual com batalhas de rima, capoeira, literatura, skate, patins, música, artes, memória e teatro.
- Área de Teatro e Artes Cênicas com a ESMUTE, a Rede de Teatro do Velho Chico, a Mostra de Teatro do Velho Chico e eventos com mapa, rota e vídeos.
- Mapa cultural com OpenStreetMap, card acima da navegação e rota interna desenhada no próprio mapa, com origem na localização atual e fallback para o centro de Barreiras.
- Cada evento tem mapa próprio, botão Ir até lá e tela de rota com traçado, distância, tempo e instruções passo a passo.
- Localização do usuário via GPS e rota de carro calculada por OSRM/FOSSGIS, com fallback de traçado aproximado.
- Autenticação, perfis e papéis.
- Favoritos e progresso de reprodução.
- Envio de conteúdo por colaboradores com moderação.
- Colaboradores podem editar e excluir as próprias contribuições no perfil.
- Painel administrativo com banners, moderação, categorias, home, temporadas, coleções, CRUD e usuários.
- Rotas protegidas por papel, tela de pagina nao encontrada e links externos com allowlist.
- Rate limit no cliente para login, cadastro, denuncias e contribuicoes.
- Supabase isolado no schema `cultura`, com RLS e Storage.
- Modo demonstração local quando o Supabase não está configurado.

## Requisitos

- Flutter 3.41+ / Dart 3.11+
- Conta no Supabase para usar o backend real
- Android Studio/SDK, Xcode ou navegador para execução

## Executar em modo demonstração

O modo demonstração não usa rede nem Supabase e carrega dados locais de exemplo.

```sh
flutter pub get
flutter run --dart-define=APP_DEMO_MODE=true
```

Também é possível rodar sem variáveis quando `SUPABASE_URL` e `SUPABASE_ANON_KEY` não estiverem definidas.

## Conectar ao Supabase

1. Copie `.env.example` para `.env`.
2. Preencha `SUPABASE_URL` e `SUPABASE_ANON_KEY` com a chave pública (anon/publishable).
3. Mantenha `SUPABASE_SCHEMA=cultura`.
4. Rode:

```sh
flutter run --dart-define-from-file=.env
```

O arquivo `.env` está no `.gitignore` e não deve ser versionado. Nunca coloque a chave `service_role` no aplicativo.

### Projeto compartilhado

O projeto Supabase atual (`rudmeztnxsxipmfytuem`) também hospeda outro aplicativo no schema `public`. Por segurança:

- o Barreiras Cultura usa exclusivamente o schema `cultura`;
- o PostgREST expõe `public`, `graphql_public` e `cultura`;
- as imagens ficam no bucket próprio `cultura-media`;
- nenhuma tabela, policy ou credencial do schema `public` foi alterada.

O schema exposto é configurado no painel do Supabase em **Project Settings → API/Data API → Exposed schemas** (ou via Management API `PATCH /v1/projects/{ref}/postgrest` com `db_schema` contendo `cultura`).

Para produção, recomenda-se criar um projeto Supabase dedicado ao Barreiras Cultura.

## Banco de dados

As migrations estão em `supabase/migrations/` e foram aplicadas no projeto configurado no arquivo `.env`.

Ordem:

1. `20261207000000_create_cultura_schema.sql`
2. `20261207000001_rls_policies.sql`
3. `20261207000002_storage_policies.sql`
4. `20261207000003_seed_categories_home.sql`
5. `20261207000004_expose_cultura_schema.sql`
6. `20261207000005_media_visibility_policy.sql`
7. `20261207000006_home_banners_and_credits.sql`
8. `20261207000007_source_urls.sql`
9. `20261207000008_seed_real_content.sql`
10. `20261207000009_acentos_conteudo.sql`
11. `20261207000010_enrich_detail_content.sql`
12. `20261207000011_events_and_seasons.sql`
13. `20261207000012_event_locations.sql`
14. `20261207000013_theater_category.sql`
15. `20261207000014_rate_limit_guard.sql`

A seed cria as nove áreas culturais, as fileiras iniciais, banners e o conteúdo cultural real com fontes públicas. As imagens ficam no bucket `cultura-media`, com autor, licença e link da fonte registrados no banco.

Rotas diretas da home:

- `/areas`
- `/entidades`
- `/artistas`
- `/projetos`
- `/espacos`
- `/midias`
- `/carnaval`
- `/categoria/:id`
- `/colecao/:id`
- `/entidade/:id`, `/projeto/:id`, `/artista/:id`, `/espaco/:id`, `/midia/:id`

### Carnaval 2027

A rota temporária `/carnaval` reúne o Barreiras Folia 2027 com atalho na home, programação por dia, blocos anunciados, galeria de fotos, polos e a memória do carnavalesco Bené Setenta. O conteúdo fica centralizado em `lib/data/carnaval_content.dart`.

- Datas oficiais divulgadas pela Prefeitura: 5 a 9 de fevereiro de 2027, no Circuito Zé de Hermes, Centro Histórico.
- O dia 10 de fevereiro aparece como despedida cultural a confirmar.
- A grade de shows ainda não foi divulgada; a tela sinaliza a programação como preliminar e pode ser atualizada sem migrations.
- Fontes: [anúncio oficial do Barreiras Folia 2027](https://barreiras.ba.gov.br/barreiras-folia-2027-tera-programacao-concentrada-no-centro-historico-da-cidade/) e [nota sobre Bené Setenta](https://barreiras.ba.gov.br/nota-de-pesar-pelo-falecimento-do-carnavalesco-bene-setenta/).

### Primeiro administrador

O cadastro pelo aplicativo cria usuários com papel `user`. Para promover o primeiro administrador, cadastre-se no app e execute no SQL Editor do Supabase:

```sql
update cultura.profiles
set role = 'admin'
where email = 'SEU_EMAIL_AQUI';
```

Depois disso, o painel administrativo fica disponível no ícone de painel e na rota `/admin`.

Novos cadastros entram como `user` (somente leitura). Para liberar envio de conteúdo, promova o usuário:

```sql
update cultura.profiles
set role = 'contributor' -- ou 'entity_manager', 'moderator'
where email = 'EMAIL_DO_USUARIO';
```

### Papéis

- `admin`: gerencia toda a plataforma, categorias, home, usuários e conteúdo.
- `moderator`: aprova, rejeita e arquiva conteúdos.
- `entity_manager`: gerencia a própria entidade e conteúdos autorizados.
- `contributor`: envia conteúdos para moderação.
- `user`: visualiza conteúdos públicos e mantém favoritos/progresso.

Conteúdo pendente não é visível publicamente por causa das policies RLS.

## Estrutura

```text
lib/
  main.dart
  app.dart
  core/          configuração, tema, utilitários
  data/          repositórios demo/Supabase, seed e storage
  models/        modelos do domínio cultural
  providers/     estado com Provider
  router/        rotas com GoRouter
  ui/
    navigation/  shell principal
    screens/     home, explorar, mapa, acervo, perfil, detalhes,
                 contribuições, autenticação e painel administrativo
    widgets/     componentes reutilizáveis
supabase/
  migrations/    schema, RLS, Storage, seed de categorias e exposição
  seed_demo.sql  conteúdo demonstrativo opcional
test/            testes de modelos, repositório demo, auth e widgets
```

## Verificações

```sh
flutter analyze
flutter test
flutter build web --release
flutter build apk --release --split-per-abi
```

Para gerar artefatos conectados ao Supabase, inclua o arquivo de ambiente:

```sh
flutter build web --release --dart-define-from-file=.env
flutter build apk --release --split-per-abi --dart-define-from-file=.env
```

Os artefatos atuais em `build/` foram gerados conectados ao Supabase. A versão `app-x86_64-release.apk` foi instalada e validada no emulador `Pixel_8_Fresh`, com carrossel, resumo, imagens, mapa e listagens.

Para builds conectados em CI, prefira os defines explícitos:

```sh
flutter build web --release --base-href /Barreirascultura/ \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY" \
  --dart-define=SUPABASE_SCHEMA=cultura \
  --dart-define=APP_DEMO_MODE=false
```

## Publicação web (GitHub Pages)

- URL pública: <https://startupcortex-hallen.github.io/Barreirascultura/>
- Repositório: <https://github.com/startupcortex-Hallen/Barreirascultura>
- Repositório público com Pages habilitado em **Settings → Pages → Build and deployment → GitHub Actions**.
- Deploy automático em cada push para `main`, pelo workflow `.github/workflows/deploy.yml`.
- O workflow roda `flutter analyze`, `flutter test`, compila web em release e publica `build/web` pelo método oficial do GitHub Pages.
- O build usa `--base-href /Barreirascultura/`, gera `404.html` como fallback e usa as chaves públicas do Supabase via `--dart-define`.
- As variáveis `SUPABASE_URL` e `SUPABASE_ANON_KEY` podem ser cadastradas em **Settings → Secrets and variables → Actions**; o workflow possui fallback para as chaves públicas do projeto atual.
- Nenhuma chave `service_role`, senha ou token administrativo é enviada ao navegador ou ao repositório.

Para testar localmente com o mesmo base-href, sirva `build/web` em um caminho `/Barreirascultura/` (por exemplo, um servidor estático local ou um preview equivalente ao GitHub Pages). Para desenvolvimento, use `flutter run -d chrome`.

## Imagens e créditos

As imagens iniciais vêm do Wikimedia Commons, com licenças abertas. O autor, a licença e a página de origem ficam registrados em `image_credit` e `image_source_url` no Supabase. A interface exibe o crédito nos banners e nas telas de detalhe. A lista completa está em `docs/IMAGENS_CREDITOS.md`.

Algumas fotos são ilustrativas de manifestações culturais brasileiras (capoeira, hip-hop, skate, patins, feira do livro, artesanato) porque ainda não há acervo fotográfico local suficiente. Elas não são apresentadas como registros específicos de Barreiras, exceto quando a legenda indica o local.

## Segurança

- A chave pública do Supabase pode ficar no app; a `service_role` nunca.
- O aplicativo não contém token de gerenciamento do Supabase.
- Uploads de imagem vão para o bucket público `cultura-media`, na pasta do próprio usuário.
- Vídeos são reproduzidos pelo player oficial do YouTube. O projeto não baixa nem retransmite vídeos.
- Vídeos não listados não são privados: quem tiver o link pode acessar.
- Revise direitos de imagem, depoimentos e marcas antes de publicar.

## Identidade e licença

A identidade visual usa o emblema e a marca Barreiras Cultura fornecidos pela equipe do projeto. O aplicativo não se apresenta como canal oficial da Prefeitura; o uso institucional do brasão e da marca depende de autorização específica dos responsáveis.

Consulte `BARREIRAS_CULTURA_MIGRACAO.md` para pendências, testes e próximos passos.
