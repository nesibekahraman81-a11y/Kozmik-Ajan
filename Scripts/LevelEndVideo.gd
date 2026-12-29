# Bölüm geçiş videosu. Video açılmaz ya da takılırsa oyunu bekletmeden devam eder.
extends CanvasLayer

signal playback_completed

@onready var video_player: VideoStreamPlayer = $Letterbox/VideoStreamPlayer
var finished_once := false
var playback_started := false
var previous_position := 0.0
var stalled_seconds := 0.0
var elapsed_seconds := 0.0
const STALL_TIMEOUT := 5.0
const PLAYBACK_TIMEOUT := 15.0

func _ready() -> void:
	video_player.finished.connect(_on_video_finished)
	# Yeni bölüm yüklenene kadar ekran siyah kalır.
	get_tree().scene_changed.connect(_on_scene_changed)
	set_process(false)

func play_video(video: VideoStream) -> void:
	if playback_started:
		return
	playback_started = true
	set_process(true)
	if video == null:
		_fail_video.call_deferred("Video kaynağı bulunamadı; bölüm geçişi sürdürülüyor.")
		return
	video_player.stream = video
	video_player.loop = false
	video_player.play()

func _process(delta: float) -> void:
	if finished_once:
		return
	elapsed_seconds += delta
	var position_now := video_player.stream_position
	if position_now > previous_position:
		stalled_seconds = 0.0
	else:
		stalled_seconds += delta
	previous_position = position_now
	# VideoStreamPlayer hata sinyali vermediği için ilerleme burada izlenir.
	if stalled_seconds >= STALL_TIMEOUT or elapsed_seconds >= PLAYBACK_TIMEOUT:
		_fail_video("Video başlatılamadı veya oynatma takıldı; bölüm geçişi sürdürülüyor.")

func _fail_video(message: String) -> void:
	push_warning(message)
	_on_video_finished()

func _on_video_finished() -> void:
	if finished_once:
		return
	finished_once = true
	set_process(false)
	video_player.stop()
	video_player.hide()
	playback_completed.emit()

func _on_scene_changed() -> void:
	queue_free()
