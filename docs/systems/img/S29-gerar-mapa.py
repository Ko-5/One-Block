"""S29 v0.1 — mapa do servidor (vista de cima), a partir do esboço do Guilherme (05/12).
Uso: python3 S29-gerar-mapa.py saida.png   (precisa de cairosvg)"""
import sys, cairosvg

OUT = sys.argv[1]
S = 1.55          # px por stud
OX, OY = 40, 110  # margem
FONT = "DejaVu Sans"
C = dict(sky="#cfe9fb", praca="#f1e6cf", praca_b="#a8845a", calc="#e2cfa8", ponte="#d9b98c",
         lote="#cde9c0", lote_b="#7aa866", ilha="#8fd17a", ilha_b="#5a8f3e", bloco="#8a5a2b",
         mont="#8b8578", mont_b="#4b463e", cav="#3a3f4b", barraca="#ffffff", txt="#1d2433",
         ferr="#ff8c42", evento="#e05aa8", loja="#4a90d9", plac="#f2b705", meta="#7b5cd6",
         torn="#2fa36b", reb="#9aa3ad")
p = []
def X(s): return OX + s * S
def Y(s): return OY + s * S
def esc(t): return t.replace("&", "&amp;").replace("<", "&lt;")
def rect(x, y, w, h, fill, stroke="none", sw=1.5, rx=0, dash=None, op=1):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    p.append(f'<rect x="{X(x):.1f}" y="{Y(y):.1f}" width="{w*S:.1f}" height="{h*S:.1f}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d} opacity="{op}"/>')
def rpx(x, y, w, h, fill, stroke="none", sw=1.5, rx=0, dash=None):
    d = f' stroke-dasharray="{dash}"' if dash else ""
    p.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}/>')
def text(x, y, s, size=12, w="normal", a="middle", fill=None, px=False):
    xx, yy = (x, y) if px else (X(x), Y(y))
    p.append(f'<text x="{xx:.1f}" y="{yy:.1f}" font-family="{FONT}" font-size="{size}" font-weight="{w}" text-anchor="{a}" fill="{fill or C["txt"]}">{esc(s)}</text>')
def circle(x, y, r, fill, stroke="none", sw=1.5):
    p.append(f'<circle cx="{X(x):.1f}" cy="{Y(y):.1f}" r="{r*S:.1f}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"/>')
def num(x, y, n, col):
    circle(x, y, 6.5, col, "#ffffff", 2)
    text(x, y + 2.6, str(n), 11, "bold", fill="#ffffff")

# --- medidas em studs [SUPOSIÇÃO] ---
LOTE_W, LOTE_D, VAO, PONTE = 80, 128, 24, 24
N = 6
COL_Y0 = 30
COL_H = N * LOTE_W + (N - 1) * VAO           # 600
PX0, PX1 = 100, 280                            # praça (x)
CALC = 18                                      # calçadão (dentro da praça, encostado nas pontes)
LX0 = PX1 + PONTE                              # início dos lotes
MID = COL_Y0 + COL_H / 2

W = int(OX * 2 + (LX0 + LOTE_D + 20) * S + 330)
H = int(OY + (COL_Y0 + COL_H + 30) * S + 70)
p.append(f'<rect width="{W}" height="{H}" fill="{C["sky"]}"/>')
text(OX, 38, "S29 · Mapa do servidor · vista de cima · v0.2 APROVADA", 22, "bold", "start", px=True)
text(OX, 62, "Baseado no esboço do Guilherme: lotes numa coluna à direita, praça no meio, caverna à esquerda. Medidas em studs [SUPOSIÇÃO].", 12.5, a="start", px=True)
text(OX, 80, "Nenhum traçado copiado de outro jogo. Tudo das barracas também abre pelo HUD; no mapa elas são vitrine e ponto de encontro.", 12.5, a="start", px=True)

# montanha da caverna (esquerda) + túnel
rect(0, MID - 120, PX0 + 6, 240, C["mont"], C["mont_b"], 2, rx=40)
text(PX0 / 2 - 4, MID - 92, "MONTANHA", 11, "bold", fill="#f3efe6")
text(PX0 / 2 - 4, MID - 80, "da caverna", 10, fill="#f3efe6")
rect(0, MID - 26, PX0 + 4, 52, C["cav"])
for i, (nm, col) in enumerate([("Prado", "#8fd17a"), ("Doce", "#f4b6d6"), ("Cristal", "#9ad7ee"), ("Lava", "#f08a5d"), ("Espaço", "#7b68c4")]):
    rect(4 + i * 19, MID - 18, 16, 36, col, "#1d2433", 1)
