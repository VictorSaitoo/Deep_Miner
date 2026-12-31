"""Desenha toda a pixel art do jogo. Uso: python tools/generate_art.py (precisa de Pillow).

A saída é determinística: rodar de novo sem mudar nada gera os mesmos arquivos.
"""
import math
import random
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent / "assets"
T = 16
OUTLINE = "#17121f"


def rgba(color, alpha=255):
    color = color.lstrip("#")
    return tuple(int(color[i:i + 2], 16) for i in (0, 2, 4)) + (alpha,)


def new(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def save(image, name):
    path = ROOT / "sprites" / name
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)


def strip(frames):
    w, h = frames[0].size
    sheet = new(w * len(frames), h)
    for i, frame in enumerate(frames):
        sheet.paste(frame, (i * w, 0))
    return sheet


def outline(image, color=OUTLINE):
    """Contorno de 1 px em volta do que é opaco."""
    w, h = image.size
    out = image.copy()
    for y in range(h):
        for x in range(w):
            if image.getpixel((x, y))[3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < w and 0 <= y + dy < h and image.getpixel((x + dx, y + dy))[3]:
                    out.putpixel((x, y), rgba(color))
                    break
    return out


# --- Blocos -----------------------------------------------------------------

def ground(rng, base, dark, light, deep, clumps=7):
    """Textura de terreno sem emenda visível: manchas que dão a volta nas bordas."""
    img = Image.new("RGBA", (T, T), rgba(base))
    for color, amount in ((dark, clumps), (light, clumps - 2)):
        for _ in range(amount):
            x, y = rng.randrange(T), rng.randrange(T)
            for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1))[:rng.randint(2, 5)]:
                img.putpixel(((x + dx) % T, (y + dy) % T), rgba(color))
    # Sombra irregular embaixo e à direita: dá para contar os blocos sem uma grade dura.
    for i in range(T):
        if rng.random() < 0.7:
            img.putpixel((i, T - 1), rgba(deep))
        if rng.random() < 0.55:
            img.putpixel((T - 1, i), rgba(deep))
        if rng.random() < 0.3:
            img.putpixel((i, 0), rgba(light))
    return img


def dirt(rng):
    img = ground(rng, "#8a5638", "#744630", "#9f6a45", "#5f3828")
    for _ in range(2):
        x, y = rng.randint(2, 12), rng.randint(2, 12)
        ImageDraw.Draw(img).line([(x, y), (x + 1, y)], fill=rgba("#b98a62"))
    return img


def stone(rng):
    img = ground(rng, "#6d7183", "#5b5e70", "#80869a", "#484a5b", 5)
    draw = ImageDraw.Draw(img)
    x, y = rng.randint(1, 6), rng.randint(3, 11)
    draw.line([(x, y), (x + 4, y), (x + 5, y + 1), (x + 8, y + 1)], fill=rgba("#4f5263"))
    draw.line([(x, y + 1), (x + 4, y + 1)], fill=rgba("#8b91a6"))
    return img


# Pedaços de minério por tamanho: grande (1 no bloco), médio (2) e pequeno (3 ou 4).
PIECES = {
    "coal": (["..####.|.######|#######|#######|.#####.|..###..", "###....|#####..|#######|.######|.######|...###.", "..###...|.######.|########|.#######|..####.."],
             [".###.|#####|#####|.####|..##.", "####.|#####|.####|.###.", "..##.|.####|#####|####."],
             [".##.|####|####|.##.", "###.|####|.###", ".###|####|##.."]),
    # Cobre bruto: caroços arredondados. Ferro bruto: lascas de pedra, mais angulosas.
    "copper": (["..##....|.#####..|#######.|########|.#######|..##.##.", "...##..|.#####.|#######|#######|.######|..###..", ".##.###.|########|########|.######.|..####.."],
               [".##..|####.|#####|.####|..##.", ".###.|#####|####.|.##..", "..##|.###|####|####|.##."],
               [".##.|####|.###", "##.|###|###|.#.", ".##|###|##."]),
    "iron": (["...###..|.######.|########|########|.#######|..####..", ".####...|#######.|########|########|.######.|...###..", "....###.|..######|########|#######.|######..|.###...."],
             ["..##.|#####|#####|####.|.##..", ".###.|#####|#####|..###", "###..|#####|#####|.###."],
             [".##.|####|####|##..", "###.|####|.###", "..##|####|####|.##."]),
    "quartz": (["...#..|..##..|..###.|.####.|.#####|######|######|.####.|..##..", "..#....|.##..#.|.###.##|####.##|#######|.######|..####."],
               [".#..|.##.|####|####|####|.##.|.##.", "..#.|.##.|.###|####|###.|##..", ".#..|.##.|.###|####|.###|..##"],
               [".#.|##.|###|###|.##", ".##|.##|###|##.|##.", ".#.|.##|###|###|.#."]),
}


def shaded(mask, dark, mid, light, sideways=False, spots=None, rng=None):
    """Luz vem de cima; nos cristais, da esquerda, para parecerem facetas."""
    rows = mask.split("|")
    img = new(len(rows[0]), len(rows))
    solid = lambda x, y: 0 <= y < len(rows) and 0 <= x < len(rows[0]) and rows[y][x] == "#"
    for y in range(len(rows)):
        for x in range(len(rows[0])):
            if solid(x, y):
                lit, shade = (solid(x - 1, y), solid(x + 1, y)) if sideways else (solid(x, y - 1), solid(x, y + 1))
                color = light if not lit else dark if not shade else mid
                if spots and rng.random() < 0.34:
                    color = rng.choice(spots)  # pintas do minério bruto
                img.putpixel((x, y), rgba(color))
    return img


