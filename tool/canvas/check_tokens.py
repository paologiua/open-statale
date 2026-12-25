"""Compares the design system boards, which are written by hand, with the tokens
and the icons in the code. Prints what is missing on either side."""

import html
import re
import sys

from convert import HERE, ROOT

DESIGN = f"{ROOT}/lib/design_system"
problems = []


def code(path):
    with open(f"{DESIGN}/{path}") as f:
        return f.read()


def words(board):
    with open(f"{HERE}/boards/{board}.dc.html") as f:
        body = f.read().split("</helmet>")[1].split("</x-dc>")[0]
    return {html.unescape(t).strip() for t in re.findall(r">([^<]+)<", body)}


def compare(board, names):
    missing = set(names) - words(board)
    if missing:
        problems.append(f"{board}: missing {', '.join(sorted(missing))}")


colors = code("tokens/app_colors.dart")
compare("DsColori", re.findall(r"final (?:Color|AppTint) (\w+);", colors))
for theme in ("light", "dark"):
    block = colors.split(f"static const {theme} = AppColors(")[1].split("\n  );")[0]
    compare("DsColori", ["#" + v for v in re.findall(r"Color\(0xFF(\w{6})\)", block)])

icons = code("icons/app_icons.dart")
compare("DsIcone", set(re.findall(r"static const \w+ (\w+)\s*=", icons)) - {"forui"})

styles = re.findall(r"const (\w+) = TextStyle\((.*?)\);", code("tokens/app_typography.dart"), re.S)
compare("DsTipografia", [name for name, _ in styles])
compare("DsTipografia", [re.search(r"fontSize: (\d+)", s)[1] + " px" for _, s in styles])

for path in ("app_spacing", "app_radii"):
    for name, value in re.findall(
        r"static const double (\w+) = (\d+);", code(f"tokens/{path}.dart")
    ):
        compare("DsMisure", [name, f"{value} px"])
motion = code("tokens/app_motion.dart")
for name, value in re.findall(r"Duration (\w+) = Duration\(milliseconds: (\d+)\)", motion):
    compare("DsMisure", [name, f"{value} ms"])
for name, value in re.findall(r"Curve (\w+) = Curves\.(\w+)", motion):
    compare("DsMisure", [name, value])

print("\n".join(problems) or "The design system boards match the code")
sys.exit(bool(problems))
