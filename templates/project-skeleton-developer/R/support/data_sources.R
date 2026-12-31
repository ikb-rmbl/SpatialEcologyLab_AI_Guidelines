# =============================================================================
# data_sources.R -- find datasets by name, and see which copies exist right now
# =============================================================================
# data/sources.csv says what each dataset is and where its master lives (in git).
# ~/.config/rmbl-data/roots.csv says where those places are on THIS computer (not in git).
#
# From a terminal, in the project folder:
#   Rscript <this file>             what is where: this computer and connected drives
#   Rscript <this file> --online    also ask the cloud
#   Rscript <this file> --verify    also compare local files with their checksums
#   Rscript <this file> --record    also note what's on the connected NAS or drives
#
# In code, after source()-ing this file:
#
#   data_path("lai_model")      path to the best available copy
#   data_status()               what is where, checked now
#   data_verify("lai_model")    does the local copy match its recorded checksum?
#   data_record()               note in data/last_seen.csv what is on the drives connected now
#
# Nothing here copies, moves or deletes data. Base R only (data_verify needs digest).
# data_sources.py does the same in Python and shares the same files. Change both together.
# =============================================================================

# The project folder: the nearest folder at or above this one that has data/sources.csv.
data_repo_root <- function() {
  d <- normalizePath(Sys.getenv("RMBL_DATA_REPO", unset = getwd()), winslash = "/")
  while (!file.exists(file.path(d, "data", "sources.csv"))) {
    if (dirname(d) == d) stop("No data/sources.csv in this folder or any folder above it")
    d <- dirname(d)
  }
  d
}

data_sources <- function(file = file.path(data_repo_root(), "data", "sources.csv")) {
  s <- read.csv(file, colClasses = "character", na.strings = NULL, strip.white = TRUE, fileEncoding = "UTF-8-BOM")
  need <- c("id", "description", "if_lost", "remake_with", "master", "local", "local_form", "copies", "bytes", "sha256", "notes")
  if (length(setdiff(need, names(s)))) stop("sources.csv is missing: ", paste(setdiff(need, names(s)), collapse = ", "))
  s$bytes <- suppressWarnings(as.numeric(s$bytes))
  if (anyDuplicated(s$id)) stop("Repeated id in sources.csv: ", s$id[anyDuplicated(s$id)])
  s
}

# Named vector: root name -> folder or web address on this computer.
# "project" is always this repo: the roots file is shared by all your projects.
data_roots <- function(file = Sys.getenv("RMBL_DATA_ROOTS", unset = "~/.config/rmbl-data/roots.csv")) {
  roots <- c(project = data_repo_root())
  if (file.exists(file)) {
    r <- read.csv(file, colClasses = "character", comment.char = "#", strip.white = TRUE)
    r <- r[r$root != "project", ]
    roots[r$root] <- r$path
  }
  roots
}

.is_url <- function(x) grepl("^https?://", x)

# "onedrive:data/ortho" -> list(root, rel, full); full is NA if the root isn't set up here.
.locate <- function(where, roots) {
  root <- sub(":.*", "", where)
  rel <- sub("^[^:]*:", "", where)
  base <- unname(roots[root])
  full <- if (is.na(base) || rel == "?") NA_character_ else if (nzchar(rel)) paste0(sub("/$", "", base), "/", rel) else base
  if (!is.na(full) && !.is_url(full)) full <- path.expand(full)
  list(root = root, rel = rel, base = base, full = full)
}

# State of one location: here | online-only | partly online-only | absent |
#   not connected | path not recorded | cloud | cloud (not checked) | cloud (no answer)
# "online-only" = listed by OneDrive/Google Drive, but the contents aren't on this disk.
# Only file listings are read, so checking never triggers a download.
.probe <- function(where, roots, online = FALSE) {
  loc <- .locate(where, roots)
  out <- function(state, bytes = NA_real_, n = NA_integer_) list(state = state, bytes = bytes, n = n, full = loc$full)
  if (loc$rel == "?") return(out("path not recorded"))
  if (is.na(loc$base)) return(out("not connected"))
  if (.is_url(loc$full)) {
    if (!online) return(out("cloud (not checked)"))
    h <- tryCatch(curlGetHeaders(loc$full, timeout = 15), error = function(e) NULL)
    if (is.null(h) || !identical(attr(h, "status"), 200L)) return(out("cloud (no answer)"))
    len <- grep("^content-length:", h, ignore.case = TRUE, value = TRUE)
    return(out("cloud", if (length(len)) as.numeric(gsub("\\D", "", tail(len, 1))) else NA_real_, 1L))
  }
  if (!dir.exists(path.expand(loc$base))) return(out("not connected"))
  hits <- if (file.exists(loc$full)) loc$full else Sys.glob(loc$full)
  files <- unlist(lapply(hits, function(h) if (dir.exists(h)) list.files(h, recursive = TRUE, full.names = TRUE) else h))
  files <- files[!grepl("/@eaDir/", files, fixed = TRUE)]   # Synology thumbnail folders
  if (length(files) == 0) return(out("absent"))
  absent_here <- .online_only(files)
  state <- if (all(absent_here)) "online-only" else if (any(absent_here)) "partly online-only" else "here"
  out(state, sum(file.size(files)), length(files))
}

