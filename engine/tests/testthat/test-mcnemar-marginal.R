mcnemar_marginal_spec <- function(marginal, goal = list(type = "power", n = 100)) {
  list(spec_version = "0.1", design = "basic_test", template = "mcnemar",
    variables = list(X = list(type = "within_factor", label = "Session", levels = list("Before", "After")),
      Y = list(type = "binary", label = "Passed", levels = list("No", "Yes"))),
    population = list(metric = "proportion", marginal = marginal),
    target_test = list(effect = "paired_proportion_difference", method = "mcnemar_exact", alpha = 0.05),
    effect_justification = list(type = "pilot_study", source = "A pilot"),
    goal = goal)
}

test_that("each condition's share of yes and their correlation give the discordant shares", {
  # The cells by their definition: both = r sqrt(p1 (1 - p1) p2 (1 - p2)) + p1 p2.
  p1 <- 0.3; p2 <- 0.5; r <- 0.4
  both <- r * sqrt(p1 * (1 - p1) * p2 * (1 - p2)) + p1 * p2
  spec <- validate_spec(mcnemar_marginal_spec(list(p_first = p1, p_second = p2, r = r)))
  expect_equal(spec$population$p_first_only, p1 - both)
  expect_equal(spec$population$p_second_only, p2 - both)
  # The same plan as giving those discordant shares directly.
  direct <- mcnemar_marginal_spec(NULL)
  direct$population <- list(metric = "proportion", p_first_only = p1 - both, p_second_only = p2 - both)
  expect_equal(run_spec(spec)$power, run_spec(validate_spec(direct))$power)
})

test_that("a correlation the two shares can't have is refused in plain words", {
  expect_error(validate_spec(mcnemar_marginal_spec(list(p_first = 0.1, p_second = 0.9, r = 0.8))),
    "can't have a correlation of 0.8")
})

test_that("the screen's line shows the discordant shares", {
  implied <- implied_effect_size(mcnemar_marginal_spec(list(p_first = 0.3, p_second = 0.5, r = 0)))
  expect_identical(implied$kind, "derived")
  expect_equal(implied$items[[1]]$value, 0.3 - 0.15)
  expect_equal(implied$items[[2]]$value, 0.5 - 0.15)
})
