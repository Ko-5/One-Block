"""S04 v0.3 — ilha em grade de quadrados (16 studs), esteira em T com colunas por fora dos extratores."""
import sys, cairosvg

OUT = sys.argv[1]
FONT = "DejaVu Sans"
C = dict(
    sky="#cfe9fb", cloud="#ffffff", island="#8fd17a", edge="#5a8f3e", dirt="#a0703f",
    block="#8a5a2b", blocktop="#6cc24a", belt="#555b66", lit="#ffd34d", locked="#b8bec8",
    mach="#ff8c42", ghost="#ffd9bf", depo="#9b6bd6", cofre="#f2b705", broca="#4a90d9",
    text="#1d2433", ponte="#d9b98c", exp="#c9e8b8", grid="#79b866",
)
T = 16  # studs por quadrado


class Svg:
    def __init__(self, w, h):
        self.w, self.h, self.p = w, h, []

    def add(self, s):
        self.p.append(s)

    def rect(self, x, y, w, h, fill, stroke="none", sw=1, dash=None, rx=0, op=1):
        if w < 0: x, w = x + w, -w
        if h < 0: y, h = y + h, -h
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<rect x="{x:.1f}" y="{y:.1f}" width="{w:.1f}" height="{h:.1f}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d} opacity="{op}"/>')

    def circle(self, x, y, r, fill, stroke="none", sw=1, dash=None, op=1):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        self.add(f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{r:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d} opacity="{op}"/>')

    def line(self, pts, stroke, sw=2, dash=None, arrow=False, cap="butt"):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        a = ' marker-end="url(#arr)"' if arrow else ""
        p = " ".join(f"{x:.1f},{y:.1f}" for x, y in pts)
        self.add(f'<polyline points="{p}" fill="none" stroke="{stroke}" stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="{cap}"{d}{a}/>')

    def text(self, x, y, s, size=12, weight="normal", anchor="middle", fill=None):
        fill = fill or C["text"]
        s = s.replace("&", "&amp;").replace("<", "&lt;")
        self.add(f'<text x="{x:.1f}" y="{y:.1f}" font-family="{FONT}" font-size="{size}" font-weight="{weight}" text-anchor="{anchor}" fill="{fill}">{s}</text>')

    def render(self, path):
        head = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}">'
                '<defs><marker id="arr" markerWidth="8" markerHeight="8" refX="6" refY="4" orient="auto">'
                '<path d="M0,0 L8,4 L0,8 z" fill="#1d2433"/></marker></defs>')
        svg = head + "".join(self.p) + "</svg>"
        open(path.replace(".png", ".svg"), "w").write(svg)
        cairosvg.svg2png(bytestring=svg.encode(), write_to=path)


def ext_pos(m):
    """Extrator m -> quadrado (i, j). Ímpares à esquerda, pares à direita; linhas 2..7."""
    k = (m + 1) // 2
    return (-1 if m % 2 else 1, 1 + k)


# Estados da ilha
def state(step):
    """Retorna dict com quadrados, extratores, ponte, frente, linhas fantasmas."""
    tiles = {(0, 0)}
    ext = 0
    front = bridge = False
    ghost_rows = []
    if step >= 1:   # 1º extrator: linha do T + coluna esquerda da linha 2
        tiles |= {(i, 1) for i in range(-2, 3)} | {(-2, 2), (-1, 2)}
        ext = 1
    if step >= 2:   # 2º extrator: resto da linha 2
        tiles |= {(0, 2), (1, 2), (2, 2)}
        ext = 2
    if step >= 3:   # terreno da frente
        tiles |= {(-2, 0), (-1, 0), (1, 0), (2, 0)}
        front = True
    if step >= 4:   # ponte
        bridge = True
    if step >= 5:   # extratores 3 e 4: linha 3 -> TAMANHO NORMAL
        tiles |= {(i, 3) for i in range(-2, 3)}
        ext = 4
    if step >= 6:   # expansão A: linhas 4-5, E5-E8
        tiles |= {(i, j) for i in range(-2, 3) for j in (4, 5)}
        ext = 8
    if step >= 7:   # expansão B: linhas 6-7, E9-E12
        tiles |= {(i, j) for i in range(-2, 3) for j in (6, 7)}
        ext = 12
    return dict(tiles=tiles, ext=ext, front=front, bridge=bridge, broca=step >= 4)


