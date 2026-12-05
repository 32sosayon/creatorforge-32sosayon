# 32sosayon · Laboratorio de ganchos

Una prueba chica: comparar **A: empezar con la frase** y **B: empezar con el golpe visual**. No busca ni manipula vulnerabilidades, no raspa plataformas, no publica ni consume APIs. Todo lo que se incluye aquí es sintético y no describe ningún canal.

```console
python3 comparar.py ejemplo_sintetico.csv
python3 -m unittest -v
```

## Medición

- Haz pares de dos clips comparables, no dos copias del mismo archivo. Decide A/B antes de publicar, alterna cuál sale primero y trata de igualar tema, duración, audiencia y franja. Mide ambos después de la misma ventana, por ejemplo 48 horas. Anota eventos excepcionales (promoción, colaboración, tendencias); no atribuyas el resultado automáticamente al gancho.
- Cada fila contiene el conteo exacto favorable y el total que realmente podía resultar favorable. En YouTube, la tasa de quedarse se refiere a decisiones clasificadas de quedarse o deslizar en Shorts, no a vistas crudas. En TikTok, usa completados sobre inicios elegibles de la misma métrica y periodo. El CSV usa nombres internos, no pretende reproducir un formato de exportación. Si Studio muestra solo un porcentaje redondeado o no entrega su denominador exacto, omite la fila: **no reconstruyas conteos a partir de vistas**.
- El programa separa plataforma, formato, métrica, denominador, duración entera y ventana. Excluye filas sin pareja. Reporta tasas agrupadas, tamaños de muestra y diferencia media por par. Mínimos orientativos: 5 pares y 200 eventos por variante. Alcanzarlos no prueba causalidad, significancia ni viralidad; repite en otra tanda.
- Guarda datos reales localmente, fuera de Git. Solo sube código, pruebas y ejemplo sintético. Si se publican conclusiones con permiso, comparte solo resultados agregados que no identifiquen personas.

## Fuentes oficiales

- [YouTube: métricas de Shorts](https://support.google.com/youtube/answer/12220281)
- [TikTok: recomendaciones de contenido](https://support.tiktok.com/en/using-tiktok/exploring-videos/how-tiktok-recommends-content)


Para diseñar el ensayo: [método y fuentes](METODO.md).
