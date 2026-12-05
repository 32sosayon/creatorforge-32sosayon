# CreatorForge Studio · 32sosayon

Aplicación Godot local-first para convertir una idea en un paquete de producción para YouTube: storyboard, portada PNG, guion Markdown y Short renderizable.

Está inspirada en herramientas creadas con Godot como GoZen, y en flujos de ComfyUI/Ollama locales, pero no copia código ni recursos de esos proyectos.

## Qué hace hoy

- Crea un storyboard con gancho, prueba, resultado y cierre.
- Organiza videos de juegos: juego, enlace público de referencia y gameplay local.
- Genera una portada procedural PNG original desde la app, separada del generador IA.
- Usa un ComfyUI propio en loopback para enviar un prompt y obtener un PNG generado de verdad.
- Guarda un proyecto local y exporta el paquete Markdown.
- Se conecta opcionalmente a Ollama, GPT en Hostinger o cualquier servidor compatible OpenAI para mejorar un gancho.
- En PC, renderiza el storyboard como Short vertical de Godot.
- Incluye checklist de originalidad, derechos y divulgación de IA para YouTube.

## Plataforma

| Plataforma | Estado |
| --- | --- |
| Linux / PC | Editor, IA local, portada y render de Short |
| Android | Editor, storyboard, portada PNG y conexión opcional a una PC local |
| Windows / macOS | Proyecto Godot compatible; el render requiere Godot y opcionalmente FFmpeg |

El teléfono no intenta ejecutar modelos grandes de imagen o video. La integración de imagen de esta edición solo conecta ComfyUI en el mismo dispositivo por loopback; no abre puertos ni introduce conexiones a la LAN.

## Flujo recomendado para videos de juegos

1. Escribe el juego o proyecto.
2. Añade una idea concreta y tu resultado real.
3. Si quieres, añade un enlace público de referencia; no hace falta vincular tu cuenta
   de YouTube en esta primera versión.
4. Indica dónde está tu gameplay grabado con OBS.
5. Genera el storyboard, la portada y el paquete Markdown.
6. Revisa derechos, música, clips y contenido generado antes de publicar.

La aplicación no copia juegos ni videos de terceros. Los enlaces solo documentan
referencias públicas.

## GPT mediante Hostinger

Se incluye `backend/hostinger-gpt/index.php`, un proxy PHP para Hostinger. Sube
ese archivo a tu hosting, configura `OPENAI_API_KEY` como secreto privado del
servidor y usa la URL HTTPS del endpoint en CreatorForge. La clave nunca entra
en GitHub ni en Android. Consulta `backend/hostinger-gpt/README.md`.

También se incluye `backend/hostinger-gpt/assistant.php` y su `openapi.yaml`
para conectar una Custom GPT Action con la llamada de voz de ChatGPT. Permite
consultar estado, crear briefs de juegos y dejar tareas para revisión manual;
no ejecuta comandos peligrosos ni controla el servidor sin autorización.

## Ejecutar en Linux

```bash
godot --path .
```

Render de Short en PC:

```bash
./scripts/render_short.sh
```

El proyecto se guarda en `user://creatorforge/`. En Linux normalmente corresponde a:

```text
~/.local/share/godot/app_userdata/CreatorForge Studio/creatorforge/
```

Instala FFmpeg si quieres convertir el AVI de Godot a MP4.

## Imagen IA mediante ComfyUI local (Linux/PC)

1. Inicia tu ComfyUI ya instalado y mantenlo escuchando solo en loopback (por defecto, puerto 8188).
2. Abre en ComfyUI un flujo estándar de Stable Diffusion con tu propio checkpoint. Exporta el **formato API**, no el JSON visual del editor. Esta primera versión admite los nodos base de un flujo simple: `CheckpointLoaderSimple`, `CLIPTextEncode`, `EmptyLatentImage`, `KSampler`, `VAEDecode` y un solo `SaveImage`; no admite nodos personalizados, CDN, imágenes de referencia ni lotes. Usa un máximo de 50 pasos y hasta 1536 px por lado.
3. En CreatorForge abre **Imagen IA · ComfyUI local**, pega la ruta al archivo API, indica el ID de su `CLIPTextEncode` positivo (6 es solo un ejemplo) y escribe el prompt.
4. Al pulsar **Generar y guardar PNG local**, CreatorForge envía el flujo solo a `127.0.0.1`. Consulta el historial y pide el PNG normal de salida con guardado local en `user://creatorforge/`. El botón **Exportar portada PNG** sigue exportando únicamente la plantilla de Godot.

No se instala ComfyUI, modelos, claves ni un endpoint de 32sosayon. Para texto, configura tu servidor compatible con `/v1/chat/completions` y su ID de modelo, o una URL PHP explícita; no se enviará contenido hasta pulsar el botón correspondiente. Una LoRA de texto no es un generador de imagen.

Prueba reproducible con PNG simulado, sin un checkpoint: `godot --headless --editor --import --quit && python3 tests/comfy_mock_smoke.py`.

## Android

Abre el proyecto en Godot y crea un preset Android. No se verificó ComfyUI en Android; el botón exige un servicio en el mismo dispositivo. La integración de texto configurada aparte requiere el permiso **Internet**.

No expongas Ollama o ComfyUI directamente a Internet. Usa una red confiable o VPN y autenticación delante del servicio si sales de la LAN.

## IA y YouTube

CreatorForge no publica automáticamente ni usa técnicas para evadir políticas. La IA asiste la preproducción; debes revisar cada pieza, aportar experiencia o material propio, tener derechos de uso y marcar contenido realista sintético/alterado cuando corresponda.

- https://support.google.com/youtube/answer/1311392
- https://support.google.com/youtube/answer/14328491

## Próximas integraciones

- Importación de gameplay y montaje mediante FFmpeg en PC.
- Subtítulos y análisis de ritmo con revisión manual.
- Export presets oficiales para Android.

## Licencia

MIT.

### Studio 32 local (opcional)

En CreatorForge de escritorio, abre Studio 32 e introduce su puerto en **Paquete para YouTube**. **Proponer gancho · Studio 32** envía solo el tema a `127.0.0.1`, no los archivos de gameplay ni la referencia. La sugerencia queda para revisar; no sustituye el tema ni publica. No usa la opción de Android ni necesita un proveedor externo.
