# The screening measure card (E79): sensitivity and specificity, or the
# AUC, planned for the width of their confidence intervals (presize, and
# Obuchowski and McClish's formula as Machin et al., 2009, give it). The
# exported scripts are checked in the engine's tests and, for the card's
# example, in test-results.R.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))
skip_without_run <- function() {
  if (is.null(run) && identical(Sys.getenv("POWERKIT_APP_TESTS_NEED_ENGINE"), "true")) {
    fail("powerkit's engine couldn't be loaded, but this run needs it (POWERKIT_APP_TESTS_NEED_ENGINE).")
  }
  skip_if(is.null(run), "powerkit's engine isn't available here")
}

e79_calc <- function(v) {
  fields <- form_fields(form_groups(forms, "E79"))
  expect_length(form_problems(fields, v), 0)
  spec <- build_spec(forms, "E79", fields, v)
  list(calc = run_calculation(spec, run, seed = 1L), fields = fields, values = v)
}

e79_auc_values <- function(...) {
  v <- modifyList(modifyList(form_examples$E79, list(estimate = "auc", auc_input = "auc", auc = "0.8", prevalence = "0.3", auc_method = "hanley_mcneil")), list(...))
  v[c("sensitivity", "specificity", "plan_for", "p_method")] <- NULL
  v
}

test_that("sensitivity and specificity: the total, each group's number and the chance of too few with the condition", {
  skip_without_run()
  out <- e79_calc(form_examples$E79)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$template, "sensitivity_specificity")
  expect_identical(calc$spec$target_test$estimate, "both")
  expect_identical(calc$result$provenance$backend, "presize")
  n <- calc$result$precision$n
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("With %s participants in total (about %s with the condition and %s without)",
    whole(n), whole(ceiling(n * 0.2)), whole(n - ceiling(n * 0.2))), fixed = TRUE)
  expect_match(words[["headline"]], "the sensitivity and the specificity", fixed = TRUE)
  expect_match(words[["detail"]], "chance of fewer than", fixed = TRUE)
  expect_no_match(paste(words, collapse = " "), "\\bpower\\b", ignore.case = TRUE)
  w <- precision_writeup(forms$forms$E79, calc$spec, calc$result, out$fields, out$values)
  expect_match(w[["short"]], "sensitivity 0.85, specificity 0.8, 20% of those recruited with the condition", fixed = TRUE)
  expect_match(w[["full"]], "its interval runs from", fixed = TRUE)
  expect_match(w[["ethics"]], "not from a power analysis", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E79", out$fields, out$values, calc))
  expect_match(html, "Your result", fixed = TRUE)
  expect_no_match(html, "justified|adequate|sufficient power|well-powered", ignore.case = TRUE)
  # No known difference applies to the intervals for proportions.
  expect_no_match(html, "410 rather than 352", fixed = TRUE)
})

test_that("the AUC by Hanley and McNeil shows how Obuchowski and McClish's formula differs", {
  skip_without_run()
  out <- e79_calc(e79_auc_values())
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$template, "auc")
  expect_identical(calc$result$provenance$backend_function, "presize::prec_auc")
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], "Hanley and McNeil confidence interval for the area under the ROC curve", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E79", out$fields, out$values, calc))
  expect_match(html, "410 rather than 352", fixed = TRUE)
})

test_that("the AUC from a cut-off, by Obuchowski and McClish, cites the book and names no package", {
  skip_without_run()
  v <- e79_auc_values(auc_input = "cut_off", auc_sensitivity = "0.45", auc_specificity = "0.9", prevalence = "0.4", auc_method = "obuchowski")
  v$auc <- NULL
  out <- e79_calc(v)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  # Machin et al.'s Example 13.5 gives 410 (164 with the condition) by SSS;
  # the transcribed check is in the engine's validation tests.
  expect_identical(calc$result$precision$n, 410L)
  w <- precision_writeup(forms$forms$E79, calc$spec, calc$result, out$fields, out$values)
  expect_match(w[["short"]], "from a sensitivity of 0.45 and a specificity of 0.9 at one cut-off", fixed = TRUE)
  expect_match(w[["short"]], "Machin, Campbell, Tan and Tan (2009", fixed = TRUE)
  expect_no_match(w[["ethics"]], "R package stats", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E79", out$fields, out$values, calc))
  expect_no_match(html, "410 rather than 352", fixed = TRUE)
})

test_that("the width at a given number, for the AUC", {
  skip_without_run()
  v <- e79_auc_values(goal = "precision_width", n = "200", prevalence = "0.4")
  v$width <- NULL
  calc <- e79_calc(v)$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$goal, list(n = 200L, type = "precision"))
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]],
    "With 200 participants in total (about 80 with the condition and 120 without), the 95% Hanley and McNeil confidence interval for the area under the ROC curve", fixed = TRUE)
})
