import sim, statistics, json
from sim import *
ALVO_P={3:9,4:14,5:30,6:55,7:90,8:140,9:210,10:300,11:420,12:560,13:720,14:940,15:1200}
ALVO_E={5:40,6:60,7:120,8:180,9:300,10:450,11:600,12:720}
ALVO_T={"expA":30,"expB":240}
BROCA_FATOR=0.5
def aplica_broca():
    for d in range(2,16): sim.BROCA[d]=int(BROCA_FATOR*sim.PICARETA[min(15,d+1)]*(1 if d<15 else 2.5))
def marcos(seeds=10,h=24):
    todos={}
    for sd in range(1,seeds+1):
        j=roda(0,sd,ate=lambda x:x.N>=15 and x.E>=12,limite_h=h)
        for k,v in j.marcos.items(): todos.setdefault(k,[]).append(v/60)
    return {k:statistics.median(v+[h*60]*(seeds-len(v))) for k,v in todos.items()}
def arred(x):
    import math
    if x<1000: return int(round(x/10)*10)
    e=10**(int(math.log10(x))-1)
    return int(round(x/e)*e)
for it in range(25):
    aplica_broca()
    m=marcos()
    err=0
    for n,a in ALVO_P.items():
        r=m.get(f"P{n}",24*60); f=(a/r)**0.7; err=max(err,abs(r/a-1)); sim.PICARETA[n]=arred(sim.PICARETA[n]*f)
    for n,a in ALVO_E.items():
        r=m.get(f"E{n}",24*60); f=(a/r)**0.7; err=max(err,abs(r/a-1)); sim.EXTRATOR[n]=arred(sim.EXTRATOR[n]*f)
    for n,a in ALVO_T.items():
        r=m.get(n,24*60); f=(a/r)**0.7; err=max(err,abs(r/a-1)); sim.TERRA[n]=arred(sim.TERRA[n]*f)
    print(it, round(err,3))
    if err<0.06: break
aplica_broca()
json.dump({"PICARETA":sim.PICARETA,"BROCA":sim.BROCA,"EXTRATOR":sim.EXTRATOR,"TERRA":sim.TERRA},open("precos.json","w"),indent=1)
m=marcos()
for k in sorted(m,key=m.get): print(k, fmt_t(m[k]*60))
