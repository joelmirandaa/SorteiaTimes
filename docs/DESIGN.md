# SorteiaTime — Guia de Design e Padrão Visual

> Especificação visual oficial do SorteiaTime: identidade, cores, tipografia, componentes, telas do app e o modelo do relatório em PDF e da planilha. Todo código de interface e todo arquivo exportado devem seguir este documento.

Arquivos de referência (pasta `docs/logo/`):

| Arquivo      | O que é                                                                 | Uso                                                       |
|--------------|-------------------------------------------------------------------------|-----------------------------------------------------------|
| `logo.png`   | Logo principal (escudo com coroa, bola e "SORTEIA TIME"), 1059×1024, fundo transparente | Splash, tela inicial, cabeçalho do PDF e da planilha |
| `icon.png`   | Ícone do app (logo em formato de ícone arredondado), 490×509, fundo transparente | Ícone do Android/iOS, notificações, rodapé do PDF |
| `modelo.pdf` | Modelo da ficha de controle da pelada (A4 paisagem)                     | Base do layout do relatório PDF e da planilha            |

---

## 1. IDENTIFICAÇÃO DO PROJETO

- **Nome do projeto:** SorteiaTime
- **Descrição:** aplicativo para organizar a pelada: colar a lista do WhatsApp, sortear os times, cronometrar as partidas, marcar gols, cartões, pagamentos e faltas e exportar relatório em PDF e planilha.
- **Objetivo principal:** tirar a organização da pelada do papel e do WhatsApp e deixar tudo numa tela só, rápida de usar na quadra.
- **Público-alvo:** organizadores e jogadores de peladas e futebol amador (society, futsal, campo).
- **Localização ou região de atuação:** Brasil (textos em português, pagamentos em PIX/dinheiro, data `dd/MM/aaaa`).
- **Tipo de aplicação:** (X) Aplicativo — Android (APK) e iOS.
- **Tecnologias utilizadas:** Flutter 3 + Dart 3, banco local SQLite (offline).
- **Frameworks e bibliotecas:** Riverpod, Drift, go_router, `pdf` + `printing`, `excel` + `csv`, `share_plus`, `flutter_local_notifications`, `wakelock_plus`, `flutter_launcher_icons`, `flutter_native_splash`.
- **Responsável pelo projeto:** Joel M. Miranda.

Detalhes de funcionalidades: [PROJETO.md](PROJETO.md).

---

## 2. IDENTIDADE VISUAL

- **Nome da marca:** SorteiaTime (na logo: "SORTEIA TIME").
- **Slogan:** sugestão (a confirmar): "Cola a lista, sorteia o time."
- **Descrição da identidade:** escudo esportivo com fundo preto, contornos em **verde neon**, letreiro "SORTEIA" em **branco/prata**, "TIME" em **verde-limão**, **coroa amarela/laranja** no topo, faixas laterais em verde e laranja, bola de futebol no centro e uma **estrela** branca na ponta do escudo.
- **Personalidade visual:** (X) Moderna (X) Tecnológica (X) Outro: **esportiva e energética** — escuro, contraste alto, verde neon como cor de ação.
- **Logo oficial:** `docs/logo/logo.png`.
- **Variações da logo:** `docs/logo/icon.png` (versão ícone, para tamanhos pequenos).
- **Regras de utilização:**
  - Usar sempre sobre fundo escuro (`#070B08` ou mais escuro). A logo tem brilho verde nas bordas que só funciona no escuro.
  - Abaixo de 64 px de altura, usar `icon.png` em vez de `logo.png`.
  - Área de respiro mínima em volta da logo: 1/8 da sua altura.
- **Elementos visuais que devem ser preservados:** escudo, coroa, bola, estrela, combinação verde neon + preto + branco + amarelo/laranja. A estrela da logo é a mesma usada no app para marcar **craque**.
- **Elementos que devem ser evitados:** distorcer, recortar, recolorir ou aplicar sombra/contorno extra na logo; logo sobre fundo branco ou colorido; emojis decorativos na interface.

---

## 3. PALETA DE CORES

Cores extraídas da logo e do `modelo.pdf`. No código, usar sempre os **tokens** (nomes), nunca o hex solto.

