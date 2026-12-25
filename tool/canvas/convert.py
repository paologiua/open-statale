"""Turns the tree captured from a scene into an editable board (.dc.html):
boxes become flex containers, texts stay texts, icons become inline SVG."""

import json, re, os, html
from urllib.parse import unquote
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
W = os.path.join(ROOT, "build", "canvas")


def package(name):
    """Where the app takes the package [name] from."""
    ps = json.load(open(W + "/app/.dart_tool/package_config.json"))["packages"]
    return unquote(next(p["rootUri"] for p in ps if p["name"] == name).removeprefix("file://"))


_f = {}


def font(ff):
    if "Lucide" in ff:
        if "L" not in _f:
            t = TTFont(package("forui_lucide") + "/assets/lucide.ttf")
            _f["L"] = (t, t.getGlyphSet(), t.getBestCmap(), t["head"].unitsPerEm, t["hhea"].ascent)
        return _f["L"]
    k = (
        "Phosphor-" + ff.split("Phosphor")[-1].strip("-")
        if ff.split("Phosphor")[-1].strip("-") and "Regular" not in ff
        else "Phosphor"
    )
    if k not in _f:
        t = TTFont(package("phosphoricons_flutter") + "/lib/fonts/" + k + ".ttf")
        _f[k] = (t, t.getGlyphSet(), t.getBestCmap(), t["head"].unitsPerEm, t["hhea"].ascent)
    return _f[k]


def glyph(ff, cp):
    t, gs, cm, u, asc = font(ff)
    p = SVGPathPen(gs, ntos=lambda v: f"{v:.1f}".rstrip("0").rstrip("."))
    s = 256 / u
    h = t["hhea"].ascent - t["hhea"].descent
    off = (h - u) / 2
    gs[cm[cp]].draw(TransformPen(p, (s, 0, 0, -s, 0, (asc - off) * s)))
    return p.getCommands()


# The pictures, by their id among the assets of the canvas.
IMG = {
    "sitting_reading": (
        "3a2891bf1157f0877f3b847bc37d75f5",
        "Una persona legge su una sedia, accanto a una pila di libri",
    ),
    "reading": ("5c847bf22a97e32f92767e72b844a398", "Una persona legge seduta a terra"),
    "meditating": ("77c92f70873c33316e182fa14d3ec8c3", "Una persona medita a gambe incrociate"),
    "groovy": ("246e8704ba894c003998a4ab47208971", "Una persona balla"),
    "running": ("cbc030e33ca239114438989f15a96847", "Una persona corre"),
    "strolling": ("891ae10bc9d962ecb8ce9dc27eb35dcd", "Una persona passeggia"),
    "chilling": ("09ee5ab82ad572c9919ffc7d4bc82d70", "Una persona si riposa sdraiata"),
    "clumsy": ("55827673fc4611d7a72b00a873fd1df5", "Una persona inciampa tra i fogli"),
    "wordmark": ("7700e40e8ea2161278621577cc5ea922", "openStatale"),
    "wordmark-ink": ("0f744703b89f4ea193239f0a474188b6", "openStatale"),
    "wordmark-white": ("9aa5aa00c2d55a36c18ce63cb463bfe2", "openStatale"),
    "qr": ("d7dea8e54662d5537ced96926852a91d", "QR code della prenotazione"),
}


def f(v):
    v = round(v, 1)
    return str(int(v)) if v == int(v) else str(v)


def px(v):
    return "0" if abs(v) < 0.05 else f(v) + "px"


def col(c):
    return c[:7] if c.endswith("FF") and len(c) == 9 else c


def clear(c):
    return len(c) == 9 and c.endswith("00")


_seq = [0]


class N:
    def __init__(s, t, r):
        _seq[0] += 1
        s.seq = _seq[0]
        s.t = t
        s.r = r
        s.kids = []
        s.bg = None
        s.bd = None
        s.sides = {}
        s.rad = None
        s.sh = []
        s.svg = []
        s.blur = None
        s.tap = False
        s.label = ""
        s.header = False
        s.flex = 0
        s.clip = False
        s.d = {}
        s.op = 1
        s.syn = False

    @property
    def x(s):
        return s.r[0]

    @property
    def y(s):
        return s.r[1]

    @property
    def w(s):
        return s.r[2]

    @property
    def h(s):
        return s.r[3]

    @property
    def b(s):
        return s.r[1] + s.r[3]

    @property
    def e(s):
        return s.r[0] + s.r[2]

    def vis(s):
        return bool(s.bg or s.bd or s.sides or s.sh or s.svg or s.blur or s.clip or s.op < 1)

    def text(s):
        return s.t in ("text", "field") or any(k.text() for k in s.kids)

    def leaf(s):
        return s.t != "box"


def near(a, b, t=0.7):
    return all(abs(p - q) <= t for p, q in zip(a, b))


