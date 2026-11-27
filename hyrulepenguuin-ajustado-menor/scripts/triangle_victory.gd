class_name TriangleVictory extends Area2D
## Itema especial de vitória: triângulo dourado (artefato mágico).


var _triggered: bool = false


func _ready() -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = Visuals.build_triangle_texture()
	sprite.z_index = 1
	add_child(sprite)
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or not (body is Player):
		return
	var player: Player = body as Player
	_triggered = true
	player.trigger_victory()
