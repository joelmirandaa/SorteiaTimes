# SorteiaTime — Documento do Projeto

> Aplicativo para organizar a pelada do início ao fim: colar a lista do WhatsApp, sortear os times, cronometrar as partidas, marcar gols, cartões e pagamentos, e no final exportar um relatório em PDF.

---

## 1. Visão geral

Nos grupos de pelada a lista de jogadores é montada no WhatsApp, normalmente assim:

```
PELADA QUINTA 20H
1. Joel
2. Felipe
3- Mike
```

O SorteiaTime recebe esse texto colado, **entende quem está na lista**, descarta o que não é jogador (título, vagas vazias, emojis) e devolve só os nomes, prontos para o sorteio. A partir daí, tudo acontece numa tela só: times, cores, cronômetro, gols, cartões e pagamentos — sem precisar ficar entrando em menus.

### Princípios

- **Rápido na quadra:** qualquer ação comum (gol, cartão, pagamento) em no máximo 1–2 toques.
- **Tudo visível:** o status de cada jogador aparece direto na lista, sem abrir outra tela.
- **Funciona offline:** nada depende de internet nem de cadastro. Os dados ficam no celular.
- **Fácil de compartilhar:** o relatório final sai em PDF, pronto para mandar no WhatsApp.

---

## 2. Fluxo do usuário

```
Colar lista  →  Revisar nomes  →  Configurar sorteio  →  Times sorteados
                                                              │
     ┌────────────────────────────────────────────────────────┘
     ▼
Escolher cores  →  Pelada rolando (cronômetro + gols + cartões + pagamentos)
                                                              │
                                                              ▼
                                               Finalizar  →  Relatório PDF  →  Compartilhar
```

---

## 3. Funcionalidades

### 3.1 Importar lista (colar do WhatsApp)

Tela inicial com um campo grande de texto e o botão **Colar**.

**Regras do parser:**

| Situação na lista            | Exemplo                 | Resultado                    |
|------------------------------|-------------------------|------------------------------|
| Linha numerada com nome      | `1. Joel`               | `Joel`                       |
| Formatos variados de número  | `1-`, `1)`, `01`, `1 -` | Todos reconhecidos           |
| Vaga vazia                   | `5.` ou `4)`            | Ignorada                     |
| Espaços extras               | `2.    Felipe   `       | `Felipe`                     |
| Emojis/marcações             | `6 - Carlos ✅`          | `Carlos`                     |
| Emoji/marcador antes do nº   | `✅12- Joel`, `• 3 Ana`  | `Joel`, `Ana`                |
| Nome grudado no número       | `12Joel`                | `Joel`                       |
| Linha sem número             | `PELADA QUINTA 20H`     | Ignorada (título/comentário) |
| Horário ou data no começo    | `19:30`, `20h`, `11/12` | Ignorada                     |
| Nome sem número no meio      | `2. Bia` / `Caio` / `4. Davi` | Entra, marcado **SEM NÚMERO** para conferir |
| Lista sem nenhum número      | uma linha por nome      | Cada linha com cara de nome vira jogador (com aviso) |
| Número 0, negativo, repetido ou fora de ordem | `0. Ana`, `-1. Bia`, `3.` duas vezes | Todos entram |
| Nome repetido                | `Joel` duas vezes       | Aviso de duplicado           |

- Caracteres invisíveis que o WhatsApp põe ao copiar são ignorados.
- Depois de processar, mostra a **lista limpa** para revisão: dá para editar um nome, remover ou adicionar alguém manualmente.
- Se algum número da lista ficou sem jogador (vaga vazia ou linha que não deu para ler), a revisão avisa quais números foram, para conferir.
- Opcional: seções como "Goleiros" ou "Suplentes" na lista podem ser detectadas numa versão futura.

### 3.2 Sorteio dos times

Configurações:

- **Quantidade de times** (ex.: 3)
- **Jogadores por time** (ex.: 5)

O app calcula automaticamente e avisa quando sobra gente. Exemplo: 17 jogadores, 3 times de 5 → 15 jogando, **2 sobrando**. O app pergunta o que fazer:

