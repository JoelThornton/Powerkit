# Validation: precision planning for a screening or diagnostic measure
# (design "precision", templates "sensitivity_specificity" and "auc";
# backend-diagnostic-precision.R). Backends: presize (prec_sens(),
# prec_spec(), prec_auc()) and Obuchowski and McClish's binormal formula as
# Machin, Campbell, Tan and Tan (2009) give it. Build guide section 6:
#   1. published examples (placeholders for the maintainer)
#   2. simulated studies of the planned size, each interval computed here
#      from its formula without presize: with the number with the
#      condition drawn binomially, the median width is close to the width
#      planned for and the intervals cover the true value; for the AUC, the
#      planned standard error against the spread of AUCs in simulated
#      studies of normal scores
# Values transcribed from a published source or G*Power (tests marked
# "(published)" or "(G*Power value)", or a value whose comment cites its
# source) are owned by the maintainer: do not edit them. Other expected
# values were written with the code (CLAUDE.md, Non-negotiables).
# Skipped unless POWERKIT_FULL_VALIDATION=true.

diagnostic_validation_spec <- function(name, ...) {
  spec <- unclass(read_spec(system.file("specs", paste0(name, ".json"), package = "powerkit"), validate = FALSE))
  changes <- list(...)
  for (path in names(changes)) spec[[strsplit(path, ".", fixed = TRUE)[[1]]]] <- changes[[path]]
  spec
}

# Wilson's interval for x successes in n, from its formula.
wilson_interval <- function(x, n, level = 0.95) {
  z <- stats::qnorm(1 - (1 - level) / 2)
  p <- x / n
  centre <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  c(centre - half, centre + half)
}

# 1. Published examples ------------------------------------------------------------

test_that("AUC by Obuchowski and McClish: matches Machin et al.'s Example 13.5 (published)", {
  skip_unless_full_validation()
  # Source: Machin, Campbell, Tan & Tan (2009), Sample Size Tables for
  #   Clinical Studies, 3rd ed., Section 13.6, Example 13.5 (pp. 167-168;
  #   refs.bib Machin2009_sample_size_tables), planning Obuchowski and
  #   McClish's (1997) MRI study. Transcribe the anticipated proportion
  #   with an abnormality, the specificity, the sensitivity, the
  #   confidence level, the interval's width, the SD (sigma) the book
  #   computes, and the sample size its software SSS gives (the book's
  #   own hand calculation rounds, so take SSS's total N).
  prevalence <- TODO_PUBLISHED_VALUE
  specificity <- TODO_PUBLISHED_VALUE
  sensitivity <- TODO_PUBLISHED_VALUE
  level <- TODO_PUBLISHED_VALUE
  width <- TODO_PUBLISHED_VALUE
  sigma <- TODO_PUBLISHED_VALUE
  n_total <- TODO_PUBLISHED_VALUE
  skip_if_todo(prevalence, specificity, sensitivity, level, width, sigma, n_total)
  spec <- diagnostic_validation_spec("precision_auc", target_test.method = "obuchowski", target_test.alpha = 1 - level,
    population = list(metric = "auc", sensitivity = sensitivity, specificity = specificity, prevalence = prevalence),
    goal = list(type = "precision", width = width))
  r <- run_spec(spec)
  expect_equal(auc_obuchowski_sd(r$precision$effect, prevalence), sigma, tolerance = 0.002)
  expect_equal(r$precision$n, n_total)
})

test_that("AUC by Obuchowski and McClish: matches a row of Machin et al.'s Table 13.6 (published)", {
  skip_unless_full_validation()
  # Source: Machin et al. (2009), Table 13.6 (p. 177), which gives the
  #   number in each group, m (the total is (1 + R) m). Transcribe one
  #   row: R (people without the condition for each with it), the false
  #   positive rate (1 - specificity), the true positive rate
  #   (sensitivity), the confidence level, the width and m. Check that the
  #   table's m is the number with the condition (the book's Equation
  #   13.19), not each group's size.
  ratio <- TODO_PUBLISHED_VALUE
  fpr <- TODO_PUBLISHED_VALUE
  tpr <- TODO_PUBLISHED_VALUE
  level <- TODO_PUBLISHED_VALUE
  width <- TODO_PUBLISHED_VALUE
  m <- TODO_PUBLISHED_VALUE
  skip_if_todo(ratio, fpr, tpr, level, width, m)
  spec <- diagnostic_validation_spec("precision_auc", target_test.method = "obuchowski", target_test.alpha = 1 - level,
    population = list(metric = "auc", sensitivity = tpr, specificity = 1 - fpr, prevalence = 1 / (1 + ratio)),
    goal = list(type = "precision", width = width))
  r <- run_spec(spec)
  expect_equal(r$precision$n / (1 + ratio), m, tolerance = 0.02)
})