# macOS marks files whose contents are only in the cloud as "dataless".
.online_only <- function(files) {
  if (Sys.info()[["sysname"]] != "Darwin") return(rep(FALSE, length(files)))
  chunks <- split(files, ceiling(seq_along(files) / 200))
  flags <- unlist(lapply(chunks, function(f) system2("/usr/bin/stat", c("-f", "%Sf", shQuote(f)), stdout = TRUE)))
  if (length(flags) != length(files)) stop("Couldn't read file flags")
  unname(grepl("dataless", flags))
}

.places <- function(s) {
  copies <- trimws(strsplit(s$copies, ";")[[1]])
  all <- c(if (nzchar(s$local)) paste0("project:", s$local), s$master, copies)
  unique(all[nzchar(all)])
}

# Best copy, in order: this project, the master, then other copies.
#   download = TRUE        allow a OneDrive/Google Drive file that will download when read
#   if_missing = "local"   return the expected local path instead of stopping
data_path <- function(id, download = FALSE, if_missing = c("stop", "local"),
                      sources = data_sources(), roots = data_roots()) {
  if_missing <- match.arg(if_missing)
  s <- sources[sources$id == id, ]
  if (nrow(s) == 0) stop("No dataset called '", id, "' in data/sources.csv")
  tried <- character()
  for (where in .places(s)) {
    p <- .probe(where, roots)
    if (p$state == "here" || (download && grepl("online-only", p$state))) return(p$full)
    if (startsWith(p$state, "cloud") && grepl("\\.(tif|vrt)$", p$full)) return(paste0("/vsicurl/", p$full))
    tried <- c(tried, sprintf("  %-20s %s", p$state, where))
  }
  if (if_missing == "local" && nzchar(s$local)) return(.locate(paste0("project:", s$local), roots)$full)
  stop("'", id, "' isn't readable from this computer. Looked in:\n", paste(tried, collapse = "\n"),
       "\n", if (any(grepl("online-only", tried))) "Use download = TRUE to let OneDrive or Google Drive fetch it.\n",
       if (nzchar(s$remake_with)) paste0("To remake it: ", s$remake_with, "\n"), call. = FALSE)
}

# --- Last-seen log ------------------------------------------------------------
# The two NAS systems can't be reached at once, so remember what was on each and when.
seen_max_days <- 180   # older sightings are shown but no longer count as a confirmed copy

.seen_file <- function() file.path(data_repo_root(), "data", "last_seen.csv")

data_seen <- function(file = .seen_file()) {
  if (!file.exists(file)) return(data.frame(id = character(), place = character(), bytes = numeric(), files = integer(), date = character()))
  read.csv(file, colClasses = c(id = "character", place = "character", bytes = "numeric", files = "integer", date = "character"))
}

# Updates the log for folders reachable now. Places that aren't connected keep their old
# entry; a dataset that has gone from a connected place loses its entry.
data_record <- function(file = .seen_file(), sources = data_sources(), roots = data_roots(), today = Sys.Date()) {
  log <- data_seen(file)
  for (i in seq_len(nrow(sources))) for (where in .places(sources[i, ])) {
    if (startsWith(where, "project:") || .is_url(.locate(where, roots)$base)) next
    p <- .probe(where, roots)
    if (p$state %in% c("not connected", "path not recorded")) next
    log <- log[!(log$id == sources$id[i] & log$place == where), ]
    if (p$state != "absent")
      log <- rbind(log, data.frame(id = sources$id[i], place = where, bytes = p$bytes, files = p$n, date = as.character(today)))
  }
  log <- log[order(log$id, log$place, method = "radix"), ]   # same order on every computer
  shown <- transform(log, bytes = sprintf("%.0f", bytes))      # never 1e+05
  write.csv(shown, file, row.names = FALSE, quote = c(1, 2))
  invisible(log)
}

