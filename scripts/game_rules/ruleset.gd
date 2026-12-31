class_name Ruleset
extends RefCounted

## Regras da mesa. O preset escolhe um padrão e o anfitrião pode trocar os campos.

var preset_name: String = "Casa do Polaco"
var deck_count: int = 1
var starting_lives: int = 5
## "A" errou perde 1. "B" perde 1 por vaza de diferença.
## A escolha acontece antes da partida. Sem escolha, a casa usa B.
var penalty_mode: String = "B"
var rank_order: String = "casa"
var trump_mode: String = "off"
var trump_suit: String = ""
var manilha_mode: String = "paulista_vira"
var suit_hierarchy: bool = true
var suit_order: Array[String] = ["paus", "copas", "espadas", "ouros"]
var must_follow_suit: bool = false
var tie_break: String = "suit_order"
var last_bid_cannot_equal_tricks: bool = true
var bid_visibility: String = "public_sequential"
var start_order: String = "right_of_dealer"
var turn_seconds: int = 15

static func casa_do_polaco() -> Ruleset:
	var rules := Ruleset.new()
	rules.preset_name = "Casa do Polaco"
	rules.deck_count = 1
	rules.starting_lives = 5
	rules.penalty_mode = "B"
	rules.rank_order = "casa"
	rules.trump_mode = "off"
	rules.trump_suit = ""
	rules.manilha_mode = "paulista_vira"
	rules.suit_hierarchy = true
	rules.must_follow_suit = false
	rules.tie_break = "suit_order"
	rules.last_bid_cannot_equal_tricks = true
	rules.bid_visibility = "public_sequential"
	rules.start_order = "right_of_dealer"
	rules.turn_seconds = 15
	return rules

func duplicate_rules() -> Ruleset:
	var copy := Ruleset.new()
	copy.preset_name = preset_name
	copy.deck_count = deck_count
	copy.starting_lives = starting_lives
	copy.penalty_mode = penalty_mode
	copy.rank_order = rank_order
	copy.trump_mode = trump_mode
	copy.trump_suit = trump_suit
	copy.manilha_mode = manilha_mode
	copy.suit_hierarchy = suit_hierarchy
	copy.suit_order = suit_order.duplicate()
	copy.must_follow_suit = must_follow_suit
	copy.tie_break = tie_break
	copy.last_bid_cannot_equal_tricks = last_bid_cannot_equal_tricks
	copy.bid_visibility = bid_visibility
	copy.start_order = start_order
	copy.turn_seconds = turn_seconds
	return copy

func validate() -> String:
	if deck_count != 1 and deck_count != 2:
		return "A mesa usa um ou dois baralhos."
	if starting_lives < 1:
		return "As vidas iniciais precisam ser pelo menos 1."
	if penalty_mode != "A" and penalty_mode != "B":
		return "A penalidade é A ou B."
	if rank_order != "ace_high" and rank_order != "fodinha_truco" and rank_order != "casa":
		return "Ordem de força desconhecida."
	if trump_mode != "off" and trump_mode != "fixed_suit" and trump_mode != "vira":
		return "Modo de trunfo desconhecido."
	if trump_mode == "fixed_suit" and not Card.SUITS.has(trump_suit):
		return "Trunfo fixo precisa de um naipe."
	if manilha_mode != "off" and manilha_mode != "mineiro_fixa" and manilha_mode != "paulista_vira":
		return "Modo de manilha desconhecido."
	if manilha_mode == "paulista_vira" and not needs_vira():
		return "Manilha da vira precisa da carta virada na mesa."
	if tie_break != "first_played" and tie_break != "melada" and tie_break != "suit_order":
		return "Desempate desconhecido."
	if bid_visibility != "public_sequential" and bid_visibility != "hidden_until_all_bid":
		return "Visibilidade de palpite desconhecida."
	if start_order != "left_of_dealer" and start_order != "right_of_dealer" and start_order != "dealer_starts":
		return "Ordem de início desconhecida."
	if turn_seconds < 1:
		return "O tempo de jogada precisa ser positivo."
	return ""

func needs_vira() -> bool:
	return trump_mode == "vira" or manilha_mode == "paulista_vira"
