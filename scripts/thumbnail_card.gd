class_name ThumbnailCard
extends Control

var headline := "Título de tu video"
var eyebrow := "32SOSAYON / ORIGINAL"
var accent := Color("#70e1c1")

func _ready() -> void:
	queue_redraw()

func set_content(next_headline: String, next_eyebrow: String, next_accent: Color) -> void:
	headline = next_headline
	eyebrow = next_eyebrow
	accent = next_accent
	queue_redraw()

func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	draw_rect(area, Color("#101723"))
	draw_circle(Vector2(size.x * 0.83, size.y * 0.22), size.y * 0.30, Color(accent, 0.25))
	draw_circle(Vector2(size.x * 0.73, size.y * 0.82), size.y * 0.42, Color("#7c4dff", 0.20))
	draw_rect(Rect2(58, 76, 16, size.y - 152), accent)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(112, 132), eyebrow.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#c7d4ec"))
	var words := headline.to_upper().split(" ")
	var lines: Array[String] = []
	var line := ""
	for word in words:
		var attempt := word if line.is_empty() else line + " " + word
		if font.get_string_size(attempt, HORIZONTAL_ALIGNMENT_LEFT, -1, 70).x > size.x - 180 and not line.is_empty():
			lines.append(line)
			line = word
		else:
			line = attempt
	if not line.is_empty():
		lines.append(line)
	for index in mini(lines.size(), 3):
		draw_string(font, Vector2(112, 270 + index * 88), lines[index], HORIZONTAL_ALIGNMENT_LEFT, -1, 70, Color("#f7fbff"))
	draw_string(font, Vector2(112, size.y - 80), "IDEA · PRUEBA · RESULTADO", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, accent)

