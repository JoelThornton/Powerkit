# Validation: testing a screening or diagnostic measure's sensitivity or
# specificity (target_test > accuracy, on the basic_test templates
# one_proportion, two_proportions and mcnemar; R/screening.R). The tests
# are the templates' own, validated in their own files; these check the
# number to recruit. Build guide section 6:
#   1. published examples (placeholders for the maintainer)
#   2. analytic: Machin et al.'s Equation 13.17 against the z test
#   3. simulated studies of the whole recruitment: the number with the
#      condition drawn binomially, then the test
# Values transcribed from a published source or G*Power (tests marked
# "(published)" or "(G*Power value)", or a value whose comment cites its
# source) are owned by the maintainer: do not edit them. Other expected
# values were written with the code (CLAUDE.md, Non-negotiables).
# Skipped unless POWERKIT_FULL_VALIDATION=true.

screening_validation_spec <- function(name, population, accuracy = "sensitivity", ...) {
  spec <- unclass(read_spec(system.file("specs", paste0(name, ".json"), package = "powerkit"), validate = FALSE))
  spec$population <- c(list(metric = "proportion"), population)
  spec$target_test$accuracy <- accuracy
  changes <- list(...)
  for (path in names(changes)) spec[[strsplit(path, ".", fixed = TRUE)[[1]]]] <- changes[[path]]
  spec
}

# 1. Published examples ------------------------------------------------------------

test_that("one measure against a benchmark: matches Machin et al.'s Example 13.3 (published)", {
  skip_unless_full_validation()
  # Source: Machin, Campbell, Tan & Tan (2009), Sample Size Tables for
  #   Clinical Studies, 3rd ed., Section 13.6, Example 13.3 (refs.bib
  #   Machin2009_sample_size_tables). Transcribe the known sensitivity
  #   (the benchmark), the planning sensitivity, the anticipated
  #   prevalence, the one-sided test size, the power, and the total N its
  #   software SSS gives by the exact binomial approach (not the hand
  #   calculation, which rounds).
  se_known <- TODO_PUBLISHED_VALUE
  se_plan <- TODO_PUBLISHED_VALUE
  prevalence <- TODO_PUBLISHED_VALUE
  alpha <- TODO_PUBLISHED_VALUE
  power <- TODO_PUBLISHED_VALUE
  n_total <- TODO_PUBLISHED_VALUE
  skip_if_todo(se_known, se_plan, prevalence, alpha, power, n_total)
  spec <- screening_validation_spec("one_proportion", list(p = se_plan, p0 = se_known, prevalence = prevalence),
    target_test.alternative = "greater", target_test.alpha = alpha, goal = list(type = "sample_size", power = power))
  r <- run_spec(spec)
  expect_equal(r$screening$n_recruit, n_total)
})

test_that("two measures in different people: matches Machin et al.'s Example 13.4 (published)", {
  skip_unless_full_validation()
  # Source: Machin et al. (2009), Example 13.4, the unpaired design.
  #   Transcribe the two sensitivities, the anticipated prevalence, the
  #   two-sided test size, the power, the book's number with the disease
  #   from Equation 13.17 (before rounding) and the total N its software
  #   SSS gives. Check whether N is the total across both groups: by
  #   Equation 13.17's form (twice Equation 3.2's), it is.
  se1 <- TODO_PUBLISHED_VALUE
  se2 <- TODO_PUBLISHED_VALUE
  prevalence <- TODO_PUBLISHED_VALUE
  alpha <- TODO_PUBLISHED_VALUE
  power <- TODO_PUBLISHED_VALUE
  n_disease <- TODO_PUBLISHED_VALUE
  n_total <- TODO_PUBLISHED_VALUE
  skip_if_todo(se1, se2, prevalence, alpha, power, n_disease, n_total)
  spec <- screening_validation_spec("two_proportions", list(p1 = se1, p2 = se2, prevalence = prevalence),
    target_test.alpha = alpha, goal = list(type = "sample_size", power = power))
  r <- run_spec(spec)
  # The z test gives each group a whole number of people, so its total
  # can be up to one person per group above the formula's.
  expect_gte(r$n_required$n, n_disease)
  expect_lte(r$n_required$n, n_disease + 2)
  # SSS's exact total may differ by a few people (2%).
  expect_equal(r$screening$n_recruit, n_total, tolerance = 0.03)
})

