---
name: lab-tools
description: Which existing lab tool or package to use before writing new code. Use when starting any task that loads spatial, climate, snow, imagery or phenology data, searches literature, extracts raster values, fits a common model, or adds a helper function or package.
---

# Lab tools: look here before writing your own

Search in this order and stop at the first that fits:

1. **This project:** search `R/core`, `R/support` and `explore/` for the task, not just the function name.
2. **Lab tools:** the table below.
3. **Established packages:** prefer ones already in `renv.lock` or `pyproject.toml`.
4. **Your own code:** fine when nothing fits. Say why in one line.

| Need | Use | Don't |
|---|---|---|
| Find an SDP product | `rSDP::sdp_get_catalog()` or `sdp_browse()`; `pysdp.get_catalog()` | Guess a catalog ID or what one means |
| Load SDP rasters | `rSDP::sdp_get_raster()`; `pysdp.open_raster()`, `open_stack()` | Build `s3://` or `/vsicurl/` paths by hand |
| Values at points or polygons | `rSDP::sdp_extract_data()`; `pysdp.extract_points()`, `extract_polygons()` | Write an extraction loop |
| Which dates exist | `rSDP::sdp_get_dates()`; `pysdp.get_dates()` | Assume a complete series |
| Known data problems | `rSDP::sdp_known_issues()`; `pysdp.known_issues()` | Patch bad values without checking |
| Big data not on the SDP (drone imagery, shared products) | `data_path("<id>")` in `R/support/data_sources.R`; places are in `data/sources.csv` | Hard-code NAS, Drive or other-project paths |
| RMBL papers and datasets | Knowledge Commons MCP: `search_rmbl`, `get_publication`, `get_dataset`, `find_related` | Cite from memory |
| Rasters, vectors | `terra`, `sf`; Python: `rioxarray`, `geopandas` | `raster`, `sp`, `rgdal` |
| Tables, plots | `dplyr`, `tidyr`, `ggplot2` | |
| Tree rings | `dplR` | |
| Hierarchical or phenology models | Stan, with `cmdstanr` or `cmdstanpy` | A hand-written sampler |
| Big rasters | RMBL Compute Hub, near the data | Downloading whole products |

## Before you use one
- Read the installed help (`?sdp_get_raster`). It beats this table and your memory; arguments change.
- Check `sdp_known_issues()` for each product you load. Don't use deprecated products.
- Record product IDs, dates, units and CRS in `data/README.md`.
- `rSDP` and `pySDP` are meant to give the same answer. If they don't, report it; don't work around it.

## When a lab tool falls short
Tell the responsible person what's missing. A fix in the shared package helps everyone; a private copy drifts. Until then, put a thin wrapper in `R/support/` and note the gap in `STATUS.md`.

## Where to be inventive
New indices, model structures, validation ideas and ways of seeing the data. Start in `explore/`, compare with a simple baseline, and log what didn't work.
