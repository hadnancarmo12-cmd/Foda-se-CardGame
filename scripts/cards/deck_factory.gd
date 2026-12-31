class_name DeckFactory
extends RefCounted

## Monta um baralho de 52 ou dois baralhos de 104, sem curingas.

static func card_count(deck_count: int) -> int:
	if deck_count == 1:
		return 52
	if deck_count == 2:
		return 104
	return 0

static func min_players(_deck_count: int) -> int:
	return 2

static func max_players(deck_count: int) -> int:
	if deck_count == 1:
		return 5
	if deck_count == 2:
		return 10
	return 0

static func build(deck_count: int) -> Array[Card]:
	var cards: Array[Card] = []
	if deck_count != 1 and deck_count != 2:
		return cards
	for deck_index in deck_count:
		for suit in Card.SUITS:
			for rank in Card.RANKS:
				cards.append(Card.make(deck_index, suit, rank))
	return cards
