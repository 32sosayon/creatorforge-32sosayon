extends Control

const CardScript = preload("res://scripts/thumbnail_card.gd")
const Studio32 = preload("res://scripts/studio32_adapter.gd")
const ComfyImage = preload("res://scripts/comfy_image.gd")
const SAVE_PATH := "user://creatorforge/storyboard.json"
const ACCENTS := [Color("#70e1c1"), Color("#67b9ff"), Color("#ff7abf"), Color("#f4c95d")]

var topic_input: LineEdit
var game_input: LineEdit
var reference_input: LineEdit
var gameplay_input: LineEdit
var insight_input: TextEdit
var format_select: OptionButton
var output: TextEdit
var status: Label
var endpoint_input: LineEdit
var model_input: LineEdit
var thumbnail_view: TextureRect
var thumbnail_viewport: SubViewport
var card: CardScript
var studio32_port: SpinBox
var studio32_client: HTTPRequest
var http: HTTPRequest
var comfy: Node
var comfy_origin: LineEdit
var comfy_workflow: LineEdit
var comfy_node: LineEdit
var comfy_prompt: LineEdit
var comfy_view: TextureRect
var comfy_button: Button
var comfy_status: Label
var latest_project: Dictionary = {}

func _ready() -> void:
	_build_ui()
	_load_project()
	comfy = ComfyImage.new()
	add_child(comfy)
	comfy.progress.connect(_set_comfy_status)

