class_name Player extends CharacterBody2D


var SPEED: float = 100.0
## Bônus de velocidade aplicado por itens especiais (ex.: o antigo item de pulo virou impulso).
var speed_boost: float = 0.0
const JUMP_VELOCITY: float = -300.0
const 	ANIMATION_IDLE: String = "idle"
const ANIMATION_WALK: String = "walk"
const ANIMATION_JUMP: String = "jump"
const MAX_JUMP_COUNT: int = 2

signal health_changed(current_health: int, max_health: int)
signal died
signal victory
# --- Itens coletáveis e HUD ---
signal coins_changed(total_coins: int)
signal score_changed(total_score: int)

@export var max_health: int = 20.0
## Se true, o jogador só consegue pular duas vezes depois de pegar o item de pulo extra.
## (false = mantém o pulo duplo que já existia desde o começo)
@export var double_jump_requires_item: bool = false

@onready var animated: AnimatedSprite2D = %AnimatedSprite2D

var _jump_count: int = 0
var health: int
var _is_dead: bool = false
var _is_victory: bool = false

const COIN_SCORE: int = 10

# Se o jogador cair abaixo dessa altura (buraco), ele morre.
const FALL_DEATH_Y: float = 260.0
# Tempo entre a morte e o reinício da fase.
const RESTART_DELAY: float = 2.0

var coins: int = 0
var score: int = 0
var extra_jump_time_left: float = 0.0

func _ready() -> void:
	health = max_health
	health_changed.emit(health, max_health)
	victory.connect(_on_victory)
	AudioManager.play_music() # garante a música de fundo ao (re)iniciar a fase

func _physics_process(delta: float) -> void:
	
	if _is_dead:
		return

	# Caiu em um buraco: morre
	if global_position.y > FALL_DEATH_Y:
		health = 0
		health_changed.emit(health, max_health)
		die()
		return
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		_jump_count = 0
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and (is_on_floor() or _jump_count < _get_max_jumps()):
		velocity.y = JUMP_VELOCITY
		_jump_count += 1
		AudioManager.play_sfx("jump")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * (SPEED + speed_boost)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED + speed_boost)

	_update_animations(direction)
	move_and_slide()
	
func _update_animations(direction: float) -> void:
	if not is_on_floor():
		animated.play(ANIMATION_JUMP)
		animated.flip_h = direction < 0
	else:
		if direction != 0:
			animated.play(ANIMATION_WALK)
			animated.flip_h = direction < 0
		else:
			animated.play(ANIMATION_IDLE)

func take_damage(amount: int) -> void:
	if _is_dead or amount <=0:
		return

	health = maxi(health - amount, 0)
	health_changed.emit(health, max_health)

	print("Vida atual: ", health)

	if health == 0:
		die()
	else:
		AudioManager.play_sfx("hurt")

func heal(amount: int) -> void:
	if _is_dead or amount <= 0:
		return

	health = mini(health + amount, max_health)
	health_changed.emit(health, max_health)
	AudioManager.play_sfx("heal")

func die() -> void:
	if _is_dead:
		
		return

	_is_dead = true
	velocity = Vector2.ZERO
	died.emit()
	print("Game Over")

	AudioManager.stop_music()
	AudioManager.play_sfx("death")
	_show_game_over()
	
	hide()

	# Reinicia a fase depois de um tempinho
	await get_tree().create_timer(RESTART_DELAY).timeout
	get_tree().reload_current_scene()
	


func _show_game_over() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10
	var label: Label = Label.new()
	label.text = "GAME OVER"
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(1, 0.2, 0.2))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	layer.add_child(label)
	add_child(layer)


func _on_victory() -> void:
	if _is_victory or _is_dead:
		return
	_is_victory = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	_show_victory()


func trigger_victory() -> void:
	if _is_victory or _is_dead:
		return
	victory.emit()


func _show_victory() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 10

	# Fundo preto cobrindo toda a tela.
	var background: ColorRect = ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(background)

	# Mensagem acima e botão abaixo, ambos centralizados.
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.add_child(center)

	var layout: VBoxContainer = VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 12)
	center.add_child(layout)

	var label: Label = Label.new()
	label.text = "Que a deusa te abençoe"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1, 0.9, 0.6))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 2)
	layout.add_child(label)

	var button: Button = Button.new()
	button.text = "Reiniciar"
	button.custom_minimum_size = Vector2(132, 36)
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.09, 0.04, 1.0)
	style.border_color = Color(0.85, 0.65, 0.25, 1.0)
	style.set_border_width_all(2)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("pressed", style)
	button.pressed.connect(_reiniciar)
	layout.add_child(button)

	add_child(layer)

func _reiniciar() -> void:
	AudioManager.stop_music()
	get_tree().reload_current_scene()


# ---------------------------------------------------------------
# Itens coletáveis e HUD
# ---------------------------------------------------------------

func _process(delta: float) -> void:
	# Contagem regressiva do item de pulo extra
	if extra_jump_time_left > 0.0:
		extra_jump_time_left = maxf(extra_jump_time_left - delta, 0.0)


func add_coins(amount: int = 1) -> void:
	if _is_dead or amount <= 0:
		return

	coins += amount
	score += amount * COIN_SCORE
	coins_changed.emit(coins)
	score_changed.emit(score)
	AudioManager.play_sfx("coin")


func grant_extra_jump(duration: float) -> void:
	if _is_dead or duration <= 0.0:
		return

	# Pegar outro item renova o tempo (não acumula)
	extra_jump_time_left = maxf(extra_jump_time_left, duration)
	AudioManager.play_sfx("powerup")


func increase_speed(amount: float = 50.0) -> void:
	if _is_dead:
		return

	speed_boost = maxi(speed_boost, amount)
	AudioManager.play_sfx("powerup")


func _get_max_jumps() -> int:
	var base_jumps: int = 1 if double_jump_requires_item else MAX_JUMP_COUNT
	var bonus_jump: int = 1 if extra_jump_time_left > 0.0 else 0
	return base_jumps + bonus_jump