| Aplicação        | Nome da cor (token)           | Código HEX |
|------------------|-------------------------------|------------|
| Cor principal    | Verde neon (`brandGreen`)     | `#1ED31E`  |
| Cor secundária   | Verde-limão (`brandLime`)     | `#9EF01A`  |
| Cor de destaque  | Amarelo coroa (`brandYellow`) | `#FFD60A`  |
| Cor de fundo     | Preto da marca (`bg`)         | `#070B08`  |
| Fundo de seções  | Superfície (`surface`)        | `#111A13`  |
| Texto principal  | Branco (`textPrimary`)        | `#F5F6F7`  |
| Texto secundário | Cinza esverdeado (`textSecondary`) | `#9AA59D` |
| Bordas           | Borda (`border`)              | `#24352A`  |
| Sucesso          | Verde sucesso (`success`)     | `#23845B`  |
| Alerta           | Laranja coroa (`brandOrange`) | `#FFA302`  |
| Erro             | Vermelho (`danger`)           | `#D94B4B`  |
| Informação       | Azul (`info`)                 | `#3478C7`  |

### 3.1 Cores complementares

| Token             | HEX       | Origem / uso                                                |
|-------------------|-----------|-------------------------------------------------------------|
| `brandGreenDark`  | `#0A7A16` | Sombra verde do escudo — botão pressionado, faixas           |
| `brandOrangeDark` | `#E05A00` | Lado sombreado da coroa — pressionado dos itens laranja      |
| `brandSilver`     | `#D7D9DB` | Letreiro "SORTEIA" — subtítulos sobre fundo escuro           |
| `surfaceRaised`   | `#1A261C` | Card selecionado, campos de texto                            |
| `textDisabled`    | `#5A665D` | Jogador que faltou, itens desativados                        |
| `warning`         | `#C9930F` | Cartão amarelo em texto sobre fundo claro (PDF/planilha)     |
| `cardYellow`      | `#FFD60A` | Ícone de cartão amarelo                                      |
| `cardRed`         | `#E5383B` | Ícone de cartão vermelho                                     |

Cores claras do PDF e da planilha (vindas do modelo): texto `#202A33`, texto auxiliar `#687580`, fundo de cabeçalho de tabela `#F5F7F9`, zebra `#F7F8FA`, bordas `#DCE3E8`, traço vazio `#B0B8BF`.

### 3.2 Cores dos times (camisas)

O usuário escolhe uma cor por time. Ela aparece no card do time no app, na faixa do time no PDF e na célula "Time" da planilha.

| Cor      | Fundo     | Texto                            |
|----------|-----------|----------------------------------|
| Vermelho | `#D94B4B` | `#FFFFFF`                        |
| Amarelo  | `#E8B52F` | `#FFFFFF`                        |
| Azul     | `#3478C7` | `#FFFFFF`                        |
| Verde    | `#2E9E4F` | `#FFFFFF`                        |
| Laranja  | `#F08A00` | `#FFFFFF`                        |
| Roxo     | `#7B4FC9` | `#FFFFFF`                        |
| Preto    | `#202A33` | `#FFFFFF`                        |
| Branco   | `#F2F4F6` | `#202A33` (borda `#DCE3E8`)      |
| Colete   | `#FF6B1A` | `#FFFFFF`                        |

Vermelho, amarelo e azul são exatamente as cores do `modelo.pdf`.

**Regras adicionais:**
- **Contraste mínimo:** 4,5:1 para texto normal e 3:1 para texto grande e ícones (WCAG AA).
- **Utilização de gradientes:** só no brilho verde atrás da logo no splash (radial `#1ED31E` com 20% de opacidade → transparente). Nada de gradiente em botões, cards ou tabelas.
- **Modo escuro:** (X) Sim — é o **padrão** do app. Tema claro opcional, usando as cores claras do PDF.
- **Outras regras:** verde = ação/positivo; amarelo/laranja = destaque (craque, vencedor, tempo acabando); vermelho = falta, não pago, cartão vermelho.

---

## 4. TIPOGRAFIA

- **Fonte principal:** Inter.
- **Fonte secundária:** — (só Inter e Saira Condensed).
- **Fonte para títulos:** Saira Condensed (lembra o letreiro da logo).
- **Peso dos títulos:** ExtraBold (800); itálico opcional em destaques (cronômetro, placar).
- **Peso dos textos:** Regular (400) e SemiBold (600); Bold (700) para nomes de jogadores e rótulos.
- **Tamanho dos títulos:** Display 40 · Título 24 · Subtítulo 18. Cronômetro em tela cheia: 96.
- **Tamanho dos textos:** 16.
- **Tamanho dos textos auxiliares:** Rótulo 13 · Legenda 12.
- **Altura das linhas:** 1,2 em títulos; 1,4 em textos.
- **Fontes locais ou externas:** **locais**, em `assets/fonts/` (o app funciona offline). As mesmas fontes são embutidas no PDF.
- **Regras adicionais:** números (gols, cartões, tempo, placar) com algarismos tabulares para não "pular" ao mudar. Rótulos de tabela e chips em MAIÚSCULAS.

---

## 5. ESTILO DOS COMPONENTES

