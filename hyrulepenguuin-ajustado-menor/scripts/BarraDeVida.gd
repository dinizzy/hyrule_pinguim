extends ProgressBar

@export var player: Player

func _ready() -> void:
	if player == null:
		return

	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health, player.max_health)


func _on_health_changed(current_health: int, max_health: int) -> void:
	max_value = max_health
	value = current_health
