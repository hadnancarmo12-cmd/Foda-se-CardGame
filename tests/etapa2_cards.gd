extends SceneTree

var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_two_players_one_deck()
	_test_five_ok_sixth_refused()
	_test_ten_ok_eleventh_refused()
	_test_incompatible_deal_blocked()
	_test_unique_ids_with_two_decks()
	_test_secret_hands()
	_test_no_duplicate_instance()
	_test_zone_history()
	_test_table_and_discard()
	if _failed == 0:
		print("ETAPA2_CARDS_OK")
		quit(0)
	else:
		print("ETAPA2_CARDS_FAIL %d" % _failed)
		quit(1)

func _seat(deck_count: int, count: int) -> Deal:
	var table := Deal.new()
	_check(table.configure(deck_count), "configura %d baralho(s)" % deck_count)
	for i in count:
		_check(table.add_player("p%d" % i), "senta p%d" % i)
	return table

func _test_two_players_one_deck() -> void:
	var table := _seat(1, 2)
	_check(table.deal(7), "distribui 2 jogadores com 1 baralho")
	_check(table.hand_of("p0").size() == 3, "p0 recebe 3 cartas")
	_check(table.hand_of("p1").size() == 3, "p1 recebe 3 cartas")
	_check(table.stock.size() == 46, "sobram 46 no monte")

func _test_five_ok_sixth_refused() -> void:
	var table := _seat(1, 5)
	_check(table.deal(11), "5 jogadores com 1 baralho")
	for i in 5:
		_check(table.hand_of("p%d" % i).size() == 3, "p%d tem 3 cartas com 5 jogadores" % i)
	_check(table.stock.size() == 37, "sobram 37 com 5 jogadores")
	var full := Deal.new()
	full.configure(1)
	for i in 5:
		full.add_player("p%d" % i)
	_check(not full.add_player("p5"), "6º jogador recusado com 1 baralho")
	_check(full.players.size() == 5, "mesa de 1 baralho continua com 5")

func _test_ten_ok_eleventh_refused() -> void:
	var table := _seat(2, 10)
	_check(table.deal(13), "10 jogadores com 2 baralhos")
	for i in 10:
		_check(table.hand_of("p%d" % i).size() == 3, "p%d tem 3 cartas com 10 jogadores" % i)
	_check(table.stock.size() == 74, "sobram 74 com 10 jogadores e 2 baralhos")
	var full := Deal.new()
	full.configure(2)
	for i in 10:
		full.add_player("p%d" % i)
	_check(not full.add_player("p10"), "11º jogador recusado com 2 baralhos")
	_check(full.players.size() == 10, "mesa de 2 baralhos continua com 10")

func _test_incompatible_deal_blocked() -> void:
	var one := Deal.new()
	_check(one.configure(1), "1 baralho aceito")
	_check(not one.configure(3), "3 baralhos recusados")
	one.add_player("a")
	_check(not one.deal(1), "1 jogador não distribui")
	var crowded := Deal.new()
	crowded.configure(1)
	for i in 5:
		crowded.add_player("p%d" % i)
	crowded.players.append("intruso")
	crowded.hands["intruso"] = []
	_check(not crowded.can_deal(), "1 baralho e 6 jogadores é incompatível")
	_check(not crowded.deal(2), "distribuição incompatível bloqueada")
	_check(not crowded.dealt, "mesa incompatível não fica distribuída")

func _test_unique_ids_with_two_decks() -> void:
	var cards := DeckFactory.build(2)
	_check(cards.size() == 104, "dois baralhos têm 104 cartas")
	var uids: Dictionary = {}
	var faces: Dictionary = {}
	for card in cards:
		_check(not uids.has(card.uid), "uid único %s" % card.uid)
		uids[card.uid] = true
		var face := card.face_id()
		if not faces.has(face):
			faces[face] = []
		faces[face].append(card.uid)
	_check(uids.size() == 104, "104 uid distintos")
	var pair: Array = faces["copas-A"]
	_check(pair.size() == 2 and pair[0] != pair[1], "dois ases de copas têm uid diferente")
	_check(DeckFactory.build(1).size() == 52, "um baralho tem 52 cartas")

func _test_secret_hands() -> void:
	var table := _seat(1, 2)
	table.deal(21)
	var snap := table.snapshot_for("p0")
	var own_uids: Array = []
	for card in snap["hand"]:
		own_uids.append(card["uid"])
	_check(own_uids.size() == 3, "snapshot de A traz a mão de A")
	var leaked := false
	for card in table.hand_of("p1"):
		if own_uids.has(card.uid):
			leaked = true
		if str(snap).contains(card.uid):
			leaked = true
	_check(not leaked, "snapshot de A não contém cartas de B")
	_check(snap["others"].size() == 1 and snap["others"][0]["hand_count"] == 3, "A vê só a quantidade da mão de B")
	_check(not snap["others"][0].has("hand"), "visão do outro não traz a mão")

func _test_no_duplicate_instance() -> void:
	var table := _seat(2, 4)
	table.deal(99)
	var seen: Dictionary = {}
	var duplicated := false
	for uid in table.dealt_uids():
		if seen.has(uid):
			duplicated = true
		seen[uid] = true
	for card in table.stock:
		if seen.has(card.uid):
			duplicated = true
		seen[card.uid] = true
	_check(not duplicated, "nenhuma instância aparece duas vezes")
	_check(seen.size() == 104, "as 104 instâncias continuam contabilizadas")
	_check(not table.deal(100), "a mesma mesa não distribui de novo")

func _test_zone_history() -> void:
	var table := _seat(1, 2)
	table.deal(5)
	_check(table.history.size() == 6, "histórico registra as 6 cartas distribuídas")
	for event in table.history:
		_check(event["from"] == "monte" and event["to"] == "mao", "histórico marca monte para mão")
		_check(str(event["uid"]) != "" and str(event["owner_id"]) != "", "histórico guarda carta e dono")

func _test_table_and_discard() -> void:
	var table := _seat(1, 2)
	table.deal(8)
	var card: Card = table.hand_of("p0")[0]
	_check(table.play_to_table("p0", card.uid), "carta da mão vai para a mesa")
	_check(table.hand_of("p0").size() == 2, "a mão perde a carta jogada")
	_check(table.find_card(card.uid).zone == "mesa", "a carta fica na zona mesa")
	_check(not table.play_to_table("p1", card.uid), "adversário não joga carta que não é dele")
	_check(table.discard_table(), "mesa vai para o descarte")
	_check(table.find_card(card.uid).zone == "usada", "carta usada sai de circulação")
	_check(table.used_uids.has(card.uid), "carta utilizada fica registrada")
	var saw_table := false
	var saw_used := false
	for event in table.history:
		if event["uid"] == card.uid and event["from"] == "mao" and event["to"] == "mesa":
			saw_table = true
		if event["uid"] == card.uid and event["from"] == "mesa" and event["to"] == "usada":
			saw_used = true
	_check(saw_table and saw_used, "histórico registra mão, mesa e descarte")

func _check(ok: bool, label: String) -> void:
	if ok:
		print("OK  ", label)
	else:
		_failed += 1
		print("FAIL", label)
