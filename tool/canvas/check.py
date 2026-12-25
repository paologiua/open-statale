"""Draws the boards in Chromium and compares them with Flutter's pictures."""

import sys, os, glob, asyncio
from playwright.async_api import async_playwright
from PIL import Image, ImageChops
import numpy as np
from convert import IMG, HERE, W

B = W + "/project"
import base64, re

ASS = {}
for k, (u, _) in IMG.items():
    p = (
        HERE + "/assets/qr.png"
        if k == "qr"
        else (
            HERE + f"/assets/{k}.svg"
            if k.startswith("wordmark")
            else W + f"/app/assets/illustrations/{k}.svg"
        )
    )
    ASS[u] = (open(p, "rb").read(), "image/png" if k == "qr" else "image/svg+xml")
FONT = "".join(
    "@font-face{font-family:Figtree;font-weight:%s;src:url(data:font/ttf;base64,%s)}"
    % (w, base64.b64encode(open(W + f"/app/assets/fonts/Figtree-{n}.ttf", "rb").read()).decode())
    for w, n in (
        (400, "Regular"),
        (500, "Medium"),
        (600, "SemiBold"),
        (700, "Bold"),
        (800, "ExtraBold"),
    )
    if os.path.exists(W + f"/app/assets/fonts/Figtree-{n}.ttf")
)


async def main(names):
    os.makedirs(W + "/shots", exist_ok=True)
    res = []
    async with async_playwright() as p:
        b = await p.chromium.launch()
        ctx = await b.new_context(viewport={"width": 1300, "height": 900})

        async def route(r):
            u = r.request.url
            if "/_blob/" in u:
                d, t = ASS.get(
                    u.split("/_blob/")[1],
                    (b'<svg xmlns="http://www.w3.org/2000/svg"/>', "image/svg+xml"),
                )
                await r.fulfill(body=d, content_type=t)
            elif u.startswith("http://board/"):
                await r.fulfill(body=cur[r.request.frame.page], content_type="text/html")
            else:
                await r.abort()

        cur = {}
        await ctx.route("**/*", route)
        sem = asyncio.Semaphore(6)

        async def one(n):
            async with sem:
                pg = await ctx.new_page()
                s = open(f"{B}/{n}.dc.html").read()
                body = s.split("</helmet>")[1].split("</x-dc>")[0]
                css = re.search(r"<style>(.*?)</style>", s, re.S).group(1)
                cur[pg] = (
                    f"<!doctype html><meta charset=utf-8><style>{FONT}{css}</style><body>{body}"
                )
                await pg.goto("http://board/")
                await pg.evaluate("document.fonts.ready")
                el = await pg.query_selector("body > *:not(style)")
                await el.screenshot(path=f"{W}/shots/{n}.png")
                await pg.close()

        await asyncio.gather(*[one(n) for n in names])
        await b.close()


def diff(n, ref):
    a = Image.open(f"{W}/shots/{n}.png").convert("RGB")
    r = Image.open(ref).convert("RGB")
    if a.size != r.size:
        return 100, a.size, r.size
    d = np.asarray(
        ImageChops.difference(
            a.resize((a.width // 2, a.height // 2), Image.BOX),
            r.resize((r.width // 2, r.height // 2), Image.BOX),
        )
    ).max(2)
    return round(float((d > 60).mean() * 100), 2), None, None


if __name__ == "__main__":
    names = sys.argv[1:] or [os.path.basename(p)[:-8] for p in glob.glob(B + "/*.dc.html")]
    asyncio.run(main(names))
    res = []
    for n in names:
        s, d = (n[:-5], "dark") if n.endswith("Scuro") else (n, "light")
        ref = f"{W}/out/{s}.{d}.png"
        if os.path.exists(ref):
            res.append((diff(n, ref), n))
    for (d, _, _), n in sorted(res, reverse=True, key=lambda q: q[0][0])[:10]:
        print(f"{d:6.2f}% {n}")
    print("mean", round(sum(r[0][0] for r in res) / max(1, len(res)), 2), len(res))
