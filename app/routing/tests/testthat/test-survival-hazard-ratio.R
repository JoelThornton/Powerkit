# The log-rank screen takes group 1's proportion with the event and the
# hazard ratio, as trials report them (input-screen review of 28 November
# 2026, I-12); the engine works out group 2's proportion (Machin et al.,
# 2009, Equation 8.4) and the result names it.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

hr_values <- function(...) {
  v <- modifyList(form_examples$E43, list(lr_given = "hazard_ratio", p_event1 = "0.75", lr_hazard_ratio = "0.5", ...))
  v$p_event2 <- NULL
  v
}
hr_ids_shown <- function(values) {
  vapply(Filter(function(f) field_applies(f, values), form_fields(form_groups(forms, "E43"))), `[[`, "", "id")
}

test_that("the log-rank screen asks how the difference is given, with nothing chosen", {
  route <- Filter(function(f) identical(f$id, "lr_given"), form_fields(form_groups(forms, "E43")))[[1]]
  expect_null(route[["default"]])
  expect_identical(names(route$choices), c("proportions", "hazard_ratio"))
  expect_true(all(c("p_event1", "lr_hazard_ratio") %in% hr_ids_shown(hr_values())))
  expect_false("p_event2" %in% hr_ids_shown(hr_values()))
  expect_false("lr_hazard_ratio" %in% hr_ids_shown(form_examples$E43))
})

test_that("a hazard ratio plans the log-rank test from the proportion it gives, and the write-up says so", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E43"))
  values <- hr_values()
  expect_length(form_problems(fields, values), 0)
  calc <- run_calculation(build_spec(forms, "E43", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_equal(calc$result$hazard_ratio_conversion$p_event2, 0.5)
  expect_match(hazard_ratio_text(calc$spec), "group 2's proportion with the event by then as 0.50", fixed = TRUE)
})

test_that("a log-rank analysis saved before the question opens on the two proportions", {
  expect_identical(legacy_claim_values(list(p_event1 = "0.4", p_event2 = "0.25"))$lr_given, "proportions")
})
