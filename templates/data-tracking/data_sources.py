"""Find datasets by name, and see which copies exist right now.

data/sources.csv says what each dataset is and where its master lives (in git).
~/.config/rmbl-data/roots.csv says where those places are on THIS computer (not in git).

From a terminal, in the project folder:
    python data_sources.py             what is where: this computer and connected drives
    python data_sources.py --online    also ask the cloud
    python data_sources.py --verify    also compare local files with their checksums
    python data_sources.py --record    also note what's on the connected NAS or drives

In code: from data_sources import data_path; data_path("lai_model")

Nothing here copies, moves or deletes data. Standard library only.
data_sources.R does the same in R and shares the same files. Change both together.
"""

from __future__ import annotations

import csv
import datetime as dt
import glob
import hashlib
import os
import sys
import urllib.request
from pathlib import Path

COLUMNS = ["id", "description", "if_lost", "remake_with", "master", "local",
           "local_form", "copies", "bytes", "sha256", "notes"]  # fmt: skip
SEEN_COLUMNS = ["id", "place", "bytes", "files", "date"]
SEEN_MAX_DAYS = 180  # older sightings are shown but no longer count as a confirmed copy
SF_DATALESS = 0x40000000  # macOS: listed here, but the contents are only in the cloud
HELD = {"here", "online-only", "partly online-only", "cloud"}
UNSURE = {"not connected", "path not recorded", "cloud (not checked)", "cloud (no answer)"}


def repo_root() -> Path:
    """The nearest folder at or above this one that has data/sources.csv."""
    start = Path(os.environ.get("RMBL_DATA_REPO", os.getcwd())).resolve()
    for d in (start, *start.parents):
        if (d / "data" / "sources.csv").exists():
            return d
    raise FileNotFoundError("No data/sources.csv in this folder or any folder above it")


def data_sources(file: Path | None = None) -> list[dict]:
    file = file or repo_root() / "data" / "sources.csv"
    with open(file, newline="", encoding="utf-8-sig") as f:
        reader = csv.DictReader(f)
        missing = [c for c in COLUMNS if c not in (reader.fieldnames or [])]
        if missing:
            raise ValueError(f"sources.csv is missing: {', '.join(missing)}")
        rows = [{k: (v or "").strip() for k, v in r.items() if k} for r in reader]
    ids = [r["id"] for r in rows]
    repeated = {i for i in ids if ids.count(i) > 1}
    if repeated:
        raise ValueError(f"Repeated id in sources.csv: {', '.join(sorted(repeated))}")
    for r in rows:
        r["bytes"] = float(r["bytes"]) if r["bytes"] else None
    return rows


def data_roots(file: str | Path | None = None) -> dict[str, str]:
    """Root name -> folder or web address. "project" is always this repo."""
    default = os.environ.get("RMBL_DATA_ROOTS", "~/.config/rmbl-data/roots.csv")
    path = Path(file or default).expanduser()
    roots = {}
    if path.exists():
        with open(path, newline="", encoding="utf-8-sig") as f:
            lines = [ln for ln in f if ln.strip() and not ln.lstrip().startswith("#")]
        roots = {r["root"].strip(): r["path"].strip() for r in csv.DictReader(lines)}
    roots["project"] = str(repo_root())
    return roots


def _is_url(x: str | None) -> bool:
    return bool(x) and x.startswith(("http://", "https://"))


def _locate(where: str, roots: dict) -> tuple[str | None, str, str | None]:
    root, _, rel = where.partition(":")
    base = roots.get(root)
    if base is None or rel == "?":
        return base, rel, None
    full = f"{base.rstrip('/')}/{rel}" if rel else base
    return base, rel, full if _is_url(full) else os.path.expanduser(full)


def _files(full: str) -> list[str]:
    out = []
    for hit in [full] if os.path.exists(full) else sorted(glob.glob(full)):
        if not os.path.isdir(hit):
            out.append(hit)
            continue
        for folder, dirs, names in os.walk(hit):
            dirs[:] = [d for d in dirs if not d.startswith(".") and d != "@eaDir"]
            out += [os.path.join(folder, n) for n in names if not n.startswith(".")]
    return out


