class_name Coracoes extends CanvasLayer
## Sistema visual de corações do jogador: exatamente 5 slots, cada um = 1 unidade de vida.

const HEARTS_COUNT: int = 5
const HEART_SIZE: float = 18.0
const HEART_SPACING: float = 6.0
const HEART_TOP: float = 2.0
const HEART_LEFT: float = 8.0
const HEART_COLOR: Color = Color(0.85, 0.10, 0.16, 1.0)

@export var player: Player

var _hearts: Array[TextureRect] = []


func _ready() -> void:
	for i in HEARTS_COUNT:
		var heart: TextureRect = TextureRect.new()
		heart.texture = Visuals.build_heart_texture()
		heart.custom_minimum_size = Vector2(HEART_SIZE, HEART_SIZE)
		heart.offset_left = HEART_LEFT + i * (HEART_SIZE + HEART_SPACING)
		heart.offset_top = HEART_TOP
		heart.offset_right = HEART_LEFT + i * (HEART_SIZE + HEART_SPACING) + HEART_SIZE
		heart.offset_bottom = HEART_TOP + HEART_SIZE
		heart.modulate = HEART_COLOR
		add_child(heart)
		_hearts.append(heart)

	if player == null and get_parent() is Player:
		player = get_parent() as Player

	if player == null:
		return

	player.health_changed.connect(_on_health_changed)
	_update_hearts(player.health, player.max_health)


func _on_health_changed(current_health: int, max_health: int) -> void:
	_update_hearts(current_health, max_health)


func _update_hearts(current_health: int, max_health: int) -> void:
	var unit: float = float(max_health) / float(HEARTS_COUNT)
	for i in _hearts.size():
		var heart: TextureRect = _hearts[i]
		var amount: float = clampf(float(current_health) - unit * float(i), 0.0, unit) / unit
		heart.modulate = Color(HEART_COLOR.r, HEART_COLOR.g, HEART_COLOR.b, amount)
