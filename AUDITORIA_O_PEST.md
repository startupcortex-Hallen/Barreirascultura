# Auditoria do projeto O Pest

Data: 07/12/2026  
Origem auditada: `D:\aplicativos\O Pest - Loja\o_pest_shop`  
Modo da auditoria: somente leitura

## 1. Confirmação de segurança

A auditoria foi feita apenas com leitura de arquivos e comandos de consulta. Nenhum arquivo do projeto O Pest foi criado, alterado, renomeado ou removido durante esta operação.

O repositório Git de `D:\aplicativos\O Pest - Loja` já apresentava alterações não commitadas em seu working tree no momento da auditoria. Essas alterações não foram produzidas por esta migração e não foram revertidas nem modificadas.

O novo aplicativo foi criado em uma pasta independente:

`D:\aplicativos\Barreiras_Cultura_02`

A pasta já existente `D:\aplicativos\Barreiras Cultura` também foi preservada integralmente. Ela não foi usada como destino e não foi sobrescrita.

## 2. Visão encontrada

O Pest é um aplicativo Flutter com Supabase, focado em loja/streaming:

- Flutter 3.41.7 e Dart 3.11.5.
- Provider/ChangeNotifier para estado.
- GoRouter para navegação.
- Supabase Auth, Postgres, Storage, Realtime e Edge Functions.
- Player oficial do YouTube com `youtube_player_flutter`.
- `cached_network_image`, `flutter_map`, `image_picker`, `google_fonts`, `shared_preferences`, `url_launcher`, `lottie`, `sentry_flutter`.
- Tema escuro preto/vermelho.
- Navegação inferior: Início, Séries, Atores, Carrinho e Perfil.
- Central de streaming com séries, temporadas, episódios, progresso, favoritos, histórico, planos e assinatura.
- Comércio completo: catálogo de produtos, carrinho, cupons, cartões, checkout, pedidos, pagamentos, frete, entregas, unidades parceiras e painel administrativo.
- Feed/notícias, chat, notificações internas, pré-venda, rifas e códigos de acesso.
- Mais de 90 tabelas SQL no schema `public`, incluindo tabelas comerciais, de streaming, pagamentos, frete e perfil.
- Edge Functions para pagamentos (Mercado Pago/PagBank), Mercado Livre, frete/Correios, catálogo público e pré-venda.
- Credenciais do Supabase estavam embutidas em `lib/core/constants/supabase_constants.dart`.

## 3. Pontos reaproveitáveis identificados

| Área | Arquivo/base | Decisão |
| --- | --- | --- |
| Escala responsiva | `lib/core/helpers/scale_helper.dart` | Copiado e adaptado |
| Mapeamento de cores do tema | `lib/core/helpers/theme_colors.dart` | Copiado e adaptado |
| Utilitário de links do YouTube | `lib/core/helpers/youtube_url.dart` | Copiado e mantido |
| Formatação de tempo/data | `lib/core/helpers/streaming_format.dart` | Copiado como `format_helpers.dart` |
| Validação de senha | `lib/core/helpers/senha.dart` | Copiado |
| Tempo relativo | `lib/core/helpers/time_ago.dart` | Copiado |
| Espaçamento, raio e sombras | `lib/core/theme/app_spacing.dart` | Copiado |
| Estados de tela e skeleton | `lib/ui/widgets/app_states.dart` | Copiado |
| Entrada animada de cards | `lib/ui/widgets/animated_card_entry.dart` | Copiado |
| Campo de texto padrão | `lib/ui/widgets/custom_text_field.dart` | Copiado |
| Estado de login obrigatório | `lib/ui/widgets/login_required.dart` | Copiado |
| Estrutura de tema | `lib/core/theme/app_theme.dart` | Reaproveitada a estrutura, com nova paleta |
| Padrão de navegação inferior | `lib/ui/navigation/main_shell.dart` | Reaproveitado o padrão visual, com cinco novas abas |
| Padrão de autenticação | providers/services de auth | Reaproveitado o fluxo, com repositório próprio |
| Padrão de painel administrativo | telas e services administrativos | Reaproveitado o conceito de abas, moderação e CRUD |
| Player do YouTube | tela de episódio e helpers | Reaproveitado o conceito e a API do player oficial |
| Imagens e capas | `cached_network_image` e componentes de capa | Reaproveitado o padrão, com novo widget `SmartImage` |