1. **Time incompleto** (já vem marcado): cria um time extra com os que sobraram (mesmo com menos jogadores).
2. **Rodízio:** os jogadores que sobraram revezam entre os times (o app mostra quem entra em qual time).

Se faltar gente para completar os times, o app avisa e sugere ajustar a quantidade.

**Times prontos (opção secundária)**

No topo da tela de configurar o sorteio há duas opções: **Sortear times** (principal, já vem marcada) e **Times prontos**.

- Para quando os times já vêm formados na lista. O app separa os times sozinho quando a lista tem títulos com "Time"/"Equipe" (`TIME 1`, `Time Azul`) ou quando a numeração volta para o 1.
- Sem separação na lista, ela é dividida no meio. Tocar num jogador passa ele para o próximo time. Também dá para mudar a quantidade de times.
- Você informa os **jogadores por time**. O botão **Sortear quem começa** sorteia, em cada time, os titulares. Quem sobra fica no rodízio do próprio time, na ordem sorteada de entrada (1º, 2º...).
- Ninguém troca de time e craques não contam. **Sortear de novo quem começa** refaz só essa parte.
- Daí em diante tudo funciona igual: cores, placar, cartões, relatório e histórico.

### 3.3 Craques (estrela ⭐) — evitar panela

- Em qualquer jogador dá para tocar na **estrela** e marcá-lo como craque.
- Ao **sortear de novo**, os craques são distribuídos em times diferentes (um por time; se houver mais craques que times, divide de forma equilibrada).
- O resto dos jogadores é sorteado normalmente.

### 3.4 Cores dos times

- Cada time recebe uma cor de camisa: amarelo, azul, vermelho, verde, branco, preto, laranja, colete etc.
- O nome do time passa a ser a cor (ex.: **Time Amarelo**) e a cor aparece no cabeçalho e no card do time.

### 3.5 Cronômetro da partida

- Definir o tempo da partida (padrão **7 minutos**; atalhos de 5, 7, 10, 12 e 15 e ajuste de 1 em 1 minuto, até 90). Só dá para trocar com o cronômetro parado.
- Botões: **Iniciar**, **Pausar**, **Reiniciar**.
- **Encerrar partida** para o cronômetro na hora; depois é só reiniciar para a próxima.
- Quando o tempo acaba: **apito/alarme + vibração**, mesmo com a tela bloqueada (notificação).
- Reiniciar a qualquer momento: fim do tempo, depois de um gol (regra "gol vira"), troca de times.
- A tela fica ligada enquanto o cronômetro roda.
- O tempo é calculado pelo relógio (hora de início + tempo corrido), então continua certo com o app em segundo plano.
- O tempo restante fica sempre visível na barra superior da pelada; tocar nele abre a aba Jogo.

### 3.6 Ações rápidas no jogador (tudo explícito na lista)

Cada jogador aparece numa linha com os indicadores sempre visíveis:

```
⭐ Joel Marcel Miranda    ⚽ 2   🟨 1   🟥 0   💰 Pago (Pix)
```

Tocando no nome, abre um painel rápido (bottom sheet) com botões grandes:

- **⚽ +1 gol / −1 gol**
- **🟨 Cartão amarelo** / **🟥 Cartão vermelho** (com desfazer)
- **💰 Pagamento:** Não pago → Pago, escolhendo **Pix** ou **Dinheiro**
- **⭐ Craque** (liga/desliga)
- **Faltou** (marcar que o jogador não foi — ver 3.9)

Toques curtos direto nos ícones da linha também funcionam (ex.: tocar no ⚽ soma um gol).

Na aba **Jogadores** a lista vem separada por time (com o rodízio junto e, no fim, quem ficou fora do sorteio). Gol, cartão, pagamento e falta marcados na linha mostram um aviso com **Desfazer**; no painel rápido, os próprios botões desfazem (−1 gol, Tirar 1 amarelo/vermelho, Não pago, Presente).

### 3.7 Partidas e placar dos times

- **Escolha os times:** escolhe a cor de cada time (Time A × Time B) e toca em **"Toque aqui para marcar os gols"** para abrir o placar.
- No placar, **+ Gol** pergunta quem fez (ou gol sem autor); **−** tira o último gol.
- **Dar cartão** no placar: escolhe um dos dois times da partida, o jogador e o cartão (amarelo ou vermelho), sem sair do cronômetro.
- Gols marcados nos jogadores somam automaticamente no placar do time.
- O app guarda o histórico da pelada: vitórias, empates, derrotas e gols de cada time.