def draw_island(s, ox, oy, S, st, labels=False, ghosts=True, slots_upto=None):
    q = T * S
    X = lambda i: ox + i * q          # centro do quadrado
    Y = lambda j: oy - j * q
    tiles = st["tiles"]
    # fantasmas (lote reservado)
    if ghosts:
        for i in range(-2, 3):
            for j in range(0, 8):
                if (i, j) not in tiles:
                    s.rect(X(i) - q / 2, Y(j) - q / 2, q, q, C["exp"], C["edge"], 0.8, dash="4,4", op=0.55)
    for (i, j) in tiles:
        s.rect(X(i) - q / 2, Y(j) - q / 2, q, q, C["island"], C["grid"], 1)
    # borda de terra na frente dos quadrados da linha 0
    for i in range(-2, 3):
        if (i, 0) in tiles:
            s.rect(X(i) - q / 2, Y(0) + q / 2, q, 2.5 * S, C["dirt"])
    # ponte
    if st["bridge"]:
        s.rect(X(0) - 5 * S, Y(0) + q / 2 + 2.5 * S, 10 * S, 12 * S, C["ponte"], "#a8875a", 1.2)

    n = st["ext"]
    bw = 3.4 * S
    if n >= 1:
        top_l = max([ext_pos(m)[1] for m in range(1, n + 1) if m % 2] + [1])
        top_r = max([ext_pos(m)[1] for m in range(1, n + 1) if not m % 2] + [1])
        xl = -2 if n >= 1 else 0
        xr = 2 if n >= 2 else 0
        # haste do bloco até o T
        s.line([(X(0), Y(0) - 3.5 * S), (X(0), Y(1))], C["belt"], bw)
        # T
        s.line([(X(xl), Y(1)), (X(xr), Y(1))], C["belt"], bw, cap="square")
        # colunas por fora
        s.line([(X(-2), Y(1)), (X(-2), Y(top_l) - 0.45 * q)], C["belt"], bw, cap="square")
        if n >= 2:
            s.line([(X(2), Y(1)), (X(2), Y(top_r) - 0.45 * q)], C["belt"], bw, cap="square")
        # vagas: 4 no T
        for vx in (-1.25, -0.6, 0.6, 1.25):
            if vx > 0 and n < 2:
                continue
            s.rect(X(vx) - 1.2 * S, Y(1) - 1.2 * S, 2.4 * S, 2.4 * S, C["lit"], "#7a6a20", 0.8, rx=2)
    # extratores e vagas ao lado
    shown = slots_upto or 0
    for m in range(1, 13):
        i, j = ext_pos(m)
        owned = m <= n
        slot = (i, j) in tiles
        if not owned and not (slot and m <= max(shown, n)):
            if not (slot and labels):
                continue
        fill = C["mach"] if owned else C["ghost"]
        s.rect(X(i) - 4.5 * S, Y(j) - 4.5 * S, 9 * S, 9 * S, fill, "#b05a1a", 1.3, dash=None if owned else "4,3", rx=3)
        # "boca" virada para o centro
        bx = X(i) + (-1 if i > 0 else 1) * 4.5 * S
        s.rect(bx - 0.8 * S, Y(j) - 2 * S, 1.6 * S, 4 * S, "#7a3a10")
        if S >= 3:
            s.text(X(i), Y(j) + 4, f"E{m}", max(8, int(S * 1.7)), "bold")
        if owned:
            for dy in (-0.25, 0.25):
                s.rect(X(2 * i) - 1.2 * S, Y(j + dy) - 1.2 * S, 2.4 * S, 2.4 * S, C["lit"], "#7a6a20", 0.8, rx=2)
    # bloco + broca + jogador
    s.rect(X(0) - 3 * S, Y(0) - 3 * S, 6 * S, 6 * S, C["block"], "#4d2f12", 1.5, rx=2)
    s.rect(X(0) - 3 * S, Y(0) - 3 * S, 6 * S, 2 * S, C["blocktop"], rx=2)
    if n >= 0:
        s.circle(X(0), Y(0) + 5.5 * S, 1.6 * S, "#ffffff", "#333", 1)
    if st["front"]:
        s.circle(X(-2), Y(0), 5 * S, C["depo"], "#5a3a8a", 1.5)
        s.rect(X(-1) - 2.5 * S, Y(0) - 2.5 * S, 5 * S, 5 * S, "#e6e6ff", "#77a", 1.2, rx=2)
        s.rect(X(1) - 3 * S, Y(0) - 3 * S, 6 * S, 6 * S, C["cofre"], "#9a7400", 1.5, rx=2)
        s.rect(X(2) - 2.5 * S, Y(0) - 1.5 * S, 5 * S, 3 * S, "#fff4d6", "#a88", 1, rx=1)
    if st["broca"]:
        s.rect(X(0) + 4 * S, Y(0) - 6 * S, 3.5 * S, 3.5 * S, C["broca"], "#234", 1, rx=1)

    if not labels:
        return
    t = lambda x, y, txt, sz=11, w="normal", a="middle": s.text(x, y, txt, sz, w, a)
    t(X(0), Y(0) + 4, "BLOCO", 10, "bold")
    t(X(0), Y(0) + 8 * S, "você", 9)
    t(X(0) + 6 * S, Y(0) - 6.8 * S, "broca", 9, "bold")
    t(X(-2), Y(0) + 4, "DEPÓSITO", 9, "bold")
    t(X(-1), Y(0) + 4.5 * S, "vitrine", 9)
    t(X(1), Y(0) + 5 * S, "COFRE", 9, "bold")
    t(X(2), Y(0) + 4 * S, "♥ curtidas", 9)
    t(X(0), Y(0) + q / 2 + 11 * S, "PONTE → praça", 10, "bold")
    t(X(0), Y(2) + 4, "corredor", 10)
    t(X(0), Y(2) + 16, "livre", 10)
    t(X(0), Y(1) - 2.2 * S, "T", 10, "bold")


