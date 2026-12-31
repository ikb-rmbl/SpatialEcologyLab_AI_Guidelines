# Rscript -e 'testthat::test_file("templates/data-tracking/test_data_sources.R")'
# Uses made-up files in a temporary folder; touches no real data.
library(testthat)
source(testthat::test_path("data_sources.R"))

box <- tempfile("data_sources_"); dir.create(file.path(box, "proj"), recursive = TRUE); dir.create(file.path(box, "nas"))
put <- function(path, text) writeLines(text, file.path(box, path))
put("proj/a.tif", "good"); put("nas/a.tif", "good")
put("proj/b.tif", "only copy")
put("proj/c.tif", "good"); put("nas/c.tif", "cut short on the way")
put("nas/d.tif", "good")
sha <- digest::digest(file = file.path(box, "proj/a.tif"), algo = "sha256", serialize = FALSE)

src <- function(id, master, local = "", copies = "", if_lost = "rebuild", bytes = 5, sha256 = sha, local_form = "exact")
  data.frame(id, description = "", if_lost, remake_with = "", master, local, local_form, copies, bytes, sha256, notes = "")
s <- rbind(
  src("a", "nas:a.tif", "a.tif", if_lost = "irreplaceable"),
  src("b", "project:b.tif", "b.tif", bytes = NA),
  src("c", "nas:c.tif", "c.tif"),
  src("d", "nas:d.tif", if_lost = "irreplaceable"),
  src("gone", "nas:gone.tif", "gone.tif"),
  src("drive", "disk7:x.tif", "x.tif"),
  src("web", "web:x.tif", "x.tif"),
  src("todo", "nas:?")
)
roots <- c(project = file.path(box, "proj"), nas = file.path(box, "nas"), web = "https://example.org")
flag <- function(id, r = roots) { st <- data_status(sources = s, roots = r, seen = data_seen("none")); st$flag[st$id == id] }
find <- function(id, ...) data_path(id, sources = s, roots = roots, ...)

test_that("status separates backed-up, lone, damaged and missing data", {
  expect_equal(flag("a"), "")
  expect_equal(flag("b"), "ONLY ON THIS COMPUTER")
  expect_match(flag("c"), "SIZE DIFFERS: nas")
  expect_equal(flag("d"), "fewer than 2 confirmed copies")
  expect_equal(flag("gone"), "NOT FOUND")
})

test_that("an unplugged drive is never reported as lost data", {
  unplugged <- replace(roots, "nas", file.path(box, "not_mounted"))
  expect_equal(flag("gone", unplugged), "")
  expect_equal(flag("a", unplugged), "other copy not confirmed")
  st <- data_status(sources = s, roots = roots, seen = data_seen("none"))
  expect_match(st$elsewhere[st$id == "drive"], "not connected")
  expect_match(st$elsewhere[st$id == "todo"], "path not recorded")
})

test_that("data_path prefers local, then master, then cloud, and explains failure", {
  expect_equal(find("a"), file.path(box, "proj/a.tif"))
  expect_equal(find("d"), file.path(box, "nas/d.tif"))
  expect_equal(find("web"), "/vsicurl/https://example.org/x.tif")
  expect_error(find("drive"), "not connected +disk7")
  expect_error(find("typo"), "No dataset called")
  expect_equal(find("drive", if_missing = "local"), file.path(box, "proj/x.tif"))
})

test_that("verify catches a changed file of the same size", {
  expect_true(data_verify("a", s, roots))
  put("proj/a.tif", "bad!")
  expect_equal(flag("a"), "")                 # size alone misses it
  expect_false(data_verify("a", s, roots))
  expect_true(is.na(data_verify("d", s, roots)))
})

test_that("the log remembers each NAS, expires, and notices deletions", {
  two <- src("ortho", "s1:o.tif", copies = "s2:o.tif", if_lost = "irreplaceable", bytes = NA, sha256 = "")
  for (d in c("s1", "s2")) { dir.create(file.path(box, d)); put(file.path(d, "o.tif"), "photo") }
  log <- file.path(box, "last_seen.csv")
  at <- function(site) c(project = file.path(box, "proj"), setNames(file.path(box, site), site))
  visit <- function(site, day) data_record(log, two, at(site), as.Date(day))
  check <- function(site, day) data_status(sources = two, roots = at(site), seen = data_seen(log), today = as.Date(day))

  visit("s1", "2027-01-05")
  expect_equal(check("s1", "2027-01-05")$flag, "fewer than 2 confirmed copies")
  visit("s2", "2027-01-20")                               # s1 isn't connected; its entry must survive
  expect_equal(nrow(data_seen(log)), 2)
  st <- check("s1", "2027-02-01")
  expect_equal(st$flag, "")
  expect_match(st$elsewhere, "s2: seen 2027-01-20")
  expect_equal(check("s1", "2027-12-01")$flag, "fewer than 2 confirmed copies")   # too old to count

  put("s2/o.tif", "photo, half synced"); visit("s2", "2027-02-10")
  expect_match(check("s1", "2027-02-11")$flag, "SIZE DIFFERS: s2")
  file.remove(file.path(box, "s2/o.tif")); visit("s2", "2027-02-12")
  expect_equal(data_seen(log)$place, "s1:o.tif")
})

test_that("projects are found from subfolders and can't be redirected by the shared roots file", {
  p <- file.path(box, "found"); dir.create(file.path(p, "data"), recursive = TRUE); dir.create(file.path(p, "review"))
  writeLines(paste(names(s), collapse = ","), file.path(p, "data", "sources.csv"))
  old <- setwd(file.path(p, "review")); on.exit(setwd(old))
  expect_equal(basename(data_repo_root()), "found")
  expect_equal(nrow(data_status()), 0)                    # an empty table is fine
  writeLines(c("# note", "root,path", "project,/somewhere/else", "nas,/n"), file.path(box, "roots.csv"))
  r <- data_roots(file.path(box, "roots.csv"))
  expect_equal(basename(r[["project"]]), "found")
  expect_equal(r[["nas"]], "/n")
})
