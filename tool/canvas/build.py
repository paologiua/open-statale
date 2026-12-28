"""Writes everything that goes on the canvas: boards, links between them, pages
and sections. Takes the live canvas.json, if given, to keep its other keys."""

import glob, sys
from convert import *

OUT = W + "/project"
os.makedirs(OUT, exist_ok=True)
for q in glob.glob(OUT + "/*"):
    os.remove(q)
NAV = {
    "Home": "HomeOggi",
    "Lezioni": "LezioniGiorno",
    "Carriera": "CarrieraPanoramica",
    "Biblioteche": "BibliotechePrenotazioni",
}
TABS = {
    "Home": {
        "Oggi": "HomeOggi",
        "Appelli": "HomeAppelli",
        "Avvisi": "HomeAvvisi",
        "Laboratori": "HomeLaboratori",
    },
    "Lezioni": {
        "Giorno": "LezioniGiorno",
        "Settimana": "LezioniSettimana",
        "Corsi": "LezioniCorsi",
    },
    "Carriera": {"Panoramica": "CarrieraPanoramica", "Libretto": "CarrieraLibretto"},
    "Biblioteche": {"Prenotazioni": "BibliotechePrenotazioni", "Sale": "BibliotecheSale"},
    "Corso": {
        "Panoramica": "CorsoPanoramica",
        "Programma": "CorsoProgramma",
        "Obiettivi": "CorsoObiettivi",
    },
    "Profilo": {
        "Panoramica": "ProfiloPanoramica",
        "Dati": "ProfiloDati",
        "Tasse": "ProfiloTasse",
        "Servizi": "ProfiloServizi",
    },
}
BACK = {
    "Biblioteche": "BibliotechePrenotazioni",
    "BibliotecheSala": "BibliotecheSale",
    "BibliotecheSalaLibera": "BibliotecheSale",
    "BibliotecheSalaChiusa": "BibliotecheSale",
    "BibliotechePass": "BibliotechePassAttivo",
    "BibliotechePdf": "BibliotechePrenotazioneSenzaQr",
    "Corso": "LezioniDettaglio",
    "Esami": "HomeAppelli",
    "EsamiRicevuta": "EsamiIscrizioni",
    "EsamiAltriRicerca": "EsamiAltri",
    "EsamiAltriNessuno": "EsamiAltri",
    "HomeAvviso": "HomeAvvisi",
    "LezioniDettaglio": "LezioniGiorno",
    "LezioniDettaglioAnnullata": "LezioniGiornoAnnullata",
    "Profilo": "HomeOggi",
}
area = lambda s: re.match("[A-Z][a-z]+", s).group(0)
# (screens, words of the tapped thing) -> screen
R = [
    ("Accesso", "Tocca per sbloccare", "HomeOggi"),
    ("Accesso", "Accedi con la password", "AccessoLogin"),
    ("AccessoLoginErrore", "Ok", "AccessoLogin"),
    ("AccessoLogin", "Accedi", "HomeOggi"),
    ("AccessoNonVerificato", "Riprova", "HomeOggi"),
    ("AccessoNonVerificato", "Vai al login", "AccessoLogin"),
    ("Home", "Esito da accettare", "EsamiIscrizioni"),
    ("Home", "esito", "EsamiIscrizioni"),
    ("Home", "Entro 10", "EsamiIscrizioni"),
    ("Home", "Tasse da pagare", "ProfiloTasse"),
    ("Home", "412", "ProfiloTasse"),
    ("Home", "I tuoi prossimi esami|Iscrizioni aperte|Vedi gli appelli", "HomeAppelli"),
    ("Home", "Oggi a lezione|Prossime lezioni", "LezioniGiorno"),
    ("Home", "Ultimi avvisi", "HomeAvvisi"),
    ("HomeAvv|HomeOggi|HomeSc|HomeE|HomeS", "Sessione invernale|Bando per", "HomeAvviso"),
    ("Home", "Cerca un altro esame", "EsamiAltri"),
    ("HomeErrore", "Riprova", "HomeOggi"),
    ("HomeAppelli$", "^Mostra$", "HomeAppelliNonAperti"),
    ("HomeAppelliNonAperti", "^Nascondi$", "HomeAppelli"),
    ("HomeAppelliNonAperti", "Sicurezza e|Ingegneria del", "EsamiAppelliInArrivo"),
    ("Home", "\\d\\d:\\d\\d – .*(Aula|Lab)", "LezioniDettaglio"),
    ("Home", "Sistemi operativi|Basi di dati", "EsamiAppelliIscritto"),
    ("Home", "Algoritmi e", "EsamiAppelliAperti"),
    ("HomeAppelli(NonAperti)?$", "accett|Statistica|Programmazione web", "EsamiIscrizioni"),
    ("EsamiAppelli", "Informazioni sul corso", "CorsoPanoramica"),
    ("EsamiIscrizioni", "Ricevuta", "EsamiRicevuta"),
    ("Carriera", "I tuoi voti", "CarrieraLibretto"),
    ("Carriera", "CFU", "CorsoPanoramica"),
    ("CarrieraLibretto", ".", "CorsoPanoramica"),
    ("Lezioni", "Scegli i corsi", "LezioniCorsi"),
    ("Lezioni(Giorno|Settimana)", "Annullata", "LezioniDettaglioAnnullata"),
    (
        "Lezioni(Giorno|Settimana)",
        "\\d\\d:\\d\\d – |\\d\\d:\\d\\d .*Lezione|Esercitazione",
        "LezioniDettaglio",
    ),
    ("LezioniVuoto", ".^", "x"),
    ("Lezioni(Giorno|Vuoto)", "^lun|^Oggi$", "LezioniGiorno"),
    ("LezioniGiorno", "^mar|^gio", "LezioniGiornoAnnullata"),
    ("LezioniGiorno", "^sab|^dom", "LezioniGiornoLibero"),
    ("LezioniDettaglio", "Informazioni sul corso", "CorsoPanoramica"),
    ("CorsoAnno", "2026/27$", "CorsoPanoramica"),
    ("CorsoAnno", "^2025/26", "CorsoPanoramica"),
    ("CorsoNonTrovato", "Apri il", "CorsoPanoramica"),
    ("Corso", "^Anno 20", "CorsoAnno"),
    ("BibliotechePassAttivo", "Mostra il QR", "BibliotechePass"),
    ("Biblioteche", "Mostra il QR", "BibliotechePrenotazione"),
    ("Biblioteche", "Genera QR", "BibliotechePass"),
    ("Biblioteche", "Scegli una sala", "BibliotecheSale"),
    ("BibliotechePrenotazioni", "Giovedì 14", "BibliotechePrenotazioneSenzaQr"),
    ("BibliotecheAnnulla", "Tienila", "BibliotechePrenotazione"),
    ("BibliotecheAnnulla", "Annulla pren", "BibliotecheSenzaPosti"),
    ("BibliotechePren", "Annulla pren", "BibliotecheAnnulla"),
    ("Biblioteche", "Apri il PDF", "BibliotechePdf"),
    ("BibliotecheConferma", "^Prenota$", "BibliotechePrenotazioni"),
    ("BibliotecheConferma", "^Annulla$", "BibliotecheSala"),
    ("BibliotecheSala$", "post[io] liber", "BibliotecheConferma"),
    ("BibliotecheSale", "Chiusa", "BibliotecheSalaChiusa"),
    ("BibliotecheSale", "Accesso libero", "BibliotecheSalaLibera"),
    ("BibliotecheSale", "Su prenotazione", "BibliotecheSala"),
    ("ProfiloBlocca", "Continua|Annulla", "ProfiloPanoramica"),
    ("ProfiloTema", "^Automatico|^Chiaro|^Scuro", "ProfiloPanoramica"),
    ("Profilo", "Blocca la carta", "ProfiloBloccaCarta"),
    ("Profilo", "^Tema", "ProfiloTema"),
    ("Profilo", "Esci", "AccessoLogin"),
]
used = {}