**Botões**
- **Estilo:** primário cheio (`brandGreen`, texto `#04140A` bold); secundário com contorno 1,5 px `brandGreen` e texto `brandGreen`; texto (sem fundo) para ações menores.
- **Bordas:** arredondamento 12.
- **Altura:** 52 (padrão), 64 (ações da quadra: Iniciar/Pausar, +1 gol).
- **Cores:** primário `brandGreen`; perigo `danger`; destaque `brandYellow` (sortear de novo com craques).
- **Efeitos ao passar o mouse:** app de toque — usar estado **pressionado**: fundo `brandGreenDark` e escala 0,98.
- **Estado de carregamento:** spinner 20 px na cor do texto, botão desativado, mesmo tamanho.
- **Estado desabilitado:** fundo `surfaceRaised`, texto `textDisabled`.

**Cartões**
- **Estilo:** fundo `surface`, borda 1 px `border`. Card de time com faixa no topo na cor do time.
- **Arredondamento:** 16.
- **Sombras:** nenhuma no tema escuro (separação por cor e borda).
- **Espaçamento interno:** 16.
- **Comportamento responsivo:** 1 coluna no celular, 2 no tablet em pé, 3 no tablet deitado.

**Campos e formulários**
- **Estilo dos campos:** fundo `surfaceRaised`, texto `textPrimary`, placeholder `textSecondary`.
- **Altura:** 52 (campo da lista colada: área grande, mínimo 200).
- **Bordas:** arredondamento 12, borda 1 px `border`.
- **Foco:** borda 2 px `brandGreen`.
- **Mensagens de erro:** texto 12 `danger` abaixo do campo, borda `danger`.
- **Mensagens de sucesso:** texto 12 `success` abaixo do campo.

**Ícones**
- **Biblioteca:** Material Symbols Rounded.
- **Estilo:** preenchido para estados ativos, contorno para inativos.
- **Tamanho padrão:** 24 (20 em chips, 32 no painel rápido).
- **Regras de utilização:** ícone sempre acompanhado de texto ou rótulo de acessibilidade. Emoji só onde explica algo (gol, cartões, estrela do craque).

**Outros componentes**
- **Modais:** bottom sheet `surface`, cantos superiores 24, alça no topo. Usado no painel rápido do jogador e nas confirmações.
- **Tabelas:** só no PDF e na planilha (ver 7.8 e 7.9). No app, listas em vez de tabelas.
- **Alertas:** snackbar `surfaceRaised` com faixa esquerda na cor do estado, com ação **Desfazer** para gol, cartão, pagamento e falta.
- **Dropdowns:** seletor em bottom sheet (ex.: cor do time como grade de bolinhas coloridas).
- **Paginação:** não usar; listas rolam.
- **Abas:** abas superiores dentro da pelada: **Times · Jogo · Jogadores · Resumo**. Indicador `brandGreen`.
- **Tooltips:** evitar (toque não tem hover); usar rótulos visíveis.
- **Skeleton Loading:** blocos `surfaceRaised` pulsando, só ao abrir o histórico.

---

## 6. ESTRUTURA DE NAVEGAÇÃO

**Desktop**
- Não se aplica (app Android/iOS).

**Tablet**
- **Tipo de navegação:** mesma do celular; em paisagem, lista de jogadores à esquerda e times/cronômetro à direita.
- **Organização dos menus:** abas da pelada no topo.

**Celular**
- **Tipo de menu:** pilha de telas (go_router) + abas dentro da pelada.
- **Menu compacto:** barra superior com logo pequena (`icon.png`) e nome da pelada; menu de três pontos com Exportar PDF, Exportar planilha, Finalizar.
- **Atalhos principais:** botão flutuante do cronômetro visível em todas as abas da pelada (mostra o tempo restante).
- **Comportamento de abertura e fechamento:** bottom sheets fecham arrastando para baixo ou tocando fora; voltar do Android fecha o sheet antes de sair da tela.

Fluxo: **Início → Revisar lista → Configurar sorteio → Pelada (Times · Jogo · Jogadores · Resumo) → Finalizar → Exportar**.

---

## 7. ESTRUTURA DAS PÁGINAS

**Página: Splash**
- **Objetivo:** abrir o app com a marca.
- **Imagens e ilustrações:** `logo.png` centralizada sobre `bg`, brilho verde radial atrás.
- **Regras específicas:** gerado com `flutter_native_splash`; no máximo 1 s.

