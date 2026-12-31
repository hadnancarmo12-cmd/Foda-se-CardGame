class_name RoundLog
extends RefCounted

## Histórico da rodada: distribuição, apostas, jogadas, vazas e penalidades.

var events: Array[Dictionary] = []

func add(kind: String, payload: Dictionary) -> void:
	var event := payload.duplicate()
	event["kind"] = kind
	events.append(event)

func clear() -> void:
	events.clear()