def scatter(rng, pieces):
    """Espalha os pedaços com contorno, sem encostar um no outro, para dar para contar."""
    while True:
        taken, layer = set(), new(T, T)
        for piece in pieces:
            for _ in range(60):
                x, y = rng.randint(1, T - 1 - piece.width), rng.randint(1, T - 1 - piece.height)
                near = {(x + px + dx, y + py + dy) for px in range(piece.width) for py in range(piece.height) if piece.getpixel((px, py))[3]
                        for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))}
                if not near & taken:
                    taken |= near
                    if len(pieces) < 4:  # sobra pedra entre os contornos
                        taken |= {(a + dx, b + dy) for a, b in near for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
                    layer.alpha_composite(piece, (x, y))
                    break
            else:
                break
        else:
            return outline(layer, "#2b2a3a")


def ore(kind, dark, mid, light, spots=None):
    def make(rng, amount):
        img = stone(rng)
        size = min(amount, 3) - 1
        pieces = []
        for mask in rng.sample(PIECES[kind][size] * 2, amount):
            piece = shaded(mask, dark, mid, light, kind == "quartz", spots, rng)
            pieces.append(piece.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if rng.random() < 0.5 else piece)
        img.alpha_composite(scatter(rng, pieces))
        return img
    return make


def jump_crystal(draw, dark, mid, light):
    """Irmão do cristal de mineração, com as pontas viradas para cima, como uma seta."""
    for flip in (False, True):
        side = lambda points: [(15 - x if flip else x, y) for x, y in points]
        draw.polygon(side([(6, 5), (1, 10), (1, 13), (6, 10)]), fill=rgba(dark if flip else mid))
        draw.line(side([(5, 5), (1, 9)]), fill=rgba(mid if flip else light))
    draw.polygon([(7, 1), (8, 1), (11, 7), (8, 14), (7, 14), (4, 7)], fill=rgba(mid))
    draw.line([(7, 1), (4, 7)], fill=rgba(light))
    draw.line([(10, 8), (8, 14)], fill=rgba(dark))
    draw.rectangle([7, 6, 8, 7], fill=rgba("#ffffff"))


def crystal(facing_up, dark, mid, light):
    """Cristais que brilham: setas para cima (impulso) ou pontas cruzadas (mineração)."""
    def make(rng):
        img = Image.new("RGBA", (T, T), rgba("#2c2647"))
        base = ground(rng, "#372f58", "#2c2647", "#463c6e", "#211c38", 5)
        img.alpha_composite(base)
        layer = new(T, T)
        draw = ImageDraw.Draw(layer)
        if facing_up:
            jump_crystal(draw, dark, mid, light)
        else:
            draw.polygon([(7, 1), (8, 1), (10, 7), (8, 14), (7, 14), (5, 7)], fill=rgba(mid))
            draw.polygon([(1, 7), (7, 5), (14, 7), (14, 8), (7, 10), (1, 8)], fill=rgba(mid))
            draw.line([(7, 1), (5, 7)], fill=rgba(light))
            draw.line([(1, 7), (6, 5)], fill=rgba(light))
            draw.rectangle([7, 7, 8, 8], fill=rgba("#ffffff"))
            draw.line([(9, 9), (8, 14)], fill=rgba(dark))
        img.alpha_composite(outline(layer, "#17121f"))
        return img
    return make


def metal_wall(rng):
    img = Image.new("RGBA", (T, T), rgba("#3d5256"))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 15, 15], outline=rgba("#263437"))
    draw.line([(1, 1), (14, 1)], fill=rgba("#5d797c"))
    draw.line([(1, 1), (1, 14)], fill=rgba("#4e686b"))
    draw.line([(1, 8), (14, 8)], fill=rgba("#2c3d40"))
    for x, y in ((3, 3), (12, 3), (3, 12), (12, 12)):
        img.putpixel((x, y), rgba("#8fb0b0"))
        img.putpixel((x, y + 1), rgba("#263437"))
    for _ in range(rng.randint(2, 6)):
        x, y = rng.randint(3, 12), rng.randint(9, 13)
        img.putpixel((x, y), rgba("#8a5a3c"))
    return img


GEAR = "..#..|.###.|##.##|.###.|..#.."
SCRAPS = ((GEAR, "#a87a1e", "#e8b93c", "#ffe9a0"), ("####|####|####|.##.", "#6f7a7c", "#a9b4b4", "#e2eded"), ("..##|.###|###.|##..", "#8f5a22", "#c98f2c", "#eec27a"),
          ("######|######", "#6f7a7c", "#a9b4b4", "#e2eded"), (GEAR, "#6b4a34", "#a8734a", "#d6a274"))

BIG_SCRAPS = (("..##.##..|.#######.|###...###|##.....##|.#.....#.|##.....##|###...###|.#######.|..##.##..", "#a87a1e", "#e8b93c", "#ffe9a0"),
              ("#######.|########|########|.######.|..####..", "#6f7a7c", "#a9b4b4", "#e2eded"),
              ("......###|....####.|..####...|####.....|##.......", "#8f5a22", "#c98f2c", "#eec27a"),
              ("###...###|#########|###...###", "#6b4a34", "#a8734a", "#d6a274"))


