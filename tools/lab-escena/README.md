# Laboratorio de Mundo Vivo · escena y avisos

Material de investigación. No se conecta al sitio público, no consulta el GPS y no reproduce hechos violentos. Los recursos y mediciones se prueban antes de integrarlos.

## Avisos viales oficiales

`cd avisos && python3 -m unittest -v`. `python3 avisos_vialidad.py` hace una consulta de lectura al MOP sin cuenta. La región consultada es una caja pública fija de Chile central, nunca una ubicación del jugador. Una consulta del 5 de diciembre de 2026 devolvió 14 registros; la actualización de fuente más reciente entre ellos era del 1 de diciembre. No es una alerta en vivo ni asegura vigencia en calle. La interfaz debe mostrar la fecha de fuente y omitir un marcador si no corresponde al sector jugado. No se incluyen nombres ni campos de texto libre; la posición se redondea a centésimas de grado. [Capa oficial del MOP](https://rest-sit.mop.gob.cl/arcgis/rest/services/VIALIDAD/Emergencias_Vialidad/MapServer).

SOSAFE tiene un [portal para municipios](https://es.sosafeapp.com/use-case/cities); no verificamos una API pública de redistribución de sus reportes. No se inspeccionó código interno, no se usaron credenciales y no se importaron reportes de esa app. El [servicio de alertas del DTPM](https://www.dtpm.cl/index.php/homepage/sistema-de-transportes/datos-y-servicios) requiere gestionar acceso. El [GeoJSON de USGS](https://earthquake.usgs.gov/earthquakes/feed/v1.0/geojson.php) se verificó por separado, pero no se incluye un adaptador de sismos ni se simulan desastres reales.

## Agarre del teléfono

La prueba estática usa un modelo de mano derecha CC0 de 16 huesos y un teléfono genérico de 73 × 152 × 8 mm. Se comprobaron 36 cuadros de una aproximación del pulgar, con cuatro apoyos estables. La yema llegó a 2,12 mm de la zona activa, no se acreditó contacto. No es una animación aprobada del juego ni una simulación anatómica clínica. No se incluye el recurso binario. [Origen y licencia del modelo](https://www.innerscene.com/tools/library/3d-parts/posable-anatomical-right-hand-f6098b4f).

## Pavimento mojado

El [generador local](materiales/README.md) produce color sin luces, relieve y rugosidad en tres mapas de 256×256. Procedural e inspirado en la referencia; no recorta la imagen ni necesita un servicio de pago. El resultado aún no está puesto en el motor.
