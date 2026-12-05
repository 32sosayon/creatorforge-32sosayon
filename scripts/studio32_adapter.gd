extends HTTPRequest
## Cliente Godot de Studio 32 para proyectos de escritorio en el mismo equipo.
## No descubre ni publica servicios. El puerto lo indica el usuario.
signal studio_respuesta(texto: String, ok: bool)

var _ocupado := false

func _ready() -> void:
	timeout = 65.0
	max_redirects = 0
	body_size_limit = 24_000
	request_completed.connect(_terminado)

func preguntar(puerto: int, entrada: String) -> Error:
	if _ocupado:
		return ERR_BUSY
	var t := entrada.strip_edges()
	if puerto < 1024 or puerto > 65535 or t.length() < 1 or t.length() > 700:
		return ERR_INVALID_PARAMETER
	var local := "http://127.0.0.1:%d" % puerto
	_ocupado = true
	var resultado := request(local + "/studio32/v1/chat", ["Content-Type: application/json", "Origin: " + local], HTTPClient.METHOD_POST, JSON.stringify({"text": t}))
	if resultado != OK:
		_ocupado = false
	return resultado

func _terminado(resultado: int, codigo: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	_ocupado = false
	if resultado != HTTPRequest.RESULT_SUCCESS or codigo != 200:
		studio_respuesta.emit("Studio local no respondió.", false)
		return
	var r: Variant = JSON.parse_string(body.get_string_from_utf8())
	if r is Dictionary and r.get("ok") == true and r.get("message") is String:
		studio_respuesta.emit(r["message"], true)
	else:
		studio_respuesta.emit("Studio local devolvió una respuesta inválida.", false)