text(PX0 / 2, MID + 40, "etapas descem", 10, fill="#f3efe6")
text(PX0 / 2, MID + 52, "para dentro →", 10, fill="#f3efe6")

# praça
rect(PX0, COL_Y0 - 14, PX1 - PX0, COL_H + 28, C["praca"], C["praca_b"], 2.5, rx=22)
rect(PX1 - CALC, COL_Y0 - 14, CALC, COL_H + 28, C["calc"], "none")
text(PX1 - CALC / 2, COL_Y0 + COL_H + 8, "calçadão", 9.5)
text(PX0 + 12, COL_Y0 + 2, "PRAÇA FLUTUANTE (zona segura)", 12, "bold", "start")

# entrada da caverna (verde do esboço)
rect(PX0 - 4, MID - 30, 16, 60, "#9be35a", "#4d8a1f", 2.5, rx=4)
num(PX0 + 24, MID + 42, 6, C["torn"])
text(PX0 + 34, MID + 41, "Entrada da caverna", 11, "bold", "start")
text(PX0 + 34, MID + 53, "+ relógio do tremor", 10, a="start")
# torneio ao lado da entrada
rect(PX0 + 14, MID + 66, 58, 26, C["barraca"], C["torn"], 2, rx=5)
num(PX0 + 22, MID + 79, 7, C["torn"])
text(PX0 + 47, MID + 77, "Torneio", 10.5, "bold")
text(PX0 + 47, MID + 88, "semanal", 9.5)

# meta do servidor (totem central)
circle(PX0 + 50, COL_Y0 + 120, 18, C["meta"], "#ffffff", 2.5)
text(PX0 + 50, COL_Y0 + 123, "META", 9.5, "bold", fill="#ffffff")
num(PX0 + 26, COL_Y0 + 98, 5, C["meta"])
text(PX0 + 50, COL_Y0 + 150, "Meta do servidor", 10.5, "bold")
text(PX0 + 50, COL_Y0 + 161, "(totem alto)", 9.5)

def barraca(x, y, w, h, n, col, t1, t2, t3=None, dash=None):
    rect(x, y, w, h, C["barraca"], col, 2.5, rx=6, dash=dash)
    rect(x, y, w, 7, col, "none", rx=0)
    num(x + 9, y + 18, n, col)
    text(x + w / 2 + 6, y + 21, t1, 11.5, "bold")
    text(x + w / 2 + 6, y + 33, t2, 9.5)
    if t3: text(x + w / 2 + 6, y + 44, t3, 9.5)

BX = PX1 - CALC - 92
# placares: mural no topo da praça
barraca(PX0 + 14, COL_Y0 + 14, 150, 44, 4, C["plac"], "Mural de placares", "Coleção · Maior peso · Rebirths", "Curtidas · Caverna")
barraca(BX, COL_Y0 + 2 * (LOTE_W + VAO) - 10, 86, 50, 2, C["evento"], "Evento", "Fichas → prêmios", "(fechada fora)")
barraca(BX, MID - 28, 86, 56, 1, C["ferr"], "FERRARIA", "picaretas, brocas", "estrelas")
barraca(BX, COL_Y0 + 4 * (LOTE_W + VAO) - 6, 86, 50, 3, C["loja"], "Loja", "passes, Bloco salvo", "cosméticos")
# lugar reservado rebirth
barraca(PX0 + 16, COL_Y0 + COL_H - 64, 96, 50, 8, C["reb"], "Rebirth?", "lugar reservado", "(decidir no S06)", dash="6 4")
# mirante
rect(PX0 + 120, COL_Y0 + COL_H - 50, 50, 30, "#ffffff", C["praca_b"], 1.5, rx=10, dash="3 3")
text(PX0 + 145, COL_Y0 + COL_H - 32, "bancos", 9.5)