def link(s, dark):
    suf = "Scuro" if dark else ""

    def go(n, t):
        l = n.label or ""
        w = " ".join(t).strip()
        a = area(s)
        d = None
        last = t[-1] if t else ""
        if n.y > n_h[0] - 100 and last in NAV and len(t) == 1:
            d = NAV[last]
        elif l == "Indietro":
            d = BACK.get(s, BACK.get(a))
        elif l == "Profilo":
            d = "ProfiloPanoramica"
        elif last in TABS.get(a, {}) and len(t) <= 2 and len(w) < 16:
            d = TABS[a][last]
        else:
            for p, q, to in R:
                if re.match(p, s) and re.search(q, w):
                    d = to
                    break
        if (
            s in ("CarrieraInizio", "CarrieraLibrettoInizio")
            and d in ("CarrieraPanoramica", "CarrieraLibretto")
            and n.y < n_h[0] - 100
        ):
            d = {
                "CarrieraPanoramica": "CarrieraInizio",
                "CarrieraLibretto": "CarrieraLibrettoInizio",
            }[d]
        if s == "ProfiloTema" and w in ("Chiaro", "Scuro"):
            return "ProfiloPanoramica" + ("Scuro" if w == "Scuro" else "") + ".dc.html"
        if not d or d == s:
            return None
        assert os.path.exists(f"{W}/out/{d}.light.json"), d
        used.setdefault(s, set()).add(d)
        return d + suf + ".dc.html"

    return go