def scrap(rng, amount):
    img = ground(rng, "#5a4a3c", "#46392f", "#6d5b49", "#342a24", 6)
    pieces = [shaded(*choice) for choice in ([rng.choice(BIG_SCRAPS)] if amount == 1 else rng.sample(SCRAPS, amount))]
    img.alpha_composite(scatter(rng, pieces))
    return img


def dynamite(lit):
    def make(_rng):
        layer = new(T, T)
        draw = ImageDraw.Draw(layer)
        for x in (2, 6, 10):
            draw.rectangle([x, 6, x + 3, 14], fill=rgba("#ff7a5c" if lit else "#d8343a"))
            draw.line([(x, 6), (x, 14)], fill=rgba("#ffd0a0" if lit else "#f4696a"))
            draw.line([(x + 3, 6), (x + 3, 14)], fill=rgba("#9c1f33"))
        draw.rectangle([2, 9, 13, 11], fill=rgba("#3a2a2a"))
        draw.line([(2, 9), (13, 9)], fill=rgba("#6b5147"))
        draw.line([(8, 5), (8, 3), (10, 2), (12, 2)], fill=rgba("#d9c7a0"))
        if lit:
            draw.line([(12, 0), (12, 4)], fill=rgba("#fff3a0"))
            draw.line([(10, 2), (14, 2)], fill=rgba("#fff3a0"))
            layer.putpixel((12, 2), rgba("#ffffff"))
        return outline(layer)
    return make


BLOCKS = {
    "dirt": (dirt, 6), "stone": (stone, 6),
    "impulse_crystal": (crystal(True, "#1f9e62", "#4df08f", "#e4ffb8"), 1),
    "mining_crystal": (crystal(False, "#b02a6a", "#ff5f9e", "#ffd0e4"), 1),
    "metal_wall": (metal_wall, 4),
    "dynamite": (dynamite(False), 1), "dynamite_lit": (dynamite(True), 1),
}

# Escuro, meio, claro e pintas: azinhavre no cobre, ferrugem no ferro.
RAW_COPPER = ("#a3481f", "#dd7434", "#ffb273", ("#4d9c84", "#b9552a", "#f0935a"))
RAW_IRON = ("#7a5344", "#b98f79", "#e9cdb9", ("#9c4f2e", "#9d7462", "#cfa891"))
# Uma linha por quantidade que o bloco solta, na ordem dos .tres; oito desenhos em cada.
ORES = {
    "copper_ore": (ore("copper", *RAW_COPPER), (1, 2, 3)),
    "iron_ore": (ore("iron", *RAW_IRON), (1, 2, 3)),
    "coal_ore": (ore("coal", "#0d0c12", "#1f1d29", "#5a5870"), (1, 2, 3)),
    "quartz_ore": (ore("quartz", "#5aa6d8", "#a5ecff", "#ffffff"), (2, 3, 4)),
    "scrap_pile": (scrap, (1, 2, 3)),
}
ORE_VARIANTS = 8


def blocks():
    for name, (make, amounts) in ORES.items():
        rng = random.Random(name)
        sheet = new(T * ORE_VARIANTS, T * len(amounts))
        for row, amount in enumerate(amounts):
            sheet.paste(strip([make(rng, amount) for _ in range(ORE_VARIANTS)]), (0, row * T))
        save(sheet, f"blocks/{name}.png")
    for name, (make, variants) in BLOCKS.items():
        rng = random.Random(name)
        save(strip([make(rng) for _ in range(variants)]), f"blocks/{name}.png")
    # Grama: cobre o topo do bloco e sobe 3 px acima dele (quadro de 16x20, 4 px acima).
    rng = random.Random("grass")
    frames = []
    for _ in range(6):
        img = new(T, 20)
        for x in range(T):
            depth = rng.choice((3, 3, 4, 4, 5, 6))
            for y in range(depth):
                shade = "#8fd05a" if y == 0 else "#5fae46" if y < depth - 1 else "#3a7d3c"
                img.putpixel((x, 4 + y), rgba(shade))
            if rng.random() < 0.4:
                for y in range(rng.randint(1, 3)):
                    img.putpixel((x, 3 - y), rgba("#8fd05a" if y else "#5fae46"))
        if rng.random() < 0.5:
            x = rng.randint(3, 12)
            img.putpixel((x, 2), rgba("#5fae46"))
            img.putpixel((x, 3), rgba("#5fae46"))
            img.putpixel((x, 1), rgba(rng.choice(("#ffd75e", "#ff8fb4", "#f4f4ff"))))
        frames.append(img)
    save(strip(frames), "blocks/grass.png")
    # Rachaduras: cada estágio soma riscos ao anterior.
    marks = [[(8, 8), (6, 6), (6, 4), (4, 3)], [(8, 8), (10, 9), (11, 12), (13, 13)], [(8, 8), (10, 6), (12, 5), (14, 2)],
             [(8, 8), (6, 10), (3, 11), (2, 14)], [(6, 6), (3, 7), (1, 6)], [(10, 9), (13, 9), (15, 8)], [(6, 10), (7, 13), (6, 15)], [(10, 6), (9, 3), (10, 0)]]
    frames = []
    for count in (1, 3, 5, 8):
        img = new(T, T)
        draw = ImageDraw.Draw(img)
        for mark in marks[:count]:
            draw.line([(x, y + 1) for x, y in mark], fill=(255, 255, 255, 60))
        for mark in marks[:count]:
            draw.line(mark, fill=rgba("#120d18", 235))
        frames.append(img)
    save(strip(frames), "blocks/cracks.png")


