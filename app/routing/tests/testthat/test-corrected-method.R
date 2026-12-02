# A stepwise correction's own sample size under a card's result
# (R/corrected-method.R, 2 December 2026).

cm_spec <- function(template = "independent_t", method = "welch_t", goal = list(type = "sample_size", power = 0.8)) {
  list(design = if (template == "independent_t") "basic_test" else "cluster_trial", template = template,
    population = list(metric = "standardised", d = 0.5),
    target_test = list(method = method, alpha = 0.05 / 6), goal = goal)
}
cm_values <- function(claim = "related", method = "holm", n_tests = "6") {
  list(claim = claim, claim_method = method, n_tests = n_tests, alpha = "0.05")
}

test_that("the correction's own sample size is offered only where PUMP can simulate it", {
  expect_true(corrected_method_offered(cm_spec(), cm_values()))
  expect_true(corrected_method_offered(cm_spec(), cm_values(claim = "any", method = "fdr")))
  expect_true(corrected_method_offered(cm_spec("cluster_randomised", NULL), cm_values(method = "hochberg")))
  # Bonferroni's and Sidak's methods are exact at the card's level.
  expect_false(corrected_method_offered(cm_spec(), cm_values(method = "bonferroni")))
  expect_false(corrected_method_offered(cm_spec(), cm_values(method = "sidak")))
  expect_false(corrected_method_offered(cm_spec(), modifyList(cm_values(), list(claim_method = NULL))))
  expect_false(corrected_method_offered(cm_spec(), cm_values(claim = "all")))
  expect_false(corrected_method_offered(cm_spec(), cm_values(claim = "one")))
  expect_false(corrected_method_offered(cm_spec(method = "mann_whitney"), cm_values()))
  expect_false(corrected_method_offered(modifyList(cm_spec(), list(template = "paired_t")), cm_values()))
  expect_null(corrected_method_ui(cm_spec(), cm_values(claim = "one")))
  ui <- as.character(corrected_method_ui(cm_spec(), cm_values()))
  expect_match(ui, "Holm's method: its own sample size", fixed = TRUE)
  expect_match(ui, "How many of the 6 tests", fixed = TRUE)
  # No number is filled in for the researcher (no new ritual).
  expect_no_match(ui, 'id="cm_real" type="number" value="[0-9]')
})

test_that("the screen's answers are checked plainly, and 'not sure' tries three correlations", {
  expect_match(corrected_method_inputs(cm_values(), NA, "unsure"), "whole number from 1 to 6")
  expect_match(corrected_method_inputs(cm_values(), 7, "0.3"), "from 1 to 6")
  inputs <- corrected_method_inputs(cm_values(), 4, "unsure")
  expect_equal(inputs$rhos, c(0, 0.3, 0.6))
  expect_true(inputs$unsure)
  expect_equal(corrected_method_inputs(cm_values(), "6", "0.3")$rhos, 0.3)
  # The engine is given the level for the whole group, before correction.
  expect_equal(corrected_method_spec(cm_spec(), cm_values())$target_test$alpha, 0.05)
  expect_equal(corrected_method_spec(cm_spec(), modifyList(cm_values(), list(alpha = "")))$target_test$alpha, 0.05)
})

fake_result <- function(n, power, rho, goal = list(type = "sample_size", power = 0.8), lower_bound = FALSE) {
  list(method = "holm", claim = "related", tests = 6, real = 6, rho = rho, alpha = 0.05, goal = goal,
    corrected = list(n = n, power = power), bonferroni = list(n = 198, power = 0.8), lower_bound = lower_bound,
    design = "d1.1_m1c", provenance = list(packages = list(PUMP = "1.0.5"), tnum = 10000, seed = 1))
}

test_that("under 'not sure' the least favourable correlation is planned for, with the range", {
  fn <- function(spec, tests, real, rho, method, claim) {
    expect_equal(spec$target_test$alpha, 0.05)
    fake_result(c(`0` = 160, `0.3` = 164, `0.6` = 170)[[format(rho)]], 0.8, rho)
  }
  out <- corrected_method_run(fn, cm_spec(), cm_values(), corrected_method_inputs(cm_values(), 6, "unsure"))
  expect_equal(out$corrected$n, 170)
  expect_equal(out$rho, 0.6)
  words <- corrected_method_sentences(out, cm_values())
  expect_match(words[["headline"]], "about 170 people give each test with a real effect 80% power", fixed = TRUE)
  expect_match(words[["headline"]], "Bonferroni's method needs 198", fixed = TRUE)
  expect_match(words[["detail"]], "160 to 170 people", fixed = TRUE)
  expect_match(words[["detail"]], "safe number above stays the card's result", fixed = TRUE)
  expect_match(words[["writeup"]], "Holm's step-down method", fixed = TRUE)
  expect_match(words[["writeup"]], "Hunter, Miratrix and Porter, 2024", fixed = TRUE)
})

test_that("a power goal reports the power at n, and Hochberg's is said to be a bound", {
  out <- c(fake_result(NA, 0.9, 0.3, goal = list(type = "power", n = 200), lower_bound = TRUE), list(unsure = FALSE))
  words <- corrected_method_sentences(out, cm_values(method = "hochberg"))
  expect_match(words[["headline"]], "200 people give each test with a real effect 90% power", fixed = TRUE)
  expect_match(words[["detail"]], "Hochberg, 1988", fixed = TRUE)
})
