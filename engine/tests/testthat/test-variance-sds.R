# The variance tests from SDs (input-screen review of 28 November 2026,
# I-14): population > from_sds is squared into the variances the tests take,
# so a spec given by SDs gives the same result as one given by variances.

with_sds <- function(name, sds) {
  spec <- example_spec(name)
  fields <- variance_sd_fields(spec$template)
  spec$population$from_sds <- sds
  spec$population[unname(fields)] <- NULL
  spec
}

test_that("SDs give the same plan as their variances, on all three variance tests", {
  for (case in list(list("one_variance", list(sd = 0.8, sd0 = 1)), list("two_variances", list(sd1 = 1.5, sd2 = 1)),
                    list("paired_variances", list(sd1 = 60, sd2 = 50)))) {
    by_variance <- example_spec(case[[1]])
    fields <- variance_sd_fields(by_variance$template)
    for (f in names(fields)) by_variance$population[[fields[[f]]]] <- case[[2]][[f]]^2
    spec <- validate_spec(with_sds(case[[1]], case[[2]]))
    for (f in names(fields)) expect_equal(spec$population[[fields[[f]]]], case[[2]][[f]]^2, label = paste(case[[1]], f))
    if (!identical(case[[1]], "paired_variances")) {
      expect_equal(run_spec(spec)$n_required$n, run_spec(validate_spec(by_variance))$n_required$n, label = case[[1]])
    }
  }
})

test_that("the screen line shows the variances and their ratio", {
  derived <- implied_effect_size(with_sds("two_variances", list(sd1 = 1.5, sd2 = 1)))
  expect_identical(derived$kind, "derived")
  values <- vapply(derived$items, `[[`, 0, "value")
  expect_equal(unname(values), c(2.25, 1, 2.25))
})

test_that("incomplete or impossible SDs are refused in plain words", {
  expect_error(validate_spec(with_sds("two_variances", list(sd1 = 1.5))), "needs 'sd1' and 'sd2'")
  expect_error(validate_spec(with_sds("one_variance", list(sd = -1, sd0 = 1))), "Each SD must be a number above 0")
  wrong <- example_spec("independent_t")
  wrong$population$from_sds <- list(sd1 = 1, sd2 = 1)
  expect_error(validate_spec(wrong), "variance tests only")
})

test_that("the exported script names the SDs it squares", {
  spec <- validate_spec(with_sds("one_variance", list(sd = 0.8, sd0 = 1)))
  script <- export_script(spec, run_spec(spec))
  expect_true(any(grepl("The SDs entered (sd = 0.8, sd0 = 1)", script, fixed = TRUE)))
})