def legend(s, x, y, items, size=12):
    for k, (col, txt, dash) in enumerate(items):
        yy = y + k * 23
        s.rect(x, yy - 12, 18, 16, col, "#555", 1, dash="4,3" if dash else None, rx=3)
        s.text(x + 26, yy + 1, txt, size, anchor="start")


# ---------- Figura 1: ilha no tamanho normal + lote reservado ----------
S = 4.4
W, H = 1260, 900
s = Svg(W, H)
s.rect(0, 0, W, H, C["sky"])
s.text(30, 40, "S04 · Ilha em quadrados (vista de cima) · v0.4 APROVADA", 22, "bold", "start")
s.text(30, 64, "Tamanho NORMAL (fim do tutorial): 4 × 5 quadrados, 4 extratores. Tracejado = lote reservado para as 2 expansões. 1 quadrado = 16 studs [SUPOSIÇÃO].", 13, anchor="start")
ox, oy = 360, 760
draw_island(s, ox, oy, S, state(5), labels=True)
q = T * S
# marcações de linha
for j, lab in [(0, "linha 0 · frente"), (1, "linha 1 · T"), (2, "E1 E2"), (3, "E3 E4"), (4, "Exp. A"), (5, "Exp. A"), (6, "Exp. B"), (7, "Exp. B")]:
    s.text(ox + 2.5 * q + 14, oy - j * q + 4, lab, 11, "bold" if j < 4 else "normal", "start")
