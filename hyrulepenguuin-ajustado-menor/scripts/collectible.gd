class_name Collectible extends Area2D
## Item coletável genérico (moeda, vida, pulo extra).
## Um único script serve para os 3 tipos: o tipo é escolhido no Inspector.

enum ItemType { COIN, HEALTH, DOUBLE_JUMP }

@export var item_type: ItemType = ItemType.COIN
## COIN: quantidade de moedas | HEALTH: vida recuperada | DOUBLE_JUMP: duração em segundos
@export var value: int = 1

# Paleta usada nos desenhos em pixel art (pulo extra) abaixo.
const PALETTE: Dictionary = {
	"D": Color(0.65, 0.40, 0.05), # ouro escuro
	"Y": Color(1.00, 0.85, 0.10), # ouro
	"W": Color(1.00, 1.00, 0.70), # brilho da moeda
	"R": Color(0.90, 0.10, 0.20), # vermelho do coração
	"L": Color(1.00, 0.65, 0.72), # brilho do coração
	"B": Color(0.10, 0.25, 0.65), # azul escuro
	"C": Color(0.30, 0.70, 1.00), # azul claro
	"A": Color(1.00, 1.00, 1.00), # branco
}

const JUMP_PIXELS: Array = [
	"..BBBBBB..",
	".BCCCCCCB.",
	"BCCCAACCCB",
	"BCCACCACCB",
	"BCCCAACCCB",
	"BCCACCACCB",
	"BCCCCCCCCB",
	".BCCCCCCB.",
	"..BBBBBB..",
]

var _visual: Sprite2D
var _time: float = 0.0
var _collected: bool = false


func _ready() -> void:
	z_index = 1
	_time = randf() * TAU # cada item começa em um ponto diferente da animação

	_visual = Sprite2D.new()
	_visual.texture = _build_texture(item_type)
	add_child(_visual)

	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _collected:
		return

	_time += delta
	# Flutua suavemente
	_visual.position.y = sin(_time * 3.0) * 1.5

	# A moeda "gira"
	if item_type == ItemType.COIN:
		_visual.scale.x = maxf(absf(cos(_time * 3.0)), 0.2)


func _on_body_entered(body: Node2D) -> void:
	if _collected or not (body is Player):
		return

	var player: Player = body as Player

	match item_type:
		ItemType.COIN:
			player.add_coins(value)
		ItemType.HEALTH:
			# Não gasta o item se a vida já está cheia
			if player.health >= player.max_health:
				return
			player.heal(value)
		ItemType.DOUBLE_JUMP:
			# Em vez de dar pulo extra, o item aumenta a velocidade do jogador.
			player.increase_speed(50.0)

	_collect()


func _collect() -> void:
	_collected = true
	set_deferred("monitoring", false)

	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(_visual, "position:y", _visual.position.y - 10.0, 0.25)
	tween.tween_property(_visual, "modulate:a", 0.0, 0.25)
	tween.chain().tween_callback(queue_free)


func _build_texture(kind: ItemType) -> Texture2D:
	if kind == ItemType.COIN:
		return Visuals.build_coin_texture()
	if kind == ItemType.HEALTH:
		return Visuals.build_heart_texture()
	return _pattern_to_texture(JUMP_PIXELS, PALETTE)


static func _pattern_to_texture(pixels: Array, palette: Dictionary) -> Texture2D:
	var img: Image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in pixels.size():
		var row: String = pixels[y]
		for x in int(row.length()):
			var key: String = row[x]
			if key == ".":
				continue
			img.set_pixel(x, y, palette[key])
	return ImageTexture.create_from_image(img)
