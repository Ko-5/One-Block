"""Simulacao da economia de "One block" (ECONOMY v0.1, PROPOSTA).

Modelo bloco a bloco de um jogador ATIVO gratis, sem Robux.
Todos os numeros sao [SUPOSICAO] e espelham docs/ECONOMY.md.
Uso: python3 sim.py [seed]
"""
import random, math, sys

# ---------------- constantes (S01-S02, S05, S04, S08) ----------------
BIOMAS = ["Prado", "Doce", "Cristal", "Lava", "Espaco"]
RAR = [  # nome, peso, mult valor, tRef, offset nivel
    ("Comum", 60, 1, 1.5, 0),
    ("Incomum", 20, 2, 2.5, 0),
    ("Raro", 12, 5, 4.0, 1),
    ("Epico", 6, 12, 6.0, 1),
    ("Lendario", 2, 40, 9.0, 2),
]
TAM = [  # chance, hp, valor, tempo
    (0.20, 0.5, 0.5, 1.0), (0.62, 1, 1, 1.0), (0.14, 2, 2.5, 1.2),
    (0.035, 4, 6, 1.5), (0.005, 8, 15, 2.0)]
MAT = [  # chance, hp, valor, tempo
    (1/40, 1.25, 2, 1.0), (1/200, 1.5, 5, 1.5), (1/1000, 2, 12, 1.5), (1/5000, 2.5, 30, 2.0)]
CHEFAO = (1/250, 6, 10, 2.5)
VALOR_BASE = lambda b: 10 * 8 ** (b - 1)          # Comum do bioma b
REDUCAO = {0: 1, 1: 0.5, 2: 0.25, 3: 0.10}
NA_HORA, VENDA_RAPIDA, ANTES_EXTRATOR = 0.10, 0.35, 0.45
REACAO, INTERVALO = 0.75, 0.4
OCIOSO = 0.20            # 20 % do tempo ativo sem segurar (menus, andar, olhar)
DEPOSITO = 30
TREMOR_CICLO, TREMOR_DUR = 480, 90

def dist_bioma(b):
    """S01 3.4.1: de qual bioma vem o bloco (bioma, soComum)."""
    if b == 1: return [(1, .90, False), (2, .10, True)]
    if b == 2: return [(2, .65, False), (3, .10, True), (1, .25, False)]
    if b == 3: return [(3, .65, False), (4, .10, True), (2, .18, False), (1, .07, False)]
    if b == 4: return [(4, .65, False), (5, .10, True), (3, .16, False), (2, .06, False), (1, .03, False)]
    return [(5, .75, False), (4, .15, False), (3, .06, False), (2, .03, False), (1, .01, False)]

# ---------------- precos (ECONOMY v0.1) ----------------
# Picaretas: preco para COMPRAR o nivel N (P1 gratis). Calibrado por calib.py e arredondado.
PICARETA = {2: 90, 3: 350, 4: 1_500,
            5: 7_500, 6: 28_000, 7: 90_000,
            8: 220_000, 9: 600_000, 10: 1_700_000,
            11: 4_000_000, 12: 11_000_000, 13: 26_000_000,
            14: 65_000_000, 15: 220_000_000}
# Brocas: max(50 % da picareta do nivel seguinte, 1,5x a broca anterior). Broca 1 = 400 (S08)
BROCA = {1: 400, 2: 600, 3: 900,
         4: 3_800, 5: 14_000, 6: 45_000,
         7: 110_000, 8: 300_000, 9: 850_000,
         10: 2_000_000, 11: 5_500_000, 12: 13_000_000,
         13: 33_000_000, 14: 110_000_000, 15: 275_000_000}
BROCA_LIBERA = 2          # precisa Picareta 2
# Extratores: preco do k-esimo (1..12). 1-4 = S08
EXTRATOR = {1: 30, 2: 150, 3: 700, 4: 1_000,
            5: 12_000, 6: 30_000, 7: 110_000, 8: 300_000,
            9: 1_700_000, 10: 4_500_000, 11: 11_000_000, 12: 25_000_000}
