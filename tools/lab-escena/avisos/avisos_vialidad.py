"""Consulta de alcance fijo: reportes viales del MOP, no instrucciones de circulación."""
import datetime as dt
import json
import math
import re
import threading
import time
from urllib.parse import urlencode
from urllib.request import HTTPRedirectHandler, Request, build_opener

FUENTE = "Dirección de Vialidad · Ministerio de Obras Públicas de Chile"
DOC = "https://rest-sit.mop.gob.cl/arcgis/rest/services/VIALIDAD/Emergencias_Vialidad/MapServer"
CENTRO = (-71.75, -34.25, -70.4, -32.4)
PARAMETROS = dict(
    where="SIMBOLOGIA IN ('No Operativo','Parcialmente Operativo')",
    outFields="OBJECTID,FECHA_EMERGENCIA,FECHA,SIMBOLOGIA,ROL,REGION",
    returnGeometry="true",
    geometry=",".join(map(str, CENTRO)),
    geometryType="esriGeometryEnvelope",
    inSR="4326",
    spatialRel="esriSpatialRelIntersects",
    outSR="4326",
    f="json",
)
URL = DOC + "/0/query?" + urlencode(PARAMETROS)
VALIDOS = {"No Operativo", "Parcialmente Operativo"}
ROL = re.compile(r"[A-Za-z0-9/-]{1,15}\Z", re.ASCII)
REGION = re.compile(r"[0-9]{1,2}\Z", re.ASCII)
MAX_BYTES = 64000
MAX_FILAS = 120
CACHE_SEG = 300
RECENCIA_SEG = 7 * 24 * 3600
CERROJO = threading.Lock()
_cache = None


def _num(x):
    return type(x) in (int, float) and math.isfinite(x)


def _ts(x, ahora):
    # ArcGIS devuelve milisegundos desde epoch. No tratar fechas inválidas como recientes.
    return x / 1000 if _num(x) and 0 < x <= (ahora + 300) * 1000 else None


def _iso(s):
    return dt.datetime.fromtimestamp(s, dt.timezone.utc).isoformat(timespec="seconds").replace("+00:00", "Z") if s is not None else None


def normalizar(d, ahora):
    if (type(d) is not dict or "error" in d or d.get("exceededTransferLimit")
            or (d.get("spatialReference") or {}).get("wkid") != 4326
            or not isinstance(d.get("features"), list) or len(d["features"]) > MAX_FILAS):
        raise ValueError("respuesta de Vialidad inválida o incompleta")
    x0, y0, x1, y1 = CENTRO
    salida = []
    vistos = set()
    for f in d["features"]:
        if type(f) is not dict or type(f.get("attributes")) is not dict or type(f.get("geometry")) is not dict:
            continue
        a, p = f["attributes"], f["geometry"]
        x, y, pk = p.get("x"), p.get("y"), a.get("OBJECTID")
        estado = a.get("SIMBOLOGIA")
        if (not _num(x) or not _num(y) or not (x0 <= x <= x1 and y0 <= y <= y1)
                or type(pk) is not int or pk <= 0 or pk in vistos
                or type(estado) is not str or estado not in VALIDOS):
            continue
        vistos.add(pk)
        f0, f1 = _ts(a.get("FECHA_EMERGENCIA"), ahora), _ts(a.get("FECHA"), ahora)
        fechas = [v for v in (f0, f1) if v is not None]
        fecha_fuente = max(fechas) if fechas else None
        vigencia = ("sin_fecha" if fecha_fuente is None else
                    "reciente" if ahora - fecha_fuente <= RECENCIA_SEG else "antiguo")
        rol = a.get("ROL")
        reg = a.get("REGION")
        salida.append((fecha_fuente or 0, {"id": pk, "lon": round(x, 2), "lat": round(y, 2),
            "region": reg if type(reg) is str and REGION.fullmatch(reg) else None,
            "rol": rol.upper() if type(rol) is str and ROL.fullmatch(rol) else None,
            "estado_fuente": estado, "fecha_emergencia": _iso(f0), "fecha_fuente": _iso(fecha_fuente),
            "antiguedad": vigencia}))
    salida.sort(key=lambda v: (-v[0], v[1]["id"]))
    return [x for _, x in salida]


class _SinRedireccion(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def _descarga():
    req = Request(URL, headers={"Accept": "application/json",
        "User-Agent": "MundoVivo-Vialidad/1.0"})
    with build_opener(_SinRedireccion()).open(req, timeout=6) as r:
        if r.status != 200 or r.geturl() != URL:
            raise ValueError("respuesta HTTP no esperada")
        raw = r.read(MAX_BYTES + 1)
    if len(raw) > MAX_BYTES:
        raise ValueError("respuesta que excede el presupuesto")
    return json.loads(raw)


def consultar():
    """Devuelve un resumen serializable, caché 5 min; no recibe GPS ni IP de jugador."""
    global _cache
    with CERROJO:
        ahora = time.time()
        marca = time.monotonic()
        if _cache is not None and marca - _cache[0] < CACHE_SEG:
            return json.loads(_cache[1])
        base = {"fuente": FUENTE, "enlace": DOC, "alcance": "Zona central de Chile",
            "ubicacion_aproximada": True, "vigencia_en_calle_confirmada": False,
            "consultado_utc": _iso(ahora)}
        try:
            base.update(disponible=True, registros=normalizar(_descarga(), ahora))
        except (OSError, ValueError, TypeError, AttributeError):
            base.update(disponible=False, registros=[])
            # Un fallo transitorio se vuelve a consultar tras el mismo intervalo para no saturar MOP.
        _cache = (time.monotonic(), json.dumps(base, ensure_ascii=False))
        return base


if __name__ == "__main__":
    print(json.dumps(consultar(), ensure_ascii=False, indent=2))
