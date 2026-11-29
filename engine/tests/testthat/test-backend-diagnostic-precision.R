# Precision planning for a screening or diagnostic measure (design
# "precision", templates "sensitivity_specificity" and "auc";
# backend-diagnostic-precision.R): presize's prec_sens(), prec_spec() and
# prec_auc(), and Obuchowski and McClish's binormal formula as Machin et
# al. (2009) give it. The book's worked examples are in
# test-validation-diagnostic-precision.R, for the maintainer to transcribe.

diagnostic_spec <- function(name, ...) {
  spec <- example_spec(name)
  changes <- list(...)
  for (path in names(changes)) {
    parts <- strsplit(path, ".", fixed = TRUE)[[1]]
    spec[[parts]] <- changes[[path]]
  }
  spec
}

test_that("sensitivity and specificity: each group's number is presize's, divided by its share", {
  for (m in c("wilson", "agresti_coull", "wald", "exact")) {
    r <- run_quietly(diagnostic_spec("precision_sensitivity_specificity", target_test.method = m))
    parts <- r$precision$parts
    method <- if (identical(m, "agresti_coull")) "agresti-coull" else m
    sens <- suppressMessages(presize::prec_sens(sens = 0.85, conf.width = 0.1, method = method))
    spec <- suppressMessages(presize::prec_spec(spec = 0.8, conf.width = 0.1, method = method))
    if (!identical(m, "exact")) {
      expect_identical(parts$group_needed, as.integer(ceiling(c(sens$n, spec$n) - 1e-9)), info = m)
    }
    expect_identical(parts$n_needed, as.integer(ceiling(parts$group_needed / c(0.2, 0.8) - 1e-9)), info = m)
    # Both planned: the larger total, here sensitivity's (fewer people have
    # the condition than not).
    expect_identical(r$precision$n, max(parts$n_needed), info = m)
    expect_identical(r$precision$effect_name, "sensitivity", info = m)
    expect_lte(r$precision$width, 0.1 + 1e-12)
    # Each interval at the total, from its expected group, rounded up.
    expect_identical(parts$group, as.integer(ceiling(r$precision$n * c(0.2, 0.8) - 1e-9)), info = m)
    expect_true(all(parts$width <= 0.1 + 1e-12), info = m)
  }
  r <- run_quietly(example_spec("precision_sensitivity_specificity"))
  direct <- suppressMessages(presize::prec_sens(sens = 0.85, ntot = r$precision$n, prev = 0.2, method = "wilson"))
  expect_equal(r$precision$parts$width[1], direct$conf.width)
  expect_identical(r$provenance$backend, "presize")
  expect_identical(r$provenance$backend_function, "presize::prec_sens")
  # The chance of too few with the condition is binomial at the total.
  expect_equal(r$precision$parts$chance_short[1], stats::pbinom(r$precision$parts$group_needed[1] - 1, r$precision$n, 0.2))
  expect_gt(r$precision$parts$chance_short[1], 0.3)
})

test_that("planning for one interval uses its total only, and reports the other's width", {
  r <- run_quietly(diagnostic_spec("precision_sensitivity_specificity", target_test.estimate = "specificity"))
  parts <- r$precision$parts
  expect_identical(r$precision$n, parts$n_needed[2])
  expect_identical(r$precision$effect_name, "specificity")
  expect_identical(r$provenance$backend_function, "presize::prec_spec")
  expect_identical(parts$planned, c(FALSE, TRUE))
  expect_gt(parts$width[1], 0.1)
  # At a given total: both widths, no shortfall chance.
  at <- run_quietly(diagnostic_spec("precision_sensitivity_specificity", goal = list(type = "precision", n = 400L)))
  expect_identical(at$precision$n, 400L)
  expect_identical(at$precision$parts$group, c(80L, 320L))
  expect_true(all(is.na(at$precision$parts$chance_short)))
  direct <- suppressMessages(presize::prec_spec(spec = 0.8, n = 320, method = "wilson"))
  expect_equal(at$precision$parts$width[2], direct$conf.width)
})

test_that("the AUC by Hanley and McNeil is presize's prec_auc(), at the smallest whole n", {
  r <- run_quietly(example_spec("precision_auc"))
  expect_identical(r$provenance$backend, "presize")
  expect_identical(r$provenance$backend_function, "presize::prec_auc")
  n <- r$precision$n
  at <- function(n) presize::prec_auc(auc = 0.8, prev = 0.3, n = n)$conf.width
  expect_equal(r$precision$width, at(n))
  expect_lte(at(n), 0.1)
  expect_gt(at(n - 1), 0.1)
  expect_equal(n, ceiling(presize::prec_auc(auc = 0.8, prev = 0.3, conf.width = 0.1)$n), tolerance = 1)
})

