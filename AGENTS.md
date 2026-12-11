# AGENTS.md — Instruções para agentes de IA

Você vai desenvolver o **SorteiaTime**, um app Flutter (Android/iOS) para organizar peladas. Siga o projeto que já existe e estilize tudo de acordo com o guia de design.

## Documentos obrigatórios (ler antes de qualquer tarefa)

| Documento | Para quê |
|-----------|----------|
| [docs/PROJETO.md](docs/PROJETO.md) | O que o app faz: funcionalidades, regras (parser, sorteio, presença/faltas), stack, arquitetura, modelo de dados e roadmap |
| [docs/DESIGN.md](docs/DESIGN.md) | Como o app e os relatórios devem parecer: cores, tipografia, componentes, telas, PDF e planilha |
| [docs/COMMITS.md](docs/COMMITS.md) | Padrão obrigatório de commits |
| `docs/logo/` | `logo.png`, `icon.png` e `modelo.pdf` (referências visuais oficiais) |

Se o pedido conflitar com esses documentos, pare e pergunte antes de seguir.

## Sua tarefa

1. **Implementar o projeto** descrito em `docs/PROJETO.md`, na ordem do **Roadmap** (seção 9), uma fase de cada vez.
2. **Estilizar seguindo `docs/DESIGN.md`** em tudo: telas, componentes, ícone, splash, relatório PDF e planilha.
3. **Criar o tema primeiro:** antes de qualquer tela, montar `lib/app/theme/` (`app_colors.dart`, `team_colors.dart`, `app_typography.dart`, `app_theme.dart`) com os tokens do DESIGN.md. Toda tela, PDF e planilha usa esses tokens.

## Regras técnicas

- **Stack fixa:** Flutter 3 + Dart 3, Riverpod, Drift (SQLite), go_router, `pdf` + `printing`, `excel` + `csv`, `share_plus`, `flutter_local_notifications`, `wakelock_plus`. Não troque nem adicione bibliotecas sem justificar.
- **Arquitetura feature-first** como em `docs/PROJETO.md` seção 6 (`lib/app`, `lib/core`, `lib/data`, `lib/features/...`).
- **Offline:** nada de backend, login ou chamadas de rede. Fontes e imagens locais em `assets/`.
- **Logo e ícone:** copie de `docs/logo/` para `assets/branding/`. Nunca modifique, recolora ou distorça a logo.
- **Cores e fontes:** só os tokens do DESIGN.md. Nada de hex solto em telas.
- **PDF:** fiel ao `docs/logo/modelo.pdf` com as adaptações da seção 7.8 do DESIGN.md (logo no cabeçalho, preto da marca, linha verde, destaques do dia).
- **Planilha:** seção 7.9 do DESIGN.md.
- **Testes:** parser da lista e algoritmo de sorteio com testes unitários em `test/`. Rode `flutter analyze` e `flutter test` antes de cada commit.
- **Formatação:** `dart format .` antes de cada commit; siga as regras do `flutter_lints`.
- **Textos do app:** português do Brasil, tom da seção 14 do DESIGN.md. Sem emojis decorativos.

## Commits

Siga rigorosamente [docs/COMMITS.md](docs/COMMITS.md):

- Formato `tipo: descrição curta`, em minúsculas e com verbo no presente (`feat: adiciona parser da lista`).
- Um commit por tarefa; nunca misture tarefas diferentes.
- Analise o `git diff` antes de commitar; não inclua arquivos não relacionados nem informações sensíveis.
- Não descarte alterações existentes.
- **Não faça push sem autorização.**

## Antes de entregar

- Confira os **critérios de aprovação** (seção 18 do DESIGN.md).
- Rode o app e verifique a tela que você mexeu.
- Atualize `docs/PROJETO.md` se alguma regra mudou e marque a fase do roadmap concluída.