**Página: Início (colar lista)**
- **Objetivo:** receber a lista do WhatsApp.
- **Título principal:** "Cola a lista da pelada".
- **Seções:** logo pequena no topo; campo grande de texto; botão primário **Colar lista**; abaixo, **Peladas anteriores**; rodapé "Desenvolvido por Joel M. Miranda" (seção 15).
- **Botões e ações:** Colar (área de transferência), Continuar, abrir pelada anterior.
- **Estados vazios:** sem peladas anteriores → texto "Nenhuma pelada ainda".
- **Estados de erro:** nenhum nome encontrado → "Não achei nomes numerados nessa lista".

**Página: Revisar lista**
- **Objetivo:** conferir os nomes que o app entendeu.
- **Componentes:** lista editável de nomes, aviso de duplicados (`brandOrange`), botão **Adicionar jogador**.
- **Informações que devem aparecer:** total de jogadores encontrados.

**Página: Configurar sorteio**
- **Objetivo:** definir times e sortear.
- **Componentes:** seletores de quantidade de times e jogadores por time (botões − / +), resumo do cálculo ("17 jogadores · 3 times de 5 · sobram 2"), escolha **Rodízio** ou **Time incompleto**.
- **Botões e ações:** **Sortear** (primário).

**Página: Pelada — aba Times**
- **Componentes:** um card por time com faixa na cor do time, nome em Saira Condensed, "9 JOGADORES" à direita; card de sobras com borda tracejada `brandOrange`.
- **Botões e ações:** escolher cor do time; **Sortear de novo** (respeita os craques).

**Página: Pelada — aba Jogo**
- **Componentes:** cronômetro (Saira Condensed 96, `brandLime` rodando, `textPrimary` pausado), anel de progresso `brandGreen` → `brandOrange` no último minuto → `danger` piscando no fim; placar Time A × Time B.
- **Botões e ações:** Iniciar/Pausar (primário, 64), Reiniciar (secundário), definir tempo.
- **Comportamentos e interações:** apito + vibração no fim, mesmo com tela bloqueada; tela fica ligada enquanto roda.

**Página: Pelada — aba Jogadores**
- **Objetivo:** marcar tudo sem abrir outra tela.
- **Linha do jogador:**

  ```
  ⭐ Joel Marcel Miranda      ⚽ 2   🟨 1   🟥 0   PIX   PRESENTE
  ```

  - Estrela `brandYellow` só se for craque; nome `textPrimary` Inter Bold.
  - Gols em `brandLime`; ícones de cartão em `cardYellow` / `cardRed`.
  - Chip de pagamento: **PIX** (`success`), **DINHEIRO** (`info`), **NÃO PAGO** (`danger`).
  - Presença: **PRESENTE** (`success`), **FALTOU** (`danger`, linha em `textDisabled` e nome riscado); sem marcação não mostra nada.
- **Comportamentos e interações:** toque no nome abre o painel rápido com botões de 64: +1 / −1 gol, amarelo, vermelho, PIX, Dinheiro, Faltou, Craque. Toque no ícone de gol soma 1. Modo **Marcar faltas** transforma a lista em seleção.

**Página: Pelada — aba Resumo / Finalizar**
- **Componentes:** destaques (time vencedor, artilheiro, mais cartões, pagamentos, faltas) e a lista de **sugestão de falta** para confirmar.
- **Botões e ações:** **Finalizar**, **Exportar PDF**, **Exportar planilha**, **Compartilhar**.

### 7.8 Relatório PDF (ficha de controle da pelada)

Segue o `modelo.pdf`, com a **logo** e as **cores da marca** incorporadas.

**Página:** A4 paisagem (842 × 595 pt), margem lateral 36 pt, fundo branco (para imprimir e ler bem no WhatsApp). Fontes: Saira Condensed (títulos) e Inter (tabela).

**Estrutura (de cima para baixo):**

```
┌──────────────────────────────────────────────────────────────────────────────┐
│ faixa fina preta com blocos nas cores dos times (modelo: vermelho|amarelo|azul)│
├──────────────────────────────────────────────────────────────────────────────┤
│ [LOGO]  NOME DA PELADA                                 │  DATA DA PARTIDA      │
│         FICHA DE CONTROLE DA PELADA • 3 TIMES / 9 JOG. │  30/10/2026           │
│ ═══════ linha verde brandGreen ═══════════════════════ │  SEXTA-FEIRA          │
├──────────────────────────────────────────────────────────────────────────────┤
│ ┌ TIME 1 ─── 9 JOG. ┐  ┌ TIME 2 ─── 9 JOG. ┐  ┌ TIME 3 ─── 9 JOG. ┐         │
│ │ JOGADOR GOL CA CV │  │ ...               │  │ ...               │         │
│ │ PAGTO.  PRESENÇA  │  │                   │  │                   │         │
│ └───────────────────┘  └───────────────────┘  └───────────────────┘         │
├──────────────────────────────────────────────────────────────────────────────┤
│ DESTAQUES: time vencedor · artilheiro · mais cartões · pagamentos · faltas   │
├──────────────────────────────────────────────────────────────────────────────┤
│ legenda: CA = cartão amarelo   CV = cartão vermelho                          │
├──────────────────────────────────────────────────────────────────────────────┤
│ DESENVOLVIDO POR JOEL M. MIRANDA   [ícone] SORTEIATIME • CONTROLE DA PELADA  │
└──────────────────────────────────────────────────────────────────────────────┘
```

