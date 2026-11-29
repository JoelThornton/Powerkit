mediation_table_spec <- function(template = "process_4", correlations, k = 2) {
  ms <- paste0("M", seq_len(k))
  vars <- c(list(X = list(type = "continuous", label = "Training")),
    stats::setNames(lapply(ms, function(m) list(type = "continuous", label = m)), ms),
    list(Y = list(type = "continuous", label = "Wellbeing")))
  list(spec_version = "0.1", design = "mediation", template = template, variables = vars,
    population = list(metric = "standardised", correlations = correlations),
    target_test = list(effect = "indirect_effect", path = "X->M1->Y", method = "monte_carlo_ci", alpha = 0.05),
    effect_justification = list(type = "pilot_study", source = "A pilot"),
    goal = list(type = "power", n = 200), options = list(nrep = 100, ci_draws = 200, seed = 1L))
}
table <- list("X<->M1" = 0.3, "X<->M2" = 0.2, "X<->Y" = 0.25, "M1<->M2" = 0.35, "M1<->Y" = 0.4, "M2<->Y" = 0.3)
r <- matrix(c(1, .3, .2, .25, .3, 1, .35, .4, .2, .35, 1, .3, .25, .4, .3, 1), 4, dimnames = list(c("X", "M1", "M2", "Y"), c("X", "M1", "M2", "Y")))

test_that("a correlation table gives the standardised regression paths of the model", {
  # By the normal equations: the coefficients of Y on X, M1 and M2 solve
  # R_xx b = r_xy.
  b <- solve(r[1:3, 1:3], r[1:3, 4])
  spec <- validate_spec(mediation_table_spec(correlations = table))
  expect_equal(unlist(spec$population$paths[c("X->Y", "M1->Y", "M2->Y")]), b, ignore_attr = TRUE)
  expect_equal(spec$population$paths[["X->M1"]], 0.3)
  # Parallel mediators: their residual correlation is their partial
  # correlation given X.
  partial <- (0.35 - 0.3 * 0.2) / sqrt((1 - 0.3^2) * (1 - 0.2^2))
  expect_equal(spec$population$residual_correlations[["M1<->M2"]], partial)
  # Serial: M2 on X and M1.
  serial <- validate_spec(mediation_table_spec("process_6", table))
  expect_equal(unlist(serial$population$paths[c("X->M2", "M1->M2")]), solve(r[1:2, 1:2], r[1:2, 3]), ignore_attr = TRUE)
})

test_that("the plan is the one the same paths give, and the result records them", {
  spec <- validate_spec(mediation_table_spec(correlations = table))
  direct <- mediation_table_spec(correlations = NULL)
  direct$population <- list(metric = "standardised", paths = spec$population$paths,
    residual_correlations = spec$population$residual_correlations)
  from_table <- run_spec(spec)
  expect_equal(from_table$power, run_spec(validate_spec(direct))$power)
  expect_equal(from_table$paths_from_correlations$paths, spec$population$paths)
  expect_identical(from_table$paths_from_correlations$package$name, "psych")
})

test_that("a table that can't hold, or is incomplete, is refused in plain words", {
  bad <- list("X<->M" = 0.9, "X<->Y" = 0.9, "M<->Y" = -0.9)
  one <- mediation_table_spec(correlations = bad, k = 1)
  names(one$variables)[2] <- "M"
  one$target_test$path <- "X->M->Y"
  expect_error(validate_spec(one), "can't all hold at once")
  expect_error(validate_spec(mediation_table_spec(correlations = table[-1])), "Missing or out of range: X with M1")
})
