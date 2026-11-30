# Testing a screening or diagnostic measure's sensitivity or specificity
# (target_test > accuracy, on the basic_test templates one_proportion,
# two_proportions and mcnemar; R/screening.R). The tests are the
# templates' own; the number to recruit divides each group's number by its
# share of recruits (Machin, Campbell, Tan & Tan, 2009, Equation 13.16).
# The book's worked examples are in test-validation-screening-tests.R.

screening_spec <- function(name, population, accuracy = "sensitivity", ...) {
  spec <- example_spec(name)
  spec$population <- c(list(metric = "proportion"), population)
  spec$target_test$accuracy <- accuracy
  changes <- list(...)
  for (path in names(changes)) spec[[strsplit(path, ".", fixed = TRUE)[[1]]]] <- changes[[path]]
  spec
}

test_that("one measure against a benchmark: the test's n is the number with the condition, divided by the prevalence", {
  spec <- screening_spec("one_proportion", list(p = 0.95, p0 = 0.86, prevalence = 0.55), target_test.alternative = "greater")
  r <- run_quietly(spec)
  plain <- spec
  plain$target_test$accuracy <- NULL
  plain$population$prevalence <- NULL
  same <- run_quietly(plain)
  # The test is unchanged: the same n, from the same backend.
  expect_identical(r$n_required$n, same$n_required$n)
  expect_identical(r$provenance$backend, same$provenance$backend)
  expect_false(is.list(same$screening))
  s <- r$screening
  expect_identical(s$accuracy, "sensitivity")
  expect_identical(s$n_counted, r$n_required$n)
  expect_identical(s$n_recruit, ceiling(r$n_required$n / 0.55 - 1e-9))
  expect_equal(s$chance_short, stats::pbinom(r$n_required$n - 1, s$n_recruit, 0.55))
  # A specificity is counted among the people without the condition.
  sp <- run_quietly(screening_spec("one_proportion", list(p = 0.95, p0 = 0.86, prevalence = 0.55), accuracy = "specificity",
    target_test.alternative = "greater"))
  expect_equal(sp$screening$share, 0.45)
  expect_identical(sp$screening$n_recruit, ceiling(sp$n_required$n / 0.45 - 1e-9))
})

test_that("two measures in different people: each group's number is divided by the prevalence", {
  spec <- screening_spec("two_proportions", list(p1 = 0.27, p2 = 0.66, prevalence = 0.25))
  r <- run_quietly(spec)
  s <- r$screening
  expect_identical(s$groups_counted, rep(r$n_required$n / 2, 2))
  expect_identical(s$groups_recruit, ceiling(s$groups_counted / 0.25 - 1e-9))
  expect_identical(s$n_recruit, sum(s$groups_recruit))
  # Unequal groups.
  uneven <- run_quietly(screening_spec("two_proportions", list(p1 = 0.27, p2 = 0.66, prevalence = 0.25), options.allocation_ratio = 2))
  expect_identical(uneven$screening$groups_recruit, ceiling(uneven$screening$groups_counted / 0.25 - 1e-9))
  expect_gt(uneven$screening$groups_counted[2], uneven$screening$groups_counted[1])
})

test_that("two measures in the same people: McNemar's test of the pairs, from each measure's sensitivity", {
  spec <- screening_spec("mcnemar", list(p_first_only = 0, p_second_only = 0,
    marginal = list(p_first = 0.27, p_second = 0.66, r = 0), prevalence = 0.25))
  r <- run_quietly(spec)
  expect_identical(r$screening$n_recruit, ceiling(r$n_required$n / 0.25 - 1e-9))
  # At the power goal, the given n is the number with the condition.
  at <- run_quietly(screening_spec("mcnemar", list(p_first_only = 0, p_second_only = 0,
    marginal = list(p_first = 0.27, p_second = 0.66, r = 0), prevalence = 0.25), goal = list(type = "power", n = 40L)))
  expect_identical(at$screening$n_counted, 40L)
  expect_identical(at$screening$n_recruit, 160)
})

test_that("screening plans are refused in plain words where they can't work", {
  no_prev <- screening_spec("one_proportion", list(p = 0.9, p0 = 0.8))
  expect_error(validate_spec(no_prev), "needs the share of recruits", class = "powerkit_error")
  stray <- example_spec("one_proportion")
  stray$population$prevalence <- 0.3
  expect_error(validate_spec(stray), "add 'target_test > accuracy'", class = "powerkit_error")
  other <- example_spec("independent_t")
  other$target_test$accuracy <- "sensitivity"
  expect_error(validate_spec(other), "is for testing a screening measure", class = "powerkit_error")
  attrition <- screening_spec("one_proportion", list(p = 0.9, p0 = 0.8, prevalence = 0.3), options.attrition = 0.1)
  expect_error(validate_spec(attrition), "Attrition isn't combined", class = "powerkit_error")
  precision <- example_spec("precision_proportion")
  precision$target_test$accuracy <- "sensitivity"
  expect_error(validate_spec(precision), "is for testing a screening measure", class = "powerkit_error")
})

test_that("the exported scripts reproduce the number to recruit", {
  skip_unless_scripts_can_run()
  cases <- list(
    screening_spec("one_proportion", list(p = 0.95, p0 = 0.86, prevalence = 0.55), target_test.alternative = "greater"),
    screening_spec("two_proportions", list(p1 = 0.27, p2 = 0.66, prevalence = 0.25), accuracy = "specificity"),
    screening_spec("mcnemar", list(p_first_only = 0.1, p_second_only = 0.3, prevalence = 0.4))
  )
  for (spec in cases) {
    result <- run_quietly(spec)
    run <- run_exported_script(spec, result)
    expect_match(paste(run$script, collapse = "\n"), "Equation 13.16", fixed = TRUE)
    expect_equal(run$reproduced, run$powerkit, tolerance = 1e-10)
  }
})