# --- Minerador --------------------------------------------------------------

# Tronco e pernas são folhas separadas: dá para minerar andando.
BODY = """
....oooooo....
..ooyyyyyyoo..
.oyyYYyyyyylo.
.oyYYyyyyylLLo
oyyYyyyyyylLLo
odddddddddddoo
.oohhsssssso..
.ohhsssskskso.
.ohhsssskskSo.
.ohbbssssssno.
..obbbssbbbo..
..obBbbbbbbo..
.orrbBbbbbro..
.orRrbbbbrroo.
.orRrubburrro.
.orrruuuuurro.
..oeeeeGGeeo..
..ouuuuuuuUo..
..ovvuuuuuuo..
""".strip().split("\n")
COLORS = {"o": OUTLINE, "y": "#f2b632", "Y": "#ffe07a", "d": "#b9791c", "l": "#cfd6e6", "L": "#fffbd0", "h": "#6e4023", "s": "#f0b98d",
          "S": "#d99a70", "n": "#e09a78", "k": "#2a1c2c", "b": "#8a4f2a", "B": "#a86a3c", "r": "#3a9583", "R": "#2b7468", "u": "#565a86",
          "U": "#6d72a3", "v": "#454870", "e": "#5a3a28", "G": "#f2c14e"}
F = 32
FEET = 27
HIP = 20
SHOULDER = (16, 17)


def leg(foot, lift, far):
    """Perna curta, do quadril ao pé; a de trás é mais escura."""
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    hip = 13 if far else 16
    cloth, side, boot, sole = ("#393c60", "#30324f", "#53301f", "#33201a") if far else ("#565a86", "#454870", "#744629", "#402618")
    bottom = FEET - lift
    for y in range(HIP, bottom - 2):
        x = hip + round(foot * (y - HIP + 1) / (FEET - 2 - HIP))
        draw.line([(x, y), (x + 2, y)], fill=rgba(cloth))
        draw.point((x, y), fill=rgba(side))
    x = hip + foot
    draw.rectangle([x, bottom - 3, x + 2, bottom - 1], fill=rgba(boot))
    draw.point((x + 3, bottom - 2), fill=rgba(boot))
    draw.line([(x, bottom - 1), (x + 3, bottom - 1)], fill=rgba(sole))
    return outline(layer)


def legs(back=(0, 0), front=(0, 0)):
    img = leg(*back, True)
    img.alpha_composite(leg(*front, False))
    return img


def arm(hand, bob, far=False):
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    draw.line([(SHOULDER[0] + (2 if far else -2), SHOULDER[1] + bob), hand], fill=rgba("#2b7468" if far else "#4fb39e"), width=2)
    draw.rectangle([hand[0], hand[1], hand[0] + 1, hand[1] + 1], fill=rgba("#c98f68" if far else "#f0b98d"))
    return outline(layer)


def torso(bob=0, hand=(13, 21), other=None):
    img = arm(other, bob, True) if other else new(F, F)
    body = new(F, F)
    for y, row in enumerate(BODY):
        for x, key in enumerate(row):
            if key != ".":
                body.putpixel((9 + x, 4 + y + bob), rgba(COLORS[key]))
    img.alpha_composite(body)
    img.alpha_composite(arm(hand, bob))
    return img


# Golpe em seis tempos: ergue, segura, desce, acerta e volta. Ângulo da picareta em graus.
SWING = (-128, -118, -70, -8, 28, -50)
METALS = [("#a5713e", "#d6a46a"), ("#d9762c", "#ffc07a"), ("#cfd8e6", "#ffffff")]  # madeira, cobre, ferro
HANDLES = ["#7a4a2a", "#9a6236", "#9a6236"]


def swing(angle):
    """Mão e ponta da picareta neste momento do golpe."""
    a, b = math.radians(max(angle, -100)), math.radians(angle)
    hand = (SHOULDER[0] + math.cos(a) * 5, SHOULDER[1] - 1 + math.sin(a) * 5)
    return tuple(map(round, hand)), (round(hand[0] + math.cos(b) * 8), round(hand[1] + math.sin(b) * 8))


def pickaxe_frame(hand, tip, handle, metal, shine):
    layer = new(F, F)
    draw = ImageDraw.Draw(layer)
    draw.line([hand, tip], fill=rgba(handle), width=2)
    angle = math.atan2(tip[1] - hand[1], tip[0] - hand[0])
    points = []
    for i in range(-5, 6):
        along = -abs(i) ** 1.5 / 4.0
        points.append((tip[0] + math.cos(angle) * along - math.sin(angle) * i, tip[1] + math.sin(angle) * along + math.cos(angle) * i))
    draw.line(points, fill=rgba(metal), width=2)
    draw.line(points[:6], fill=rgba(shine), width=1)
    return outline(layer)


