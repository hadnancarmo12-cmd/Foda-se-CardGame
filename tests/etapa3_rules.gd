extends SceneTree

var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_casa_defaults()
	_test_bids()
	_test_turns()
	_test_tricks()
	_test_manilha()
	_test_timeout()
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

func _test_casa_defaults() -> void:
	var rules := Ruleset.casa_do_polaco()
	_check(rules.rank_order == "casa", "força padrão é a da casa")
	_check(rules.suit_hierarchy and rules.tie_break == "suit_order", "naipe conta no padrão")
	_check(rules.manilha_mode == "paulista_vira" and rules.needs_vira(), "vira define a manilha")
	_check(rules.start_order == "right_of_dealer", "abre quem está à direita do carteador")
	_check(rules.last_bid_cannot_equal_tricks, "último não fecha a soma em 3")
	_check(rules.turn_seconds == 15, "tempo padrão é 15 segundos")
	_check(rules.penalty_mode == "A" or rules.penalty_mode == "B", "penalidade padrão é A ou B")
	_check(rules.validate() == "", "preset da casa é válido sem trunfo separado")
	_check(CasaDoPolaco.BODY.contains("Foda-se") or CasaDoPolaco.NOTICE.contains("Foda-se"), "texto da casa chama o jogo de Foda-se")
	_check(not CasaDoPolaco.BODY.contains("Fodinha") and not CasaDoPolaco.NOTICE.contains("Fodinha"), "texto da casa não chama o jogo de Fodinha")
	_check(CasaDoPolaco.BODY.contains("palpite") and CasaDoPolaco.BODY.contains("Não há fichas"), "texto fala em palpite, sem fichas")
	_check(CasaDoPolaco.BODY.contains("Antes da partida"), "penalidade A ou B é escolhida antes da partida")

func _test_bids() -> void:
	var table := _table(2)
	_check(table.phase == "apostar", "depois de distribuir a fase é palpitar")
	_check(table.hand_of("p0").size() == 3 and table.hand_of("p1").size() == 3, "cada vivo recebe 3 cartas")
	_check(table.vira != null and table.vira.zone == "vira", "a vira fica na mesa")
	var opener := table.current_player
	var dealer_index := table.seats.find(table.dealer_id)
	var right := table.seats[(dealer_index + 1) % table.seats.size()]
	_check(opener == right, "abre quem está à direita de quem deu as cartas")
	_check(not table.bid(opener, 4), "palpite 4 é recusado")
	_check(not table.bid(opener, -1), "palpite negativo é recusado")
	_check(table.bid(opener, 1), "primeiro palpite 1 entra")
	var last := table.current_player
	_check(last == table.dealer_id, "carteador dá o palpite por último")
	_check(not table.bid(last, 2), "último não fecha a soma em 3")
	_check(table.bid(last, 0), "último pode palpitar 0")
	_check(table.phase == "vazas", "depois dos palpites começam as vazas")

	var open_rules := Ruleset.casa_do_polaco()
	open_rules.last_bid_cannot_equal_tricks = false
	var open_match := _table(2, open_rules, 4)
	var open_opener := open_match.current_player
	open_match.bid(open_opener, 1)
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
	var three := Card.make(0, "ouros", "3")
	var two := Card.make(0, "paus", "2")
	var ace := Card.make(0, "copas", "A")
	var king := Card.make(0, "ouros", "K")
	var four := Card.make(0, "copas", "4")
	var ten := Card.make(0, "paus", "10")
	_check(TrickResolver.resolve([
		{"player_id": "p0", "card": king, "order": 0},
		{"player_id": "p1", "card": ace, "order": 1},
	], rules)["winner_id"] == "p1", "A ganha de K")
	_check(TrickResolver.resolve([
		{"player_id": "p0", "card": ace, "order": 0},
		{"player_id": "p1", "card": two, "order": 1},
	], rules)["winner_id"] == "p1", "2 ganha de A")
	_check(TrickResolver.resolve([
		{"player_id": "p0", "card": two, "order": 0},
		{"player_id": "p1", "card": three, "order": 1},
	], rules)["winner_id"] == "p1", "3 ganha de 2")
	_check(TrickResolver.resolve([
		{"player_id": "p0", "card": ten, "order": 0},
		{"player_id": "p1", "card": four, "order": 1},
	], rules)["winner_id"] == "p1", "4 ganha de 10")
	var clubs_ace := Card.make(0, "paus", "A")
	var hearts_ace := Card.make(0, "copas", "A")
	var suit_win := TrickResolver.resolve([
		{"player_id": "p0", "card": hearts_ace, "order": 0},
		{"player_id": "p1", "card": clubs_ace, "order": 1},
	], rules)
	_check(suit_win["winner_id"] == "p1", "naipe conta: paus ganha de copas no mesmo valor")
	var first_ace := Card.make(0, "copas", "A")
	var second_ace := Card.make(1, "copas", "A")
	var tied := TrickResolver.resolve([
		{"player_id": "p0", "card": first_ace, "order": 0},
		{"player_id": "p1", "card": second_ace, "order": 1},
	], rules)
	_check(tied["winner_id"] == "p0", "mesmo valor e naipe ficam com a primeira jogada")

func _test_manilha() -> void:
	var rules := Ruleset.casa_do_polaco()
	var vira := Card.make(0, "ouros", "7")
	_check(TrickResolver.next_rank("7", rules) == "Q", "depois do 7 a manilha é a dama")
	_check(TrickResolver.next_rank("3", rules) == "4", "depois do 3 a manilha volta ao 4, como no truco")
	var manilha := Card.make(0, "ouros", "Q")
	var three := Card.make(0, "paus", "3")
	var beat := TrickResolver.resolve([
		{"player_id": "p0", "card": three, "order": 0},
		{"player_id": "p1", "card": manilha, "order": 1},
	], rules, vira)
	_check(beat["winner_id"] == "p1", "manilha ganha do 3")
	var zap := Card.make(0, "paus", "Q")
	var hearts := Card.make(0, "copas", "Q")
	var suit := TrickResolver.resolve([
		{"player_id": "p0", "card": hearts, "order": 0},
		{"player_id": "p1", "card": zap, "order": 1},
	], rules, vira)
	_check(suit["winner_id"] == "p1", "entre manilhas, paus ganha de copas")

func _test_timeout() -> void:
	var table := _table(2, null, 6)
	_bid_all(table, 0)
	var actor := table.current_player
	var before := table.hand_of(actor).size()
	_check(table.rules.turn_seconds == 15, "a mesa usa 15 segundos")
	_check(table.expire_turn(), "tempo esgotado joga uma carta")
	_check(table.hand_of(actor).size() == before - 1, "a carta aleatória sai da mão")
	var played_uid := ""
	for event in table.log.events:
		if event.get("kind") == "jogada" and event.get("player_id") == actor:
			played_uid = str(event.get("uid", ""))
	_check(played_uid != "", "o estouro registra uma carta")
	_check(not table._hand_has(actor, played_uid), "a carta do estouro não continua na mão")

func _test_melada() -> void:
	var rules := Ruleset.casa_do_polaco()
	rules.tie_break = "melada"
	rules.suit_hierarchy = false
	rules.manilha_mode = "off"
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
	table.start(1)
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
	_check(int(table.lives[table.winner_id]) > 0, "vence por sobrevivência quem ainda tem vida")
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
	var finished := LocalMatch.play_bots(2, Ruleset.casa_do_polaco(), 1)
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
