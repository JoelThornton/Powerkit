# corrected_power(): the power of a group of corrected tests under the
# correction's own procedure, with PUMP (2 December 2026).

corrected_spec <- function(goal = list(type = "power", n = 200), d = 0.5) {
  spec <- read_spec(system.file("specs", "independent_t.json", package = "powerkit"))
  spec$population$d <- d
  spec$goal <- goal
  spec
}

test_that("a stepwise correction gives more power than Bonferroni's when several effects are real", {
  skip_if_not_installed("PUMP")
  holm <- corrected_power(corrected_spec(), tests = 6, real = 6, rho = 0.3, method = "holm", tnum = 4000)
  expect_identical(holm$definition, "D1indiv")
  expect_gt(holm$corrected$power, holm$bonferroni$power + 0.05)
  fdr <- corrected_power(corrected_spec(), tests = 6, real = 6, rho = 0.3, method = "fdr", tnum = 4000)
  expect_gt(fdr$corrected$power, holm$corrected$power)
  # Hochberg's is calculated as Holm's and reported as a lower bound.
  hochberg <- corrected_power(corrected_spec(), tests = 6, real = 6, rho = 0.3, method = "hochberg", tnum = 4000)
  expect_true(hochberg$lower_bound)
  expect_equal(hochberg$corrected$power, holm$corrected$power)
  expect_false(holm$lower_bound)
})

test_that("with one real effect Holm's method has Bonferroni's power", {
  skip_if_not_installed("PUMP")
  one <- corrected_power(corrected_spec(), tests = 6, real = 1, rho = 0.3, method = "holm", tnum = 4000)
  expect_equal(one$corrected$power, one$bonferroni$power, tolerance = 0.02)
})

test_that("the corrected powers agree with an independent simulation using p.adjust()", {
  skip_if_not_installed("PUMP")
  # Six test statistics correlated 0.3 (a shared normal term plus each
  # one's own) with the noncentrality of d = 0.5 in two groups of 100,
  # their p-values adjusted by R's p.adjust(). Simulation check (written
  # with the code), not a published value.
  set.seed(20261202)
  k <- 6
  shared <- stats::rnorm(20000)
  z <- 0.5 * sqrt(200 / 4) + sqrt(0.3) * shared + sqrt(0.7) * matrix(stats::rnorm(20000 * k), ncol = k)
  p <- 2 * stats::pt(-abs(z), 198)
  independent <- function(method) mean(t(apply(p, 1, stats::p.adjust, method = method))[, 1] <= 0.05)
  r_names <- c(holm = "holm", fdr = "BH", bonferroni = "bonferroni")
  for (method in names(r_names)) {
    out <- corrected_power(corrected_spec(), tests = 6, real = 6, rho = 0.3, method = method, tnum = 10000)
    expect_equal(out$corrected$power, independent(r_names[[method]]), tolerance = 0.015)
  }
})

test_that("the claim 'any' reports the chance that at least one test is significant", {
  skip_if_not_installed("PUMP")
  any <- corrected_power(corrected_spec(list(type = "power", n = 60)), tests = 4, real = 4, rho = 0.3,
    method = "holm", claim = "any", tnum = 4000)
  each <- corrected_power(corrected_spec(list(type = "power", n = 60)), tests = 4, real = 4, rho = 0.3,
    method = "holm", tnum = 4000)
  expect_identical(any$definition, "min1")
  expect_gt(any$corrected$power, each$corrected$power)
})

test_that("a sample size reaches the target, and Holm's needs fewer people than Bonferroni's", {
  skip_if_not_installed("PUMP")
  out <- corrected_power(corrected_spec(list(type = "sample_size", power = 0.8)), tests = 6, real = 6,
    rho = 0.3, method = "holm", tnum = 4000)
  expect_gte(out$corrected$power, 0.8)
  expect_gte(out$bonferroni$power, 0.8)
  expect_lt(out$corrected$n, out$bonferroni$n)
  expect_identical(out$corrected$n %% 2, 0)
  # Bonferroni's size is the card's size at alpha / 6 (pwr's noncentral t
  # gives 99 per group), within PUMP's search.
  expect_equal(out$bonferroni$n, 198, tolerance = 0.03)
  expect_identical(out$provenance$backend, "PUMP")
})

test_that("designs and inputs corrected_power() can't take are refused in plain words", {
  skip_if_not_installed("PUMP")
  rank <- corrected_spec()
  rank$target_test$method <- "mann_whitney"
  expect_error(corrected_power(rank, tests = 3, rho = 0.3), class = "powerkit_error")
  expect_error(corrected_power(corrected_spec(), tests = 1, rho = 0.3), "from 2 to 50")
  expect_error(corrected_power(corrected_spec(), tests = 3, real = 4, rho = 0.3), "from 1 to 3")
  expect_error(corrected_power(corrected_spec(), tests = 3, rho = -0.2), "from 0 to 0.99")
  expect_error(corrected_power(corrected_spec(), tests = 3, rho = 0.3, method = "sidak"), "Holm's")
  paired <- read_spec(system.file("specs", "paired_t.json", package = "powerkit"))
  expect_match(corrected_power_problem(validate_spec(paired)), "one randomised comparison")
})
