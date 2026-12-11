# SorteiaTime — Documento do Projeto

> Aplicativo para organizar a pelada do início ao fim: colar a lista do WhatsApp, sortear os times, cronometrar as partidas, marcar gols, cartões e pagamentos, e no final exportar um relatório em PDF.

---

## 1. Visão geral

Nos grupos de pelada a lista de jogadores é montada no WhatsApp, normalmente assim:

```
⚽ PELADA QUINTA 20H ⚽
1. Joel
2. Felipe
3- Mike
4)
5. 
6 - Carlos ✅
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
| Linha sem número             | `PELADA QUINTA 20H`     | Ignorada (título/comentário) |
| Nome repetido                | `Joel` duas vezes       | Aviso de duplicado           |

- Depois de processar, mostra a **lista limpa** para revisão: dá para editar um nome, remover ou adicionar alguém manualmente.
- Opcional: seções como "Goleiros" ou "Suplentes" na lista podem ser detectadas numa versão futura.

### 3.2 Sorteio dos times

Configurações:

- **Quantidade de times** (ex.: 3)
- **Jogadores por time** (ex.: 5)

O app calcula automaticamente e avisa quando sobra gente. Exemplo: 17 jogadores, 3 times de 5 → 15 jogando, **2 sobrando**. O app pergunta o que fazer:

1. **Rodízio:** os jogadores que sobraram revezam entre os times (o app mostra quem entra em qual time).
2. **Time incompleto:** cria um time extra com os que sobraram (mesmo com menos jogadores).

Se faltar gente para completar os times, o app avisa e sugere ajustar a quantidade.

### 3.3 Craques (estrela ⭐) — evitar panela

- Em qualquer jogador dá para tocar na **estrela** e marcá-lo como craque.
- Ao **sortear de novo**, os craques são distribuídos em times diferentes (um por time; se houver mais craques que times, divide de forma equilibrada).
- O resto dos jogadores é sorteado normalmente.

### 3.4 Cores dos times

- Cada time recebe uma cor de camisa: amarelo, azul, vermelho, verde, branco, preto, laranja, colete etc.
- O nome do time passa a ser a cor (ex.: **Time Amarelo**) e a cor aparece no cabeçalho e no card do time.

### 3.5 Cronômetro da partida

- Definir o tempo da partida (ex.: **7 minutos**).
- Botões: **Iniciar**, **Pausar**, **Reiniciar**.
- Quando o tempo acaba: **apito/alarme + vibração**, mesmo com a tela bloqueada (notificação).
- Reiniciar a qualquer momento: fim do tempo, depois de um gol (regra "gol vira"), troca de times.
- A tela fica ligada enquanto o cronômetro roda.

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
- **Ausente** (marcar que não foi)

Toques curtos direto nos ícones da linha também funcionam (ex.: tocar no ⚽ soma um gol).

### 3.7 Partidas e placar dos times

- Registrar cada partida: **Time A × Time B** e o placar.
- Gols marcados nos jogadores somam automaticamente no placar do time.
- O app guarda o histórico da pelada: vitórias, empates, derrotas e gols de cada time.

### 3.8 Pagamentos

- Status por jogador: **Pago** / **Não pago**.
- Forma de pagamento: **Pix** ou **Dinheiro**.
- Resumo: quantos pagaram, quantos faltam, total em Pix e em dinheiro (valor por pessoa configurável).

### 3.9 Finalizar pelada e exportar relatório (PDF)

Botão **Finalizar** → **Exportar relatório**. O PDF traz:

- **Data** e nome da pelada.
- **Lista de jogadores:** time, gols, cartões, presença (quem não foi) e pagamento (Pix/Dinheiro/**Não pagou**).
- **Destaques do dia:**
  - 🏆 Time com mais vitórias / mais gols
  - ⚽ Artilheiro (jogador com mais gols)
  - 🟨🟥 Jogador com mais cartões
  - 💰 Pendências de pagamento
- Botão de **compartilhar** (WhatsApp ou qualquer app) e opção de **salvar** no celular.

> 📄 O layout do PDF seguirá o modelo de design que será enviado depois (arquivo `docs/DESIGN_PDF.md`).

### 3.10 Histórico

- As peladas finalizadas ficam salvas no celular para consultar ou exportar de novo.

---

## 4. Plataformas e distribuição

| Plataforma | Distribuição                                                                 |
|------------|------------------------------------------------------------------------------|
| Android    | **APK** gerado e enviado direto para as pessoas (WhatsApp, Drive, link).     |
| iOS        | Mesmo código. Para instalar no iPhone é preciso conta Apple Developer (TestFlight ou App Store) — iOS não instala arquivo avulso como o APK. |

Primeiro foco: **Android (APK)**. iOS fica pronto no código para quando houver conta Apple.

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
│   ├── players/            # ações rápidas: gol, cartão, pagamento
│   ├── report/             # geração do PDF e compartilhamento
│   └── history/            # peladas anteriores
test/
├── parser_test.dart
└── draw_test.dart
docs/
├── PROJETO.md              # este documento
└── DESIGN_PDF.md           # modelo do PDF (a enviar)
```

---

## 7. Modelo de dados

```
Pelada        id, nome, data, valorPorPessoa, duracaoPartidaSeg, status (aberta/finalizada)
Jogador       id, peladaId, nome, ordemNaLista, craque, presente
Time          id, peladaId, nome, cor
TimeJogador   timeId, jogadorId, reserva (rodízio)
Partida       id, peladaId, timeAId, timeBId, golsA, golsB, inicio, fim
Gol           id, partidaId, jogadorId, timeId, momento
Cartao        id, peladaId, jogadorId, tipo (amarelo/vermelho), momento
Pagamento     jogadorId, pago, forma (pix/dinheiro), valor
```

---

## 8. Algoritmos principais

### Parser da lista
1. Quebra o texto em linhas.
2. Para cada linha, procura um número no início: `^\s*\d{1,3}\s*[\.\-\)\:ºª]?\s*(.*)$`.
3. Remove emojis e símbolos soltos do nome e faz `trim`.
4. Se o nome ficou vazio → vaga vazia, ignora.
5. Linhas sem número no início são ignoradas.
6. Marca nomes duplicados para revisão.

### Sorteio
1. Separa craques e demais jogadores (ausentes ficam de fora).
2. Embaralha os craques e distribui um por time (round-robin).
3. Embaralha os demais e completa os times até o limite por time.
4. Quem sobrar → **rodízio** (distribuído como reserva entre os times) ou **time incompleto** (time extra).

---

## 9. Roadmap

| Fase | Entrega                                                               |
|------|-----------------------------------------------------------------------|
| 1    | Projeto Flutter, parser da lista com testes, tela de revisão de nomes |
| 2    | Sorteio (quantidade/tamanho, sobras, rodízio/time incompleto)         |
| 3    | Craques ⭐ e cores dos times                                           |
| 4    | Cronômetro com alarme e vibração                                      |
| 5    | Ações rápidas: gols, cartões, pagamentos (Pix/Dinheiro), presença     |
| 6    | Partidas, placar e estatísticas                                       |
| 7    | Relatório PDF (modelo de design) + compartilhar no WhatsApp           |
| 8    | Histórico, polimento visual e geração do APK via GitHub Actions       |
| 9    | Build iOS (quando houver conta Apple)                                 |

---

## 10. Pendências

- [ ] Receber o **modelo de design do PDF** (`docs/DESIGN_PDF.md`).
- [ ] Definir identidade visual do app (cores, logo).
- [ ] Definir se o valor da pelada é fixo por pessoa ou dividido pelo total.