n_h = [0]
# Pages: id, name, [(section, [(scene, title)])]
P = json.load(open(HERE + "/pages.json"))
boards = {}
order = []
notes = {}
pages = []
size = lambda h: tuple(int(x) for x in re.search(r'"width": ?(\d+), ?"height": ?(\d+)', h).groups())


def put(name, h, title, x, y, page):
    w, hh = size(h)
    open(f"{OUT}/{name}.dc.html", "w").write(h)
    boards[name + ".dc.html"] = {"x": x, "y": y, "w": w, "h": hh, "title": title, "page": page}
    order.append(name + ".dc.html")
    return w, hh


for pg in P:
    pid = pg["id"]
    pages.append({"id": pid, "name": pg["name"]})
    x = 0
    todo = []
    for i, (sec, items) in enumerate(pg["sections"]):
        x0 = x
        for s, title in items:
            for dark in ([None] if pg.get("static") else [False, True]):
                nm = s + ("Scuro" if dark else "")
                if dark is None:
                    h = open(f"{HERE}/boards/{s}.dc.html").read()
                else:
                    p = f"{W}/out/{s}.{'dark' if dark else 'light'}.json"
                    n_h[0] = json.load(open(p))["h"]
                    title_ = f'{pg["name"]} · {title}' + (" · scuro" if dark else "")
                    h, _ = convert(p, title_, link(s, dark), dark)
                todo.append((nm, h, title if dark is None else title_, x, bool(dark)))
            x += size(h)[0] + 80
        notes[f"sez-{pid}-{i+1}"] = {
            "kind": "section",
            "x": x0 - 80,
            "y": -80,
            "w": x - x0 + 80,
            "name": sec,
            "page": pid,
        }
        x += 200
    # The dark row is on one line in the whole page, below the tallest light board.
    rows = [[size(t[1])[1] for t in todo if t[4] == d] for d in (False, True)]
    y = max(rows[0]) + 120
    H = y + max(rows[1]) if rows[1] else max(rows[0])
    for nm, h, title, bx, dark in sorted(todo, key=lambda t: t[4]):
        put(nm, h, title, bx, y if dark else 0, pid)
    for k, v in notes.items():
        if v["page"] == pid:
            v["h"] = H + 160
C = (
    json.load(open(sys.argv[1]))
    if len(sys.argv) > 1
    else {"v": 3, "title": "openStatale: design system e schermate"}
)
C.update(
    boards=boards,
    order=order,
    notes=notes,
    noteOrder=list(notes),
    pages=pages,
    launch={"view": "canvas", "page": pages[0]["id"]},
)
json.dump(C, open(OUT + "/canvas.json", "w"), ensure_ascii=False, indent=1)
if __name__ == "__main__":
    have = {os.path.basename(p).split(".")[0] for p in glob.glob(W + "/out/*.light.json")}
    lost = have - {n[:-8] for n in boards}
    if lost:
        sys.exit(f"Scenes in no page of pages.json: {sorted(lost)}")
    print(len(boards), "boards,", len(notes), "sections in", OUT)
