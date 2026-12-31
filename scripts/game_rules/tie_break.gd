class_name TieBreak
extends RefCounted

## Desempate entre cartas de mesma força. O padrão da casa é o naipe, depois a primeira jogada.

static func winner_index(plays: Array, rules: Ruleset) -> int:
	if plays.is_empty():
		return -1
	if rules.tie_break == "suit_order" or rules.suit_hierarchy:
		var best := 0
		for i in range(1, plays.size()):
			if _suit_beats(plays[i], plays[best], rules):
				best = i
		return best
	return 0

static func _suit_beats(challenger: Dictionary, champion: Dictionary, rules: Ruleset) -> bool:
	var challenger_rank := _suit_rank(str(challenger["card"].suit), rules)
	var champion_rank := _suit_rank(str(champion["card"].suit), rules)
	if challenger_rank != champion_rank:
		return challenger_rank > champion_rank
	return int(challenger["order"]) < int(champion["order"])

static func _suit_rank(suit: String, rules: Ruleset) -> int:
	var index := rules.suit_order.find(suit)
	if index < 0:
		return -1
	return rules.suit_order.size() - index
