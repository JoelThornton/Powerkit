# Whole-study simulation (experimental): checks, translation to
# power4mome, and the joint power's bookkeeping. Accuracy against each
# analysis's own engine is checked, with many replications, in
# test-validation-whole-study-crosscheck.R.

whole_study_example <- function() {
  path <- system.file("whole-study", "example.json", package = "powerkit", mustWork = TRUE)
  jsonlite::fromJSON(path, simplifyVector = FALSE)
}

# A study with two regression analyses only: fast to simulate.
regression_study <- function(claim = "all", nrep = 100, seed = 11) {
  list(
    spec_version = "0.1", kind = "whole_study",
    variables = list(
      X = list(type = "continuous", label = "Workload"),
      W = list(type = "continuous", label = "Social support"),
      Y = list(type = "continuous", label = "Exhaustion")
    ),
    population = list(
      paths = list("X->Y" = 0.2, "W->Y" = -0.1, "XW->Y" = -0.15),
      correlations = list("X<->W" = -0.2)
    ),
    analyses = list(
      list(id = "compare", label = "Workload and exhaustion", test = "x_y", role = "main"),
      list(id = "moderation", label = "Depends on support", test = "interaction", role = "main")
    ),
    claim = claim, alpha = 0.05,
    effect_justification = list(type = "none"),
    goal = list(type = "power", n = 150),
    options = list(nrep = nrep, seed = seed)
  )
}

lines_of <- function(x) strsplit(x, "\n", fixed = TRUE)[[1]]

test_that("the example study is valid", {
  expect_s3_class(validate_whole_study(whole_study_example()), "powerkit_whole_study")
})

