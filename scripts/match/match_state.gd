class_name MatchState
extends RefCounted

## Partida local sem rede e sem mesa visual.
## Fases: distribuir → apostar → vazas → penalidade → próxima rodada ou fim.

var rules: Ruleset = Ruleset.casa_do_polaco()
var seats: Array[String] = []
var lives: Dictionary = {}
var eliminated: Dictionary = {}
var phase: String = "setup"
var round_index: int = 0
var dealer_id: String = ""
var current_player: String = ""
var bids: Dictionary = {}
var tricks_won: Dictionary = {}
var trick_plays: Array[Dictionary] = []
var trick_leader: String = ""
var tricks_completed: int = 0
var winner_id: String = ""
var last_error: String = ""
var deal: Deal = null
var vira: Card = null
var log: RoundLog = RoundLog.new()
var clock: TurnClock = TurnClock.new()
var seed_value: int = 1
var started: bool = false
var timeout_seq: int = 0

func configure(new_rules: Ruleset) -> bool:
	last_error = ""
	if started:
		last_error = "A partida já começou."
		return false
	var problem := new_rules.validate()
	if problem != "":
		last_error = problem
		return false
	rules = new_rules.duplicate_rules()
	clock.configure(rules.turn_seconds)
	return true

func add_player(player_id: String) -> bool:
	last_error = ""
	if started:
		last_error = "A partida já começou."
		return false
	if player_id.strip_edges() == "":
		last_error = "Jogador sem identificação."
		return false
	if seats.has(player_id):
		last_error = "Esse jogador já está na mesa."
		return false
	if seats.size() >= DeckFactory.max_players(rules.deck_count):
		last_error = "Mesa cheia para %d baralho(s)." % rules.deck_count
		return false
	seats.append(player_id)
	lives[player_id] = rules.starting_lives
	eliminated[player_id] = false
	return true

func start(seed: int = 1) -> bool:
	last_error = ""
	if started:
		last_error = "A partida já começou."
		return false
	var problem := rules.validate()
	if problem != "":
		last_error = problem
		return false
	if seats.size() < DeckFactory.min_players(rules.deck_count):
		last_error = "Faltam jogadores."
		return false
	if seats.size() > DeckFactory.max_players(rules.deck_count):
		last_error = "Jogadores demais para essa quantidade de baralhos."
		return false
	seed_value = seed
	started = true
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	dealer_id = seats[rng.randi_range(0, seats.size() - 1)]
	return _begin_round()

func bid(player_id: String, value: int) -> bool:
	last_error = ""
	if phase != "apostar":
		last_error = "Não é hora de palpitar."
		return false
	if player_id != current_player:
		last_error = "Não é a vez desse jogador."
		return false
	if Elimination.is_eliminated(int(lives.get(player_id, 0))):
		last_error = "Jogador eliminado não palpita."
		return false
	var refusal := bid_refusal(player_id, value)
	if refusal != "":
		last_error = refusal
		return false
	bids[player_id] = value
	log.add("aposta", {"player_id": player_id, "bid": value, "round": round_index})
	clock.reset()
	if _all_alive_bid():
		phase = "vazas"
		current_player = trick_leader
		log.add("vazas", {"leader": trick_leader, "round": round_index})
	else:
		current_player = _next_alive(player_id)
	return true

func play_card(player_id: String, uid: String) -> bool:
	last_error = ""
	if phase != "vazas":
		last_error = "Não é hora de jogar carta."
		return false
	if player_id != current_player:
		last_error = "Jogada fora da vez."
		return false
	if Elimination.is_eliminated(int(lives.get(player_id, 0))):
		last_error = "Jogador eliminado não joga."
		return false
	if not legal_uids(player_id).has(uid):
		if not _hand_has(player_id, uid):
			last_error = "Essa carta não está na mão."
		else:
			last_error = "Essa carta não pode ser jogada agora."
		return false
	if not deal.play_to_table(player_id, uid):
		last_error = deal.last_error
		return false
	var card := deal.find_card(uid)
	trick_plays.append({
		"player_id": player_id,
		"card": card,
		"order": trick_plays.size(),
	})
	log.add("jogada", {"player_id": player_id, "uid": uid, "round": round_index})
	clock.reset()
	if trick_plays.size() < _alive().size():
		current_player = _next_alive(player_id)
		return true
	return _close_trick()