# One row per dataset. online = TRUE also asks the cloud whether its copies exist.
data_status <- function(online = FALSE, sources = data_sources(), roots = data_roots(),
                        seen = data_seen(), today = Sys.Date()) {
  if (nrow(sources) == 0) return(data.frame())
  rows <- lapply(seq_len(nrow(sources)), function(i) {
    s <- sources[i, ]
    places <- .places(s)
    is_project <- startsWith(places, "project:")
    p <- lapply(places, .probe, roots = roots, online = online)
    state <- vapply(p, `[[`, "", "state")
    size <- vapply(p, `[[`, 0, "bytes")
    held <- state %in% c("here", "online-only", "partly online-only", "cloud")
    for (j in which(state == "not connected")) {
      e <- seen[seen$id == s$id & seen$place == places[j], ]
      if (nrow(e) == 0) next
      state[j] <- paste("seen", e$date[1])
      size[j] <- e$bytes[1]
      held[j] <- as.numeric(as.Date(today) - as.Date(e$date[1])) <= seen_max_days
    }
    # A local copy converted from the master (e.g. to COG) is a different size by design.
    comparable <- !(is_project & s$local_form == "converted")
    # With no recorded size, copies outside the project should at least match each other.
    expected <- if (!is.na(s$bytes)) s$bytes else size[held & !is_project & !is.na(size)][1]
    wrong <- held & comparable & !is.na(size) & !is.na(expected) & size != expected
    elsewhere <- which(!is_project)
    ok_elsewhere <- any(held[elsewhere] & !wrong[elsewhere])
    unsure <- any(state[elsewhere] %in% c("not connected", "path not recorded", "cloud (not checked)", "cloud (no answer)"))
    flag <- if (any(wrong)) {
      paste("SIZE DIFFERS:", places[which(wrong)[1]])
    } else if (any(held & is_project) && length(elsewhere) == 0) {
      "ONLY ON THIS COMPUTER"
    } else if (any(held & is_project) && !ok_elsewhere) {
      if (unsure || any(startsWith(state[elsewhere], "seen"))) "other copy not confirmed" else "ONLY ON THIS COMPUTER"
    } else if (!any(held) && !unsure && !any(startsWith(state, "seen"))) {
      "NOT FOUND"
    } else if (s$if_lost %in% c("irreplaceable", "unknown", "") && sum(held & !wrong) < 2) {
      "fewer than 2 confirmed copies"
    } else ""
    data.frame(
      id = s$id,
      GB = round(max(c(size, s$bytes, 0), na.rm = TRUE) / 1e9, 2),
      project = if (any(is_project)) state[is_project][1] else "-",
      elsewhere = if (length(elsewhere)) paste(sprintf("%s: %s", sub(":.*", "", places[elsewhere]), state[elsewhere]), collapse = "; ") else "-",
      if_lost = s$if_lost,
      flag = flag
    )
  })
  do.call(rbind, rows)
}

# TRUE/FALSE, or NA if there is no recorded checksum or no local copy.
# A converted local copy can't be compared byte for byte, so it gives NA.
data_verify <- function(id, sources = data_sources(), roots = data_roots()) {
  s <- sources[sources$id == id, ]
  if (nrow(s) == 0) stop("No dataset called '", id, "' in data/sources.csv")
  if (!nzchar(s$sha256) || !nzchar(s$local) || s$local_form == "converted") return(NA)
  p <- .probe(paste0("project:", s$local), roots)
  if (p$state != "here" || p$n != 1L) return(NA)
  identical(digest::digest(file = p$full, algo = "sha256", serialize = FALSE), s$sha256)
}

# Runs only as `Rscript data_sources.R`, not when source()d.
if (sys.nframe() == 0L && !interactive()) {
  args <- commandArgs(trailingOnly = TRUE)
  options(width = 200)
  if ("--record" %in% args) {
    data_record()
    cat("Updated data/last_seen.csv. Commit it so others can see it.\n\n")
  }
  st <- data_status(online = "--online" %in% args)
  if (nrow(st) == 0) {
    cat("No datasets listed yet. Add a row to data/sources.csv (see data/README.md).\n")
  } else {
    print(st[order(st$flag == "", -st$GB), ], row.names = FALSE, right = FALSE)
    if ("--verify" %in% args) {
      ok <- vapply(st$id, data_verify, NA)
      cat("\nChecksums:", sum(ok, na.rm = TRUE), "match,", sum(!ok, na.rm = TRUE), "differ,", sum(is.na(ok)), "not comparable\n")
      if (any(!ok, na.rm = TRUE)) cat("DIFFER:", st$id[which(!ok)], "\n")
    }
    s <- data_sources()
    used <- sub(":.*", "", unlist(lapply(seq_len(nrow(s)), function(i) .places(s[i, ]))))
    missing <- setdiff(used, names(data_roots()))
    if (length(missing)) cat("\nNot set up on this computer:", paste(missing, collapse = ", "), "(see data/README.md)\n")
  }
}