# lotes
estados = ["normal", "novato (1 quadrado)", "normal + Exp. A", "normal", "completa (Exp. B)", "sem dono (névoa)"]
for i in range(N):
    y = COL_Y0 + i * (LOTE_W + VAO)
    rect(LX0, y, LOTE_D, LOTE_W, C["lote"], C["lote_b"], 1.5, rx=4, dash="5 4")
    st = estados[i]
    if st.startswith("novato"):
        rect(LX0, y + 32, 16, 16, C["ilha"], C["ilha_b"], 2, rx=2)
        text(LX0 + 70, y + 44, "sem ponte ainda", 10)
    elif st.startswith("sem dono"):
        rect(LX0, y, LOTE_D, LOTE_W, "#ffffff", "none", op=0.55)
        text(LX0 + 64, y + 44, "lote livre", 10.5)
    else:
        d = 64 if st == "normal" else (96 if "Exp. A" in st else 128)
        rect(LX0, y, d, LOTE_W, C["ilha"], C["ilha_b"], 2, rx=3)
        rect(PX1, y + 32, PONTE, 16, C["ponte"], "#a8845a", 1.5)
    rect(LX0 + 3, y + 37, 8, 6, C["bloco"])
    text(LX0 + LOTE_D + 8, y + 37, f"Lote {i+1}", 11.5, "bold", "start")
    text(LX0 + LOTE_D + 8, y + 50, st, 10, a="start")

# setas de leitura
text(PX1 + PONTE / 2, COL_Y0 - 4, "pontes", 9.5)

# legenda (direita)
LX = X(LX0 + LOTE_D) + 135
ly = Y(COL_Y0) + 4
text(LX, ly, "O que tem no mapa", 14, "bold", "start", px=True); ly += 24
itens = [
    (1, C["ferr"], "Ferraria", "comprar picareta, broca e estrelas"),
    (2, C["evento"], "Barraca do evento", "troca Fichas; fechada fora de evento"),
    (3, C["loja"], "Loja", "Robux: passes, Bloco salvo, cosméticos"),
    (4, C["plac"], "Mural de placares", "sem placar de dinheiro (ECONOMY)"),
    (5, C["meta"], "Meta do servidor", "barra de todos; brilha ao completar"),
    (6, C["torn"], "Entrada da caverna", "relógio: aberta / tremor"),
    (7, C["torn"], "Torneio semanal", "placar da semana + prêmios"),
    (8, C["reb"], "Rebirth (reservado)", "só se o S06 pedir um lugar"),
]
for n, col, t1, t2 in itens:
    p.append(f'<circle cx="{LX+8}" cy="{ly-4}" r="10" fill="{col}" stroke="#fff" stroke-width="2"/>')
    text(LX + 8, ly, str(n), 11, "bold", fill="#ffffff", px=True)
    text(LX + 26, ly - 2, t1, 12, "bold", "start", px=True)
    text(LX + 26, ly + 12, t2, 10.5, a="start", px=True)
    ly += 38
ly += 6
text(LX, ly, "Fora do mapa (só no HUD)", 13, "bold", "start", px=True); ly += 18
for s in ["Missões, presente diário, índice", "Configurações, cofre (fica na ilha)", "Não existe: loja de venda (o bloco", "paga sozinho), salão do chefão,", "roubo, pets."]:
    text(LX, ly, s, 10.5, a="start", px=True); ly += 15
ly += 14
text(LX, ly, "Legenda", 13, "bold", "start", px=True); ly += 16
rpx(LX, ly - 10, 16, 12, C["ilha"], C["ilha_b"]); text(LX + 22, ly, "ilha construída", 10.5, a="start", px=True); ly += 18
rpx(LX, ly - 10, 16, 12, C["lote"], C["lote_b"], dash="4 3"); text(LX + 22, ly, "lote reservado", 10.5, a="start", px=True); ly += 18
rpx(LX, ly - 10, 16, 12, C["bloco"]); text(LX + 22, ly, "o bloco (frente da ilha)", 10.5, a="start", px=True); ly += 18
rpx(LX, ly - 10, 16, 12, "#9be35a", "#4d8a1f"); text(LX + 22, ly, "entrada da caverna", 10.5, a="start", px=True)

text(OX, H - 26, f"Coluna de {N} lotes de {LOTE_W} × {LOTE_D} studs com vão de {VAO}: {COL_H} studs. Do lote mais longe até a caverna: ~{int(COL_H/2 - LOTE_W/2 + PONTE + (PX1-PX0))} studs ≈ {int((COL_H/2 - LOTE_W/2 + PONTE + (PX1-PX0))/16)} s andando (16 studs/s).", 11.5, a="start", px=True)

svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}">' + "".join(p) + "</svg>"
cairosvg.svg2png(bytestring=svg.encode(), write_to=OUT)
print(OUT, W, H)
