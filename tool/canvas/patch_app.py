"""Prepares the copy of the app that the scenes run in: the clock stands still,
and what a test can't draw (the PDF viewer) has a stand-in."""

import base64
import glob
import os
import re
import sys

APP = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))


def edit(path, change):
    """Rewrites a file. Stops if [change] finds nothing to change."""
    with open(f"{APP}/{path}") as f:
        old = f.read()
    new = change(old)
    if new == old:
        sys.exit(f"{path} is not as patch_app.py expects: update the script")
    with open(f"{APP}/{path}", "w") as f:
        f.write(new)


def imports(source, name):
    """Adds the import of a stand-in, after `library;` if there is one."""
    line = f"import 'package:open_statale/canvas/{name}.dart';\n"
    if re.search(r"^library;$", source, re.M):
        return re.sub(r"^library;$", lambda m: m[0] + "\n\n" + line, source, count=1, flags=re.M)
    return line + source


def stop_clock(source):
    return imports(source.replace("DateTime.now()", "exportNow"), "clock")


for folder in ("lib", "test/fakes"):
    for path in glob.glob(f"{APP}/{folder}/**/*.dart", recursive=True):
        if "/lib/canvas/" in path:
            continue
        with open(path) as f:
            if "DateTime.now()" in f.read():
                edit(os.path.relpath(path, APP), stop_clock)

edit(
    "lib/features/career/widgets/average_forecast_chart.dart",
    lambda s: imports(
        re.sub(r"\b(\w+)\.paint\(canvas, ", r"paintText(\1, canvas, ", s), "painted_text"
    ),
)

for path, receipt in (
    ("lib/features/exam_sessions/receipt_screen.dart", "true"),
    ("lib/features/library/library_pdf_screen.dart", "false"),
):
    edit(
        path,
        lambda s: re.sub(
            r"PdfViewer\.data\([^)]*\)", f"const PdfStandIn(receipt: {receipt})", s
        ).replace("package:pdfrx/pdfrx.dart", "package:open_statale/canvas/pdf.dart"),
    )

with open(f"{HERE}/assets/qr.png", "rb") as f:
    qr = base64.b64encode(f.read()).decode()
edit(
    "test/fakes/fake_unimi_data_source.dart",
    lambda s: re.sub(r"(sampleQrPng = base64Decode\()[^)]*\)", lambda m: f"{m[1]}'{qr}')", s),
)