def ops(n, o):
    R = n.r
    for p in o:
        k = p["k"]
        if k in ("unknown", "layer", "paragraph") or clear(p.get("c", "")):
            continue
        c = col(p["c"])
        if k == "rrect" and p.get("blur"):
            r = p["r"]
            n.sh.append(
                f"{px(r[0]+r[2]/2-R[0]-R[2]/2)} {px(r[1]+r[3]/2-R[1]-R[3]/2)} {px((p['blur']-.5)/.57735*1)} {px((r[2]-R[2])/2)} {c}"
            )
            continue
        if k == "rrect":
            r = p["r"]
            rad = [min(q, min(r[2], r[3]) / 2 if q < 900 else 999) for q in p["rad"]]
            if r[2] <= 0 or r[3] <= 0:
                continue
            sw = p.get("sw")
            if sw is None and near(r, R, 1.1) and not n.bg:
                n.bg = c
                n.rad = rad
                continue
            if sw and near([r[0] - sw / 2, r[1] - sw / 2, r[2] + sw, r[3] + sw], R, 1.1):
                n.bd = (sw, c)
                n.rad = n.rad or [q + sw / 2 if q else 0 for q in rad]
                continue
            m = N("box", r)
            if sw:
                m.r = [r[0] - sw / 2, r[1] - sw / 2, r[2] + sw, r[3] + sw]
                m.bd = (sw, c)
            else:
                m.bg = c
            m.rad = rad
            n.kids.append(m)
            continue
        if k == "drrect":
            if near(p["r"], R, 1.1):
                n.bd = (p["w"], c)
                n.rad = n.rad or p["rad"]
            else:
                m = N("box", p["r"])
                m.bd = (p["w"], c)
                m.rad = p["rad"]
                n.kids.append(m)
            continue
        if k == "path":
            b = p.get("b")
            if (
                b
                and "sw" not in p
                and p["d"].count("M") == 1
                and (b[2] <= 3 or b[3] <= 3)
                and b[2] * b[3] > 0
            ):
                if b[3] <= 3 and abs(b[2] - R[2]) < 1:
                    if abs(b[1] - R[1]) < 0.6:
                        n.sides["top"] = (b[3], c)
                        continue
                    if abs(b[1] + b[3] - R[1] - R[3]) < 0.6:
                        n.sides["bottom"] = (b[3], c)
                        continue
                if b[2] <= 3 and abs(b[3] - R[3]) < 1:
                    if abs(b[0] - R[0]) < 0.6:
                        n.sides["left"] = (b[2], c)
                        continue
                    if abs(b[0] + b[2] - R[0] - R[2]) < 0.6:
                        n.sides["right"] = (b[2], c)
                        continue
                m = N("box", b)
                m.bg = c
                n.kids.append(m)
                continue
            st = (c, p.get("sw"), p.get("cap"))
            if n.svg and n.svg[-1][0] == st:
                n.svg[-1][1].append(p["d"])
            else:
                n.svg.append((st, [p["d"]]))


def union(ks):
    x = min(k.x for k in ks)
    y = min(k.y for k in ks)
    return [x, y, max(k.e for k in ks) - x, max(k.b for k in ks) - y]


DARK = [False]


def build(j, clip):
    t = j["t"]
    if t != "box":
        if t != "text" and t != "field" or j.get("r"):
            n = N(t, j["r"])
            n.d = j
            if t == "text" and any(q.get("widget") for q in j["spans"]):
                q = next(q for q in j["spans"] if q.get("fs"))
                j["lines"] = max(1, round(j["r"][3] / (q["fs"] * (q.get("lh") or 1.2))))
            n.d = j
            n.flex = j.get("flex", 0)
            n.label = j.get("label", "")
            if t == "text":
                n.kids = [k for c in j.get("ch", []) for k in build(c, clip)]
            if n.y >= clip[3] - 0.5 or n.b <= clip[1] + 0.5:
                return []
            if t == "img" and n.w < 1:
                return []
            return [n]
    r = j.get("r")
    flat = j.get("sliver") or r is None or (j.get("ro", "").startswith("layer"))
    if "clip" in j:
        clip = [
            max(clip[0], r[0]),
            max(clip[1], r[1]),
            min(clip[2], r[0] + r[2]),
            min(clip[3], r[1] + r[3]),
        ]
    kids = [k for c in j.get("ch", []) for k in build(c, clip)]
    if j.get("ro", "") == "layer:BackdropFilterLayer":
        n = N("box", [0, 0, 390, 844])
        n.blur = 5 if "blur" in j.get("filter", "") else None
        n.bg = "rgba(0,0,0,.48)" if DARK[0] else "rgba(0,0,0,.2)"
        return [n] + kids
    if flat and not j.get("ops"):
        return kids
    n = N("box", r)
    n.tap = j.get("tap", False) or j.get("button", False)
    n.label = j.get("label", "")
    n.header = j.get("header", False)
    n.flex = j.get("flex", 0)
    n.op = j.get("op", 1)
    ops(n, j.get("ops", []))
    if n.vis() and (n.y >= clip[3] - 0.5 or n.b <= clip[1] + 0.5):
        n.bg = n.bd = None
        n.svg = []
        n.sh = []
        n.sides = {}
    n.kids += kids
    if n.bg and not n.bd and not n.kids and n.b > clip[3]:
        n.r = [n.x, n.y, n.w, clip[3] - n.y]
    if "clip" in j:
        if any(
            k.x < r[0] - 1 or k.e > r[0] + r[2] + 1 or k.y < r[1] - 1 or k.b > r[1] + r[3] + 1
            for k in allk(n)
        ):
            n.clip = True
            n.rad = j["clip"]
    return tidy(n)