### 3.8 Pagamentos

- Status por jogador: **Pago** / **Não pago**.
- Forma de pagamento: **Pix** ou **Dinheiro**.
- Resumo: quantos pagaram, quantos faltam, total em Pix e em dinheiro (valor por pessoa configurável).

### 3.9 Presença e faltas

Cada jogador da lista tem só dois status de presença:

| Status       | Como fica assim                                                       |
|--------------|-----------------------------------------------------------------------|
| **Presente** | Estado inicial de todo mundo.                                          |
| **Faltou**   | Marcado na mão pelo botão **Faltou** ou no modo **"Marcar faltas"**.   |

**Marcar só quem faltou**

- Na lista de jogadores existe o botão **Faltou** em cada nome (no painel rápido e com um toque longo na linha).
- Também há o modo **"Marcar faltas"**: a lista vira uma seleção e você toca só nos nomes de quem não foi.
- Quem está marcado como **Faltou** fica fora do sorteio e aparece riscado/esmaecido na lista.
- Dá para desfazer a falta a qualquer momento (volta para **Presente**).
- Se um jogador marcado como **Faltou** receber gol, cartão ou pagamento, o app pergunta se ele deve virar **Presente**.

**Ao finalizar a pelada**

Ao tocar em **Finalizar**, o app mostra quem está como **Faltou** para conferir (ou avisa que ninguém faltou) e só então salva no histórico. Peladas antigas salvas com "Sem marcação" contam como **Presente**.

### 3.10 Finalizar pelada e exportar relatório (PDF e planilha)

Botão **Finalizar** e, logo abaixo na aba Resumo, **Exportar PDF** e **Exportar planilha** (funcionam antes ou depois de finalizar). O PDF traz:

