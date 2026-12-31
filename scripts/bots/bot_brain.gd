class_name BotBrain
extends RefCounted

## Bot mínimo: só a própria mão e a informação pública. Joga carta válida.

static func choose_bid(table: MatchState, player_id: String) -> int:
	var strong := 0
	for card in table.hand_of(player_id):
		if card.rank == "3" or card.rank == "2" or card.rank == "A":
			strong += 1
	var bid := clampi(strong, 0, 3)
	if table.bid_refusal(player_id, bid) != "":
		for candidate in [0, 1, 2, 3]:
			if table.bid_refusal(player_id, candidate) == "":
				return candidate
	return bid

static func choose_card(table: MatchState, player_id: String) -> String:
	var legal := table.legal_uids(player_id)
	if legal.is_empty():
		return ""
	var weakest := legal[0]
	var weakest_strength := 9999
	for uid in legal:
		var card := table.card_of(uid)
		var value := TrickResolver.strength(card, table.rules, table.vira)
		if value < weakest_strength:
			weakest_strength = value
			weakest = uid
	return weakest
