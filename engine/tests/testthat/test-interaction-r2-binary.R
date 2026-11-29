# Moderation with a yes/no X or W given by the interaction's R-squared
# change (input-screen review of 28 November 2026, I-09): pwrss's F test of
# the product term, as for two scores.

binary_r2_spec <- function(x_type = "binary") {
  list(spec_version = "0.1", design = "regression_interaction", template = "two_way",
    variables = list(
      X = if (identical(x_type, "binary")) list(type = "binary", label = "Training", levels = list("Waitlist", "Training")) else
        list(type = "continuous", label = "Training"),
      W = list(type = "continuous", label = "Anxiety"), Y = list(type = "continuous", label = "Sleep")),
    population = list(metric = "r2_change", r2_change = 0.03, r2_main = 0.1),
    target_test = list(effect = "interaction", method = "ols_t", alpha = 0.05),
    effect_justification = list(type = "pilot_study", source = "A pilot"),
    goal = list(type = "power", n = 200))
}

test_that("a yes/no X with the R-squared change plans the F test of the product term", {
  result <- run_spec(validate_spec(binary_r2_spec()))
  # Cohen's f-squared = R2_change / (1 - R2_full), one tested of three
  # predictors: pwrss's own power for those numbers.
  direct <- pwrss::power.f.regression(r.squared.change = 0.03 / (1 - 0.1), k.total = 3, k.tested = 1, n = 200,
    alpha = 0.05, verbose = 0)$power
  expect_equal(result$curve$power, direct)
  # The same as two scores: the fixed-model test depends on the R-squared
  # values only.
  expect_equal(result$curve$power, run_spec(validate_spec(binary_r2_spec("continuous")))$curve$power)
})

test_that("reliability still needs the correlations", {
  spec <- binary_r2_spec()
  spec$variables$Y$reliability <- 0.8
  expect_error(validate_spec(spec), "Reliability is used with the correlations")
})
