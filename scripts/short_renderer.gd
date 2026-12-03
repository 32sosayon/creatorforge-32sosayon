extends Node2D

const FALLBACK := [
	{"seconds": 3, "kicker": "32SOSAYON", "title": "Crea un proyecto en CreatorForge", "narration": "El storyboard aparecerá aquí."}
]

var shots: Array = []
var elapsed := 0.0
var frame_count := 0
var active := -1
var background: ColorRect
var accent: ColorRect
var kicker: Label
var title: Label
var narration: Label

func _ready() -> void:
	_build_canvas()
	_load_shots()
	_apply_shot(0)

func _build_canvas() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	background = ColorRect.new()
	background.color = Color("#0b1018")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(background)
	accent = ColorRect.new()
	accent.position = Vector2(54, 165)
	accent.size = Vector2(14, 790)
	canvas.add_child(accent)
	kicker = Label.new()
	kicker.position = Vector2(105, 168)
	kicker.add_theme_font_size_override("font_size", 28)
	canvas.add_child(kicker)
	title = Label.new()
	title.position = Vector2(100, 290)
	title.size = Vector2(540, 350)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 66)
	title.add_theme_color_override("font_color", Color("#f5f8ff"))
	canvas.add_child(title)
	narration = Label.new()
	narration.position = Vector2(105, 770)
	narration.size = Vector2(520, 170)
	narration.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	narration.add_theme_font_size_override("font_size", 30)
	narration.add_theme_color_override("font_color", Color("#c7d4ec"))
	canvas.add_child(narration)

func _load_shots() -> void:
	if FileAccess.file_exists("user://creatorforge/storyboard.json"):
		var file := FileAccess.open("user://creatorforge/storyboard.json", FileAccess.READ)
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		if parsed is Dictionary:
			shots = parsed.get("shots", [])
	if shots.is_empty():
		shots = FALLBACK

func _apply_shot(index: int) -> void:
	active = clampi(index, 0, shots.size() - 1)
	var shot: Dictionary = shots[active]
	var colors := [Color("#101b33"), Color("#25123e"), Color("#102b28"), Color("#302714")]
	background.color = colors[active % colors.size()]
	accent.color = [Color("#70e1c1"), Color("#ff7abf"), Color("#67b9ff"), Color("#f4c95d")][active % 4]
	kicker.text = str(shot.get("kicker", "32SOSAYON")).to_upper()
	title.text = str(shot.get("title", "Sin título"))
	narration.text = str(shot.get("narration", ""))

func _process(delta: float) -> void:
	frame_count += 1
	elapsed += delta
	var remaining := elapsed
	var index := shots.size() - 1
	for i in shots.size():
		remaining -= float(shots[i].get("seconds", 4))
		if remaining < 0.0:
			index = i
			break
	if index != active:
		_apply_shot(index)
	title.position.y = 290.0 + sin(elapsed * 1.8) * 7.0
	var total := 0.0
	for shot in shots:
		total += float(shot.get("seconds", 4))
	# Movie Maker can report a zero delta on some headless/driver combinations.
	# The frame guard keeps exports finite even in that case.
	if elapsed >= total or frame_count >= int(total * 30.0) + 30:
		get_tree().quit()
