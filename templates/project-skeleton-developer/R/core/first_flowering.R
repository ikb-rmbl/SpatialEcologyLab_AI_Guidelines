# EXAMPLE: delete when you start your own project.

# WHAT      Remove plots we didn't visit often enough to see flowering start.
# INPUT     One row = one visit to one plot. Columns: plot, species, doy, flowers.
# OUTPUT    Same rows and columns, minus every visit to the dropped plots.
# DECISIONS D1
# WATCH     Rarely visited plots may be the high ones; dropping them could bias elevation.
drop_sparse_plots <- function(visits, min_visits = 3) {
  visits |>
    dplyr::group_by(plot) |>
    dplyr::filter(dplyr::n_distinct(doy) >= min_visits) |> # D1: too few visits to see onset
    dplyr::ungroup()
}

# WHAT      First day each species was seen flowering in each plot.
# INPUT     One row = one visit to one plot. doy = day of year; flowers = open flowers counted.
# OUTPUT    One row = one species in one plot, with first_doy (day of year).
# DECISIONS none yet. Counting any open flower as "flowering" is a choice; log it for real data.
# WATCH     Plots where a species never flowered disappear here; they are not zeros.
#           If flowers were already open on the first visit, true onset was earlier.
first_flowering <- function(visits) {
  visits |>
    dplyr::filter(flowers > 0) |>
    dplyr::group_by(plot, species) |>
    dplyr::summarise(first_doy = min(doy), .groups = "drop")
}
