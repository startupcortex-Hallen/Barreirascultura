# Barreiras Cultura — guia de trabalho

## Publicação (padrão obrigatório)
- O usuário testa fisicamente no iPhone pelo Safari. Por isso, **toda alteração concluída deve ser commitada e enviada para a `main`**, e o deploy do GitHub Pages deve ser acompanhado até concluir com sucesso.
- Fluxo padrão após qualquer mudança:
  1. `dart format` nos arquivos alterados
  2. `flutter analyze`
  3. `flutter test`
  4. validar no emulador Android quando a mudança for visual (`emulator-5554`)
  5. `flutter build web --release --base-href /Barreirascultura/ --dart-define-from-file=.env` quando houver mudança web/tema
  6. `git add -A`, commit descritivo e `git push origin main`
  7. confirmar que o workflow `.github/workflows/deploy.yml` terminou com `success` e que https://startupcortex-hallen.github.io/Barreirascultura/ responde com a nova versão
- Não deixar melhorias apenas locais: o esperado é que a versão online esteja sempre atualizada ao final da tarefa.

## Contexto do app
- App Flutter (Android/iOS/Web) do acervo cultural de Barreiras. Backend Supabase via `--dart-define-from-file=.env` (arquivo ignorado pelo git).
- O tema padrão é **Carnaval** (`ThemeProvider`, chave `app_theme_mode_v2`), com botão no topo do app para voltar ao tema Clássico. A preferência é salva em `SharedPreferences`.
- As cores do navegador (Safari iOS topo/base, `theme-color`, `html/body` e `.safari-tint-top/bottom`) acompanham o tema via `lib/core/helpers/browser_chrome*.dart` e o script inline em `web/index.html`. Ao mudar cores de tema, atualizar os dois lugares.
- A Home traz a seção completa do Carnaval (`lib/ui/widgets/carnaval/carnaval_home_section.dart`): atrações/cantores, lojas abertas, fotos com QR, patrocinadores e CTA. A rota `/carnaval` aceita `?secao=programacao|blocos|fotos|polos` e `?dia=5..10`.
- Cobertura de fotos (`carnaval_coverage_section.dart` e `carnaval_photo_screen.dart`): fotos sempre em formato horizontal (paisagem), agrupadas por dia, com download (`photo_download*.dart`) e QR code. QR codes apontam para `https://startupcortex-hallen.github.io/Barreirascultura/#/carnaval/foto/<id>`.
- A aba **Comércio** (antes Mapa) mostra a editoria de estabelecimentos de Barreiras que funcionam no Carnaval dentro do mapa (`map_screen.dart`), com detalhe do estabelecimento (`/carnaval/estabelecimento/:id`) e área de compra do dono do estabelecimento (`/carnaval/anuncie`, `establishment_purchase_screen.dart`, pedidos em `carnaval_ad_store.dart`).
- Logo oficial: no tema Carnaval usar `assets/branding/logo_wordmark_carnaval.png` / `logo_carnaval.png` (topo, login, splash web e selo); no tema Clássico manter `logo_wordmark.png` / `logo.png`.
