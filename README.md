# FODA-SE CARD GAME

Jogo de cartas em Godot 4.8, inspirado em Fodinha. Esta entrega é a **Etapa 1**: o aplicativo abre no menu da casa do Anão Polaco, navega pelas telas e grava configurações e perfil neste aparelho. Ainda não há partida de cartas, salas online nem bots.

## Abrir

É preciso o Godot **4.8.stable**.

```bash
godot --path .
```

O projeto usa o renderer Compatibility e orientação horizontal.

## Testar a Etapa 1

```bash
godot --headless --path . --quit
godot --headless --path . --script res://tests/etapa1_boot.gd
godot --headless --path . --script res://tests/etapa1_persist.gd
```

O primeiro comando só sobe o projeto. O segundo percorre o boot, os nove botões, Voltar, Regras, Configurações e Perfil, e grava valores de teste em `user://`. O terceiro processo relê esses valores e confirma que sobreviveram ao reinício.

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
