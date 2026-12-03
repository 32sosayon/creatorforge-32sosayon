# Backend GPT para Hostinger

Este endpoint permite que CreatorForge (Linux, PC o Android) llame a GPT sin
exponer la clave de OpenAI en la aplicación.

## Instalación

1. Usa HTTPS en tu dominio de Hostinger.
2. Sube `index.php` como `api/gpt.php` o dentro de un subdominio.
3. Configura `OPENAI_API_KEY` como variable privada del servidor o en la
   configuración PHP de Hostinger, fuera del repositorio y fuera de `public_html`.
4. Verifica que PHP tenga habilitada la extensión `curl`.
5. En CreatorForge introduce la URL HTTPS del archivo, por ejemplo:
   `https://tudominio.com/api/gpt.php`.

No pongas la clave en GitHub, en el código Godot ni en un mensaje de chat.
Antes de producción añade un límite de uso y autenticación propia para evitar
que terceros consuman tu saldo.

## Conectar la llamada de voz de ChatGPT

`assistant.php` es un puente separado para una **Custom GPT Action**. No
ejecuta comandos del sistema ni permite modificar DNS, contraseñas o archivos
arbitrarios. Solo ofrece:

- `GET ?action=status`: comprobar que Hostinger está activo.
- `POST action=create_content_brief`: crear un brief de juego y video.
- `POST action=queue_task`: guardar una tarea para revisión manual.

1. Sube `assistant.php` y `openapi.yaml` a una ruta HTTPS.
2. Configura `ASSISTANT_ACTION_TOKEN` como secreto privado en Hostinger.
3. Copia `openapi.yaml` en la configuración de **Actions** de tu GPT.
4. Sustituye `https://YOUR-DOMAIN.example/api` por tu dominio.
5. Configura la autenticación de la Action como **API key**, encabezado
   `X-Assistant-Token`, con el mismo valor privado del servidor.

La app ChatGPT no recibe tu contraseña de Hostinger. Para órdenes sensibles,
ChatGPT solo puede dejar una tarea pendiente; la ejecución requiere revisión
manual.
