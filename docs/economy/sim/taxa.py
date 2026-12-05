import sim
from sim import *
def taxa(N,est,D,dest,blocks=6000,seed=3,oc=0.2):
    sim.OCIOSO=oc
    j=Jogador(0,seed); j.N=N; j.est=est; j.D=D; j.dest=dest
    tot=0; t=0; perd=0
    for _ in range(blocks):
        m,hp,hpe,v,ttl=j.sorteia(); p,pb=j.poder(m); s=p+pb
        if s==0: dt=3; ok=False
        else:
            bt=hp/s
            if REACAO+bt<=ttl: dt=REACAO+bt; ok=True
            elif REACAO+hpe/s<=ttl*1.2: dt=ttl; ok=False
            else: dt=3; ok=False
        dt=(dt+INTERVALO)*(1+oc); t+=dt
        if ok: tot+=v
        else: perd+=1
    return tot/t, perd/blocks
if __name__=="__main__":
    for N in range(1,16):
        r0,p0=taxa(N,0,max(0,N-1),0); r5,p5=taxa(N,5,max(0,N-1),3)
        b=(N-1)//3+1
        print(f"N{N:2d} bioma{b} est0 {r0:12.0f}/s ({r0/VALOR_BASE(b):.2f}B) perd{p0:.2f} | est5 {r5:12.0f}/s ({r5/VALOR_BASE(b):.2f}B) perd{p5:.2f}")