**Faixa superior:** altura 16 pt, largura total, cor `#070B08` (no lugar do `#202A33` do modelo). No canto direito, um bloco de ~56 pt por time, na cor do time.

**Cabeçalho:**

| Elemento                 | Especificação                                                              |
|--------------------------|----------------------------------------------------------------------------|
| Bloco principal          | Fundo `#070B08`, altura ~78 pt                                            |
| Logo                     | `logo.png` à esquerda, 64 pt de altura, centralizada verticalmente        |
| Nome da pelada           | Ex.: "ASSOCIAÇÃO BOLERAGEM" — Saira Condensed ExtraBold 24 pt, `#F5F6F7`   |
| Subtítulo                | "FICHA DE CONTROLE DA PELADA • {N} TIMES / {M} JOGADORES" — Inter 10 pt, `#D7D9DB` |
| Linha de destaque        | 3 pt `#1ED31E` embaixo do bloco principal                                  |
| Bloco da data            | À direita, fundo `#111A13`, borda esquerda 3 pt `#9EF01A`                  |
| Rótulo "DATA DA PARTIDA" | Inter Bold 7 pt, `#9AA59D`                                                 |
| Data                     | "30/10/2026" — Saira Condensed ExtraBold 20 pt, `#9EF01A`                  |
| Dia da semana            | "SEXTA-FEIRA" — Inter Bold 7 pt, `#D7D9DB`                                 |

**Tabelas dos times:**
- Até **3 times por linha**, 12 pt entre eles; com mais times, quebra para nova linha ou página.
- **Faixa do time:** fundo na cor do time (3.2), altura 24 pt; "TIME 1" (ou "TIME AMARELO") em Saira Condensed Bold 12 pt na cor de texto do time; "9 JOGADORES" em Inter Bold 7 pt à direita.
- **Cabeçalho das colunas:** fundo `#F5F7F9`, Inter Bold 7 pt `#687580`; "CA" em `#C9930F` e "CV" em `#D94B4B`; linha de 1 pt na cor do time embaixo.
- **Linhas:** altura 21 pt, Inter 8 pt, divisória 0,5 pt `#DCE3E8`, zebra opcional `#F7F8FA`.

| Coluna   | Largura | Alinhamento | Conteúdo / cor                                                         |
|----------|---------|-------------|------------------------------------------------------------------------|
| JOGADOR  | ~32%    | esquerda    | Nome, Inter Bold `#202A33`; craque com estrela `#FFD60A` antes do nome |
| GOL      | ~9%     | centro      | Número, Bold `#202A33`                                                 |
| CA       | ~8%     | centro      | Número, Bold `#C9930F`                                                 |
| CV       | ~8%     | centro      | Número, Bold `#D94B4B`                                                 |
| PAGTO.   | ~20%    | esquerda    | **PIX** `#23845B` · **DINHEIRO** `#3478C7` · **✕ NÃO PAGO** `#D94B4B`  |
| PRESENÇA | ~23%    | esquerda    | **✓ PRESENTE** `#23845B` · **✕ FALTOU** `#D94B4B`                      |

- Jogador que **faltou:** GOL, CA, CV e PAGTO. como "—" em `#B0B8BF`; presença **✕ FALTOU**.
- Jogadores do **rodízio:** tabela própria "RODÍZIO" com faixa `#FFA302`.

**Destaques do dia** (novo, não existe no modelo): faixa abaixo das tabelas, fundo `#070B08`, cantos 6 pt, 5 blocos iguais. Rótulos Inter Bold 7 pt `#9AA59D`; valores Saira Condensed Bold 14 pt.

| Bloco         | Conteúdo                                              | Cor do valor |
|---------------|-------------------------------------------------------|--------------|
| TIME VENCEDOR | Nome do time + vitórias/gols, com bolinha da cor do time | `#9EF01A` |
| ARTILHEIRO    | Nome + gols                                           | `#FFD60A`    |
| MAIS CARTÕES  | Nome + CA/CV                                          | `#FFA302`    |
| PAGAMENTOS    | "18 pagos · 6 PIX / 12 dinheiro · 4 pendentes"        | `#F5F6F7`    |
| FALTAS        | Quantidade + nomes                                    | `#FF8A8A`    |

