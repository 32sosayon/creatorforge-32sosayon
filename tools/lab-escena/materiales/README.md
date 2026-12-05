# Adoquines húmedos · material procedural

Inspirado en la referencia visual de **La Vuelta**. Son patrones calculados
desde cero: no se recortó la imagen, no hay fotos ni texturas ajenas y no se
necesitan red, GPU, dependencias externas ni servicios de pago.

```sh
python3 crear_pavimento.py --salida mapas --verificar
```

Genera tres PNG RGB de 256×256, repetibles en ambos ejes:

- **albedo-sRGB**: color base sin luces ni reflejos pintados.
- **rugosidad-lineal**: más oscura en zonas húmedas, más clara en juntas secas.
- **normal-OpenGL-Y+**: relieve a partir de una altura generada; usar como datos
  lineales. Para un flujo DirectX (-Y) se invierte el canal verde.

El material se plantea como dieléctrico (metallic = 0). Los valores son
artísticos, no mediciones de pavimento real. La sombra, el brillo y el
reflejo los calcula el motor al aplicarlo; los mapas no son una captura del juego.

La verificación comprueba el muestreo periódico, el rango de rugosidad y la
normalización después de cuantizar a 8 bits. No es una prueba en el juego.
