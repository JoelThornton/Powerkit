# Testing a screening measure's sensitivity or specificity (E80): the
# engine's one-proportion, two-proportion and McNemar tests on the people
# with (or without) the condition, and the number to recruit from the
# prevalence (Machin et al., 2009, Equation 13.16). The exported scripts
# are checked in the engine's tests and, for the card's example, in
# test-results.R.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))
skip_without_run <- function() {
  if (is.null(run) && identical(Sys.getenv("POWERKIT_APP_TESTS_NEED_ENGINE"), "true")) {
    fail("powerkit's engine couldn't be loaded, but this run needs it (POWERKIT_APP_TESTS_NEED_ENGINE).")
  }
  skip_if(is.null(run), "powerkit's engine isn't available here")
}

e80_calc <- function(v) {
  fields <- form_fields(form_groups(forms, "E80"))
  expect_length(form_problems(fields, v), 0)
  spec <- build_spec(forms, "E80", fields, v)
  list(calc = run_calculation(spec, run, seed = 1L), fields = fields, values = v)
}

e80_two <- function(comparison, ...) {
  v <- modifyList(form_examples$E80, list(comparison = comparison, X_label = "Salivary test", X_level1 = "f-HB", X_level2 = "LDH",
    Y_label2 = "Periodontitis", prevalence = "0.25", ...))
  v[c("Y_label", "p", "p0", "o_method")] <- NULL
  v
}

test_that("the aim leads to a question that chooses between estimating and testing a measure's accuracy", {
  aim <- aim_question(tree)$options$screening
  expect_identical(aim$`next`, "acc1")
  targets <- vapply(tree$nodes$acc1$options, function(o) o$`next`, "")
  expect_identical(targets, c("E79", "E80"))
  expect_true("acc1" %in% aim_nodes(tree))
  # The card's input screen never offers attrition: the prevalence sets the
  # number to recruit.
  ids <- vapply(form_fields(form_groups(forms, "E80")), function(f) f$id, "")
  expect_false("attrition" %in% ids)
  expect_true(all(c("comparison", "accuracy", "prevalence") %in% ids))
})

test_that("one measure against a benchmark: the number with the condition, then the number to recruit", {
  skip_without_run()
  v <- modifyList(form_examples$E80, list(alternative = "greater", alternative_reason = "Only a sensitivity above the benchmark would justify the measure."))
  out <- e80_calc(v)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$target_test$accuracy, "sensitivity")
  s <- calc$result$screening
  # Machin et al.'s Example 13.3 values: SSS's exact total is 133.
  expect_equal(calc$result$n_required$n, 73)
  expect_identical(s$n_recruit, 133)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "You need 73 participants with the condition for 80% power", fixed = TRUE)
  expect_match(words[["headline"]], "recruit about 133 people in total, if 55% of those recruited have the condition.", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E80", out$fields, out$values, calc))
  expect_match(html, "Tested: 73 participants with the condition.", fixed = TRUE)
  expect_match(html, "To recruit: 133 people", fixed = TRUE)
  expect_match(html, "fewer than planned turn out to have the condition", fixed = TRUE)
  text <- writeup_text(forms$forms$E80, calc$spec, calc$result, out$fields, out$values)
  expect_match(text[["full"]], "The sensitivity of RDI of 18 or more was tested against a benchmark of 0.86", fixed = TRUE)
  expect_match(text[["full"]], "Machin, Campbell, Tan & Tan, 2009", fixed = TRUE)
  expect_match(text[["ethics"]], "We will recruit about 133 people so that about 73 of them have the condition", fixed = TRUE)
})

test_that("two measures in different people: each measure's group, and the total", {
  skip_without_run()
  calc <- e80_calc(e80_two("two_proportions", p1 = "0.27", p2 = "0.66", t_method = "z_test"))$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$screening$groups_recruit, c(100, 100))
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], "(100 for f-HB and 100 for LDH)", fixed = TRUE)
})

test_that("two measures in the same people: McNemar's test from each measure's value, worded for measures", {
  skip_without_run()
  v <- e80_two("mcnemar", m_p_first = "0.27", m_p_second = "0.66", m_r = "0", m_method = "mcnemar_exact")
  out <- e80_calc(v)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "flagged by the first measure only", fixed = TRUE)
  expect_no_match(words[["detail"]], "each condition's share", fixed = TRUE)
  text <- writeup_text(forms$forms$E80, calc$spec, calc$result, out$fields, out$values)
  expect_match(text[["full"]], "compared in the same participants with the condition, assuming a correlation (phi) of 0", fixed = TRUE)
  # A specificity counts the people without the condition.
  sp <- e80_calc(modifyList(v, list(accuracy = "specificity")))$calc
  expect_identical(sp$result$screening$share, 0.75)
  expect_match(result_sentences(sp$spec, sp$result)[["headline"]], "participants without the condition", fixed = TRUE)
})
