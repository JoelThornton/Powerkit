# Simple, parallel and serial mediation from a correlation table of X, the
# mediators and Y (input-screen review of 28 November 2026, I-10): papers
# report the correlations, and the engine works out the standardised
# paths with psych's lmCor().

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

table_values <- function(ep, ...) {
  v <- modifyList(form_examples[[ep]], list(paths_given = "correlations", ...))
  fields <- form_fields(form_groups(forms, ep))
  v[grepl("^(p_|rc_)", names(v))] <- NULL
  for (f in Filter(function(f) startsWith(f$id, "cr_"), fields)) v[[f$id]] <- "0.3"
  v
}
ids_shown <- function(ep, values) {
  vapply(Filter(function(f) field_applies(f, values), form_fields(form_groups(forms, ep))), `[[`, "", "id")
}

test_that("simple, parallel and serial mediation ask how the effects are given, with nothing chosen", {
  for (ep in c("E10", "E11", "E12")) {
    route <- Filter(function(f) identical(f$id, "paths_given"), form_fields(form_groups(forms, ep)))
    expect_length(route, 1)
    expect_null(route[[1]][["default"]])
    expect_identical(route[[1]]$choices_shown_if$correlations[[1]], list(field = "goal", is_not = "sensitivity"))
    shown <- ids_shown(ep, table_values(ep))
    expect_true(all(c("cr_X_Y") %in% shown), label = ep)
    expect_false(any(grepl("^(p_|rc_)", shown)), label = ep)
    expect_false(any(startsWith(ids_shown(ep, form_examples[[ep]]), "cr_")), label = ep)
  }
  # Every pair of the model's variables: X, two mediators and Y.
  expect_length(grep("^cr_", ids_shown("E11", table_values("E11")), value = TRUE), 6)
  # Moderated mediation has interaction paths no correlation table gives.
  expect_false("paths_given" %in% vapply(form_fields(form_groups(forms, "E13")), `[[`, "", "id"))
})

test_that("the table gives paths, shown in the result and the write-up", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E10"))
  values <- table_values("E10")
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E10", fields, values)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  # r = 0.3 everywhere: X -> M is 0.3, M -> Y and X -> Y are 0.3 / 1.3.
  expect_equal(calc$result$paths_from_correlations$paths[["M->Y"]], 0.3 / 1.3)
  text <- paste(writeup_text(forms$forms$E10, spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "giving standardised paths X -> M = 0.30", fixed = TRUE)
  expect_match(text, "lmCor()", fixed = TRUE)
})

test_that("a mediation analysis saved before the question opens on the paths", {
  expect_identical(legacy_claim_values(list(p_X_M = "0.3"))$paths_given, "paths")
})