test_that("the AUC by Obuchowski and McClish agrees with pROC's own binormal variance", {
  skip_if_not_installed("pROC")
  # pROC computes the same variance internally for power.roc.test()
  # (var_theta_obuchowski(theta, kappa), kappa the ratio without to with
  # the condition, per person with it): an independent implementation.
  # pROC rounds the constant 1 / (32 pi) to 0.0099 and sqrt(2) to 1.414,
  # so it agrees to within half a per cent; with those constants written
  # out in full, its expression is the book's exactly.
  vt <- utils::getFromNamespace("var_theta_obuchowski", "pROC")
  full <- function(theta, kappa) {
    a <- stats::qnorm(theta) * sqrt(2)
    exp(-a^2 / 2) / (32 * pi) * ((5 * a^2 + 8) + (a^2 + 8) / kappa)
  }
  for (case in list(c(0.7, 0.5), c(0.8, 0.3), c(0.9, 0.1), c(0.6, 0.6))) {
    r <- (1 - case[2]) / case[2]
    expect_equal(auc_obuchowski_sd(case[1], case[2])^2, vt(case[1], r), tolerance = 0.006)
    expect_equal(auc_obuchowski_sd(case[1], case[2])^2, full(case[1], r), tolerance = 1e-12)
  }
  res <- run_quietly(diagnostic_spec("precision_auc", target_test.method = "obuchowski"))
  expect_identical(res$provenance$backend, "stats")
  sd <- sqrt(full(0.8, 0.7 / 0.3))
  width_at <- function(n) 2 * stats::qnorm(0.975) * sd / sqrt(n * 0.3)
  expect_lte(width_at(res$precision$n), 0.1)
  expect_gt(width_at(res$precision$n - 1), 0.1)
  expect_equal(res$precision$width, width_at(res$precision$n))
})

test_that("an AUC can be given as a sensitivity and specificity at one cut-off", {
  r <- run_quietly(diagnostic_spec("precision_auc", population = list(metric = "auc", sensitivity = 0.45, specificity = 0.9, prevalence = 0.4)))
  expect_equal(r$precision$effect, stats::pnorm((stats::qnorm(0.45) + stats::qnorm(0.9)) / sqrt(2)))
  both <- diagnostic_spec("precision_auc", population = list(metric = "auc", auc = 0.8, sensitivity = 0.45, specificity = 0.9, prevalence = 0.4))
  expect_error(validate_spec(both), class = "powerkit_error")
  chance <- diagnostic_spec("precision_auc", population = list(metric = "auc", sensitivity = 0.4, specificity = 0.5, prevalence = 0.4))
  expect_error(validate_spec(chance), "no better than chance", class = "powerkit_error")
})

test_that("screening plans are refused in plain words where they can't work", {
  wide <- diagnostic_spec("precision_auc", goal = list(type = "precision", width = 0.5))
  expect_error(validate_spec(wide), "reach above 1", class = "powerkit_error")
  tiny <- diagnostic_spec("precision_sensitivity_specificity", population.prevalence = 0.01, goal = list(type = "precision", n = 100L))
  expect_error(validate_spec(tiny), "at least 2 expected", class = "powerkit_error")
  wald <- diagnostic_spec("precision_sensitivity_specificity", target_test.method = "wald", goal = list(type = "precision", n = 50L))
  expect_error(validate_spec(wald), "Wald interval needs", class = "powerkit_error")
  stray <- diagnostic_spec("precision_proportion", target_test.estimate = "both")
  expect_error(validate_spec(stray), "only for a screening measure", class = "powerkit_error")
  bad <- diagnostic_spec("precision_auc", target_test.method = "wilson")
  expect_error(validate_spec(bad), class = "powerkit_error")
})

test_that("the exported scripts reproduce the screening plans with presize or base R alone", {
  skip_unless_scripts_can_run()
  cases <- list(
    diagnostic_spec("precision_sensitivity_specificity"),
    diagnostic_spec("precision_sensitivity_specificity", target_test.method = "exact"),
    diagnostic_spec("precision_sensitivity_specificity", target_test.method = "wald", target_test.estimate = "sensitivity"),
    diagnostic_spec("precision_sensitivity_specificity", goal = list(type = "precision", n = 300L)),
    diagnostic_spec("precision_auc"),
    diagnostic_spec("precision_auc", target_test.method = "obuchowski"),
    diagnostic_spec("precision_auc", target_test.method = "obuchowski",
      population = list(metric = "auc", sensitivity = 0.45, specificity = 0.9, prevalence = 0.4)),
    diagnostic_spec("precision_auc", goal = list(type = "precision", n = 200L))
  )
  for (spec in cases) {
    run <- run_exported_script(spec, run_quietly(spec))
    expect_false(any(grepl("powerkit::|library\\(powerkit\\)", run$script)))
    expect_equal(run$reproduced, run$powerkit, tolerance = 1e-10)
  }
})

test_that("the citations name the AUC's standard error and the book", {
  r <- run_quietly(example_spec("precision_auc"))
  expect_match(export_citations(r), "Hanley JA, McNeil BJ (1982)", fixed = TRUE)
  o <- run_quietly(diagnostic_spec("precision_auc", target_test.method = "obuchowski"))
  text <- export_citations(o)
  expect_match(text, "Obuchowski NA, McClish DK (1997)", fixed = TRUE)
  expect_match(text, "Sample Size Tables for\\s+Clinical Studies")
  s <- run_quietly(example_spec("precision_sensitivity_specificity"))
  expect_match(export_citations(s), "Sample Size Tables for\\s+Clinical Studies")
})
