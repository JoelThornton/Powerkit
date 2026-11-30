# A three-way interaction given by its R-squared change (input-screen
# review of 28 November 2026, I-09): pwrss's F test of the product XWZ in
# a model with X, W, Z and their three two-way products, as the two-way
# route takes it (Known difference 7).

three_way_r2_spec <- function(r2_change, r2_main = NULL, goal = list(type = "power", n = 853L)) {
  spec <- example_spec("regression_three_way")
  spec$population <- c(list(metric = "r2_change", r2_change = r2_change), if (!is.null(r2_main)) list(r2_main = r2_main))
  for (v in c("X", "W", "Z", "Y")) spec$variables[[v]]$reliability <- NULL
  spec$goal <- goal
  spec$options$attrition <- NULL
  spec
}

# InteractionPoweR's own R-squared with and without XWZ for one set of
# correlations (power_interaction_3way_r2(detailed_results = TRUE)).
ip_three_way <- function(n) {
  InteractionPoweR::power_interaction_3way_r2(N = n, b.x1x2x3 = 0.1, r.x1.y = 0.2, r.x2.y = 0.2, r.x3.y = 0.2,
    r.x1x2.y = 0.1, r.x1x3.y = 0.1, r.x2x3.y = 0.1, r.x1.x2 = 0.2, r.x1.x3 = 0.2, r.x2.x3 = 0.2,
    detailed_results = TRUE)
}

test_that("a three-way interaction given by its R-squared change runs on pwrss's power.f.regression(), as a direct call does", {
  result <- run_spec(validate_spec(three_way_r2_spec(0.0114, 0.1062)))
  expect_identical(result$provenance$backend_function, "pwrss::power.f.regression")
  expect_true(all(result$check_run$ok))
  direct <- pwrss::power.f.regression(r.squared.change = 0.0114 / (1 - 0.1062), k.total = 7, k.tested = 1,
    n = 853, alpha = 0.05, verbose = 0)
  expect_equal(result$curve$power, direct$power)
  expect_lt(run_spec(validate_spec(three_way_r2_spec(0.0114)))$curve$power, result$curve$power)
})

test_that("the three-way R-squared change gives the fixed-model power, a little above InteractionPoweR's formula", {
  # Known difference 7 (docs/conventions.md): its size at three sample sizes,
  # from the R-squared values InteractionPoweR itself works out.
  for (n in c(400L, 853L, 1200L)) {
    ip <- ip_three_way(n)
    ours <- run_spec(validate_spec(three_way_r2_spec(ip$totalr2 - ip$nullr2, ip$nullr2,
      goal = list(type = "power", n = n))))$curve$power
    expect_gt(ours, ip$pwr, label = n)
    expect_lt(ours - ip$pwr, 0.02, label = n)
  }
})

test_that("the three-way R-squared change route refuses reliabilities and an impossible R-squared, and finds a sample size", {
  with_rel <- three_way_r2_spec(0.01, 0.1)
  with_rel$variables$Z$reliability <- 0.8
  expect_error(validate_spec(with_rel), "Reliability is used with the correlations")
  expect_error(validate_spec(three_way_r2_spec(0.5, 0.6)), "must be below 1")
  mixed <- three_way_r2_spec(0.01, 0.1)
  mixed$population$b_XWZ <- 0.1
  expect_error(validate_spec(mixed), class = "powerkit_spec_error")
  n <- run_spec(validate_spec(three_way_r2_spec(0.0114, 0.1062, goal = list(type = "sample_size", power = 0.8))))$n_required$n
  expect_equal(pwrss::power.f.regression(r.squared.change = 0.0114 / (1 - 0.1062), k.total = 7, k.tested = 1,
    n = n, alpha = 0.05, verbose = 0)$power, 0.8, tolerance = 0.01)
})

test_that("the exported three-way R-squared change script reproduces the result", {
  skip_unless_scripts_can_run()
  spec <- validate_spec(three_way_r2_spec(0.0114, 0.1062))
  expect_script_reproduces_power(spec, run_for_export(spec))
})

test_that("the smallest detectable three-way R-squared change is found", {
  spec <- validate_spec(three_way_r2_spec(0.0114, 0.1062, goal = list(type = "sensitivity", n = 853L, power = 0.8)))
  result <- run_spec(spec)
  expect_equal(pwrss::power.f.regression(r.squared.change = result$sensitivity$effect / (1 - 0.1062), k.total = 7, k.tested = 1,
    n = 853, alpha = 0.05, verbose = 0)$power, 0.8, tolerance = 0.005)
})