# esboço lado a lado (leitura)
legend(s, 760, 120, [
    (C["block"], "Bloco (o quadrado inicial)", False),
    (C["belt"], "Esteira: sobe do bloco, T, e sobe pelas laterais", False),
    (C["lit"], "Vaga da esteira (cabe bloco)", False),
    (C["mach"], "Extrator (boca virada para o centro)", False),
    (C["ghost"], "Lugar de extrator da expansão", True),
    (C["exp"], "Quadrado ainda não construído", True),
    (C["depo"], "Depósito fixo 30 (contador)", False),
    (C["cofre"], "Cofre (dinheiro offline)", False),
])
s.text(760, 330, "Minha leitura do seu esboço:", 14, "bold", "start")
for k, l in enumerate([
    "• O bloco fica embaixo; a esteira sobe reta e abre em T.",
    "• Cada braço vai para a borda e SOBE pela lateral,",
    "  por fora das colunas de extratores.",
    "• 2 extratores de cada lado, um em cima do outro,",
    "  virados para o centro; o meio fica livre.",
    "• Cada extrator puxa o bloco que passa ao lado dele.",
    "",
    "Crescer = a ilha ganha linhas para trás:",
    "• Normal: linhas 0–3 (4 extratores, igual ao esboço).",
    "• Expansão A: linhas 4–5 (E5–E8).",
    "• Expansão B: linhas 6–7 (E9–E12).",
    "",
    "Vagas: 4 no T + 2 ao lado de cada extrator",
    "(4 extr. = 12 · 8 extr. = 20 · 12 extr. = 28).",
]):
    s.text(760, 356 + k * 21, l, 13, anchor="start")
s.rect(760, 670, q, 8, "#1d2433"); s.text(760 + q / 2, 694, "1 quadrado = 16 studs", 11)
s.text(760, 730, "Normal: 80 × 64 studs · com as 2 expansões: 80 × 128.", 13, anchor="start")
s.render(f"{OUT}/S04-ilha-layout.png")

# ---------- Figura 2: do quadrado ao tamanho normal (tutorial) ----------
S2 = 1.7
q2 = T * S2
steps = [
    (0, "0 · Um quadrado", "quebre o bloco: $ na hora"),
    (1, "1 · 1º extrator", "~20 s · T + coluna esq."),
    (2, "2 · 2º extrator", "~1–2 min · coluna direita"),
    (3, "3 · Terreno da frente", "~2–3 min · depósito, cofre"),
    (4, "4 · Ponte + broca", "~3–5 min · praça e Ferraria"),
    (5, "5 · Tamanho normal", "~5–7 min · E3 e E4"),
    (6, "Expansão A", "depois · E5–E8"),
    (7, "Expansão B", "depois · E9–E12"),
]
W2, H2 = 1260, 560
s = Svg(W2, H2)
s.rect(0, 0, W2, H2, C["sky"])
s.text(30, 38, "S04 · Do quadrado ao tamanho normal (tutorial) e depois", 20, "bold", "start")
for k, (step, a, b) in enumerate(steps):
    ox = 90 + k * 155
    oy = 420
    if k >= 6:
        s.rect(ox - 70, 70, 140, 420, "#e3f1ff", "#9ab", 1, dash="5,4", rx=8)
    draw_island(s, ox, oy, S2, state(step), labels=False, ghosts=True)
    s.text(ox, 480, a, 12, "bold")
    s.text(ox, 498, b, 10)
s.text(30, 540, "Passos 0–5 = tutorial (≈ 7 min; a Picareta 2 entra entre os passos 1 e 2, ≤ 45 s). Expansões A e B ficam para depois (preço no ECONOMY). Tempos [SUPOSIÇÃO].", 12, anchor="start")
s.render(f"{OUT}/S04-ilha-evolucao.png")

# ---------- Figura 3: mapa do servidor ----------
S3 = 1.4
W, H = 1400, 820
s = Svg(W, H)
s.rect(0, 0, W, H, C["sky"])
ox, oz = 380, 410
X = lambda x: ox + x * S3
Y = lambda z: oz + z * S3
s.text(30, 40, "S04 · Mapa do servidor · vista de cima · v0.4 APROVADA", 22, "bold", "start")
s.text(30, 64, "Estrutura do gênero (bases lado a lado + zona segura com barracas + zonas em sequência), traçado e nomes nossos. Cada lote = 80 × 128 studs. [SUPOSIÇÃO]", 13, anchor="start")
s.rect(X(-200), Y(-30), 400 * S3, 60 * S3, "#efe6cf", "#a8875a", 2, rx=14)
s.text(X(-190), Y(-20), "PRAÇA FLUTUANTE (zona segura)", 12, "bold", "start")
for x, a, b, c in [(-130, "FERRARIA", "picaretas, broca", "e estrelas"), (-45, "PLACARES", "+ meta do", "servidor"),
                   (45, "LOJA", "passes e", "cosméticos"), (130, "TORNEIO", "semanal", "")]:
    s.rect(X(x - 22), Y(-12), 44 * S3, 24 * S3, "#fff", "#a8875a", 1.5, rx=6)
    s.text(X(x), Y(-3), a, 11, "bold"); s.text(X(x), Y(3), b, 9); s.text(X(x), Y(8), c, 9)