- **Data** e nome da pelada.
- **Lista de jogadores:** time, gols, cartões, presença (**Presente**/**Faltou**) e pagamento (Pix/Dinheiro/**Não pagou**).
- **Faltas do dia:** lista separada com quem faltou.
- **Destaques do dia:**
  - Time com mais vitórias / mais gols
  - Artilheiro (jogador com mais gols)
  - Jogador com mais cartões
  - Pendências de pagamento
- Botão de **compartilhar** (WhatsApp ou qualquer app) e opção de **salvar** no celular.

> O layout do PDF e da planilha segue o guia de design ([DESIGN.md](DESIGN.md), seções 7.8 e 7.9), baseado em `docs/logo/modelo.pdf`.

**Exportar planilha (Excel/XLSX)**

Além do PDF, botão **Exportar planilha**, para controle de presença e pagamento ao longo das semanas. Uma linha por jogador:

| Data       | Jogador | Time    | Presença | Gols | Amarelos | Vermelhos | Pago | Forma    |
|------------|---------|---------|----------|------|----------|-----------|------|----------|
| 11/12/2026 | Joel    | Amarelo | Presente | 2    | 1        | 0         | Sim  | Pix      |
| 11/12/2026 | Felipe  | Azul    | Presente | 0    | 0        | 0         | Sim  | Dinheiro |
| 11/12/2026 | Mike    | —       | Faltou   | 0    | 0        | 0         | Não  | —        |

- Exporta a pelada atual ou o **histórico de várias peladas** numa planilha só (uma aba por pelada + aba de resumo com total de faltas, gols e pagamentos por jogador).
- Também sai em **CSV** para abrir no Google Planilhas.
- Compartilha pelo WhatsApp/Drive igual ao PDF.

### 3.11 Histórico

- As peladas finalizadas ficam salvas no celular para consultar ou exportar de novo.
- Finalizar de novo a mesma pelada **atualiza** o registro (não duplica).
- Na tela inicial, **Peladas anteriores** lista da mais recente para a mais antiga. Tocar abre o detalhe: destaques, classificação, **PDF**, **Planilha** e **Excluir** (com confirmação).
- Com 2 ou mais peladas salvas aparece **Planilha com as N peladas**: uma aba por pelada + aba **Resumo** (jogadores juntados pelo nome, sem diferenciar maiúsculas e espaços).

### 3.12 Partidas e classificação

- Placar na aba **Jogo**: escolhe Time A × Time B, marca gols (com ou sem autor) e encerra a partida. O gol marcado pela aba Jogadores também entra no placar da partida em andamento, e o **Desfazer** tira dos dois.
- Classificação: vitórias, depois pontos (3/1), saldo, gols pró e ordem do time.
- **Time vencedor** do dia: mais vitórias quando houve partidas encerradas; sem partidas, o time com mais gols.

---

## 4. Plataformas e distribuição

| Plataforma | Distribuição                                                                 |
|------------|------------------------------------------------------------------------------|
| Android    | **APK** gerado e enviado direto para as pessoas (WhatsApp, Drive, link).     |
| iOS        | Mesmo código. Para instalar no iPhone é preciso conta Apple Developer (TestFlight ou App Store) — iOS não instala arquivo avulso como o APK. |

Foco: **Android (APK)**. A fase de build iOS foi cancelada; o código Flutter continua compatível caso um dia seja retomada.

---

## 5. Stack técnica

**Flutter (Dart)** — um único código para Android e iOS, gera APK com um comando, ótimo desempenho e biblioteca madura de PDF.

| Necessidade                 | Tecnologia / pacote                                   |
|-----------------------------|-------------------------------------------------------|
| Framework                   | Flutter 3 + Dart 3                                    |
| Gerenciamento de estado     | Riverpod                                              |
| Banco local (offline)       | Drift (SQLite)                                        |
| Navegação                   | go_router                                             |
| Geração de PDF              | `pdf` + `printing`                                    |
| Planilha (XLSX / CSV)       | `excel` + `csv`                                       |
| Ajustes no XLSX             | `archive` (já vinha junto do `excel`): o `excel` não congela o cabeçalho, não liga filtro e não coloca imagem, então o arquivo é aberto e esses itens são acrescentados direto no XML |
| Compartilhar (WhatsApp)     | `share_plus`                                          |
| Alarme / notificação        | `flutter_local_notifications` + `vibration`           |
| Som do apito                | `audioplayers`                                        |
| Manter tela ligada          | `wakelock_plus`                                       |
| Colar da área de transferência | `Clipboard` (nativo do Flutter)                    |
| Testes                      | `flutter_test` (parser e sorteio com testes unitários)|
| CI / build do APK           | GitHub Actions (gera o APK a cada release)            |

Sem backend nesta primeira versão: tudo local no aparelho.

---

## 6. Arquitetura e estrutura de pastas

Organização por funcionalidade (feature-first):

```
lib/
├── main.dart
├── app/                    # tema, rotas, configuração geral
├── core/                   # utilitários, cores, constantes
├── data/
│   ├── database/           # Drift: tabelas e DAOs
│   └── repositories/
├── features/
│   ├── import_list/        # colar lista + parser
│   ├── draw/               # configuração e algoritmo de sorteio
│   ├── teams/              # times, cores, craques
│   ├── match/              # cronômetro, placar, partidas
│   ├── players/            # ações rápidas: gol, cartão, pagamento, presença/falta
│   ├── report/             # geração do PDF e compartilhamento
│   └── history/            # peladas anteriores
test/
├── parser_test.dart
└── draw_test.dart
docs/
├── PROJETO.md              # este documento
├── DESIGN.md               # guia de design (app, PDF e planilha)
├── COMMITS.md              # padrão de commits
└── logo/                   # logo.png, icon.png, modelo.pdf
```

---

## 7. Modelo de dados

```
Pelada        id, nome, data, valorPorPessoa, duracaoPartidaSeg, status (aberta/finalizada)
Jogador       id, peladaId, nome, ordemNaLista, craque, presenca (semMarcacao/presente/faltou), presencaManual
Time          id, peladaId, nome, cor
TimeJogador   timeId, jogadorId, reserva (rodízio)
Partida       id, peladaId, timeAId, timeBId, golsA, golsB, inicio, fim
Gol           id, partidaId, jogadorId, timeId, momento
Cartao        id, peladaId, jogadorId, tipo (amarelo/vermelho), momento
Pagamento     jogadorId, pago, forma (pix/dinheiro), valor
```

**Como está implementado (fases 6–8):** a pelada em andamento vive em memória (Riverpod). Ao **finalizar**, o app grava no Drift um **retrato** da pelada inteira (`PeladaReport` em JSON: times, jogadores com gols/cartões/pagamento/presença, partidas e valor por pessoa). Assim o relatório antigo nunca muda, mesmo que as regras do app mudem depois.

```
SavedPeladas  id, name, date, savedAt, playerCount, teamCount, snapshot (JSON do PeladaReport, version 1)
```

As entidades acima continuam sendo o modelo lógico; o JSON segue a mesma estrutura. Se um dia precisar consultar por jogador direto no SQLite, dá para migrar o retrato para tabelas normalizadas com uma versão nova do schema.

---

## 8. Algoritmos principais

### Parser da lista
1. Quebra o texto em linhas.
2. Tira caracteres invisíveis, converte dígitos em emoji (1️⃣ → 1) e descarta o que vem antes do número (emoji, marcador, `#`).
3. Pula horário/data no começo (`19:30`, `20h30`, `11/12`).
4. Procura o número no início, seguido de separador (`. - ) : º ª / = > |`), espaço ou nome grudado (`12Joel`; `20h`, `20hs` e `5x5` não contam).
5. Remove emojis e símbolos soltos do nome e faz `trim`.
6. Se o nome ficou vazio → vaga vazia, ignora.
7. Linhas sem número entre a primeira e a última linha numerada entram como jogador se parecem nome (tem letra, nenhum dígito, até 5 palavras, não terminam com `:`, `?` ou `!`). Antes da primeira e depois da última são ignoradas (título, recados).
   Se a lista não tem nenhum número, cada linha com cara de nome vira jogador (mínimo 2).
8. Marca nomes duplicados para revisão.

### Presença no fechamento
1. Todo mundo começa **Presente**; só vira **Faltou** marcado na mão.
2. Ao finalizar, o app lista quem está como **Faltou** para conferir e confirma.
3. Nada é alterado automaticamente.

### Sorteio
1. Separa craques e demais jogadores (quem está como **Faltou** fica de fora).
2. Embaralha os craques e distribui um por time (round-robin).
3. Embaralha os demais e completa os times até o limite por time.
4. Quem sobrar → **time incompleto** (time extra, opção padrão) ou **rodízio** (distribuído como reserva entre os times).

### Times prontos
1. Cada time vem da lista (blocos) ou montado na mão; quem está como **Faltou** fica de fora.
2. Em cada time, embaralha os jogadores: os primeiros (até "jogadores por time") começam jogando.
3. Os demais ficam no rodízio do próprio time, na ordem embaralhada (ordem de entrada).

---

## 9. Roadmap

| Fase | Entrega                                                               |
|------|-----------------------------------------------------------------------|
| 1    | Projeto Flutter, parser da lista com testes, tela de revisão de nomes (concluída) |
| 2    | Sorteio (quantidade/tamanho, sobras, rodízio/time incompleto) (concluída) |
| 3    | Craques ⭐ e cores dos times (concluída)                               |
| 4    | Cronômetro com alarme e vibração (concluída)                          |
| 5    | Ações rápidas: gols, cartões, pagamentos (Pix/Dinheiro), presença e faltas (concluída) |
| 6    | Partidas, placar e estatísticas (concluída)                           |
| 7    | Relatório PDF (modelo de design), planilha XLSX/CSV + compartilhar no WhatsApp (concluída) |
| 8    | Histórico, polimento visual e geração do APK via GitHub Actions (concluída) |
~~9 — Build iOS~~: **cancelada**. O app é só Android (APK). O código continua Flutter, então dá para retomar no futuro se precisar.

---

## 10. Pendências

- [x] Receber o **modelo de design do PDF** (`docs/logo/modelo.pdf`, especificado em `docs/DESIGN.md`).
- [x] Definir identidade visual do app (cores, logo) — ver `docs/DESIGN.md`.
- [ ] Definir se o valor da pelada é fixo por pessoa ou dividido pelo total.
