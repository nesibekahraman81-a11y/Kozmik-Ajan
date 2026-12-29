# Autoload: ses efektleri ve arka plan müziği.
extends Node

const MENU_MUSIC := preload("res://Assets/Sound/Music/sessiz_evren.ogg")
const GAME_MUSIC := preload("res://Assets/Sound/Music/kozmik_yolculuk.ogg")
const BOSS_MUSIC := preload("res://Assets/Sound/Music/ayna_savasi.ogg")

var music_enabled := true

@onready var music: AudioStreamPlayer = $Music
@onready var jump_sfx: AudioStreamPlayer = $JumpSfx
@onready var coin_pickup_sfx: AudioStreamPlayer = $CoinPickup
@onready var death_sfx: AudioStreamPlayer = $DeathSfx
@onready var respawn_sfx: AudioStreamPlayer = $RespawnSfx
@onready var level_complete_sfx: AudioStreamPlayer = $LevelCompleteSfx
@onready var stomp_sfx: AudioStreamPlayer = $StompSfx
@onready var checkpoint_sfx: AudioStreamPlayer = $CheckpointSfx
@onready var time_slow_sfx: AudioStreamPlayer = $TimeSlowSfx
@onready var time_resume_sfx: AudioStreamPlayer = $TimeResumeSfx
@onready var ui_click_sfx: AudioStreamPlayer = $UiClickSfx
@onready var land_sfx: AudioStreamPlayer = $LandSfx
@onready var shoot_sfx: AudioStreamPlayer = $ShootSfx
@onready var hit_sfx: AudioStreamPlayer = $HitSfx
@onready var aryl_dash_sfx: AudioStreamPlayer = $ArylDashSfx
@onready var aryl_charge_sfx: AudioStreamPlayer = $ArylChargeSfx
@onready var aryl_shards_sfx: AudioStreamPlayer = $ArylShardsSfx
@onready var aryl_appear_sfx: AudioStreamPlayer = $ArylAppearSfx
@onready var aryl_defeat_sfx: AudioStreamPlayer = $ArylDefeatSfx
@onready var talk_lyra_sfx: AudioStreamPlayer = $TalkLyraSfx
@onready var talk_aryl_sfx: AudioStreamPlayer = $TalkArylSfx


func play_music(stream: AudioStream) -> void:
	if music.stream == stream and music.playing:
		return
	music.stream = stream
	music.play()


func play_talk(is_aryl: bool) -> void:
	(talk_aryl_sfx if is_aryl else talk_lyra_sfx).play()


func toggle_music() -> void:
	music_enabled = not music_enabled
	music.volume_db = -11.0 if music_enabled else -80.0


# Zaman yavaşlayınca müzik de ağırlaşır.
func set_time_slow(active: bool) -> void:
	(time_slow_sfx if active else time_resume_sfx).play()
	create_tween().tween_property(music, "pitch_scale", 0.72 if active else 1.0, 0.2)
