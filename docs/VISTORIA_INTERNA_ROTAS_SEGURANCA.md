# Vistoria interna - rotas, seguranca e rate limit

Data: 08/12/2026
Projeto: Barreiras Cultura
Escopo: navegacao/rotas, autenticacao, autorizacao, RLS, Storage, links externos, filtros de busca e limites de uso.

## 1. Resumo executivo

A vistoria encontrou uma base segura para um aplicativo institucional: RLS ativo em todas as tabelas, trigger que impede auto-promocao de papel, Storage com politica por pasta do usuario, chave anonima apenas no cliente e `.env` fora do versionamento. As principais lacunas estavam em protecao de rotas administrativas/filhas de formulario, tratamento de rotas inexistentes, validacao de links externos, injecao de filtros PostgREST, limite de denuncias e limite de tentativas de login.

Foram implementadas melhorias sem alterar o layout aprovado:

- tela amigavel para rotas inexistentes;
- guarda de rota para formularios de contribuicao e subrotas administrativas;
- validacao do parametro `from` para evitar redirecionamento indevido;
- allowlist central de esquemas para links externos (`SafeUrl`);
- sanitizacao do termo de busca enviado ao PostgREST;
- limite de tentativas de login/cadastro no cliente;
- limite de denuncias por conteudo e por usuario no cliente;
- limite de envios de contribuicao por usuario no cliente;
- limite de tamanho do motivo de denuncia;
- migration preparada para rate limit de denuncias no servidor.

## 2. Rotas auditadas

### Publicas

- `/`
- `/carnaval`
- `/areas`
- `/entidades`
- `/artistas`
- `/projetos`
- `/espacos`
- `/midias`
- `/colecao/:id`
- `/categoria/:id`
- `/entidade/:id`
- `/projeto/:id`
- `/artista/:id`
- `/espaco/:id`
- `/midia/:id`
- `/evento/:id`
- `/evento/:id/rota`
- `/login`
- `/registro`

### Protegidas por autenticacao

- `/contribuir`
- `/contribuir/entidade`
- `/contribuir/projeto`
- `/contribuir/midia`
- `/contribuir/espaco`
- `/contribuir/artista`
- `/contribuir/evento`
- `/admin`
- `/admin/entidade`
- `/admin/projeto`
- `/admin/midia`
- `/admin/espaco`
- `/admin/artista`
- `/admin/evento`

### Melhorias aplicadas nas rotas

1. `errorBuilder` global com tela de pagina nao encontrada.
2. Redirecionamento de subrotas `/admin/*` para `/admin` quando o usuario nao e moderador/admin.
3. Redirecionamento de formularios `/contribuir/*` para o hub `/contribuir` quando o usuario nao tem permissao de contribuir.
4. Validacao do parametro `from`: apenas caminhos internos, sem `//`, sem barra invertida e sem loop para login/registro.
5. Redirecionamento pos-login preservado para o caminho solicitado.
6. Rotas de detalhe continuam com tratamento de id inexistente e estado vazio proprio.

### Recomendacoes de rota ainda nao implementadas

- Criar rota publica `/eventos` com a mesma listagem de acervo.
- Adicionar restauracao de aba no shell via query string (`?tab=mapa`, por exemplo).
- Adicionar observabilidade de navegacao (rota atual, tempo de tela, erros de deep link).
- Configurar deep links oficiais Android/iOS para compartilhamento de eventos e midias.

## 3. Seguranca do backend

### Pontos fortes confirmados

- RLS habilitado em todas as tabelas do schema `cultura`.
- Conteudo publico somente com `status = approved`.
- Inserts de usuario comum forcados para `draft`/`pending`.
- Trigger `bc_guard_profile_role` impede que usuario comum altere o proprio papel.
- Storage com bucket publico `cultura-media`, limite de 10 MB e MIME types de imagem.
- Upload restrito a pasta do proprio usuario.
- Leitura publica de imagens, como esperado para o acervo.
- Chave anonima publica usada no app; nenhuma chave `service_role` no cliente.
- `.env` e `.env.*` ignorados pelo Git.

