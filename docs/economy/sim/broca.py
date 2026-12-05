import sim
from sim import *
from taxa import taxa
def taxa_broca(D,dest,N,blocks=6000,seed=5):
    j=Jogador(0,seed); j.N=N; j.D=D; j.dest=dest; t=0; tot=0; nb=0
    for _ in range(blocks):
        m,hp,hpe,v,ttl=j.sorteia()
        pb=0.3*2**(D-1)*(1+0.1*dest) if D>=m else 0
        if pb and hp/pb<=ttl: t+=hp/pb+INTERVALO; tot+=v; nb+=1
        else: t+=ttl+INTERVALO
    return tot/t, nb/t*3600
if __name__=="__main__":
    for N in range(2,16):
        for D,dest in [(N-1,3),(N,0)]:
            rb,bh=taxa_broca(D,dest,N); ra,_=taxa(N,3,D,dest)
            print(f"N{N} D{D} est{dest}: broca {rb:10.0f}/s ({bh:5.0f} blocos/h) ativo {ra:10.0f}/s offline8h(50%)/1h ativo={rb*0.5*8/ra:.2f}")
