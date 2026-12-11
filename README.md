# SorteiaTime

Aplicativo para organizar a pelada: **cole a lista do WhatsApp, sorteie os times e controle o jogo** — cronômetro, gols, cartões, pagamentos e relatório final em PDF.

> Em desenvolvimento. Veja o documento completo do projeto em [docs/PROJETO.md](docs/PROJETO.md).

## Como funciona

1. **Cole a lista** do grupo de WhatsApp — o app entende a numeração, ignora vagas vazias e títulos e devolve só os nomes.
2. **Configure o sorteio:** quantidade de times e jogadores por time. Se sobrar gente, escolha entre **rodízio** ou **time incompleto**.
3. **Marque os craques ⭐** e sorteie de novo — eles ficam em times diferentes (adeus, panela).
4. **Escolha a cor de cada time** (Amarelo, Azul, Vermelho…).
5. **Cronômetro** com tempo configurável, apito/vibração no fim, pausar e reiniciar.
6. **Tudo direto na lista de jogadores:** gols, cartões (amarelo/vermelho), pagamento (Pix ou Dinheiro) e presença.
7. **Faltas:** marque só quem faltou. Quem fez gol, levou cartão ou pagou vira presente sozinho; no fim, quem não fez nada e não pagou é sugerido como falta para você confirmar.
8. **Finalize e exporte o relatório em PDF:** quem jogou, quem faltou, gols, cartões, quem pagou e destaques (artilheiro, time que mais venceu, mais cartões) — pronto para mandar no WhatsApp.
9. **Exporte a planilha (XLSX/CSV)** com presença, faltas, gols, cartões e pagamentos de cada jogador, inclusive o histórico de várias peladas.

## Stack

- **Flutter + Dart** (Android e iOS com o mesmo código)
- Riverpod · Drift (SQLite, 100% offline) · `pdf`/`printing` · `excel` (planilha) · `share_plus` · notificações locais
- Distribuição inicial via **APK** para Android

## Estrutura

```
lib/        código do app (organizado por funcionalidade)
test/       testes do parser e do sorteio
docs/       documentação do projeto e modelo do PDF
```

## Rodando localmente

> Disponível quando o projeto Flutter for criado (fase 1 do roadmap).

```bash
flutter pub get
flutter run
flutter build apk --release
```

## Roadmap

Veja a seção **Roadmap** em [docs/PROJETO.md](docs/PROJETO.md#9-roadmap).