## 4. O que foi copiado literalmente

Somente utilitários e widgets de baixo acoplamento, sem a identidade O Pest:

- `scale_helper.dart`
- `theme_colors.dart`
- `youtube_url.dart`
- `streaming_format.dart` (renomeado para `format_helpers.dart`)
- `senha.dart`
- `time_ago.dart`
- `app_spacing.dart`
- `app_states.dart`
- `animated_card_entry.dart`
- `custom_text_field.dart`
- `login_required.dart`

Nenhuma credencial, chave, URL de produção, imagem de marca O Pest ou arquivo de configuração do projeto original foi copiado.

## 5. O que foi adaptado

- Tema preto/vermelho da loja foi substituído por identidade cultural em azul, verde, vermelho e branco.
- Player de episódios foi reescrito para o acervo cultural (vídeos, entrevistas, documentários e registros visuais).
- Temporadas e episódios foram substituídos por categorias, entidades, projetos, artistas, espaços e coleções.
- Catálogo comercial foi substituído por acervo cultural.
- Favoritos de séries foram adaptados para favoritos de registros culturais.
- Progresso de episódios foi adaptado para progresso de vídeos do acervo.
- Painel administrativo comercial foi substituído por moderação e gestão cultural.
- Autenticação e perfis foram reimplementados em um schema cultural próprio.

## 6. O que não foi utilizado

Não foram trazidos para o novo projeto:

- Loja, produtos, categorias comerciais, marcas, estoque e variações.
- Carrinho, cupons, cartões, checkout, pedidos, pagamentos, frete, entregas e rastreio.
- Unidades/lojas parceiras e área do entregador.
- Feed/notícias administrativas e chat de atendimento.
- O Pest+ (assinaturas, planos, pré-venda, códigos de acesso, rifas e sorteios).
- Tabelas, migrations, Edge Functions, scripts e testes ligados a essas funcionalidades.
- Identidade visual, nome, ícones, splash e assets do O Pest.
- Credenciais e arquivos de configuração do Supabase do O Pest.

## 7. O que foi criado do zero para o novo conceito

- Domínio cultural: perfis e papéis, categorias dinâmicas, entidades, membros, artistas, projetos, colaboradores, eventos, mídias, espaços culturais, coleções, fileiras da home, moderação, denúncias, favoritos e progresso de vídeo.
- Player oficial do YouTube com retomada de progresso e tratamento de erros.
- Tela inicial com banners, fileiras horizontais, categorias e destaques controlados pelo administrador.
- Explorar com busca, filtros por área e tipo de conteúdo.
- Mapa cultural com espaços, entidades e projetos georreferenciados.
- Acervo com filtros de vídeo, entrevista, documentário, fotografia, registro histórico, áudio e documento.
- Perfil com papéis, contribuições e favoritos.
- Envio cultural com moderação obrigatória.
- Painel administrativo com moderação, categorias, home, coleções, acervo, entidades, projetos, artistas, espaços e usuários.
- Backend Supabase isolado no schema `cultura`, com RLS e Storage.

## 8. Riscos e observações

1. O projeto O Pest não possui licença de redistribuição documentada no repositório. O novo projeto não reutiliza identidade de marca nem funcionalidades comerciais, mas a validação jurídica da base aproveitada é recomendada antes de publicação.
2. O projeto Supabase informado já hospeda outro aplicativo no schema `public`. Para evitar conflito, o Barreiras Cultura usa exclusivamente o schema `cultura`.
3. O token de gerenciamento do Supabase foi utilizado apenas em comandos de administração e não foi gravado no código do aplicativo.
4. A política de vídeos não listados do YouTube não deve ser tratada como privacidade: qualquer pessoa com o link pode acessar.
5. A pasta `D:\aplicativos\Barreiras Cultura` já existia e foi mantida intacta, sem ser usada como base.