def player():
    cycle = [i / 8 * math.tau for i in range(8)]
    stride = lambda p: (round(2 * math.cos(p)), round(max(0.0, -math.sin(p)) * 2))
    leg_frames = [legs()] + [legs(stride(p + math.pi), stride(p)) for p in cycle]
    leg_frames += [legs((-1, 2), (1, 3)), legs((-2, 1), (1, 0))]  # subindo, caindo
    save(strip(leg_frames), "player/legs.png")
    down = [abs(math.cos(p)) > 0.8 for p in cycle]
    frames = [torso(0), torso(0, (13, 21)), torso(1, (13, 22)), torso(1, (13, 22))]
    frames += [torso(int(low), (13 - round(3 * math.cos(p)), 21 - round(abs(math.cos(p)))), (17 + round(3 * math.cos(p)), 21)) for p, low in zip(cycle, down)]
    frames += [torso(0, (11, 14), (21, 13)), torso(0, (10, 16), (22, 16))]
    frames += [torso(int(angle > -20), swing(angle)[0]) for angle in SWING]
    save(strip(frames), "player/miner.png")
    sheet = new(F * len(SWING), F * len(METALS))
    for level, (metal, shine) in enumerate(METALS):
        for i, angle in enumerate(SWING):
            sheet.paste(pickaxe_frame(*swing(angle), HANDLES[level], metal, shine), (i * F, level * F))
    save(sheet, "player/pickaxe.png")


# --- Mundo ------------------------------------------------------------------

def wall(name, base, dark, light, extra=None):
    rng = random.Random(name)
    size = 64
    img = Image.new("RGBA", (size, size), rgba(base))
    for color, count in ((dark, 60), (light, 26)):
        for _ in range(count):
            x, y, w, h = rng.randrange(size), rng.randrange(size), rng.randint(2, 6), rng.randint(1, 3)
            for dy in range(h):
                for dx in range(w - dy):
                    img.putpixel(((x + dx) % size, (y + dy) % size), rgba(color))
    if extra:
        extra(img, rng)
    save(img, f"world/{name}.png")


