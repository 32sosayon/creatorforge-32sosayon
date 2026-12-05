"""Compara ganchos A/B en datos locales. No realiza llamadas de red."""
import argparse
from collections import defaultdict
import csv
from pathlib import Path
from statistics import mean
import sys

FIELDS = (
    "platform", "format", "duration_s", "window_h", "metric", "denominator_kind",
    "pair", "variant", "numerator", "denominator",
)
# Contratos explícitos: sin convertir porcentajes ni asumir equivalencia entre vistas.
METRICS = {
    ("youtube", "short", "stayed_to_watch", "classified_shorts_feed_outcomes"),
    ("tiktok", "vertical", "full_watch", "eligible_video_starts"),
}


def load_rows(path):
    cohorts = defaultdict(dict)
    with Path(path).open(encoding="utf-8-sig", newline="") as file:
        reader = csv.DictReader(file)
        if tuple(reader.fieldnames or ()) != FIELDS:
            raise ValueError("columnas esperadas: " + ",".join(FIELDS))
        for lineno, raw in enumerate(reader, 2):
            try:
                if None in raw or any(v is None or not v.strip() for v in raw.values()):
                    raise ValueError("fila incompleta o con columnas extra")
                r = {k: v.strip() for k, v in raw.items()}
                label = tuple(r[k] for k in ("platform", "format", "metric", "denominator_kind"))
                if label not in METRICS:
                    raise ValueError("plataforma, formato, métrica o denominador incompatibles")
                duration, window, good, total = map(
                    int, (r["duration_s"], r["window_h"], r["numerator"], r["denominator"])
                )
                if duration <= 0 or window <= 0 or not (0 <= good <= total) or total <= 0:
                    raise ValueError("duración, ventana o conteos inválidos")
                if r["variant"] not in {"A", "B"}:
                    raise ValueError("usa variantes A y B")
                cohort = cohorts[(*label, duration, window)]
                key = (r["pair"], r["variant"])
                if key in cohort:
                    raise ValueError("par y variante duplicados en una cohorte")
                cohort[key] = good, total
            except ValueError as exc:
                raise ValueError(f"línea {lineno}: {exc}") from exc
    if not cohorts:
        raise ValueError("no hay filas")
    return cohorts


def summaries(cohorts, min_pairs=5, min_outcomes=200):
    for cohort, rows in sorted(cohorts.items()):
        labels = {pair for pair, variant in rows}
        paired = sorted(p for p in labels if (p, "A") in rows and (p, "B") in rows)
        stats = {}
        for v in ("A", "B"):
            hits = sum(rows[p, v][0] for p in paired)
            n = sum(rows[p, v][1] for p in paired)
            stats[v] = (hits, n, hits / n if n else None)
        # Promedio descriptivo de diferencias por par, sin dejar que un solo video
        # domine por volumen. Las tasas agrupadas se informan por separado.
        gap = (
            100 * mean(rows[p, "B"][0] / rows[p, "B"][1] -
                       rows[p, "A"][0] / rows[p, "A"][1] for p in paired)
            if paired else None
        )
        enough = len(paired) >= min_pairs and all(s[1] >= min_outcomes for s in stats.values())
        yield cohort, len(paired), len(rows) - 2 * len(paired), stats, gap, enough


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv")
    parser.add_argument("--min-pares", type=int, default=5)
    parser.add_argument("--min-eventos", type=int, default=200)
    args = parser.parse_args(argv)
    if args.min_pares <= 0 or args.min_eventos <= 0:
        parser.error("los mínimos deben ser positivos")
    try:
        cohorts = load_rows(args.csv)
    except (OSError, ValueError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 2
    for cohort, pairs, missing, stats, gap, enough in summaries(
        cohorts, args.min_pares, args.min_eventos
    ):
        platform, fmt, metric, denom, duration, window = cohort
        print(f"{platform} / {fmt} / {metric} / {duration}s / primeras {window}h")
        print(f"  Denominador: {denom}; {pairs} pares; {missing} fila(s) sin pareja excluida(s).")
        for v, (hits, n, rate) in stats.items():
            display = f"{rate:.1%}" if rate is not None else "sin datos"
            print(f"  {v}: {hits}/{n} ({display})")
        if gap is not None:
            print(f"  Diferencia media por par, B−A: {gap:+.1f} puntos porcentuales.")
        print("  Señal descriptiva, no concluye causalidad." if enough else
              "  Inconcluso: muestra bajo el mínimo configurado.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
