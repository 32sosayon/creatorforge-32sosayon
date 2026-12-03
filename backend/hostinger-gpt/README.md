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
