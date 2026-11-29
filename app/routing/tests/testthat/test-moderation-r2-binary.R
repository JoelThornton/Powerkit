# Moderation with a yes/no X or W (E15) from the interaction's R-squared
# change, as papers report it (input-screen review of 28 November 2026,
# I-09), as on E9.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

r2_values <- function(...) {
  v <- modifyList(form_examples$E15, list(interaction_metric = "r2_change", r2_change = "0.03", r2_main = "0.1", ...))
  v[c("r_X_Y", "r_W_Y", "r_XW_Y", "r_X_W", "rel_X", "rel_W", "rel_Y")] <- NULL
  v
}
ids_shown <- function(values) {
  vapply(Filter(function(f) field_applies(f, values), form_fields(form_groups(forms, "E15"))), `[[`, "", "id")
}

test_that("the yes/no moderation screen asks what you have for the interaction, with nothing chosen", {
  route <- Filter(function(f) identical(f$id, "interaction_metric"), form_fields(form_groups(forms, "E15")))[[1]]
  expect_null(route[["default"]])
  expect_identical(names(route$choices), c("r2_change", "correlation"))
  shown <- ids_shown(r2_values())
  expect_true(all(c("r2_change", "r2_main") %in% shown))
  expect_false(any(c("r_XW_Y", "rel_Y") %in% shown))
  expect_true(all(c("r_XW_Y", "rel_Y") %in% ids_shown(form_examples$E15)))
})

test_that("the R-squared change plans the F test of the product term", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E15"))
  values <- r2_values(goal = "power", n = "200")
  expect_length(form_problems(fields, values), 0)
  calc <- run_calculation(build_spec(forms, "E15", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend, "pwrss")
})

test_that("a yes/no moderation analysis saved before the question opens on the correlations", {
  expect_identical(legacy_claim_values(list(r_XW_Y = "0.1"))$interaction_metric, "correlation")
})
