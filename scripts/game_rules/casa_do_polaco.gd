class_name CasaDoPolaco
extends RefCounted

## Texto do preset padrão exibido na tela de Regras.
## A lógica de partida entra nas etapas seguintes; aqui só a regra escolhida.

const TITLE := "Casa do Polaco"
const NOTICE := "Mesas de Fodinha variam. Esta é a regra padrão da Casa do Polaco. O anfitrião poderá mudar as variantes na sala."

const BODY := """Cada rodada usa baralho francês, sem curingas. Com um baralho são 52 cartas e de 2 a 5 jogadores. Com dois baralhos são 104 cartas e de 2 a 10 jogadores. Todo mundo recebe exatamente 3 cartas.

A força padrão é ás alto: A > K > Q > J > 10 > 9 > 8 > 7 > 6 > 5 > 4 > 3 > 2. Sem trunfo, o naipe não desempata. Não é obrigatório seguir o naipe.

Se duas cartas empatam na força, vence a que foi jogada primeiro. Quem abre a rodada é o jogador à esquerda do carteador. A vaza seguinte é aberta por quem venceu a anterior. As apostas seguem a mesma ordem, e o carteador aposta por último.

A aposta vai de 0 a 3. Com a regra da soma ligada, o último a apostar não pode fazer a soma das apostas fechar em 3. Cada aposta fica pública assim que é dita.

O carteador da primeira rodada é sorteado. Depois, a vez de cartear passa ao próximo jogador ainda vivo.

Todos começam com 5 vidas. A penalidade padrão é a modalidade B: cada vaza de diferença entre a aposta e o resultado tira uma vida. Quem acerta exatamente não perde vida. A modalidade A, em que errar tira só uma vida, continua disponível para o anfitrião.

O tempo padrão de jogada é 20 segundos. Se o tempo acaba, a mesa registra aposta 0 ou a carta válida mais fraca.

Vence o último jogador que ainda tiver vidas. Não há pontuação acumulada como condição de vitória.

O anfitrião poderá mudar baralho, vidas, penalidade, trunfo, manilha, obrigação de seguir naipe, desempate, regra da soma, visibilidade das apostas e ordem de início. Essas variantes não são o padrão desta casa."""
