#!/usr/bin/env Rscript
# 08a_power_simulation.R — sample size for the Seam Test, by simulation (PREREG.md section 8)
#
# What it does
#   For each number of repeats R = 1..10, it simulates 1,000 datasets from the
#   primary model in PREREG section 7.2, fits that model to each, and records:
#     power      share of datasets with beta_fit = -0.223 whose 95% CI excludes 0
#     precision  share of datasets with beta_fit = 0 whose 95% CI lies inside (-0.223, 0.223)
#   The chosen R is the smallest with both shares >= 0.80. If none reaches it by
#   R = 10, the main test does not run (PREREG section 8). R values are run in
#   ascending order and the run stops at the first R that passes, which gives the
#   same answer as running all ten. --full 1 runs every R anyway, for the curve.
#   It also records the false-positive rate (share of beta_fit = 0 datasets whose
#   CI excludes 0), which should sit near 0.05 if the intervals are honest.
#
# Inputs
#   --inputs standin   Stand-in fit scores and gate rates. Output is PROVISIONAL and
#                      does not set the sample size. Use it to check the machinery.
#   --inputs <dir>     A directory holding fit_wc.csv (concept, sentence, fit_wc) from
#                      scripts/02_fit_scores.py and gate.json ({"p_injected": .., "p_sham": ..,
#                      "sd_sentence": .., "sd_pairing": ..}) from scripts/03_calibrate.py.
#                      This is the binding run.
#
# Reproducibility
#   Every simulated dataset is seeded from the master seed and its own index, so the
#   result does not depend on the number of cores. Tested with R 4.3.3 and lme4 1.1-35.1;
#   the versions used are written to the output. Run from the repository root:
#     Rscript scripts/08a_power_simulation.R --inputs standin
#
# Fitting on counts
#   Every repeat of one pairing has the same predictors, so the model is fitted to
#   hits out of trials per pairing (and per sham passage). That is the same likelihood
#   as fitting trial by trial, and it keeps 20,000 fits to minutes.

suppressPackageStartupMessages({
  library(lme4)
  library(parallel)
})

# ---------------------------------------------------------------- arguments
args <- commandArgs(trailingOnly = TRUE)
opt <- list(inputs = "standin", reps = 1000L, rmax = 10L, full = 0L, psock = 0L,
            shams = 1L, cores = detectCores(),
            seed = 20261201L, out = "results")
i <- 1
while (i <= length(args)) {
  key <- sub("^--", "", args[i]); val <- args[i + 1]
  if (!key %in% names(opt)) stop("unknown argument --", key)
  opt[[key]] <- if (is.integer(opt[[key]])) as.integer(val) else val
  i <- i + 2
}

RNGkind("L'Ecuyer-CMRG", "Inversion", "Rejection")

# ---------------------------------------------------------------- fixed by PREREG
SESOI      <- log(1 / 0.80)   # 0.223, PREREG 7.3
TARGET     <- 0.80            # PREREG 8
SD_CONCEPT <- 0.5             # concept offsets, PREREG 8
N_CONCEPT  <- 20L
N_SENT     <- 40L

# ---------------------------------------------------------------- inputs
standin_inputs <- function(seed) {
  # Stand-in fit scores with the design's structure: sentences 2k-1 and 2k are
  # written around concept k; concepts 2j-1 and 2j are topic partners. Each concept
  # therefore meets 2 sentences it fits, 2 its partner fits, and 36 it does not.
  # Surprisal values (nats) are invented for the stand-in only.
  set.seed(seed)
  g <- expand.grid(concept = seq_len(N_CONCEPT), sentence = seq_len(N_SENT))
  owner   <- (g$sentence + 1L) %/% 2L
  partner <- ifelse(g$concept %% 2L == 1L, g$concept + 1L, g$concept - 1L)
  kind <- ifelse(owner == g$concept, "own", ifelse(owner == partner, "partner", "other"))
  surprisal <- ifelse(kind == "own", rnorm(nrow(g), 2, 1),
               ifelse(kind == "partner", rnorm(nrow(g), 5, 1.5), rnorm(nrow(g), 10, 2)))
  # Some concepts are simply less expected than others (frequency). That shift is
  # removed by within-concept centring, but it is kept so the between-concept share
  # reported in config.txt is not trivially zero.
  surprisal <- surprisal + rnorm(N_CONCEPT, 0, 2)[g$concept]
  g$fit <- -surprisal
  list(fit = g, p_injected = 0.25, p_sham = 0.10,   # the gate's minimum passing margin
       sd_sentence = 0.5, sd_pairing = 0.5, kind = "standin")
}