def allk(n):
    for k in n.kids:
        yield k
        yield from allk(k)


def tidy(n):
    if n.t != "box":
        return [n]
    # duotone icons
    ic = [k for k in n.kids if k.t == "icon"]
    if len(ic) > 1 and len(ic) == len(n.kids) and all(near(k.r, ic[0].r) for k in ic):
        ic[0].d = dict(ic[0].d, more=[k.d for k in ic[1:]])
        n.kids = [ic[0]]
    plain = not n.vis()
    if not n.kids and plain and not n.tap:
        return []
    if n.header and n.kids:
        q = [k for k in [n] + list(allk(n)) if k.t == "text"]
        if q:
            max(q, key=lambda t: max([z.get("fs", 0) for z in t.d["spans"]])).header = True
        n.header = False
    if len(n.kids) == 1:
        k = n.kids[0]
        if plain and not n.tap:
            k.flex = k.flex or n.flex
            k.label = k.label or n.label
            return [k]
        if k.t == "box" and not (n.tap and k.tap):
            same = near(k.r, n.r)
            if same and (plain or not k.vis()) and not (n.tap and k.vis() and k.clip and False):
                for a in ("bg", "bd", "sides", "rad", "sh", "svg", "blur", "clip"):
                    if getattr(k, a):
                        setattr(n, a, getattr(k, a))
                n.op = min(n.op, k.op)
                n.tap = n.tap or k.tap
                n.label = n.label or k.label
                n.kids = k.kids
            elif (
                same
                and k.bg
                and not (k.bd or k.sides or k.svg or k.sh or k.blur)
                and not (n.sh and n.svg)
            ):
                n.bg = k.bg
                n.tap = n.tap or k.tap
                n.label = n.label or k.label
                n.clip = n.clip or k.clip
                n.rad = n.rad if n.rad and any(n.rad) else k.rad
                n.kids = k.kids
            elif not k.vis() and not k.tap:
                n.kids = k.kids
    return [n]


def ov(a, b, t=0.6):
    return a.x < b.e - t and b.x < a.e - t and a.y < b.b - t and b.y < a.b - t


def split(ks):
    F = list(ks)
    A = []
    while True:
        bad = next(((a, b) for i, a in enumerate(F) for b in F[i + 1 :] if ov(a, b)), None)
        if not bad:
            break
        a, b = bad

        def deco(q):
            return not q.text() and q.t != "icon"

        if deco(a) and not deco(b):
            z = a
        elif deco(b) and not deco(a):
            z = b
        elif a.w * a.h >= b.w * b.h:
            z = b
        else:
            z = a
        F.remove(z)
        A.append(z)
    return F, A


def clus(ks, ax):
    ks = sorted(ks, key=lambda k: k.r[ax])
    out = []
    for k in ks:
        if out and k.r[ax] < max(q.r[ax] + q.r[ax + 2] for q in out[-1]) - 0.6:
            out[-1].append(k)
        else:
            out.append([k])
    return out


def group(ks):
    if len(ks) == 1:
        return ks[0]
    n = N("box", union(ks))
    n.kids = ks
    n.syn = True
    n.flex = 0
    return n


def arrange(F):
    c = clus(F, 1)
    if len(c) > 1:
        return "column", [group(q) for q in c]
    c = clus(F, 0)
    if len(c) > 1:
        return "row", [group(q) for q in c]
    return ("column", F) if len(F) < 2 else ("abs", F)


class Out:
    def __init__(s, name, links, dark):
        s.name = name
        s.links = links
        s.dark = dark
        s.h1 = False
        s.used = set()


def texts(n):
    r = []
    if n.t == "text":
        r.append("".join(q["s"] for q in n.d["spans"]))
    for k in n.kids:
        r += texts(k)
    return r


