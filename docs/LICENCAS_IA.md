# O que foi feito com IA — Ecos do Vale Verde

> **Aviso.** Este arquivo **não** é parecer jurídico e **não** afirma que algo está liberado.
> Ele lista o que, segundo o próprio projeto (commits, `assets/CREDITS.md`, docs), foi feito com
> ferramentas de IA. **Antes de publicar**, confira nos termos de uso **atuais** de cada ferramenta,
> e nas regras da loja onde vai vender:
> - **uso comercial** do que foi gerado (é permitido vender? há limite de receita ou plano pago?);
> - **propriedade e atribuição** (quem é dono da saída? precisa citar a ferramenta?);
> - **regras da plataforma de venda**: Steam, Google Play, itch.io e outras pedem declarar conteúdo
>   gerado por IA em algumas situações;
> - **direitos de terceiros**: a saída de IA pode lembrar obras existentes. Revise o que for
>   parecido demais com algo conhecido.
>
> Tudo marcado **A VERIFICAR** não tem documentação no projeto que confirme ferramenta, data
> ou termos.

## Lista

| O quê | Ferramenta (segundo o projeto) | Onde está | Situação |
|---|---|---|---|
| Texturas de chão, props e árvores de referência (`gpt_*.png`) | ChatGPT (geração de imagem), 04/11/2026 | `art_source/`, derivados em `assets/tilesets/` | A VERIFICAR: termos da OpenAI para uso comercial de imagens |
| Primeiras texturas (`tile_grama_*`, `solo*`, `props_*`, `prop_arvore01`) | "Ferramenta de IA" (não diz qual), 02/11/2026 | `art_source/` (não usadas desde 04/11) | A VERIFICAR: qual ferramenta |
| Chão atual com borda curva | "Arte pronta entregue pelo desenvolvedor" (09/11/2026) | `assets/tilesets/` | A VERIFICAR: se é IA, desenho próprio ou comprada |
| Arte "do Codex" (árvores, casa, Empório, interiores, moradores, culturas, ícones, animais, mina, rochas, menu principal) | Codex (o projeto chama assim; a ferramenta exata não está documentada) | `assets/` (ver `docs/ARTE_PENDENTE_CODEX.md`) | A VERIFICAR: ferramenta, termos e se houve edição manual |
| Código do roadmap A–F (slots, volume, moradores novos, feira, correio, colmeia, estufa, animais, pet, pesca, ano 2, cavalo, casas, postes, créditos) e as suítes de teste | Claude Code (Anthropic), 18/11/2026 | `scripts/`, `data/`, `scenes/`, `tools/` | A VERIFICAR: termos da Anthropic para uso comercial do código gerado |
| Textos do roadmap A–F (falas dos moradores novos, cartas, festas, lojas) | Claude Code (Anthropic) | `data/npcs/`, `data/letters/`, `data/festivals/`, `data/shops/` | A VERIFICAR: idem; revise o tom e os nomes |
| Placeholders do roadmap A–F | Desenhados por um script Godot escrito com o Claude Code (formas simples e recolor de arte existente) | `tools/generate_vale_placeholders.gd`, arquivos listados no `ARTE_PENDENTE_CODEX.md` | Recolor de arte de IA herda a situação da original; os de forma simples são procedurais |
| Código e documentação anteriores (pacotes A–V, passos 1–3) | Não documentado neste arquivo | `scripts/`, `docs/` | A VERIFICAR: se houve IA e qual |

## O que **não** é IA (segundo o projeto)

- Sons `.wav` e ambientes `.ogg` sintetizados por `tools/audio/` (código próprio, sem amostras externas).
- Placeholders antigos desenhados por código (`tools/generate_placeholders.gd` e afins).

## Sem origem documentada (não é necessariamente IA)

- Trilha sonora (`assets/audio/bgm/`): autor e licença **A VERIFICAR**.
- Efeitos `.ogg` (`assets/audio/sfx/`): provavelmente Kenney (CC0), **A VERIFICAR**.

## Antes de publicar

1. Abrir os termos de cada ferramenta acima, na versão em vigor na data de publicação, e anotar aqui a conclusão (com data e link).
2. Trocar cada **A VERIFICAR** por "confirmado em DD/MM/AAAA: ..." ou substituir o asset.
3. Conferir a política de IA da loja escolhida e preencher a declaração, se ela pedir.