def crystals_back(img, rng):
    draw = ImageDraw.Draw(img)
    for _ in range(7):
        x, y, h = rng.randint(6, 56), rng.randint(16, 60), rng.randint(6, 13)
        draw.polygon([(x, y - h), (x + 3, y - h // 2), (x + 2, y), (x - 2, y), (x - 3, y - h // 2)], fill=rgba("#4b3f8c"))
        draw.line([(x, y - h), (x - 3, y - h // 2), (x - 2, y)], fill=rgba("#7a6fd0"))


def ruins_back(img, _rng):
    draw = ImageDraw.Draw(img)
    for y in (0, 32):
        draw.line([(0, y), (63, y)], fill=rgba("#17211f"))
        draw.line([(0, y + 1), (63, y + 1)], fill=rgba("#354744"))
        offset = 0 if y == 0 else 16
        for x in (offset, offset + 32):
            draw.line([(x, y), (x, y + 31)], fill=rgba("#17211f"))
            for dy in (4, 27):
                img.putpixel(((x + 3) % 64, y + dy), rgba("#4f6a66"))
    draw.rectangle([0, 19, 63, 22], fill=rgba("#2c3b39"))
    draw.line([(0, 19), (63, 19)], fill=rgba("#476059"))
    draw.rectangle([44, 17, 48, 24], fill=rgba("#3c504c"))


BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def sky():
    """Entardecer: faixas com pontilhado. A base da imagem fica na superfície."""
    colors = [rgba(c) for c in ("#141233", "#1f1a4a", "#352463", "#573078", "#873f80", "#c25a78", "#f0876a", "#ffc07a")]
    h = 640
    img = new(4, h)
    for y in range(h):
        # Metade de baixo concentra as cores quentes do horizonte.
        t = (y / (h - 1)) ** 2.2 * (len(colors) - 1)
        for x in range(4):
            level = int(t + (BAYER[y % 4][x] + 0.5) / 16.0)
            img.putpixel((x, y), colors[min(level, len(colors) - 1)])
    save(img, "world/sky.png")
    rng = random.Random("stars")
    img = new(256, 256)
    for _ in range(70):
        x, y = rng.randrange(1, 255), rng.randrange(1, 255)
        img.putpixel((x, y), rgba("#ffffff", rng.choice((90, 140, 220))))
        if rng.random() < 0.12:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                img.putpixel((x + dx, y + dy), rgba("#cfd0ff", 90))
    save(img, "world/stars.png")
    rng = random.Random("clouds")
    img = new(512, 96)
    draw = ImageDraw.Draw(img)
    for cx, cy, size in ((60, 30, 26), (190, 64, 34), (320, 22, 20), (430, 56, 30)):
        puffs = [(cx + rng.randint(-size, size), cy + rng.randint(-3, 3), rng.randint(5, 10)) for _ in range(7)]
        for shade, dy in (("#b3567f", 3), ("#e98b86", 0), ("#ffc3a0", -2)):
            for x, y, r in puffs:
                r2 = r if dy >= 0 else r - 3
                draw.ellipse([x - r2 * 1.8, y + dy - r2 * 0.6, x + r2 * 1.8, y + dy + r2 * 0.6], fill=rgba(shade))
    save(img, "world/clouds.png")
    # Serras distantes: soma de senos com período igual à largura, para repetir sem emenda.
    for name, color, edge, height, waves in (("hills_far", "#6b3a78", "#8a4a86", 78, (2, 5, 11)), ("hills_near", "#3d2759", "#56356f", 48, (3, 7, 13))):
        img = new(512, 96)
        for x in range(512):
            a = x / 512 * math.tau
            top = height * (0.62 + 0.2 * math.sin(a * waves[0]) + 0.12 * math.sin(a * waves[1] + 1) + 0.06 * math.sin(a * waves[2] + 2))
            for y in range(96 - round(top), 96):
                img.putpixel((x, y), rgba(edge if y < 98 - round(top) else color))
        save(img, f"world/{name}.png")


def base():
    """Oficina do minerador, 112x64, com o chão na última linha."""
    img = new(112, 64)
    d = ImageDraw.Draw(img)
    d.rectangle([22, 24, 89, 63], fill=rgba("#7a4c32"))
    for y in range(28, 64, 5):
        d.line([(22, y), (89, y)], fill=rgba("#5d3826"))
    for x in (22, 54, 86):
        d.rectangle([x, 24, x + 3, 63], fill=rgba("#a06a42"))
        d.line([(x, 24), (x, 63)], fill=rgba("#c08a58"))
    for i in range(18):  # telhado
        d.line([(16 + i, 25 - i), (95 - i, 25 - i)], fill=rgba("#a8433f" if i % 4 else "#7c2d38"))
    d.line([(16, 26), (95, 26)], fill=rgba("#5a2030"))
    d.rectangle([72, 2, 78, 14], fill=rgba("#6d7183"))
    d.rectangle([71, 1, 79, 3], fill=rgba("#484a5b"))
    d.rectangle([31, 34, 47, 46], fill=rgba("#5d3826"))  # janela acesa
    d.rectangle([32, 35, 46, 45], fill=rgba("#ffd97a"))
    d.line([(39, 35), (39, 45)], fill=rgba("#a06a42"))
    d.line([(32, 40), (46, 40)], fill=rgba("#a06a42"))
    d.rectangle([62, 38, 79, 63], fill=rgba("#3a2430"))  # porta
    d.rectangle([64, 40, 77, 63], fill=rgba("#8d5a38"))
    d.line([(70, 40), (70, 63)], fill=rgba("#6b4029"))
    d.rectangle([74, 51, 75, 53], fill=rgba("#ffd75e"))
    d.rectangle([49, 14, 63, 21], fill=rgba("#f2d9a0"))  # placa com picareta
    d.line([(53, 20), (59, 16)], fill=rgba("#7a4c32"))
    d.line([(56, 15), (60, 15), (61, 19)], fill=rgba("#484a5b"))
    d.rectangle([4, 52, 15, 63], fill=rgba("#9a6236"))  # caixote
    d.rectangle([4, 52, 15, 63], outline=rgba("#c08a58"))
    d.line([(5, 62), (14, 53)], fill=rgba("#c08a58"))
    d.line([(101, 34), (101, 63)], fill=rgba("#6b4029"), width=2)  # poste com lampião
    d.line([(96, 34), (102, 34)], fill=rgba("#6b4029"))
    d.rectangle([94, 36, 98, 42], fill=rgba("#fff0a8"))
    d.rectangle([94, 35, 98, 35], fill=rgba("#484a5b"))
    save(outline(img), "world/base.png")
    img = new(32, 6)
    d = ImageDraw.Draw(img)
    d.rectangle([0, 0, 31, 5], fill=rgba("#b9824e"))
    d.line([(0, 0), (31, 0)], fill=rgba("#e6b67c"))
    d.line([(0, 5), (31, 5)], fill=rgba("#5d3826"))
    for x in (0, 16):
        d.line([(x, 1), (x, 5)], fill=rgba("#7a4c32"))
        img.putpixel((x + 3, 2), rgba("#5d3826"))
        img.putpixel((x + 12, 2), rgba("#5d3826"))
    save(img, "world/platform.png")


def world():
    wall("wall_mine", "#33232a", "#291b23", "#402d33")
    wall("wall_crystal", "#2a2354", "#211b45", "#352c68", crystals_back)
    wall("wall_complex", "#22302f", "#1c2827", "#2a3a38", ruins_back)
    sky()
    base()


def explosion():
    """6 quadros de 96x96; o raio máximo bate com os 2,5 blocos quebrados."""
    rng = random.Random("boom")
    blobs = [(i * 2.4 + rng.uniform(-0.2, 0.2), math.sqrt((i + 0.5) / 34), rng.uniform(8, 13)) for i in range(34)]
    frames = []
    for i in range(6):
        img = new(96, 96)
        d = ImageDraw.Draw(img)
        reach = (0.35, 0.75, 1.0, 1.0, 1.0, 1.0)[i] * 30
        shrink = (1.0, 1.0, 0.9, 0.7, 0.45, 0.25)[i]
        layers = (("#5b3444", 1.0), ("#e5552f", 0.85), ("#ffb03a", 0.6), ("#fff6c8", 0.3))
        for n, (color, scale) in enumerate(layers[:4 if i < 3 else 5 - i if i < 5 else 1]):
            for angle, distance, size in blobs:
                r = size * shrink * scale
                x, y = 48 + math.cos(angle) * reach * distance, 48 + math.sin(angle) * reach * distance
                d.ellipse([x - r, y - r, x + r, y + r], fill=rgba(color))
        frames.append(img)
    save(strip(frames), "effects/explosion.png")


# --- Ícones -----------------------------------------------------------------

def icon(name, *shapes):
    img = new(T, T)
    d = ImageDraw.Draw(img)
    for kind, points, color, *width in shapes:
        fill = rgba(color)
        if kind == "p":
            d.polygon(points, fill=fill)
        elif kind == "l":
            d.line(points, fill=fill, width=width[0] if width else 1)
        elif kind == "r":
            d.rectangle(points, fill=fill)
        elif kind == "e":
            d.ellipse(points, fill=fill)
    save(outline(img), f"icons/{name}.png")


def nugget(name, dark, mid, light):
    icon(name, ("p", [(2, 9), (5, 4), (10, 3), (13, 7), (12, 12), (5, 13)], mid), ("p", [(5, 13), (8, 9), (13, 8), (12, 12)], dark),
         ("l", [(3, 8), (5, 5), (9, 4)], light), ("r", [6, 7, 7, 7], light))


def icons():
    for name, colors, mask in (("copper", RAW_COPPER, "....###.....|..######....|.########...|.#########..|###########.|############|.###########|.##########.|..####.###..|...##......."),
                               ("iron", RAW_IRON, ".....####...|...#######..|.##########.|############|############|############|.###########|.##########.|..########..|....####....")):
        *shades, spots = colors
        img = new(T, T)
        img.alpha_composite(shaded(mask, *shades, False, spots, random.Random(name + " bruto")), (2, 3))
        save(outline(img), f"icons/{name}.png")
    nugget("coal", "#15131c", "#33303f", "#8b88a3")
    icon("quartz", ("p", [(8, 1), (11, 6), (10, 13), (6, 13), (5, 6)], "#a5ecff"), ("p", [(3, 7), (5, 9), (5, 13), (3, 13), (2, 10)], "#5aa6d8"),
         ("p", [(13, 6), (14, 9), (13, 13), (11, 13), (11, 9)], "#5aa6d8"), ("l", [(8, 2), (6, 6), (7, 12)], "#ffffff"))
    icon("scrap", ("e", [3, 3, 12, 12], "#e8b93c"), ("r", [7, 1, 8, 14], "#e8b93c"), ("r", [1, 7, 14, 8], "#e8b93c"),
         ("e", [5, 5, 10, 10], "#9c7420"), ("r", [7, 7, 8, 8], "#17121f"), ("l", [(4, 5), (6, 3)], "#ffe9a0"))
    img = new(T, T)
    jump_crystal(ImageDraw.Draw(img), "#1f9e62", "#4df08f", "#e4ffb8")
    save(outline(img), "icons/crystal_impulse.png")
    icon("crystal_mining", ("p", [(7, 1), (8, 1), (10, 7), (8, 14), (7, 14), (5, 7)], "#ff5f9e"), ("p", [(1, 7), (7, 5), (14, 7), (14, 8), (7, 10), (1, 8)], "#ff5f9e"),
         ("l", [(7, 2), (5, 7)], "#ffd0e4"), ("r", [7, 7, 8, 8], "#ffffff"))
    for i, (metal, shine) in enumerate(METALS):
        icon(f"pickaxe_{i}", ("l", [(3, 13), (10, 6)], HANDLES[i], 2), ("l", [(4, 3), (8, 3), (12, 7), (12, 11)], metal, 2), ("l", [(4, 2), (8, 2)], shine))
    icon("boots", ("p", [(5, 2), (10, 2), (10, 8), (14, 10), (14, 13), (4, 13)], "#8a5232"), ("r", [4, 12, 14, 13], "#cfd8e6"), ("l", [(6, 3), (6, 10)], "#bd7c4c"),
         ("r", [5, 2, 10, 3], "#d8a070"))
    icon("backpack", ("r", [3, 5, 12, 13], "#b5713c"), ("p", [(3, 5), (5, 2), (10, 2), (12, 5)], "#d08d50"), ("r", [3, 7, 12, 7], "#7a4527"),
         ("r", [5, 9, 10, 12], "#8f552e"), ("r", [7, 7, 8, 9], "#ffd75e"))
    icon("lantern", ("r", [6, 1, 9, 2], "#8d93a5"), ("r", [4, 3, 11, 4], "#5b5e70"), ("r", [5, 5, 10, 11], "#ffc94a"), ("r", [7, 6, 8, 10], "#fffbd0"),
         ("r", [4, 12, 11, 13], "#5b5e70"))
    icon("gloves", ("p", [(4, 6), (5, 2), (11, 2), (12, 7), (11, 10), (5, 10)], "#4aa37a"), ("p", [(2, 5), (4, 6), (5, 9), (3, 8)], "#4aa37a"),
         ("r", [5, 11, 11, 13], "#e6d2a0"), ("l", [(7, 2), (7, 5)], "#2d6e54"), ("l", [(9, 2), (9, 5)], "#2d6e54"))
    icon("amulet", ("l", [(3, 1), (4, 5), (8, 8), (11, 5), (12, 1)], "#e8b93c"), ("p", [(8, 7), (11, 10), (8, 14), (7, 14), (4, 10), (7, 7)], "#a5ecff"),
         ("l", [(7, 8), (5, 10)], "#ffffff"))
    icon("helmet", ("p", [(2, 10), (3, 6), (6, 3), (9, 3), (12, 6), (13, 10)], "#f2b632"), ("r", [1, 10, 14, 11], "#c88a1e"), ("r", [7, 3, 8, 9], "#ffe07a"),
         ("r", [9, 6, 12, 8], "#fffbd0"))
    icon("visor", ("r", [1, 5, 14, 10], "#5b5e70"), ("r", [2, 6, 6, 9], "#5fd4e8"), ("r", [9, 6, 13, 9], "#5fd4e8"), ("l", [(3, 7), (4, 6)], "#ffffff"),
         ("l", [(10, 7), (11, 6)], "#ffffff"))
    icon("heart", ("e", [1, 2, 8, 9], "#e8434f"), ("e", [7, 2, 14, 9], "#e8434f"), ("p", [(1, 7), (14, 7), (8, 14), (7, 14)], "#e8434f"),
         ("r", [4, 4, 5, 5], "#ffb0b0"))


# --- Fonte ------------------------------------------------------------------
# Letras de 5x7: cada par hexadecimal é uma linha; linhas a mais descem abaixo da base.
GLYPHS = """
! 04040404000004|" 0A0A0A|# 0A0A1F0A1F0A0A|$ 040F140E051E04|% 18190204081303|& 0C12140815120D|' 0C0408|( 02040808080402
) 08040202020408|* 0004150E1504|+ 0004041F0404|, 00000000000C0408|- 0000001F|. 00000000000C0C|/ 00010204081000
0 0E11131519110E|1 040C040404040E|2 0E11010204081F|3 1F02040201110E|4 02060A121F0202|5 1F101E0101110E|6 0608101E11110E|7 1F010204080808
8 0E11110E11110E|9 0E11110F01020C|: 000C0C000C0C|; 000C0C00000C0408|< 02040810080402|= 00001F001F|> 08040201020408|? 0E110102040004
@ 0E11010D15150E|A 0E1111111F1111|B 1E11111E11111E|C 0E11101010110E|D 1C12111111121C|E 1F10101E10101F|F 1F10101E101010|G 0E11101711110F
H 1111111F111111|I 0E04040404040E|J 0702020202120C|K 11121418141211|L 1010101010101F|M 111B1515111111|N 11111915131111|O 0E11111111110E
P 1E11111E101010|Q 0E11111115120D|R 1E11111E141211|S 0F10100E01011E|T 1F040404040404|U 1111111111110E|V 11111111110A04|W 1111111515150A
X 11110A040A1111|Y 1111110A040404|Z 1F01020408101F|[ 0E08080808080E|] 0E02020202020E|_ 0000000000001F
a 00000E010F110F|b 1010161911111E|c 00000E1010110E|d 01010D1311110F|e 00000E111F100E|f 0609081C080808|g 00000F11110F010E|h 10101619111111
i 04000C0404040E|j 0200060202120C|k 10101214181412|l 0C04040404040E|m 00001A15151111|n 00001619111111|o 00000E1111110E|p 00001E11111E1010
q 00000F11110F0101|r 00001619101010|s 00000E100E011E|t 08081C08080906|u 0000111111130D|v 00001111110A04|w 0000111115150A|x 0000110A040A11
y 00001111110F010E|z 00001F0204081F|ç 00000E1010110E040C|Ç 0E11101010110E040C|ı 00000C0404040E|→ 0004021F0204|× 0000110A040A11|º 0E110E001F|• 0000000E0E0E
"""
ACCENTS = {"´": ("áéíóúÁÉÍÓÚ", "aeıouAEIOU", (0x02, 0x04)), "`": ("àÀ", "aA", (0x08, 0x04)), "^": ("âêôÂÊÔ", "aeoAEO", (0x04, 0x0A)),
           "~": ("ãõÃÕ", "aoAO", (0x0D, 0x16)), "¨": ("üÜ", "uU", (0x0A, 0x00))}
ASCENT = 10  # 7 da letra + 3 do acento das maiúsculas
LINE = 13


def font():
    rows = {" ": {}}
    for part in GLYPHS.strip().replace("\n", "|").split("|"):
        char, code = part[0], part[2:]
        rows[char] = {i: int(code[i * 2:i * 2 + 2], 16) for i in range(len(code) // 2)}
    for chars, bases, (first, second) in ACCENTS.values():
        for char, letter in zip(chars, bases):
            top = -3 if letter.isupper() else -1
            rows[char] = {**rows[letter], top: first, top + 1: second}
    chars = sorted(rows)
    sheet = new(16 * 8, (len(chars) // 16 + 1) * LINE)
    lines = [f'info face="DeepMiner" size={LINE} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=0 padding=0,0,0,0 spacing=0,0',
             f'common lineHeight={LINE} base={ASCENT} scaleW={sheet.width} scaleH={sheet.height} pages=1 packed=0',
             'page id=0 file="deep_miner.png"', f"chars count={len(chars)}"]
    for i, char in enumerate(chars):
        ox, oy = i % 16 * 8, i // 16 * LINE
        used = [x for bits in rows[char].values() for x in range(5) if bits >> (4 - x) & 1]
        left, right = (min(used), max(used)) if used else (0, 2)
        if char.isdigit():
            left, right = 0, 4  # números alinham em colunas
        for y, bits in rows[char].items():
            for x in range(5):
                if bits >> (4 - x) & 1:
                    sheet.putpixel((ox + x - left, oy + y + 3), (255, 255, 255, 255))
        width = right - left + 1
        lines.append(f"char id={ord(char)} x={ox} y={oy} width={width} height={LINE} xoffset=0 yoffset=0 xadvance={width + 1} page=0 chnl=15")
    sheet.save(ROOT / "fonts" / "deep_miner.png")
    (ROOT / "fonts" / "deep_miner.fnt").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    blocks()
    player()
    world()
    explosion()
    icons()
    font()
    print("arte gerada em", ROOT)
