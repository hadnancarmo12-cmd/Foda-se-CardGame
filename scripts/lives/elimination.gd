class_name Elimination
extends RefCounted

## Sobrevivência. Zero vidas sai da mesa. Um vivo encerra a partida.

static func is_eliminated(lives: int) -> bool:
	return lives <= 0

static func alive_ids(order: Array[String], lives: Dictionary) -> Array[String]:
	var alive: Array[String] = []
	for player_id in order:
		if int(lives.get(player_id, 0)) > 0:
			alive.append(player_id)
	return alive

static func winner_if_over(alive: Array[String]) -> String:
	if alive.size() == 1:
		return alive[0]
	return ""

static func match_over(alive: Array[String]) -> bool:
	return alive.size() <= 1