def spanstyle(q, scale):
    s = [f"font-size:{f(q['fs']*scale)}px", f"font-weight:{q['fw']}"]
    if abs(q["ls"]) > 0.01:
        s.append(f"letter-spacing:{round(q['ls']*scale,2)}px")
    s.append("color:" + col(q["c"]))
    if q.get("u"):
        s.append("text-decoration:underline")
    return s


def esc(t):
    return html.escape(t, quote=False).replace("\n", "<br>").replace("\u00a0", "&nbsp;")


def svgicon(d, w):
    ps = "".join(
        f'<path d="{glyph(q["ff"],q["cp"])}" fill="{col(q["c"])}"></path>'
        for q in [d] + d.get("more", [])
    )
    return (
        f'<svg aria-hidden="true" width="{f(w)}" height="{f(w)}" viewBox="0 0 256 256" style="display:block;flex:none'
        + (f';transform:rotate({f(d["rot"])}deg)' if d.get("rot") else "")
        + f'%s">{ps}</svg>'
    )


def tag(o, sty, inl):
    return "span" if inl else "div"


def emit(n, o, sty, inl, ind):
    """sty: styles given by the parent"""
    I = "  " * ind
    S = list(sty)
    j = lambda S: ";".join(S)
    if n.t == "icon":
        s = svgicon(n.d, n.w)
        return I + s % ((";" + j(S)) if S else "")
    if n.t == "img":
        k = n.d["src"]
        k = "qr" if k.startswith("raster") else os.path.basename(k)[:-4]
        flt = n.d.get("filter", "")
        if k == "wordmark" and flt:
            k = "wordmark-ink"
        u, a = IMG[k]
        al = "" if o.dec else a
        S = [f"width:{f(n.w)}px", f"height:{f(n.h)}px", "display:block", "flex:none"] + S
        if k == "qr":
            S.append("image-rendering:pixelated")
        return f'{I}<img src="/_blob/{u}" alt="{al}" style="{j(S)}">'
    if n.t == "field":
        sp = n.d["spans"]
        v = "".join(q["s"] for q in sp).replace("\u200b", "")
        lab = n.label or o.fieldlab or "Campo"
        ty = "password" if n.d.get("obscure") else "text"
        ph = n.d.get("ph")
        q = (sp or n.d.get("phs") or [{"fs": 15, "fw": 400, "ls": 0, "c": "#222222FF"}])[0]
        S = (
            [
                "width:100%",
                "min-width:0",
                "border:0",
                "outline:0",
                "background:transparent",
                "padding:0",
                "font-family:inherit",
                f"height:{f(max(n.h,20))}px",
            ]
            + spanstyle(q, 1)
            + S
        )
        return (
            f'{I}<input type="{ty}" aria-label="{html.escape(lab)}"'
            + (f' value="{html.escape(v)}"' if v else "")
            + (f' placeholder="{html.escape(ph)}"' if ph else "")
            + f' style="{j(S)}">'
        )
    if n.t == "text":
        d = n.d
        sc = d.get("scale", 1)
        L = d["lines"]
        sp = d["spans"]
        big = max(q["fs"] for q in sp if not q.get("widget")) * sc
        lh = n.h / L
        S0 = spanstyle(next(q for q in sp if not q.get("widget")), sc) + [f"line-height:{f(lh)}px"]
        if d.get("over"):
            S0 += (
                ["overflow:hidden", "text-overflow:ellipsis", "white-space:nowrap"]
                if d.get("max") == 1
                else [
                    "overflow:hidden",
                    "display:-webkit-box",
                    f"-webkit-line-clamp:{d['max']}",
                    "-webkit-box-orient:vertical",
                ]
            )
        elif L == 1 or brk(n):
            S0.append("white-space:nowrap")
        if d["align"] == "center":
            S0.append("text-align:center")
        if d["align"] in ("end", "right"):
            S0.append("text-align:right")
        ks = list(n.kids)
        body = ""
        base = spanstyle(next(q for q in sp if not q.get("widget")), sc)
        first = True
        # the first words set the style of the whole text
        real = [q for q in sp if not q.get("widget")]
        if real and sp[0].get("widget"):
            S0 = spanstyle(real[0], sc) + [
                z
                for z in S0
                if z.split(":")[0] not in ("font-size", "font-weight", "letter-spacing", "color")
            ]
            base = spanstyle(real[0], sc)
        for i, q in enumerate(sp):
            if q.get("widget"):
                if ks:
                    k = ks.pop(0)
                    m = "margin-right:4px" if not body else "margin-left:4px"
                    if k.t == "icon":
                        body += svgicon(k.d, k.w).replace(
                            "display:block;flex:none%s",
                            "display:inline-block;vertical-align:-2px;" + m,
                        )
            else:
                ss = spanstyle(q, sc)
                dif = [z for z in ss if z not in base]
                if any(z.startswith("letter-spacing") for z in base) and not any(
                    z.startswith("letter-spacing") for z in ss
                ):
                    dif.append("letter-spacing:0")
                body += esc(q["s"]) if not dif else f'<span style="{j(dif)}">{esc(q["s"])}</span>'
        t = "span" if inl else "p"
        if n.header:
            if not o.h1:
                t = "h1"
                o.h1 = True
            else:
                t = "h2"
            if inl:
                t = "span"
        if t == "span":
            S0.append("display:block") if not any(z.startswith("display") for z in S0) else 0
        return f'{I}<{t} style="{j(S0+S)}">{body}</{t}>'
    # box
    href = None
    if n.tap and not o.inside:
        href = o.link(n)
    inter = n.tap and not o.inside
    T = "a" if href else "button" if inter else ("span" if inl else "div")
    if T == "button":
        S0 = ["border:0", "background:transparent", "padding:0", "text-align:left"]
    else:
        S0 = []
    bw = {q: 0 for q in ("top", "right", "bottom", "left")}
    if n.bg:
        S0 = [z for z in S0 if not z.startswith("background")] + ["background:" + n.bg]
    over_ = False
    if n.bd and any(
        k.x < n.x + n.bd[0] - 0.4 or k.e > n.e - n.bd[0] + 0.4 or k.y < n.y + n.bd[0] - 0.4
        for k in n.kids
    ):
        over_ = True
        top = [k for k in n.kids if k.bg and k.w >= n.w - 2.5]
        if top and not n.bg:
            n.bg = top[0].bg
            S0.append("background:" + n.bg)
        for k in allk(n):
            if (
                k.t == "box"
                and k.bg == n.bg
                and not k.bd
                and not k.tap
                and not (k.rad and any(k.rad))
            ):
                k.bg = None
    if over_:
        S0 += [f"outline:{f(n.bd[0])}px solid {n.bd[1]}", f"outline-offset:-{f(n.bd[0])}px"]
    elif n.bd:
        S0 = [z for z in S0 if z != "border:0"] + [f"border:{f(n.bd[0])}px solid {n.bd[1]}"]
        bw = dict.fromkeys(bw, n.bd[0])
    if "bottom" in n.sides and any(k.b > n.b - n.sides["bottom"][0] + 0.4 for k in n.kids):
        w, c = n.sides.pop("bottom")
        S0.append(f"box-shadow:inset 0 -{f(w)}px 0 {c}")
    for q, (w, c) in n.sides.items():
        S0.append(f"border-{q}:{f(w)}px solid {c}")
        bw[q] = w
    if n.rad and any(n.rad):
        rr = n.rad
        S0.append(
            "border-radius:" + (px(rr[0]) if len(set(rr)) == 1 else " ".join(px(q) for q in rr))
        )
    if n.sh:
        S0.append("box-shadow:" + ", ".join(n.sh))
    if n.blur:
        S0 += [f"backdrop-filter:blur({n.blur}px)", f"-webkit-backdrop-filter:blur({n.blur}px)"]
    if n.op < 1:
        S0.append(f"opacity:{n.op}")
    if n.clip:
        S0.append("overflow:hidden")
        if (
            not n.root
            and any(k.b > n.b + 1 for k in n.kids)
            and not any(q.startswith("height") for q in S)
        ):
            S += [f"height:{f(n.h)}px", "box-sizing:border-box", "flex:none"]
    # hints of the empty fields
    fs = [k for k in n.kids if k.t == "field"]
    for k in fs:
        for q in list(n.kids):
            if q.t == "text" and ov(q, k, 0):
                if not "".join(z["s"] for z in k.d["spans"]).replace("\u200b", ""):
                    k.d["ph"] = "".join(z["s"] for z in q.d["spans"])
                    k.d["phs"] = q.d["spans"]
                n.kids.remove(q)
            elif q.t == "box" and not q.text() and q.w < 4 and ov(q, k, 0):
                n.kids.remove(q)
    F, A = split(n.kids)
    mode, F2 = arrange(F)
    if mode == "abs":
        A = sorted(n.kids, key=n.kids.index)
        F2 = []
    rel = bool(A or n.svg)
    pos = any(z.startswith("position:") for z in S)
    if rel and not pos:
        S0.append("position:relative")
    lab = ""
    if inter:
        t = texts(n)
        if not t or (n.label and not t):
            lab = f' aria-label="{html.escape(n.label or ("Mostra password" if any("Lucide" in q.d.get("ff","") for q in allk(n) if q.t=="icon") else "Attiva o disattiva" if 40<n.w<70 and n.h<50 else "Apri"))}"'
    ii = inl or T == "button"
    was = o.inside
    o.inside = o.inside or inter
    pre = []
    post = []
    if n.svg:
        ps = ""
        for (c, sw, cap), ds in n.svg:
            d = "".join(ds)
            ps += (
                f'<path d="{d}" fill="none" stroke="{c}" stroke-width="{f(sw or 1)}"'
                + (f' stroke-linecap="{cap}"' if cap else "")
                + ' stroke-linejoin="round"></path>'
                if sw is not None
                else f'<path d="{d}" fill="{c}"></path>'
            )
        pre.append(
            f'{I}  <svg aria-hidden="true" width="{f(n.w)}" height="{f(n.h)}" viewBox="{f(n.x)} {f(n.y)} {f(n.w)} {f(n.h)}" style="position:absolute;left:{px(-bw["left"])};top:{px(-bw["top"])};overflow:visible">{ps}</svg>'
        )
    fi = min([n.kids.index(k) for k in F], default=0)
    A = sorted(A, key=lambda k: min([k.seq] + [q.seq for q in allk(k)]))
    for k in A:
        st = ["position:absolute", f'left:{px(k.x-n.x-bw["left"])}', f'top:{px(k.y-n.y-bw["top"])}']
        if k.t == "box" or (k.t == "text" and k.d["lines"] > 1):
            st += [f"width:{f(k.w)}px"]
        if k.t == "box":
            st += [f"height:{f(k.h)}px", "box-sizing:border-box"]
        (pre if n.kids.index(k) < fi else post).append(emit(k, o, st, ii, ind + 1))
    mid = []
    cl, ct, cr, cb = n.x + bw["left"], n.y + bw["top"], n.e - bw["right"], n.b - bw["bottom"]
    z = (
        ["position:relative"]
        if pre and n.svg or any(True for k in A if n.kids.index(k) < fi)
        else []
    )
    if F2:
        S0.append("display:flex")
        if mode == "column":
            S0.append("flex-direction:column")
            pl = max(0, min(k.x for k in F2) - cl)
            full = [k for k in F2 if k.w >= 0.0]
            pr = max(0, cr - max(k.e for k in F2))
            cen = all(abs((k.x + k.e) / 2 - (cl + cr) / 2) <= 1 for k in F2)
            wide = max(F2, key=lambda k: k.w)
            # hugging texts say nothing of the right padding
            nh = [k for k in F2 if not hugs(k)]
            if not cen:
                pr = max(
                    0,
                    min(
                        [cr - k.e for k in nh],
                        default=(
                            pr
                            if len({f(k.e) for k in F2}) == 1 and len(F2) > 1 and pr < pl
                            else min(pr, pl)
                        ),
                    ),
                )
            if (
                cen
                and any(k.w < cr - cl - pl - pr - 1 or hugs(k) for k in F2)
                and not (len(F2) == 1 and F2[0].t == "box" and not hugs(F2[0]))
            ):
                S0.append("align-items:center")
                if (all(hugs(k) for k in F2) and pl > 24.5) or any(
                    q.startswith("width:") or (q.startswith("flex:") and "none" not in q) for q in S
                ):
                    pl = pr = 0
                center = True
            else:
                center = False
            pt = F2[0].y - ct
            pb = max(0, cb - F2[-1].b)
            neg = min(0, pt)
            pt = max(0, pt)
            if n.root:
                pb = 0
            elif pb > pt + 40 and pb > 48:
                S0 += [f"min-height:{f(n.h)}px", "box-sizing:border-box"]
                pb = 0
            gaps = [b.y - a.b for a, b in zip(F2, F2[1:])]
            uni = gaps and max(gaps) - min(gaps) <= 0.6 and gaps[0] > 0.5
            if uni:
                S0.append(f"gap:{f(gaps[0])}px")
            for i, k in enumerate(F2):
                st = []
                if not i and neg < -0.3:
                    st.append(f"margin-top:{f(neg)}px")
                if i and not uni and abs(gaps[i - 1]) > 0.3:
                    st.append(f"margin-top:{f(gaps[i-1])}px")
                L = cl + pl
                R = cr - pr
                stretch = k.x <= L + 0.6 and k.e >= R - 0.6
                if center:
                    if k.t != "icon" and k.t != "img" and not hugs(k):
                        st.append(f"width:{f(k.w)}px")
                        (st.append("box-sizing:border-box") if k.t == "box" else 0)
                elif k.t in ("icon", "img"):
                    if k.x - L > 0.6:
                        st.append(
                            "align-self:flex-end"
                            if abs(R - k.e) < 0.6
                            else f"margin-left:{f(k.x-L)}px"
                        )
                elif not stretch:
                    off = k.x - L
                    mid_ = k.t != "text" and off > 0.6 and abs((k.x + k.e) / 2 - (L + R) / 2) <= 1
                    if not hugs(k) and abs(R - k.e) < 0.7:
                        mid.append(emit(k, o, st + [f"margin-left:{f(off)}px"] + z, ii, ind + 1))
                        continue
                    if mid_:
                        st.append("align-self:center")
                    elif abs(R - k.e) < 0.7 and off > 0.6:
                        st.append("align-self:flex-end")
                    elif k.t == "box" or off > 0.6:
                        st.append("align-self:flex-start")
                    if not mid_ and off > 0.6 and "align-self:flex-end" not in st:
                        st.append(f"margin-left:{f(off)}px")
                    if not hugs(k):
                        st.append(f"width:{f(k.w)}px")
                        (st.append("box-sizing:border-box") if k.t == "box" else 0)
                mid.append(
                    emit(k, o, st + (z if k.t in ("box", "text", "field") else z), ii, ind + 1)
                )
        else:
            pl = F2[0].x - cl
            gaps = [b.x - a.e for a, b in zip(F2, F2[1:])]
            free = cr - F2[-1].e
            over = F2[-1].e > cr + 1
            isflex = [k.flex > 0 or (k.syn and any(q.flex for q in k.kids)) for k in F2]
            real = any(isflex) and free <= max(pl, 16) + 0.7 and not over
            fl = [isflex[i] and real for i in range(len(F2))]
            pt = max(0, min(k.y for k in F2) - ct)
            pb = max(0, cb - max(k.b for k in F2))
            mc = (ct + cb) / 2
            if all(abs((k.y + k.b) / 2 - mc) <= 1.1 for k in F2):
                al = "center"
            elif all(abs(k.y - F2[0].y) <= 0.6 for k in F2):
                al = "flex-start"
            elif all(abs(k.b - F2[0].b) <= 0.6 for k in F2):
                al = "flex-end"
            else:
                al = "start"
            pr = free if real else 0
            auto = (
                not real
                and not over
                and len(F2) > 1
                and hugs(F2[-1])
                and free <= max(pl, 16) + 0.7
                and not hugw(n, S)
            )
            if auto:
                pr = free
            elif not real and not over and hugw(n, S):
                pr = free
            nu = sum(fl) > 1 and max(gaps) - min(gaps) > 0.6
            eq = (
                len(F2) == len([1 for q in fl if q])
                and max(k.w for k in F2) - min(k.w for k in F2) < 1
            )
            uni = gaps and max(gaps) - min(gaps) <= 0.6 and gaps[0] > 0.5
            S0.append("align-items:" + ("flex-start" if al == "start" else al))
            if uni and not auto:
                S0.append(f"gap:{f(gaps[0])}px")
            for i, k in enumerate(F2):
                st = []
                if nu and i and fl[i]:
                    st = [f"width:{f(k.e-F2[i-1].e)}px", "flex:none"] + (
                        ["text-align:right"]
                        if k.t == "text"
                        else ["align-items:flex-end", "box-sizing:border-box"]
                    )
                    mid.append(emit(k, o, st + z, ii, ind + 1))
                    continue
                if i and gaps[i - 1] > 0.3 and (not uni or auto):
                    st.append(
                        "margin-left:auto"
                        if auto and gaps[-1] > 13 and i == len(F2) - 1
                        else f"margin-left:{f(gaps[i-1])}px"
                    )
                if i and gaps[i - 1] < -0.3:
                    st.append(f"margin-left:{f(gaps[i-1])}px")
                if fl[i]:
                    st += [f"flex:{k.flex or 1} 1 0", "min-width:0"]
                    (st.append("box-sizing:border-box") if k.t == "box" else 0)
                elif k.t == "box" or k.t == "text":
                    if not hugs(k):
                        st += [f"width:{f(k.w)}px", "flex:none"]
                        (st.append("box-sizing:border-box") if k.t == "box" else 0)
                    elif over:
                        st.append("flex:none")
                if al == "start" and k.y - ct - pt > 0.4:
                    st.append(f"margin-top:{f(k.y-ct-pt)}px")
                mid.append(emit(k, o, st + z, ii, ind + 1))
        if n.root:
            pb = 0
        P = [pt, pr, pb, pl]
        P = [0 if abs(q) < 0.3 else q for q in P]
        if any(P):
            S0 = [q for q in S0 if q != "padding:0"]
            S0.append(
                "padding:"
                + (
                    px(P[0])
                    if len({f(q) for q in P}) == 1
                    else (
                        f"{px(P[0])} {px(P[1])}"
                        if f(P[0]) == f(P[2]) and f(P[1]) == f(P[3])
                        else " ".join(px(q) for q in P)
                    )
                )
            )
    else:
        if not any(q.startswith("width") for q in S) and not any(
            "flex:" in q and "none" not in q for q in S
        ):
            S0.append(f"width:{f(n.w)}px")
        if not any(q.startswith("height") for q in S):
            S0.append(f"height:{f(n.h)}px")
        S0.append("box-sizing:border-box")
        if ii or T == "a":
            S0.append("display:block")
        if "flex:none" not in S and not any(q.startswith("position:absolute") for q in S):
            S0.append("flex:none")
    if n.root:
        S0 += [
            f"width:{f(n.w)}px",
            f"height:{f(n.h)}px",
            "box-sizing:border-box",
            "overflow:hidden",
            "font-family:Figtree, sans-serif",
        ]
    o.inside = was
    inner = "\n".join(pre + mid + post)
    at = f' href="{href}"' if href else ' type="button"' if T == "button" else ""
    return (
        f'{I}<{T}{at}{lab} style="{j(S0+[q for q in S if q not in S0])}">'
        + (f"\n{inner}\n{I}" if inner else "")
        + f"</{T}>"
    )


