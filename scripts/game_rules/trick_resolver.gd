class_name TrickResolver
extends RefCounted

## Resolve uma vaza a partir do Ruleset. A UI não decide vencedor.

const TRUCO_ORDER := ["8", "9", "10", "4", "5", "6", "7", "Q", "J", "K", "A", "2", "3"]
const MINEIRO := [
	{"rank": "4", "suit": "paus"},
	{"rank": "7", "suit": "copas"},
	{"rank": "A", "suit": "espadas"},
	{"rank": "7", "suit": "ouros"},
]

static func rank_strength(rank: String, rules: Ruleset) -> int:
	if rules.rank_order == "fodinha_truco":
		return TRUCO_ORDER.find(rank)
	return Card.RANKS.find(rank)

static func next_rank(rank: String) -> String:
	var index := Card.RANKS.find(rank)
	if index < 0:
		return ""
	return Card.RANKS[(index + 1) % Card.RANKS.size()]

static func trump_suit_of(rules: Ruleset, vira: Card) -> String:
	if rules.trump_mode == "fixed_suit":
		return rules.trump_suit
	if rules.needs_vira() and vira != null:
		return vira.suit
	return ""

static func strength(card: Card, rules: Ruleset, vira: Card) -> int:
	var manilha := _manilha_strength(card, rules, vira)
	if manilha >= 0:
		return 1000 + manilha
	var base := rank_strength(card.rank, rules)
	var trump := trump_suit_of(rules, vira)
	if trump != "" and card.suit == trump:
		return 100 + base
	return base

static func resolve(plays: Array, rules: Ruleset, vira: Card = null) -> Dictionary:
	if plays.is_empty():
		return {"winner_id": "", "void": true, "reason": "vazia"}
	var scored: Array = []
	for play in plays:
		var card: Card = play["card"]
		scored.append({
			"player_id": play["player_id"],
			"card": card,
			"order": play["order"],
			"strength": strength(card, rules, vira),
		})
	var contested: Array = scored
	if rules.tie_break == "melada":
		contested = _cancel_pairs(scored)
		if contested.is_empty():
			return {"winner_id": "", "void": true, "reason": "melada"}
	var best := int(contested[0]["strength"])
	for item in contested:
		best = maxi(best, int(item["strength"]))
	var tied: Array = []
	for item in contested:
		if int(item["strength"]) == best:
			tied.append(item)
	tied.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
	var chosen := TieBreak.winner_index(tied, rules)
	var winner: Dictionary = tied[chosen]
	return {
		"winner_id": winner["player_id"],
		"void": false,
		"reason": "forca",
		"uid": winner["card"].uid,
	}

static func _cancel_pairs(scored: Array) -> Array:
	var groups: Dictionary = {}
	for item in scored:
		var key := str(item["strength"])
		if not groups.has(key):
			groups[key] = []
		groups[key].append(item)
	var kept: Array = []
	for key in groups.keys():
		var group: Array = groups[key]
		group.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["order"]) < int(b["order"]))
		# Pares de mesma força se anulam. Se a quantidade for ímpar, a primeira jogada permanece.
		if group.size() % 2 == 1:
			kept.append(group[0])
	return kept

static func _manilha_strength(card: Card, rules: Ruleset, vira: Card) -> int:
	if rules.manilha_mode == "mineiro_fixa":
		for i in MINEIRO.size():
			var spec: Dictionary = MINEIRO[i]
			if card.rank == spec["rank"] and card.suit == spec["suit"]:
				return MINEIRO.size() - i
		return -1
	if rules.manilha_mode == "paulista_vira" and vira != null:
		if card.rank != next_rank(vira.rank):
			return -1
		var suit_index := rules.suit_order.find(card.suit)
		if suit_index < 0:
			return 1
		return rules.suit_order.size() - suit_index
	return -1
