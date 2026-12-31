class_name LocalMatch
extends RefCounted

## Partida local exercitável: hotseat pelas ações da mesa, ou bots de cartas válidas.
## Não desenha a mesa. Isso fica para a Etapa 4.

static func play_bots(player_count: int, rules: Ruleset, seed: int, guard: int = 400) -> MatchState:
	var table := MatchState.new()
	table.configure(rules)
	for i in player_count:
		table.add_player("p%d" % i)
	table.start(seed)
	var steps := 0
	while table.phase != "fim" and steps < guard:
		steps += 1
		var actor := table.current_player
		if table.phase == "apostar":
			table.bid(actor, BotBrain.choose_bid(table, actor))
		elif table.phase == "vazas":
			table.play_card(actor, BotBrain.choose_card(table, actor))
		else:
			break
	return table
