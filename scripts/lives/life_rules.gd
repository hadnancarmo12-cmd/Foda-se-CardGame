class_name LifeRules
extends RefCounted

## Penalidade da rodada. Acertar o palpite não tira vida.

static func loss(bid: int, tricks_won: int, mode: String) -> int:
	var diff := absi(bid - tricks_won)
	if diff == 0:
		return 0
	if mode == "A":
		return 1
	return diff

static func apply(lives: int, bid: int, tricks_won: int, mode: String) -> int:
	return maxi(0, lives - loss(bid, tricks_won, mode))
