# Changelog — roadmap A–F

Histórico detalhado das versões anteriores: [`docs/NOTAS_DE_VERSAO.md`](docs/NOTAS_DE_VERSAO.md).

## Fase A — Base técnica

### A1. Vários jogos salvos
- **3 slots** (`user://saves/slot_01.json` a `slot_03.json`, cada um com `.bak` próprio). O save único de antes já era o `slot_01.json`: abre como **Jogo 1** sem cópia.
- Menu principal: **Continuar** abre o último jogo usado; **Jogos salvos** mostra os 3 cartões (fazenda, jogador, data do jogo, moedas, tempo de jogo) com **Continuar**, **Novo jogo** e **Apagar** (os dois últimos confirmam com um segundo toque quando há jogo).
- Novo jogo pede o **nome da fazenda** e o **seu nome** (em branco = padrão).
- Save versão **27**: perfil `{farm_name, player_name, play_seconds}`; saves antigos recebem o padrão.
- Debug: sala de debug → "Jogo salvo" (Salvar agora, +1 h de jogo). Teste: `test_saves`.
