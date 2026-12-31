class_name BidRules
extends RefCounted

## Apostas de 0 a 3. A regra da soma, quando ligada, impede o último de fechar o total no número de vazas.

const TRICKS := 3

static func refuse_reason(bid: int, bids_so_far: Array[int], players_left_including_self: int, rules: Ruleset) -> String:
	if bid < 0 or bid > TRICKS:
		return "O palpite vai de 0 a 3."
	if not rules.last_bid_cannot_equal_tricks:
		return ""
	if players_left_including_self != 1:
		return ""
	var total := bid
	for previous in bids_so_far:
		total += previous
	if total == TRICKS:
		return "O último a palpitar não pode fechar a soma em 3."
	return ""
