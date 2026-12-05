import sim, sys
from sim import *
from sessoes import pode_rebirth, faz_rebirth
def corre(custo_base, fator, mult_passo, req, nreb=8, seed=1):
    sim.rebirth_custo=lambda r: int(custo_base*fator**r)
    sim.rebirth_mult=lambda r: 1+mult_passo*r
    import sessoes; sessoes.rebirth_custo=sim.rebirth_custo
    sessoes.pode_rebirth.__globals__['rebirth_custo']=sim.rebirth_custo
    def pode(j):
        return j.N>=req(j.R) and j.din>=sim.rebirth_custo(j.R)
    j=Jogador(0,seed); t0=0; out=[]
    while j.R<nreb and j.t<400*3600:
        j.joga_bloco()
        if j.N < req(j.R): j.compra()
        if pode(j):
            out.append((j.R+1, (j.t-t0)/3600, j.N)); t0=j.t
            n=Jogador(j.R+1, seed+j.R+7); n.t=j.t; j=n
    return out
cfgs={
 "E 100M x2, +0.5, P13":(1e8,2,0.5,lambda r:13),
 "F 50M x2.5, +0.5, P13":(5e7,2.5,0.5,lambda r:13),
 "A 500M x3, +0.5, P13/14/15":(5e8,3,0.5,lambda r:13 if r<3 else (14 if r<6 else 15)),
 "B 100M x2.5, +0.5, P13":(1e8,2.5,0.5,lambda r:13),
 "C 100M x3, +1, P13":(1e8,3,1.0,lambda r:13),
 "D 150M x2.2, +0.5, P13/14/15":(1.5e8,2.2,0.5,lambda r:13 if r<3 else (14 if r<6 else 15)),
}
for k,c in cfgs.items():
    o=corre(*c)
    print(k, " | ".join(f"R{r}:{h:.1f}h" for r,h,n in o))
