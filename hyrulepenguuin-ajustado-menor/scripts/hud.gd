extends CanvasLayer
## HUD do jogador: vida (número), moedas, pontos e tempo do pulo extra.
## Fica dentro da cena do Player e se conecta ao Player pai automaticamente.

@export var player: Player

@onready var vida_label: Label = $VidaLabel
@onready var moedas_label: Label = $MoedasLabel
@onready var pontos_label: Label = $PontosLabel
@onready var powerup_label: Label = $PowerupLabel


func _ready() -> void:
	if player == null and get_parent() is Player:
		player = get_parent() as Player

	powerup_label.visible = false

	if player == null:
		return

	player.health_changed.connect(_on_health_changed)
	player.coins_changed.connect(_on_coins_changed)
	player.score_changed.connect(_on_score_changed)

	_on_coins_changed(player.coins)
	_on_score_changed(player.score)


func _process(_delta: float) -> void:
	if player == null:
		return

	var time_left: float = player.extra_jump_time_left
	powerup_label.visible = time_left > 0.0
	if powerup_label.visible:
		powerup_label.text = "PULO EXTRA %ds" % ceili(time_left)


func _on_health_changed(current_health: int, max_health: int) -> void:
	vida_label.text = "%d/%d" % [current_health, max_health]


func _on_coins_changed(total_coins: int) -> void:
	moedas_label.text = "MOEDAS: %d" % total_coins


func _on_score_changed(total_score: int) -> void:
	pontos_label.text = "PONTOS: %d" % total_score
