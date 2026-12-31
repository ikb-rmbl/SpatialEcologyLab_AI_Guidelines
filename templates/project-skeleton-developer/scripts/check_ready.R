# Is this project ready to report? Run from the project root:
#   Rscript scripts/check_ready.R
# Lists decisions nobody has settled or explained, and R/core code that has
# changed since a person signed off on it. Exits with status 1 if anything is found.
# It checks the paperwork, not the science.

problems <- character()

log <- paste(readLines("DECISIONS.md", warn = FALSE), collapse = "\n")
log <- gsub("(?s)<!--.*?-->", "", log, perl = TRUE)
entries <- strsplit(log, "\n(?=### )", perl = TRUE)[[1]]
entries <- entries[grepl("^### ", entries)]

field <- function(entry, name) {
  line <- grep(paste0("**", name, ":**"), strsplit(entry, "\n")[[1]], fixed = TRUE, value = TRUE)
  if (length(line) == 0) return("")
  trimws(sub(".*?:\\*\\*", "", line[1], perl = TRUE))
}

for (entry in entries) {
  title <- sub("^### ", "", strsplit(entry, "\n")[[1]][1])
  status <- field(entry, "Status")
  explained <- field(entry, "Explained without AI")
  if (grepl("^withdrawn", status, ignore.case = TRUE)) next
  if (!grepl("^decided by [^<[:space:]]", status, ignore.case = TRUE)) {
    problems <- c(problems, sprintf("Not settled (%s): %s", if (nzchar(status)) status else "no status", title))
  }
  if (!nzchar(explained) || grepl("^(not yet|<)", explained, ignore.case = TRUE)) {
    problems <- c(problems, paste("Not yet explained:", title))
  }
}
if (length(entries) == 0) problems <- c(problems, "DECISIONS.md has no entries")

core <- list.files("R/core", "\\.(R|r|py|stan)$", full.names = TRUE, recursive = TRUE)
now <- tools::md5sum(core)
signed <- if (file.exists("review/signed.csv")) read.csv("review/signed.csv") else data.frame(file = character(), md5 = character())
for (f in core) {
  was <- signed$md5[signed$file == f]
  if (length(was) == 0) {
    problems <- c(problems, paste("Never reviewed:", f))
  } else if (was[1] != now[[f]]) {
    problems <- c(problems, paste("Changed since review:", f))
  }
}

if (length(problems) > 0) {
  cat("Not ready to report:\n", paste0("  - ", problems, "\n"), sep = "")
  quit(status = 1)
}
cat("Ready: all decisions settled and explained, all core code reviewed.\n")
