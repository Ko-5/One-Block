import sim
from sim import *
j=Jogador(0,2); prev=0; pg=0; ocup=[]; 
marks=[300,900,1800,3600,5400,9000,14400,21600,28800,36000,43200,57600,72000]
mi=0; busy=0; tot=0
while j.t<72000:
    t0=j.t; j.joga_bloco(); j.compra()
    dt=j.t-t0; tot+=dt
    if j.fila or any(x>0 for x in j.ext): busy+=dt*(sum(1 for x in j.ext if x>0)/max(1,j.E))
    if j.t>=marks[mi]:
        g=sum(j.ganho.values())
        print(f"{fmt_t(j.t):>9} N{j.N} E{j.E} dn{j.dn} cap={j.renda_ilha():>9,.0f}/s renda={(g-pg)/(j.t-prev):>9,.0f}/s cap/renda={j.renda_ilha()/max(1,(g-pg)/(j.t-prev)):.2f} ocupacao={busy/tot:.0%} fila={len(j.fila)}")
        pg=g; prev=j.t; busy=0; tot=0; mi+=1
        if mi>=len(marks): break