**Legenda:** caixa fundo `#F5F7F9`, borda `#DCE3E8`, Inter 7 pt `#687580`: "**CA** = cartão amarelo **CV** = cartão vermelho". O texto "EXEMPLO DE PREENCHIMENTO" do modelo **não** vai no relatório real.

**Rodapé:** ver seção 15.

**Campos preenchidos pelo app:**

| Campo no PDF          | Origem no app                                          |
|-----------------------|--------------------------------------------------------|
| Nome da pelada        | `Pelada.nome`                                          |
| N times / M jogadores | Configuração do sorteio                                |
| Data e dia da semana  | `Pelada.data` (`dd/MM/aaaa`, dia em maiúsculas)        |
| Cor e nome do time    | `Time.cor`, `Time.nome`                                |
| Linha do jogador      | `Jogador`, `Gol`, `Cartao`, `Pagamento`, presença      |
| Destaques             | Calculados ao finalizar a pelada                       |

### 7.9 Planilha (XLSX)

Mesma identidade do PDF.

**Aba por pelada** (nome da aba: `dd-MM-aaaa`):

| Linhas | Conteúdo                                                                       |
|--------|--------------------------------------------------------------------------------|
| 1–4    | Cabeçalho mesclado, fundo `#070B08`: `logo.png` na coluna A, nome da pelada em branco bold 16, subtítulo `#D7D9DB`, data `#9EF01A` à direita |
| 5      | Linha fina `#1ED31E` (altura 4)                                               |
| 7      | Cabeçalho das colunas: fundo `#F5F7F9`, texto bold `#687580`, filtro ativado  |
| 8+     | Uma linha por jogador, agrupados por time, com linha de total por time        |

| Coluna   | Largura | Formato                                                             |
|----------|---------|---------------------------------------------------------------------|
| Data     | 12      | `dd/mm/aaaa`                                                        |
| Jogador  | 24      | Texto bold; craque com "★ " antes                                   |
| Time     | 14      | Célula na **cor do time**, texto na cor da tabela 3.2               |
| Presença | 12      | "Presente" `#23845B` / "Faltou" `#D94B4B`                           |
| Gols     | 8       | Número, centro                                                      |
| CA       | 6       | Número, centro, `#C9930F`                                           |
| CV       | 6       | Número, centro, `#D94B4B`                                           |
| Pago     | 8       | "Sim" / "Não" (Não em `#D94B4B`)                                    |
| Forma    | 12      | "PIX" `#23845B` / "Dinheiro" `#3478C7` / "—"                        |

Bordas finas `#DCE3E8`, cabeçalho congelado.

**Aba "Resumo"** (várias peladas): Jogador · Peladas · Presenças · Faltas · Gols · CA · CV · Pagos · Pendentes. Mesmo cabeçalho com logo; maior artilheiro com fundo `#FFD60A`, mais faltas com fundo `#FFE3E3`.

**CSV:** só os dados, mesmas colunas, sem cores e sem logo.

---

## 8. LAYOUT E ORGANIZAÇÃO

- **Largura máxima do conteúdo:** 600 dp em listas e formulários (centralizado em tablets).
- **Sistema de grid:** 4 colunas no celular, 8 no tablet, gutter 16.
- **Espaçamento padrão:** múltiplos de 4 (4, 8, 12, 16, 24, 32).
- **Margens:** 16 nas laterais do celular, 24 no tablet.
- **Alinhamento:** textos à esquerda; números (gols, cartões) centralizados.
- **Largura do menu lateral:** não há menu lateral.
- **Altura do cabeçalho:** 56 (barra superior) + 48 (abas).
- **Altura do rodapé:** 32, só na tela inicial (crédito, ver seção 15). Nas demais telas, botões principais ficam numa barra inferior de 80 quando necessário.
- **Organização das seções:** do mais usado na quadra (topo) ao menos usado (fim).
- **Padrão de containers:** cards `surface` com padding 16 e espaço 12 entre eles.
- **Regras de posicionamento:** ações principais ao alcance do polegar (metade inferior da tela).

---

## 9. RESPONSIVIDADE

**Celular**
- **Largura de referência:** 360–430 dp.
- **Organização dos componentes:** uma coluna.
- **Quantidade de colunas:** 1 (cards de time empilhados).
- **Comportamento dos botões:** largura total nas ações principais.
- **Navegação:** pilha + abas.

**Tablet**
- **Largura de referência:** 600–1024 dp.
- **Organização dos componentes:** em paisagem, jogadores à esquerda e times/cronômetro à direita.
- **Quantidade de colunas:** 2 (em pé) a 3 (deitado) cards de time.

**Desktop**
- Não se aplica.

