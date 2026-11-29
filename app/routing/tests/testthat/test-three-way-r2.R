# The three-way interaction (E31) from the R-squared the three-way term
# adds, as papers report it (input-screen review of 28 November 2026,
# I-09), as on E9 and E15.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

three_way_r2_values <- function(...) {
  v <- modifyList(form_examples$E31, list(interaction_metric = "r2_change", r2_change = "0.0114", r2_main = "0.1062", ...))
  v[c("r_X_Y", "r_W_Y", "r_Z_Y", "r_XW_Y", "r_XZ_Y", "r_WZ_Y", "r_X_W", "r_X_Z", "r_W_Z", "b_XWZ",
    "rel_X", "rel_W", "rel_Z", "rel_Y")] <- NULL
  v
}
three_way_ids_shown <- function(values) {
  vapply(Filter(function(f) field_applies(f, values), form_fields(form_groups(forms, "E31"))), `[[`, "", "id")
}

test_that("the three-way screen asks what you have for the interaction, with nothing chosen", {
  route <- Filter(function(f) identical(f$id, "interaction_metric"), form_fields(form_groups(forms, "E31")))[[1]]
  expect_null(route[["default"]])
  expect_identical(names(route$choices), c("r2_change", "correlation"))
  shown <- three_way_ids_shown(three_way_r2_values())
  expect_true(all(c("r2_change", "r2_main") %in% shown))
  expect_false(any(c("b_XWZ", "r_XWZ_Y", "rel_X") %in% shown))
  expect_true(all(c("b_XWZ", "rel_X") %in% three_way_ids_shown(form_examples$E31)))
})

test_that("the R-squared change plans the F test of the three-way product, and says how it differs", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E31"))
  values <- three_way_r2_values(goal = "power", n = "853")
  expect_length(form_problems(fields, values), 0)
  calc <- run_calculation(build_spec(forms, "E31", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend, "pwrss")
  expect_setequal(known_difference_keys(forms, "E31", calc$spec), c("17", "7"))
  correlations <- run_calculation(build_spec(forms, "E31", fields, modifyList(form_examples$E31, list(goal = "power", n = "853"))),
    run, seed = forms$default_seed)
  expect_identical(known_difference_keys(forms, "E31", correlations$spec), "17")
})

test_that("a three-way analysis saved before the question opens on the correlations", {
  expect_identical(legacy_claim_values(list(r_XW_Y = "0.1", b_XWZ = "0.1"))$interaction_metric, "correlation")
})
