# McNemar's test from each condition's share of yes and their correlation
# (input-screen review of 28 November 2026, I-11): studies report those
# rather than the discordant cells, which the engine works out with pwrss's
# joint.probs.2x2().

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

shares <- function(...) {
  v <- modifyList(form_examples$E26, list(p_given = "marginal", m_p_first = "0.3", m_p_second = "0.5", m_r = "0.4", ...))
  v$p_first_only <- NULL; v$p_second_only <- NULL
  v
}
ids_shown <- function(values) {
  vapply(Filter(function(f) field_applies(f, values), form_fields(form_groups(forms, "E26"))), `[[`, "", "id")
}

test_that("the McNemar screen asks how the proportions are given, with nothing chosen", {
  given <- Filter(function(f) identical(f$id, "p_given"), form_fields(form_groups(forms, "E26")))[[1]]
  expect_null(given[["default"]])
  expect_true(isTRUE(given$required))
  expect_true(all(c("m_p_first", "m_p_second", "m_r") %in% ids_shown(shares())))
  expect_false("p_first_only" %in% ids_shown(shares()))
  expect_false("m_r" %in% ids_shown(form_examples$E26))
  # The smallest detectable effect searches a discordant share.
  expect_identical(given$choices_shown_if$marginal[[1]], list(field = "goal", is_not = "sensitivity"))
})

test_that("the shares give the discordant shares, on the screen, in the result and in the write-up", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E26"))
  values <- shares()
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E26", fields, values)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  both <- 0.4 * sqrt(0.3 * 0.7 * 0.5 * 0.5) + 0.15
  expect_match(mcnemar_marginal_text(calc$spec), format(round(0.3 - both, 3), nsmall = 2), fixed = TRUE)
  text <- paste(writeup_text(forms$forms$E26, calc$spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "who say yes in the first condition only", fixed = TRUE)
  expect_match(text, "joint.probs.2x2()", fixed = TRUE)
})

test_that("an analysis saved before the question opens on the discordant shares", {
  expect_identical(legacy_claim_values(list(p_first_only = "0.1"))$p_given, "discordant")
  expect_null(legacy_claim_values(list(d = "0.5"))$p_given)
})
