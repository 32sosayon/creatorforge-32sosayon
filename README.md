# CreatorForge Studio · 32sosayon

Aplicación Godot local-first para convertir una idea en un paquete de producción para YouTube: storyboard, portada PNG, guion Markdown y Short renderizable.

Está inspirada en herramientas creadas con Godot como GoZen, y en flujos de ComfyUI/Ollama locales, pero no copia código ni recursos de esos proyectos.

## Qué hace hoy

- Crea un storyboard con gancho, prueba, resultado y cierre.
- Genera una portada PNG original desde la app.
- Guarda un proyecto local y exporta el paquete Markdown.
- Se conecta opcionalmente a Ollama o a un servidor compatible OpenAI para mejorar un gancho.
- En PC, renderiza el storyboard como Short vertical de Godot.
- Incluye checklist de originalidad, derechos y divulgación de IA para YouTube.

## Plataforma

| Plataforma | Estado |
| --- | --- |
| Linux / PC | Editor, IA local, portada y render de Short |
| Android | Editor, storyboard, portada PNG y conexión opcional a una PC local |
| Windows / macOS | Proyecto Godot compatible; el render requiere Godot y opcionalmente FFmpeg |

El teléfono no intenta ejecutar modelos grandes de imagen o video. Para IA visual pesada, conecta desde Android un PC propio con ComfyUI/Ollama a través de tu red local o VPN confiable.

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

## Android

Abre el proyecto en Godot, crea un preset Android y habilita el permiso **Internet** si vas a conectar Ollama o ComfyUI. En el campo de endpoint usa la IP local de tu PC (por ejemplo `http://192.168.1.20:11435/v1`), no `127.0.0.1`.

No expongas Ollama o ComfyUI directamente a Internet. Usa una red confiable o VPN y autenticación delante del servicio si sales de la LAN.

## IA y YouTube

CreatorForge no publica automáticamente ni usa técnicas para evadir políticas. La IA asiste la preproducción; debes revisar cada pieza, aportar experiencia o material propio, tener derechos de uso y marcar contenido realista sintético/alterado cuando corresponda.

- https://support.google.com/youtube/answer/1311392
- https://support.google.com/youtube/answer/14328491

## Próximas integraciones

- Flujo ComfyUI seleccionable por el usuario para imágenes propias.
- Importación de gameplay y montaje mediante FFmpeg en PC.
- Subtítulos y análisis de ritmo con revisión manual.
- Export presets oficiales para Android.

## Licencia

MIT.
