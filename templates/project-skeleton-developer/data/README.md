# Data

<!-- Two lists: small facts about every dataset (below), and where the big ones live (sources.csv). -->

## What each dataset is

One row per input, including SDP products. An assistant can't guess these facts, and shouldn't.

| Dataset | Source (SDP ID, DOI, link) | One row or pixel is | Units, CRS | Dates | Who may see it |
|---|---|---|---|---|---|
| `raw/example_visits.csv` (example, delete) | made up | one visit to one plot | doy = day of year; flowers = count | n/a | anyone |

`raw/` is read-only. Everything in `derived/` can be rebuilt by running code.

## Where the big data lives

**SDP products:** load them by catalog ID with `rSDP` or `pySDP`, and list them above. They don't go in `sources.csv`.

**Everything else that's too big for Git** gets one row in [`sources.csv`](sources.csv). Record where the **master** is, not which copies you have; the script checks that for you.

```bash
Rscript R/support/data_sources.R             # this computer and connected drives
Rscript R/support/data_sources.R --online    # also ask the cloud
Rscript R/support/data_sources.R --record    # on site: note what's on the NAS, then commit last_seen.csv
```

In code, ask for data by name. You get the project copy if there is one, then the master, then other copies. If none can be read, it tells you what to connect.

```r
source("R/support/data_sources.R")   # analysis.qmd already does this
ortho <- terra::rast(data_path("ortho_2026"))
```

### Filling in a row

| Column | What to write |
|---|---|
| `id` | Short name used in code: `ortho_2026` |
| `description` | What it is, in plain words |
| `if_lost` | `irreplaceable`, `redownload`, `rebuild`, or `unknown`. Don't guess |
| `remake_with` | The script or download page, if it can be remade |
| `master` | `place:path`, such as `nas_gothic:drone/2026/ortho.tif`. Use `nas_gothic:?` if you don't know the path yet. A folder or a pattern like `*.tif` works too |
| `local` | Path inside this project, if you keep a copy here |
| `local_form` | `exact`, or `converted` if your copy is a different format from the master |
| `copies` | Other copies, separated by `;` |
| `bytes`, `sha256` | Size and checksum, if known. Leave blank otherwise |
| `notes` | Anything a labmate should know |

If the data has only ever existed here, write `project:` and its path as the master. The report will warn you that it's the only copy.

**First time on a computer:** make `~/.config/rmbl-data/roots.csv`, which says where each place is on *your* machine. All your projects share it, and it stays out of Git.

```
root,path
sdp,https://rmbl-sdp.s3.us-east-2.amazonaws.com
nas_gothic,/Volumes/<name when mounted>
nas_rady,/Volumes/<name when mounted>
gdrive,~/Library/CloudStorage/<your Google Drive folder>/My Drive
```

### Rules
- **Add the row in the same commit** as the code that uses the data.
- **Never point code at another project's folder.** Give the shared product a version and a home on the NAS or in the cloud, and add a row.
- **Before deleting any copy,** confirm another good one. The report compares sizes, not contents, so compare checksums for anything irreplaceable. A synced copy isn't a full backup: deletions sync too.
- **`not connected` means unchecked, not lost.**