### Riscos e recomendacoes

1. **Bucket publico para conteudo pendente**: imagens enviadas para moderacao ficam acessiveis por URL publica mesmo antes da aprovacao. Recomendacao: bucket privado para uploads pendentes ou URLs assinadas.
2. **Projeto Supabase compartilhado**: o schema `cultura` isola tabelas, mas Auth, Storage e projeto sao compartilhados. Recomendacao: projeto dedicado para producao.
3. **Rate limit de Auth**: depende da configuracao do painel do Supabase. Recomendacao: habilitar limites de login/cadastro, CAPTCHA, confirmacao de e-mail e MFA para administradores.
4. **Fallback de chave anonima no workflow**: a chave anonima e publica por natureza, mas o ideal e usar somente secrets do GitHub e nao manter fallback no arquivo.
5. **Headers de seguranca no GitHub Pages**: configurar CSP, X-Content-Type-Options e Referrer-Policy quando o provedor permitir.
6. **Backup e monitoramento**: configurar backups, alertas de erros, logs de acesso e revisao periodica de RLS.
7. **Insercao de perfil com papel elevado**: a policy de insert permitia qualquer papel, e o trigger existente cobria apenas update. A migration 14 adiciona um trigger de insert que forca ole = 'user' para usuarios comuns.\r\n8. **Direitos de imagem**: manter o fluxo de credito e autorizacao de imagens, especialmente as de terceiros.

## 4. Rate limit aplicado no app

| Acao | Limite no cliente |
| --- | --- |
| Login | 5 tentativas por minuto por e-mail |
| Cadastro | 3 tentativas por 10 minutos por e-mail |
| Denuncia | 3 por conteudo e 10 por usuario a cada 10 minutos |
| Contribuicao | 10 envios por usuario a cada 5 minutos |

Esses limites sao uma primeira barreira contra duplo toque e abuso casual. Eles nao substituem o rate limit do servidor.

### Rate limit no servidor

Foi criada a migration `20261207000014_rate_limit_guard.sql` com trigger que bloqueia mais de 5 denuncias por usuario em 10 minutos. A migration precisa ser aplicada no Supabase; a tentativa de aplicacao via API de gerenciamento falhou porque o token de gerenciamento informado estava invalido/expirado no momento da vistoria.

## 5. Links externos e filtros

- Todos os `launchUrl` foram centralizados em `SafeUrl`, com allowlist de `http`, `https`, `mailto` e `tel`.
- Links `javascript:`, `file:`, `content:` e `intent:` sao bloqueados.
- URLs HTTP/HTTPS sem host sao rejeitadas.
- O validador de formularios agora aceita apenas `http` e `https`.
- O termo de busca enviado ao PostgREST remove caracteres de controle de filtro (virgula, parenteses, `%`, aspas, barra invertida) e limita o tamanho a 80 caracteres.

## 6. Testes realizados

| Verificacao | Resultado |
| --- | --- |
| `flutter analyze` | Sem erros |
| `flutter test` | 32 testes aprovados |
| Testes de `SafeUrl` | Esquemas permitidos aceitos e perigosos bloqueados |
| Testes de `RateLimiter` | Limite por janela e reset funcionando |
| Build/instalacao | Validar no fechamento desta entrega |

## 7. Proximos passos recomendados

1. Aplicar a migration de rate limit de denuncias no Supabase.
2. Configurar rate limits e CAPTCHA no Supabase Auth.
3. Ativar confirmacao de e-mail e MFA para administradores.
4. Revisar bucket publico e politica de imagens pendentes.
5. Configurar projeto Supabase dedicado para producao.
6. Adicionar observabilidade de rotas e erros.
7. Revisar periodicas de RLS, Storage e acessos administrativos.