func _panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#151d2a")
	style.border_color = Color("#2d3b50")
	style.set_border_width_all(1)
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 16
	style.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _label(text_value: String, size_value := 15) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", size_value)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(text_value: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 42
	button.pressed.connect(callback)
	return button

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0b1018")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 24)
	root.add_theme_constant_override("margin_right", 24)
	root.add_theme_constant_override("margin_top", 20)
	root.add_theme_constant_override("margin_bottom", 20)
	add_child(root)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	root.add_child(layout)

	var header := _label("CREATORFORGE  /  32SOSAYON", 28)
	header.add_theme_color_override("font_color", Color("#70e1c1"))
	layout.add_child(header)
	var sub := _label("Estudio local para planear, crear portada PNG y renderizar Shorts. Tú revisas antes de publicar.", 14)
	sub.add_theme_color_override("font_color", Color("#aab8ce"))
	layout.add_child(sub)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 14)
	layout.add_child(columns)

	var planner_panel := _panel()
	planner_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	planner_panel.size_flags_stretch_ratio = 1.1
	columns.add_child(planner_panel)
	var planner := VBoxContainer.new()
	planner.add_theme_constant_override("separation", 9)
	planner_panel.add_child(planner)
	planner.add_child(_label("1. BRIEF DE CONTENIDO", 18))
	planner.add_child(_label("Tema o prueba real", 13))
	topic_input = LineEdit.new()
	topic_input.placeholder_text = "Ej.: probé IA local en mi portátil"
	planner.add_child(topic_input)
	planner.add_child(_label("Juego o proyecto", 13))
	game_input = LineEdit.new()
	game_input.placeholder_text = "Ej.: Minecraft, Godot o juego propio"
	planner.add_child(game_input)
	planner.add_child(_label("Enlace público de referencia (opcional)", 13))
	reference_input = LineEdit.new()
	reference_input.placeholder_text = "https://youtube.com/... o página del juego"
	planner.add_child(reference_input)
	planner.add_child(_label("Archivo de gameplay (opcional)", 13))
	gameplay_input = LineEdit.new()
	gameplay_input.placeholder_text = "Ruta local: /home/usuario/Videos/gameplay.mp4"
	planner.add_child(gameplay_input)
	planner.add_child(_label("Formato", 13))
	format_select = OptionButton.new()
	format_select.add_item("Short vertical · 30 s")
	format_select.add_item("Short vertical · 45 s")
	format_select.add_item("Video normal · 8 min")
	planner.add_child(format_select)
	planner.add_child(_label("Tu aporte original / resultado", 13))
	insight_input = TextEdit.new()
	insight_input.custom_minimum_size = Vector2(0, 90)
	insight_input.placeholder_text = "Qué salió mal, qué aprendiste o qué mostrarás de tu propio gameplay."
	planner.add_child(insight_input)
	planner.add_child(_button("Crear storyboard y portada", _create_storyboard))
	planner.add_child(_button("Guardar proyecto local", _save_project))

	var preview_panel := _panel()
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(preview_panel)
	var preview := VBoxContainer.new()
	preview.add_theme_constant_override("separation", 9)
	preview_panel.add_child(preview)
	preview.add_child(_label("2. PORTADA PROCEDURAL", 18))
	thumbnail_viewport = SubViewport.new()
	thumbnail_viewport.size = Vector2i(1280, 720)
	thumbnail_viewport.transparent_bg = false
	thumbnail_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(thumbnail_viewport)
	card = CardScript.new()
	card.size = Vector2(1280, 720)
	thumbnail_viewport.add_child(card)
	thumbnail_view = TextureRect.new()
	thumbnail_view.texture = thumbnail_viewport.get_texture()
	thumbnail_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumbnail_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	thumbnail_view.custom_minimum_size = Vector2(0, 220)
	thumbnail_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview.add_child(thumbnail_view)
	preview.add_child(_button("Exportar portada PNG", _export_thumbnail))
	preview.add_child(_label("Plantilla dibujada en Godot, independiente de Imagen IA.", 12))
	preview.add_child(_button("Imagen IA · ComfyUI local", _show_image_dialog))

	var output_panel := _panel()
	output_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(output_panel)
	var results := VBoxContainer.new()
	results.add_theme_constant_override("separation", 9)
	output_panel.add_child(results)
	results.add_child(_label("3. PAQUETE PARA YOUTUBE", 18))
	output = TextEdit.new()
	output.editable = false
	output.size_flags_vertical = Control.SIZE_EXPAND_FILL
	output.custom_minimum_size = Vector2(0, 260)
	results.add_child(output)
	results.add_child(_button("Exportar paquete Markdown", _export_markdown))
	results.add_child(_button("Mejorar el gancho con GPT/IA", _ask_ollama))
	if OS.has_feature("linux") or OS.has_feature("windows") or OS.has_feature("macos"):
		results.add_child(_label("Studio 32 local: solo el tema, sin archivos ni enlaces de referencia.", 12))
		var local_row := HBoxContainer.new()
		results.add_child(local_row)
		studio32_port = SpinBox.new()
		studio32_port.min_value = 0
		studio32_port.max_value = 65535
		studio32_port.prefix = "Puerto "
		studio32_port.get_line_edit().tooltip_text = "Escribe el puerto que muestra Studio 32."
		local_row.add_child(studio32_port)
		local_row.add_child(_button("Proponer gancho · Studio 32", _ask_studio32))
		studio32_client = Studio32.new()
		add_child(studio32_client)
		studio32_client.studio_respuesta.connect(_on_studio32_response)

	endpoint_input = LineEdit.new()
	endpoint_input.placeholder_text = "URL HTTPS o /v1/chat/completions local"
	results.add_child(endpoint_input)
	model_input = LineEdit.new()
	model_input.text = "gpt-4o-mini"
	model_input.placeholder_text = "Modelo GPT"
	results.add_child(model_input)
	results.add_child(_label("El backend de Hostinger guarda la clave de OpenAI. La app nunca la guarda. Para Ollama, usa una URL /v1/chat/completions.", 12))
	results.add_child(_label("Android puede llamar a Hostinger desde cualquier red. Para un PC local usa la IP del PC, no 127.0.0.1.", 12))

	status = _label("Listo. La app no publica automáticamente ni promete monetización.", 13)
	status.add_theme_color_override("font_color", Color("#b8c7da"))
	layout.add_child(status)
	http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_ai_response)

func _show_image_dialog() -> void:
	var panel := AcceptDialog.new()
	panel.title = "Imagen IA · solo ComfyUI en este equipo"
	panel.ok_button_text = "Cerrar"
	panel.exclusive = false
	add_child(panel)
	var form := VBoxContainer.new()
	panel.add_child(form)
	form.add_child(_label("Usa tu propio ComfyUI ya instalado. Solo se envía el prompt tras pulsar Generar."))
	comfy_origin = LineEdit.new()
	comfy_origin.text = "http://127.0.0.1:8188"
	form.add_child(comfy_origin)
	comfy_workflow = LineEdit.new()
	comfy_workflow.placeholder_text = "Ruta al workflow en formato API (.json)"
	form.add_child(comfy_workflow)
	comfy_node = LineEdit.new()
	comfy_node.text = "6"
	comfy_node.placeholder_text = "ID del nodo de prompt positivo"
	form.add_child(comfy_node)
	comfy_prompt = LineEdit.new()
	comfy_prompt.text = topic_input.text
	comfy_prompt.placeholder_text = "Descripción de la imagen"
	form.add_child(comfy_prompt)
	comfy_view = TextureRect.new()
	comfy_view.custom_minimum_size = Vector2(360, 200)
	comfy_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	comfy_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	form.add_child(comfy_view)
	comfy_button = _button("Generar y guardar PNG local", _generate_comfy)
	form.add_child(comfy_button)
	comfy_status = _label("En espera de una solicitud local.", 12)
	form.add_child(comfy_status)
	panel.close_requested.connect(panel.queue_free)
	panel.confirmed.connect(panel.queue_free)
	panel.popup_centered(Vector2i(575, 460))

