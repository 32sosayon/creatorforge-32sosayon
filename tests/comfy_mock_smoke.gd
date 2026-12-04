extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var studio = load("res://main.tscn").instantiate()
	root.add_child(studio)
	await process_frame
	studio._show_image_dialog()
	var port := OS.get_environment("COMFY_MOCK_PORT")
	studio.comfy_origin.text = "http://127.0.0.1:" + port
	studio.comfy_workflow.text = OS.get_environment("COMFY_MOCK_FLOW")
	studio.comfy_node.text = "6"
	studio.comfy_prompt.text = "Prueba sintética: neón azul"
	var adapter: Node = studio.comfy
	for rejected in ["https://127.0.0.1:8188", "http://localhost.example:8188", "http://192.168.0.3:8188", "http://localhost:8188/prompt", "http://localhost:99999"]:
		if adapter.local_origin(rejected) != "":
			push_error("Aceptó URI no permitida")
			quit(1)
			return
	if not adapter.validated_workflow({"6":{"class_type":"CustomAPI", "inputs":{"text":"seed"}}}, "6", "test").is_empty():
		push_error("Aceptó nodo no permitido")
		quit(1)
		return
	studio.comfy_button.pressed.emit()
	var deadline := Time.get_ticks_msec() + 10000
	while studio.comfy.busy and Time.get_ticks_msec() < deadline:
		await create_timer(0.03).timeout
	if studio.comfy_view.texture == null or not studio.status.text.begins_with("PNG de ComfyUI guardado: "):
		push_error("No llegó vista previa: " + studio.status.text)
		quit(1)
		return
	var saved: String = studio.status.text.trim_prefix("PNG de ComfyUI guardado: ")
	if not FileAccess.file_exists(saved):
		push_error("No se guardó el PNG")
		quit(1)
		return
	print("PASS: entrada real del Studio → HTTP /prompt, /history, /view → textura y PNG aislado.")
	quit()
