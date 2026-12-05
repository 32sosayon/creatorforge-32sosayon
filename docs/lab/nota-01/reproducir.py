"""Verifica resultados de la Nota 01 con solo la biblioteca estándar."""
from fractions import Fraction as Q
from pathlib import Path
from math import ceil
import json
base=Path(__file__).resolve().parent/'evidencia'
dato=json.loads((base/'paralelo.json').read_text());t=dato['tareas']
solape=max(0,min(x['fin_rel_s'] for x in t)-max(x['inicio_rel_s'] for x in t))
assert abs(solape-dato['solape_inferencia_s'])<=.002 and sum(x['acierto'] for x in t)==1
raw=json.loads((base/'velocidad.json').read_text())
assert all(set(x)=={'t','v','fase'} for x in raw)
for fase,esperada in (('acelera',4.118),('frena',-7.720)):
 tramos=[(s['t']-a['t'],s['v']-a['v']) for a,s in zip(raw,raw[1:]) if a['fase']==s['fase']==fase]
 v=sum(dv for dt,dv in tramos)/sum(dt for dt,dv in tramos)
 assert abs(v-esperada)<.001
 print(fase,round(v,3),'m/s² en',len(tramos),'intervalos')
casos=0
for i in range(13):
 for a in (Q(13,10),Q(8),Q(9)):
  for h in (Q(1,120),Q(1,60),Q(1,30)):
   inicio=Q(i,3);v=inicio;pasos=0
   while v>0:v=max(Q(0),v-a*h);pasos+=1
   assert pasos==ceil(inicio/(a*h));casos+=1
print('solape calculado de la evidencia redondeada:',round(solape,3),'s')
print('ejemplos exactos de frenado:',casos)
