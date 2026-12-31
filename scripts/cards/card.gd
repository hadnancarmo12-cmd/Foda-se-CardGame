class_name Card
extends RefCounted

## Uma instância física. Duas cartas de mesmo naipe e valor, em baralhos diferentes, têm uid diferente.

const SUITS := ["copas", "ouros", "espadas", "paus"]
const RANKS := ["2", "3", "4", "5", "6", "7", "8", "9", "10", "J", "Q", "K", "A"]

var uid: String = ""
var deck_index: int = 0
var suit: String = ""
var rank: String = ""
## Chave da frente. A arte da carta entra quando a mesa existir; aqui só identifica a face.
var texture_key: String = ""
var state: String = "monte"
var zone: String = "monte"
var owner_id: String = ""

static func make(deck_index: int, suit: String, rank: String) -> Card:
	var card := Card.new()
	card.deck_index = deck_index
	card.suit = suit
	card.rank = rank
	card.uid = "d%d-%s-%s" % [deck_index, suit, rank]
	card.texture_key = "%s_%s" % [suit, rank]
	card.state = "monte"
	card.zone = "monte"
	card.owner_id = ""
	return card

func face_id() -> String:
	return "%s-%s" % [suit, rank]

func duplicate_card() -> Card:
	var copy := Card.new()
	copy.uid = uid
	copy.deck_index = deck_index
	copy.suit = suit
	copy.rank = rank
	copy.texture_key = texture_key
	copy.state = state
	copy.zone = zone
	copy.owner_id = owner_id
	return copy
