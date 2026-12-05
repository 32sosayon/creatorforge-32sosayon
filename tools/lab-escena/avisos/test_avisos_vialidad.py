import unittest
from unittest.mock import patch
import avisos_vialidad as m


def fila(i=1, x=-70.589, y=-33.444, dem=1800000000, estado="No Operativo", rol="e-759"):
    return {"attributes":{"OBJECTID":i,"FECHA_EMERGENCIA":dem*1000,"SIMBOLOGIA":estado,
        "ROL":rol,"REGION":"05","INFORMADO_POR":"Excluir siempre","DETALLE":"Tampoco"},
        "geometry":{"x":x,"y":y,"z":123}}


def env(*filas):
    return {"spatialReference":{"wkid":4326}, "features":list(filas)}


class Pruebas(unittest.TestCase):
    def test_campos_aproximados(self):
        r, = m.normalizar(env(fila()), 1800000100)
        self.assertEqual((r["lon"], r["lat"], r["rol"], r["antiguedad"]), (-70.59,-33.44,"E-759","reciente"))
        self.assertNotIn("DETALLE", r)
        self.assertNotIn("INFORMADO_POR", r)

    def test_filtro_y_edad(self):
        d = env(fila(), fila(x=0), fila(2, estado="Operativo"),
                fila(3, dem=1, rol="nombre teléfono"), fila(4, dem=2000000000))
        rec, viejo, sin = m.normalizar(d, 1800000100)
        self.assertEqual((rec["id"], viejo["antiguedad"], sin["antiguedad"]), (1,"antiguo","sin_fecha"))
        self.assertIsNone(viejo["rol"])

    def test_respuesta_no_equivale_a_vacia(self):
        for bad in ({"error":{"code":499}}, env(*[fila()]*121),
                    {"spatialReference":{"wkid":5360},"features":[]}):
            with self.assertRaises(ValueError):
                m.normalizar(bad, 1800000100)
        self.assertEqual(m.normalizar(env(), 1800000100), [])

    def test_cache_y_copia(self):
        with patch.object(m, "_cache", None), patch.object(m, "_descarga", return_value=env()) as carga:
            with patch.object(m.time, "monotonic", return_value=10):
                a=m.consultar()
                a["registros"].append("no se conserva")
            with patch.object(m.time, "monotonic", return_value=309):
                b=m.consultar()
                self.assertEqual(b["registros"], [])
            with patch.object(m.time, "monotonic", return_value=310):
                c=m.consultar()
            self.assertTrue(c["disponible"])
            self.assertFalse(c["vigencia_en_calle_confirmada"])
            self.assertEqual(carga.call_count, 2)

    def test_fallo_no_se_disfraza_de_sin_avisos(self):
        with patch.object(m, "_cache", None), patch.object(m, "_descarga", side_effect=OSError("offline")):
            r=m.consultar()
            self.assertFalse(r["disponible"])
            self.assertEqual(r["registros"],[])


if __name__ == "__main__":
    unittest.main()