test_that("two measures in the same people: matches Machin et al.'s Example 13.4, paired (published)", {
  skip_unless_full_validation()
  # Source: Machin et al. (2009), Example 13.4, the paired design, by
  #   Equation 13.18 (which assumes the two tests' results are unrelated
  #   among people with the disease: a phi of 0 here). Transcribe the two
  #   sensitivities, the test size, the power and the number with the
  #   disease from Equation 13.18 before rounding. The book's SSS total for
  #   this design is not compared: record it in the comment if it should
  #   be, with the reason it differs.
  se1 <- TODO_PUBLISHED_VALUE
  se2 <- TODO_PUBLISHED_VALUE
  alpha <- TODO_PUBLISHED_VALUE
  power <- TODO_PUBLISHED_VALUE
  n_disease <- TODO_PUBLISHED_VALUE
  skip_if_todo(se1, se2, alpha, power, n_disease)
  spec <- screening_validation_spec("mcnemar", list(p_first_only = 0, p_second_only = 0,
    marginal = list(p_first = se1, p_second = se2, r = 0), prevalence = 0.5),
    target_test.method = "mcnemar_chisq", target_test.alpha = alpha, goal = list(type = "sample_size", power = power),
    options.nrep = validation_nrep())
  r <- run_spec(spec)
  # Equation 13.18 is a large-sample formula for the uncorrected
  # chi-square test; with so few pairs the simulated test needs a few more.
  expect_equal(r$n_required$n, n_disease, tolerance = 0.15)
})

# 2. Analytic -----------------------------------------------------------------------

test_that("two measures in different people: the z test's number with the condition is Machin et al.'s Equation 13.17", {
  skip_unless_full_validation()
  # Equation 13.17 is the total with the disease across both groups, twice
  # the usual pooled formula for one group (the book's Equation 3.2).
  eq_13_17 <- function(se1, se2, alpha, power) {
    za <- stats::qnorm(1 - alpha / 2)
    zb <- stats::qnorm(power)
    (za * sqrt((se1 + se2) * (2 - se1 - se2)) + zb * sqrt(2 * (se1 * (1 - se1) + se2 * (1 - se2))))^2 / (se2 - se1)^2
  }
  for (case in list(c(0.27, 0.66), c(0.7, 0.85), c(0.8, 0.9), c(0.5, 0.65))) {
    spec <- screening_validation_spec("two_proportions", list(p1 = case[1], p2 = case[2], prevalence = 0.3))
    r <- run_spec(spec)
    exact_total <- eq_13_17(case[1], case[2], 0.05, 0.8)
    info <- paste(case, collapse = " vs ")
    # Rounded up to whole people in each of two equal groups.
    expect_identical(as.numeric(r$n_required$n), 2 * ceiling(exact_total / 2 - 1e-9), info = info)
    expect_identical(r$screening$n_recruit, sum(ceiling(r$screening$groups_counted / 0.3 - 1e-9)), info = info)
  }
})

# 3. Simulated studies of the whole recruitment -------------------------------------

test_that("one measure: recruiting the total gives about the planned power, a little less because the number with the condition varies", {
  skip_unless_full_validation()
  spec <- screening_validation_spec("one_proportion", list(p = 0.95, p0 = 0.86, prevalence = 0.55),
    target_test.alternative = "greater")
  r <- run_spec(spec)
  n_recruit <- r$screening$n_recruit
  set.seed(20261129)
  nrep <- validation_nrep()
  with <- stats::rbinom(nrep, n_recruit, 0.55)
  positives <- stats::rbinom(nrep, with, 0.95)
  p <- vapply(seq_len(nrep), function(i) stats::binom.test(positives[i], with[i], 0.86, alternative = "greater")$p.value, numeric(1))
  power <- mean(p <= 0.05)
  # The exact test's power at the counted n is at least 0.8; with the
  # number counted random, it is close to that, and not far below.
  expect_gt(power, 0.7)
  expect_lt(power, 0.86)
  # The chance of fewer counted than planned matches the record.
  expect_equal(mean(with < r$n_required$n), r$screening$chance_short, tolerance = 0.03)
})
