extends SceneTree

var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_bids()
	_test_turns()
	_test_tricks()
	_test_melada()
	_test_lives()
	_test_elimination_and_winner()
	_test_ruleset_swap_and_local_match()
	if _failed == 0:
		print("ETAPA3_RULES_OK")
		quit(0)
	else:
		print("ETAPA3_RULES_FAIL %d" % _failed)
		quit(1)

func _table(players: int, rules: Ruleset = null, seed: int = 3) -> MatchState:
	var table := MatchState.new()
	var chosen := rules if rules != null else Ruleset.casa_do_polaco()
	_check(table.configure(chosen), "configura a mesa")
	for i in players:
		_check(table.add_player("p%d" % i), "senta p%d" % i)
	_check(table.start(seed), "começa a partida")
	return table

func _test_bids() -> void:
	var table := _table(2)
	_check(table.phase == "apostar", "depois de distribuir a fase é apostar")
	_check(table.hand_of("p0").size() == 3 and table.hand_of("p1").size() == 3, "cada vivo recebe 3 cartas")
	var first := table.current_player
	_check(not table.bid(first, 4), "aposta 4 é recusada")
	_check(not table.bid(first, -1), "aposta negativa é recusada")
	_check(table.bid(first, 1), "primeira aposta 1 entra")
	var last := table.current_player
	_check(not table.bid(last, 2), "último não fecha a soma em 3")
	_check(table.bid(last, 0), "último pode apostar 0")
	_check(table.phase == "vazas", "depois das apostas começam as vazas")

	var open_rules := Ruleset.casa_do_polaco()
	open_rules.last_bid_cannot_equal_tricks = false
	var open_match := _table(2, open_rules, 4)
	var opener := open_match.current_player
	open_match.bid(opener, 1)
	_check(open_match.bid(open_match.current_player, 2), "com a regra desligada a soma 3 é aceita")

func _test_turns() -> void:
	var table := _table(2, null, 5)
	_bid_all(table, 0)
	var actor := table.current_player
	var other := "p1" if actor == "p0" else "p0"
	var foreign := table.hand_of(other)[0].uid
	_check(not table.play_card(other, foreign), "jogada fora da vez é recusada")
	_check(not table.play_card(actor, foreign), "carta que não está na mão é recusada")
	var own := table.hand_of(actor)[0].uid
	_check(table.play_card(actor, own), "carta da mão, na vez, é aceita")

func _test_tricks() -> void:
	var rules := Ruleset.casa_do_polaco()
	var ace := Card.make(0, "copas", "A")
	var king := Card.make(0, "ouros", "K")
	var high := TrickResolver.resolve([
		{"player_id": "p0", "card": king, "order": 0},
		{"player_id": "p1", "card": ace, "order": 1},
	], rules)
	_check(high["winner_id"] == "p1", "ás alto ganha do rei")
	var first_ace := Card.make(0, "copas", "A")
	var second_ace := Card.make(1, "espadas", "A")
	var tied := TrickResolver.resolve([
		{"player_id": "p0", "card": first_ace, "order": 0},
		{"player_id": "p1", "card": second_ace, "order": 1},
	], rules)
	_check(tied["winner_id"] == "p0", "empate com dois baralhos fica com a primeira jogada")

func _test_melada() -> void:
	var rules := Ruleset.casa_do_polaco()
	rules.tie_break = "melada"
	var result := TrickResolver.resolve([
		{"player_id": "p0", "card": Card.make(0, "copas", "A"), "order": 0},
		{"player_id": "p1", "card": Card.make(1, "ouros", "A"), "order": 1},
	], rules)
	_check(bool(result["void"]), "duas cartas iguais de mesma força se anulam")
	var mixed := TrickResolver.resolve([
		{"player_id": "p0", "card": Card.make(0, "copas", "A"), "order": 0},
		{"player_id": "p1", "card": Card.make(1, "ouros", "A"), "order": 1},
		{"player_id": "p2", "card": Card.make(0, "paus", "K"), "order": 2},
	], rules)
	_check(mixed["winner_id"] == "p2", "depois da melada o rei restante leva a vaza")

