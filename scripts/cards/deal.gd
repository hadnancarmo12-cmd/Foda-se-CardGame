class_name Deal
extends RefCounted

## Mesa de cartas sem rede. Controla lotação, distribuição, mãos secretas e histórico de zonas.

const HAND_SIZE := 3

var deck_count: int = 1
var players: Array[String] = []
var stock: Array[Card] = []
var hands: Dictionary = {}
var table_cards: Array[Card] = []
var discard: Array[Card] = []
var used_uids: Dictionary = {}
var history: Array[Dictionary] = []
var dealt: bool = false
var last_error: String = ""

func configure(new_deck_count: int) -> bool:
	last_error = ""
	if dealt:
		last_error = "A distribuição já começou."
		return false
	if new_deck_count != 1 and new_deck_count != 2:
		last_error = "A mesa usa um ou dois baralhos."
		return false
	if players.size() > DeckFactory.max_players(new_deck_count):
		last_error = "Jogadores demais para essa quantidade de baralhos."
		return false
	deck_count = new_deck_count
	return true

func add_player(player_id: String) -> bool:
	last_error = ""
	if dealt:
		last_error = "A distribuição já começou."
		return false
	if player_id.strip_edges() == "":
		last_error = "Jogador sem identificação."
		return false
	if players.has(player_id):
		last_error = "Esse jogador já está na mesa."
		return false
	if players.size() >= DeckFactory.max_players(deck_count):
		last_error = "Mesa cheia para %d baralho(s)." % deck_count
		return false
	players.append(player_id)
	hands[player_id] = []
	return true

func can_deal() -> bool:
	last_error = ""
	if deck_count != 1 and deck_count != 2:
		last_error = "A mesa usa um ou dois baralhos."
		return false
	if players.size() < DeckFactory.min_players(deck_count):
		last_error = "Faltam jogadores."
		return false
	if players.size() > DeckFactory.max_players(deck_count):
		last_error = "Jogadores demais para essa quantidade de baralhos."
		return false
	var needed := players.size() * HAND_SIZE
	if needed > DeckFactory.card_count(deck_count):
		last_error = "Não há cartas para três por jogador."
		return false
	return true

func deal(seed: int = -1) -> bool:
	if dealt:
		last_error = "A mesma mesa não distribui de novo."
		return false
	if not can_deal():
		return false
	var rng := RandomNumberGenerator.new()
	if seed >= 0:
		rng.seed = seed
	else:
		rng.randomize()
	stock = DeckFactory.build(deck_count)
	Shuffle.shuffle_cards(stock, rng)
	history.clear()
	for player_id in players:
		hands[player_id] = []
	var seen: Dictionary = {}
	for _round in HAND_SIZE:
		for player_id in players:
			if stock.is_empty():
				last_error = "O monte acabou no meio da distribuição."
				return false
			var card: Card = stock.pop_back()
			if seen.has(card.uid):
				last_error = "A mesma instância seria distribuída duas vezes."
				return false
			seen[card.uid] = true
			_place(card, "mao", player_id)
			hands[player_id].append(card)
	dealt = true
	last_error = ""
	return true

func hand_of(player_id: String) -> Array[Card]:
	var result: Array[Card] = []
	if not hands.has(player_id):
		return result
	for card in hands[player_id]:
		result.append(card)
	return result

## Visão de um jogador: a própria mão completa e só a quantidade de cartas dos outros.
func snapshot_for(viewer_id: String) -> Dictionary:
	var others: Array[Dictionary] = []
	for player_id in players:
		if player_id == viewer_id:
			continue
		others.append({
			"player_id": player_id,
			"hand_count": hand_of(player_id).size(),
		})
	var own: Array[Dictionary] = []
	for card in hand_of(viewer_id):
		own.append({
			"uid": card.uid,
			"suit": card.suit,
			"rank": card.rank,
			"deck_index": card.deck_index,
		})
	return {
		"viewer_id": viewer_id,
		"hand": own,
		"others": others,
		"stock_count": stock.size(),
	}

## Move uma carta da mão para a mesa. Ainda não resolve vaza; só registra a zona.
func play_to_table(player_id: String, uid: String) -> bool:
	last_error = ""
	if not dealt:
		last_error = "A distribuição ainda não começou."
		return false
	var hand: Array = hands.get(player_id, [])
	for i in hand.size():
		var card: Card = hand[i]
		if card.uid != uid:
			continue
		hand.remove_at(i)
		hands[player_id] = hand
		_place(card, "mesa", player_id)
		table_cards.append(card)
		used_uids[card.uid] = true
		return true
	last_error = "Essa carta não está na mão."
	return false

## Move as cartas da mesa para o descarte e marca cada uma como usada.
func discard_table() -> bool:
	last_error = ""
	if table_cards.is_empty():
		last_error = "Não há cartas na mesa."
		return false
	for card in table_cards:
		_place(card, "usada", card.owner_id)
		discard.append(card)
		used_uids[card.uid] = true
	table_cards.clear()
	return true

func find_card(uid: String) -> Card:
	for card in stock:
		if card.uid == uid:
			return card
	for player_id in players:
		for card in hand_of(player_id):
			if card.uid == uid:
				return card
	for card in table_cards:
		if card.uid == uid:
			return card
	for card in discard:
		if card.uid == uid:
			return card
	return null

func _place(card: Card, zone: String, owner_id: String) -> void:
	var previous := card.zone
	card.state = zone
	card.zone = zone
	card.owner_id = owner_id
	history.append({
		"uid": card.uid,
		"from": previous,
		"to": zone,
		"owner_id": owner_id,
	})

func dealt_uids() -> Array[String]:
	var uids: Array[String] = []
	for player_id in players:
		for card in hand_of(player_id):
			uids.append(card.uid)
	return uids