def _probe(where: str, roots: dict, online: bool = False) -> dict:
    """State of one location. Reads only file listings, so it never triggers a download."""
    base, rel, full = _locate(where, roots)

    def out(state, size=None, n=None):
        return {"state": state, "bytes": size, "n": n, "full": full}

    if rel == "?":
        return out("path not recorded")
    if base is None:
        return out("not connected")
    if _is_url(full):
        if not online:
            return out("cloud (not checked)")
        try:
            request = urllib.request.Request(full, method="HEAD")
            with urllib.request.urlopen(request, timeout=15) as r:
                size = r.headers.get("Content-Length")
                return out("cloud", float(size) if size else None, 1)
        except OSError:
            return out("cloud (no answer)")
    if not os.path.isdir(os.path.expanduser(base)):
        return out("not connected")
    stats = [os.stat(f) for f in _files(full)]
    if not stats:
        return out("absent")
    away = [bool(getattr(s, "st_flags", 0) & SF_DATALESS) for s in stats]
    state = "online-only" if all(away) else "partly online-only" if any(away) else "here"
    return out(state, float(sum(s.st_size for s in stats)), len(stats))


def _places(s: dict) -> list[str]:
    local = [f"project:{s['local']}"] if s["local"] else []
    every = local + [s["master"]] + [c.strip() for c in s["copies"].split(";")]
    return list(dict.fromkeys(p for p in every if p))


def _find(id: str, sources: list[dict]) -> dict:
    for s in sources:
        if s["id"] == id:
            return s
    raise KeyError(f"No dataset called '{id}' in data/sources.csv")


def data_path(id: str, download: bool = False, if_missing: str = "stop",
              sources: list[dict] | None = None, roots: dict | None = None) -> str:  # fmt: skip
    """Best copy, in order: this project, the master, then other copies.

    download=True       allow a OneDrive/Google Drive file that will download when read
    if_missing="local"  return the expected local path instead of stopping
    """
    s = _find(id, data_sources() if sources is None else sources)
    roots = data_roots() if roots is None else roots
    tried = []
    for where in _places(s):
        p = _probe(where, roots)
        if p["state"] == "here" or (download and "online-only" in p["state"]):
            return p["full"]
        if p["state"].startswith("cloud") and p["full"].endswith((".tif", ".vrt")):
            return f"/vsicurl/{p['full']}"
        tried.append(f"  {p['state']:<20} {where}")
    if if_missing == "local" and s["local"]:
        return _locate(f"project:{s['local']}", roots)[2]
    lines = [f"'{id}' isn't readable from this computer. Looked in:", *tried]
    if any("online-only" in t for t in tried):
        lines.append("Use download=True to let OneDrive or Google Drive fetch it.")
    if s["remake_with"]:
        lines.append(f"To remake it: {s['remake_with']}")
    raise FileNotFoundError("\n".join(lines))


def data_seen(file: Path | None = None) -> list[dict]:
    file = Path(file or repo_root() / "data" / "last_seen.csv")
    if not file.exists():
        return []
    with open(file, newline="", encoding="utf-8-sig") as f:
        return [{**r, "bytes": float(r["bytes"]), "files": int(r["files"])} for r in csv.DictReader(f)]


def data_record(file: Path | None = None, sources: list[dict] | None = None,
                roots: dict | None = None, today: dt.date | None = None) -> list[dict]:  # fmt: skip
    """Note what's on the places connected now. Places that aren't keep their old entry."""
    file = Path(file or repo_root() / "data" / "last_seen.csv")
    roots = data_roots() if roots is None else roots
    log = data_seen(file)
    for s in data_sources() if sources is None else sources:
        for where in _places(s):
            if where.startswith("project:") or _is_url(_locate(where, roots)[0]):
                continue
            p = _probe(where, roots)
            if p["state"] in ("not connected", "path not recorded"):
                continue
            log = [e for e in log if (e["id"], e["place"]) != (s["id"], where)]
            if p["state"] != "absent":
                day = (today or dt.date.today()).isoformat()
                log.append({"id": s["id"], "place": where, "bytes": p["bytes"], "files": p["n"], "date": day})
    log.sort(key=lambda e: (e["id"], e["place"]))
    with open(file, "w", newline="", encoding="utf-8") as f:
        f.write(",".join(f'"{c}"' for c in SEEN_COLUMNS) + "\n")
        for e in log:
            f.write(f'"{e["id"]}","{e["place"]}",{e["bytes"]:.0f},{e["files"]},{e["date"]}\n')
    return log


def data_status(online: bool = False, sources: list[dict] | None = None, roots: dict | None = None,
                seen: list[dict] | None = None, today: dt.date | None = None) -> list[dict]:  # fmt: skip
    """One row per dataset. online=True also asks the cloud whether its copies exist."""
    sources = data_sources() if sources is None else sources
    roots = data_roots() if roots is None else roots
    seen = data_seen() if seen is None else seen
    today = today or dt.date.today()
    return [_status_row(s, online, roots, seen, today) for s in sources]