N.root = False


def hugw(n, S):
    return (
        not n.root
        and not any(q.startswith(("width", "flex:1", "flex:2")) for q in S)
        and hugs(n)
        and any(q.startswith(("align-self", "position:absolute", "margin-left")) for q in S)
    )


def brk(n):
    return (
        n.d["lines"] > 1 and "".join(q["s"] for q in n.d["spans"]).count("\n") == n.d["lines"] - 1
    )


def hugs(n):
    if n.t == "text" and brk(n) and not n.d.get("over"):
        return n.d["align"] != "center"
    if n.t == "text":
        return (
            n.d["lines"] == 1
            and not n.d.get("over")
            and (n.w <= (n.d["iw"] or n.d["tw"]) * n.d.get("scale", 1) + 1.5)
        )
    if n.t in ("icon", "img"):
        return True
    if n.t == "field":
        return False
    F, A = split(n.kids)
    m, F2 = arrange(F)
    if m == "abs" or not F2 or n.clip or n.svg:
        return False
    if any(not hugs(k) for k in F2):
        return False
    if any(k.flex for k in F2):
        return False
    if m == "row" and any(b.x - a.e > 24.5 for a, b in zip(F2, F2[1:])):
        return False
    pl = min(k.x for k in F2) - n.x
    pr = n.e - max(k.e for k in F2)
    return abs(pl - pr) < 1.5