test_that("problems with a whole-study spec are reported in plain words", {
  spec <- whole_study_example()
  spec$population$paths[["X->M"]] <- NULL
  expect_error(validate_whole_study(spec), "Missing: X->M", class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$population$paths[["M->W"]] <- 0.1
  expect_error(validate_whole_study(spec), "aren't part of the model", class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$population$correlations <- NULL
  expect_error(validate_whole_study(spec), "Give the correlation X<->W", class = "powerkit_spec_error")

  spec <- whole_study_example()
  for (i in seq_along(spec$analyses)) spec$analyses[[i]]$role <- "extra"
  expect_error(validate_whole_study(spec), "at least one analysis as a main", class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$analyses[[3]] <- NULL
  expect_error(validate_whole_study(spec), "no analysis uses a moderator", class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$analyses[[2]]$path <- "X->M1->Y"
  expect_error(validate_whole_study(spec), "names a mediator that isn't", class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$analyses[[2]]$moderated_link <- "x_m"
  expect_error(validate_whole_study(spec), class = "powerkit_spec_error")

  spec <- whole_study_example()
  spec$population$paths[["X->M"]] <- 0.99
  spec$population$paths[["X->Y"]] <- 0.9
  spec$population$paths[["M->Y"]] <- 0.9
  expect_error(validate_whole_study(spec), "impossible together", class = "powerkit_spec_error")
})

test_that("a chain through both mediators needs serial mediators", {
  spec <- whole_study_example()
  spec$variables$M <- NULL
  spec$variables$M1 <- list(type = "continuous", label = "A")
  spec$variables$M2 <- list(type = "continuous", label = "B")
  spec$mediators <- "parallel"
  spec$population$paths <- list("X->M1" = 0.3, "X->M2" = 0.2, "M1->Y" = 0.2, "M2->Y" = 0.2,
    "X->Y" = 0.1, "W->Y" = 0, "XW->Y" = 0.1)
  spec$population$correlations[["M1<->M2"]] <- 0.2
  spec$analyses[[2]]$path <- "X->M1->M2->Y"
  expect_error(validate_whole_study(spec), "only a chain", class = "powerkit_spec_error")
  spec$analyses[[2]]$path <- "X->M1->Y"
  expect_s3_class(validate_whole_study(spec), "powerkit_whole_study")
})

test_that("the population model is the union of the analyses' models", {
  inputs <- whole_study_inputs(validate_whole_study(whole_study_example()))
  expect_equal(lines_of(inputs$model), c("M ~ X", "Y ~ X + M + W + X:W"))
  expect_setequal(lines_of(inputs$pop_es), c(
    "M ~ X: 0.3", "Y ~ X: 0.1", "Y ~ M: 0.3", "Y ~ W: -0.1", "Y ~ X:W: -0.15", "X ~~ W: -0.2"
  ))
  # Each analysis is fitted with its own model.
  expect_equal(
    vapply(inputs$analyses, function(a) a$fit_model, character(1)),
    c("Y ~ X", "M ~ X\nY ~ M + X", "Y ~ X + W + X:W")
  )
  expect_equal(names(inputs$fits), c("fit", "fit2", "fit3"))
  expect_equal(inputs$mains, c("compare", "mediation"))
})

test_that("moderated mediation adds its product term where W moderates", {
  spec <- whole_study_example()
  spec$analyses[[3]] <- list(id = "modmed", label = "Moderated mediation", test = "index_of_mome",
    moderated_link = "m_y", role = "extra")
  spec$analyses[[1]]$role <- "extra"
  spec$population$paths <- list("X->M" = 0.3, "M->Y" = 0.3, "X->Y" = 0.1, "W->Y" = -0.1, "MW->Y" = 0.1)
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_equal(lines_of(inputs$model), c("M ~ X", "Y ~ X + M + W + M:W"))
  expect_equal(inputs$analyses[[3]]$fit_model, "M ~ X\nY ~ M + X + W + M:W")
  expect_equal(inputs$analyses[[3]]$test_fun, "test_index_of_mome")
})

test_that("under 'any' the main tests are at alpha divided by the number of mains", {
  spec <- whole_study_example()
  spec$claim <- "any"
  inputs <- whole_study_inputs(validate_whole_study(spec))
  levels <- vapply(inputs$analyses, function(a) a$test_args$level, numeric(1))
  expect_equal(levels, c(1 - 0.025, 1 - 0.025, 1 - 0.05))
  spec$claim <- "all"
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_equal(vapply(inputs$analyses, function(a) a$test_args$level, numeric(1)), rep(0.95, 3))
})

test_that("the check run catches a path put in the wrong place", {
  spec <- validate_whole_study(regression_study())
  inputs <- whole_study_inputs(spec)
  big <- whole_study_big_sample(inputs, seed = 3)
  expect_true(all(whole_study_check_run(spec, inputs, big)$ok))
  wrong <- inputs
  wrong$pop_es <- sub("Y ~ X: 0.2", "Y ~ X: 0.1", inputs$pop_es, fixed = TRUE)
  check <- whole_study_check_run(spec, inputs, whole_study_big_sample(wrong, seed = 3))
  expect_false(all(check$ok))
  expect_true("X->Y" %in% check$parameter[!check$ok])
})

test_that("joint power is counted in the same replications as each analysis", {
  skip_on_cran()
  spec <- validate_whole_study(regression_study(nrep = 100))
  inputs <- whole_study_inputs(spec)
  counts <- whole_study_batch(inputs, 150, 100, 5)
  names(counts) <- rownames(whole_study_batch_template(inputs))
  # Both main tests are at the same alpha here, so in every replication
  # (both significant) + (at least one significant) counts each test's
  # significant results once: exactly, not only on average.
  expect_equal(counts[["joint_all:valid"]], 100)
  expect_equal(
    counts[["joint_all:sig"]] + counts[["joint_any:sig"]],
    counts[["compare:sig"]] + counts[["moderation:sig"]]
  )
  expect_lte(counts[["joint_all:sig"]], min(counts[["compare:sig"]], counts[["moderation:sig"]]))
  expect_gte(counts[["joint_any:sig"]], max(counts[["compare:sig"]], counts[["moderation:sig"]]))
})

test_that("a whole-study run reports each analysis, the joint power and its provenance", {
  skip_on_cran()
  result <- run_whole_study(regression_study(nrep = 100, seed = 11))
  expect_s3_class(result, "powerkit_whole_study_result")
  expect_equal(result$analyses$id, c("compare", "moderation"))
  expect_true(all(result$analyses$nrep == 100))
  expect_true(all(result$analyses$attempted == 100))
  expect_equal(result$analyses$attempted, result$analyses$valid + result$analyses$failed)
  expect_equal(result$analyses$successful_study_probability, result$analyses$successful / 100)
  expect_equal(result$joint$attempted, result$joint$valid + result$joint$failed)
  expect_equal(result$joint$rule, "all")
  expect_lte(result$joint$power, min(result$analyses$power))
  expect_true(all(result$check_run$ok))
  expect_equal(result$provenance$backend, "power4mome")
  expect_equal(result$provenance$seed, 11)
  expect_true(all(c("powerkit", "power4mome") %in% names(result$provenance$packages)))
  expect_match(result$provenance$spec_hash, "^[0-9a-f]{64}$")
  # What the population implies for each analysis's own screen: the
  # correlation of X and Y is the direct path plus W's path times r(X, W).
  expect_equal(result$implied$compare$values[["r"]], 0.2 + (-0.1) * (-0.2), tolerance = 0.02)
  expect_equal(result$implied$moderation$values[["r_X_W"]], -0.2, tolerance = 0.02)

  again <- run_whole_study(regression_study(nrep = 100, seed = 11))
  expect_identical(again$analyses, result$analyses)

  any <- run_whole_study(regression_study(claim = "any", nrep = 100, seed = 11))
  expect_equal(any$joint$rule, "any")
  expect_equal(any$analyses$alpha, c(0.025, 0.025))
  expect_gte(any$joint$power, max(any$analyses$power))
})

test_that("separate claims corrected as a group test each main analysis at alpha / k", {
  # The claim "related" (2 December 2026): Bonferroni's level, as under
  # "any", with the search aiming at each main analysis, as under "each".
  related <- run_whole_study(regression_study(claim = "related", nrep = 100, seed = 11))
  expect_identical(related$claim, "related")
  expect_equal(related$analyses$alpha, c(0.025, 0.025))
  spec <- regression_study(claim = "related")
  expect_s3_class(validate_whole_study(spec), "powerkit_whole_study")
  expect_identical(whole_study_criterion(spec, whole_study_inputs(spec))$rule, "each")
})

test_that("a stepwise correction is applied to the main analyses' p-values", {
  # Holm's, Hochberg's and the false discovery rate are applied by
  # p.adjust() in each simulated study (2 December 2026), so in the same
  # simulated studies every main analysis Bonferroni's level finds, Holm's
  # finds too.
  bonferroni <- run_whole_study(regression_study(claim = "related", nrep = 100, seed = 11))
  spec <- regression_study(claim = "related", nrep = 100, seed = 11)
  spec$claim_method <- "holm"
  holm <- run_whole_study(spec)
  expect_identical(holm$correction$method, "holm")
  expect_identical(holm$correction$adjust, "holm")
  expect_equal(holm$analyses$alpha, c(0.05, 0.05))
  expect_true(all(holm$analyses$power >= bonferroni$analyses$power))
  expect_gt(sum(holm$analyses$power), sum(bonferroni$analyses$power))
  expect_identical(bonferroni$correction$method, "bonferroni")
  expect_null(bonferroni$correction$adjust)
  expect_s3_class(validate_whole_study(spec), "powerkit_whole_study")
})

test_that("the correction's decisions are p.adjust()'s, with a missing analysis counted in the group", {
  p <- rbind(c(0.01, 0.04), c(0.03, 0.2), c(NA, 0.03), c(0.001, 0.002))
  expect_identical(whole_study_adjusted(p, "holm", 0.05),
    rbind(c(TRUE, TRUE), c(FALSE, FALSE), c(NA, FALSE), c(TRUE, TRUE)))
  expect_identical(whole_study_adjusted(p, "BH", 0.05)[1:2, ], rbind(c(TRUE, TRUE), c(FALSE, FALSE)))
  # Hochberg's step-up finds both in the first row only if the larger is
  # below alpha: 0.04 < 0.05.
  expect_identical(whole_study_adjusted(p[1, , drop = FALSE], "hochberg", 0.05), matrix(c(TRUE, TRUE), 1))
})

test_that("with an indirect effect among the main analyses a stepwise method is planned at its strictest level", {
  spec <- list(claim = "related", claim_method = "holm", alpha = 0.05)
  correction <- whole_study_correction(spec, p_values = FALSE)
  expect_null(correction$adjust)
  expect_false(correction$exact)
  expect_equal(whole_study_main_alpha(spec, 2, correction), 0.025)
  spec$claim_method <- "holm_sidak"
  correction <- whole_study_correction(spec, p_values = TRUE)
  expect_false(correction$exact)
  expect_equal(whole_study_main_alpha(spec, 2, correction), 1 - 0.95^(1 / 2))
  spec$claim_method <- "sidak"
  expect_true(whole_study_correction(spec, TRUE)$exact)
  expect_null(whole_study_correction(list(claim = "all", alpha = 0.05), TRUE)$method)
})

test_that("the goal is either the power at n or the n for a target power", {
  spec <- regression_study()
  spec$goal <- list(type = "sample_size", power = 0.8)
  expect_s3_class(validate_whole_study(spec), "powerkit_whole_study")
  spec$goal$n <- 100
  expect_error(validate_whole_study(spec), "'goal > n' doesn't apply", class = "powerkit_spec_error")
  spec$goal <- list(type = "sample_size")
  expect_error(validate_whole_study(spec), "missing 'power'", class = "powerkit_spec_error")
  spec$goal <- list(type = "power", n = 100, power = 0.8)
  expect_error(validate_whole_study(spec), "'goal > power' doesn't apply", class = "powerkit_spec_error")
})

test_that("the sample size search aims at the power the claim needs", {
  totals <- c("compare:sig" = 90, "compare:valid" = 100, "moderation:sig" = 60, "moderation:valid" = 100,
    "joint_all:sig" = 55, "joint_all:valid" = 100, "joint_any:sig" = 95, "joint_any:valid" = 100)
  criterion <- function(claim, mains = c("main", "main")) {
    spec <- regression_study(claim = claim)
    for (i in 1:2) spec$analyses[[i]]$role <- mains[i]
    spec <- validate_whole_study(spec)
    whole_study_criterion(spec, whole_study_inputs(spec))
  }
  expect_equal(unname(criterion("all")$counts(totals)), c(55, 100))
  expect_equal(unname(criterion("any")$counts(totals)), c(95, 100))
  # Under "each", the weakest main analysis.
  expect_equal(unname(criterion("each")$counts(totals)), c(60, 100))
  # One main analysis: its own power, whatever the claim.
  only <- criterion("all", c("main", "extra"))
  expect_equal(only$rule, "single")
  expect_equal(unname(only$counts(totals)), c(90, 100))
})

test_that("a sample size search finds an n whose power reaches the target", {
  skip_on_cran()
  spec <- regression_study(nrep = 200, seed = 21)
  spec$goal <- list(type = "sample_size", power = 0.8)
  result <- run_whole_study(spec)
  s <- result$sample_size
  expect_equal(result$n, s$n_required$n)
  expect_equal(s$rule, "all")
  expect_lte(s$n_required$lower, s$n_required$n)
  expect_gte(s$n_required$upper, s$n_required$n)
  # The joint power, from a separate run at the n found, is near the target.
  expect_lt(abs(result$joint$power - 0.8), 4 * result$joint$mcse)
  expect_true(all(s$simulations$nrep <= 200))
  expect_match(paste(utils::capture.output(print(result)), collapse = "\n"), "Sample size for 80% power")
  # The citations export takes a whole-study result.
  expect_match(export_citations(result), "power4mome")
})

test_that("the run script for a whole study holds the spec and runs run_whole_study()", {
  spec <- regression_study()
  spec$options$seed <- NULL
  expect_error(export_whole_study_script(spec), "needs a seed", class = "powerkit_export_error")
  spec$options$seed <- 7
  spec$goal <- list(type = "sample_size", power = 0.9)
  text <- export_whole_study_script(spec, run_time = "about 20 minutes")
  expect_match(text, "Goal: the smallest n for 90% power, by the chance that every main analysis is significant", fixed = TRUE)
  expect_match(text, "Expected run time: about 20 minutes.", fixed = TRUE)
  expect_match(text, "result <- run_whole_study(spec_json)", fixed = TRUE)
  expect_match(text, spec_hash(validate_whole_study(spec)), fixed = TRUE)
  # The embedded spec is the same spec.
  env <- new.env()
  exprs <- parse(text = text)
  assigns_spec <- vapply(exprs, function(e) is.call(e) && length(e) > 1 && identical(e[[2]], quote(spec_json)), logical(1))
  eval(exprs[[which(assigns_spec)[1]]], env)
  expect_equal(spec_hash(validate_whole_study(env$spec_json)), spec_hash(validate_whole_study(spec)))
  file <- withr::local_tempfile(fileext = ".R")
  export_whole_study_script(spec, file = file, run_time = "about 20 minutes")
  expect_equal(paste(c(readLines(file, encoding = "UTF-8"), ""), collapse = "\n"), text)
})

# X as two groups (next.md item 1: a group comparison and a regression on
# the same people) ------------------------------------------------------------

group_study <- function(x_prob = NULL, r_xw = 0, nrep = 100, seed = 21) {
  spec <- regression_study(nrep = nrep, seed = seed)
  spec$variables$X <- list(type = "binary", label = "Condition")
  spec$population$correlations <- list("X<->W" = r_xw)
  if (!is.null(x_prob)) spec$population$x_prob <- x_prob
  spec
}

test_that("X may be two groups: power4mome draws it with the share given, and the check run confirms it", {
  spec <- validate_whole_study(group_study(x_prob = 0.4))
  inputs <- whole_study_inputs(spec)
  expect_equal(inputs$x_prob, 0.4)
  expect_equal(whole_study_inputs(validate_whole_study(group_study()))$x_prob, 0.5)
  result <- run_whole_study(group_study(x_prob = 0.4))
  share <- result$check_run[result$check_run$parameter == "share of X's second group", ]
  expect_equal(nrow(share), 1)
  expect_true(all(result$check_run$ok))
  # The group comparison's implied values include the d its own card asks for.
  expect_named(result$implied$compare$values, c("r", "d"))
})

test_that("a two-group X may correlate with W (non-randomised groups): W is drawn from X, with exact moments", {
  # Randomised groups (no correlation) keep power4mome's own standardisation.
  expect_null(whole_study_inputs(validate_whole_study(group_study()))$standardized)
  spec <- validate_whole_study(group_study(r_xw = 0.3))
  inputs <- whole_study_inputs(spec)
  expect_false(inputs$standardized)
  expect_true(all(c("W ~ X", "W ~~ 0.91*W") %in% lines_of(inputs$model)))
  expect_true("W ~ X: 0.3" %in% lines_of(inputs$pop_es))
  expect_false(any(grepl("X ~~ W", lines_of(inputs$pop_es), fixed = TRUE)))
  # For two equal groups X x W has variance 1 - r^2, not the 1 + r^2 of
  # jointly normal variables, and is uncorrelated with X and W; so Y's
  # R-squared is the sum below.
  paths <- spec$population$paths
  r <- 0.3
  expected <- paths[["X->Y"]]^2 + paths[["W->Y"]]^2 + 2 * paths[["X->Y"]] * paths[["W->Y"]] * r + paths[["XW->Y"]]^2 * (1 - r^2)
  moments <- whole_study_moments(spec, whole_study_model(spec))
  expect_equal(moments$r_squared[["Y"]], expected, tolerance = 1e-12)
  expect_equal(moments$residual[["W"]], 1 - r^2)
  # The check run recovers the paths, every variance of 1 and the correlation.
  result <- run_whole_study(group_study(r_xw = 0.3, x_prob = 0.3))
  expect_true(all(result$check_run$ok))
  expect_true("X<->W" %in% result$check_run$parameter)
})

test_that("x_prob needs a two-group X, and only X may be two groups", {
  scores <- regression_study()
  scores$population$x_prob <- 0.5
  expect_error(validate_whole_study(scores), "only when X is two groups", class = "powerkit_spec_error")
  outcome <- group_study()
  outcome$variables$Y$type <- "binary"
  expect_error(validate_whole_study(outcome), class = "powerkit_spec_error")
})

test_that("measured twice, the baseline B predicts Y and every analysis adjusts Y for it", {
  spec <- regression_study()
  spec$variables$B <- list(type = "continuous", label = "Exhaustion before")
  bare <- spec[setdiff(names(spec), "population")]
  params <- whole_study_parameters(bare)
  expect_true("B->Y" %in% params$paths)
  expect_setequal(params$correlations, c("X<->W", "X<->B", "W<->B"))
  spec$population$paths[["B->Y"]] <- 0.5
  spec$population$correlations <- list("X<->W" = -0.2, "X<->B" = 0.1, "W<->B" = 0.2)
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_identical(vapply(inputs$analyses, function(a) a$fit_model, ""), c("Y ~ X + B", "Y ~ X + W + X:W + B"))
  expect_true(all(c("X ~~ B: 0.1", "W ~~ B: 0.2") %in% lines_of(inputs$pop_es)))
  # A two-group X may correlate with B too: B is drawn from X and W with
  # the standardised coefficients that give the three correlations.
  spec$variables$X$type <- "binary"
  spec$population$correlations <- list("X<->W" = 0, "X<->B" = 0.1, "W<->B" = 0.2)
  expect_setequal(whole_study_parameters(spec[setdiff(names(spec), "population")])$correlations, c("X<->W", "X<->B", "W<->B"))
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_true(all(c("B ~ X: 0.1", "B ~ W: 0.2") %in% lines_of(inputs$pop_es)))
  # Without them (randomised groups) both are 0, as before they could be given.
  spec$population$correlations <- list("W<->B" = 0.2)
  expect_null(whole_study_inputs(validate_whole_study(spec))$standardized)
})

test_that("measured twice, a mediation adjusts Y, not the mediator, for the baseline", {
  spec <- whole_study_example()
  spec$variables$B <- list(type = "continuous", label = "Before")
  spec$population$paths[["B->Y"]] <- 0.4
  spec$population$correlations[["X<->B"]] <- 0
  spec$population$correlations[["W<->B"]] <- 0
  inputs <- whole_study_inputs(validate_whole_study(spec))
  sem <- Filter(function(a) identical(a$fit_function, "lavaan"), inputs$analyses)
  for (a in sem) {
    expect_true(any(grepl("^Y ~ .* \\+ B$", lines_of(a$fit_model))), label = a$id)
    expect_false(any(grepl("^M[12]? ~ .*B", lines_of(a$fit_model))), label = a$id)
  }
})

# Two groups, one mediator: the mediation and its manipulation check.
check_study <- function(nrep = 400, seed = 31) {
  list(
    spec_version = "0.1", kind = "whole_study",
    variables = list(
      X = list(type = "binary", label = "Condition"),
      M = list(type = "continuous", label = "Felt control"),
      Y = list(type = "continuous", label = "Persistence")
    ),
    population = list(paths = list("X->M" = 0.25, "M->Y" = 0.3, "X->Y" = 0.05)),
    analyses = list(
      list(id = "check", label = "The effect of X on the mediator", test = "x_m", role = "extra"),
      list(id = "mediation", label = "The mediation", test = "indirect", path = "X->M->Y", role = "main")
    ),
    claim = "each", alpha = 0.05,
    effect_justification = list(type = "none"),
    goal = list(type = "power", n = 200),
    options = list(nrep = nrep, seed = seed)
  )
}

test_that("the effect of X on the mediator (a manipulation check) is M on X alone, and its power is the t test's", {
  skip_on_cran()
  spec <- check_study()
  inputs <- whole_study_inputs(validate_whole_study(spec))
  fit <- Filter(function(a) identical(a$id, "check"), inputs$analyses)[[1]]
  expect_identical(fit$fit_model, "M ~ X")
  expect_identical(fit$test_args$pars, "M~X")
  r <- run_whole_study(spec)
  expect_true(all(r$check_run$ok))
  # Implied values: the correlation and the d the two-group card asks for.
  imp <- r$implied$check$values
  expect_named(imp, c("r", "d"))
  # Two equal groups with a standardised X -> M path of 0.25: d = 2 * 0.25 /
  # sqrt(1 - 0.25^2), and the power is the two-sample t test's at that d,
  # within 4.5 Monte Carlo standard errors.
  d <- 2 * 0.25 / sqrt(1 - 0.25^2)
  expect_equal(unname(imp[["d"]]), d, tolerance = 0.03)
  exact <- stats::power.t.test(n = 100, delta = d, sd = 1)$power
  power <- r$analyses$power[r$analyses$id == "check"]
  expect_lt(abs(power - exact), 4.5 * sqrt(exact * (1 - exact) / 400))
  # It needs one mediator, named M.
  two <- spec
  two$variables$M <- NULL
  two$variables$M1 <- list(type = "continuous", label = "a")
  two$variables$M2 <- list(type = "continuous", label = "b")
  two$mediators <- "parallel"
  two$analyses[[2]]$path <- "X->M1->Y"
  expect_error(validate_whole_study(two), "one mediator, named M")
})

test_that("covariates predict every mediator and the outcome, and every analysis adjusts every equation for them", {
  spec <- whole_study_example()
  spec$variables$C1 <- list(type = "continuous", label = "Age")
  spec$variables$C2 <- list(type = "continuous", label = "Tenure")
  params <- whole_study_parameters(spec[setdiff(names(spec), "population")])
  expect_true(all(c("C1->M", "C2->M", "C1->Y", "C2->Y") %in% params$paths))
  expect_identical(params$correlations, c("X<->W", "X<->C1", "X<->C2", "W<->C1", "W<->C2", "C1<->C2"))
  spec$population$paths <- c(spec$population$paths, list("C1->M" = 0.2, "C2->M" = 0, "C1->Y" = 0.3, "C2->Y" = 0.1))
  spec$population$correlations <- list("X<->W" = -0.2, "X<->C1" = 0.2, "X<->C2" = 0, "W<->C1" = 0, "W<->C2" = 0.1, "C1<->C2" = 0.4)
  inputs <- whole_study_inputs(validate_whole_study(spec))
  fits <- stats::setNames(vapply(inputs$analyses, function(a) a$fit_model, ""), vapply(inputs$analyses, function(a) a$id, ""))
  expect_identical(fits[["compare"]], "Y ~ X + C1 + C2")
  expect_identical(fits[["moderation"]], "Y ~ X + W + X:W + C1 + C2")
  expect_identical(lines_of(fits[["mediation"]]), c("M ~ X + C1 + C2", "Y ~ M + X + C1 + C2"))
  expect_true(all(c("X ~~ C1: 0.2", "C1 ~~ C2: 0.4") %in% lines_of(inputs$pop_es)))
  # A gap in the names is refused in plain words.
  spec$variables$C1 <- NULL
  expect_error(validate_whole_study(spec), "C1, C2 and C3 in turn")
})

test_that("covariates: the manipulation check and the baseline are adjusted for them too", {
  spec <- check_study()
  spec$variables$C1 <- list(type = "continuous", label = "Age")
  spec$population$paths[c("C1->M", "C1->Y")] <- list(0.2, 0.3)
  spec$population$correlations <- list("X<->C1" = 0)
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_identical(inputs$analyses[[1]]$fit_model, "M ~ X + C1")
  spec <- regression_study()
  spec$variables$B <- list(type = "continuous", label = "Before")
  spec$variables$C1 <- list(type = "continuous", label = "Age")
  spec$population$paths[c("B->Y", "C1->Y")] <- list(0.5, 0.2)
  spec$population$correlations <- list("X<->W" = -0.2, "X<->B" = 0, "W<->B" = 0, "X<->C1" = 0, "W<->C1" = 0, "B<->C1" = 0.3)
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_identical(inputs$analyses[[1]]$fit_model, "Y ~ X + B + C1")
})

test_that("a two-group X may differ on the covariates: each is drawn from those before it", {
  spec <- regression_study()
  spec$variables$X$type <- "binary"
  spec$variables$C1 <- list(type = "continuous", label = "Age")
  spec$population$paths[["C1->Y"]] <- 0.3
  spec$population$correlations <- list("X<->W" = 0.2, "X<->C1" = 0.3, "W<->C1" = 0.1)
  regressions <- whole_study_exogenous_regressions(validate_whole_study(spec))
  r <- matrix(c(1, 0.2, 0.2, 1), 2)
  expect_equal(unname(regressions$C1), solve(r, c(0.3, 0.1)))
  result <- run_whole_study(validate_whole_study(spec))
  expect_true(all(result$check_run$ok))
  expect_true("X<->C1" %in% result$check_run$parameter)
})

test_that("the moderator's own effect is Y on W alone, and its power is the correlation test's", {
  skip_on_cran()
  spec <- regression_study(nrep = 2000, seed = 41)
  spec$analyses[[1]] <- list(id = "w_main", label = "Support and exhaustion", test = "w_y", role = "main")
  inputs <- whole_study_inputs(validate_whole_study(spec))
  expect_identical(inputs$analyses[[1]]$fit_model, "Y ~ W")
  r <- run_whole_study(validate_whole_study(spec))
  expect_true(all(r$check_run$ok))
  implied <- r$implied$w_main$values[["r"]]
  exact <- pwr::pwr.r.test(n = 150, r = implied, sig.level = 0.05)$power
  row <- r$analyses[r$analyses$id == "w_main", ]
  expect_lt(abs(row$power - exact), 4.5 * sqrt(exact * (1 - exact) / 2000))
  # On its own, the moderator's effect adds a path W -> Y beside X -> Y.
  alone <- regression_study()
  alone$analyses <- list(list(id = "w_main", label = "W", test = "w_y", role = "main"))
  expect_identical(whole_study_parameters(alone[setdiff(names(alone), "population")])$paths, c("X->Y", "W->Y"))
})
