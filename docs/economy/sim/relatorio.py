import sim, statistics, random
from sim import *
SEEDS=20
def pct(v,q): v=sorted(v); return v[min(len(v)-1,int(q*len(v)))]
# 1) marcos
todos={}; runs=[]
for sd in range(1,SEEDS+1):
    j=roda(0,sd,ate=lambda x:x.N>=15 and x.E>=12,limite_h=30); runs.append(j)
    for k,v in j.marcos.items(): todos.setdefault(k,[]).append(v)
print("== MARCOS (mediana, p25-p75) ==")
for k in sorted(todos,key=lambda k:statistics.median(todos[k])):
    if k.startswith("D"): continue
    v=todos[k]; print(f"{k:8s} {fmt_t(statistics.median(v)):>10}  ({fmt_t(pct(v,.25))} - {fmt_t(pct(v,.75))})")
# 2) faixas: fontes x sumidouros, renda
print("== FAIXAS ==")
class Reg(Jogador): pass
faixas=[("0-15 min",0,900),("15-90 min",900,5400),("1h30-5h",5400,18000),("5h-12h",18000,43200),("12h-20h",43200,72000)]
agg={f[0]:{"fonte":[],"sumid":[],"ganho_s":[],"split":[], "saldo_fim":[]} for f in faixas}
for sd in range(1,11):
    j=Jogador(0,sd); snaps=[]
    fi=0; g0=0; s0=0; d0=0
    while j.t<72000 and fi<len(faixas):
        j.joga_bloco(); j.compra()
        if j.t>=faixas[fi][2]:
            g=sum(j.ganho.values()); sp=sum(j.gasto.values())
            a=agg[faixas[fi][0]]; a["fonte"].append(g-g0); a["sumid"].append(sp-s0)
            a["ganho_s"].append((g-g0)/(faixas[fi][2]-faixas[fi][1])); a["saldo_fim"].append(j.din)
            a["split"].append({k:v for k,v in j.ganho.items()})
            g0=g; s0=sp; fi+=1
for n,a in agg.items():
    f=statistics.median(a["fonte"]); s_=statistics.median(a["sumid"])
    print(f"{n:10s} fonte={f:,.0f} sumid={s_:,.0f} (sumid/fonte={s_/f:.2f}) renda={statistics.median(a['ganho_s']):,.0f}/s saldo_fim={statistics.median(a['saldo_fim']):,.0f}")
# gasto por categoria até P15
cat={}
for j in runs:
    for k,v in j.gasto.items(): cat.setdefault(k,[]).append(v)
tot=sum(statistics.median(v) for v in cat.values())
print("== GASTO POR CATEGORIA (ate P15/E12) ==")
for k,v in sorted(cat.items(),key=lambda x:-statistics.median(x[1])): print(f"{k:14s} {statistics.median(v):>16,.0f} {statistics.median(v)/tot:6.1%}")
spl={}
for j in runs:
    g=sum(j.ganho.values())
    for k,v in j.ganho.items(): spl.setdefault(k,[]).append(v/g)
print("fontes:",{k:round(statistics.median(v),3) for k,v in spl.items()})
print("perdidos:",statistics.median([j.perdidos/j.blocos for j in runs]))
