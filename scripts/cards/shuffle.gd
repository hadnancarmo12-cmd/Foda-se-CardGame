class_name Shuffle
extends RefCounted

## Fisher-Yates. A semente fica na lógica, para o teste repetir o mesmo monte.

static func shuffle_cards(cards: Array[Card], rng: RandomNumberGenerator) -> void:
	for i in range(cards.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Card = cards[i]
		cards[i] = cards[j]
		cards[j] = tmp