func _set_comfy_status(note: String) -> void:
	status.text = note
	if is_instance_valid(comfy_status):
		comfy_status.text = note

func _generate_comfy() -> void:
	if comfy.busy:
		_set_comfy_status("Ya hay una generación en curso.")
		return
	var button := comfy_button
	var view := comfy_view
	button.disabled = true
	var result: Dictionary = await comfy.generate(comfy_origin.text, comfy_workflow.text, comfy_node.text.strip_edges(), comfy_prompt.text)
	if is_instance_valid(button):
		button.disabled = false
	if result.has("error"):
		_set_comfy_status(result.error)
		return
	var image: Image = result.image
	if is_instance_valid(view):
		view.texture = ImageTexture.create_from_image(image)
	var outdir := "user://creatorforge"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(outdir))
	var path := outdir + "/imagen-ia-%s.png" % Time.get_ticks_usec()
	if image.save_png(path) == OK:
		_set_comfy_status("PNG de ComfyUI guardado: " + ProjectSettings.globalize_path(path))
	else:
		_set_comfy_status("Imagen generada, pero no se pudo guardar el PNG.")

func _project_from_inputs() -> Dictionary:
	var topic := topic_input.text.strip_edges()
	if topic.is_empty():
		topic = "Una prueba real para 32sosayon"
	var original := insight_input.text.strip_edges()
	if original.is_empty():
		original = "Muestra tu prueba, gameplay o configuración real antes de sacar una conclusión."
	var is_short := format_select.selected < 2
	var shots: Array[Dictionary] = [
		{"seconds": 3, "kicker": "GANCHO", "title": topic, "narration": "Muestra el resultado o problema en el primer segundo."},
		{"seconds": 8, "kicker": "PRUEBA REAL", "title": "Así lo hice", "narration": original},
		{"seconds": 8, "kicker": "RESULTADO", "title": "Qué funcionó y qué no", "narration": "Incluye una limitación concreta para que el video sea honesto."},
		{"seconds": 5, "kicker": "32SOSAYON", "title": "¿Qué probarías tú?", "narration": "Cierra con una pregunta específica, no con una promesa vacía."}
	]
	if not is_short:
		shots[1]["seconds"] = 90
		shots[2]["seconds"] = 210
	return {
		"channel": "32sosayon",
		"topic": topic,
		"game": game_input.text.strip_edges(),
		"reference_url": reference_input.text.strip_edges(),
		"gameplay_path": gameplay_input.text.strip_edges(),
		"format": format_select.get_item_text(format_select.selected),
		"original_contribution": original,
		"created_at": Time.get_datetime_string_from_system(),
		"shots": shots,
		"youtube_checks": [
			"¿Incluí una prueba, gameplay, explicación o opinión propia?",
			"¿Tengo derechos sobre clips, música e imágenes?",
			"¿El título y la portada representan el contenido real?",
			"¿Debo divulgar contenido realista generado o alterado por IA en YouTube Studio?"
		]
	}

func _create_storyboard() -> void:
	latest_project = _project_from_inputs()
	var accent: Color = ACCENTS[abs(hash(str(latest_project["topic"]))) % ACCENTS.size()]
	card.set_content(str(latest_project["topic"]), "32SOSAYON / VIDEO ORIGINAL", accent)
	output.text = _to_markdown(latest_project)
	status.text = "Storyboard listo. Revísalo, cambia el texto y guarda antes de renderizar."

func _to_markdown(project: Dictionary) -> String:
	var result := "# %s\n\n" % str(project["topic"])
	result += "**Canal:** 32sosayon  \n**Formato:** %s\n" % str(project["format"])
	result += "**Juego/proyecto:** %s  \n" % str(project.get("game", "No indicado"))
	if not str(project.get("reference_url", "")).is_empty():
		result += "**Referencia:** %s  \n" % str(project["reference_url"])
	if not str(project.get("gameplay_path", "")).is_empty():
		result += "**Gameplay:** %s  \n" % str(project["gameplay_path"])
	result += "\n"
	result += "## Storyboard\n"
	for shot in project["shots"]:
		result += "- **%s · %ss:** %s — %s\n" % [str(shot["kicker"]), str(shot["seconds"]), str(shot["title"]), str(shot["narration"])]
	result += "\n## Revisión antes de publicar\n"
	for item in project["youtube_checks"]:
		result += "- [ ] %s\n" % item
	result += "\n## Nota de IA\nLa IA puede asistir en ideas, guion o visuales, pero la versión final necesita tu revisión, aportación original y derechos de uso.\n"
	return result

