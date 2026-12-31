# Data tracking

Keeps track of big datasets spread across laptops, hard drives, the two NAS systems, Google Drive or OneDrive, and the cloud.

**The idea:** write down where each dataset's one **master** lives, and let a script check which copies exist right now. Lists of copies kept by hand go stale.

| File | What it's for |
|---|---|
| `sources.csv` | One row per big dataset. Goes in your project's `data/`, in Git |
| `data_sources.R` | `data_path()`, `data_status()`, `data_record()`, `data_verify()` |
| `data_sources.py` | The same for Python. Shares the same files and gives the same answers |
| `roots.example.csv` | Where each place is on your computer. Copy to `~/.config/rmbl-data/roots.csv` |
| `test_*` | For whoever changes these files. Projects don't need them |

The **teammate** and **developer** skeletons already include the R version. How to use it is in their [`data/README.md`](../project-skeleton-teammate/data/README.md).

## Add it to an existing project
1. Copy `sources.csv` into `data/`, and `data_sources.R` or `data_sources.py` in with your code.
2. Copy the "Where the big data lives" section from the skeleton's `data/README.md`.
3. Add a row for each big dataset, then run the script.

## Good to know
- It never copies, moves or deletes data. It won't trigger a OneDrive or Google Drive download unless you ask with `download = TRUE`.
- Spotting cloud-only files works on Macs. On Windows and Linux they show as `here`.
- The NAS systems can only be reached on site, one at a time. `--record` notes what you saw, and a sighting counts as a confirmed copy for 180 days.
- It compares total sizes, so it can't see a damaged file of the same size. Use `--verify` with checksums for that.

## If you change the scripts
Change R and Python together, copy `data_sources.R` into both skeletons, and run:

```bash
Rscript -e 'testthat::test_file("templates/data-tracking/test_data_sources.R")'
python templates/data-tracking/test_data_sources.py    # also checks that R and Python agree
```