Regras gerais: evitar rolagem horizontal; preservar proporção da logo; áreas de toque de no mínimo 48×48; testar em telas pequenas (360 dp) e com fonte do sistema aumentada.

---

## 10. ACESSIBILIDADE

- **HTML semântico:** equivalente no Flutter — usar `Semantics` e widgets nativos (botões de verdade, não `GestureDetector` solto).
- **Navegação por teclado:** suportar foco por teclado/controle em tablets (ordem lógica de foco).
- **Indicador de foco:** contorno 2 px `brandGreen`.
- **Textos alternativos:** logo com rótulo "SorteiaTime"; ícones de gol/cartão com rótulo ("2 gols", "1 cartão amarelo").
- **Contraste:** AA (4,5:1 texto, 3:1 ícones). Nunca usar só cor para informar estado — sempre com texto (PRESENTE, FALTOU, NÃO PAGO).
- **Rótulos dos formulários:** todo campo com rótulo visível.
- **Mensagens acessíveis:** snackbars anunciadas ao leitor de tela.
- **Compatibilidade com leitores de tela:** TalkBack e VoiceOver.
- **Outras exigências:** respeitar o tamanho de fonte do sistema até 130% sem quebrar o layout; vibração sempre acompanhada de feedback visual.

---

## 11. ANIMAÇÕES E INTERAÇÕES

- **Estilo das animações:** rápidas e objetivas.
- **Transições:** deslizar entre telas (padrão da plataforma); fade nas abas.
- **Duração:** 150–250 ms; nunca mais de 300 ms.
- **Efeitos de hover:** não se aplica; usar estado pressionado (escala 0,98).
- **Feedback visual:** contador de gol "pulsa" ao somar; chip muda de cor na hora.
- **Loading:** spinner `brandGreen`.
- **Skeleton:** só no histórico.
- **Microinterações:** vibração curta ao marcar gol, cartão, pagamento ou falta; animação de embaralhar no sorteio (até 600 ms).
- **Restrições de animação:** respeitar "reduzir movimento" do sistema; nada de animação em loop, exceto o cronômetro piscando ao acabar.

---

## 12. IMAGENS E RECURSOS VISUAIS

- **Estilo das imagens:** só a logo e o ícone oficiais. O app não usa fotos.
- **Estilo das ilustrações:** estados vazios com ícone grande `textDisabled` + texto (sem ilustrações extras).
- **Formato preferencial:** PNG com transparência para logo/ícone; SVG/ícones de fonte para o resto.
- **Proporções:** manter a proporção original da logo (≈1:1).
- **Tratamento de imagens:** nenhum (não recolorir, não aplicar filtro).
- **Utilização de vídeos:** não.
- **Origem dos recursos:** `docs/logo/`, copiados para `assets/branding/`.
- **Regras de otimização:** gerar versões redimensionadas da logo (512, 256, 128 px) para o app e para o PDF.
- **Elementos que não devem ser utilizados:** fotos de banco de imagens, emojis decorativos, logos de times reais.

---

## 13. PRIVACIDADE E EXIBIÇÃO DE DADOS

- **Informações públicas:** nenhuma — o app não publica nada.
- **Informações privadas:** nomes dos jogadores, pagamentos e faltas. Ficam só no celular.
- **Dados que exigem autorização:** compartilhar PDF/planilha só por ação do usuário (botão Compartilhar).
- **Regras de exibição:** mostrar só o nome como veio na lista; não pedir telefone nem outros dados.
- **Dados fictícios para demonstração:** usar nomes genéricos como os do `modelo.pdf` (Joel, Miguel, Arthur...).
- **Restrições específicas:** sem backend, sem login, sem coleta de dados na primeira versão.

---

## 14. TOM DE VOZ E TEXTOS

- **Personalidade da comunicação:** parceiro de pelada — direto, leve, sem enrolação.
- **Linguagem:** português do Brasil, informal.
- **Formalidade:** baixa, mas sem gíria pesada.
- **Termos preferenciais:** pelada, time, craque, rodízio, faltou, pagou, artilheiro, apito.
- **Termos que devem ser evitados:** "usuário", "registro", "cadastro", termos técnicos.
- **Exemplos de títulos:** "Cola a lista da pelada" · "Bora sortear?" · "Times prontos" · "Resumo da pelada".
- **Exemplos de mensagens:** "17 jogadores · sobram 2 para o rodízio" · "Gol do Joel! Desfazer" · "Tempo acabou!"
- **Padrão de notificações:** curtas, com o que aconteceu ("Tempo acabou — 7:00"), sem emoji.

---

## 15. RODAPÉ

**No aplicativo**