TERRA = {"terreno": 250, "ponte": 600, "expA": 7_500, "expB": 850_000}
# Dano: 20 niveis, 4 por bioma; degrau = 8^(b-1); nivel k exige bioma ceil(k/4)
DANO_INICIAL = 3
DEGRAU = [1, 4, 20, 140, 1000]
def dano_degrau(k): return DEGRAU[(k - 1) // 4]
def dano_bioma_min(k): return (k - 1) // 4 + 1
DANO_PRECO = [150, 330, 700, 1_500,                       # Prado  (+1 $/s)
              2_000, 3_000, 8_500, 27_000,                 # Doce   (+5 $/s)
              35_000, 66_000, 180_000, 510_000,            # Cristal (+30 $/s)
              660_000, 1_200_000, 3_300_000, 7_800_000,    # Lava   (+200 $/s)
              10_000_000, 20_000_000, 66_000_000, 165_000_000]  # Espaco (+1.500 $/s)
def dano_preco(k): return DANO_PRECO[k - 1]
def dano_total(nivel):
    return DANO_INICIAL + sum(dano_degrau(k) for k in range(1, nivel + 1))
# Estrelas: estrela k custa 4% * k * preco da proxima ferramenta
def preco_estrela(prox, k): return int(0.04 * k * prox)

# ---------------- rebirth (S06 nao detalhado: SUPOSICAO) ----------------
REBIRTH_PICARETA_MIN = 13
def rebirth_custo(r):            # dinheiro na mao para o rebirth r+1 (e zera tudo)
    return int(100_000_000 * 2 ** r)
OFFLINE_BROCA = 0.25   # APROVADO no ECONOMY v0.2
def rebirth_mult(r): return 1 + 0.5 * r  # x1,5 / x2 / x2,5 ...

class Jogador:
    def __init__(s, rebirths=0, seed=1):
        s.rng = random.Random(seed)
        s.R = rebirths; s.mult = rebirth_mult(rebirths)
        s.din = 0.0; s.t = 0.0
        s.N = 1; s.est = 0; s.D = 0; s.dest = 0
        s.E = 0; s.dn = 0
        s.terreno = s.ponte = s.expA = s.expB = False
        if rebirths > 0:   # rebirth volta ao tamanho de fim de tutorial
            s.E = 4; s.terreno = s.ponte = True
        s.ext = []; s.fila = []
        s.marcos = {}; s.ganho = {"na_hora": 0, "extracao": 0, "venda_rapida": 0}
        s.gasto = {}
        s.blocos = 0; s.perdidos = 0

    # ---- bloco ----
    def bioma(s): return min(5, (s.N - 1) // 3 + 1)
    def sorteia(s):
        r = s.rng; b = s.bioma()
        x = r.random(); acc = 0
        for bb, p, so in dist_bioma(b):
            acc += p
            if x <= acc: break
        if so: ri = 0
        else:
            y = r.random() * 100; acc = 0
            for ri, (_, w, *_ ) in enumerate(RAR):
                acc += w
                if y <= acc: break
        nome, _, vm, tref, off = RAR[ri]
        m = 3 * bb - 2 + off
        y = r.random(); acc = 0
        for ch, th, tv, tt in TAM:
            acc += ch
            if y <= acc: break
        peso = r.uniform(0.7, 1.3)
        mh = mv = mt = 1.0
        y = r.random(); acc = 0
        for ch, h, v, t in MAT:
            acc += ch
            if y <= acc: mh, mv, mt = h, v, t; break
        boss = r.random() < CHEFAO[0]
        bh, bv, bt = (CHEFAO[1], CHEFAO[2], CHEFAO[3]) if boss else (1, 1, 1)
        hp_esp = 2 ** (m - 1) * tref * th * mh * bh
        hp = hp_esp * peso
        valor = VALOR_BASE(bb) * vm * tv * peso * mv * bv
        ttl = min(max(2.5 * tref, 6) * tt * mt * bt, 60 if boss else 45)
        return m, hp, hp_esp, valor, ttl

    def poder(s, m):
        diff = m - s.N
        red = 1 if diff <= 0 else REDUCAO.get(diff, 0)
        p = 2 ** (s.N - 1) * (1 + 0.1 * s.est) * red * 1.2
        pb = 0.3 * 2 ** (s.D - 1) * (1 + 0.1 * s.dest) if s.D >= m and s.D > 0 else 0
        return p, pb

    def joga_bloco(s):
        m, hp, hp_esp, valor, ttl = s.sorteia()
        p, pb = s.poder(m)
        tot = p + pb
        if tot == 0:
            dt = 3; quebrou = False
        else:
            bt = hp / tot
            if REACAO + bt <= ttl: dt = REACAO + bt; quebrou = True
            elif REACAO + hp_esp / tot <= ttl * 1.2: dt = ttl; quebrou = False  # tentou e perdeu
            else: dt = 3; quebrou = False                                       # deixou ir
        dt += INTERVALO
        s.avanca(dt * (1 + OCIOSO))
        s.blocos += 1
        if quebrou: s.entrega(valor)
        else: s.perdidos += 1

    def entrega(s, v):
        if s.E == 0:
            g = v * ANTES_EXTRATOR * s.mult; s.din += g; s.ganho["na_hora"] += g; return
        g = v * NA_HORA * s.mult; s.din += g; s.ganho["na_hora"] += g
        cap = 4 + 2 * s.E + (DEPOSITO if s.terreno else 0)
        if len(s.fila) < cap: s.fila.append(v); return
        i = min(range(len(s.fila)), key=lambda j: s.fila[j])
        if s.fila[i] < v:
            g = s.fila[i] * VENDA_RAPIDA; s.fila.pop(i); s.fila.append(v)
        else: g = v * VENDA_RAPIDA
        g *= s.mult; s.din += g; s.ganho["venda_rapida"] += g

    def avanca(s, dt):
        tremor = (s.t % TREMOR_CICLO) > TREMOR_CICLO - TREMOR_DUR and s.ponte
        d = dano_total(s.dn) * (2 if tremor else 1)
        if not getattr(s, "offline", False):
            pass
        while len(s.ext) < s.E: s.ext.append(0.0)
        for i in range(len(s.ext)):
            orc = d * dt
            while orc > 1e-9:
                if s.ext[i] <= 1e-9:
                    if not s.fila: break
                    s.ext[i] = s.fila.pop(0)
                tira = min(orc, s.ext[i]); s.ext[i] -= tira; orc -= tira
                s.din += tira * s.mult; s.ganho["extracao"] += tira * s.mult
        s.t += dt

    # ---- compras ----
    def opcoes(s):
        o = []
        b = s.bioma()
        if s.N < 15:
            o.append(("picareta", PICARETA[s.N + 1]))
            if s.est < 5 and s.N >= 2: o.append(("estrela", preco_estrela(PICARETA[s.N + 1], s.est + 1)))
        if s.N >= BROCA_LIBERA and s.D < 15 and s.D < s.N:
            o.append(("broca", BROCA[s.D + 1]))
        if s.D >= 1 and s.D < 15 and s.dest < 5:
            o.append(("estrela_broca", preco_estrela(BROCA[s.D + 1], s.dest + 1)))
        lim = 4 if not s.expA else (8 if not s.expB else 12)
        if s.E < lim:
            if s.E < 2 or (s.E == 2 and s.terreno and s.ponte) or s.E >= 3: o.append(("extrator", EXTRATOR[s.E + 1]))
        if s.E >= 2 and not s.terreno: o.append(("terreno", TERRA["terreno"]))
        if s.terreno and s.D >= 1 and not s.ponte: o.append(("ponte", TERRA["ponte"]))
        if s.E == 4 and not s.expA: o.append(("expA", TERRA["expA"]))
        if s.E == 8 and not s.expB: o.append(("expB", TERRA["expB"]))
        if s.E >= 1 and s.dn < 20 and dano_bioma_min(s.dn + 1) <= b:
            o.append(("dano", dano_preco(s.dn + 1)))
        return o

    TUTORIAL = [("E", 1), ("N", 2), ("E", 2), ("terreno", 1), ("D", 1), ("ponte", 1), ("E", 3), ("E", 4)]
    def compra(s):
        # S08: ordem guiada ate a ilha completa (4 extratores)
        if s.E < 4 and s.R == 0:
            for a, v in s.TUTORIAL:
                cur = getattr(s, a)
                if cur is True or (not isinstance(cur, bool) and cur >= v): continue
                p = {"E": lambda: EXTRATOR[v], "N": lambda: PICARETA[v], "D": lambda: BROCA[v],
                     "terreno": lambda: TERRA["terreno"], "ponte": lambda: TERRA["ponte"]}[a]()
                if s.din >= p:
                    s.din -= p; nome = {"E": "extrator", "N": "picareta", "D": "broca"}.get(a, a)
                    s.gasto[nome] = s.gasto.get(nome, 0) + p
                    if isinstance(cur, bool): setattr(s, a, True); s.marca(a)
                    else: setattr(s, a, v); s.marca({"E": "E", "N": "P", "D": "B"}[a] + str(v))
                return
            return
        while True:
            o = s.opcoes()
            if not o: return
            nome, preco = min(o, key=lambda x: x[1])
            if s.din < preco: return
            s.din -= preco; s.gasto[nome] = s.gasto.get(nome, 0) + preco
            if nome == "picareta": s.N += 1; s.est = 0; s.marca(f"P{s.N}")
            elif nome == "estrela": s.est += 1
            elif nome == "broca": s.D += 1; s.dest = 0; s.marca(f"B{s.D}")
            elif nome == "estrela_broca": s.dest += 1
            elif nome == "extrator": s.E += 1; s.marca(f"E{s.E}")
            elif nome == "dano": s.dn += 1; s.marca(f"D{s.dn}")
            else: setattr(s, nome, True); s.marca(nome)

    def marca(s, k):
        if k not in s.marcos: s.marcos[k] = s.t

    def renda_ilha(s): return s.E * dano_total(s.dn)

def fmt_t(sec):
    if sec < 60: return f"{sec:.0f} s"
    if sec < 3600: return f"{int(sec // 60)} min {int(sec % 60):02d}"
    return f"{int(sec // 3600)} h {int(sec % 3600 // 60):02d}"

def roda(rebirths=0, seed=1, ate=None, limite_h=40):
    j = Jogador(rebirths, seed)
    while j.t < limite_h * 3600:
        j.joga_bloco(); j.compra()
        if ate and ate(j): break
    return j

def media_marcos(seeds=8, rebirths=0, limite_h=30):
    todos = {}
    for sd in range(1, seeds + 1):
        j = roda(rebirths, sd, ate=lambda x: x.N >= 15 and x.E >= 12, limite_h=limite_h)
        for k, v in j.marcos.items(): todos.setdefault(k, []).append(v)
    return {k: sorted(v)[len(v) // 2] for k, v in todos.items() if len(v) >= seeds // 2}

if __name__ == "__main__":
    seed = int(sys.argv[1]) if len(sys.argv) > 1 else 1
    mm = media_marcos()
    for k in sorted(mm, key=mm.get): print(f"{k:10s} {fmt_t(mm[k])}")