func _ensure_project() -> bool:
	if latest_project.is_empty():
		_create_storyboard()
	return not latest_project.is_empty()

func _save_project() -> void:
	if not _ensure_project():
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://creatorforge"))
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(latest_project, "\t"))
	status.text = "Proyecto guardado en user://creatorforge/storyboard.json"

func _load_project() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data: Variant = JSON.parse_string(file.get_as_text())
	if data is Dictionary:
		latest_project = data
		topic_input.text = str(data.get("topic", ""))
		game_input.text = str(data.get("game", ""))
		reference_input.text = str(data.get("reference_url", ""))
		gameplay_input.text = str(data.get("gameplay_path", ""))
		insight_input.text = str(data.get("original_contribution", ""))
		_create_storyboard()
		status.text = "Proyecto local recuperado."

func _export_thumbnail() -> void:
	if not _ensure_project():
		return
	await get_tree().process_frame
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://creatorforge"))
	var path := ProjectSettings.globalize_path("user://creatorforge/portada-32sosayon.png")
	var result := thumbnail_viewport.get_texture().get_image().save_png(path)
	status.text = "Portada PNG guardada: %s" % path if result == OK else "No se pudo exportar la portada."

func _export_markdown() -> void:
	if not _ensure_project():
		return
	var path := ProjectSettings.globalize_path("user://creatorforge/paquete-youtube.md")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(_to_markdown(latest_project))
	status.text = "Paquete Markdown guardado: %s" % path

func _ask_studio32() -> void:
	var topic := topic_input.text.strip_edges()
	if topic.is_empty():
		status.text = "Escribe primero el tema."
		return
	if studio32_port.value < 1024:
		status.text = "Escribe el puerto que muestra Studio 32."
		return
	if topic.length() > 550:
		status.text = "Resume el tema a 550 caracteres o menos."
		return
	var prompt := "Propón un gancho de YouTube en español, veraz, de máximo 18 palabras. Tema: " + topic
	var result: Error = studio32_client.preguntar(int(studio32_port.value), prompt)
	status.text = "Consultando Studio 32 en este equipo…" if result == OK else "Studio 32 está ocupado o no pudo iniciar la consulta."

func _on_studio32_response(texto: String, ok: bool) -> void:
	if not ok:
		status.text = texto
		return
	var answer := texto.strip_edges()
	if answer.is_empty():
		status.text = "Studio 32 no devolvió una propuesta."
		return
	output.text += ("\n\n" if not output.text.is_empty() else "") + "Propuesta Studio 32 (revisar):\n" + answer
	status.text = "Propuesta lista. No se cambió tu tema ni se publicó nada."

func _ask_ollama() -> void:
	if topic_input.text.strip_edges().is_empty():
		status.text = "Escribe primero un tema."
		return
	var url := endpoint_input.text.strip_edges().trim_suffix("/")
	if not url.begins_with("https://") and not url.begins_with("http://"):
		status.text = "Configura primero la URL de tu servidor de texto."
		return
	if not (url.ends_with("/chat/completions") or url.ends_with(".php")):
		url += "/chat/completions"
	var request := {
		"model": model_input.text.strip_edges(),
		"messages": [{"role": "user", "content": "En español, mejora este gancho de YouTube sin clickbait engañoso, máximo 18 palabras: " + topic_input.text}],
		"temperature": 0.7,
		"max_tokens": 80
	}
	var error := http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, JSON.stringify(request))
	status.text = "Consultando IA local…" if error == OK else "No se pudo conectar. En Android usa la IP de tu PC, no 127.0.0.1."

func _on_ai_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code < 200 or response_code >= 300:
		status.text = "La IA local no respondió. La app sigue funcionando sin IA."
		return
	var data: Variant = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary:
		status.text = "Respuesta de IA no válida."
		return
	var choices: Array = data.get("choices", [])
	if choices.is_empty():
		status.text = "La IA no devolvió una propuesta."
		return
	var message: Dictionary = choices[0].get("message", {})
	var hook := str(message.get("content", "")).strip_edges()
	if not hook.is_empty():
		topic_input.text = hook
		_create_storyboard()
		status.text = "Gancho actualizado; revísalo antes de usarlo."
