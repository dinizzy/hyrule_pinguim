extends Node
## Gerenciador de áudio (Autoload "AudioManager").
## Toca a música de fundo em loop e os efeitos sonoros do jogo.
## Uso em qualquer script:  AudioManager.play_sfx("jump")
##
## Para trocar um som, basta substituir o arquivo correspondente na pasta res://audio/
## (mantendo o mesmo nome) ou editar os caminhos abaixo.

const MUSIC_PATH: String = "res://audio/musica_zelda.wav"

const SFX_PATHS: Dictionary = {
	"jump": "res://audio/jump.wav",
	"coin": "res://audio/coin.wav",
	"hurt": "res://audio/hurt.wav",
	"death": "res://audio/death.wav",
	"heal": "res://audio/heal.wav",
	"powerup": "res://audio/powerup.wav",
}

const MUSIC_VOLUME_DB: float = -9.0
const SFX_VOLUME_DB: float = -3.0
const SFX_VOICES: int = 8 # quantos efeitos podem tocar ao mesmo tempo

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_streams: Dictionary = {}
var _next_voice: int = 0


func _ready() -> void:
	# Continua funcionando mesmo se o jogo for pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = MUSIC_VOLUME_DB
	_music_player.stream = load(MUSIC_PATH)
	# Garante o loop: quando a música termina, começa de novo
	_music_player.finished.connect(_music_player.play)
	add_child(_music_player)

	for i in SFX_VOICES:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.volume_db = SFX_VOLUME_DB
		add_child(p)
		_sfx_players.append(p)

	for sfx_name: String in SFX_PATHS:
		_sfx_streams[sfx_name] = load(SFX_PATHS[sfx_name])

	play_music()


func play_music() -> void:
	# Se já está tocando, não reinicia
	if not _music_player.playing:
		_music_player.play()


func stop_music() -> void:
	_music_player.stop()


func play_sfx(sfx_name: String) -> void:
	if not _sfx_streams.has(sfx_name):
		push_warning("AudioManager: efeito sonoro desconhecido '%s'" % sfx_name)
		return

	# Reveza entre as "vozes" para os sons poderem se sobrepor
	var p: AudioStreamPlayer = _sfx_players[_next_voice]
	_next_voice = (_next_voice + 1) % _sfx_players.size()
	p.stream = _sfx_streams[sfx_name]
	p.play()