test_that("sensitivity and specificity: match a published precision example (published)", {
  skip_unless_full_validation()
  # Source: to be chosen by the maintainer (Machin et al., 2009, plan
  #   tests of sensitivity, not intervals; a published worked example of
  #   the sample size for a sensitivity's confidence interval of a chosen
  #   width, with the prevalence). Transcribe the sensitivity, the
  #   prevalence, the confidence level, the full width (twice the margin
  #   if the source gives a margin), the interval the source uses, and its
  #   number with the condition and total.
  sensitivity <- TODO_PUBLISHED_VALUE
  prevalence <- TODO_PUBLISHED_VALUE
  level <- TODO_PUBLISHED_VALUE
  width <- TODO_PUBLISHED_VALUE
  method <- TODO_PUBLISHED_VALUE
  n_with <- TODO_PUBLISHED_VALUE
  n_total <- TODO_PUBLISHED_VALUE
  skip_if_todo(sensitivity, prevalence, level, width, method, n_with, n_total)
  spec <- diagnostic_validation_spec("precision_sensitivity_specificity", target_test.method = method, target_test.estimate = "sensitivity",
    target_test.alpha = 1 - level, population.sensitivity = sensitivity, population.prevalence = prevalence,
    goal = list(type = "precision", width = width))
  r <- run_spec(spec)
  expect_equal(r$precision$parts$group_needed[1], n_with)
  expect_equal(r$precision$n, n_total)
})

# 2. Simulated studies ------------------------------------------------------------

test_that("sensitivity: simulated studies of the planned size give the width planned and cover the true value", {
  skip_unless_full_validation()
  spec <- diagnostic_validation_spec("precision_sensitivity_specificity", target_test.estimate = "sensitivity")
  r <- run_spec(spec)
  n <- r$precision$n
  set.seed(20261129)
  nrep <- 20000
  with <- stats::rbinom(nrep, n, 0.2)
  positives <- stats::rbinom(nrep, with, 0.85)
  limits <- vapply(seq_len(nrep), function(i) wilson_interval(positives[i], with[i]), numeric(2))
  widths <- limits[2, ] - limits[1, ]
  # The plan is for the width at the expected numbers, so about half of
  # studies come out wider: the median is close to the target.
  expect_equal(stats::median(widths), 0.1, tolerance = 0.02)
  expect_equal(mean(widths <= 0.1), 0.5, tolerance = 0.1)
  coverage <- mean(limits[1, ] <= 0.85 & limits[2, ] >= 0.85)
  expect_gt(coverage, 0.93)
  expect_lt(coverage, 0.97)
  # The share of studies with fewer with the condition than planned is the
  # chance the result reports.
  expect_equal(mean(with < r$precision$parts$group_needed[1]), r$precision$parts$chance_short[1], tolerance = 0.03)
})

test_that("AUC: both standard errors are close to, and not below, the spread of AUCs in simulated normal scores", {
  skip_unless_full_validation()
  set.seed(20261130)
  for (case in list(c(auc = 0.7, prev = 0.5), c(auc = 0.8, prev = 0.3), c(auc = 0.9, prev = 0.2))) {
    spec <- diagnostic_validation_spec("precision_auc", population = list(metric = "auc", auc = case[["auc"]], prevalence = case[["prev"]]))
    hm <- run_spec(spec)
    n <- hm$precision$n
    n_with <- round(n * case[["prev"]])
    n_without <- n - n_with
    a <- sqrt(2) * stats::qnorm(case[["auc"]])
    aucs <- vapply(seq_len(4000), function(i) {
      x <- stats::rnorm(n_without)
      y <- stats::rnorm(n_with, a)
      # The Mann-Whitney estimate of the AUC.
      (sum(rank(c(y, x))[seq_len(n_with)]) - n_with * (n_with + 1) / 2) / (n_with * n_without)
    }, numeric(1))
    observed_se <- stats::sd(aucs)
    hm_se <- hm$precision$width / (2 * stats::qnorm(0.975))
    ob_se <- auc_obuchowski_sd(case[["auc"]], case[["prev"]]) / sqrt(n * case[["prev"]])
    info <- sprintf("AUC %s, prevalence %s", case[["auc"]], case[["prev"]])
    # Both are somewhat conservative for normal scores (29 November 2026:
    # Hanley and McNeil's by up to about 20%, Obuchowski's by up to about
    # 35%, at an AUC of 0.9); neither should fall below the observed spread.
    expect_gte(hm_se, 0.97 * observed_se, label = info)
    expect_gte(ob_se, hm_se, label = info)
    expect_lt(hm_se, 1.3 * observed_se, label = info)
  }
})