HEAD = """<!doctype html>
<html lang="it">
<head>
<meta charset="utf-8">
<title>%s</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Figtree:wght@400;500;600;700;800&amp;display=swap">
<style>body{margin:0} a{color:inherit;text-decoration:none} a:hover{color:inherit;opacity:.85} button{font:inherit;color:inherit;cursor:pointer} h1,h2,h3,p{margin:0} input::placeholder{color:%s;opacity:1}</style>
</helmet>
"""
TAIL = """
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{"$preview": {"width": %d, "height": %d}}'>
class Component extends DCLogic { renderVals() { return {}; } }
</script>
</body>
</html>
"""


def page(title, body, w, h, dark=False):
    return HEAD % (html.escape(title), "#A9A6B2" if dark else "#717171") + body + TAIL % (w, h)


def tree(path):
    d = json.load(open(path))
    R = [0, 0, d["w"], d["h"]]
    ks = build(d["root"], [0, 0, d["w"], d["h"]])
    ks = [k for n in ks for k in (build_root(n))]
    n = N("box", R)
    n.kids = ks
    if len(ks) == 1 and near(ks[0].r, R):
        n = ks[0]
    # solid full-size wrappers
    while (
        len(n.kids) == 1 and n.kids[0].t == "box" and near(n.kids[0].r, R, 1) and not n.kids[0].tap
    ):
        k = n.kids[0]
        for a in ("bg", "rad", "svg", "clip"):
            if getattr(k, a):
                setattr(n, a, getattr(k, a))
        n.kids = k.kids
    # the page painted behind an opaque one of the same size
    n.root = True
    n.clip = False
    n.rad = None
    n.tap = False
    if not n.bg:
        n.bg = "#FFFFFF"
    return n


def build_root(n):
    return [n] if n.kids or n.t != "box" or n.vis() else []


def convert(path, title, linkf, dark):
    DARK[0] = dark
    n = tree(path)
    o = Out(title, None, dark)
    o.inside = False
    o.dec = False
    o.fieldlab = ""
    o.link = lambda m: linkf(m, texts(m))
    # labels of the fields
    al = [k for k in allk(n)]
    fl = [k for k in al if k.t == "field"]
    tx = [k for k in al if k.t == "text"]
    for q in fl:
        up = [t for t in tx if t.b <= q.y + 1 and q.y - t.b < 30 and t.x <= q.x + 2]
        if up:
            q.label = "".join(z["s"] for z in max(up, key=lambda t: t.b).d["spans"])
        elif not q.label:
            q.label = "Cerca"
    return page(title, emit(n, o, [], False, 0), int(n.w), int(n.h), dark), n