func expire_turn() -> bool:
	last_error = ""
	clock.mark_expired()
	if phase == "apostar":
		var fallback := 0
		if bid_refusal(current_player, fallback) != "":
			fallback = 1
		return bid(current_player, fallback)
	if phase == "vazas":
		var uid := _random_legal_uid(current_player)
		if uid == "":
			last_error = "Não há carta válida para o tempo esgotado."
			return false
		return play_card(current_player, uid)
	last_error = "Não há vez para expirar."
	return false

func bid_refusal(player_id: String, value: int) -> String:
	var previous: Array[int] = []
	for seat in _bid_order():
		if seat == player_id:
			break
		if bids.has(seat):
			previous.append(int(bids[seat]))
	var remaining := 0
	for seat in _alive():
		if not bids.has(seat):
			remaining += 1
	return BidRules.refuse_reason(value, previous, remaining, rules)

func legal_uids(player_id: String) -> Array[String]:
	var legal: Array[String] = []
	var hand := hand_of(player_id)
	if hand.is_empty():
		return legal
	var led := ""
	if not trick_plays.is_empty():
		led = trick_plays[0]["card"].suit
	var must_follow := rules.must_follow_suit and led != "" and _holds_suit(hand, led)
	for card in hand:
		if must_follow and card.suit != led:
			continue
		legal.append(card.uid)
	return legal

func hand_of(player_id: String) -> Array[Card]:
	if deal == null:
		var empty: Array[Card] = []
		return empty
	return deal.hand_of(player_id)

func card_of(uid: String) -> Card:
	if deal == null:
		return null
	return deal.find_card(uid)

func snapshot_for(viewer_id: String) -> Dictionary:
	var own: Array[Dictionary] = []
	for card in hand_of(viewer_id):
		own.append({"uid": card.uid, "suit": card.suit, "rank": card.rank, "deck_index": card.deck_index})
	var others: Array[Dictionary] = []
	for player_id in seats:
		if player_id == viewer_id:
			continue
		var row := {
			"player_id": player_id,
			"hand_count": hand_of(player_id).size(),
			"lives": int(lives.get(player_id, 0)),
			"eliminated": bool(eliminated.get(player_id, false)),
		}
		if _bid_visible_to(viewer_id, player_id):
			row["bid"] = bids.get(player_id, null)
		others.append(row)
	return {
		"viewer_id": viewer_id,
		"phase": phase,
		"hand": own,
		"others": others,
		"current_player": current_player,
		"winner_id": winner_id,
		"round": round_index,
	}

func _begin_round() -> bool:
	var alive := _alive()
	if Elimination.match_over(alive):
		return _finish(alive)
	round_index += 1
	phase = "distribuir"
	bids.clear()
	tricks_won.clear()
	trick_plays.clear()
	tricks_completed = 0
	vira = null
	for player_id in alive:
		tricks_won[player_id] = 0
	deal = Deal.new()
	if not deal.configure(rules.deck_count):
		last_error = deal.last_error
		return false
	for player_id in alive:
		if not deal.add_player(player_id):
			last_error = deal.last_error
			return false
	if not deal.deal(seed_value + round_index * 17):
		last_error = deal.last_error
		return false
	if rules.needs_vira():
		if deal.stock.is_empty():
			last_error = "Não há carta para a vira."
			return false
		vira = deal.stock.pop_back()
		vira.zone = "vira"
		vira.state = "vira"
	trick_leader = _opener()
	phase = "apostar"
	current_player = trick_leader
	clock.reset()
	log.add("distribuir", {"round": round_index, "dealer": dealer_id, "leader": trick_leader})
	return true

