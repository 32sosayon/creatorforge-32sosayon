# 32sosayon Lab 01 · Inferencia concurrente y frenado verificable

**Proyecto: 32sosayon / Mundo Vivo.** Dirección del proyecto: 32sosayon. Documentación y herramientas preparadas con asistencia de IA, con comprobaciones registradas. 5 de diciembre de 2026. **Nota técnica de prototipo, no revisada por pares.**

## Resumen

Medimos si dos modelos locales podían trabajar realmente al mismo tiempo y si sus respuestas cumplían dos encargos del juego. La ejecución se solapó durante 59,535 s, pero solo uno de los dos resultados cumplió su criterio. Además documentamos una prueba de frenado en una escena jugable con trazado real: la medida de velocidad pertenece al juego, no a un vehículo real. El resultado justifica separar el paralelismo de la aprobación técnica de una propuesta.

## Método

1. **Inferencia.** Una ejecución en Linux, con Qwen2.5-Coder 0.5B y Llama 3.2 1B, GGUF locales, un hilo por motor y dos procesos. Un punto de sincronización inició ambos encargos: elegir un ajuste de gráficos y elegir una escena que exige diálogo y decisión del jugador. Cada encargo tenía tres opciones y una alternativa correcta decidida antes de la prueba. Los tiempos son diferencias del mismo reloj monotónico.
2. El solape se calcula con (S=max(0,min(f_1,f_2)-max(i_1,i_2))), donde (i) y (f) son marcas de inicio y fin. El JSON conserva los intervalos redondeados a milésimas. No se comparó con una ejecución secuencial equivalente en frío.
3. **Conducción.** Comprobación en Chrome de una copia de Ciudad 32. Se aceleró con W, se soltó el acelerador y se frenó con Espacio. El laboratorio integró las muestras de velocidad dentro de cada fase; no mezcló el tiempo entre dos fases. Como contraste metodológico, el código adjunto prueba la regla de frenado con números racionales exactos sin depender de un simulador.

## Resultados observados

| Medida | Observación |
| --- | ---: |
| Duración del encargo de gráficos | 59,536 s |
| Duración del encargo de misión | 66,274 s |
| Solape de inferencia | **59,535 s** |
| RAM disponible al inicio / mínimo observado | 3467 / 3377 MiB |
| Encargos que cumplieron | **1/2**; gráficos sí, misión no |
| Aceleración media en el tramo registrado | +4,118 m/s² |
| Aceleración media en el tramo de frenado | −7,720 m/s² sobre **2 intervalos** |

En otra ronda separada, Qwen Coder acertó tres casos cerrados. Llama aprobó los dos controles con defecto; cuando resolvió dos casos por separado acertó uno. Con el adaptador LoRA existente, el Qwen pequeño acertó uno de dos casos frente a cero de dos con el base; no se entrenó un adaptador nuevo en esta ronda.

## Regla matemática que sí queda demostrada

Sea (v_0ge0) una velocidad inicial, (a>0) una desaceleración constante y (h>0) un paso temporal fijo. Para (v_{k+1}=max(0,v_k-ah)), se cumple (v_k=max(0,v_0-kah)). El caso inicial es la definición. En el paso inductivo se aplica (max(0,max(0,x)-b)=max(0,x-b)) para (b=ah>0). Por tanto, el primer paso con velocidad cero es (lceil v_0/(ah)ceil), incluido (0) si el auto parte quieto. No hay inversión de velocidad al frenar. Esta demostración cubre solamente esa regla, no la física entera ni un Problema del Milenio. El programa verifica además una cuadrícula finita de ejemplos, no sustituye la demostración.

## Límites y siguiente ensayo

Una sola ejecución paralela, casos cerrados y una traza breve no prueban ganancia de velocidad, calidad general, seguridad ni FPS en una TV física. La RAM disponible no mide la memoria exclusiva de los modelos y no se midió energía. El trazado de la escena es público, pero la traza compartida no tiene posición, imagen, voz ni identidad. El siguiente ensayo útil es repetir paralelo y secuencial con las mismas entradas y condiciones, medir latencia y presión de CPU, y añadir casos diseñados por otra persona antes de ajustar los modelos.

## Reproducibilidad

Ejecutar `python3 reproducir.py` en esta carpeta con Python 3, sin dependencias. Comprueba el solape, analiza la traza y verifica los ejemplos exactos de frenado. Los intervalos no se usan para inferir quién jugó.

## Lecturas
- [Clay Mathematics Institute, actualización del 4 de diciembre de 2026](https://www.claymath.org/news/millennium-prize-problems-update/). Distingue el anuncio y la verificación formal de una prueba de la evaluación científica. No es un resultado de 32sosayon.
- [Cartografía OpenStreetMap, licencia y atribución](https://www.openstreetmap.org/copyright). La traza publicada no incluye un extracto de geometría cartográfica.