func _test_lives() -> void:
	_check(LifeRules.loss(1, 0, "A") == 1, "modalidade A: errou, perde 1")
	_check(LifeRules.loss(1, 1, "A") == 0, "modalidade A: acertou, não perde")
	_check(LifeRules.loss(3, 1, "B") == 2, "modalidade B: diferença 2, perde 2")
	_check(LifeRules.loss(2, 2, "B") == 0, "modalidade B: acertou, vidas iguais")
	_check(LifeRules.apply(5, 0, 0, "B") == 5, "quem acerta mantém as vidas")

	var rules := Ruleset.casa_do_polaco()
	rules.starting_lives = 5
	rules.penalty_mode = "A"
	var table := _table(2, rules, 8)
	var before := {"p0": int(table.lives["p0"]), "p1": int(table.lives["p1"])}
	_play_round(table)
	for player_id in ["p0", "p1"]:
		if not table.started:
			break
		var lost := int(before[player_id]) - int(table.lives[player_id])
		var bid_value := int(table.log.events.filter(func(event: Dictionary) -> bool: return event.get("kind") == "penalidade" and event.get("player_id") == player_id)[0]["bid"])
		var tricks := int(table.log.events.filter(func(event: Dictionary) -> bool: return event.get("kind") == "penalidade" and event.get("player_id") == player_id)[0]["tricks"])
		var expected := LifeRules.loss(bid_value, tricks, "A")
		_check(lost == expected or int(table.lives[player_id]) == 0, "rodada aplica a modalidade A em %s" % player_id)

func _test_elimination_and_winner() -> void:
	var rules := Ruleset.casa_do_polaco()
	rules.starting_lives = 1
	rules.penalty_mode = "A"
	var table := MatchState.new()
	table.configure(rules)
	table.add_player("p0")
	table.add_player("p1")
	table.start(9)
	var guard := 0
	while table.phase != "fim" and guard < 40:
		guard += 1
		if table.phase == "apostar":
			var actor := table.current_player
			var bid_value := 0
			if table.bid_refusal(actor, bid_value) != "":
				bid_value = 1
			table.bid(actor, bid_value)
		elif table.phase == "vazas":
			table.play_card(table.current_player, BotBrain.choose_card(table, table.current_player))
		else:
			break
	_check(table.phase == "fim", "com 1 vida a partida chega ao fim")
	_check(table.winner_id != "", "resta um sobrevivente")
	var loser := "p1" if table.winner_id == "p0" else "p0"
	_check(int(table.lives[loser]) == 0, "quem chegou a 0 vidas foi eliminado")
	_check(bool(table.eliminated[loser]), "eliminado fica marcado")
	_check(not table.bid(loser, 0), "eliminado não aposta")
	_check(not table.play_card(loser, "d0-copas-A"), "eliminado não joga")

	var continuing := _table(2, Ruleset.casa_do_polaco(), 12)
	_play_round(continuing)
	_check(continuing.phase != "fim", "com 2 vivos e vidas de sobra a partida continua")
	_check(continuing.phase == "apostar", "a rodada seguinte volta a apostar")
	_check(continuing.round_index == 2, "a segunda rodada começou")

func _test_ruleset_swap_and_local_match() -> void:
	var swapped := Ruleset.casa_do_polaco()
	swapped.preset_name = "Mesa com melada"
	swapped.tie_break = "melada"
	swapped.penalty_mode = "A"
	swapped.starting_lives = 3
	var table := MatchState.new()
	_check(table.configure(swapped), "troca de Ruleset antes do início")
	_check(table.rules.tie_break == "melada" and table.rules.penalty_mode == "A", "a mesa guarda a variante escolhida")
	var finished := LocalMatch.play_bots(2, Ruleset.casa_do_polaco(), 21)
	_check(finished.phase == "fim", "partida local com bots termina")
	_check(finished.winner_id != "", "partida local aponta o sobrevivente")
	var snap := finished.snapshot_for(finished.winner_id)
	_check(not str(snap).contains("mao_alheia"), "snapshot continua sem vazar mão")
	var secret := _table(2, null, 15)
	var view := secret.snapshot_for("p0")
	var leaked := false
	for card in secret.hand_of("p1"):
		if str(view).contains(card.uid):
			leaked = true
	_check(not leaked, "visão de p0 não mostra a mão de p1")

func _bid_all(table: MatchState, value: int) -> void:
	while table.phase == "apostar":
		var actor := table.current_player
		var chosen := value
		if table.bid_refusal(actor, chosen) != "":
			chosen = 0 if value != 0 else 1
		table.bid(actor, chosen)

func _play_round(table: MatchState) -> void:
	var start_round := table.round_index
	var guard := 0
	while table.phase != "fim" and table.round_index == start_round and guard < 30:
		guard += 1
		if table.phase == "apostar":
			_bid_all(table, 1)
		elif table.phase == "vazas":
			table.play_card(table.current_player, BotBrain.choose_card(table, table.current_player))
		else:
			break

func _check(ok: bool, label: String) -> void:
	if ok:
		print("OK  ", label)
	else:
		_failed += 1
		print("FAIL", label)
