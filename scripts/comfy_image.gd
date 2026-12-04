extends Node
## Explicit loopback-only adapter for a user's existing ComfyUI server.

signal progress(note: String)
const BODY_LIMIT := 8 * 1024 * 1024
const WORKFLOW_LIMIT := 128 * 1024
const BUILTIN_NODES := ["CheckpointLoaderSimple", "CLIPTextEncode", "EmptyLatentImage", "KSampler", "VAEDecode", "SaveImage"]

var request: HTTPRequest
var busy := false

func _ready() -> void:
	request = HTTPRequest.new()
	request.max_redirects = 0
	request.timeout = 10
	request.body_size_limit = BODY_LIMIT
	add_child(request)

static func local_origin(raw: String) -> String:
	var re := RegEx.create_from_string("^http://(?:127\\.0\\.0\\.1|localhost):([1-9][0-9]{0,4})/?$")
	var match_result := re.search(raw.strip_edges())
	if match_result == null or int(match_result.get_string(1)) > 65535:
		return ""
	# Use numeric loopback even if the UI says localhost.
	return "http://127.0.0.1:" + match_result.get_string(1)

static func validated_workflow(raw: Variant, positive: String, text: String) -> Dictionary:
	if not raw is Dictionary or raw.size() > 24 or not raw.has(positive):
		return {}
	var flow: Dictionary = raw.duplicate(true)
	var saves := 0
	for id in flow:
		var node: Variant = flow[id]
		if not node is Dictionary or str(node.get("class_type", "")) not in BUILTIN_NODES or not node.get("inputs") is Dictionary:
			return {}
		if node.class_type == "SaveImage":
			saves += 1
			node.inputs.filename_prefix = "creatorforge"
		if node.class_type == "EmptyLatentImage":
			for key in ["width", "height"]:
				var dimension: Variant = node.inputs.get(key)
				if not (dimension is int or dimension is float) or dimension < 64 or dimension > 1536:
					return {}
			if node.inputs.get("batch_size") != 1:
				return {}
		if node.class_type == "KSampler":
			var steps: Variant = node.inputs.get("steps")
			if not (steps is int or steps is float) or steps < 1 or steps > 50:
				return {}
	if saves != 1 or flow[positive].class_type != "CLIPTextEncode" or not flow[positive].inputs.get("text") is String:
		return {}
	flow[positive].inputs.text = text
	return flow

func _call(url: String, method := HTTPClient.METHOD_GET, data := {}) -> Dictionary:
	var payload := JSON.stringify(data) if method == HTTPClient.METHOD_POST else ""
	var code := request.request(url, ["Content-Type: application/json"], method, payload)
	if code != OK:
		return {"error": "No se pudo iniciar la conexión con ComfyUI."}
	var result_values: Array = await request.request_completed
	if result_values[0] != HTTPRequest.RESULT_SUCCESS:
		return {"error": "ComfyUI no respondió, redirigió o superó el límite de respuesta."}
	if result_values[1] < 200 or result_values[1] >= 300:
		return {"error": "ComfyUI respondió HTTP %s. Revisa el flujo y el checkpoint." % result_values[1]}
	return {"body": result_values[3]}

func generate(origin_raw: String, path: String, positive: String, prompt: String) -> Dictionary:
	if busy:
		return {"error": "Hay una generación local en curso."}
	var origin := local_origin(origin_raw)
	if origin.is_empty():
		return {"error": "Solo se admite un servidor loopback HTTP con puerto (127.0.0.1 o localhost)."}
	if prompt.strip_edges().is_empty() or prompt.length() > 1500:
		return {"error": "Escribe un prompt de hasta 1500 caracteres."}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > WORKFLOW_LIMIT:
		return {"error": "Selecciona el JSON API local de ComfyUI (máximo 128 KiB)."}
	var flow := validated_workflow(JSON.parse_string(file.get_as_text()), positive, prompt)
	if flow.is_empty():
		return {"error": "Flujo API no compatible. Usa SD estándar, un SaveImage y el identificador correcto de CLIPTextEncode."}
	busy = true
	var result := await _generate(origin, flow)
	busy = false
	return result

func _generate(origin: String, flow: Dictionary) -> Dictionary:
	progress.emit("Enviando el prompt a tu ComfyUI local…")
	var sent := await _call(origin + "/prompt", HTTPClient.METHOD_POST, {"prompt": flow})
	if sent.has("error"):
		return sent
	var ticket: Variant = JSON.parse_string(sent.body.get_string_from_utf8())
	var id := str(ticket.get("prompt_id", "")) if ticket is Dictionary else ""
	var id_check := RegEx.create_from_string("^[A-Fa-f0-9-]{32,40}$")
	if id_check.search(id) == null:
		return {"error": "ComfyUI no devolvió un identificador de trabajo válido."}
	var deadline := Time.get_ticks_msec() + 180000
	progress.emit("ComfyUI está generando. La ventana sigue disponible…")
	while Time.get_ticks_msec() < deadline:
		var response := await _call(origin + "/history/" + id)
		if response.has("error"):
			return response
		var history: Variant = JSON.parse_string(response.body.get_string_from_utf8())
		if history is Dictionary and history.has(id) and history[id] is Dictionary:
			var entry: Dictionary = history[id]
			var states: Variant = entry.get("status", {})
			if states is Dictionary and states.get("status_str") == "error":
				return {"error": "El motor de ComfyUI reportó un error. Revisa su consola local."}
			if entry.get("outputs") is Dictionary:
				for item in entry.outputs.values():
					if not item is Dictionary or not item.get("images") is Array:
						continue
					for ref in item.images:
						if ref is Dictionary and str(ref.get("type", "")) == "output":
							return await _image(origin, ref)
			if states is Dictionary and states.get("completed") == true:
				return {"error": "El flujo terminó sin una imagen PNG guardada."}
		await get_tree().create_timer(1.0).timeout
	return {"error": "No llegó una imagen en 3 minutos. Revisa la cola local; no se guardó una plantilla."}

func _image(origin: String, ref: Dictionary) -> Dictionary:
	var filename := str(ref.get("filename", ""))
	var folder := str(ref.get("subfolder", ""))
	var names := RegEx.create_from_string("^[A-Za-z0-9_-]{1,115}\\.png$")
	if names.search(filename) == null or not folder.is_empty():
		return {"error": "El PNG no está en la carpeta normal de salidas de ComfyUI."}
	var result := await _call(origin + "/view?type=output&filename=" + filename.uri_encode())
	if result.has("error"):
		return result
	var png: PackedByteArray = result.body
	if png.size() < 24 or png.slice(0, 8) != PackedByteArray([137,80,78,71,13,10,26,10]) or png.slice(12, 16).get_string_from_ascii() != "IHDR":
		return {"error": "El servidor no entregó un PNG válido."}
	for offset in [16, 20]:
		var dim := (int(png[offset]) << 24) | (int(png[offset+1]) << 16) | (int(png[offset+2]) << 8) | int(png[offset+3])
		if dim < 1 or dim > 1536:
			return {"error": "El PNG supera los límites de vista previa."}
	var image := Image.new()
	if image.load_png_from_buffer(png) != OK:
		return {"error": "No se pudo decodificar el PNG generado."}
	return {"image": image}
