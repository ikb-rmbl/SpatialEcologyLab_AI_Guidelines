# EXAMPLE: delete when you start your own project.
library(testthat)
source(testthat::test_path("..", "..", "R", "core", "first_flowering.R"))

visits <- data.frame(
  plot = c("A", "A", "A", "B"),
  species = "Delphinium",
  doy = c(150, 160, 170, 185),
  flowers = c(0, 4, 9, 12)
)

test_that("plots with too few visits are dropped, others are untouched", {
  kept <- drop_sparse_plots(visits, min_visits = 3)
  expect_equal(unique(kept$plot), "A")
  expect_equal(nrow(kept), 3)
})

test_that("first flowering matches a case worked out by hand", {
  expect_equal(first_flowering(visits)$first_doy, c(160, 185))
})
