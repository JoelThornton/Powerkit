# The variance tests ask for SDs (input-screen review of 28 November 2026,
# I-14); the engine squares them, and the screen, the result and the
# write-up show the variances.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))

test_that("the variance screens ask for SDs, which reach the spec as population > from_sds", {
  for (ep in c("E52", "E53", "E57")) {
    ids <- vapply(form_fields(form_groups(forms, ep)), `[[`, "", "id")
    expect_false(any(c("var", "var0", "var1", "var2") %in% ids), label = ep)
    spec <- build_spec(forms, ep, form_fields(form_groups(forms, ep)), form_examples[[ep]])
    expect_true(is.list(spec$population$from_sds), label = ep)
    expect_null(spec$population$var1, label = ep)
  }
})

test_that("SDs plan the same test as their variances, and the result names the variances", {
  skip_if(is.null(run), "powerkit's engine isn't available here")
  fields <- form_fields(form_groups(forms, "E53"))
  calc <- run_calculation(build_spec(forms, "E53", fields, form_examples$E53), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  # The G*Power 3.1 manual's example, section 15.3: variances 1.5 and 1, 193 per group.
  expect_equal(calc$result$n_required$n, 386)
  expect_match(variance_sds_text(calc$spec), "variance in group 1 of 1.5 and in group 2 of 1, a variance ratio of 1.5", fixed = TRUE)
})

test_that("a variance saved before the screens asked for SDs opens as its square root", {
  old <- legacy_claim_values(list(var1 = "2500", var2 = "1600"))
  expect_identical(old$var_sd1, "50")
  expect_identical(old$var_sd2, "40")
  expect_null(old$var1)
  expect_identical(legacy_claim_values(list(var = "1.44", var0 = "1"))$sd_y, "1.2")
})