func _close_trick() -> bool:
	var result := TrickResolver.resolve(trick_plays, rules, vira)
	deal.discard_table()
	if bool(result["void"]):
		log.add("melada", {"round": round_index, "leader": trick_leader})
		trick_plays.clear()
		if _hands_empty():
			return _apply_penalty()
		current_player = trick_leader
		return true
	var winner := str(result["winner_id"])
	tricks_won[winner] = int(tricks_won.get(winner, 0)) + 1
	tricks_completed += 1
	trick_leader = winner
	log.add("vaza", {"round": round_index, "winner_id": winner, "uid": result.get("uid", "")})
	trick_plays.clear()
	if tricks_completed >= 3 or _hands_empty():
		return _apply_penalty()
	current_player = winner
	return true

func _apply_penalty() -> bool:
	phase = "penalidade"
	for player_id in _alive():
		var bid_value := int(bids.get(player_id, 0))
		var won := int(tricks_won.get(player_id, 0))
		var before := int(lives[player_id])
		lives[player_id] = LifeRules.apply(before, bid_value, won, rules.penalty_mode)
		log.add("penalidade", {
			"player_id": player_id,
			"bid": bid_value,
			"tricks": won,
			"lost": before - int(lives[player_id]),
			"lives": lives[player_id],
		})
		if Elimination.is_eliminated(int(lives[player_id])):
			eliminated[player_id] = true
			log.add("eliminacao", {"player_id": player_id, "round": round_index})
	var alive := _alive()
	if Elimination.match_over(alive):
		return _finish(alive)
	dealer_id = _next_alive(dealer_id)
	return _begin_round()

func _finish(alive: Array[String]) -> bool:
	phase = "fim"
	current_player = ""
	winner_id = Elimination.winner_if_over(alive)
	log.add("fim", {"winner_id": winner_id, "round": round_index})
	return true

func _alive() -> Array[String]:
	return Elimination.alive_ids(seats, lives)

func _opener() -> String:
	if rules.start_order == "dealer_starts":
		return dealer_id if _alive().has(dealer_id) else _next_alive(dealer_id)
	# A ordem dos assentos segue para a direita de quem deu as cartas.
	return _next_alive(dealer_id)

func _random_legal_uid(player_id: String) -> String:
	var legal := legal_uids(player_id)
	if legal.is_empty():
		return ""
	timeout_seq += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%d" % [seed_value, round_index, timeout_seq])
	return legal[rng.randi_range(0, legal.size() - 1)]

func _next_alive(player_id: String) -> String:
	var alive := _alive()
	if alive.is_empty():
		return ""
	var start := seats.find(player_id)
	for step in range(1, seats.size() + 1):
		var candidate := seats[(start + step) % seats.size()]
		if alive.has(candidate):
			return candidate
	return alive[0]

func _bid_order() -> Array[String]:
	var order: Array[String] = []
	var cursor := trick_leader
	for _i in _alive().size():
		order.append(cursor)
		cursor = _next_alive(cursor)
	return order

func _all_alive_bid() -> bool:
	for player_id in _alive():
		if not bids.has(player_id):
			return false
	return true

func _hands_empty() -> bool:
	for player_id in _alive():
		if not hand_of(player_id).is_empty():
			return false
	return true

func _hand_has(player_id: String, uid: String) -> bool:
	for card in hand_of(player_id):
		if card.uid == uid:
			return true
	return false

func _holds_suit(hand: Array[Card], suit: String) -> bool:
	for card in hand:
		if card.suit == suit:
			return true
	return false

func _bid_visible_to(viewer_id: String, player_id: String) -> bool:
	if not bids.has(player_id):
		return false
	if rules.bid_visibility == "public_sequential":
		return true
	if phase != "apostar":
		return true
	return viewer_id == player_id
