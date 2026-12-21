# Summarise the BehaviorSpace runs into the four walking criteria of the paper (Table 2)
# usage (from the repository root): Rscript replication/summarise.R replication/output
# Writes replication/results/summary.csv. Base R only.
args <- commandArgs(trailingOnly = TRUE)
dir <- if (length(args)) args[1] else "replication/output"
out <- "replication/results"
dir.create(out, showWarnings = FALSE, recursive = TRUE)

read_bs <- function(f) {
  d <- read.csv(f, skip = 6, check.names = FALSE)
  names(d)[names(d) == "[run number]"] <- "run"
  names(d)[names(d) == "[step]"] <- "step"
  names(d)[grepl("^ifelse-value", names(d))] <- "speed"
  names(d)[grepl("^count patches", names(d))] <- "walkable"
  names(d)[names(d) == "visited-patches"] <- "visits"
  names(d)[names(d) == "reached-destination"] <- "reached"
  d$speed[d$speed < 0] <- NA   # -1 = no agent still walking
  d
}

# Table 2 of the paper (average of 100 runs)
paper <- data.frame(scenario = rep(1:3, each = 2), agents = rep(c(25, 50), 3),
                    paper_incoherence = c(25, 18, 24, 19, 28, 20),
                    paper_coverage = c(0.16, 0.19, 0.15, 0.16, 0.17, 0.21),
                    paper_completion = c(0.21, 0.15, 0.16, 0.10, 0.35, 0.25),
                    paper_pace = c(1.03, 0.90, 0.97, 0.79, 1.06, 0.95))

res <- NULL
for (m in c("sim32rev2", "sim32rev3", "sim32rev4")) for (e in c("archived", "table1")) {
  f <- file.path(dir, sprintf("o2_%s_%s.csv", m, e))
  if (!file.exists(f)) next
  d <- read_bs(f)
  for (n in sort(unique(d[["num-agen"]]))) {
    x <- d[d[["num-agen"]] == n & d$step > 0, ]
    runs <- split(x, x$run)
    end <- do.call(rbind, lapply(runs, function(r) r[which.max(r$step), ]))
    res <- rbind(res, data.frame(
      scenario = c(sim32rev2 = 1, sim32rev3 = 2, sim32rev4 = 3)[[m]], model = m, values = e,
      agents = n, runs = length(runs),
      # incoherence: standard deviation over time of the "head" reporter (as in the original script)
      incoherence = round(mean(sapply(runs, function(r) sd(r$head))), 1),
      # coverage: share of walkable patches visited at least once by the end of the run
      coverage = round(mean(end$visits / end$walkable), 3),
      # completion: share of agents that reached the destination by the end of the run
      completion = round(mean(end$reached), 3),
      # pace: mean speed (patches per tick) of agents still walking, over the whole run
      pace = round(mean(x$speed, na.rm = TRUE), 3)))
  }
}
res <- merge(res, paper, by = c("scenario", "agents"))
res <- res[order(res$values, res$agents, res$scenario), ]
write.csv(res, file.path(out, "summary.csv"), row.names = FALSE)
print(res, row.names = FALSE)
