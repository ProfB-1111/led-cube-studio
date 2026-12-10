"""Build the two Studio pages from studio_src.html.
   index.html (students) and admin.html differ only in the ADMIN flag.
   Usage: python build.py   -> out/index.html, out/admin.html (copy both to the repo root)."""
import os
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, "studio_src.html"), encoding="utf-8").read()
hexs = open(os.path.join(here, "LED_Cube_Player_V2.hex"), encoding="utf-8").read().strip()
assert src.count("__ADMIN__") == 1 and src.count("__FIRMWARE_HEX__") == 1
os.makedirs(os.path.join(here, "out"), exist_ok=True)
for name, admin in [("index.html", "false"), ("admin.html", "true")]:
    with open(os.path.join(here, "out", name), "w", encoding="utf-8") as f:
        f.write(src.replace("__FIRMWARE_HEX__", hexs).replace("__ADMIN__", admin))
print("built out/index.html and out/admin.html")
