import sim, statistics, random
from sim import *
def offline(j, horas):
    """S05 7.2: estoque extraido sem teto + broca a 50 % com teto de 8 h. Sem tremor."""
    if j.D == 0 and not j.fila: return 0, 0, 0
    # estoque guardado
    estoque = sum(j.fila) + sum(j.ext); j.fila=[]; j.ext=[0.0]*len(j.ext)
    # broca sozinha: simula online so com a broca por 50 % das horas (teto 8 h)
    tv = min(horas, 8) * 3600 * sim.OFFLINE_BROCA; t = 0; vals = 0; n=0
    while t < tv and j.D > 0:
        m, hp, hpe, v, ttl = j.sorteia()
        pb = 0.3 * 2 ** (j.D - 1) * (1 + 0.1 * j.dest) if j.D >= m else 0
        if pb and hp / pb <= ttl: t += hp / pb + INTERVALO; vals += v; n+=1
        else: t += ttl + INTERVALO
    cap = j.E * dano_total(j.dn) * horas * 3600 if j.E else 0
    broca = vals * NA_HORA + min(vals * (1 - 0) , max(0, cap - estoque))
    total = (min(estoque, cap) + broca) * j.mult
    j.din += total; j.ganho["offline"] = j.ganho.get("offline", 0) + total
    return total, n, min(estoque,cap)*j.mult

def perfil(nome, sessoes_min, dias=30, seed=1, rebirth=True):
    j = Jogador(0, seed); dia_log = []
    for d in range(1, dias + 1):
        renda_on_ini = sum(v for k,v in j.ganho.items() if k!="offline")
        off_dia = 0
        for i, mins in enumerate(sessoes_min):
            fim = j.t + mins * 60
            while j.t < fim:
                j.joga_bloco()
                if j.N < REBIRTH_PICARETA_MIN: j.compra()
                if rebirth and pode_rebirth(j): j = faz_rebirth(j)
            # fora ate a proxima sessao
            horas_fora = 24 / len(sessoes_min)
            tot, n, est = offline(j, horas_fora); off_dia += tot
            if j.N < REBIRTH_PICARETA_MIN: j.compra()
        on = sum(v for k,v in j.ganho.items() if k!="offline") - renda_on_ini
        dia_log.append((d, j.R, j.N, j.E, BIOMAS[j.bioma()-1], off_dia, on))
    return dia_log

def pode_rebirth(j):
    return j.N >= REBIRTH_PICARETA_MIN and j.din >= rebirth_custo(j.R)

def faz_rebirth(j):
    n = Jogador(j.R + 1, j.rng.randint(1, 10**9)); n.t = j.t
    n.ganho = {k: v for k, v in j.ganho.items()}; n.gasto = dict(j.gasto)
    n.gasto["rebirth"] = n.gasto.get("rebirth", 0) + j.din
    n.marcos = dict(j.marcos); n.marca(f"R{n.R}")
    n.blocos = j.blocos; n.perdidos = j.perdidos
    return n

if __name__ == "__main__":
    import sys
    sim.OFFLINE_BROCA = float(sys.argv[1]) if len(sys.argv) > 1 else 0.5
    for nome, ses in [("Casual: 2 sessoes de 20 min/dia", [20, 20]), ("Engajado: 2 sessoes de 45 min/dia", [45, 45]), ("Dedicado: 3 sessoes de 60 min/dia", [60,60,60])]:
        print("==", nome)
        log = perfil(nome, ses)
        for d, R, N, E, bio, off, on in log:
            if d in (1, 2, 3, 5, 7, 10, 14, 21, 30):
                print(f"D{d:<3} rebirths={R} picareta={N:2d} extratores={E:2d} bioma={bio:8s} offline/dia={off:>16,.0f} online/dia={on:>16,.0f} off/on={off/max(on,1):.2f}")
