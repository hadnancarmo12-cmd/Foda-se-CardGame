class_name CasaDoPolaco
extends RefCounted

## Texto do preset padrão exibido na tela de Regras.

const TITLE := "Casa do Polaco"
const NOTICE := "Esta é a regra padrão da Casa do Polaco, no Foda-se. Mesas variam. O anfitrião poderá mudar as variantes na sala."

const BODY := """Cada rodada usa baralho francês, sem curingas. Com um baralho são 52 cartas e de 2 a 5 jogadores. Com dois baralhos são 104 cartas e de 2 a 10 jogadores. Todo mundo recebe exatamente 3 cartas.

A força padrão, da mais fraca para a mais forte, é 4, 5, 6, 7, Q, J, K, A, 2, 3. O baralho da casa tem 52 cartas, então 8, 9 e 10 ficam abaixo do 4. Não é obrigatório seguir o naipe.

O naipe conta. Entre cartas do mesmo valor, paus ganha de copas, copas ganha de espadas e espadas ganha de ouros. Se o valor e o naipe empatam, vence a carta jogada primeiro.

A vira fica na mesa e define a manilha como no truco: a manilha é a carta seguinte na ordem 4, 5, 6, 7, Q, J, K, A, 2, 3. Se a vira for 3, a manilha é o 4. Se a vira for 8, 9 ou 10, a manilha segue essa sequência até o 4. Entre manilhas, vale a mesma ordem de naipes.

Quem abre a rodada é o jogador à direita de quem deu as cartas. A vaza seguinte é aberta por quem venceu a anterior. Os palpites seguem a mesma ordem, e o carteador dá o palpite por último.

O palpite da rodada vai de 0 a 3 vazas. Não há fichas nem dinheiro. Com a regra da soma ligada, o último a palpitar não pode fazer a soma fechar em 3. Cada palpite fica público assim que é dito.

O carteador da primeira rodada é sorteado. Depois, a vez de cartear passa ao próximo jogador ainda vivo.

Todos começam com 5 vidas. Antes da partida, escolhe-se a penalidade A ou a B. Na modalidade A, quem erra o palpite perde 1 vida. Na modalidade B, perde 1 vida por vaza de diferença. Quem acerta exatamente não perde vida. Se ninguém escolher, a casa usa a modalidade B.

O tempo de cada jogada é 15 segundos. Se o tempo acaba na carta, a mesa joga uma carta válida aleatória. Se o tempo acaba no palpite, entra o palpite 0, ou 1 quando o 0 fecharia a soma em 3.

Vence por sobrevivência o último jogador que ainda tiver vidas. Não há pontuação acumulada como condição de vitória.

O anfitrião poderá mudar baralho, vidas, penalidade, trunfo, manilha, obrigação de seguir naipe, desempate, regra da soma, visibilidade dos palpites e ordem de início. Essas variantes não são o padrão desta casa."""