def _status_row(s: dict, online: bool, roots: dict, seen: list[dict], today: dt.date) -> dict:
    copies = []
    for where in _places(s):
        p = _probe(where, roots, online)
        c = {"where": where, "project": where.startswith("project:"), "state": p["state"],
             "size": p["bytes"], "held": p["state"] in HELD}  # fmt: skip
        if c["state"] == "not connected":
            e = next((e for e in seen if (e["id"], e["place"]) == (s["id"], where)), None)
            if e:
                age = (today - dt.date.fromisoformat(e["date"])).days
                c.update(state=f"seen {e['date']}", size=e["bytes"], held=age <= SEEN_MAX_DAYS)
        copies.append(c)
    away = [c for c in copies if not c["project"]]
    # With no recorded size, copies outside the project should at least match each other.
    sizes = [c["size"] for c in away if c["held"] and c["size"] is not None]
    expected = s["bytes"] if s["bytes"] is not None else (sizes[0] if sizes else None)
    for c in copies:
        # A local copy converted from the master (e.g. to COG) is a different size by design.
        comparable = not (c["project"] and s["local_form"] == "converted")
        c["wrong"] = bool(c["held"] and comparable and None not in (c["size"], expected) and c["size"] != expected)
    wrong = [c for c in copies if c["wrong"]]
    held_here = any(c["held"] and c["project"] for c in copies)
    ok_away = any(c["held"] and not c["wrong"] for c in away)
    unsure = any(c["state"] in UNSURE or c["state"].startswith("seen") for c in away)
    if wrong:
        flag = f"SIZE DIFFERS: {wrong[0]['where']}"
    elif held_here and not ok_away:
        flag = "other copy not confirmed" if unsure else "ONLY ON THIS COMPUTER"
    elif not any(c["held"] for c in copies) and not unsure:
        flag = "NOT FOUND"
    elif s["if_lost"] in ("irreplaceable", "unknown", "") and sum(c["held"] for c in copies) < 2:
        flag = "fewer than 2 confirmed copies"
    else:
        flag = ""
    known = [x for x in [s["bytes"], *(c["size"] for c in copies)] if x is not None]
    return {
        "id": s["id"],
        "GB": round(max(known, default=0) / 1e9, 2),
        "project": next((c["state"] for c in copies if c["project"]), "-"),
        "elsewhere": "; ".join(f"{c['where'].partition(':')[0]}: {c['state']}" for c in away) or "-",
        "if_lost": s["if_lost"],
        "flag": flag,
    }


def data_verify(id: str, sources: list[dict] | None = None, roots: dict | None = None) -> bool | None:
    """True/False, or None if there's no checksum, no local copy, or it was converted."""
    s = _find(id, data_sources() if sources is None else sources)
    if not s["sha256"] or not s["local"] or s["local_form"] == "converted":
        return None
    p = _probe(f"project:{s['local']}", data_roots() if roots is None else roots)
    if p["state"] != "here" or p["n"] != 1:
        return None
    h = hashlib.sha256()
    with open(_files(p["full"])[0], "rb") as f:
        while chunk := f.read(1 << 20):
            h.update(chunk)
    return h.hexdigest() == s["sha256"]


def main(args: list[str]) -> None:
    if "--record" in args:
        data_record()
        print("Updated data/last_seen.csv. Commit it so others can see it.\n")
    rows = sorted(data_status(online="--online" in args), key=lambda r: (r["flag"] == "", -r["GB"]))
    if not rows:
        print("No datasets listed yet. Add a row to data/sources.csv (see data/README.md).")
        return
    width = {k: max(len(k), *(len(str(r[k])) for r in rows)) for k in rows[0]}
    for r in [{k: k for k in width}, *rows]:
        print("  ".join(str(r[k]).ljust(w) for k, w in width.items()).rstrip())
    if "--verify" in args:
        ok = {r["id"]: data_verify(r["id"]) for r in rows}
        n = [sum(v is x for v in ok.values()) for x in (True, False, None)]
        print(f"\nChecksums: {n[0]} match, {n[1]} differ, {n[2]} not comparable")
        if n[1]:
            print("DIFFER:", *(k for k, v in ok.items() if v is False))
    used = {p.partition(":")[0] for s in data_sources() for p in _places(s)}
    missing = sorted(used - set(data_roots()))
    if missing:
        print(f"\nNot set up on this computer: {', '.join(missing)} (see data/README.md)")


if __name__ == "__main__":
    main(sys.argv[1:])
