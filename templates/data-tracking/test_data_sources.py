"""python templates/data-tracking/test_data_sources.py

Checks data_sources.py on made-up files, then checks that data_sources.R gives the same
answers (skipped if Rscript isn't installed). Touches no real data.
"""

import csv
import datetime as dt
import hashlib
import io
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

import data_sources as ds

HERE = Path(__file__).resolve().parent
box = Path(tempfile.mkdtemp(prefix="data_sources_")).resolve()
proj, s1, s2 = box / "proj", box / "s1", box / "s2"
for d in (proj / "data", s1 / "set", s2 / "set", s2 / "set/@eaDir"):
    d.mkdir(parents=True)


def put(path: Path, text: str) -> None:
    path.write_text(text)


for f in (proj / "a.tif", s1 / "a.tif", proj / "conv.tif", s1 / "set/1.tif", s2 / "set/1.tif"):
    put(f, "good")
put(proj / "b.tif", "only copy")
put(proj / "c.tif", "good")
put(s1 / "c.tif", "cut short")
put(s1 / "conv.tif", "x" * 100000)  # R would write this size as 1e+05
put(s1 / "set/.DS_Store", "junk that must not count")
put(s2 / "set/@eaDir/thumb", "junk that must not count")
sha = hashlib.sha256(b"good").hexdigest()

rows = [  # id, if_lost, master, local, local_form, copies, bytes, sha256
    ("a", "irreplaceable", "s1:a.tif", "a.tif", "exact", "", "4", sha),
    ("b", "rebuild", "project:b.tif", "b.tif", "exact", "", "", ""),
    ("c", "rebuild", "s1:c.tif", "c.tif", "exact", "", "4", ""),
    ("conv", "rebuild", "s1:conv.tif", "conv.tif", "converted", "", "100000", sha),
    ("set", "irreplaceable", "s1:set", "", "", "s2:set", "", ""),
    ("gone", "rebuild", "s1:gone.tif", "gone.tif", "exact", "", "", ""),
    ("Blank", "", "s1:a.tif", "", "", "", "", ""),
    ("drive", "irreplaceable", "disk7:x.tif", "x.tif", "exact", "", "", ""),
    ("web", "redownload", "web:x.tif", "", "", "", "", ""),
    ("todo", "irreplaceable", "s1:?", "", "", "s2:a.tif; s1:a.tif", "", ""),
    ("many", "rebuild", "s1:*.tif", "", "", "", "", ""),
]
with open(proj / "data/sources.csv", "w", newline="", encoding="utf-8-sig") as f:  # as Excel saves it
    w = csv.writer(f)
    w.writerow(ds.COLUMNS)
    for id, lost, master, local, form, copies, size, checksum in rows:
        w.writerow([id, "text, with a comma", lost, "", master, local, form, copies, size, checksum, ""])


def roots_file(**places: Path | str) -> str:
    put(box / "roots.csv", "# note\nroot,path\nproject,/ignored\n" + "".join(f"{k},{v}\n" for k, v in places.items()))
    return str(box / "roots.csv")


os.environ["RMBL_DATA_REPO"] = str(proj)
both = {"s1": s1, "s2": s2, "web": "https://example.org"}
os.environ["RMBL_DATA_ROOTS"] = roots_file(**both)
flags = {r["id"]: r["flag"] for r in ds.data_status()}
assert flags == {
    "a": "", "b": "ONLY ON THIS COMPUTER", "c": "SIZE DIFFERS: s1:c.tif", "conv": "", "set": "",
    "gone": "NOT FOUND", "Blank": "fewer than 2 confirmed copies", "drive": "", "web": "",
    "todo": "fewer than 2 confirmed copies", "many": "",
} | {"drive": "fewer than 2 confirmed copies"}, flags  # fmt: skip
assert ds.data_path("a") == str(proj / "a.tif")
assert ds.data_path("web") == "/vsicurl/https://example.org/x.tif"
assert ds.data_path("drive", if_missing="local") == str(proj / "x.tif")
try:
    ds.data_path("drive")
    raise AssertionError("a missing drive should stop")
except FileNotFoundError as e:
    assert "not connected" in str(e)
assert ds.data_verify("a") is True and ds.data_verify("conv") is None
put(proj / "a.tif", "bad!")
assert ds.data_verify("a") is False
put(proj / "a.tif", "good")
print("Python checks pass")


def r_table(code: str) -> list[dict]:
    script = f'source("{HERE / "data_sources.R"}"); write.csv({code}, stdout(), row.names = FALSE)'
    out = subprocess.run(["Rscript", "-e", script], capture_output=True, text=True, check=True).stdout
    return list(csv.DictReader(io.StringIO(out)))


if shutil.which("Rscript") is None:
    print("Rscript not found: R comparison skipped")
else:
    def same(when: str, today: str) -> None:
        py = [{k: str(float(v)) if k == "GB" else v for k, v in r.items()}
              for r in ds.data_status(today=dt.date.fromisoformat(today))]  # fmt: skip
        r = [{**x, "GB": str(float(x["GB"]))} for x in r_table(f'data_status(today = as.Date("{today}"))')]
        assert py == r, (when, [(a, b) for a, b in zip(py, r) if a != b])

    same("both connected", "2027-01-05")
    log = proj / "data/last_seen.csv"
    ds.data_record(today=dt.date(2027, 1, 5))
    from_python = log.read_text()
    log.unlink()
    r_table('data_record(today = as.Date("2027-01-05"))')
    assert log.read_text() == from_python, f"different logs:\n{from_python}\n{log.read_text()}"
    os.environ["RMBL_DATA_ROOTS"] = roots_file(s1=s1)
    same("one connected, recent sighting", "2027-02-01")
    same("one connected, old sighting", "2027-12-01")
    print("R and Python agree")
shutil.rmtree(box)
