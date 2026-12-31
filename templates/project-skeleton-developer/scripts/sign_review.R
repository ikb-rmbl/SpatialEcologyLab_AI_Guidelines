# For a PERSON to run, after reading the walkthroughs and the code in R/core:
#   Rscript scripts/sign_review.R "Your Name"
#   Rscript scripts/sign_review.R "Your Name" R/core/one_file.R
# Records which version of each file you read. If the code changes later,
# check_ready.R asks for a new review. Agents are told, and set, not to run this.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) == 0 || !nzchar(args[1])) stop('Give your name: Rscript scripts/sign_review.R "Your Name"')

core <- list.files("R/core", "\\.(R|r|py|stan)$", full.names = TRUE, recursive = TRUE)
files <- if (length(args) > 1) args[-1] else core
unknown <- setdiff(files, core)
if (length(unknown) > 0) stop("Not in R/core: ", paste(unknown, collapse = ", "))

path <- "review/signed.csv"
old <- if (file.exists(path)) read.csv(path) else NULL
new <- data.frame(file = files, md5 = unname(tools::md5sum(files)), reviewer = args[1], date = as.character(Sys.Date()))
signed <- rbind(old[!old$file %in% files, ], new)
write.csv(signed[order(signed$file), ], path, row.names = FALSE)
cat("Signed by ", args[1], ":\n", paste0("  - ", files, "\n"), sep = "")
