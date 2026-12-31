class_name TurnClock
extends RefCounted

## Relógio da vez. Sem UI: o estouro aplica a ação padrão da casa.

var limit_seconds: int = 20
var expired: bool = false

func configure(seconds: int) -> void:
	limit_seconds = seconds
	expired = false

func mark_expired() -> void:
	expired = true

func reset() -> void:
	expired = false