file_inputs <- function(dir) {
  fit <- read.csv(file.path(dir, "fit_wc.csv"))
  stopifnot(all(c("concept", "sentence", "fit_wc") %in% names(fit)), nrow(fit) == 800L)
  gate <- jsonlite::fromJSON(file.path(dir, "gate.json"))
  fit$fit <- fit$fit_wc
  list(fit = fit, p_injected = gate$p_injected, p_sham = gate$p_sham,
       sd_sentence = max(0.5, gate$sd_sentence), sd_pairing = max(0.5, gate$sd_pairing),
       kind = "binding")
}

inp <- if (opt$inputs == "standin") standin_inputs(opt$seed) else file_inputs(opt$inputs)

# Centre fit within concept and scale by the pooled within-concept SD (PREREG 3.1)
d <- inp$fit
d$concept  <- factor(d$concept)
d$sentence <- factor(d$sentence)
d$fit_c  <- d$fit - ave(d$fit, d$concept)
d$fit_wc <- d$fit_c / sqrt(sum(d$fit_c^2) / (nrow(d) - nlevels(d$concept)))
between_share <- var(ave(d$fit, d$concept)) / var(d$fit)

# Concept offsets on injected rows, sum-to-zero coded, built by hand so the
# columns are exactly inj x contrast (PREREG 7.2)
C <- contr.sum(N_CONCEPT)[as.integer(d$concept), , drop = FALSE]
colnames(C) <- paste0("c", seq_len(N_CONCEPT - 1L))

inj_rows <- data.frame(inj = 1, inj_fit = d$fit_wc, C,
                       sentence = d$sentence, pairing = factor(seq_len(nrow(d))))
sham_rows <- data.frame(inj = 0, inj_fit = 0,
                        matrix(0, N_SENT, N_CONCEPT - 1L, dimnames = list(NULL, colnames(C))),
                        sentence = factor(seq_len(N_SENT), levels = levels(d$sentence)),
                        pairing = factor("sham"))
design <- rbind(inj_rows, sham_rows)
design$pairing <- factor(design$pairing)

fml <- as.formula(paste(
  "cbind(hits, misses) ~ inj + inj_fit +", paste(paste0("inj_", colnames(C)), collapse = " + "),
  "+ (1 | sentence) + (0 + inj | pairing)"))
for (k in colnames(C)) design[[paste0("inj_", k)]] <- design[[k]]

b_inj  <- qlogis(inp$p_injected)
b_sham <- qlogis(inp$p_sham)

# ---------------------------------------------------------------- one dataset
simulate_fit <- function(R, beta, rep_id) {
  # Seed depends only on (R, beta, rep), never on scheduling. RNGkind is set here too,
  # because worker processes on Windows do not inherit it from the main process.
  RNGkind("L'Ecuyer-CMRG", "Inversion", "Rejection")
  set.seed(opt$seed + 1e6 * R + 1e5 * (beta != 0) + rep_id)
  a <- rnorm(N_CONCEPT, 0, SD_CONCEPT)
  u <- rnorm(N_SENT, 0, inp$sd_sentence)
  w <- rnorm(nrow(d), 0, inp$sd_pairing)
  eta_inj  <- b_inj + a[as.integer(d$concept)] + beta * d$fit_wc + u[as.integer(d$sentence)] + w
  eta_sham <- b_sham + u
  n_inj  <- rep(R, nrow(d))
  n_sham <- rep(R * opt$shams, N_SENT)
  hits <- c(rbinom(nrow(d), n_inj, plogis(eta_inj)), rbinom(N_SENT, n_sham, plogis(eta_sham)))
  dd <- design
  dd$hits <- hits; dd$misses <- c(n_inj, n_sham) - hits
  m <- tryCatch(
    suppressMessages(glmer(fml, data = dd, family = binomial,
                           control = glmerControl(optimizer = "bobyqa", calc.derivs = FALSE))),
    error = function(e) NULL)
  # calc.derivs = FALSE skips lme4's finite-difference gradient check, which halves
  # the fit time; the estimate is unchanged and the SE agrees to the third decimal.
  if (is.null(m)) return(c(R = R, beta = beta, rep = rep_id, est = NA, se = NA, singular = NA))
  cf <- summary(m)$coefficients["inj_fit", ]
  # Singular = a variance estimated at zero. Expected at small R, where repeats of a
  # pairing are too few to show pairing-to-pairing variation. Not a failed fit.
  c(R = R, beta = beta, rep = rep_id, est = cf[["Estimate"]], se = cf[["Std. Error"]],
    singular = as.numeric(isSingular(m)))
}

