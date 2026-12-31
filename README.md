# FODA-SE CARD GAME

Jogo de cartas em Godot 4.8, inspirado em Fodinha. As plataformas principais são Android e iOS, sempre em paisagem. PC é secundário. Esta entrega é a **Etapa 1**: o aplicativo abre no menu da casa do Anão Polaco, navega pelas telas e grava configurações e perfil neste aparelho. Ainda não há partida de cartas, salas online nem bots.

## Abrir

É preciso o Godot **4.8.stable**.

```bash
godot --path .
```

O projeto usa o renderer Compatibility, orientação horizontal e layout pensado para toque: botões altos, âncoras e leitura em 16:9 (1920×1080) e em recorte largo de celular (2340×1080). O mouse do desktop só emula o toque.

## Testar a Etapa 1

```bash
godot --headless --path . --quit
godot --headless --path . --script res://tests/etapa1_boot.gd
godot --headless --path . --script res://tests/etapa1_persist.gd
godot --headless --path . --script res://tests/etapa1_mobile.gd
```

O primeiro comando só sobe o projeto. O segundo percorre o boot, os nove botões, Voltar, Regras, Configurações e Perfil, e grava valores de teste em `user://`. O terceiro processo relê esses valores e confirma que sobreviveram ao reinício. O quarto confere alvos de toque e se o menu cabe em 1920×1080 e 2340×1080.

Captura visual, com display disponível:

```bash
godot --path . --script res://tests/etapa1_capture.gd
```

As imagens saem em `/tmp/fodase-etapa1/`.

## O que o menu faz agora

- **Regras** mostra o preset Casa do Polaco.
- **Configurações** grava volumes, falas, emotes e qualidade em `user://settings.cfg`.
- **Perfil** grava nome e avatar em `user://profile.cfg`.
- **Jogar online**, **Criar sala**, **Entrar com código**, **Bots**, **Emotes** e **Estatísticas** abrem uma tela honesta dizendo em qual etapa o sistema entra. Não há salas, códigos nem partidas inventadas.