- Tela inicial e tela "Sobre": texto **"Desenvolvido por Joel M. Miranda"** centralizado no rodapé, Inter 12 `textSecondary` (`#9AA59D`), altura 32, respeitando a área segura inferior do celular.
- Nas telas da pelada não há rodapé (o espaço fica para as ações da quadra).

**No PDF e na planilha**

- **Logo:** `icon.png` com 12 pt à direita.
- **Informações institucionais:** à direita "SORTEIATIME • CONTROLE DA PELADA".
- **Links:** nenhum.
- **Contatos:** nenhum.
- **Redes sociais:** nenhuma.
- **Políticas:** nenhuma.
- **Créditos:** à esquerda "DESENVOLVIDO POR JOEL M. MIRANDA".
- **Elementos adicionais:** linha 0,5 pt `#DCE3E8` acima; Inter Bold 7 pt `#687580`; número da página se houver mais de uma.

---

## 16. REFERÊNCIAS VISUAIS

- **Sites de referência:** —
- **Interfaces de inspiração:** placares e apps esportivos com tema escuro e cor de destaque neon.
- **Prints ou imagens:** `docs/logo/logo.png`, `docs/logo/icon.png`, `docs/logo/modelo.pdf`.
- **Componentes que devem servir de referência:** as tabelas por time do `modelo.pdf`.
- **Elementos que devem ser reproduzidos:** do modelo — faixa de cores dos times, cabeçalho escuro com bloco de data, tabelas lado a lado com faixa colorida, colunas JOGADOR/GOL/CA/CV/PAGTO./PRESENÇA, legenda e rodapé. Da logo — paleta e estilo do letreiro.
- **Elementos que não devem ser reproduzidos:** o texto "EXEMPLO DE PREENCHIMENTO"; o cinza-azulado `#202A33` no cabeçalho (substituído pelo preto da marca).

---

## 17. REGRAS DE IMPLEMENTAÇÃO

- Preservar a identidade visual definida neste documento.
- Cores e fontes num único lugar, `lib/app/theme/`:

  ```
  lib/app/theme/
  ├── app_colors.dart      # tokens da seção 3
  ├── team_colors.dart     # cores das camisas (fundo + texto)
  ├── app_typography.dart  # Saira Condensed + Inter, escala da seção 4
  └── app_theme.dart       # ThemeData escuro (e claro opcional)
  ```

- O gerador de PDF e o de planilha (`features/report/`) usam esses mesmos tokens. Nenhuma tela ou relatório define cor ou fonte por conta própria.
- Reutilizar componentes (linha do jogador, card de time, chip de status) em todas as telas.
- Não criar estilos diferentes para componentes que têm a mesma função.
- Não modificar a logo oficial.
- Não inventar cores, fontes ou elementos fora deste padrão.
- Ícone do app com `flutter_launcher_icons` (adaptive icon Android com fundo `#070B08`; iOS sem transparência, fundo `#070B08`). Splash com `flutter_native_splash`.
- Preservar as funcionalidades existentes; evitar dependências desnecessárias; respeitar a arquitetura do [PROJETO.md](PROJETO.md).

---

## 18. CRITÉRIOS DE APROVAÇÃO

- [ ] Identidade visual aplicada corretamente (tema escuro, verde neon, preto da marca).
- [ ] Logo preservada (sem distorção, sempre sobre fundo escuro).
- [ ] Paleta de cores respeitada (só tokens da seção 3).
- [ ] Tipografia consistente (Saira Condensed + Inter, locais).
- [ ] Componentes padronizados.
- [ ] Navegação funcional.
- [ ] Layout responsivo (celular e tablet).
- [ ] Acessibilidade verificada (contraste, rótulos, leitor de tela).
- [ ] Interações funcionando (gol, cartão, pagamento, falta, cronômetro).
- [ ] PDF fiel ao `modelo.pdf` com logo e cores da marca.
- [ ] Planilha com cabeçalho, cores e colunas da seção 7.9.
- [ ] Imagens otimizadas.
- [ ] Consistência visual entre telas, PDF e planilha.

---

## 19. INSTRUÇÃO FINAL PARA O AGENTE DE IA

Este documento é a especificação visual oficial do SorteiaTime.

Antes de implementar qualquer interface:

1. Analise integralmente este guia e o [PROJETO.md](PROJETO.md).
2. Examine a arquitetura e os arquivos existentes.
3. Identifique os componentes que podem ser reutilizados.
4. Implemente seguindo as definições deste documento.
5. Mantenha consistência visual em todas as telas, no PDF e na planilha.
6. Não invente elementos visuais que contrariem as especificações.
7. Teste em celular e tablet.
8. Confira todos os critérios de aprovação.

Em caso de informação não preenchida, use uma solução coerente com a identidade visual existente, sem inventar características institucionais.