# ---------------------------------------------------------------- run
summarise <- function(res, R) {
  p <- res[res$beta != 0, ]; z <- res[res$beta == 0, ]
  data.frame(R = R,
             injected_trials = R * nrow(d), sham_trials = R * opt$shams * N_SENT,
             power = mean(p$lo > 0 | p$hi < 0, na.rm = TRUE),
             precision = mean(z$lo > -SESOI & z$hi < SESOI, na.rm = TRUE),
             false_positive = mean(z$lo > 0 | z$hi < 0, na.rm = TRUE),
             mean_est_power = mean(p$est, na.rm = TRUE),
             median_se_null = median(z$se, na.rm = TRUE),
             failed_fits = sum(is.na(res$est)),
             singular_fits = sum(res$singular == 1, na.rm = TRUE))
}

# Parallel map. mclapply forks, which Windows does not support, so Windows (or
# --psock 1) uses a socket cluster instead. Seeds are per task, so both give the
# same numbers.
use_psock <- .Platform$OS.type == "windows" || opt$psock == 1L
if (use_psock && opt$cores > 1L) {
  cl <- makeCluster(opt$cores)
  on.exit(stopCluster(cl), add = TRUE)
  clusterEvalQ(cl, suppressPackageStartupMessages(library(lme4)))
  clusterExport(cl, c("opt", "inp", "d", "design", "fml", "b_inj", "b_sham",
                      "N_CONCEPT", "N_SENT", "SD_CONCEPT", "simulate_fit"))
  pmap <- function(n, f) parLapply(cl, seq_len(n), f)
} else {
  pmap <- function(n, f) mclapply(seq_len(n), f, mc.cores = opt$cores)
}

t0 <- Sys.time()
all_res <- list(); summ <- NULL; chosen <- NA
for (R in seq_len(opt$rmax)) {
  tasks <- expand.grid(rep = seq_len(opt$reps), beta = c(-SESOI, 0))
  if (use_psock && opt$cores > 1L) clusterExport(cl, c("R", "tasks"), envir = environment())
  r <- pmap(nrow(tasks), function(j) simulate_fit(R, tasks$beta[j], tasks$rep[j]))
  r <- as.data.frame(do.call(rbind, r))
  r$lo <- r$est - qnorm(0.975) * r$se
  r$hi <- r$est + qnorm(0.975) * r$se
  all_res[[R]] <- r
  s <- summarise(r, R); summ <- rbind(summ, s)
  cat(sprintf("R = %2d  power %.3f  precision %.3f  false-positive %.3f  (%.1f min)\n",
              R, s$power, s$precision, s$false_positive,
              as.numeric(difftime(Sys.time(), t0, units = "mins"))))
  if (is.na(chosen) && s$power >= TARGET && s$precision >= TARGET) {
    chosen <- R
    if (!opt$full) break
  }
}
res <- do.call(rbind, all_res)
elapsed <- as.numeric(difftime(Sys.time(), t0, units = "mins"))

# ---------------------------------------------------------------- write
label <- if (inp$kind == "standin") "provisional" else "binding"
outdir <- file.path(opt$out, sprintf("%s_power_simulation_%s", format(Sys.Date()), label))
if (dir.exists(outdir)) stop(outdir, " exists; results are never overwritten")
dir.create(outdir, recursive = TRUE)

write.csv(summ, file.path(outdir, "summary.csv"), row.names = FALSE)
write.csv(res, file.path(outdir, "fits.csv"), row.names = FALSE)
write.csv(d[, c("concept", "sentence", "fit", "fit_wc")], file.path(outdir, "fit_inputs.csv"), row.names = FALSE)
writeLines(capture.output(sessionInfo()), file.path(outdir, "sessionInfo.txt"))

cfg <- c(
  sprintf("inputs: %s (%s)", opt$inputs, inp$kind),
  sprintf("master_seed: %d", opt$seed),
  sprintf("datasets_per_cell: %d", opt$reps),
  sprintf("R_range: 1..%d", opt$rmax),
  sprintf("shams_per_passage_per_repeat: %d", opt$shams),
  sprintf("p_injected: %.3f", inp$p_injected), sprintf("p_sham: %.3f", inp$p_sham),
  sprintf("sd_concept: %.2f", SD_CONCEPT), sprintf("sd_sentence: %.2f", inp$sd_sentence),
  sprintf("sd_pairing: %.2f", inp$sd_pairing),
  sprintf("sesoi_logodds: %.4f", SESOI), sprintf("target: %.2f", TARGET),
  sprintf("between_concept_share_of_fit_variance: %.3f", between_share),
  sprintf("cores: %d", opt$cores), sprintf("minutes: %.1f", elapsed),
  sprintf("chosen_R: %s", ifelse(is.na(chosen), "none <= rmax; main test does not run", chosen)))
writeLines(cfg, file.path(outdir, "config.txt"))

cat(cfg, sep = "\n"); cat("\n"); print(summ, row.names = FALSE)
cat("\nWritten to", outdir, "\n")