for sign, nums in ((-1, (1, 2, 3)), (1, (4, 5, 6))):
    for cx, num in zip((-128, 0, 128), nums):
        front = sign * 46
        # lote reservado
        z0 = min(front, front + sign * 128)
        s.rect(X(cx - 40), Y(z0), 80 * S3, 128 * S3, C["exp"], C["edge"], 1.2, dash="5,4", rx=6, op=0.7)
        # parte construída (normal = 64 de fundo) nas ilhas 1, 2, 4; quadrado só na 3; normal+A na 5; tudo na 6
        built = {1: 64, 2: 64, 3: 16, 4: 96, 5: 64, 6: 128}[num]
        w = 16 if built == 16 else 80
        zb0 = min(front, front + sign * built)
        s.rect(X(cx - w / 2), Y(zb0), w * S3, built * S3, C["island"], C["edge"], 2, rx=4)
        p0 = min(sign * 30, front); p1 = max(sign * 30, front)
        if built > 16:
            s.rect(X(cx - 5), Y(p0), 10 * S3, (p1 - p0) * S3, C["ponte"], "#a8875a", 1)
        bz = front + sign * 8
        s.rect(X(cx - 3), Y(bz - 3), 6 * S3, 6 * S3, C["block"])
        lab = {1: "normal", 2: "normal", 3: "1 quadrado (novato)", 4: "normal + Exp. A", 5: "normal", 6: "completa"}[num]
        s.text(X(cx), Y(front + sign * 150) + (4 if sign > 0 else 0), f"Ilha {num} · {lab}", 11, "bold")
# caverna
s.rect(X(200), Y(-8), 30 * S3, 16 * S3, "#8a8070", "#555", 1.5)
s.text(X(215), Y(-12), "entrada", 10)
x = 230
for nome, col in [("Prado", "#8fd17a"), ("Doce", "#f7b6d2"), ("Cristal", "#9fd8f0"), ("Lava", "#f08a5d"), ("Espaço", "#6f62b5")]:
    if nome is None:
        s.circle(X(x + 34), Y(0), 34 * S3, "#f5d0d0", "#b55", 2.5)
        s.text(X(x + 34), Y(-8), "SALÃO DO", 11, "bold"); s.text(X(x + 34), Y(-1), "CHEFE-BLOCO", 11, "bold")
        s.text(X(x + 34), Y(8), "(meio da caverna,", 9); s.text(X(x + 34), Y(14), "aberto a todos)", 9)
        x += 68
        continue
    s.rect(X(x), Y(-34), 60 * S3, 68 * S3, col, "#2a2540", 2, rx=8, op=0.95)
    s.text(X(x + 30), Y(-20), "Etapa", 10); s.text(X(x + 30), Y(-12), nome, 12, "bold")
    for vx, vz in ((14, 4), (40, 14), (26, 22), (46, -4)):
        s.rect(X(x + vx) - 3, Y(vz) - 3, 6, 6, "#ffffff", "#333", 1)
    x += 60
s.rect(X(230), Y(-40), (x - 230) * S3, 80 * S3, "none", "#3b3550", 4, rx=12)
s.text(X(230), Y(-58), "CAVERNA (dentro de uma montanha flutuante)", 12, "bold", "start")
s.text(X(230), Y(-48), "cada etapa mais funda = bioma mais raro · portão por nível de picareta", 11, anchor="start")
s.text(X(230), Y(50), "◻ = veio de minério (ondas) · tremor: todos voltam para a praça", 11, anchor="start")

legend(s, 40, 770, [(C["island"], "Parte construída", False)], size=12)
legend(s, 240, 770, [(C["exp"], "Lote reservado", True)], size=12)
s.text(470, 772, "Quem acabou de entrar tem só o quadrado (Ilha 3). Chefão não tem área: é uma variação rara do bloco na própria ilha.", 12, anchor="start")
s.render(f"{OUT}/S04-mapa-servidor.png")
print("ok")
