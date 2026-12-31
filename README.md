# FODA-SE CARD GAME

Foda-se é um jogo de cartas em Godot 4.8. As plataformas principais são Android e iOS, sempre em paisagem. PC é secundário. Esta entrega atualiza a regra padrão da Casa do Polaco: força 4, 5, 6, 7, Q, J, K, A, 2, 3, naipe, manilha pela vira, palpite de 0 a 3 vazas e vitória por sobrevivência. Ainda não há mesa visual nem salas online.

## Abrir

É preciso o Godot **4.8.stable**.

```bash
godot --path .
```

O projeto usa o renderer Compatibility, orientação horizontal e layout pensado para toque: botões altos, âncoras e leitura em 16:9 (1920×1080) e em recorte largo de celular (2340×1080). O mouse do desktop só emula o toque.

O visual da casa usa ThemeGen com a paleta amarelo sujo, madeira e vermelho de vida, a fonte Fredoka e um contorno 2D no Anão Polaco e nos avatares. Não há kit Kenney neste recorte.

## Créditos

- ThemeGen, Inspiaaa, licença MIT. Texto em `addons/theme_gen/LICENSE.md`.
- Fredoka, SIL Open Font License 1.1. Texto em `assets/ui/fonts/OFL.txt`.
- 2D outline shader, Julian Vos, licença MIT. Texto em `addons/outline_2d/LICENSE`.

Para gerar de novo o tema:

```bash
godot --headless --path . --script res://tools/generate_casa_theme.gd
```

## Testar

```bash
godot --headless --path . --quit
godot --headless --path . --script res://tests/etapa1_boot.gd
godot --headless --path . --script res://tests/etapa1_persist.gd
godot --headless --path . --script res://tests/etapa1_mobile.gd
godot --headless --path . --script res://tests/etapa2_cards.gd
godot --headless --path . --script res://tests/etapa3_rules.gd
```

O primeiro comando só sobe o projeto. O segundo percorre o boot, os nove botões, Voltar, Regras, Configurações e Perfil, e grava valores de teste em `user://`. O terceiro processo relê esses valores e confirma que sobreviveram ao reinício. O quarto confere alvos de toque e se o menu cabe em 1920×1080 e 2340×1080. O quinto testa baralho de 52 e 104, lotação, três cartas por jogador, identificadores únicos e mãos secretas. O sexto testa palpites, turnos, vazas, manilha, naipe, vidas, eliminação e o último sobrevivente.

Captura visual, com display disponível:

```bash
godot --path . --script res://tests/etapa1_capture.gd
```

As imagens saem em `/tmp/fodase-etapa1/`.

## O que o menu faz agora

- **Regras** mostra o preset Casa do Polaco do Foda-se.
- **Configurações** grava volumes, falas, emotes e qualidade em `user://settings.cfg`.
- **Perfil** grava nome e avatar em `user://profile.cfg`.
- **Jogar online**, **Criar sala**, **Entrar com código**, **Bots**, **Emotes** e **Estatísticas** abrem uma tela honesta dizendo em qual etapa o sistema entra. Não há salas, códigos nem partidas inventadas.
