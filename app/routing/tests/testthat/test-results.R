# The result screen for the end points that calculate (forms.yaml,
# `calculates`): the app's result equals the engine called directly with the
# same spec and seed, and the downloaded R script reproduces it.
#
# Kept light: few replications (the numbers aren't checked for accuracy
# here; the engine's validation tests do that). Skipped where the engine
# isn't available, except on GitHub's app-tests job, where it must be.

run <- engine_function("run_spec", file.path(repo_dir, "engine"))
script <- engine_function("export_script", file.path(repo_dir, "engine"))
citations <- engine_function("export_citations", file.path(repo_dir, "engine"))
skip_without_run <- function() {
  if (is.null(run) && identical(Sys.getenv("POWERKIT_APP_TESTS_NEED_ENGINE"), "true")) {
    fail("powerkit's engine couldn't be loaded, but this run needs it (POWERKIT_APP_TESTS_NEED_ENGINE).")
  }
  skip_if(is.null(run), "powerkit's engine isn't available here")
}

# The example spec for an end point, with few replications and a goal.
light_spec <- function(ep, goal = list(type = "power", n = 48L)) {
  v <- form_examples[[ep]]
  fields <- form_fields(form_groups(forms, ep))
  spec <- build_spec(forms, ep, fields, v)
  # The generic tests (E50) have no sample size and nothing to simulate.
  if (ep == "E50") return(spec)
  # A cluster-randomised trial's size is a whole number of groups.
  if (ep == "E34" && !is.null(goal$n)) goal$n <- 80L
  # A factorial logistic regression needs ten people in every cell.
  if (ep == "E47" && !is.null(goal$n)) goal$n <- 60L
  # Precision planning has no power: the width expected at n instead.
  if (ep %in% c("E46", "E79")) goal <- list(type = "precision", n = goal$n %||% 48L)
  # A prediction model's criteria have no power or n to set.
  if (ep == "E77") return(spec)
  spec$goal <- goal
  if (!ep %in% c("E7", "E8", "E36", "E46", "E79")) spec$options$nrep <- 100L
  spec
}

quiet_run <- function(spec) withCallingHandlers(run(spec), warning = function(w) invokeRestart("muffleWarning"))

# Run an exported script in a fresh R session; TRUE if it reports that it
# reproduced powerkit's result.
script_reproduces <- function(text) {
  file <- tempfile(fileext = ".R")
  writeLines(text, file)
  out <- withr::with_envvar(
    c(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep), RENV_CONFIG_AUTOLOADER_ENABLED = "false"),
    system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(file)), stdout = TRUE, stderr = TRUE)
  )
  any(grepl("Reproduced powerkit's result.", out, fixed = TRUE))
}

wired <- unlist(forms$calculates)
simulated <- names(forms$simulations$endpoints)

test_that("calculating designs calculate; simulated designs preview first, then a full run or an R script", {
  expect_setequal(c(wired, simulated), names(forms$forms))
  for (ep in simulated) {
    expect_false(form_calculates(forms, ep), label = ep)
    expect_true(runs_long(forms, ep), label = ep)
  }
  # E9, E15, the MANOVAs, latent profiles (E58) and mediation with a yes/no
  # mediator (E39) run in the background
  # with no preview, with their usual run times.
  expect_identical(names(forms$background), c("E9", "E15", "E59", "E58", "E73", "E39", "E60"))
  # Cards whose default version simulates say so, and their bars estimate.
  expect_setequal(names(forms$simulated_times), c("E44", "E22", "E61", "E47", "E64", "E70", "E30", "E32", "E45", "E72",
    "E66", "E18", "E57", "E78"))
  expect_equal(usual_seconds(forms, "E44", "sample_size"), 520)
  # Welch's ANOVA, the one-way default, simulates: its bar estimates too.
  expect_equal(usual_seconds(forms, "E18", "sample_size"), 11)
  # A version that simulates on a card whose default is exact (the
  # corrected repeated-measures F test, Departure 28) has its time too,
  # without counting as a simulated card on About.
  expect_equal(usual_seconds(forms, "E54", "sample_size"), 120)
  expect_false("E54" %in% names(forms$simulated_times))
  expect_identical(unname(about_endpoint_how(forms)["E44"]), "background")
  for (ep in paste0("E", 1:8)) expect_false(runs_in_background(forms, ep), label = ep)
  expect_equal(usual_seconds(forms, "E9", "power"), 5)
  expect_equal(usual_seconds(forms, "E9", "sample_size"), 80)
  expect_equal(usual_seconds(forms, "E9", "sensitivity"), 2)
  # The maintainer's choices (17 October 2026): a preview of about 100
  # replications; the full run in the app for mediation power at a fixed N
  # only; the R script for everything else.
  expect_identical(preview_nrep(forms), 100L)
  for (ep in c(paste0("E", 10:12), "E16", "E33")) {
    expect_true(full_run_in_app(forms, ep, "power"), label = ep)
    expect_false(full_run_in_app(forms, ep, "sample_size"), label = ep)
    expect_true(full_seconds(forms, ep, "power") > 0, label = ep)
  }
  # A preview for power only: a required N goes straight to the R script.
  for (ep in simulated) {
    expect_true(has_preview(forms, ep, "power"), label = ep)
    expect_true(preview_seconds(forms, ep, "power") > 0, label = ep)
    expect_false(has_preview(forms, ep, "sample_size"), label = ep)
    for (goal in c("power", "sample_size")) {
      if (!full_run_in_app(forms, ep, goal)) expect_match(script_run_time(forms, ep, goal), "one core", label = paste(ep, goal))
    }
  }
  for (ep in c("E13", "E14", "E40")) expect_false(full_run_in_app(forms, ep, "power"), label = ep)
})

test_that("E9 in the background: the app's result equals the engine's, and the script reproduces it", {
  skip_without_run()
  skip_on_cran()
  spec <- light_spec("E9")
  spec$options$seed <- 1L
  job <- start_background_calculation(spec, seed = 1L, engine_dir = file.path(repo_dir, "engine"))
  job$wait(120000)
  calc <- collect_background_calculation(job)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend, "InteractionPoweR")
  expect_identical(calc$spec$options$seed, 1L)
  direct <- quiet_run(spec)
  expect_equal(calc$result$curve, direct$curve)
  expect_identical(calc$result$provenance$spec_hash, direct$provenance$spec_hash)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
})

test_that("a background run can be cancelled, and a failed process gives a plain-English message", {
  skip_on_cran()
  job <- callr::r_bg(function() Sys.sleep(60))
  expect_true(job$is_alive())
  job$kill()
  expect_false(job$is_alive())
  calc <- collect_background_calculation(job)
  expect_identical(calc$status, "error")
  expect_match(calc$message, "stopped unexpectedly", fixed = TRUE)
  expect_false(grepl("Error in|Traceback", calc$message))
})

test_that("the progress bar is an estimate from the usual run time, and says so", {
  expect_equal(progress_estimate(40, 80), 0.5)
  expect_equal(progress_estimate(200, 80), 0.95)   # never shows done before it is
  expect_true(is.na(progress_estimate(10, NA_real_)))
  expect_identical(progress_text(12.4, 80), "Running for 12 seconds. This usually takes about 80 seconds.")
  expect_match(progress_text(90, 80), "taking longer than the usual 80 seconds", fixed = TRUE)
  html <- as.character(calculating_background_ui(80))
  expect_match(html, "Progress, estimated from the usual run time", fixed = TRUE)
  expect_match(html, "<progress", fixed = TRUE)
  expect_match(html, "calc_cancel", fixed = TRUE)
  expect_match(as.character(cancelled_ui()), "Calculation cancelled", fixed = TRUE)
})

test_that("each wired end point: the app's result equals the engine's, and the script reproduces it", {
  skip_without_run()
  skip_on_cran()
  for (ep in wired) {
    spec <- light_spec(ep)
    calc <- run_calculation(spec, run, seed = 11L)
    expect_identical(calc$status, "ok", label = ep)
    # The app drew no seed of its own here: it used the one given, and
    # recorded it in the spec it ran.
    expect_identical(calc$spec$options$seed, 11L, label = ep)
    direct <- quiet_run(calc$spec)
    expect_equal(calc$result$curve, direct$curve, label = ep)
    expect_identical(calc$result$provenance$spec_hash, direct$provenance$spec_hash, label = ep)
    expect_true(script_reproduces(script(calc$spec, calc$result)), label = paste(ep, "script"))
  }
})

test_that("a sample-size result and a sensitivity result are worded from the engine's numbers", {
  skip_without_run()
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  # Welch's t-test simulated (its formula is the default), for the interval.
  spec$options$method <- "simulation"
  calc <- run_calculation(spec, run, seed = 3L)
  words <- result_sentences(calc$spec, calc$result)
  n <- calc$result$n_required$n
  expect_match(words[["headline"]], sprintf("You need %s participants in total (%s per group) for 80%% power", n, n / 2), fixed = TRUE)
  expect_match(words[["detail"]], sprintf("95%% interval for the required N is %s to %s", calc$result$n_required$lower, calc$result$n_required$upper), fixed = TRUE)
  direct <- quiet_run(calc$spec)
  expect_identical(calc$result$n_required, direct$n_required)

  spec <- light_spec("E7", goal = list(type = "sensitivity", n = 200L, power = 0.8))
  calc <- run_calculation(spec, run, seed = 3L)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "With 200 participants in total (50 per cell), the smallest effect you could detect with 80% power, with an F test at alpha = .05, is", fixed = TRUE)
  expect_match(words[["headline"]], sprintf("Cohen's f = %.3f", calc$result$sensitivity$cohen_f), fixed = TRUE)
})

test_that("a required N shows the power it actually gives (G5), with an interval when simulated", {
  skip_without_run()
  spec <- light_spec("E4", goal = list(type = "sample_size", power = 0.8))
  spec$options$nrep <- NULL
  calc <- run_calculation(spec, run, seed = 3L)
  n <- calc$result$n_required$n
  at_n <- calc$result$curve$power[calc$result$curve$n == n]
  expect_gte(at_n, 0.8)
  expect_identical(actual_power_sentence(calc$spec, calc$result), sprintf("With %s participants, power is %.1f%%.", n, 100 * at_n))

  spec <- light_spec("E7", goal = list(type = "sample_size", power = 0.8))
  calc <- run_calculation(spec, run, seed = 3L)
  n <- calc$result$n_required$n
  at_n <- calc$result$curve$power[calc$result$curve$n == n]
  sentence <- actual_power_sentence(calc$spec, calc$result)
  expect_identical(sentence, sprintf("With %s per cell, power is %.1f%%.", n / 4, 100 * at_n))
  html <- as.character(result_panel_ui(tree, forms, "E7", form_fields(form_groups(forms, "E7")), form_examples[["E7"]], calc))
  expect_match(html, sentence, fixed = TRUE)

  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$options$method <- "simulation"
  calc <- run_calculation(spec, run, seed = 3L)
  est <- calc$result$n_required
  expect_match(actual_power_sentence(calc$spec, calc$result), sprintf(
    "power is about %.1f%% (95%% interval %.1f%% to %.1f%%, from the curve fitted to the simulations)",
    100 * est$power, 100 * est$power_lower, 100 * est$power_upper), fixed = TRUE)
})

test_that("a required N at the design's minimum is not called the smallest that reaches the target", {
  skip_without_run()
  # ICC 0.9 against 0.1 with four raters needs 3 subjects for 80% power
  # (Machin et al., 2009, Table 14.6); powerkit plans 10 at least.
  fields <- form_fields(form_groups(forms, "E69"))
  values <- modifyList(form_examples$E69, list(icc = "0.9", icc_null = "0.1", icc_raters = "4"))
  spec <- build_spec(forms, "E69", fields, values)
  spec$goal <- list(type = "sample_size", power = 0.8)
  calc <- run_calculation(spec, run, seed = 3L)
  expect_identical(calc$status, "ok")
  expect_true(calc$result$n_required$at_minimum)
  expect_match(actual_power_sentence(calc$spec, calc$result),
    "That is more than the 80% you aimed for: 10 is the smallest sample Powerkit plans for this design, so a smaller study might also reach your target.", fixed = TRUE)
  methods <- paste(writeup_text(forms$forms$E69, calc$spec, calc$result, fields, values), collapse = " ")
  expect_match(methods, "the smallest sample size Powerkit plans for this design, 10 participants in total, is enough", fixed = TRUE)
  expect_false(grepl("10 participants are needed", methods, fixed = TRUE))
  ethics <- paste(ethics_text(calc$spec, calc$result, fields, values), collapse = " ")
  expect_match(ethics, "It is the smallest sample size Powerkit plans for this design, and more than the 80% power we aimed for needs", fixed = TRUE)
  expect_false(grepl("smallest number giving at least", ethics, fixed = TRUE))
})

test_that("technical details show the package's df, critical value and noncentrality, or say why not", {
  skip_without_run()
  calc <- run_calculation(light_spec("E7"), run, seed = 3L)
  d <- calc$result$details
  html <- as.character(technical_details_ui(calc$result))
  expect_match(html, "Technical details", fixed = TRUE)
  expect_match(html, sprintf("Degrees of freedom: %s and %s.", d$df[1], d$df[2]), fixed = TRUE)
  expect_match(html, "Noncentrality parameter:", fixed = TRUE)
  expect_match(html, paste("Reported by", d$source), fixed = TRUE)
  full <- as.character(result_panel_ui(tree, forms, "E7", form_fields(form_groups(forms, "E7")), form_examples[["E7"]], calc))
  expect_match(full, "Technical details", fixed = TRUE)

  spec <- light_spec("E2")
  spec$options$method <- "simulation"
  calc <- run_calculation(spec, run, seed = 3L)
  expect_match(as.character(technical_details_ui(calc$result)), "Not applicable: this result was simulated", fixed = TRUE)
})

test_that("the result screen shows the number, inputs, backend, validation status, departures and exports", {
  skip_without_run()
  spec <- light_spec("E5")
  fields <- form_fields(form_groups(forms, "E5"))
  calc <- run_calculation(spec, run, seed = 5L)
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, form_examples$E5, calc))
  expect_match(html, "the study has", fixed = TRUE)
  expect_match(html, "\"Observed power\" worked out from a finished study|&quot;Observed power&quot; worked out from a finished study")
  expect_match(html, "Calculated by the R package\\s*<strong>stats</strong>")
  expect_match(html, "base R's formula, stats::power.prop.test(), no simulation", fixed = TRUE)
  expect_match(html, "Seed: 5.", fixed = TRUE)
  expect_no_match(html, "Calculated by simulation with", fixed = TRUE)
  expect_no_match(html, "Calculated with a formula", fixed = TRUE)       # Departure 9, retired 7 November 2026
  expect_match(html, "Two proportions: the usual z test", fixed = TRUE)      # Departure 11
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)                       # basic chunk rerun after #42
  expect_match(html, "No continuity correction", fixed = TRUE)            # Departure 5
  # Departures that change the answer stay in view, with a pointer from the
  # answer; the ones that don't (11) are folded.
  expect_match(html, "slightly different answer for this design", fixed = TRUE)
  minor <- regmatches(html, regexpr("result-departures-minor.*?</details>", html))
  expect_match(minor, "Two proportions: the usual z test", fixed = TRUE)
  expect_no_match(minor, "No continuity correction", fixed = TRUE)
  expect_match(html, "in group 1: 0.6", fixed = TRUE)            # an input it used
  expect_match(html, "download_script", fixed = TRUE)
  expect_match(html, "download_citations", fixed = TRUE)
  expect_match(html, "download_simulated_data", fixed = TRUE)            # the simulated data set
  expect_match(html, "Simulated, not real data.", fixed = TRUE)
  expect_match(html, "Short version (for the paper)", fixed = TRUE)
  expect_match(html, "Where these methods differ from common defaults:", fixed = TRUE)
  expect_match(html, calc$result$provenance$spec_hash, fixed = TRUE)
  # The settings for the maintainer show only in the maintainer's view.
  result_settings <- c("result_wording", "n_rounding", "power_curve")
  for (key in result_settings) expect_no_match(html, setting_by_key(tree, key)$question |> htmltools::htmlEscape(), fixed = TRUE, label = key)
  html_maintainer <- withr::with_options(list(powerkit.maintainer_view = TRUE),
    as.character(result_panel_ui(tree, forms, "E5", fields, form_examples$E5, calc)))
  # All three were decided on 22 October 2026, so they show as decisions.
  for (key in result_settings) {
    s <- setting_by_key(tree, key)
    expect_match(html_maintainer, htmltools::htmlEscape(s$options[[s$value]]), fixed = TRUE, label = key)
  }
  # Citations come from the engine's export.
  expect_match(citations(calc$result, format = "text"), "citation(\"stats\")", fixed = TRUE)
})

test_that("E5 can use Cohen's h instead of the z test; unequal groups use pwrss (Departure 11)", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E5"))
  choice <- Filter(function(f) identical(f$id, "proportions_formula"), fields)[[1]]
  exact <- modifyList(form_examples$E5, list(calc_method = "exact"))
  expect_true(field_applies(choice, exact))
  expect_false(field_applies(choice, modifyList(exact, list(calc_method = "simulation"))))
  values <- modifyList(exact, list(proportions_formula = "arcsine"))
  spec <- build_spec(forms, "E5", fields, values)
  spec$goal <- list(type = "power", n = 48L)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$result$provenance$backend_function, "pwr::pwr.2p2n.test")
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, values, calc))
  expect_match(html, "pwr's formula, pwr::pwr.2p2n.test(), no simulation", fixed = TRUE)
  unequal <- modifyList(exact, list(allocation_ratio = 2))
  spec <- build_spec(forms, "E5", fields, unequal)
  spec$goal <- list(type = "power", n = 48L)
  expect_identical(run_calculation(spec, run, seed = forms$default_seed)$result$provenance$backend, "pwrss")
})

test_that("E1-E6 simulate with Spower when chosen, and say so under the result (B15)", {
  skip_without_run()
  values <- c(form_examples$E5, list(calc_method = "simulation"))
  fields <- form_fields(form_groups(forms, "E5"))
  spec <- build_spec(forms, "E5", fields, values)
  spec$goal <- list(type = "power", n = 48L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$result$provenance$backend, "Spower")
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, values, calc))
  expect_match(html, "Calculated by simulation with 100 replications; a different seed can shift the result slightly.", fixed = TRUE)
  expect_match(html, "Seed: 1.", fixed = TRUE)
  expect_no_match(html, "Calculated with a formula", fixed = TRUE)         # Departure 9 doesn't apply
  expect_no_match(html, "Two proportions: the usual z test", fixed = TRUE)     # nor Departure 11
  # Welch's t-test has no formula: the choice isn't shown, and it simulates.
  e2 <- form_fields(form_groups(forms, "E2"))
  choice <- Filter(function(f) identical(f$id, "calc_method"), e2)[[1]]
  expect_false(field_applies(choice, form_examples$E2))                   # Welch's
  expect_true(field_applies(choice, modifyList(form_examples$E2, list(method = "student_t"))))
})

test_that("the same answers give the same result: a fixed default seed (B15)", {
  expect_identical(forms$default_seed, 1L)
  seed <- Filter(function(f) identical(f$id, "seed"), form_fields(form_groups(forms, "E9")))[[1]]
  expect_identical(seed$default, 1L)
  expect_identical(seed$path, "options.seed")
  # A screen with the seed left at its default puts it in the spec.
  values <- c(form_examples$E9, list(seed = "1"))
  fields <- form_fields(form_groups(forms, "E9"))
  expect_identical(build_spec(forms, "E9", fields, values)$options$seed, 1L)
  # A spec without a seed gets the default, never a random one.
  calc <- run_calculation(list(), run = function(spec) spec$options$seed)
  expect_identical(calc$spec$options$seed, 1L)
  skip_without_run()
  spec <- light_spec("E1")
  spec$options$method <- "simulation"
  first <- run_calculation(spec, run, seed = forms$default_seed)
  second <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(first$result$curve, second$result$curve)
})

test_that("departure 1 shows only for the interaction; the mixed design shows departure 2", {
  e7 <- light_spec("E7")
  expect_true(any(grepl("Sommet", departures_for(forms, "E7", e7))))
  e7$target_test$effect <- "main_effect_A"
  expect_false(any(grepl("Sommet", departures_for(forms, "E7", e7))))
  expect_true(any(grepl("ANOVA_exact2", departures_for(forms, "E8", light_spec("E8")))))
})

test_that("one proportion: Departure 36 shows for the z test only, and the companion is offered for both versions", {
  e25 <- light_spec("E25")
  expect_false(any(grepl("prop.test()", departures_for(forms, "E25", e25), fixed = TRUE)))
  for (method in c("z_test", "z_test_corrected")) {
    e25$target_test$method <- method
    expect_true(any(grepl("prop.test()", departures_for(forms, "E25", e25), fixed = TRUE)), info = method)
    expect_true(bayes_companion_applies(tree, "E25", e25, list(goal_type = "sample_size")), info = method)
    expect_identical(companion_freq_name(e25), "z test of one proportion")
  }
  # The corrected z test of two proportions still has no companion.
  e5 <- light_spec("E5")
  e5$target_test$method <- "z_test_corrected"
  expect_false(isTRUE(bayes_companion_applies(tree, "E5", e5, list(goal_type = "sample_size"))))
})

test_that("clustered yes/no outcomes show Known difference 16 (powertools' factor 1.2), scores and group treatment don't", {
  spec <- function(template, metric, method = "logistic_mixed") list(template = template, population = list(metric = metric), target_test = list(method = method))
  for (tpl in c("cluster_randomised", "multisite")) {
    expect_match(known_differences_for(forms, "E34", spec(tpl, "proportion")), "multiplies the variance of the log odds ratio by 1.2", fixed = TRUE)
    expect_length(known_differences_for(forms, "E34", spec(tpl, "standardised")), 0)
    # The glmer() simulation has no such factor.
    expect_length(known_differences_for(forms, "E34", spec(tpl, "proportion", "glmer_simulation")), 0)
  }
  expect_length(known_differences_for(forms, "E34", spec("group_treatment", "proportion")), 0)
  expect_true(nzchar(forms$known_differences_methods[["16"]]))
})

test_that("the three-way interaction shows Known difference 17 (fixed-model formula above simulation)", {
  expect_match(known_differences_for(forms, "E31", list(template = "three_way")), "about 900 were needed", fixed = TRUE)
  expect_true(nzchar(forms$known_differences_methods[["17"]]))
})

test_that("mediation shows departures 6 and 8, parallel mediators 7, and the interaction Known difference 1", {
  for (ep in c("E10", "E11", "E12", "E13", "E14", "E40", "E16")) {
    shown <- departures_for(forms, ep, light_spec(ep))
    expect_true(any(grepl("lavaan (maximum likelihood)", shown, fixed = TRUE)), info = ep) # Departure 6
    expect_true(any(grepl("Boos and Zhang", shown, fixed = TRUE)), info = ep)              # Departure 8
    expect_equal(any(grepl("residuals correlate", shown, fixed = TRUE)), ep %in% c("E11", "E40"), info = ep) # Departure 7
    expect_length(known_differences_for(forms, ep), 0)
  }
  expect_match(known_differences_for(forms, "E9"), "predictors drawn afresh", fixed = TRUE)
  # The smallest detectable effect has its own wording: it uses the formula.
  expect_match(known_differences_for(forms, "E9", list(goal = list(type = "sensitivity"))), "comes from InteractionPoweR's fixed-model formula", fixed = TRUE)
  expect_length(known_differences_for(forms, "E1"), 0)
  # Every departure and known difference a form names has its text.
  for (ep in names(forms$forms)) {
    expect_true(all(unlist(forms$forms[[ep]]$departures) %in% names(forms$departures)), info = ep)
    expect_true(all(unlist(forms$forms[[ep]]$known_differences) %in% names(forms$known_differences)), info = ep)
  }
})

test_that("an engine error is shown in plain English, without a stack trace", {
  calc <- run_calculation(list(), run = function(spec) stop(structure(class = c("powerkit_error", "error", "condition"), list(message = "Plain message.", call = NULL))), seed = 1L)
  html <- as.character(result_panel_ui(tree, forms, "E1", list(), list(), calc))
  expect_match(html, "Plain message.", fixed = TRUE)
  calc <- run_calculation(list(), run = function(spec) stop("internal detail"), seed = 1L)
  expect_no_match(calc$message, "internal detail", fixed = TRUE)
  expect_identical(run_calculation(list(), run = NULL)$status, "error")
})

# E10-E14 ------------------------------------------------------------------------

# A mediation spec small enough for a test: few replications and Monte Carlo
# draws.
tiny_long_spec <- function(ep, goal = list(type = "power", n = 60L)) {
  spec <- light_spec(ep, goal)
  spec$options$ci_draws <- 100L
  spec$options$seed <- 7L
  spec
}

test_that("the preview uses the recorded seed and few replications, and equals run_spec()", {
  skip_without_run()
  skip_on_cran()
  spec <- tiny_long_spec("E10")
  spec$options$nrep <- 1000L
  pspec <- preview_spec(spec, preview_nrep(forms))
  expect_identical(pspec$options$nrep, 100L)
  expect_identical(pspec$options$seed, 7L)
  expect_identical(pspec$options$ci_draws, 100L)
  job <- start_background_calculation(pspec, seed = 1L, engine_dir = file.path(repo_dir, "engine"))
  job$wait(240000)
  calc <- collect_background_calculation(job)
  expect_identical(calc$status, "ok")
  direct <- quiet_run(pspec)
  expect_equal(calc$result$curve, direct$curve)
  expect_identical(calc$result$provenance$seed, 7L)
  # Shown as a range from the engine, never as a single number.
  interval <- engine_function("power_interval", file.path(repo_dir, "engine"))
  range <- preview_range(calc$result, interval)
  expect_equal(range, interval(direct))
  sentence <- preview_sentence(range, 100L)
  expect_match(sentence, sprintf("Rough preview from 100 simulations: power is likely between %s and %s. Don't report this; run the full analysis.", percent(range[["lower"]]), percent(range[["upper"]])), fixed = TRUE)
  # E10 power: the full run is offered, with the wait stated, and the preview
  # itself has no downloads.
  html <- as.character(preview_panel_ui(forms, "E10", calc, spec, range))
  expect_match(html, "Rough preview (not a result)", fixed = TRUE)
  expect_match(html, sprintf("Run the full analysis (%s)", duration_text(full_seconds(forms, "E10", "power"))), fixed = TRUE)
  expect_match(html, "runs 1,000 simulations", fixed = TRUE)
  expect_no_match(html, "download_script|download_citations|download_run_script")
})

test_that("a required N goes straight to the R script; moderated mediation's preview offers it too", {
  for (ep in c("E10", "E13")) {
    spec <- light_spec(ep, list(type = "sample_size", power = 0.8))
    spec$options$seed <- 3L
    html <- as.character(no_preview_ui(forms, ep, spec))
    expect_match(html, "There is no rough preview for a required sample size", fixed = TRUE, label = ep)
    expect_match(html, "Download R script to run the full analysis on your computer", fixed = TRUE, label = ep)
    expect_match(html, htmltools::htmlEscape(script_run_time(forms, ep, "sample_size")), fixed = TRUE, label = ep)
    expect_match(html, "same spec and seed (3)", fixed = TRUE, label = ep)
    expect_match(html, "remotes::install_github", fixed = TRUE, label = ep)
    expect_no_match(html, "Rough preview|full_run", label = ep)
  }
  calc <- list(status = "ok", notes = character(), result = list(
    goal_type = "power", curve = data.frame(n = 120, power = 0.5, mcse = 0.05),
    provenance = list(nrep = 100L, seed = 1L)))
  html <- as.character(preview_panel_ui(forms, "E13", calc, light_spec("E13", list(type = "power", n = 120L)), c(lower = 0.4, upper = 0.6)))
  expect_match(html, "Rough preview from 100 simulations: power is likely between 40% and 60%", fixed = TRUE)
  expect_match(html, "Download R script to run the full analysis on your computer", fixed = TRUE)
  expect_match(html, htmltools::htmlEscape(script_run_time(forms, "E13", "power")), fixed = TRUE)
  expect_no_match(html, "full_run", fixed = TRUE)
  # A failed preview gives a plain-English message.
  html <- as.character(preview_panel_ui(forms, "E10", list(status = "error", message = "Something plain."), list(), NULL))
  expect_match(html, "The preview didn&#39;t finish|The preview didn't finish")
})

test_that("E10's full run in the background equals run_spec() with the same spec and seed", {
  skip_without_run()
  skip_on_cran()
  spec <- tiny_long_spec("E10")
  job <- start_background_calculation(spec, seed = 1L, engine_dir = file.path(repo_dir, "engine"))
  job$wait(240000)
  calc <- collect_background_calculation(job)
  expect_identical(calc$status, "ok")
  direct <- quiet_run(spec)
  expect_equal(calc$result$curve, direct$curve)
  expect_identical(calc$result$provenance$spec_hash, direct$provenance$spec_hash)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
})

test_that("the downloaded R script runs the full analysis and reproduces run_spec()", {
  skip_without_run()
  skip_on_cran()
  run_script <- engine_function("export_run_script", file.path(repo_dir, "engine"))
  spec <- tiny_long_spec("E13")
  text <- run_script(spec, run_time = script_run_time(forms, "E13", "power"))
  expect_match(text, script_run_time(forms, "E13", "power"), fixed = TRUE)
  # Run it in a fresh R session, on the engine's source where powerkit isn't
  # installed.
  if (length(find.package("powerkit", lib.loc = .libPaths(), quiet = TRUE)) == 0) {
    text <- sub("library(powerkit)", sprintf("pkgload::load_all(%s, quiet = TRUE, export_all = FALSE, helpers = FALSE)",
      encodeString(file.path(repo_dir, "engine"), quote = "\"")), text, fixed = TRUE)
  }
  dir <- tempfile("run-script-")
  dir.create(dir)
  on.exit(unlink(dir, recursive = TRUE))
  writeLines(text, file.path(dir, "run.R"))
  out <- withr::with_dir(dir, withr::with_envvar(
    c(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep), RENV_CONFIG_AUTOLOADER_ENABLED = "false"),
    suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "run.R"), stdout = TRUE, stderr = TRUE))
  ))
  expect_true(file.exists(file.path(dir, "powerkit-result.rds")), info = paste(tail(out, 15), collapse = "\n"))
  saved <- readRDS(file.path(dir, "powerkit-result.rds"))
  direct <- quiet_run(spec)
  expect_equal(saved$curve, direct$curve)
  expect_identical(saved$provenance$spec_hash, direct$provenance$spec_hash)
  expect_true(file.exists(file.path(dir, "powerkit-reproduce.R")))
})

test_that("waits are stated in seconds or minutes", {
  expect_identical(duration_text(75), "about 75 seconds")
  expect_identical(duration_text(734), "about 12 minutes")
  expect_identical(progress_text(130, 734), "Running for 2 minutes. This usually takes about 12 minutes.")
  expect_identical(progress_text(1, 734), "Running for 1 second. This usually takes about 12 minutes.")
  html <- as.character(calculating_background_ui(734, "Running the full analysis (1,000 simulations)\u2026"))
  expect_match(html, "Running the full analysis (1,000 simulations)", fixed = TRUE)
  expect_match(html, "This takes about 12 minutes on a recent computer", fixed = TRUE)
})

test_that("with attrition, the result shows the number analysed and the number to recruit", {
  skip_without_run()
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$options$nrep <- NULL
  spec$options$attrition <- 0.1
  calc <- run_calculation(spec, run, seed = 3L)
  r <- calc$result$recruitment
  n <- calc$result$n_required$n
  expect_equal(r$n_analysed, n)
  expect_equal(r$n_recruit, 2 * ceiling(n / 2 / 0.9 - 1e-9))
  lines <- recruitment_lines(calc$result, calc$spec)
  expect_identical(lines[["analysed"]], sprintf("Analysed: %s participants (%s per group).", n, n / 2))
  expect_match(lines[["recruit"]], sprintf("To recruit: %s participants (%s per group), allowing for 10%% attrition", r$n_recruit, r$n_recruit / 2), fixed = TRUE)
  expect_match(lines[["caveat"]], "common but crude heuristic", fixed = TRUE)
  expect_match(lines[["caveat"]], "doi:10.1002/ijop.70017", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E2", form_fields(form_groups(forms, "E2")), form_examples[["E2"]], calc))
  expect_match(html, "To recruit:", fixed = TRUE)
  expect_match(script(calc$spec, calc$result), "n_recruit <- sum(groups_recruit)", fixed = TRUE)

  # No attrition: nothing about recruiting.
  spec$options$attrition <- NULL
  calc <- run_calculation(spec, run, seed = 3L)
  expect_null(recruitment_lines(calc$result))
  html <- as.character(result_panel_ui(tree, forms, "E2", form_fields(form_groups(forms, "E2")), form_examples[["E2"]], calc))
  expect_no_match(html, "To recruit:", fixed = TRUE)
})

test_that("the smallest detectable effect for a basic test, with no effect size given", {
  fields <- form_fields(form_groups(forms, "E2"))
  values <- form_examples[["E2"]]
  values$method <- "student_t"; values$goal <- "sensitivity"; values$n <- "128"; values$power <- "0.8"; values$d <- ""
  calc <- run_calculation(build_spec(forms, "E2", fields, values), seed = forms$default_seed)
  expect_equal(calc$status, "ok")
  expect_equal(calc$result$sensitivity$effect, pwr::pwr.t.test(n = 64, d = NULL, power = 0.8)$d)
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, "the smallest effect you could detect with 80% power", fixed = TRUE)
  expect_match(html, "is d = 0.499. The effect: Cohen's d", fixed = TRUE)
})

test_that("the range of sample sizes shows the smallest effect at 80% and 95% power", {
  fields <- form_fields(form_groups(forms, "E4"))
  values <- form_examples[["E4"]]
  values$just_type <- "none"; values$just_source <- ""; values$r <- ""; values$goal <- "sensitivity_curve"; values$n_max <- "160"
  calc <- run_sensitivity_curve(build_spec(forms, "E4", fields, values), seed = forms$default_seed)
  expect_equal(calc$status, "ok")
  tab <- calc$curve_table
  expect_equal(tab$n, c(20, 40, 60, 80, 100, 120, 140, 160))
  # The exact method (pwrss) has the target power at the correlation found.
  expect_equal(pwrss::power.exact.onecor(rho = tab$power_80[8], n = 160, alpha = 0.05, verbose = 0)$power, 0.8, tolerance = 1e-6)
  expect_true(all(tab$power_95 > tab$power_80))
  expect_true(all(diff(tab$power_80) < 0))
  html <- as.character(result_panel_ui(tree, forms, "E4", fields, values, calc))
  expect_match(html, "The smallest effect you could detect at each sample size", fixed = TRUE)
  # No reasoning written: saving and exporting still work (11 November 2026).
  expect_match(html, "download_project", fixed = TRUE)
  values$just_source <- "No earlier study measures this; the pool is fixed at 160."
  html <- as.character(result_panel_ui(tree, forms, "E4", fields, values, calc))
  expect_match(html, "download_project", fixed = TRUE)
})

test_that("two proportions and chi-square give the range of sample sizes with no effect size", {
  fields <- form_fields(form_groups(forms, "E6"))
  values <- modifyList(form_examples[["E6"]], list(just_type = "none", probabilities = "", goal = "sensitivity_curve", n_max = "160"))
  calc <- run_sensitivity_curve(build_spec(forms, "E6", fields, values), seed = forms$default_seed)
  expect_equal(calc$status, "ok")
  df <- (length(parse_levels(values$X_levels)) - 1) * (length(parse_levels(values$Y_levels)) - 1)
  expect_equal(calc$curve_table$power_80[8], pwr::pwr.chisq.test(N = 160, w = NULL, df = df, power = 0.8)$w)
  expect_match(as.character(result_panel_ui(tree, forms, "E6", fields, values, calc)), "Smallest w, 80% power", fixed = TRUE)

  fields <- form_fields(form_groups(forms, "E5"))
  values <- modifyList(form_examples[["E5"]], list(just_type = "none", p2 = "", goal = "sensitivity_curve", n_max = "400"))
  calc <- run_sensitivity_curve(build_spec(forms, "E5", fields, values), seed = forms$default_seed)
  expect_equal(calc$status, "ok")
  tab <- calc$curve_table
  expect_true(all(tab$power_80 > as.numeric(values$p1)))
  expect_true(all(diff(tab$power_80) < 0))
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, values, calc))
  expect_match(html, "Group 2's proportion, 80% power", fixed = TRUE)
  expect_match(html, "Group 2's proportion needed (group 1's kept at 0.6). Larger samples can detect smaller differences", fixed = TRUE)
})

test_that("an effect size from one earlier study gets a short warning", {
  expect_match(source_note(list(just_type = "prior_study")), "BUCSS", fixed = TRUE)
  expect_null(source_note(list(just_type = "meta_analysis")))
})

# Screen D: plain reading, the .80/.95 line, and no verdict words ------------

test_that("the result reads in plain words, shows 80% and 95% side by side, the reasoning and what power can't tell you", {
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.9))
  spec$target_test$method <- "student_t"
  values <- form_examples[["E2"]]
  values$just_source <- "Smallest difference our clinic would act on."
  calc <- run_calculation(spec, seed = forms$default_seed)
  calc$cost_line <- cost_line(calc$spec, calc$result, seed = forms$default_seed)
  n80 <- 2 * ceiling(pwr::pwr.t.test(d = 0.4, power = 0.8)$n)
  n95 <- 2 * ceiling(pwr::pwr.t.test(d = 0.4, power = 0.95)$n)
  expect_match(calc$cost_line, sprintf("80%% power needs %s participants", n80), fixed = TRUE)
  expect_match(calc$cost_line, sprintf("95%% power needs %s", n95), fixed = TRUE)
  expect_match(calc$cost_line, sprintf("90%% power needs %s", 2 * ceiling(pwr::pwr.t.test(d = 0.4, power = 0.9)$n)), fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E2", form_fields(form_groups(forms, "E2")), values, calc))
  expect_match(html, "about 9 in 10 studies like this would get a significant result", fixed = TRUE)
  expect_match(html, "Your reasoning: “Smallest difference our clinic would act on.”", fixed = TRUE)
  expect_match(html, "says nothing about whether your measures are valid", fixed = TRUE)
})

test_that("no output template uses a verdict word", {
  # The new design (docs/decisions.md, 18 October 2026, decision 8): the
  # app describes a plan, it never grades it. User text is left out.
  verdict <- "\\b(justified|approved|adequate|adequately|sufficiently powered|sufficient power|well[- ]powered)\\b"
  templates <- c(
    plain_reading(0.8), power_limits, not_observed_power,
    source_note(list(just_type = "prior_study")),
    unlist(lapply(c("each", "any", "all"), function(cl) claim_result_note(list(claim = cl, n_tests = "3"), 0.05 / 3))),
    unlist(claim_notes()),
    unlist(forms$departures), unlist(forms$known_differences),
    vapply(c("smallest_effect_of_interest", "meta_analysis", "prior_study", "pilot_study", "none"),
      function(t) reasoning_line(list(just_type = t)), ""),
    unlist(forms$known_differences_methods)
  )
  for (ep in c("E1", "E4")) {
    for (goal in list(list(type = "sample_size", power = 0.8), list(type = "power", n = 60L), list(type = "sensitivity", n = 60L, power = 0.8))) {
      calc <- run_calculation(light_spec(ep, goal = goal), seed = forms$default_seed)
      templates <- c(templates, result_sentences(calc$spec, calc$result))
      for (jt in c("smallest_effect_of_interest", "none")) {
        v <- modifyList(form_examples[[ep]], list(just_type = jt, just_source = "x", claim = "any", n_tests = "2"))
        templates <- c(templates, writeup_text(forms$forms[[ep]], calc$spec, calc$result,
          form_fields(form_groups(forms, ep)), v, departures_for(forms, ep, calc$spec)))
      }
    }
  }
  hits <- templates[grepl(verdict, templates, ignore.case = TRUE, perl = TRUE)]
  expect_length(hits, 0)
})

test_that("the explore panel shows power by N for another effect size, without touching the plan", {
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$target_test$method <- "student_t"
  calc <- run_calculation(spec, seed = forms$default_seed)
  df <- explore_curve(calc$spec, calc$result, 0.6, seed = forms$default_seed)
  expect_equal(df$power[1], pwr::pwr.t.test(n = df$n[1] / 2, d = 0.6)$power)
  expect_true(all(diff(df$power) > 0))
  expect_equal(calc$spec$population$d, 0.4) # the plan is unchanged
  expect_match(as.character(explore_ui(calc$spec)), "The circle is your answer", fixed = TRUE)
  # Not offered for simulation or for designs other than the t-tests and the correlation.
  expect_null(explore_ui(light_spec("E7")))
  sim <- spec; sim$options$method <- "simulation"
  expect_null(explore_ui(sim))
})

# The write-up (methods paragraph; decided 18 October 2026) ----------------

test_that("the write-up states the test, alpha, power and its reason, the effect with the reasoning, N and the software", {
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$target_test$method <- "student_t"
  calc <- run_calculation(spec, seed = forms$default_seed)
  values <- modifyList(form_examples[["E2"]], list(just_source = "Smallest difference our clinic would act on.",
    power_reason = "the usual convention in our field."))
  fields <- form_fields(form_groups(forms, "E2"))
  w <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, values, departures_for(forms, "E2", calc$spec))
  n <- 2 * ceiling(pwr::pwr.t.test(d = 0.4, power = 0.8)$n)
  expect_match(w[["short"]], "An a priori power analysis was conducted for an independent-samples t-test (two-sided, \u03b1 = .05).", fixed = TRUE)
  expect_match(w[["short"]], "Cohen's d = 0.4", fixed = TRUE)
  expect_match(w[["short"]], "\u201cSmallest difference our clinic would act on.\u201d For a target", fixed = TRUE)
  expect_match(w[["short"]], "target power of 80%, chosen because the usual convention in our field,", fixed = TRUE)
  expect_match(w[["short"]], sprintf("%s participants are needed in total (%s per group)", n, n / 2), fixed = TRUE)
  expect_match(w[["short"]], sprintf("pwr (version %s", calc$result$provenance$packages[["pwr"]]), fixed = TRUE)
  expect_no_match(w[["short"]], "supplement|depart", ignore.case = TRUE)
  # Using pwr's formula is not a departure (Departure 9, retired), and the
  # evidence record is not part of the paragraph; powerkit is named as a
  # prototype until 1.0.
  expect_no_match(w[["full"]], "Where these methods differ from common defaults", fixed = TRUE)
  expect_no_match(w[["full"]], "Evidence registry|SHA-256|Software agreement")
  expect_match(w[["full"]], "a prototype in development whose results are not yet fully validated", fixed = TRUE)
  expect_match(w[["full"]], calc$result$provenance$spec_hash, fixed = TRUE)
  expect_no_match(paste(w, collapse = " "), "noncentrality|critical value", ignore.case = TRUE)
})

test_that("the write-up says when no reasoning was recorded, and words the fixed-N route and the claim", {
  spec <- light_spec("E4", goal = list(type = "sensitivity", n = 80L, power = 0.8))
  spec$target_test$alpha <- 0.025 # build_spec() divides alpha for "any of 2"
  calc <- run_calculation(spec, seed = forms$default_seed)
  fields <- form_fields(form_groups(forms, "E4"))
  values <- modifyList(form_examples[["E4"]], list(just_type = "none", situation = "fixed", claim = "any", n_tests = "2"))
  values$just_source <- ""
  bare <- writeup_text(forms$forms$E4, calc$spec, calc$result, fields, values)
  expect_match(bare[["short"]], "[Give the reasoning behind this choice.]", fixed = TRUE)
  expect_false(any(grepl("no reason recorded]]", bare, fixed = TRUE)))
  values$just_source <- "Our participant pool has 80 students a year."
  w <- writeup_text(forms$forms$E4, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "A sensitivity power analysis", fixed = TRUE)
  expect_match(w[["short"]], "fixed by resource constraints at 80 participants", fixed = TRUE)
  expect_match(w[["short"]], sprintf("r = %s", format(round(calc$result$sensitivity$effect, 3), nsmall = 2)), fixed = TRUE)
  expect_match(w[["short"]], "No effect size was chosen in advance", fixed = TRUE)
  expect_match(w[["short"]], "alpha divided by 2 (Bonferroni's level), giving \u03b1 = .025", fixed = TRUE)
})

test_that("the write-up gives the reasons for a changed alpha or a one-sided test", {
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$target_test$method <- "student_t"
  spec$target_test$alpha <- 0.01
  spec$target_test$alternative <- "greater"
  calc <- run_calculation(spec, seed = forms$default_seed)
  fields <- form_fields(form_groups(forms, "E2"))
  values <- modifyList(form_examples[["E2"]], list(just_source = "Smallest difference our clinic would act on.",
    alpha = "0.01", alpha_reason = "this is a new claim.", alternative = "greater",
    alternative_reason = "the hypothesis predicts that training raises scores"))
  w <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "(one-sided, effect positive, α = .01). The significance level of .01 was chosen because this is a new claim. A one-sided test was used because the hypothesis predicts that training raises scores.", fixed = TRUE)
  # A reason for the usual level is kept (8 November 2026: the level is
  # chosen on every card); a two-sided test needs none, even with old text
  # in its box; with no reason, no sentence.
  values <- modifyList(values, list(alpha = "0.05", alternative = "two_sided"))
  expect_identical(writeup_choices(fields, values), "The significance level of .05 was chosen because this is a new claim.")
  values$alpha_reason <- NULL
  expect_length(writeup_choices(fields, values), 0)
})

test_that("the regression interaction's write-up carries the known difference's sentence", {
  expect_match(forms$known_differences_methods[["1"]], "drawing the predictors afresh", fixed = TRUE)
  expect_match(forms$known_differences_methods[["1"]], "does not establish a universal difference", fixed = TRUE)
  expect_equal(names(forms$known_differences_methods), names(forms$known_differences))
  for (ep in names(forms$forms)) expect_true(nzchar(forms$forms[[ep]]$methods_name %||% ""), label = ep)
})

test_that("the designs added later get a write-up with short effect names and their known difference", {
  skip_without_run()
  for (ep in c("E18", "E19", "E20", "E21", "E23", "E24", "E25", "E26", "E27", "E28", "E34", "E36", "E48", "E49", "E51", "E52", "E53", "E54", "E55", "E56")) {
    spec <- build_spec(forms, ep, form_fields(form_groups(forms, ep)), form_examples[[ep]])
    calc <- run_calculation(spec, run, seed = 1L)
    fields <- form_fields(form_groups(forms, ep))
    values <- modifyList(form_examples[[ep]], list(just_source = "A pilot study."))
    known <- vapply(unlist(forms$forms[[ep]]$known_differences), function(k) forms$known_differences_methods[[k]], character(1))
    w <- writeup_text(forms$forms[[ep]], calc$spec, calc$result, fields, values, known_methods = known)
    expect_match(w[["short"]], sub("\\)$", "", forms$forms[[ep]]$methods_name), fixed = TRUE, label = ep)
    expect_no_match(w[["short"]], "(0 to 1", fixed = TRUE, label = ep)
    if (ep %in% c("E25", "E26")) expect_match(w[["short"]], "exact test of counts", fixed = TRUE, label = ep)
    if (ep %in% c("E18", "E20", "E21", "E23", "E24", "E54", "E55", "E56")) expect_no_match(w[["short"]], "sided", fixed = TRUE, label = ep) # F tests have no sides
  }
})

test_that("one-way ANOVA, regression, one proportion and McNemar run on the engine, with their notes", {
  skip_without_run()
  calc <- run_calculation(light_spec("E18"), run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Superpower")
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], "(16 per group)", fixed = TRUE)
  spec <- build_spec(forms, "E26", form_fields(form_groups(forms, "E26")), form_examples$E26)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.exact.mcnemar")
  # G*Power's exact option gives 129 for these values (test-backend-wave2.R).
  expect_equal(calc$result$n_required$n, 129)
  html <- as.character(result_panel_ui(tree, forms, "E26", form_fields(form_groups(forms, "E26")), form_examples$E26, calc))
  expect_match(html, "exact tests of counts", fixed = TRUE)           # Known difference 2
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  expect_match(html, "pwrss's formula, pwrss::power.exact.mcnemar(), no simulation", fixed = TRUE)
  # E24's F tests with measured predictors are powerkit's formula in base R
  # (Departure 39); set predictors stay on pwrss.
  for (ep in c("E24", "E25")) {
    calc <- run_calculation(light_spec(ep), run, seed = 1L)
    expect_identical(calc$result$provenance$backend, if (ep == "E24") "stats" else "pwrss", label = ep)
  }
  # One-way ANCOVA, on pwrss's Shieh method.
  calc <- run_calculation(light_spec("E23"), run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.ancova.shieh")
  # Two-way ANCOVA, from the same screen with two factors.
  fields <- form_fields(form_groups(forms, "E23"))
  expect_equal(form_problems(fields, form_example_ancova_two), character())
  spec <- build_spec(forms, "E23", fields, form_example_ancova_two)
  expect_identical(spec$template, "factorial_ancova")
  expect_identical(spec$variables$B$type, "between_factor")
  expect_identical(spec$target_test$effect, "interaction")
  spec$goal <- list(type = "power", n = 120L)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.ancova.shieh")
  expect_true(all(calc$result$check_run$ok))
  # Welch's t-test by formula, if chosen.
  values <- c(form_examples$E2, list(welch_method = "exact"))
  spec <- build_spec(forms, "E2", form_fields(form_groups(forms, "E2")), values)
  spec$goal <- list(type = "power", n = 48L)
  expect_identical(run_calculation(spec, run, seed = 1L)$result$provenance$backend_function, "pwrss::power.t.welch")
})

test_that("E39's screen plans a mediator in ordered categories with lavaan's latent-response model", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E39"))
  values <- form_example_ordinal_mediator
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E39", fields, values)
  expect_identical(spec$template, "ordinal_mediator")
  expect_identical(spec$variables$M$type, "categorical")
  expect_identical(spec$population$metric, "latent_response")
  expect_equal(unlist(spec$population$m_probabilities), c(0.3, 0.3, 0.25, 0.15))
  expect_null(spec$population$m_odds_ratio)
  # The yes/no mediator's inputs are hidden, and a yes/no outcome asks for its rate.
  shown <- function(v) vapply(fields, function(f) field_applies(f, v), logical(1))
  ids <- vapply(fields, `[[`, character(1), "id")
  expect_false(any(shown(values)[ids %in% c("binm_m_baseline", "binm_m_or", "binm_b", "M_levels")]))
  expect_true(shown(modifyList(values, list(binm_y = "binary")))[ids == "ordm_y_baseline"])
  expect_false(shown(modifyList(values, list(binm_y = "binary")))[ids == "binm_y_baseline"])
  spec$goal <- list(type = "power", n = 200L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  html <- as.character(result_panel_ui(tree, forms, "E39", fields, values, calc))
  expect_match(html, "mediator in 4 ordered categories", fixed = TRUE)
  expect_match(html, "latent-response model", fixed = TRUE)
})

test_that("the rank tests (E1, E2, E3 and E18's test version) are simulated with Spower, with their own notes", {
  skip_without_run()
  for (ep in names(form_examples_rank)) {
    fields <- form_fields(form_groups(forms, ep))
    values <- form_examples_rank[[ep]]
    expect_equal(form_problems(fields, values), character(), info = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_identical(spec$population$score_shape, values$score_shape, info = ep)
    expect_null(spec$options$method, info = ep)
    spec$goal <- list(type = "power", n = 60L)
    spec$options$nrep <- 100L
    calc <- run_calculation(spec, run, seed = 1L)
    expect_identical(calc$result$provenance$backend, "Spower", info = ep)
    expect_true(all(calc$result$check_run$ok), info = ep)
    html <- as.character(result_panel_ui(tree, forms, ep, fields, values, calc))
    expect_match(html, "Powerkit simulates the rank test itself", fixed = TRUE, info = ep) # Known difference 5
    expect_no_match(html, "Calculated with a formula", fixed = TRUE, info = ep)          # Departure 9
    expect_no_match(html, "exact dataset is built", fixed = TRUE, info = ep)              # Departure 3
    expect_null(explore_effect(calc$spec))
    w <- writeup_text(forms$forms[[ep]], calc$spec, calc$result, fields, values)
    expect_match(w[["short"]], "simulated assuming", fixed = TRUE, info = ep)
  }
  # The t-test and ANOVA have no shape question, and no Known difference 5.
  for (ep in names(form_examples_rank)) {
    spec <- build_spec(forms, ep, form_fields(form_groups(forms, ep)), form_examples[[ep]])
    expect_null(spec$population$score_shape, info = ep)
    expect_length(known_difference_keys(forms, ep, spec), 0)
  }
  # The signed-rank screens offer no skewed shape (the test assumes symmetry).
  shape <- Filter(function(f) identical(f$id, "score_shape"), form_fields(form_groups(forms, "E1")))[[1]]
  expect_false("skewed" %in% names(shape$choices))
})

test_that("Welch's F (E18's test version) is worked out by formula, or simulated with Spower on request, from each group's SD", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(test_version = "welch_f", welch_sd_input = "separate", sds = "4, 6, 9", sd = NULL, method = NULL))
  expect_equal(form_problems(fields, values), character())
  formula <- build_spec(forms, "E18", fields, values)
  expect_false(identical(formula$options$method, "simulation"))
  formula$goal <- list(type = "power", n = 60L)
  by_formula <- run_calculation(formula, run, seed = 1L)
  expect_match(by_formula$result$provenance$backend_function, "Levy's noncentral F approximation", fixed = TRUE)
  expect_false(runs_in_background(forms, "E18", formula))
  expect_match(as.character(result_panel_ui(tree, forms, "E18", fields, values, by_formula)), "Jan", fixed = TRUE)
  values$welch_f_method <- "simulation"
  spec <- build_spec(forms, "E18", fields, values)
  expect_equal(unlist(spec$population$sds), c(4, 6, 9))
  expect_null(spec$population[["sd"]])
  expect_identical(spec$options$method, "simulation")
  spec$goal <- list(type = "power", n = 60L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "Spower::Spower(Spower::p_anova.test(var.equal = FALSE))")
  expect_true(all(calc$result$check_run$ok))
  html <- as.character(result_panel_ui(tree, forms, "E18", fields, values, calc))
  expect_no_match(html, "exact dataset is built", fixed = TRUE) # Departure 3
  w <- writeup_text(forms$forms$E18, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "Welch's one-way ANOVA", fixed = TRUE)
  # Each group's SD is asked only for Welch's F; the F test keeps one SD.
  sds <- Filter(function(f) identical(f$id, "sds"), fields)[[1]]
  expect_false(field_applies(sds, form_examples$E18))
})

test_that("Welch's F is the one-way ANOVA's default, shown as a departure, with one SD unless the spreads differ", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E18"))
  test_version <- Filter(function(f) identical(f$id, "test_version"), fields)[[1]]
  expect_identical(test_version$default, "welch_f")
  expect_match(test_version$default_source, "Delacre, Leys, Mora and Lakens (2019)", fixed = TRUE)
  expect_identical(names(test_version$choices)[1], "welch_f")
  # One SD for every group by default, so means in SD units work too.
  values <- modifyList(form_examples$E18, list(test_version = "welch_f", welch_sd_input = "common", metric = "standardised",
    means = "0, 0.2, 0.5", sd = "1", method = NULL))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E18", fields, values)
  expect_null(spec$population$sds)
  spec$goal <- list(type = "power", n = 60L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_true("22" %in% names(departures_for(forms, "E18", calc$spec)))
  html <- as.character(result_panel_ui(tree, forms, "E18", fields, values, calc))
  expect_match(html, "Powerkit plans for Welch&#39;s F unless you choose the classical F test|Powerkit plans for Welch's F unless you choose the classical F test")
  # The classical F test: no departure.
  f_test <- build_spec(forms, "E18", fields, form_examples$E18)
  expect_false("22" %in% names(departures_for(forms, "E18", f_test)))
})

test_that("Welch's F's smallest detectable effect is worked out by formula, or simulated with its interval on the result and in the methods", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(test_version = "welch_f", welch_sd_input = "separate", sds = "4, 6, 9", sd = NULL, method = NULL))
  formula <- build_spec(forms, "E18", fields, values)
  formula$goal <- list(type = "sensitivity", n = 90L, power = 0.8)
  by_formula <- run_calculation(formula, run, seed = 1L)
  expect_false(isTRUE(by_formula$result$sensitivity$simulated))
  html <- as.character(result_panel_ui(tree, forms, "E18", fields, values, by_formula))
  expect_match(html, "until Welch&#39;s F reaches the target power, worked out by formula|until Welch's F reaches the target power, worked out by formula")
  expect_no_match(html, "the effect = ", fixed = TRUE)
  values$welch_f_method <- "simulation"
  spec <- build_spec(forms, "E18", fields, values)
  spec$goal <- list(type = "sensitivity", n = 90L, power = 0.8)
  spec$options$nrep <- 200L
  calc <- run_calculation(spec, run, seed = 1L)
  s <- calc$result$sensitivity
  expect_true(s$simulated)
  html <- as.character(result_panel_ui(tree, forms, "E18", fields, values, calc))
  expect_match(html, "(95% interval", fixed = TRUE)
  expect_match(html, "until the simulated power reaches the target", fixed = TRUE)
  w <- writeup_text(forms$forms$E18, calc$spec, calc$result, fields, values)
  expect_match(paste(w, collapse = " "), "95% simulation interval", fixed = TRUE)
})

test_that("equivalence for a correlation or two proportions (E36) runs TOSTER's z tests, planned by pwrss, in its own words", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E36"))
  expected <- list(
    tost_correlation = c("pwrss::power.z.test", "show that the true correlation lies inside", "r = \u00b10.2", "of a correlation"),
    tost_two_proportions = c("pwrss::power.z.twoprops", "show that the true difference lies inside", "p2 \u2212 p1 = \u00b10.1", "of two independent proportions")
  )
  for (name in names(expected)) {
    values <- tost_z_examples[[name]]
    expect_equal(form_problems(fields, values), character(), info = name)
    spec <- build_spec(forms, "E36", fields, values)
    expect_identical(spec$template, name)
    calc <- run_calculation(spec, run, seed = 1L)
    expect_identical(calc$result$provenance$backend_function, expected[[name]][1], info = name)
    words <- result_sentences(calc$spec, calc$result)
    expect_match(words[["headline"]], expected[[name]][2], fixed = TRUE, info = name)
    expect_match(words[["headline"]], expected[[name]][3], fixed = TRUE, info = name)
    w <- writeup_text(forms$forms$E36, calc$spec, calc$result, fields, values)
    expect_match(w[["short"]], expected[[name]][4], fixed = TRUE, info = name)
    # Departure 33 is shown, and stated in the methods text.
    departures <- departures_for(forms, "E36", calc$spec)
    expect_identical(names(departures), "33", info = name)
    w <- writeup_text(forms$forms$E36, calc$spec, calc$result, fields, values, departures)
    expect_match(w[["full"]], "power_z_cor() ignores the expected correlation", fixed = TRUE, info = name)
  }
  spec <- build_spec(forms, "E36", fields, form_examples$E36)
  expect_false("33" %in% names(departures_for(forms, "E36", spec)))
  # Two equal groups.
  spec <- build_spec(forms, "E36", fields, tost_z_examples$tost_two_proportions)
  result <- run_calculation(spec, run, seed = 1L)$result
  expect_match(result_sentences(spec, result)[["headline"]], sprintf("(%s per group)", result$n_required$n / 2), fixed = TRUE)
})

test_that("repeated measures with three or more conditions show the MANOVA approach beside the univariate F", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E54"))
  spec <- build_spec(forms, "E54", fields, form_examples$E54)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_false(is.null(calc$result$manova))
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "The MANOVA approach, which doesn't need sphericity, has", fixed = TRUE)
  w <- writeup_text(forms$forms$E54, calc$spec, calc$result, fields, form_examples$E54)
  expect_match(w[["full"]], "the MANOVA approach (Pillai's trace)", fixed = TRUE)
  # A between-participants design has no MANOVA sentence.
  spec <- build_spec(forms, "E18", form_fields(form_groups(forms, "E18")), form_examples$E18)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_no_match(result_sentences(calc$spec, calc$result)[["detail"]], "MANOVA", fixed = TRUE)
})

test_that("non-inferiority (E36) runs on pwrss's one-sided tests, worded for one direction", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E36"))
  expected <- list(noninf_independent = "pwrss::power.t.student", noninf_two_proportions = "pwrss::power.z.twoprops")
  for (name in names(expected)) {
    values <- noninf_examples[[name]]
    expect_equal(form_problems(fields, values), character(), info = name)
    spec <- build_spec(forms, "E36", fields, values)
    expect_identical(spec$template, name)
    expect_identical(spec$target_test$method, "non_inferiority")
    calc <- run_calculation(spec, run, seed = 1L)
    expect_identical(calc$result$provenance$backend_function, expected[[name]], info = name)
    words <- result_sentences(calc$spec, calc$result)
    expect_match(words[["headline"]], "no worse than the comparison by more than the margin", fixed = TRUE, info = name)
    expect_no_match(paste(words, collapse = " "), "equivalence bounds", fixed = TRUE)
    w <- writeup_text(forms$forms$E36, calc$spec, calc$result, fields, values)
    expect_match(w[["short"]], "a non-inferiority test (one-sided, against the margin)", fixed = TRUE, info = name)
  }
})

test_that("the tests of close and not-close fit (E37) run on WebPower and say what a significant result means", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E37"))
  close <- modifyList(form_examples$E37, list(fit_test = "chi_square_close_fit", rmsea = "0.08", rmsea_null = "0.05"))
  expect_length(form_problems(fields, close), 0)
  spec <- build_spec(forms, "E37", fields, close)
  expect_identical(spec$target_test$method, "chi_square_close_fit")
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "WebPower")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "the test of close fit (H0: RMSEA at most 0.05)", fixed = TRUE)
  expect_match(words[["detail"]], "MacCallum, Browne and Sugawara's (1996) test", fixed = TRUE)
  not_close <- modifyList(close, list(fit_test = "chi_square_not_close_fit", rmsea = "0.01"))
  spec <- build_spec(forms, "E37", fields, not_close)
  calc <- run_calculation(spec, run, seed = 1L)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "a significant result supports the model", fixed = TRUE)
  expect_no_match(paste(words, collapse = " "), "misfit you entered", fixed = TRUE)
  w <- writeup_text(forms$forms$E37, calc$spec, calc$result, fields, not_close)
  expect_match(w[["short"]], "test of not-close fit (MacCallum, Browne & Sugawara, 1996; H0: RMSEA ≥ 0.05)", fixed = TRUE)
  # Exact fit stays the default, and keeps no null RMSEA.
  spec <- build_spec(forms, "E37", fields, form_examples$E37)
  expect_identical(spec$target_test$method, "chi_square_exact_fit")
  expect_null(spec$population$rmsea_null)
})

test_that("measurement invariance over two occasions (E37) runs on semPower.powerLI()", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E37"))
  values <- sem_examples$occasions
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E37", fields, values)
  expect_null(spec$options$allocation_ratio)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "semPower::semPower.powerLI")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "equal loadings on the two occasions", fixed = TRUE)
  expect_match(words[["detail"]], "on two occasions (the factor correlating 0.6 between them)", fixed = TRUE)
})

test_that("measurement invariance across three groups, of two factors, and over three occasions (E37) is described as built", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E37"))
  values <- modifyList(sem_examples$invariance, list(mi_groups = "3", mi_factors = "2", mi_factor_correlation = "0.3", allocation_ratio = "1"))
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E37", fields, values)
  expect_equal(spec$population$n_groups, 3)
  expect_equal(spec$population$factors, 2)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "semPower::semPower.powerMI")
  expect_equal(calc$result$n_required$n %% 3, 0)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "equal loadings in the three groups", fixed = TRUE)
  expect_match(words[["detail"]], "two factors, each measured by 6 items and correlating 0.3", fixed = TRUE)
  expect_match(words[["detail"]], "in three groups of the same size, with 2 of the first factor's items loading 0.5 in the last group", fixed = TRUE)
  # Over three occasions.
  values <- modifyList(sem_examples$occasions, list(mi_occasions = "3"))
  spec <- build_spec(forms, "E37", fields, values)
  expect_null(spec$population$n_groups)
  calc <- run_calculation(spec, run, seed = 1L)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "equal loadings on the three occasions", fixed = TRUE)
  expect_match(words[["detail"]], "on three occasions (a factor correlating 0.6 between any two of them)", fixed = TRUE)
  # A factor correlation with one factor is refused in plain words.
  values <- modifyList(sem_examples$invariance, list(mi_factor_correlation = "0.3"))
  spec <- build_spec(forms, "E37", fields, values)
  expect_match(run_calculation(spec, run, seed = 1L)$message, "two or more factors", fixed = TRUE)
})

test_that("Spearman's and Kendall's correlations (E4) and the Pitman-Morgan test (E57) are simulated with Spower", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E4"))
  for (method in c("spearman", "kendall")) {
    values <- modifyList(form_examples$E4, list(method = method, score_shape = "normal"))
    expect_equal(form_problems(fields, values), character(), info = method)
    spec <- build_spec(forms, "E4", fields, values)
    expect_identical(spec$target_test$method, method)
    expect_null(spec$options$method)
    spec$goal <- list(type = "power", n = 60L)
    spec$options$nrep <- 100L
    calc <- run_calculation(spec, run, seed = 1L)
    expect_match(calc$result$provenance$backend_function, sprintf("method = \"%s\"", method), fixed = TRUE)
  }
  # The test version is Pearson's r unless chosen.
  calc_field <- Filter(function(f) identical(f$id, "calc_method"), fields)[[1]]
  expect_identical(calc_field$shown_if, list(field = "method", is = "pearson"))

  fields <- form_fields(form_groups(forms, "E57"))
  expect_equal(form_problems(fields, form_examples$E57), character())
  spec <- build_spec(forms, "E57", fields, form_examples$E57)
  spec$goal <- list(type = "power", n = 60L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_match(calc$result$provenance$backend_function, "Pitman-Morgan", fixed = TRUE)
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms$E57, calc$spec, calc$result, fields, form_examples$E57)
  expect_match(w[["short"]], "the Pitman-Morgan test of two paired variances", fixed = TRUE)
})

test_that("the trend tests (E64, E66) run one-sided with unequal groups, and their write-ups say so", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E64"))
  expect_equal(form_problems(fields, form_examples$E64), character())
  spec <- build_spec(forms, "E64", fields, form_examples$E64)
  expect_identical(spec$target_test$method, "jonckheere_terpstra")
  expect_identical(spec$target_test$alternative, "greater")
  expect_equal(as.numeric(unlist(spec$options$group_ratio)), c(1, 1, 2))
  spec$goal <- list(type = "power", n = 60L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_match(calc$result$provenance$backend_function, "jonckheereTest", fixed = TRUE)
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms$E64, calc$spec, calc$result, fields, form_examples$E64)
  expect_match(w[["short"]], "a Jonckheere-Terpstra test of a trend across groups in order (one-sided, a rising trend", fixed = TRUE)
  expect_match(test_text(calc$spec), "a one-sided test (a rising trend)", fixed = TRUE)

  fields <- form_fields(form_groups(forms, "E66"))
  values <- modifyList(form_examples$E66, list(group_ratio = "2, 1, 1, 2", alternative = "less", proportions = "0.35, 0.3, 0.25, 0.2"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E66", fields, values)
  expect_identical(spec$template, "proportion_trend")
  spec$goal <- list(type = "power", n = 396L)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_match(calc$result$provenance$backend_function, "prop.trend.test", fixed = TRUE)
  w <- writeup_text(forms$forms$E66, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "one-sided, a falling trend", fixed = TRUE)
  # Two-sided, equal groups: the example as given.
  spec <- build_spec(forms, "E66", fields, form_examples$E66)
  expect_null(spec$options$group_ratio)
  expect_identical(spec$target_test$alternative, "two_sided")
})

test_that("the Bayes factor t-tests (E1, E2 and E3's test version) run on bfpwr, with no alpha", {
  skip_without_run()
  for (ep in c("E1", "E2", "E3")) {
    fields <- form_fields(form_groups(forms, ep))
    values <- modifyList(form_examples[[ep]], list(method = "bayes_factor", evidence_threshold = "10", prior_scale = "0.707",
                                                   effect_sd = "0", just_source = "A meta-analysis.", alpha = NULL))
    expect_equal(form_problems(fields, values), character(), info = ep)
    # The significance level isn't asked for the Bayes factor version.
    alpha <- Filter(function(f) identical(f$id, "alpha"), fields)[[1]]
    expect_false(field_applies(alpha, values), info = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_null(spec$target_test$alpha, info = ep)
    expect_identical(spec$target_test$evidence_threshold, 10, info = ep)
    calc <- run_calculation(spec, run, seed = 1L)
    expect_identical(calc$result$provenance$backend, "bfpwr", info = ep)
    words <- result_sentences(calc$spec, calc$result)
    expect_match(words[["headline"]], "chance of evidence at the threshold", fixed = TRUE, info = ep)
    expect_match(words[["detail"]], "If there were no effect", fixed = TRUE, info = ep)
    html <- as.character(result_panel_ui(tree, forms, ep, fields, values, calc))
    expect_match(html, "treating the effect estimate as normally distributed", fixed = TRUE, info = ep) # Known difference 6
    expect_match(html, "plans for exactly the effect you entered", fixed = TRUE, info = ep)            # Departure 15
    expect_no_match(html, "Calculated with a formula", fixed = TRUE, info = ep)                        # Departure 9
    known <- vapply(known_difference_keys(forms, ep, calc$spec), function(k) forms$known_differences_methods[[k]], character(1))
    w <- writeup_text(forms$forms[[ep]], calc$spec, calc$result, fields, values, known_methods = known)
    expect_match(w[["short"]], "Bayes factor design analysis", fixed = TRUE, info = ep)
    expect_match(w[["short"]], "BF10 ≥ 10", fixed = TRUE, info = ep)
    expect_no_match(w[["short"]], "α", fixed = TRUE, info = ep)
    expect_no_match(w[["ethics"]], "NA", fixed = TRUE, info = ep)
    expect_match(w[["ethics"]], "evidence at the threshold", fixed = TRUE, info = ep)
  }
  # With uncertainty about the effect, Departure 15 (the default) doesn't apply.
  values <- modifyList(form_examples$E1, list(method = "bayes_factor", evidence_threshold = "10", prior_scale = "0.707", effect_sd = "0.1", alpha = NULL))
  spec <- build_spec(forms, "E1", form_fields(form_groups(forms, "E1")), values)
  expect_false("15" %in% names(departures_for(forms, "E1", spec)))
  # Other test versions keep alpha and have no Known difference 6.
  spec <- build_spec(forms, "E2", form_fields(form_groups(forms, "E2")), form_examples$E2)
  expect_false("6" %in% known_difference_keys(forms, "E2", spec))
  expect_false("15" %in% names(departures_for(forms, "E2", spec)))
})

test_that("the two-proportion Bayes factor version runs on BayesFactor, with JASP's sampling plan and its notes", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E5"))
  values <- modifyList(form_examples$E5, list(method = "bayes_factor", evidence_threshold = "10", prior_concentration = "1",
                                              p_sd = "0", just_source = "A meta-analysis.", alpha = NULL))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E5", fields, values)
  expect_null(spec$target_test$alpha)
  expect_identical(spec$target_test$prior_concentration, 1)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "BayesFactor")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "chance of evidence at the threshold", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, values, calc))
  expect_match(html, "plans for exactly the effect you entered", fixed = TRUE)        # Departure 15
  expect_match(html, "10,000 random draws", fixed = TRUE)                             # Known difference 13
  expect_no_match(html, "continuity correction")                                      # Departure 5 is the z test's
  known <- vapply(known_difference_keys(forms, "E5", calc$spec), function(k) forms$known_differences_methods[[k]], character(1))
  w <- writeup_text(forms$forms$E5, calc$spec, calc$result, fields, values, known_methods = known)
  expect_match(w[["short"]], "Bayes factor test of two proportions", fixed = TRUE)
  expect_match(w[["short"]], "an analysis prior of concentration 1", fixed = TRUE)
  expect_no_match(w[["short"]], "α", fixed = TRUE)
  expect_no_match(w[["ethics"]], "NA", fixed = TRUE)
  expect_false("13" %in% known_difference_keys(forms, "E5", build_spec(forms, "E5", fields, form_examples$E5)))
})

test_that("the one-way ANOVA's Bayes factor version runs on BayesFactor, with JASP's r scale", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(test_version = "bayes_factor", evidence_threshold = "10", prior_scale = "0.5",
                                               method = NULL, just_source = "A meta-analysis.", alpha = NULL))
  expect_equal(form_problems(fields, values), character())
  alpha <- Filter(function(f) identical(f$id, "alpha"), fields)[[1]]
  expect_false(field_applies(alpha, values))
  spec <- build_spec(forms, "E18", fields, values)
  expect_null(spec$target_test$alpha)
  expect_null(spec$options$method)
  expect_identical(spec$target_test$prior_scale, 0.5)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "BayesFactor")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "chance of evidence at the threshold", fixed = TRUE)
  expect_match(words[["detail"]], "If there were no effect", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E18", fields, values, calc))
  expect_no_match(html, "under the run's seed", fixed = TRUE)
  known <- vapply(known_difference_keys(forms, "E18", calc$spec), function(k) forms$known_differences_methods[[k]], character(1))
  w <- writeup_text(forms$forms$E18, calc$spec, calc$result, fields, values, known_methods = known)
  expect_match(w[["short"]], "Bayes factor one-way ANOVA", fixed = TRUE)
  expect_match(w[["short"]], "BF10 ≥ 10", fixed = TRUE)
  expect_no_match(w[["short"]], "α", fixed = TRUE)
  expect_no_match(w[["ethics"]], "NA", fixed = TRUE)
})

test_that("the chi-square card's Bayes factor version is simulated with JASP's sampling plan", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E6"))
  values <- modifyList(form_examples$E6, list(method = "bayes_factor", evidence_threshold = "10", sampling_plan = "rows_fixed",
                                              prior_concentration = "1", just_source = "A meta-analysis.", alpha = NULL,
                                              goal = "power", n = "150"))
  expect_equal(form_problems(fields, values), character())
  alpha <- Filter(function(f) identical(f$id, "alpha"), fields)[[1]]
  expect_false(field_applies(alpha, values))
  spec <- build_spec(forms, "E6", fields, values)
  expect_null(spec$target_test$alpha)
  expect_identical(spec$target_test$sampling_plan, "rows_fixed")
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "BayesFactor")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "chance of evidence at the threshold", fixed = TRUE)
  expect_match(words[["detail"]], "simulated studies with no association", fixed = TRUE)
  known <- vapply(known_difference_keys(forms, "E6", calc$spec), function(k) forms$known_differences_methods[[k]], character(1))
  w <- writeup_text(forms$forms$E6, calc$spec, calc$result, fields, values, known_methods = known)
  expect_match(w[["short"]], "Bayes factor test of association", fixed = TRUE)
  expect_match(w[["short"]], "BF10 ≥ 10", fixed = TRUE)
  expect_no_match(w[["short"]], "α", fixed = TRUE)
  expect_no_match(w[["ethics"]], "NA", fixed = TRUE)
})

test_that("the correlation's Bayes factor version runs on BayesFactor, with JASP's prior width and its notes", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E4"))
  values <- modifyList(form_examples$E4, list(method = "bayes_factor", evidence_threshold = "10", prior_width = "1",
                                              r_sd = "0", just_source = "A meta-analysis.", alpha = NULL))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E4", fields, values)
  expect_null(spec$target_test$alpha)
  expect_identical(spec$target_test$prior_width, 1)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "BayesFactor")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "chance of evidence at the threshold", fixed = TRUE)
  expect_match(words[["detail"]], "If there were no effect", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E4", fields, values, calc))
  expect_match(html, "default prior width is JASP", fixed = TRUE)                    # Known difference 12
  expect_match(html, "plans for exactly the effect you entered", fixed = TRUE)        # Departure 15
  expect_no_match(html, "Fisher&#39;s z|Fisher's z")                                 # Departure 10 is pwr's
  known <- vapply(known_difference_keys(forms, "E4", calc$spec), function(k) forms$known_differences_methods[[k]], character(1))
  w <- writeup_text(forms$forms$E4, calc$spec, calc$result, fields, values, known_methods = known)
  expect_match(w[["short"]], "Bayes factor test of Pearson's correlation", fixed = TRUE)
  expect_match(w[["short"]], "stretched beta prior of width 1", fixed = TRUE)
  expect_match(w[["short"]], "rho = 0 against rho != 0", fixed = TRUE)
  expect_no_match(w[["short"]], "α", fixed = TRUE)
  expect_no_match(w[["ethics"]], "NA", fixed = TRUE)
  # Pearson's r by formula has no Known difference 12.
  expect_false("12" %in% known_difference_keys(forms, "E4", build_spec(forms, "E4", fields, form_examples$E4)))
})

test_that("Fisher's exact test (E5's option) runs on pwrss, with its own notes", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E5"))
  values <- modifyList(form_examples$E5, list(method = "fisher_exact", p1 = "0.3", p2 = "0.6", just_source = "A pilot study."))
  calc <- run_calculation(build_spec(forms, "E5", fields, values), run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.exact.fisher")
  html <- as.character(result_panel_ui(tree, forms, "E5", fields, values, calc))
  expect_match(html, "Fisher's exact test are exact tests of counts", fixed = TRUE) # Known difference 2
  expect_no_match(html, "continuity correction", fixed = TRUE)                   # Departure 5 is the z test's
  expect_no_match(html, "pooled variance", fixed = TRUE)                         # so is Departure 11
  w <- writeup_text(forms$forms$E5, calc$spec, calc$result, fields, values,
    known_methods = vapply(known_difference_keys(forms, "E5", calc$spec), function(k) forms$known_differences_methods[[k]], character(1)))
  expect_match(w[["short"]], "Fisher's exact test of two proportions", fixed = TRUE)
  expect_match(w[["short"]], "exact test of counts", fixed = TRUE)
  # With the z test, Known difference 2 doesn't apply.
  z <- build_spec(forms, "E5", fields, form_examples$E5)
  expect_length(known_difference_keys(forms, "E5", z), 0)
})

test_that("two dependent correlations run on pwrss's unpooled Steiger test, with Departure 12, for either kind", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E51"))
  spec <- build_spec(forms, "E51", fields, form_examples$E51)
  expect_identical(spec$template, "overlapping_correlations")
  expect_identical(spec$variables$Z$type, "continuous")
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.z.twocors.steiger")
  html <- as.character(result_panel_ui(tree, forms, "E51", fields, form_examples$E51, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  expect_match(html, "139 and 875", fixed = TRUE)                          # Departure 12
  # The G*Power manual's example without a shared variable (28.3.1): 886.
  values <- c(list(comparison = "nonoverlapping_correlations", X1_label = "Stress at 14", Y1_label = "Sleep at 14",
    X2_label = "Stress at 16", Y2_label = "Sleep at 16", r_X1_Y1 = "0.1", r_X2_Y2 = "0.2", r_X1_X2 = "0.5",
    r_X1_Y2 = "0.4", r_Y1_X2 = "-0.4", r_Y1_Y2 = "0.8", alternative = "greater"), closing_ok)
  spec <- build_spec(forms, "E51", fields, values)
  expect_null(spec$variables$Z)
  expect_equal(run_calculation(spec, run, seed = 1L)$result$n_required$n, 886)
})

test_that("equivalence tests run on TOSTER for each comparison, with their own wording", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E36"))
  values <- modifyList(form_examples$E36, list(just_source = "The smallest difference teachers would act on."))
  spec <- build_spec(forms, "E36", fields, values)
  expect_identical(spec$template, "tost_independent")
  expect_identical(spec$variables$X$type, "binary")
  expect_null(spec$target_test$alternative)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "TOSTER::power_t_TOST")
  # TOSTER's own answer: 69.2 per group, rounded up to 70 (test-backend-toster.R).
  expect_equal(calc$result$n_required$n, 140)
  s <- result_sentences(calc$spec, calc$result)
  expect_match(s[["headline"]], "(70 per group)", fixed = TRUE)
  expect_match(s[["headline"]], "inside the equivalence bounds", fixed = TRUE)
  expect_match(s[["headline"]], "d = \u00b10.5", fixed = TRUE)
  expect_match(s[["detail"]], "TOSTER's formula, TOSTER::power_t_TOST(), no simulation", fixed = TRUE)
  # The plain reading is about showing equivalence, and fewer succeed
  # nearer a bound (not with a smaller effect).
  expect_match(s[["reading"]], "would show that the difference lies inside the equivalence bounds", fixed = TRUE)
  expect_match(s[["reading"]], "closer to a bound, fewer would", fixed = TRUE)
  expect_no_match(s[["reading"]], "significant result", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E36", fields, values, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  w <- writeup_text(forms$forms$E36, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "an equivalence test (two one-sided tests, TOST) of two independent groups (each one-sided test at \u03b1 = .05)", fixed = TRUE)
  expect_match(w[["short"]], "equivalence bound (\u00b1) = 0.5", fixed = TRUE)
  expect_no_match(w[["short"]], "two-sided", fixed = TRUE)
  expect_match(w[["ethics"]], "too small to matter", fixed = TRUE)
  # The same people measured twice, in the outcome's own units: the bound
  # is divided by the SD of the differences, as the effect is.
  paired <- modifyList(values, list(comparison = "tost_paired", effect_units = "raw", raw_bound = "25",
    raw_mean_1 = "450", raw_mean_2 = "455", raw_sd_kind = "difference", raw_sd_difference = "60", goal = "power", n = "80"))
  spec <- build_spec(forms, "E36", fields, paired)
  expect_identical(spec$template, "tost_paired")
  expect_identical(spec$variables$X$type, "within_factor")
  expect_null(spec$options$allocation_ratio)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_equal(calc$result$curve$power, TOSTER::power_t_TOST(n = 80, delta = 5, sd = 60, eqb = c(-25, 25), alpha = 0.05, type = "paired")$power)
  s <- result_sentences(calc$spec, calc$result)
  expect_match(s[["headline"]], "\u00b125 in your outcome's units (d_z = \u00b10.417)", fixed = TRUE)
  expect_match(s[["detail"]], "The equivalence bound of 25 is 0.417 in the same units.", fixed = TRUE)
  # One mean against a fixed value: no grouping variable.
  one <- modifyList(values, list(comparison = "tost_one_sample", d = "0.1", bound = "0.4", goal = "power", n = "120"))
  spec <- build_spec(forms, "E36", fields, one)
  expect_null(spec$variables$X)
  expect_identical(spec$target_test$effect, "mean")
  expect_equal(run_calculation(spec, run, seed = 1L)$result$curve$power,
    TOSTER::power_t_TOST(n = 120, delta = 0.1, sd = 1, eqb = c(-0.4, 0.4), alpha = 0.05, type = "one.sample")$power)
  # A difference outside the bounds is refused in plain words.
  outside <- build_spec(forms, "E36", fields, modifyList(values, list(d = "0.6")))
  expect_match(run_calculation(outside, run, seed = 1L)$message, "has to lie inside the bounds", fixed = TRUE)
})

test_that("a planned contrast runs on pwrss, and refuses weights that don't add up to 0", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E19"))
  spec <- build_spec(forms, "E19", fields, form_examples$E19)
  expect_equal(unlist(spec$target_test$weights), c(-3, -1, 1, 3))
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.t.test")
  expect_gt(calc$result$n_required$n, 0)
  html <- as.character(result_panel_ui(tree, forms, "E19", fields, form_examples$E19, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  # Weights that don't add up to 0 are refused in plain English.
  bad <- build_spec(forms, "E19", fields, modifyList(form_examples$E19, list(weights = "-1, 0, 0, 2")))
  expect_error(run(bad), "must add up to 0", fixed = TRUE)
})

test_that("Poisson regression runs on pwrss, with the exposure and a yes/no predictor", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E28"))
  calc <- run_calculation(build_spec(forms, "E28", fields, form_examples$E28), run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.z.poisson")
  n_one_year <- calc$result$n_required$n
  expect_gt(n_one_year, 0)
  html <- as.character(result_panel_ui(tree, forms, "E28", fields, form_examples$E28, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  # Following people for longer means more events, so fewer people.
  values <- modifyList(form_examples$E28, list(mean_exposure = "2"))
  calc <- run_calculation(build_spec(forms, "E28", fields, values), run, seed = 1L)
  expect_lt(calc$result$n_required$n, n_one_year)
  values <- modifyList(form_examples$E28, list(X_type = "binary", X_label = "Condition", X_level1 = "Control",
    X_level2 = "Peer support", x_prob = "0.5"))
  spec <- build_spec(forms, "E28", fields, values)
  expect_identical(spec$variables$X$type, "binary")
  expect_identical(run_calculation(spec, run, seed = 1L)$result$provenance$backend_function, "pwrss::power.z.poisson")
})

test_that("a cluster-randomised trial runs on powertools, with the groups and the design effect", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E34"))
  spec <- build_spec(forms, "E34", fields, form_examples$E34)
  expect_identical(spec$template, "cluster_randomised")
  expect_identical(spec$population$cluster_size, 20)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "powertools::crt.parallel.cont")
  n <- calc$result$n_required$n
  expect_equal(n %% 40, 0)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("(%s groups of 20, %s groups in each condition)", n / 20, n / 40), fixed = TRUE)
  expect_match(words[["detail"]], "The design effect is 1.95", fixed = TRUE)
  expect_match(words[["detail"]], "intraclass correlation 0.05", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E34", fields, form_examples$E34, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  values <- modifyList(form_examples$E34, list(just_source = "A pilot study."))
  w <- writeup_text(forms$forms$E34, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "the design effect is 1.95", fixed = TRUE)
  # A total that isn't a whole number of groups is refused in plain words.
  bad <- build_spec(forms, "E34", fields, modifyList(form_examples$E34, list(goal = "power", n = "410")))
  expect_error(run(bad), "whole number of groups of 20", fixed = TRUE)
})

test_that("a yes/no outcome in groups runs on powertools' .bin() functions from the same screen", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E34"))
  values <- modifyList(form_examples$E34, list(outcome_type = "proportion", p1 = "0.3", p2 = "0.45", sigma_u_groups = "0.3"))
  values$d <- NULL; values$icc <- NULL
  spec <- build_spec(forms, "E34", fields, values)
  expect_identical(spec$population$metric, "proportion")
  expect_identical(spec$variables$Y$type, "binary")
  expect_identical(spec$target_test$method, "logistic_mixed")
  expect_null(spec$population$d)
  expect_null(spec$population$cluster_size_sd)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "powertools::crt.parallel.bin")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "SD of 0.3 on the log-odds scale", fixed = TRUE)
  w <- writeup_text(forms$forms$E34, calc$spec, calc$result, fields, modifyList(values, list(just_source = "A pilot study.")))
  expect_match(w[["short"]], "analysed as yes/no", fixed = TRUE)
  # People randomised within groups: the effect's SD across groups.
  values_ms <- modifyList(values, list(assignment = "multisite", sigma_u_effect = "0.3"))
  values_ms$sigma_u_groups <- NULL
  spec_ms <- build_spec(forms, "E34", fields, values_ms)
  expect_identical(spec_ms$population$sigma_u, 0.3)
  expect_identical(run_calculation(spec_ms, run, seed = 1L)$result$provenance$backend_function, "powertools::multisite.bin")
})

test_that("a clustered yes/no outcome can be simulated with glmer() instead of powertools' formula", {
  fields <- form_fields(form_groups(forms, "E34"))
  values <- modifyList(form_examples$E34, list(outcome_type = "proportion", p1 = "0.3", p2 = "0.45", sigma_u_groups = "0.3",
    cluster_bin_method = "glmer_simulation", goal = "power", n = "480"))
  values$d <- NULL; values$icc <- NULL
  spec <- build_spec(forms, "E34", fields, values)
  expect_identical(spec$target_test$method, "glmer_simulation")
  # It takes the simulation route: a preview, then the full run in the app.
  expect_true(runs_long(forms, "E34", spec))
  expect_true(full_run_in_app(forms, "E34", "power", spec))
  expect_false(runs_long(forms, "E34", build_spec(forms, "E34", fields, modifyList(values, list(cluster_bin_method = "logistic_mixed")))))
  # The method question isn't asked for a score, or for a group treatment trial.
  expect_identical(build_spec(forms, "E34", fields, modifyList(form_examples$E34, list(cluster_bin_method = "glmer_simulation")))$target_test$method, "cluster_t")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$status, "ok")
  expect_match(calc$result$provenance$backend_function, "glmer", fixed = TRUE)
  expect_length(known_differences_for(forms, "E34", calc$spec), 0)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "SD of 0.3 on the log-odds scale", fixed = TRUE)
})

test_that("a multisite trial runs on powertools from the same screen, with the effect's variation asked for", {
  skip_without_run()
  values <- modifyList(form_examples$E34, list(assignment = "multisite", icc = "0.1", icc_effect = "0.02"))
  fields <- form_fields(form_groups(forms, "E34"))
  spec <- build_spec(forms, "E34", fields, values)
  expect_identical(spec$template, "multisite")
  expect_identical(spec$target_test$method, "multisite_t")
  expect_identical(spec$population$icc_effect, 0.02)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "powertools::multisite.cont")
  n <- calc$result$n_required$n
  expect_equal(n %% 20, 0)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("(%s groups of 20, half of each group in each condition)", n / 20), fixed = TRUE)
  expect_match(words[["detail"]], "The design effect is 1.28", fixed = TRUE)
  w <- writeup_text(forms$forms$E34, calc$spec, calc$result, fields, modifyList(values, list(just_source = "A pilot study.")))
  expect_match(w[["short"]], "randomised within each group", fixed = TRUE)
  # The effect's variation is asked for only when people are randomised within groups.
  expect_null(build_spec(forms, "E34", fields, form_examples$E34)$population$icc_effect)
})

test_that("SEM model fit runs on semPower, for a CFA or a model given by its df, and says it is power to reject the model", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E37"))
  spec <- build_spec(forms, "E37", fields, form_examples$E37)
  expect_equal(spec$population$indicators, 12)
  expect_null(spec$population$df)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "semPower::semPower.postHoc")
  expect_equal(calc$result$sem$df, 51)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "to detect the misfit you entered, with the chi-square test of exact model fit", fixed = TRUE)
  expect_match(words[["detail"]], "a CFA of 12 items on 3 correlated factors (51 degrees of freedom)", fixed = TRUE)
  expect_match(words[["detail"]], "A model that is not rejected is not shown to be right", fixed = TRUE)
  expect_no_match(paste(words, collapse = " "), "two-sided|the effect you entered")
  w <- writeup_text(forms$forms$E37, calc$spec, calc$result, fields, modifyList(form_examples$E37, list(just_source = "The smallest misfit worth detecting.")))
  expect_match(w[["short"]], "a population RMSEA of 0.05", fixed = TRUE)
  expect_match(w[["ethics"]], "If our model is wrong by the amount we set", fixed = TRUE)
  # Another model, given by its degrees of freedom.
  values <- modifyList(form_examples$E37, list(model_kind = "df", df = "24"))
  spec <- build_spec(forms, "E37", fields, values)
  expect_equal(spec$population$df, 24)
  expect_null(spec$population$indicators)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_match(result_sentences(calc$spec, calc$result)[["detail"]], "a model with 24 degrees of freedom", fixed = TRUE)
})

test_that("E37's other questions run on semPower's own functions, each with its test and model in words", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E37"))
  expected <- list(
    invariance = c("semPower::semPower.powerMI", "metric invariance (equal loadings in the two groups", "2 of them loading 0.5 in the second group"),
    scalar = c("semPower::semPower.powerMI", "scalar invariance (equal intercepts", "having intercepts higher by 0.3 item SDs"),
    factor_correlation = c("semPower::semPower.powerCFA", "the correlation between the two factors against zero", "two factors measured by 4 items and 5 items"),
    latent_regression = c("semPower::semPower.powerRegression", "predictor 1's latent slope against zero", "2 latent predictors (standardised slopes 0.2, 0.3; the predictors correlating 0.3)")
  )
  for (name in names(expected)) {
    values <- sem_examples[[name]]
    expect_length(form_problems(fields, values), 0)
    spec <- build_spec(forms, "E37", fields, values)
    calc <- run_calculation(spec, run, seed = 1L)
    expect_identical(calc$result$provenance$backend_function, expected[[name]][1], label = name)
    words <- result_sentences(calc$spec, calc$result)
    expect_match(words[["headline"]], expected[[name]][2], fixed = TRUE, label = name)
    expect_match(words[["detail"]], expected[[name]][3], fixed = TRUE, label = name)
    expect_no_match(paste(words, collapse = " "), "misfit|two-sided", label = name)
    w <- writeup_text(forms$forms$E37, calc$spec, calc$result, fields, modifyList(values, list(just_source = "The smallest difference worth detecting.")))
    expect_match(w[["short"]], expected[[name]][2], fixed = TRUE, label = name)
    expect_match(w[["short"]], expected[[name]][3], fixed = TRUE, label = name)
  }
  # Unequal groups for invariance: the total split into whole groups as
  # nearly in the ratio given as whole people allow.
  spec <- build_spec(forms, "E37", fields, sem_examples$scalar)
  expect_equal(spec$options$allocation_ratio, 1.5)
  calc <- run_calculation(spec, run, seed = 1L)
  n <- calc$result$n_required$n
  n1 <- floor(n / 2.5 + 0.5)
  expect_equal(c(calc$result$allocation$group1, calc$result$allocation$group2), c(n1, n - n1))
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], sprintf("(%s in group 1 and %s in group 2)", n1, n - n1), fixed = TRUE)
})

test_that("logistic regression runs on pwrss, with Known difference 3 only when other predictors overlap", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E27"))
  calc <- run_calculation(build_spec(forms, "E27", fields, form_examples$E27), run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.z.logistic")
  expect_gt(calc$result$n_required$n, 0)
  expect_length(known_difference_keys(forms, "E27", calc$spec), 0)
  html <- as.character(result_panel_ui(tree, forms, "E27", fields, form_examples$E27, calc))
  expect_match(html, "Checks for this analysis in general", fixed = TRUE)
  expect_no_match(html, "395 against 375", fixed = TRUE)
  # With R-squared above 0, the result screen and the write-up say so.
  values <- modifyList(form_examples$E27, list(r2_other = "0.1", just_source = "A pilot study."))
  calc <- run_calculation(build_spec(forms, "E27", fields, values), run, seed = 1L)
  expect_identical(known_difference_keys(forms, "E27", calc$spec), "3")
  html <- as.character(result_panel_ui(tree, forms, "E27", fields, values, calc))
  expect_match(html, "395 against 375", fixed = TRUE)
  w <- writeup_text(forms$forms$E27, calc$spec, calc$result, fields, values,
    known_methods = forms$known_differences_methods[["3"]])
  expect_match(w[["short"]], "not yet been resolved", fixed = TRUE)
  # A yes/no predictor names its groups and gives the split.
  values <- modifyList(form_examples$E27, list(X_type = "binary", X_label = "Condition", X_level1 = "Control",
    X_level2 = "Reminder", x_prob = "0.5"))
  spec <- build_spec(forms, "E27", fields, values)
  expect_identical(spec$variables$X$type, "binary")
  expect_equal(spec$population$x_prob, 0.5)
  expect_identical(run_calculation(spec, run, seed = 1L)$result$provenance$backend_function, "pwrss::power.z.logistic")
})

test_that("the variance tests are calculated exactly, as G*Power does, with no known difference", {
  skip_without_run()
  for (ep in c("E52", "E53")) {
    calc <- run_calculation(light_spec(ep), run, seed = 1L)
    expect_identical(calc$result$provenance$backend, "stats", label = ep)
    expect_identical(calc$result$provenance$method, "exact", label = ep)
    expect_null(forms$forms[[ep]]$known_differences)
    fields <- form_fields(form_groups(forms, ep))
    html <- as.character(result_panel_ui(tree, forms, ep, fields, form_examples[[ep]], calc))
    expect_match(html, "Checks for this analysis in general", fixed = TRUE, label = ep)
    expect_no_match(html, "G*Power computes them exactly", fixed = TRUE, label = ep)
    expect_match(html, "Calculated by the R package\\s*<strong>stats</strong>", label = ep)
    expect_match(html, "G*Power 3.1 manual", fixed = TRUE, label = ep)
  }
})

test_that("goodness of fit and two correlations run on pwrss, with their notes", {
  skip_without_run()
  fns <- c(E48 = "pwrss::power.chisq.gof", E49 = "pwrss::power.z.twocors")
  for (ep in names(fns)) {
    fields <- form_fields(form_groups(forms, ep))
    calc <- run_calculation(build_spec(forms, ep, fields, form_examples[[ep]]), run, seed = 1L)
    expect_identical(calc$result$provenance$backend_function, fns[[ep]], label = ep)
    expect_gt(calc$result$n_required$n, 0)
    html <- as.character(result_panel_ui(tree, forms, ep, fields, form_examples[[ep]], calc))
    expect_match(html, "Checks for this analysis in general", fixed = TRUE, label = ep)
  }
})

test_that("E9: the smallest detectable interaction, labelled as the fixed-model formula", {
  fields <- form_fields(form_groups(forms, "E9"))
  goal <- Filter(function(f) identical(f$id, "goal"), fields)[[1]]
  expect_true("sensitivity" %in% names(goal$choices))
  expect_false("sensitivity_curve" %in% names(goal$choices))
  values <- modifyList(form_examples[["E9"]], list(goal = "sensitivity", n = "300", power = "0.8"))
  expect_length(form_problems(fields, values), 0)
  calc <- run_calculation(build_spec(forms, "E9", fields, values), seed = forms$default_seed)
  expect_equal(calc$status, "ok")
  expect_true(calc$result$sensitivity$approximation)
  html <- as.character(result_panel_ui(tree, forms, "E9", fields, values, calc))
  expect_match(html, "is correlation of the interaction with Y = 0.1", fixed = TRUE)
  expect_match(html, "fixed-model formula (InteractionPoweR::power_interaction_r2(), no simulation)", fixed = TRUE)
  expect_match(html, "comes from InteractionPoweR&#39;s fixed-model formula|comes from InteractionPoweR's fixed-model formula")
  expect_match(html, "The smallest detectable effect was found with a fixed-model formula", fixed = TRUE)
})

# "Does this still apply?" (the new design, 18 October 2026) -----------------

test_that("changing the effect size after writing the reasoning flags it, without wiping it", {
  fields <- form_fields(form_groups(forms, "E2"))
  values <- modifyList(form_examples[["E2"]], list(just_source = "Smallest difference our clinic would act on."))
  # No reasoning: nothing to flag or remember.
  expect_null(source_check(NULL, "E2", fields, modifyList(values, list(just_source = "")))$record)
  first <- source_check(NULL, "E2", fields, values)
  expect_false(first$stale)
  expect_identical(first$record$effect[["d"]], "0.4")
  expect_false(source_check(first$record, "E2", fields, values)$stale)
  changed <- source_check(first$record, "E2", fields, modifyList(values, list(d = "0.6")))
  expect_true(changed$stale)
  expect_identical(changed$was, "Cohen's d = 0.4")
  expect_identical(changed$record, first$record) # still the values the reasoning was written for
  # Editing the reasoning, or another design, starts afresh.
  expect_false(source_check(first$record, "E2", fields, modifyList(values, list(d = "0.6", just_source = "New pilot data.")))$stale)
  expect_false(source_check(first$record, "E1", fields, modifyList(values, list(d = "0.6")))$stale)

  # The result screen keeps the reasoning, asks, and holds saving and the write-up.
  stale <- modifyList(values, list(d = "0.6", method = "student_t", source_stale = TRUE, source_was = "Cohen's d = 0.4"))
  calc <- run_calculation(build_spec(forms, "E2", fields, stale), seed = forms$default_seed)
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, stale, calc))
  expect_match(html, "Does your reasoning still apply?", fixed = TRUE)
  expect_match(html, "keep the form answers and your reasoning as a draft", fixed = TRUE)
  expect_match(html, "save the finished result or export its write-up", fixed = TRUE)
  expect_match(html, "(it was Cohen's d = 0.4; it is now Cohen's d = 0.6)", fixed = TRUE)
  expect_match(html, "Smallest difference our clinic would act on.", fixed = TRUE)
  expect_match(html, "source_still_applies", fixed = TRUE)
  expect_no_match(html, "download_script|download_project|writeup_short")
  expect_no_match(html, "export-needs-reasoning", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, modifyList(stale, list(source_stale = FALSE)), calc))
  expect_no_match(html, "Does your reasoning still apply?", fixed = TRUE)
  expect_match(html, "writeup_short", fixed = TRUE)
})

test_that("guess first: the guess is shown next to the answer and goes nowhere else", {
  fields <- form_fields(form_groups(forms, "E2"))
  expect_true("guess" %in% vapply(fields, `[[`, "", "id"))
  values <- modifyList(form_examples[["E2"]], list(guess = "60"))
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E2", fields, values)
  expect_identical(spec, build_spec(forms, "E2", fields, form_examples[["E2"]]))
  calc <- run_calculation(spec, seed = forms$default_seed)
  n <- calc$result$n_required$n
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, sprintf("Your guess: 60 participants. The answer: %s", whole(n)), fixed = TRUE)
  expect_no_match(paste(writeup_text(forms$forms[["E2"]], calc$spec, calc$result, fields, values), collapse = " "), "guess", fixed = TRUE)
  # No guess, no line.
  expect_no_match(as.character(result_panel_ui(tree, forms, "E2", fields, form_examples[["E2"]], calc)), "Your guess", fixed = TRUE)
  # Power: a guess above 1 is a percentage.
  expect_equal(guess_line(list(guess = "80"), list(goal_type = "power", curve = data.frame(power = 0.34))), "Your guess: 80% power. The answer: 34%.")
  expect_equal(guess_line(list(guess = "0.8"), list(goal_type = "power", curve = data.frame(power = 0.34))), "Your guess: 80% power. The answer: 34%.")
  expect_equal(guess_gap(100, 394), "3.9 times your guess")
  expect_equal(guess_gap(100, 105), "close to your guess")
  expect_equal(guess_gap(100, 130), "30% more than your guess")
  expect_equal(guess_gap(100, 40), "60% fewer than your guess")
})

test_that("the generic tests give power or the noncentrality needed, with no sample size", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E50"))
  calc <- run_calculation(build_spec(forms, "E50", fields, form_examples$E50), run, seed = 1L)
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.t.test")
  lines <- result_sentences(calc$spec, calc$result)
  expect_match(lines[["headline"]], "With a noncentrality parameter of 2.5, a t test with 30 degrees of freedom (two-sided)", fixed = TRUE)
  expect_no_match(lines[["headline"]], "participants", fixed = TRUE)
  w <- writeup_text(forms$forms$E50, calc$spec, calc$result, fields, form_examples$E50)
  expect_match(w[["short"]], "a generic t test with 30 degrees of freedom (two-sided, α = .05), from a noncentrality parameter", fixed = TRUE)
  expect_true(is.na(w[["ethics"]])) # no participants to describe
  v <- modifyList(form_examples$E50, list(goal = "sensitivity", generic_test = "f", ncp = "", df1 = "2", df2 = "40"))
  calc <- run_calculation(build_spec(forms, "E50", fields, v), run, seed = 1L)
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], "For 80% power with an F test with 2 and 40 degrees of freedom at alpha = .05, the noncentrality parameter needs to be at least", fixed = TRUE)
  # pwrss's search goes wrong for a t test with 3 degrees of freedom; the
  # engine refuses its answer.
  v <- modifyList(form_examples$E50, list(goal = "sensitivity", ncp = "", df = "3"))
  calc <- run_calculation(build_spec(forms, "E50", fields, v), run, seed = 1L)
  expect_identical(calc$status, "error")
  expect_match(calc$message, "couldn't find the noncentrality", fixed = TRUE)
})

# The plain-words version for an ethics application (19 October 2026) --------

test_that("the write-up has a plain-words version for an ethics application, for each goal", {
  fields <- form_fields(form_groups(forms, "E2"))
  values <- modifyList(form_examples[["E2"]], list(just_source = "Smallest difference our clinic would act on.", attrition = "0.1"))
  calc <- run_calculation(build_spec(forms, "E2", fields, values), seed = forms$default_seed)
  e <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, values)[["ethics"]]
  n <- calc$result$n_required$n
  expect_match(e, sprintf("We plan to include %s participants in the analysis", whole(n)), fixed = TRUE)
  expect_match(e, sprintf("we will recruit %s", whole(calc$result$recruitment$n_recruit)), fixed = TRUE)
  expect_match(e, "This number comes from a power analysis.", fixed = TRUE)
  expect_match(e, "Cohen's d = 0.4, based on the smallest effect that would matter", fixed = TRUE)
  # The chance is the power reached at this N (pwr.t.test(n = 100, d = 0.4)
  # gives .804), beside the 80% target.
  expect_match(e, "the 80% power we aimed for; at this number the power is 80.4%", fixed = TRUE)
  expect_match(e, "is 80.4%, and the chance that it misses it is 19.6%", fixed = TRUE)
  expect_match(e, "using a 5% threshold", fixed = TRUE)
  expect_no_match(e, "ethical", fixed = TRUE) # it describes the plan; no verdict
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, "Plain-words version (for an ethics application)", fixed = TRUE)
  expect_match(html, "writeup_ethics", fixed = TRUE)

  # A fixed sample size: says so, and gives the chance of missing the effect.
  fixed <- modifyList(values, list(goal = "power", n = "60", situation = "fixed", attrition = ""))
  calc <- run_calculation(build_spec(forms, "E2", fields, fixed), seed = forms$default_seed)
  e <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, fixed)[["ethics"]]
  expect_match(e, "set by the resources available, not chosen by a power analysis", fixed = TRUE)
  p <- calc$result$curve$power[1]
  expect_match(e, sprintf("is %s, and the chance that it misses it is %s", percent(p), percent(1 - p)), fixed = TRUE)

  # The smallest detectable effect.
  sens <- modifyList(values, list(method = "student_t", goal = "sensitivity", n = "128", power = "0.8", d = "", attrition = ""))
  calc <- run_calculation(build_spec(forms, "E2", fields, sens), seed = forms$default_seed)
  e <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, sens)[["ethics"]]
  expect_match(e, sprintf("would find 80%% of the time (using a 5%% threshold for statistical significance) is %s, measured as Cohen's d",
    format(round(calc$result$sensitivity$effect, 3), nsmall = 2)), fixed = TRUE)
  expect_match(e, "Our reasoning about the size of the effect:", fixed = TRUE)

  # No reasoning: every version says so in place of the reason.
  bare <- writeup_text(forms$forms$E2, calc$spec, calc$result, fields, modifyList(sens, list(just_source = "")))
  for (version in names(bare)[!is.na(bare)]) {
    expect_match(bare[[version]], "[Say why this effect size was chosen.]", fixed = TRUE, info = version)
    expect_no_match(bare[[version]], "no reason recorded]]", fixed = TRUE, info = version)
  }
  # A reason written for different values still holds the write-up back.
  expect_null(writeup_text(forms$forms$E2, calc$spec, calc$result, fields, modifyList(sens, list(source_stale = TRUE))))
})

# Sharing the server: a limit on background calculations --------------------

test_that("at most background_limit() background calculations run at once, across all visitors", {
  withr::local_envvar(POWERKIT_BACKGROUND_LIMIT = "")
  expect_identical(background_limit(forms), 2L)
  expect_identical(background_limit(list()), 2L)
  withr::local_envvar(POWERKIT_BACKGROUND_LIMIT = "5")
  expect_identical(background_limit(forms), 5L)
  withr::local_envvar(POWERKIT_BACKGROUND_LIMIT = "none")
  expect_identical(background_limit(forms), 2L)

  old <- background_registry$processes
  on.exit(background_registry$processes <- old, add = TRUE)
  background_registry$processes <- list()
  fake <- function(alive) { state <- alive; list(is_alive = function() state, finish = function() state <<- FALSE) }
  a <- register_background(fake(TRUE)); b <- register_background(fake(TRUE))
  expect_identical(background_running(), 2L)
  # A finished run frees its place, and is dropped from the registry.
  a$finish()
  expect_identical(background_running(), 1L)
  expect_length(background_registry$processes, 1)
})

test_that("the app checks the limit before starting any background run, and says so plainly", {
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "if (background_running() >= background_limit(forms)) {", fixed = TRUE)
  expect_match(code, "register_background(start_background_calculation(", fixed = TRUE)
  # start_background_calculation() is only called through start_job().
  expect_length(regmatches(code, gregexpr("start_background_calculation(", code, fixed = TRUE))[[1]], 1)
  html <- as.character(busy_ui())
  expect_match(html, "Powerkit is busy just now", fixed = TRUE)
  expect_match(html, "in a minute or two", fixed = TRUE)
  expect_false(grepl("Error|error|stack", html))
})

test_that("safeguard power: the form asks for the earlier study's size, and the result and write-up say what was used", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E2"))
  expect_true("sg_use" %in% vapply(fields, `[[`, "", "id"))
  expect_false("sg_use" %in% vapply(form_fields(form_groups(forms, "E5")), `[[`, "", "id"))
  use <- Filter(function(f) identical(f$id, "sg_use"), fields)[[1]]
  expect_false(field_applies(use, modifyList(form_examples$E2, list(just_type = "smallest_effect_of_interest"))))
  values <- modifyList(form_examples$E2, list(just_type = "pilot_study", just_source = "Our pilot", sg_use = "yes",
    sg_n1 = 20, sg_n2 = 20, sg_protection = 0.8, goal = "power", n = 48))
  expect_true(field_applies(use, values))
  spec <- build_spec(forms, "E2", fields, values)
  expect_equal(spec$effect_justification$safeguard$n1, 20)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_lt(calc$result$safeguard$lower, calc$result$safeguard$estimate)
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, "Safeguard power: the earlier study's estimate", fixed = TRUE)
  expect_match(html, "60% confidence interval", fixed = TRUE)
  text <- writeup_text(forms$forms$E2, spec, calc$result, fields, values)
  expect_match(paste(text, collapse = " "), "safeguard power approach (Perugini, Gallucci & Costantini, 2014)", fixed = TRUE)
  # Without "yes" nothing about the safeguard reaches the spec.
  plain <- build_spec(forms, "E2", fields, modifyList(values, list(sg_use = "no")))
  expect_null(plain$effect_justification$safeguard)
})

test_that("small telescopes: a replication is planned against the original's d33, on the result and in the write-up", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E2"))
  use <- Filter(function(f) identical(f$id, "sg_use"), fields)[[1]]
  expect_true("telescopes" %in% names(use$choices))
  # Offered for a published study, not a pilot.
  expect_identical(use$choices_shown_if$telescopes, list(list(field = "just_type", is = "prior_study")))
  values <- modifyList(form_examples$E2, list(just_type = "prior_study", just_source = "The original study", sg_use = "telescopes",
    st_n1 = 20, st_n2 = 20, goal = "sample_size", power = 0.8))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E2", fields, values)
  expect_equal(spec$effect_justification$small_telescopes$n1, 20)
  expect_null(spec$effect_justification$safeguard)
  expect_null(spec$effect_justification$adjustment)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_equal(calc$result$n_required$n, 102)
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, "the replication needs 102 participants in total", fixed = TRUE)
  expect_match(html, "small-telescopes test (Simonsohn, 2015)", fixed = TRUE)
  expect_match(html, "d33 = 0.496", fixed = TRUE)
  # What it claims, and what it doesn't.
  expect_match(html, "doesn't show the original result was a false positive", fixed = TRUE)
  expect_no_match(html, "whatever the true effect is", fixed = TRUE)
  # How sure: the power if the true effect is small but not zero.
  expect_match(html, "result-telescope-if-small", fixed = TRUE)
  expect_match(html, "The plan assumes the true effect is zero", fixed = TRUE)
  expect_match(html, "the equivalence test", fixed = TRUE)
  # The original study's significance level is its own field: a stricter
  # replication needs more people, not fewer.
  # (0.05 unless the user changes it; a project saved before the field
  # existed still opens.)
  expect_equal(calc$result$small_telescopes$original_alpha, 0.05)
  strict <- build_spec(forms, "E2", fields, modifyList(values, list(alpha = 0.005, st_alpha = 0.05)))
  expect_equal(strict$effect_justification$small_telescopes$alpha, 0.05)
  expect_gt(run_calculation(strict, run, seed = forms$default_seed)$result$n_required$n, 102)
  other <- build_spec(forms, "E2", fields, modifyList(values, list(st_alpha = 0.1)))
  expect_equal(run_calculation(other, run, seed = forms$default_seed)$result$small_telescopes$original_alpha, 0.1)
  text <- paste(writeup_text(forms$forms$E2, spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "small-telescopes replication test (Simonsohn, 2015)", fixed = TRUE)
  expect_match(text, "its size does not enter the plan", fixed = TRUE)
  ethics <- writeup_text(forms$forms$E2, spec, calc$result, fields, values)[["ethics"]]
  expect_match(ethics, "the possibility that the effect is zero", fixed = TRUE)
  expect_no_match(ethics, "We are planning for an effect of", fixed = TRUE)
  # The correlation card offers it too.
  e4 <- form_fields(form_groups(forms, "E4"))
  expect_true("st_n" %in% vapply(e4, `[[`, "", "id"))
})

test_that("two proportions from a published odds ratio or risk ratio", {
  fields <- form_fields(form_groups(forms, "E5"))
  ids <- vapply(fields, `[[`, "", "id")
  # The ratio replaces group 2's proportion and keeps group 1's.
  expect_identical(ids[match("p2", ids) + 1], "conv_from")
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_setequal(setdiff(names(by_id("conv_from")$choices), "none"), c("odds_ratio", "risk_ratio"))
  values <- modifyList(form_examples$E5, list(goal = "sample_size", conv_from = "odds_ratio", conv_value = 2, p2 = "",
    just_type = "meta_analysis", just_source = "A published trial"))
  expect_false(field_applies(by_id("p2"), values))
  expect_true(field_applies(by_id("p1"), values))
  expect_false(field_applies(by_id("conv_df"), values))
  spec <- build_spec(forms, "E5", fields, values)
  expect_null(spec$population$p2)
  expect_identical(spec$effect_justification$conversion$from, "odds_ratio")
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  p1 <- parse_number(values$p1)
  expect_equal(calc$result$effect_conversion$converted, 2 * p1 / (1 - p1 + 2 * p1))
  expect_match(conversion_sentence(calc$result), "the published odds ratio of 2 gives group 2's proportion = ", fixed = TRUE)
  expect_match(conversion_sentence(calc$result), "oddsratio_to_riskratio()", fixed = TRUE)
  # The methods paragraph gives group 1's proportion and the conversion.
  text <- paste(writeup_text(forms$forms$E5, spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "converted from the published odds ratio of 2", fixed = TRUE)
  expect_match(text, sprintf("= %s;", values$p1), fixed = TRUE)
  rr <- run_calculation(build_spec(forms, "E5", fields, modifyList(values, list(conv_from = "risk_ratio", conv_value = 1.2))),
    run, seed = forms$default_seed)
  expect_equal(rr$result$effect_conversion$converted, 1.2 * p1)
  expect_match(conversion_sentence(rr$result), "as group 1's proportion times the risk ratio", fixed = TRUE)
})

test_that("effect-size conversion: the form offers each card's forms, and the engine converts them", {
  # The app offers the forms the engine converts from.
  for (template in names(conversion_choices)) {
    expect_setequal(conversion_choices[[template]], powerkit:::conversion_templates[[template]]$from)
  }
  fields <- form_fields(form_groups(forms, "E2"))
  ids <- vapply(fields, `[[`, "", "id")
  expect_identical(ids[match("d", ids) + 1], "conv_from")
  expect_false("conv_from" %in% vapply(form_fields(form_groups(forms, "E6")), `[[`, "", "id"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  values <- modifyList(form_examples$E2, list(goal = "power", n = 64, conv_from = "t", conv_value = 2.5, conv_df = 58,
    just_type = "meta_analysis", just_source = "A published trial"))
  # Cohen's d gives way to the published value and its df.
  expect_false(field_applies(by_id("d"), values))
  expect_true(field_applies(by_id("conv_df"), values))
  expect_false(field_applies(by_id("conv_df"), modifyList(values, list(conv_from = "odds_ratio"))))
  # Not for the smallest detectable effect, nor with the measure's own units.
  expect_false(field_applies(by_id("conv_from"), modifyList(values, list(goal = "sensitivity"))))
  expect_false(field_applies(by_id("conv_from"), modifyList(values, list(effect_units = "raw"))))
  spec <- build_spec(forms, "E2", fields, values)
  expect_null(spec$population$d)
  expect_identical(spec$effect_justification$conversion$from, "t")
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  # A t into d: psych's t2d(), d = 2 t / sqrt(df + 2) for equal groups.
  expect_equal(calc$result$effect_conversion$converted, 2 * 2.5 / sqrt(60))
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  expect_match(html, "Effect size converted: the published t statistic of 2.5 (error df 58) gives Cohen's d = 0.645, with the psych package's t2d(), by the formula in Lakens (2013).", fixed = TRUE)
  text <- paste(writeup_text(forms$forms$E2, spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "converted from the published t statistic of 2.5 (error df 58) with the psych package's t2d(), by the formula in Lakens (2013)", fixed = TRUE)
  # Groups of different sizes, when given, enter the conversion and the words.
  expect_false(field_applies(by_id("conv_n1"), modifyList(values, list(conv_from = "odds_ratio"))))
  uneven <- modifyList(values, list(conv_value = 3, conv_df = 38, conv_n1 = 10, conv_n2 = 30))
  spec <- build_spec(forms, "E2", fields, uneven)
  expect_identical(spec$effect_justification$conversion$n1, 10L)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_equal(calc$result$effect_conversion$converted, 3 * sqrt(1 / 10 + 1 / 30))
  expect_match(conversion_sentence(calc$result), "the published t statistic of 3 (error df 38, groups of 10 and 30) gives Cohen's d = 1.095, with the psych package's t2d(), by the formula in Lakens (2013).", fixed = TRUE)
  # An r is still effectsize's.
  calc <- run_calculation(build_spec(forms, "E2", fields, modifyList(values, list(conv_from = "r", conv_value = 0.3))), run, seed = forms$default_seed)
  expect_match(conversion_sentence(calc$result), "with the effectsize package's r_to_d() (Ben-Shachar", fixed = TRUE)
  # "No" leaves the card as it was.
  plain <- build_spec(forms, "E2", fields, modifyList(values, list(conv_from = "none", d = "0.4")))
  expect_null(plain$effect_justification$conversion)
  expect_equal(plain$population$d, 0.4)
})

test_that("the conversion's formula is cited from refs.bib", {
  bib <- paste(readLines(file.path(repo_dir, "engine", "inst", "citations", "refs.bib"), encoding = "UTF-8"), collapse = "\n")
  entry <- grep("^Article\\{Lakens2013_effectsizes", strsplit(bib, "\n@")[[1]], value = TRUE)
  expect_length(entry, 1)
  expect_match(entry, "author = {Dani{\\\"e}l Lakens}", fixed = TRUE)
  expect_match(entry, "year = {2013}", fixed = TRUE)
  expect_identical(conversion_package_text("psych", "psych::t2d(t = 2.5, n = 60)"),
    "with the psych package's t2d(), by the formula in Lakens (2013)")
})

test_that("a conversion saved by an earlier Powerkit is named as such, with what this version gives", {
  conv <- list(from_name = "a t statistic", value = 2.5, df_error = 29L, effect_name = "Cohen's d", converted = 0.464,
    function_used = "psych::t2d(t = 2.5, n1 = 30)", package = list(name = "psych"), earlier = TRUE, now = 0.4564355)
  expect_identical(conversion_sentence(list(effect_conversion = conv)), paste0(
    "Effect size converted: the published t statistic of 2.5 (error df 29) gives Cohen's d = 0.464, as an earlier version ",
    "of Powerkit converted it and the saved plan records (this version gives 0.456)."))
})

test_that("pairwise comparisons after a one-way ANOVA: the pair and the adjustment reach the engine, and the write-up names them", {
  for (ep in c("E18", "E54")) {
    fields <- form_fields(form_groups(forms, ep))
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    expect_true("t_test" %in% names(by_id("test_version")$choices), label = ep)
    expect_false(field_applies(by_id("comparison"), list(test_version = "anova_f")), label = ep)
    expect_true(field_applies(by_id("p_adjust"), list(test_version = "t_test")), label = ep)
    # The exact method is offered for the F test only.
    method <- Filter(function(f) identical(f$id, "method"), form_fields(form_groups(forms, ep)))
    if (length(method) > 0) expect_false(field_applies(method[[1]], list(test_version = "t_test")), label = ep)
  }
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(test_version = "t_test", comparison = "None, Praise", p_adjust = "bonferroni",
    method = NULL, goal = "power", n = "90"))
  spec <- build_spec(forms, "E18", fields, values)
  expect_identical(spec$target_test$effect, "pairwise")
  expect_identical(spec$target_test$method, "t_test")
  expect_identical(unlist(spec$target_test$comparison), c("None", "Praise"))
  expect_identical(spec$target_test$p_adjust, "bonferroni")
  expect_null(spec$options$method)
  expect_match(pairwise_test_name(spec), "a t-test comparing None with Praise, one of the 3 pairwise comparisons, with Bonferroni's adjustment", fixed = TRUE)
  # Departure 17 (the adjustment) in place of Departure 3 (the exact
  # dataset, which a simulation doesn't use); none of it for the F test.
  expect_setequal(names(departures_for(forms, "E18", spec)), "17")
  unadjusted <- spec
  unadjusted$target_test$p_adjust <- "none"
  expect_length(departures_for(forms, "E18", unadjusted), 0)
  f_test <- build_spec(forms, "E18", fields, form_examples$E18)
  expect_false("17" %in% names(departures_for(forms, "E18", f_test)))
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$method, "simulation")
  expect_match(calc$result$provenance$backend_function, "p_adjust = \"bonferroni\"", fixed = TRUE)
})

test_that("the Brunner-Munzel test (E2's test version) asks for the SD ratio and reaches the engine", {
  fields <- form_fields(form_groups(forms, "E2"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_true(field_applies(by_id("sd_ratio"), list(method = "brunner_munzel")))
  expect_false(field_applies(by_id("sd_ratio"), list(method = "mann_whitney")))
  expect_true(field_applies(by_id("score_shape"), list(method = "brunner_munzel")))
  values <- modifyList(form_examples$E2, list(method = "brunner_munzel", score_shape = "skewed", sd_ratio = "2", goal = "power", n = "60"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E2", fields, values)
  expect_identical(spec$target_test$method, "brunner_munzel")
  expect_equal(spec$population$sd_ratio, 2)
  expect_match(rank_test_name(spec), "a Brunner-Munzel test, simulated assuming skewed scores", fixed = TRUE)
  expect_match(rank_test_name(spec), "group 2's SD 2 times group 1's", fixed = TRUE)
  # G*Power has no Brunner-Munzel test, so Known difference 5 (its
  # Mann-Whitney formula) does not apply.
  expect_length(known_difference_keys(forms, "E2", spec), 0)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E2"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "Brunner-Munzel", fixed = TRUE)
})

test_that("the aligned rank transform (E7, E21 and E22's test version) builds Spower specs and names its test", {
  by_id <- function(fields, id) Filter(function(f) identical(f$id, id), fields)[[1]]
  for (ep in c("E7", "E21", "E22")) {
    fields <- form_fields(form_groups(forms, ep))
    expect_true(field_applies(by_id(fields, "score_shape"), list(test_version = "aligned_rank_transform")), info = ep)
    expect_false(field_applies(by_id(fields, "score_shape"), list(test_version = "anova_f")), info = ep)
    values <- modifyList(form_examples[[ep]], list(test_version = "aligned_rank_transform", score_shape = "skewed", method = NULL, goal = "power", n = "80"))
    expect_equal(form_problems(fields, values), character(), info = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_identical(spec$target_test$method, "aligned_rank_transform", info = ep)
    expect_identical(spec$population$score_shape, "skewed", info = ep)
    expect_null(spec$options$method, info = ep)
    expect_match(rank_test_name(spec), "an aligned rank transform ANOVA of", fixed = TRUE, info = ep)
    # Superpower's departures (the exact dataset, the interaction's exact F
    # test) don't apply.
    expect_false(any(c("1", "3") %in% names(departures_for(forms, ep, spec))), info = ep)
    # The ANOVA itself has no shape question.
    plain <- build_spec(forms, ep, fields, form_examples[[ep]])
    expect_null(plain$population$score_shape, info = ep)
  }
  expect_true(field_applies(by_id(form_fields(form_groups(forms, "E7")), "method"), list(test_version = "anova_f")))
  expect_false(field_applies(by_id(form_fields(form_groups(forms, "E7")), "method"), list(test_version = "aligned_rank_transform")))
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E7"))
  values <- modifyList(form_examples$E7, list(test_version = "aligned_rank_transform", score_shape = "skewed", method = NULL, goal = "power", n = "80"))
  spec <- build_spec(forms, "E7", fields, values)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E7"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "aligned rank transform", fixed = TRUE)
})

test_that("growth curves (E35) build a longpower spec from the occasions and variance components", {
  fields <- form_fields(form_groups(forms, "E35"))
  values <- modifyList(form_examples$E35, list(goal = "power", n = "200"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E35", fields, values)
  expect_identical(spec$template, "growth_curve")
  expect_equal(unlist(spec$population$times), 0:3)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "longpower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E35"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "growth-curve comparison", fixed = TRUE)
})

test_that("differential item functioning (E71) builds an irtpwr spec from item parameters and the DIF items", {
  fields <- form_fields(form_groups(forms, "E71"))
  values <- modifyList(form_examples$E71, list(goal = "power", n = "600"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E71", fields, values)
  expect_identical(spec$template, "dif")
  expect_equal(unlist(spec$population$a), c(1.2, 0.9, 1.5, 1.0, 1.3, 0.8, 1.1, 1.4))
  expect_equal(unlist(spec$population$dif_items), 1)
  expect_null(spec$population$a_change)
  expect_identical(spec$target_test$free_parameters, "both")
  skip_without_run()
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "irtpwr")
  expect_equal(calc$result$curve$power, 0.536, tolerance = 0.002)
  w <- writeup_text(forms$forms[["E71"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "differential item functioning", fixed = TRUE)
  # Departure 20 is shown with the default test, and not with irtpwr's own.
  expect_named(departures_for(forms, "E71", calc$spec), "20")
  # Only the parameter that differs: irtpwr's own choice, more powerful here.
  spec <- build_spec(forms, "E71", fields, modifyList(values, list(free_parameters = "differing")))
  expect_length(departures_for(forms, "E71", spec), 0)
  expect_gt(run_calculation(spec, run, seed = 1L)$result$curve$power, calc$result$curve$power)
})

test_that("moderation by three or more groups (E30) takes a correlation per group and unequal groups, and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E30"))
  values <- modifyList(form_examples$E30, list(group_sizes = "unequal", group_ratio = "1, 2, 1", goal = "power", n = "400"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E30", fields, values)
  expect_identical(spec$template, "group_moderator")
  expect_equal(unlist(spec$options$group_ratio), c(1, 2, 1))
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E30"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "score by group interaction", fixed = TRUE)
})

test_that("moderation of a yes/no outcome (E32) builds a logistic interaction spec and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E32"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_false(field_applies(by_id("r_xw"), list(X_type = "binary", W_type = "continuous")))
  values <- modifyList(form_examples$E32, list(W_type = "binary", W_level1 = "Men", W_level2 = "Women", w_prob = "0.5", r_xw = NULL, goal = "power", n = "400"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E32", fields, values)
  expect_identical(spec$template, "interaction")
  expect_null(spec$population$r_xw)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E32"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "a regression with an interaction (logistic", fixed = TRUE)
})

test_that("moderation of an outcome in categories (E32) builds a multinomial interaction spec and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E32"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  categories <- list(Y_kind = "categories", analysis = "moderation")
  expect_false(field_applies(by_id("base_prob"), categories))
  expect_true(field_applies(by_id("cat_odds_ratios_xw"), categories))
  expect_false(field_applies(by_id("cat_category"), categories))
  values <- modifyList(form_examples$E32, list(Y_kind = "categories", Y_label = "Where help is sought first",
    Y_levels = "General practitioner, Online search, Friends or family", X_type = "binary", X_level1 = "Usual care",
    X_level2 = "Programme", x_prob = "0.5", base_prob = NULL, odds_ratio_x = NULL, odds_ratio_w = NULL, odds_ratio_xw = NULL,
    cat_probabilities = "0.5, 0.3, 0.2", cat_odds_ratios_x = "0.8, 1", cat_odds_ratios_w = "1.3, 1.1",
    cat_odds_ratios_xw = "0.6, 0.9", cat_test = "likelihood_ratio", goal = "power", n = "300"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E32", fields, values)
  expect_identical(spec$design, "logistic_regression")
  expect_identical(spec$template, "multinomial_interaction")
  expect_identical(spec$variables$Y$type, "categorical")
  expect_length(spec$variables$Y$levels, 3)
  expect_equal(unlist(spec$population$odds_ratios_xw), c(0.6, 0.9))
  expect_null(spec$population$odds_ratio_xw)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E32"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "a multinomial logistic regression with an interaction (the likelihood-ratio test of the X x W terms", fixed = TRUE)
})

test_that("moderation of a count outcome (E32) builds a Poisson or negative binomial interaction spec and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E32"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  counts <- list(Y_kind = "count", count_model = "negative_binomial")
  expect_false(field_applies(by_id("base_prob"), counts))
  expect_true(field_applies(by_id("dispersion"), counts))
  expect_false(field_applies(by_id("dispersion"), list(Y_kind = "count", count_model = "wald_z")))
  values <- modifyList(form_examples$E32, list(Y_kind = "count", count_model = "negative_binomial", Y_label = "Drinking days in a month",
    X_type = "binary", X_level1 = "Usual care", X_level2 = "Brief intervention", x_prob = "0.5", r_xw = NULL,
    base_prob = NULL, odds_ratio_x = NULL, odds_ratio_w = NULL, odds_ratio_xw = NULL,
    base_rate = "6", rate_ratio_x = "0.8", rate_ratio_w = "1.2", rate_ratio_xw = "0.85", dispersion = "0.5", goal = "power", n = "400"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E32", fields, values)
  expect_identical(spec$design, "poisson_regression")
  expect_identical(spec$template, "interaction")
  expect_identical(spec$variables$Y$type, "count")
  expect_null(spec$variables$Y$levels)
  expect_identical(spec$population$metric, "rate_ratio")
  expect_identical(spec$target_test$method, "negative_binomial")
  expect_null(spec$population$odds_ratio_xw)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E32"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "a negative binomial regression with an interaction (the Wald z test of the X x W coefficient, overdispersion k = 0.5)", fixed = TRUE)
})

test_that("mediation with a yes/no or count outcome (E32) builds a regmedint spec and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E32"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  med <- list(analysis = "mediation", Y_kind = "count", med_count_model = "negative_binomial", X_type = "binary")
  expect_false(field_applies(by_id("W_label"), med))
  expect_false(field_applies(by_id("x_prob"), med))
  expect_false(field_applies(by_id("count_model"), med))
  expect_true(field_applies(by_id("med_dispersion"), med))
  expect_true(field_applies(by_id("M_label"), med))
  base <- list(analysis = "mediation", Y_label = "Heavy drinking days in a month", X_label = "Condition", X_type = "binary",
    X_level1 = "Waiting list", X_level2 = "Online programme", M_label = "Coping self-efficacy", med_a = "0.4",
    W_label = NULL, W_type = NULL, r_xw = NULL, base_prob = NULL, odds_ratio_x = NULL, odds_ratio_w = NULL, odds_ratio_xw = NULL,
    alternative = NULL, goal = "power", n = "400")
  values <- modifyList(form_examples$E32, c(base, list(Y_kind = "count", med_count_model = "negative_binomial",
    med_base_rate = "5", med_b_rr = "0.8", med_direct_rr = "0.95", med_dispersion = "0.5")))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E32", fields, values)
  expect_identical(spec$design, "mediation")
  expect_identical(spec$template, "binary_or_count_outcome")
  expect_null(spec$variables$W)
  expect_null(spec$variables$Y$levels)
  expect_identical(spec$variables$M$type, "continuous")
  expect_identical(spec$population$count_model, "negative_binomial")
  expect_identical(spec$target_test$method, "delta_method")
  expect_null(spec$target_test$alternative)
  # A yes/no outcome.
  yn <- modifyList(form_examples$E32, c(base, list(Y_kind = "binary", med_y_baseline = "0.3", med_b_or = "0.7")))
  expect_equal(form_problems(fields, yn), character())
  spec_yn <- build_spec(forms, "E32", fields, yn)
  expect_identical(spec_yn$variables$Y$type, "binary")
  expect_identical(spec_yn$population$metric, "odds_ratio")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E32"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "regression-based causal mediation analysis with a count (negative binomial, overdispersion k = 0.5)", fixed = TRUE)
})

test_that("PERMANOVA (E59's test version) takes the shape of the scores, reaches vegan and drops MANOVA's known difference", {
  fields <- form_fields(form_groups(forms, "E59"))
  values <- modifyList(form_examples$E59, list(manova_test = "permanova", score_shape = "skewed", goal = "power", n = "90"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E59", fields, values)
  expect_identical(spec$target_test$method, "permanova")
  expect_identical(spec$population$score_shape, "skewed")
  expect_false("8" %in% known_difference_keys(forms, "E59", spec))
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true("vegan" %in% names(calc$result$provenance$packages))
  w <- writeup_text(forms$forms[["E59"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "PERMANOVA", fixed = TRUE)
})

test_that("the aligned rank transform with a within-participants factor (E8, E55, E20) builds Spower specs and names the design", {
  for (id in c("E8", "E55", "E20")) {
    fields <- form_fields(form_groups(forms, id))
    by_id <- function(f) Filter(function(x) identical(x$id, f), fields)[[1]]
    expect_true(field_applies(by_id("score_shape"), list(test_version = "aligned_rank_transform")), label = id)
    values <- modifyList(form_examples[[id]], list(test_version = "aligned_rank_transform", score_shape = "skewed", goal = "power", n = "60"))
    expect_equal(form_problems(fields, values), character(), label = id)
    spec <- build_spec(forms, id, fields, values)
    expect_identical(spec$target_test$method, "aligned_rank_transform", label = id)
    expect_null(spec$options$method, label = id)
  }
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E8"))
  values <- modifyList(form_examples$E8, list(test_version = "aligned_rank_transform", score_shape = "skewed", goal = "power", n = "60"))
  spec <- build_spec(forms, "E8", fields, values)
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E8"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "aligned rank transform ANOVA", fixed = TRUE)
  expect_match(w[["short"]], "between participants", fixed = TRUE)
})

test_that("negative binomial regression (E28's model choice) asks for the overdispersion and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E28"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_true(field_applies(by_id("dispersion"), list(count_model = "negative_binomial")))
  expect_false(field_applies(by_id("dispersion"), list(count_model = "wald_z")))
  plain <- build_spec(forms, "E28", fields, form_examples$E28)
  expect_null(plain$population$dispersion)
  values <- modifyList(form_examples$E28, list(count_model = "negative_binomial", dispersion = "0.5", goal = "power", n = "300"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E28", fields, values)
  expect_identical(spec$target_test$method, "negative_binomial")
  expect_equal(spec$population$dispersion, 0.5)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E28"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "negative binomial regression", fixed = TRUE)
})

test_that("one regression coefficient (E24's third question) asks how it is tested and reaches pwrss or Spower", {
  fields <- form_fields(form_groups(forms, "E24"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_false(field_applies(by_id("coef_test"), list(question = "r2_increase")))
  expect_false(field_applies(by_id("variance_ratio"), list(question = "single_coefficient", coef_test = "f_test")))
  expect_true(field_applies(by_id("variance_ratio"), list(question = "single_coefficient", coef_test = "ols_hc3")))
  expect_true(field_applies(by_id("quantile"), list(question = "single_coefficient", coef_test = "quantile_regression")))
  values <- modifyList(form_examples$E24, list(question = "single_coefficient", X_label = "Sleep", partial_r2 = "0.05", predictors_total = "3",
    coef_test = "f_test", r2_full = NULL, r2_reduced = NULL, predictors_tested = NULL, goal = "power", n = "150"))
  expect_equal(form_problems(fields, values), character())
  usual <- build_spec(forms, "E24", fields, values)
  expect_identical(usual$template, "single_coefficient")
  expect_identical(usual$target_test$effect, "coefficient")
  expect_null(usual$population$variance_ratio)
  robust <- build_spec(forms, "E24", fields, modifyList(values, list(coef_test = "ols_hc3", variance_ratio = "2", error_shape = "skewed")))
  expect_identical(robust$target_test$method, "ols_hc3")
  expect_equal(robust$population$variance_ratio, 2)
  expect_identical(robust$population$error_shape, "skewed")
  expect_null(robust$population$quantile)
  skip_without_run()
  calc <- run_calculation(usual, run, seed = 1L)
  # Measured predictors (Departure 39) by powerkit's formula; set
  # predictors by pwrss.
  expect_identical(usual$target_test$predictor_model, "random")
  expect_identical(calc$result$provenance$backend, "stats")
  expect_identical(names(departures_for(forms, "E24", usual)), "39")
  set <- build_spec(forms, "E24", fields, modifyList(values, list(predictor_model = "fixed")))
  expect_identical(run_calculation(set, run, seed = 1L)$result$provenance$backend, "pwrss")
  expect_length(departures_for(forms, "E24", set), 0)
  expect_length(departures_for(forms, "E24", robust), 0)
  robust$options$nrep <- 100L
  calc <- run_calculation(robust, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E24"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "HC3 robust standard errors", fixed = TRUE)
})

test_that("zero-inflated regression (E28's model choice) asks for the extra zeros and the part tested, and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E28"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  for (id in c("zero_prob", "zero_odds_ratio", "count_part")) {
    expect_true(field_applies(by_id(id), list(count_model = "zero_inflated_poisson")), label = id)
    expect_false(field_applies(by_id(id), list(count_model = "negative_binomial")), label = id)
  }
  expect_true(field_applies(by_id("dispersion"), list(count_model = "zero_inflated_negative_binomial")))
  expect_false(field_applies(by_id("dispersion"), list(count_model = "zero_inflated_poisson")))
  plain <- build_spec(forms, "E28", fields, form_examples$E28)
  expect_null(plain$population$zero_prob)
  expect_identical(plain$target_test$effect, "rate_ratio")
  values <- modifyList(form_examples$E28, list(count_model = "zero_inflated_negative_binomial", dispersion = "0.5", zero_prob = "0.3",
    zero_odds_ratio = "1.5", count_part = "rate_and_zero", goal = "power", n = "300"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E28", fields, values)
  expect_identical(spec$target_test$effect, "rate_and_zero")
  expect_equal(spec$population$zero_prob, 0.3)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E28"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "zero-inflated negative binomial regression", fixed = TRUE)
})

test_that("multinomial logistic regression (E70) takes shares or odds ratios and a test of one category, and reaches Spower", {
  fields <- form_fields(form_groups(forms, "E70"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_true(field_applies(by_id("odds_ratios"), list(effect_as = "odds_ratios")))
  expect_false(field_applies(by_id("probabilities_second"), list(effect_as = "odds_ratios")))
  expect_false(field_applies(by_id("category"), list(multinomial_test = "likelihood_ratio")))
  plain <- build_spec(forms, "E70", fields, form_examples$E70)
  expect_identical(plain$target_test$method, "likelihood_ratio")
  expect_null(plain$population$odds_ratios)
  expect_null(plain$target_test$category)
  values <- modifyList(form_examples$E70, list(effect_as = "odds_ratios", odds_ratios = "1.5, 1.2", multinomial_test = "wald_z",
    category = "online search", goal = "power", n = "300"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E70", fields, values)
  expect_null(spec$population$probabilities_second)
  expect_equal(unlist(spec$population$odds_ratios), c(1.5, 1.2))
  # The category is matched to the outcome's own spelling.
  expect_identical(spec$target_test$category, "Online search")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  expect_true(all(calc$result$check_run$ok))
  w <- writeup_text(forms$forms[["E70"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "multinomial logistic regression", fixed = TRUE)
})

test_that("Friedman's test on E54 and shaped scores for the rank correlations on E4 reach the engine and the write-up", {
  fields <- form_fields(form_groups(forms, "E54"))
  values <- modifyList(form_examples$E54, list(test_version = "friedman", score_shape = "skewed", method = NULL, goal = "power", n = "30"))
  spec <- build_spec(forms, "E54", fields, values)
  expect_identical(spec$target_test$method, "friedman")
  expect_identical(spec$population$score_shape, "skewed")
  expect_null(spec$options$method)
  expect_match(rank_test_name(spec), "Friedman's test, simulated assuming skewed deviations from each person's own level", fixed = TRUE)
  expect_length(departures_for(forms, "E54", spec), 0)
  by_id <- function(fields, id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_false(field_applies(by_id(fields, "score_shape"), list(test_version = "anova_f")))
  fields4 <- form_fields(form_groups(forms, "E4"))
  expect_true(field_applies(by_id(fields4, "score_shape"), list(method = "kendall")))
  expect_false(field_applies(by_id(fields4, "score_shape"), list(method = "pearson")))
  spec4 <- build_spec(forms, "E4", fields4, modifyList(form_examples$E4, list(method = "spearman", score_shape = "heavy_tailed", goal = "power", n = "60")))
  expect_identical(spec4$population$score_shape, "heavy_tailed")
  expect_match(rank_correlation_name(spec4), "a test of Spearman's rho, simulated assuming heavy-tailed scores", fixed = TRUE)
  # Neither the formula's departures nor the formula-based explore panel apply.
  expect_false(any(c("9", "10") %in% names(departures_for(forms, "E4", spec4))))
  expect_null(explore_effect(spec4))
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_match(calc$result$provenance$backend_function, "friedman.test", fixed = TRUE)
  calc4 <- run_calculation(spec4, run, seed = forms$default_seed)
  expect_identical(calc4$status, "ok")
  expect_match(calc4$result$provenance$backend_function, "heavy-tailed", fixed = TRUE)
})

test_that("repeated measures with an SD per condition, a correlation per pair and a correction (E54)", {
  fields <- form_fields(form_groups(forms, "E54"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  expect_false(field_applies(by_id("sds"), list(spread = "same")))
  expect_true(field_applies(by_id("correction"), list(spread = "differ")))
  values <- modifyList(form_examples$E54, list(spread = "differ", sd = NULL, r = NULL, sds = "100, 120, 150",
    rs = "0.8, 0.5, 0.6", correction = "GG", gg_method = "exact", goal = "power", n = "30"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E54", fields, values)
  expect_equal(as.numeric(unlist(spec$population$sd)), c(100, 120, 150))
  expect_equal(as.numeric(unlist(spec$population$r)), c(0.8, 0.5, 0.6))
  expect_identical(spec$target_test$correction, "GG")
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_false(is.null(calc$result$manova))
  text <- paste(writeup_text(forms$forms$E54, spec, calc$result, fields, modifyList(values, list(just_type = "smallest_effect_of_interest",
    just_source = "A pilot"))), collapse = " ")
  expect_match(text, "with the Greenhouse-Geisser correction for sphericity", fixed = TRUE)
  # A wrong number of correlations is reported against the field shown.
  bad <- build_spec(forms, "E54", fields, modifyList(values, list(rs = "0.8, 0.5")))
  check <- check_spec(bad, Filter(function(f) field_applies(f, values), fields))
  expect_match(check$problems, "Correlations between conditions", fixed = TRUE, all = FALSE)
})

test_that("mixed and two-factor within designs take an SD per cell, correlations per pair and a correction (E8, E55, E20)", {
  cases <- list(
    E8 = list(spread = "differ", sd = NULL, r = NULL, metric = "raw", s11 = "1", s12 = "1.2", s21 = "1", s22 = "1.5", r1 = "0.6", r2 = "0.4"),
    E55 = list(spread = "differ", sd = NULL, r = NULL, sds = "6, 7, 8\n6, 8, 10", rs = "0.6, 0.4, 0.6", correction = "GG", gg_method = "exact"),
    E20 = list(spread = "differ", sd = NULL, r = NULL, sds = "80, 90, 100\n80, 90, 100",
               rs = paste(rep("0.5", 15), collapse = ", "), correction = "HF", gg_method = "exact")
  )
  for (ep in names(cases)) {
    fields <- form_fields(form_groups(forms, ep))
    values <- modifyList(form_examples[[ep]], c(cases[[ep]], list(goal = "power", n = "40")))
    expect_equal(form_problems(fields, values), character(), info = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_gt(length(unlist(spec$population$sd)), 1)
    expect_gt(length(unlist(spec$population$r)), 1)
    if (ep != "E8") expect_identical(spec$target_test$correction, cases[[ep]]$correction)
    # With one SD and one correlation, nothing changes.
    same <- build_spec(forms, ep, fields, modifyList(form_examples[[ep]], list(goal = "power", n = "40")))
    expect_length(unlist(same$population$sd), 1)
    expect_null(same$target_test$correction)
  }
  skip_without_run()
  ep <- "E55"
  fields <- form_fields(form_groups(forms, ep))
  values <- modifyList(form_examples[[ep]], c(cases[[ep]], list(goal = "power", n = "40")))
  calc <- run_calculation(build_spec(forms, ep, fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_true(all(calc$result$check_run$ok))
  expect_false(is.null(calc$result$manova))
  text <- paste(writeup_text(forms$forms[[ep]], calc$spec, calc$result, fields, modifyList(values, list(just_type = "smallest_effect_of_interest",
    just_source = "A pilot"))), collapse = " ")
  expect_match(text, "with the Greenhouse-Geisser correction for sphericity", fixed = TRUE)
  expect_match(text, "without assuming sphericity", fixed = TRUE)
  expect_no_match(text, "Assuming sphericity", fixed = TRUE)
  expect_match(paste(result_sentences(calc$spec, calc$result), collapse = " "), "need not keep sphericity, with the Greenhouse-Geisser correction", fixed = TRUE)
})

test_that("between-participants ANOVA by its effect size: partial eta-squared, or converted from F, goes to pwrss", {
  for (ep in c("E7", "E18", "E21")) {
    fields <- form_fields(form_groups(forms, ep))
    ids <- vapply(fields, `[[`, "", "id")
    expect_identical(ids[match("metric", ids) + 1], "eta_squared", label = ep)
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    expect_true("eta_squared" %in% names(by_id("metric")$choices), label = ep)
    # The means give way to the effect size.
    effect_values <- list(metric = "eta_squared", goal = "power")
    for (id in intersect(c("means", "m11", "sd", "sd_mode"), ids)) {
      expect_false(field_applies(by_id(id), effect_values), label = paste(ep, id))
    }
    expect_true(field_applies(by_id("eta_squared"), effect_values), label = ep)
    expect_true(field_applies(by_id("conv_df1"), c(effect_values, list(conv_from = "F"))), label = ep)
  }
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(metric = "eta_squared", eta_squared = "0.06", test_version = "anova_f",
    goal = "sample_size", power = "0.8"))
  spec <- build_spec(forms, "E18", fields, values)
  expect_null(spec$population$means)
  expect_equal(spec$population$eta_squared, 0.06)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.ancova")
  text <- paste(writeup_text(forms$forms$E18, spec, calc$result, fields, values), collapse = " ")
  expect_match(text, "The effect tested (partial eta-squared = 0.06", fixed = TRUE)
  expect_match(text, "pwrss::power.f.ancova()", fixed = TRUE)
  # A published F(2, 114) for the factorial card's interaction.
  fields <- form_fields(form_groups(forms, "E21"))
  values <- modifyList(form_examples$E21, list(metric = "eta_squared", effect = "interaction", conv_from = "F",
    conv_value = "4.2", conv_df1 = "2", conv_df = "114", goal = "power", n = "120", just_type = "meta_analysis"))
  calc <- run_calculation(build_spec(forms, "E21", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_equal(calc$result$effect_conversion$converted, effectsize::F_to_eta2(4.2, 2, 114)[[1]])
})

test_that("ANCOVA and three between factors by their effect size: partial eta-squared, as G*Power takes it", {
  for (ep in c("E23", "E56")) {
    fields <- form_fields(form_groups(forms, ep))
    ids <- vapply(fields, `[[`, "", "id")
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    expect_true("eta_squared" %in% names(by_id("metric")$choices), label = ep)
    effect_values <- list(metric = "eta_squared", goal = "power", factors = "oneway_ancova", within = "none")
    for (id in intersect(c("means", "cell_means", "sd", "r", "r2_covariates"), ids)) {
      expect_false(field_applies(by_id(id), effect_values), label = paste(ep, id))
    }
    expect_true(field_applies(by_id("eta_squared"), effect_values), label = ep)
  }
  # The ANCOVA keeps the number of covariates, which takes error df.
  fields <- form_fields(form_groups(forms, "E23"))
  expect_true(field_applies(Filter(function(f) identical(f$id, "covariates"), fields)[[1]], list(metric = "eta_squared")))
  values <- modifyList(form_examples$E23, list(metric = "eta_squared", eta_squared = "0.06", covariates = "2",
    goal = "power", n = "150"))
  spec <- build_spec(forms, "E23", fields, values)
  expect_null(spec$population$means)
  expect_null(spec$population$r2_covariates)
  expect_equal(spec$population$covariates, 2)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.ancova")
  # Three factors, all between participants; with a within factor the
  # engine says to give the means.
  fields <- form_fields(form_groups(forms, "E56"))
  values <- modifyList(form_examples$E56, list(within = "none", metric = "eta_squared", eta_squared = "0.03",
    goal = "power", n = "160"))
  calc <- run_calculation(build_spec(forms, "E56", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  within <- build_spec(forms, "E56", fields, modifyList(values, list(within = "C")))
  check <- check_spec(within, Filter(function(f) field_applies(f, modifyList(values, list(within = "C"))), fields))
  expect_match(check$problems, "every factor is between participants", fixed = TRUE, all = FALSE)
})

test_that("the chi-square tests by their effect size: Cohen's w, as G*Power takes it", {
  for (ep in c("E6", "E48")) {
    fields <- form_fields(form_groups(forms, ep))
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    by_w <- list(chisq_metric = "w", goal = "power")
    expect_false(field_applies(by_id("probabilities"), by_w), label = ep)
    expect_true(field_applies(by_id("w"), by_w), label = ep)
    expect_true(field_applies(by_id("probabilities"), list(chisq_metric = "proportion")), label = ep)
    values <- modifyList(form_examples[[ep]], list(chisq_metric = "w", w = "0.2", goal = "power", n = "200"))
    spec <- build_spec(forms, ep, fields, values)
    expect_null(spec$population$probabilities, label = ep)
    expect_equal(spec$population$w, 0.2, label = ep)
    skip_without_run()
    calc <- run_calculation(spec, run, seed = forms$default_seed)
    expect_identical(calc$status, "ok", label = ep)
    text <- paste(writeup_text(forms$forms[[ep]], spec, calc$result, fields, values), collapse = " ")
    expect_match(text, "Cohen's w = 0.2", fixed = TRUE, label = ep)
  }
})

test_that("repeated-measures and mixed ANOVA by effect size: the screen asks which kind of partial eta-squared", {
  for (ep in c("E54", "E8", "E55")) {
    fields <- form_fields(form_groups(forms, ep))
    ids <- vapply(fields, `[[`, "", "id")
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    expect_identical(ids[match("metric", ids) + 1:2], c("eta_source", "eta_squared"), label = ep)
    source <- by_id("eta_source")
    expect_true(isTRUE(source$required), label = ep)
    expect_null(source$default, label = ep)
    effect <- list(metric = "eta_squared", goal = "power")
    expect_false(field_applies(by_id("eta_r"), c(effect, list(eta_source = "published"))), label = ep)
    expect_true(field_applies(by_id("eta_r"), c(effect, list(eta_source = "planned"))), label = ep)
    # A published F only for the published kind.
    expect_false(field_applies(by_id("conv_from"), c(effect, list(eta_source = "planned"))), label = ep)
    expect_true(field_applies(by_id("conv_from"), c(effect, list(eta_source = "published"))), label = ep)
  }
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E8"))
  values <- modifyList(form_examples$E8, list(metric = "eta_squared", eta_source = "planned", eta_squared = "0.022", eta_r = "0.5",
    effect = "interaction", goal = "power", n = "90"))
  calc <- run_calculation(build_spec(forms, "E8", fields, values), run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.mixed.anova")
})

test_that("moderation by its R-squared change: pwrss's fixed-model test, with its own known difference", {
  fields <- form_fields(form_groups(forms, "E9"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  r2 <- list(interaction_metric = "r2_change", goal = "power")
  for (id in c("r_X_Y", "r_XW_Y", "rel_X")) expect_false(field_applies(by_id(id), r2), label = id)
  expect_true(field_applies(by_id("r2_change"), r2))
  values <- modifyList(form_examples$E9, list(interaction_metric = "r2_change", r2_change = "0.0225", r2_main = "0.0667",
    rel_X = NULL, rel_W = NULL, goal = "power", n = "200"))
  spec <- build_spec(forms, "E9", fields, values)
  expect_identical(spec$population$metric, "r2_change")
  expect_null(spec$population$r_XW_Y)
  expect_null(spec$variables$X$reliability)
  # Known difference 7 on this route, 1 (the simulation's) on the correlations.
  expect_identical(known_difference_keys(forms, "E9", spec), "7")
  expect_identical(known_difference_keys(forms, "E9", build_spec(forms, "E9", fields, form_examples$E9)), "1")
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "pwrss::power.f.regression")
})

test_that("three effects side by side: conservative, the plan's and optimistic", {
  spec <- light_spec("E2", goal = list(type = "sample_size", power = 0.8))
  spec$target_test$method <- "student_t"
  spec$options$nrep <- NULL
  calc <- run_calculation(spec, seed = forms$default_seed)
  html <- as.character(scenarios_ui(calc$spec, calc$result))
  expect_match(html, "What if the true effect is smaller?", fixed = TRUE)
  expect_match(html, "doesn&#39;t suggest values|doesn't suggest values")
  # Only the values given are drawn; the plan's effect always is.
  n <- scenario_n(calc$spec, calc$result, conservative = 0.3, seed = forms$default_seed)
  expect_named(n, c("conservative", "expected"))
  expect_equal(n[["expected"]], calc$result$n_required$n)
  expect_equal(n[["conservative"]], 2 * ceiling(pwr::pwr.t.test(d = 0.3, power = 0.8)$n))
  n <- scenario_n(calc$spec, calc$result, 0.3, 0.6, seed = forms$default_seed)
  df <- scenario_curves(calc$spec, calc$result, 0.3, 0.6, n = n, seed = forms$default_seed)
  expect_setequal(unique(df$scenario), c("conservative", "expected", "optimistic"))
  expect_false(anyNA(df$power))
  at_plan <- df[df$n == n_analysed(calc$result), ]
  expect_equal(nrow(at_plan), 3L)
  expected_power <- pwr::pwr.t.test(n = n_analysed(calc$result) / 2, d = 0.3)$power
  expect_equal(at_plan$power[at_plan$scenario == "conservative"], expected_power)
  expect_lt(at_plan$power[at_plan$scenario == "conservative"], 0.8)
  # Wide enough for the conservative effect to reach the target power.
  expect_gte(max(df$power[df$scenario == "conservative"]), 0.8)
  # The larger effect has more power at every N.
  expect_true(all(df$power[df$scenario == "optimistic"] >= df$power[df$scenario == "conservative"]))
  expect_match(scenario_sentence(calc$spec, n), "For 80% power, conservative needs", fixed = TRUE)
  # Not offered for the smallest detectable effect, or where explore isn't.
  sens <- light_spec("E2", goal = list(type = "sensitivity", n = 100L, power = 0.8))
  sens$target_test$method <- "student_t"
  expect_null(scenarios_ui(sens))
  expect_null(scenarios_ui(light_spec("E7")))
})

test_that("the t-tests take the effect in the measure's own units, and the engine works out d", {
  units <- list(
    E1 = list(effect_units = "raw", raw_mean = "4.5", raw_test_value = "4", raw_sd = "1.25"),
    E2 = list(effect_units = "raw", raw_mean_1 = "3.8", raw_mean_2 = "4.5", raw_sd = "1.2", method = "student_t"),
    E3 = list(effect_units = "raw", raw_mean_1 = "10", raw_mean_2 = "12", raw_sd_kind = "each", raw_sd = "5", raw_r = "0.5")
  )
  expected <- c(E1 = 0.4, E2 = 0.7 / 1.2, E3 = 0.4)
  for (ep in names(units)) {
    values <- modifyList(form_examples[[ep]], units[[ep]])
    fields <- form_fields(form_groups(forms, ep))
    expect_length(form_problems(fields, values), 0)
    spec <- build_spec(forms, ep, fields, values)
    expect_equal(spec$population$metric, "raw", info = ep)
    expect_null(spec$population$d, info = ep)
    spec$goal <- list(type = "power", n = 60L)
    calc <- run_calculation(spec, seed = forms$default_seed)
    expect_equal(calc$status, "ok", info = ep)
    expect_equal(calc$result$effect_from_units$value, expected[[ep]], info = ep)
    expect_match(result_sentences(calc$spec, calc$result)[["detail"]], "From the means and SD you entered, Powerkit worked out", fixed = TRUE)
    w <- writeup_text(forms$forms[[ep]], calc$spec, calc$result, fields,
      modifyList(values, list(just_source = "Smallest difference that matters.")))
    expect_match(w[["short"]], sprintf("= %s)", format(round(expected[[ep]], 3), nsmall = 2)), fixed = TRUE, info = ep)
    expect_match(w[["short"]], "SD = ", fixed = TRUE, info = ep)
  }
  # The paired test: the SD of the differences instead of one SD and r.
  values <- modifyList(form_examples$E3, list(effect_units = "raw", raw_mean_1 = "10", raw_mean_2 = "12",
    raw_sd_kind = "difference", raw_sd_difference = "5"))
  spec <- build_spec(forms, "E3", form_fields(form_groups(forms, "E3")), values)
  expect_equal(spec$population$raw, list(mean_1 = 10, mean_2 = 12, sd_difference = 5))
  # The explore panel works in standardised units, starting from that d.
  spec <- light_spec("E2")
  spec$target_test$method <- "student_t"
  spec$population <- list(metric = "raw", raw = list(mean_1 = 3.8, mean_2 = 4.5, sd = 1.2))
  calc <- run_calculation(spec, seed = forms$default_seed)
  expect_match(as.character(explore_ui(calc$spec, calc$result)), "value=\"0.58\"|data-from=\"0.58\"")
  expect_false(anyNA(explore_curve(calc$spec, calc$result, 0.3, seed = forms$default_seed)$power))
})

test_that("the smallest detectable effect is also given in the measure's own units", {
  spec <- light_spec("E2", goal = list(type = "sensitivity", n = 100L, power = 0.8))
  spec$target_test$method <- "student_t"
  spec$options$nrep <- NULL
  spec$population <- list(metric = "raw", raw = list(mean_1 = 0, mean_2 = 0, sd = 1.2))
  calc <- run_calculation(spec, seed = forms$default_seed)
  expect_match(result_sentences(calc$spec, calc$result)[["detail"]], "In your outcome's own units, that is a difference of", fixed = TRUE)
})

test_that("the plain reading of power never rounds a target up to every study", {
  expect_match(plain_reading(0.9), "about 9 in 10 studies", fixed = TRUE)
  expect_match(plain_reading(0.8), "about 8 in 10 studies", fixed = TRUE)
  expect_match(plain_reading(0.95), "about 95 in 100 studies", fixed = TRUE)
  expect_match(plain_reading(0.85), "about 85 in 100 studies", fixed = TRUE)
  expect_match(plain_reading(0.999), "about 99 in 100 studies", fixed = TRUE)
})

test_that("every folded departure exists, and folding never hides one that changes the answer", {
  folded <- unlist(forms$departures_folded)
  expect_true(all(folded %in% names(forms$departures)))
  # Departures 1, 5, 6, 7, 10, 12 and 13 change the number a user would compare.
  expect_false(any(c("1", "5", "6", "7", "10", "12", "13") %in% folded))
})

test_that("a group treatment trial (only condition 2 in groups) runs on powertools' irgtt functions from the same screen", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E34"))
  values <- modifyList(form_examples$E34, list(assignment = "group_treatment", cluster_size_grouped = "8"))
  values$cluster_size <- NULL; values$cluster_size_sd <- NULL
  spec <- build_spec(forms, "E34", fields, values)
  expect_identical(spec$template, "group_treatment")
  expect_identical(spec$target_test$method, "cluster_t")
  expect_null(spec$population$cluster_size_sd)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$status, "ok")
  expect_match(calc$result$provenance$backend_function, "Welch-Satterthwaite df", fixed = TRUE)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "Only the condition delivered in groups is clustered", fixed = TRUE)
  w <- writeup_text(forms$forms$E34, calc$spec, calc$result, fields, modifyList(values, list(just_source = "A pilot study.")))
  expect_match(w[["short"]], "randomised individually", fixed = TRUE)
  # A yes/no outcome: the test of the difference in proportions, with the ICC.
  values_bin <- modifyList(values, list(outcome_type = "proportion", p1 = "0.3", p2 = "0.45", icc_grouped = "0.05"))
  values_bin$d <- NULL; values_bin$icc <- NULL
  spec_bin <- build_spec(forms, "E34", fields, values_bin)
  expect_identical(spec_bin$target_test$effect, "proportion_difference")
  expect_identical(spec_bin$target_test$method, "z_test")
  expect_identical(spec_bin$population$icc, 0.05)
  calc_bin <- run_calculation(spec_bin, run, seed = 1L)
  expect_identical(calc_bin$status, "ok")
  expect_identical(calc_bin$result$provenance$backend_function, "powertools::irgtt.bin")
})

test_that("departures 14 and 38 show only for a group treatment trial with a score (14 for its smallest detectable d)", {
  base <- list(design = "cluster_trial", template = "group_treatment", population = list(metric = "standardised"),
               target_test = list(method = "cluster_t"), goal = list(type = "sensitivity"))
  expect_true(any(grepl("0.346", departures_for(forms, "E34", base), fixed = TRUE)))
  # Departure 38 (Satterthwaite's df) shows for every goal of a group
  # treatment trial with a score; 14 only for the smallest detectable d.
  expect_identical(names(departures_for(forms, "E34", modifyList(base, list(goal = list(type = "sample_size"))))), "38")
  expect_length(departures_for(forms, "E34", modifyList(base, list(template = "multisite"))), 0)
  expect_length(departures_for(forms, "E34", modifyList(base, list(population = list(metric = "proportion")))), 0)
})

test_that("a baseline score on the grouped-designs screen reaches powertools, and the between-group value can start as the within", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E34"))
  values <- modifyList(form_examples$E34, list(adjust_baseline = "yes", baseline_within = "0.36"))
  spec <- build_spec(forms, "E34", fields, values)
  expect_identical(spec$population$baseline_r2_within, 0.36)
  expect_identical(spec$population$baseline_r2_between, 0.36)
  spec2 <- build_spec(forms, "E34", fields, modifyList(values, list(baseline_between = "0.6")))
  expect_identical(spec2$population$baseline_r2_between, 0.6)
  calc <- run_calculation(spec2, run, seed = 1L)
  expect_identical(calc$status, "ok")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["detail"]], "adjustment for the baseline score", fixed = TRUE)
  w <- writeup_text(forms$forms$E34, calc$spec, calc$result, fields, modifyList(values, list(just_source = "A pilot study.")))
  expect_match(w[["short"]], "0.6 of the variance between the groups' averages", fixed = TRUE)
  # No baseline: nothing is passed.
  expect_null(build_spec(forms, "E34", fields, modifyList(values, list(adjust_baseline = "no")))$population$baseline_r2_within)
})

test_that("the simulated data set: offered where the engine has a generator, with its n; said to be unavailable elsewhere", {
  skip_if(is.null(engine_function("simulated_data_available")), "powerkit's engine isn't available here")
  spec_at <- function(name) jsonlite::fromJSON(file.path(repo_dir, "engine", "inst", "specs", paste0(name, ".json")), simplifyVector = FALSE)
  spec <- spec_at("independent_t")
  result <- list(goal_type = "sample_size", n_required = list(n = 128))
  html <- as.character(simulated_data_ui(spec, result))
  expect_match(html, "Simulated data set (CSV, n = 128)", fixed = TRUE)
  expect_match(html, "tells you nothing about your effect", fixed = TRUE)
  expect_equal(simulated_data_n_for(spec, list(goal_type = "power")), spec$goal$n %||% NA_real_)
  # A choice the data set makes that the plan leaves open is said beside it.
  html <- as.character(simulated_data_ui(spec_at("anova_oneway_ancova"), result))
  expect_match(html, "The covariate, Covariate, is drawn as a standard normal score", fixed = TRUE)
  html <- as.character(simulated_data_ui(spec_at("sem_model_fit"), result))
  expect_match(html, "A simulated data set isn't available for this design yet.", fixed = TRUE)
  expect_no_match(html, "download_simulated_data", fixed = TRUE)
})

test_that("moderated mediation with two mediators (E40) builds a valid spec for either link", {
  skip_without_run()
  validate <- engine_function("validate_spec", file.path(repo_dir, "engine"))
  fields <- form_fields(form_groups(forms, "E40"))
  expect_equal(form_problems(fields, form_examples$E40), character())
  spec <- build_spec(forms, "E40", fields, form_examples$E40)
  expect_identical(spec$template, "process_7")
  expect_identical(spec$target_test$path, "X->M1->Y")
  expect_true(all(c("XW->M1", "XW->M2", "W->M1") %in% names(spec$population$paths)))
  expect_false(any(c("M1W->Y", "W->Y") %in% names(spec$population$paths)))
  expect_identical(spec$variables$W$label, "Autonomy")
  expect_s3_class(validate(spec), "powerkit_spec")

  values <- modifyList(form_examples$E40, list(stage = "process_14", p_W_Y = "-0.1", p_M1W_Y = "0.15", p_M2W_Y = "0.1",
                                               target_path = "X->M2->Y"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E40", fields, values)
  expect_identical(spec$template, "process_14")
  expect_true(all(c("M1W->Y", "M2W->Y", "W->Y") %in% names(spec$population$paths)))
  expect_false(any(c("XW->M1", "W->M1") %in% names(spec$population$paths)))
  expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("a meta-analysis with the Hartung-Knapp test (E61's default) is simulated and states Departure 18", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E61"))
  expect_identical(Filter(function(f) identical(f$id, "meta_test"), fields)[[1]]$default, "hartung_knapp")
  spec <- build_spec(forms, "E61", fields, form_examples$E61)
  expect_identical(spec$target_test$test, "hartung_knapp")
  spec$goal <- list(type = "power", n = 10L)
  spec$options$nrep <- 200L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$method, "simulation")
  sentences <- result_sentences(spec, calc$result)
  expect_match(sentences[["headline"]], "the Hartung-Knapp test", fixed = TRUE)
  expect_match(sentences[["detail"]], "Simulated", fixed = TRUE)
  expect_true(any(grepl("Hartung-Knapp test unless you choose otherwise", departures_for(forms, "E61", spec), fixed = TRUE)))
  expect_false("9" %in% known_difference_keys(forms, "E61", spec))
})

test_that("a planned meta-analysis (E61) reports studies, not participants, and states Known difference 9", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E61"))
  values <- modifyList(form_examples$E61, list(goal = "sample_size", power = "0.8", meta_test = "z"))
  spec <- build_spec(forms, "E61", fields, values)
  expect_identical(spec$design, "meta_analysis")
  expect_null(spec$options$attrition)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend_function, "metapower::mpower")
  sentences <- result_sentences(spec, calc$result)
  expect_match(sentences[["headline"]], sprintf("You need %s studies", calc$result$n_required$n), fixed = TRUE)
  expect_no_match(sentences[["headline"]], "participants in total", fixed = TRUE)
  expect_match(sentences[["headline"]], "the z test", fixed = TRUE)
  expect_match(sentences[["detail"]], "Jackson and Turner (2017)", fixed = TRUE)
  expect_true("9" %in% known_difference_keys(forms, "E61", spec))
  # The closing questions ask for the number of studies and leave out lost participants.
  closing <- form_fields(closing_groups(forms, "E61"))
  ids <- vapply(closing, `[[`, "", "id")
  expect_false("attrition" %in% ids)
  expect_identical(Filter(function(f) identical(f$id, "n"), closing)[[1]]$label, "Number of studies")
})

test_that("the MANOVA card takes two factors: the cells' means and the effect go to the engine", {
  fields <- form_fields(form_groups(forms, "E59"))
  values <- modifyList(form_examples$E59, list(manova_factors = "two", A_levels = "Control, Training",
    B_label = "Delivery", B_levels = "Online, In person", manova_effect = "interaction",
    cell_means = "20, 18, 22\n20, 18, 22\n18, 16.5, 20\n16, 15.5, 18", goal = "power", n = "160"))
  expect_length(form_problems(Filter(function(f) field_applies(f, values), fields), values), 0)
  spec <- build_spec(forms, "E59", fields, values)
  expect_identical(spec$variables$B$type, "between_factor")
  expect_identical(spec$target_test$effect, "interaction")
  expect_length(spec$population$means, 4)
  # The one-factor form is unchanged.
  one <- build_spec(forms, "E59", fields, form_examples$E59)
  expect_null(one$variables$B)
  expect_identical(one$target_test$effect, "main_effect_A")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
})

test_that("the several-outcomes designs (E59, E60) draw their result screen", {
  skip_without_run()
  for (ep in c("E59", "E60")) {
    spec <- light_spec(ep, list(type = "power", n = 60L))
    fields <- form_fields(form_groups(forms, ep))
    calc <- run_calculation(spec, run, seed = forms$default_seed)
    expect_identical(calc$status, "ok", label = ep)
    html <- as.character(result_panel_ui(tree, forms, ep, fields, form_examples[[ep]], calc))
    expect_match(html, "the study has", fixed = TRUE, label = ep)
    # Their tests have no sides.
    expect_no_match(html, "two-sided test", fixed = TRUE, label = ep)
  }
})

test_that("a design the engine simulates runs in the background, whatever its card", {
  fields <- form_fields(form_groups(forms, "E61"))
  hk <- build_spec(forms, "E61", fields, form_examples$E61)
  z <- build_spec(forms, "E61", fields, modifyList(form_examples$E61, list(meta_test = "z")))
  expect_true(runs_in_background(forms, "E61", hk, simulates = function(spec) TRUE))
  expect_false(runs_in_background(forms, "E61", z, simulates = function(spec) FALSE))
  expect_false(runs_in_background(forms, "E61", hk, simulates = NULL))
  # A failing check counts as "no", so the app still runs it.
  expect_false(runs_in_background(forms, "E61", hk, simulates = function(spec) stop("no")))
  skip_without_run()
  simulates <- engine_function("runs_simulation", file.path(repo_dir, "engine"))
  expect_true(runs_in_background(forms, "E61", hk, simulates = simulates))
  expect_false(runs_in_background(forms, "E61", z, simulates = simulates))
  # Welch's t-test is worked out by formula by default; simulated on
  # request, it takes a few seconds and stays in the foreground.
  expect_false(simulates(light_spec("E2")))
  welch_simulated <- light_spec("E2")
  welch_simulated$options$method <- "simulation"
  expect_false(runs_in_background(forms, "E2", welch_simulated, simulates = simulates))
  expect_true(simulates(welch_simulated))
})

test_that("a meta-analysis's result, write-up and ethics version count studies and name its test and effect", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E61"))
  values <- modifyList(form_examples$E61, list(goal = "power", n = "10", meta_test = "z"))
  spec <- build_spec(forms, "E61", fields, values)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  html <- as.character(result_panel_ui(tree, forms, "E61", fields, values, calc))
  expect_match(html, "10 studies", fixed = TRUE)
  expect_no_match(html, "10 participants", fixed = TRUE)
  expect_no_match(html, "exact dataset", fixed = TRUE)
  form <- forms$forms$E61
  writeup <- writeup_text(form, spec, calc$result, fields, values)
  expect_match(writeup, "10 studies", fixed = TRUE)
  expect_no_match(writeup, "participants in total", fixed = TRUE)
  expect_no_match(writeup, ")()", fixed = TRUE)
  ethics <- ethics_text(spec, calc$result, fields, values)
  expect_no_match(ethics, "include 10 participants", fixed = TRUE)
})

test_that("the pair to compare matches the groups' names whatever their case", {
  fields <- form_fields(form_groups(forms, "E18"))
  values <- modifyList(form_examples$E18, list(test_version = "t_test", comparison = "none, PRAISE", p_adjust = "holm",
    method = NULL, goal = "power", n = "90"))
  spec <- build_spec(forms, "E18", fields, values)
  expect_identical(unlist(spec$target_test$comparison), c("None", "Praise"))
})

test_that("tests without sides are not called two-sided", {
  spec <- light_spec("E18")
  expect_no_match(test_text(spec), "two-sided", fixed = TRUE)
  expect_match(test_text(spec), "an F test", fixed = TRUE)
  expect_match(test_text(light_spec("E6")), "a chi-square test", fixed = TRUE)
  expect_match(test_text(light_spec("E2")), "two-sided", fixed = TRUE)
})

test_that("the t-test cards offer a minimum-effect test against a smallest effect of interest", {
  for (ep in c("E1", "E2", "E3")) {
    fields <- form_fields(form_groups(forms, ep))
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    expect_false(field_applies(by_id("margin"), list(method = "t_test", effect_units = "standardised")), label = ep)
    expect_true(field_applies(by_id("margin"), list(method = "minimum_effect", effect_units = "standardised")), label = ep)
    expect_true(field_applies(by_id("raw_margin"), list(method = "minimum_effect", effect_units = "raw")), label = ep)
    effect <- if (ep == "E3") "dz" else "d"
    values <- modifyList(form_examples[[ep]], stats::setNames(list("minimum_effect", "0.2", "0.6", "power", "120", "greater", "standardised"),
      c("method", "margin", effect, "goal", "n", "alternative", "effect_units")))
    spec <- build_spec(forms, ep, fields, values)
    expect_equal(spec$population$margin, 0.2, label = ep)
    expect_identical(spec$target_test$method, "minimum_effect", label = ep)
    skip_without_run()
    calc <- run_calculation(spec, run, seed = forms$default_seed)
    expect_identical(calc$status, "ok", label = ep)
    sentences <- paste(result_sentences(spec, calc$result), collapse = " ")
    expect_match(sentences, "minimum-effect test", fixed = TRUE, label = ep)
    text <- paste(writeup_text(forms$forms[[ep]], spec, calc$result, fields, values), collapse = " ")
    expect_match(text, "as a minimum-effect test against a smallest effect of interest", fixed = TRUE, label = ep)
    expect_match(text, "larger than the smallest effect of interest", fixed = TRUE, label = ep)
  }
})

test_that("the two-group card takes a point-biserial r, as G*Power's point-biserial model does", {
  fields <- form_fields(form_groups(forms, "E2"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  by_r <- list(effect_units = "point_biserial", goal = "sample_size")
  expect_true(field_applies(by_id("r_pb"), by_r))
  expect_false(field_applies(by_id("d"), by_r))
  expect_false(field_applies(by_id("conv_from"), by_r))
  expect_true(field_applies(by_id("conv_from"), list(effect_units = "standardised", goal = "sample_size")))
  values <- modifyList(form_examples[["E2"]], list(effect_units = "point_biserial", r_pb = "0.25", goal = "sample_size",
    power = "0.95", alternative = "greater", method = "student_t"))
  spec <- build_spec(forms, "E2", fields, values)
  expect_equal(spec$population$r, 0.25)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  # G*Power's point-biserial example (r = .25, one-sided, power .95) needs 164.
  expect_equal(calc$result$n_required$n, 164)
  expect_match(paste(result_sentences(spec, calc$result), collapse = " "), "From the point-biserial r of 0.25", fixed = TRUE)
})

test_that("dyadic data: the result and the write-up count pairs, and both kinds of dyad build valid specs", {
  fields <- form_fields(form_groups(forms, "E44"))
  values <- modifyList(form_examples$E44, list(goal = "power", n = "120"))
  spec <- build_spec(forms, "E44", fields, values)
  expect_identical(spec$population$distinguishable, FALSE)
  distinct <- modifyList(values, list(distinguishable = "true", member_1 = "Woman", member_2 = "Man", actor = NULL, partner = NULL,
    actor_1 = "-0.3", actor_2 = "-0.25", partner_12 = "-0.1", partner_21 = "-0.2", apim_effect_d = "partner_21"))
  spec_d <- build_spec(forms, "E44", fields, distinct)
  expect_identical(spec_d$population$distinguishable, TRUE)
  expect_identical(unlist(spec_d$population$members), c("Woman", "Man"))
  expect_identical(spec_d$target_test$effect, "partner_21")
  skip_without_run()
  spec$options$nrep <- 200L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  html <- as.character(result_panel_ui(tree, forms, "E44", fields, values, calc))
  expect_match(html, "120 pairs", fixed = TRUE)
  expect_no_match(html, "120 participants", fixed = TRUE)
})

test_that("2 x 2 ANOVA (E7): the Bayes factor of the effect, as JASP's inclusion Bayes factor, simulated", {
  fields <- form_fields(form_groups(forms, "E7"))
  values <- modifyList(form_examples$E7, list(test_version = "bayes_factor", evidence_threshold = "10", prior_scale = "0.5",
    inclusion = "matched_models", goal = "power", n = "200"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E7", fields, values)
  expect_identical(spec$target_test$method, "bayes_factor")
  expect_identical(spec$target_test$inclusion, "matched_models")
  expect_null(spec$options$method)
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$bayes$inclusion, "matched_models")
})

test_that("ANCOVA (E23): the Bayes factor of the effect, as JASP's Bayesian ANCOVA gives it, simulated and written up", {
  fields <- form_fields(form_groups(forms, "E23"))
  values <- modifyList(form_examples$E23, list(test_version = "bayes_factor", evidence_threshold = "10", prior_scale = "0.5",
    prior_scale_covariates = "0.354", inclusion = "all_models", goal = "power", n = "120"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E23", fields, values)
  expect_identical(spec$target_test$method, "bayes_factor")
  expect_equal(spec$target_test$prior_scale, 0.5)
  expect_equal(spec$target_test$prior_scale_covariates, 0.354)
  expect_identical(spec$target_test$inclusion, "all_models")
  expect_null(spec$target_test$alpha)
  # Shieh's method against G*Power (Known difference 15) is about the F test.
  expect_false("15" %in% known_difference_keys(forms, "E23", spec))
  expect_true("15" %in% known_difference_keys(forms, "E23", build_spec(forms, "E23", fields, form_examples$E23)))
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$bayes$prior_scale_covariates, 0.354)
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], "with a Bayes factor ANCOVA (evidence threshold: an inclusion Bayes factor of at least 10, across all models", fixed = TRUE)
  expect_match(words[["headline"]], "on the covariates' slopes, r scale 0.354", fixed = TRUE)
  w <- writeup_text(forms$forms$E23, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "was conducted for a Bayes factor ANCOVA (default Bayes factors with a Cauchy analysis prior of r scale 0.5", fixed = TRUE)
  expect_match(w[["short"]], "If there were no effect, the probability of evidence at the threshold for its absence", fixed = TRUE)
  expect_no_match(w[["short"]], "association", fixed = TRUE)
})

test_that("the factorial ANOVAs' Bayes factor names its test in the write-up, and the no-effect side says effect, not association", {
  fields <- form_fields(form_groups(forms, "E7"))
  values <- modifyList(form_examples$E7, list(test_version = "bayes_factor", evidence_threshold = "10", prior_scale = "0.5",
    inclusion = "all_models", goal = "power", n = "200"))
  spec <- build_spec(forms, "E7", fields, values)
  expect_match(test_text(spec), "^a Bayes factor between-participants ANOVA \\(evidence threshold: an inclusion Bayes factor of at least 10")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  w <- writeup_text(forms$forms$E7, calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "was conducted for a Bayes factor between-participants ANOVA \\(target effect: the interaction of [^)]+ and [^)]+\\) \\(default Bayes factors")
  expect_match(w[["short"]], "(from 100 simulated studies with no effect)", fixed = TRUE)
  expect_match(bayes_sentence(calc$spec, calc$result)[[1]], "If there were no effect, a study of 200", fixed = TRUE)
})

test_that("dyadic data with a pair-level moderator: the screen builds W, its paths and the joint test", {
  fields <- form_fields(form_groups(forms, "E44"))
  values <- modifyList(form_examples$E44, list(goal = "power", n = "200", apim_moderator = "yes", W_label = "Relationship length",
    moderation = "0.15", w_y = "0.2", r_xw = "0.1", apim_effect_w = "actor_and_moderation"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E44", fields, values)
  expect_identical(spec$variables$W, list(type = "continuous", label = "Relationship length"))
  expect_equal(spec$population$moderation, 0.15)
  expect_identical(spec$target_test$effect, "actor_and_moderation")
  # Without the moderator, none of its fields reach the spec.
  plain <- build_spec(forms, "E44", fields, modifyList(values, list(apim_moderator = "none")))
  expect_null(plain$variables$W)
  expect_null(plain$population$moderation)
  expect_identical(plain$target_test$effect, "partner")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  expect_true(all(calc$result$check_run$ok))
})

test_that("the t-test and correlation cards find a justified alpha, and say how the errors were weighed", {
  for (ep in c("E1", "E2", "E3", "E4")) {
    fields <- form_fields(form_groups(forms, ep))
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    goal <- Filter(function(f) identical(f$id, "goal"), fields)[[1]]
    expect_true("justified_alpha" %in% names(goal$choices), label = ep)
    values <- modifyList(form_examples[[ep]], list(goal = "justified_alpha", n = "64", cost_ratio = "4",
      method = if (ep == "E2") "student_t" else form_examples[[ep]]$method,
      error_rule = "minimize", prior_odds = "1"))
    expect_true(field_applies(by_id("cost_ratio"), values))
    expect_false(field_applies(by_id("cost_ratio"), list(goal = "power")))
    spec <- build_spec(forms, ep, fields, values)
    expect_identical(spec$goal$type, "justified_alpha")
    expect_equal(spec$goal$cost_ratio, 4)
    skip_without_run()
    calc <- run_calculation(spec, run, seed = forms$default_seed)
    expect_identical(calc$status, "ok", label = ep)
    j <- calc$result$justified_alpha
    text <- paste(result_sentences(spec, calc$result), collapse = " ")
    expect_match(text, sprintf("is alpha = %s", format(signif(j$alpha, 3))), fixed = TRUE)
    expect_match(text, "weighted 4 times as heavily as a missed effect", fixed = TRUE)
    expect_match(text, "JustifyAlpha's optimal_alpha()", fixed = TRUE)
  }
})

test_that("precision planning (E46) gives the sample size for an interval width, or the width at n, and words it without power", {
  skip_without_run()
  fields_of <- function(v) form_fields(form_groups(forms, "E46"))
  calc_of <- function(v) {
    fields <- fields_of(v)
    expect_length(form_problems(fields, v), 0)
    spec <- build_spec(forms, "E46", fields, v)
    list(calc = run_calculation(spec, run, seed = 1L), fields = fields, values = v)
  }
  # A proportion (presize's prec_prop(), Wilson's interval).
  out <- calc_of(form_examples$E46)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$goal, list(width = 0.1, type = "precision"))
  expect_equal(calc$spec$target_test$alpha, 0.05)
  expect_identical(calc$result$provenance$backend, "presize")
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("With %s participants, the 95%% Wilson confidence interval for the proportion Reports burnout is expected to be no wider than 0.1.",
    whole(calc$result$precision$n)), fixed = TRUE)
  expect_no_match(paste(words, collapse = " "), "\\bpower\\b", ignore.case = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E46", out$fields, out$values, calc))
  expect_match(html, "Your result", fixed = TRUE)
  expect_match(html, "presize", fixed = TRUE)
  expect_no_match(html, "justified|adequate|sufficient power|well-powered", ignore.case = TRUE)
  w <- precision_writeup(forms$forms$E46, calc$spec, calc$result, out$fields, out$values)
  expect_match(w[["short"]], "for precision rather than power", fixed = TRUE)
  expect_match(w[["short"]], "presize (version", fixed = TRUE)
  expect_match(w[["ethics"]], "not from a power analysis", fixed = TRUE)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
  # The width at a given sample size, for a correlation.
  v <- modifyList(form_examples$E46, list(estimate = "correlation", C_label = "Sleep", Y_label = "Mood", r = "0.3", r_method = "spearman",
    goal = "precision_width", n = "150"))
  v$width <- NULL
  calc <- calc_of(v)$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$goal, list(n = 150L, type = "precision"))
  expect_identical(calc$spec$target_test$method, "spearman")
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]], "With 150 participants, the 95% confidence interval for Spearman's rho between Sleep and Mood would be about", fixed = TRUE)
  # Cohen's d between two groups with assurance (MBESS).
  skip_if_not_installed("MBESS")
  v <- modifyList(form_examples$E46, list(estimate = "two_groups", X_label = "Condition", X_level1 = "Control", X_level2 = "Training",
    Y_label = "Recall", d = "0.5", width = "0.4", width_target = "assurance", assurance = "0.8"))
  out <- calc_of(v)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$target_test$method, "noncentral_t")
  expect_identical(calc$result$provenance$backend, "MBESS")
  n <- calc$result$precision$n
  expect_match(result_sentences(calc$spec, calc$result)[["headline"]],
    sprintf("With %s participants in total (%s per group), the 95%% noncentral t confidence interval for Cohen's d for the difference in Recall between Control and Training would be no wider than 0.4 in 80%% of studies like this.", whole(n), whole(n / 2)), fixed = TRUE)
  expect_match(precision_writeup(forms$forms$E46, calc$spec, calc$result, out$fields, out$values)[["short"]], "with 80% assurance", fixed = TRUE)
  expect_equal(simulated_data_n_for(calc$spec, calc$result), n)
  expect_match(as.character(result_panel_ui(tree, forms, "E46", out$fields, out$values, calc)), "download_simulated_data", fixed = TRUE)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
})

test_that("the result leads with one figure, the same number as its sentence", {
  skip_without_run()
  for (ep in c("E1", "E2", "E3", "E4", "E5", "E6", "E18", "E24")) {
    for (goal in list(list(type = "sample_size", power = 0.8), list(type = "power", n = 60L))) {
      calc <- run_calculation(light_spec(ep, goal), seed = forms$default_seed)
      expect_identical(calc$status, "ok", info = ep)
      fig <- result_figure(calc$spec, calc$result)
      expect_false(is.null(fig), info = paste(ep, goal$type))
      # The figure is the number the sentence gives, never a new one.
      expect_match(result_sentences(calc$spec, calc$result)[["headline"]], fig$value, fixed = TRUE, info = paste(ep, goal$type))
    }
  }
  calc <- run_calculation(light_spec("E2", list(type = "sample_size", power = 0.8)), seed = forms$default_seed)
  fig <- result_figure(calc$spec, calc$result)
  expect_equal(fig$label, "participants in total")
  expect_match(fig$sub, "per group$")
  fields <- form_fields(form_groups(forms, "E2"))
  html <- as.character(result_hero_ui(calc$spec, calc$result, fields, form_examples$E2))
  expect_match(html, "result-figure-value", fixed = TRUE)
  expect_match(html, "Target power 80%", fixed = TRUE)
  expect_match(html, "Assuming", fixed = TRUE)
  # A design with no single figure keeps the sentence alone.
  expect_null(result_figure(list(design = "x"), list(goal_type = "something_else")))
})

test_that("power just either side of a usual target isn't shown as the target", {
  # Student's t, d = 0.5: 79.52% with 126 people and 80.15% with 128 both
  # rounded to 80%, though only one meets a requirement of 80%.
  expect_identical(power_figure(0.795168), "79.5%")
  expect_identical(power_figure(0.801460), "80.1%")
  expect_identical(power_figure(0.79996), "79.996%")
  expect_identical(power_figure(0.8), "80%")
  expect_identical(power_figure(0.7312), "73%")
  expect_identical(power_figure(0.9496), "94.96%")
  skip_without_run()
  for (n in c(126L, 128L)) {
    fields <- form_fields(form_groups(forms, "E2"))
    v <- modifyList(form_examples$E2, list(method = "student_t", d = "0.5", goal = "power", n = as.character(n), power = NULL))
    calc <- run_calculation(build_spec(forms, "E2", fields, v), seed = forms$default_seed)
    fig <- result_figure(calc$spec, calc$result)
    expect_identical(fig$value, if (n == 126L) "79.5%" else "80.1%")
    expect_match(result_sentences(calc$spec, calc$result)[["headline"]], fig$value, fixed = TRUE)
  }
})

test_that("the result's sections are linked along its top, and the write-up can be copied", {
  skip_without_run()
  calc <- run_calculation(light_spec("E2", list(type = "sample_size", power = 0.8)), seed = forms$default_seed)
  fields <- form_fields(form_groups(forms, "E2"))
  values <- form_examples$E2
  values$just_source <- "A previous study found about this effect."
  html <- as.character(result_panel_ui(tree, forms, "E2", fields, values, calc))
  for (id in c("result-answer", "result-take", "result-how-card")) {
    expect_match(html, sprintf('href="#%s"', id), fixed = TRUE)
    expect_match(html, sprintf('id="%s"', id), fixed = TRUE)
  }
  # "How sure can you be?" is linked only when there is something to show.
  sure <- !is.null(explore_ui(calc$spec, calc$result)) || !is.null(scenarios_ui(calc$spec, calc$result))
  expect_identical(grepl('href="#result-sure"', html, fixed = TRUE), sure)
  expect_identical(grepl('id="result-sure"', html, fixed = TRUE), sure)
  expect_match(html, "pkCopyText(document.getElementById(&#39;writeup_short&#39;).value", fixed = TRUE)
  # The write-up comes before the downloads.
  expect_lt(regexpr("writeup_short", html), regexpr("download_script", html))
})

test_that("the t-tests and the correlation state their critical effect size as an observed value, with its source", {
  run <- engine_function("run_spec")
  skip_if(is.null(run), "engine not available")
  spec <- list(spec_version = "0.1", design = "basic_test", template = "independent_t",
    variables = list(X = list(type = "binary", label = "Group", levels = list("A", "B")), Y = list(type = "continuous", label = "Score")),
    effect_justification = list(type = "smallest_effect_of_interest", source = "Test only."),
    population = list(metric = "standardised", d = 0.5),
    target_test = list(effect = "mean_difference", method = "student_t", alpha = 0.05, alternative = "two_sided"),
    goal = list(type = "power", n = 64L), options = list(seed = 1L))
  result <- run(spec)
  note <- critical_effect_note(spec, result)
  expect_match(note, "N = 64", fixed = TRUE)
  expect_match(note, "Cohen's d beyond ±0.50", fixed = TRUE)
  expect_match(note, "Perugini et al., 2025", fixed = TRUE)
  expect_match(note, "whatever the true effect", fixed = TRUE)
  expect_match(critical_effect_sentence(result), "is an observed Cohen's d beyond ±0.50.", fixed = TRUE)
  one_sided <- list(critical_effect = list(effect_name = "r", value = 0.21, alternative = "less", alpha = 0.05, n = 60))
  expect_match(critical_effect_sentence(one_sided), "r below −0.21", fixed = TRUE)
  expect_null(critical_effect_note(spec, list()))
})

test_that("technical details cover semPower's chi-square and the correlation's t test, and say why a Bayes factor has none", {
  sem <- list(goal_type = "power", curve = data.frame(n = 400, power = 0.9, mcse = 0), provenance = list(method = "exact", backend = "semPower"),
    details = list(statistic = "chi-square", df = 51, critical = 68.67, ncp = 50.9, actual_alpha = NA, source = "semPower::semPower.postHoc"))
  html <- as.character(technical_details_ui(sem))
  expect_match(html, "Test statistic: Chi-square.", fixed = TRUE)
  expect_match(html, "Critical value: Chi-square = 68.7.", fixed = TRUE)
  expect_match(html, "Noncentrality parameter: 50.9.", fixed = TRUE)
  cor <- sem
  cor$provenance$backend <- "pwr"
  cor$details <- list(statistic = "t", df = 78, critical = c(-1.99, 1.99), ncp = NA_real_, actual_alpha = NA,
    source = "Perugini et al.'s (2025) formula", note = "The critical r is ±0.220. pwr's power ... Fisher's z.")
  html <- as.character(technical_details_ui(cor))
  expect_match(html, "Critical value: t = ±1.99 (two-sided).", fixed = TRUE)
  expect_match(html, "The critical r is", fixed = TRUE)
  expect_false(grepl("Noncentrality parameter", html, fixed = TRUE))
  bayes <- sem
  bayes$details <- NULL
  bayes$bayes <- list(threshold = 10)
  bayes$provenance$backend <- "bfpwr"
  expect_match(as.character(technical_details_ui(bayes)), "a Bayes factor design decides by the Bayes factor", fixed = TRUE)
})

test_that("moderated mediation with a yes/no X says the test was found slightly liberal, and nothing else does", {
  binary_x <- list(design = "moderated_mediation", variables = list(X = list(type = "binary"), W = list(type = "continuous")))
  note <- binary_x_modmed_note(binary_x)
  expect_match(note, "5.38% of 20,000", fixed = TRUE)
  expect_match(note, "slightly liberal", fixed = TRUE)
  expect_false(grepl("6.7%", note, fixed = TRUE))
  binary_w <- list(design = "moderated_mediation", variables = list(X = list(type = "continuous"), W = list(type = "binary")))
  expect_null(binary_x_modmed_note(binary_w))
  expect_null(binary_x_modmed_note(list(design = "mediation", variables = list(X = list(type = "binary")))))
})

test_that("time to event: the log-rank test and a Cox regression build valid specs and name their tests", {
  fields <- form_fields(form_groups(forms, "E43"))
  spec <- build_spec(forms, "E43", fields, form_examples$E43)
  expect_identical(spec$template, "log_rank")
  expect_identical(unlist(spec$population$p_event), c(0.4, 0.25))
  cox_values <- modifyList(form_examples$E43, list(question = "cox_predictor", X_level1 = NULL, X_level2 = NULL,
    lr_time = NULL, p_event1 = NULL, p_event2 = NULL, accrual = NULL, follow_up = NULL, allocation_ratio = NULL,
    hazard_ratio = "0.75", event_proportion = "0.3", r2_other = "0.1"))
  cox <- build_spec(forms, "E43", fields, cox_values)
  expect_identical(cox$template, "cox_predictor")
  expect_identical(cox$variables$X$type, "continuous")
  expect_match(test_text(spec), "the two-sided log-rank test", fixed = TRUE)
  expect_match(test_text(cox), "Cox regression", fixed = TRUE)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
  html <- as.character(result_panel_ui(tree, forms, "E43", fields, form_examples$E43, calc))
  expect_match(html, "log-rank", fixed = TRUE)
  calc_cox <- run_calculation(cox, run, seed = forms$default_seed)
  expect_identical(calc_cox$status, "ok")
})

test_that("reliability: the ICC, Cronbach's alpha and kappa build valid specs and name their tests", {
  fields <- form_fields(form_groups(forms, "E69"))
  spec <- build_spec(forms, "E69", fields, form_examples$E69)
  expect_identical(spec$template, "icc")
  expect_match(test_text(spec), "the one-sided test that the ICC is above 0.6", fixed = TRUE)
  alpha_values <- modifyList(form_examples$E69, list(question = "cronbach_alpha", rel_alternative = "two_sided", icc = NULL, icc_null = NULL, icc_raters = NULL,
    reliability = "0.8", reliability_null = "0.7", items = "5"))
  alpha_spec <- build_spec(forms, "E69", fields, alpha_values)
  expect_identical(alpha_spec$population$items, 5L)
  expect_match(test_text(alpha_spec), "Bonett and Wright's two-sided test that Cronbach's alpha differs from 0.7", fixed = TRUE)
  kappa_values <- modifyList(form_examples$E69, list(question = "kappa", rel_alternative = NULL, icc = NULL, icc_null = NULL, icc_raters = NULL,
    Y_levels = "No, Yes", proportions = "0.7, 0.3", kappa_raters = "2", kappa = "0.6", kappa_null = "0.4"))
  kappa_spec <- build_spec(forms, "E69", fields, kappa_values)
  expect_identical(kappa_spec$variables$Y$type, "categorical")
  expect_null(kappa_spec$target_test$alternative)
  skip_without_run()
  for (s in list(spec, alpha_spec, kappa_spec)) {
    calc <- run_calculation(s, run, seed = forms$default_seed)
    expect_identical(calc$status, "ok", label = s$template)
  }
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  html <- as.character(result_panel_ui(tree, forms, "E69", fields, form_examples$E69, calc))
  expect_match(html, "ICC", fixed = TRUE)
})

test_that("the ICC is planned by the F test's exact power by default and says so (Departure 29)", {
  fields <- form_fields(form_groups(forms, "E69"))
  spec <- build_spec(forms, "E69", fields, form_examples$E69)
  expect_identical(spec$target_test$method, "icc_test")
  expect_true("29" %in% names(departures_for(forms, "E69", spec)))
  walter <- build_spec(forms, "E69", fields, modifyList(form_examples$E69, list(icc_method = "icc_walter")))
  expect_identical(walter$target_test$method, "icc_walter")
  expect_false("29" %in% names(departures_for(forms, "E69", walter)))
  alpha <- build_spec(forms, "E69", fields, modifyList(form_examples$E69, list(question = "cronbach_alpha", icc = NULL, icc_null = NULL, icc_raters = NULL,
    reliability = "0.85", reliability_null = "0.7", items = "10")))
  expect_false("29" %in% names(departures_for(forms, "E69", alpha)))
  # Departure 34 (both tails for alpha) is for a two-sided test of alpha.
  expect_false("34" %in% names(departures_for(forms, "E69", spec)))
  alpha_two <- build_spec(forms, "E69", fields, modifyList(form_examples$E69, list(question = "cronbach_alpha", rel_alternative = "two_sided",
    icc = NULL, icc_null = NULL, icc_raters = NULL, reliability = "0.85", reliability_null = "0.7", items = "10")))
  expect_true("34" %in% names(departures_for(forms, "E69", alpha_two)))
  alpha_one <- build_spec(forms, "E69", fields, modifyList(form_examples$E69, list(question = "cronbach_alpha", rel_alternative = "greater",
    icc = NULL, icc_null = NULL, icc_raters = NULL, reliability = "0.85", reliability_null = "0.7", items = "10")))
  expect_false("34" %in% names(departures_for(forms, "E69", alpha_one)))
  skip_without_run()
  exact <- run_calculation(spec, run, seed = forms$default_seed)
  approx <- run_calculation(walter, run, seed = forms$default_seed)
  expect_identical(exact$status, "ok")
  expect_identical(exact$result$provenance$backend, "stats")
  expect_identical(approx$result$provenance$backend, "ICC.Sample.Size")
  # Size of the difference: the approximation asks for one more subject here.
  expect_equal(approx$result$n_required$n - exact$result$n_required$n, 1)
})

test_that("Bland-Altman limits of agreement: simulated by default on the preview and R script route, Lu et al.'s formula calculates here", {
  fields <- form_fields(form_groups(forms, "E69"))
  values <- modifyList(form_examples$E69, list(question = "bland_altman", rel_alternative = NULL, icc = NULL, icc_null = NULL, icc_raters = NULL,
    Y_label = "Systolic blood pressure (mmHg)", ba_bias = "0.5", ba_sd = "2.5", ba_margin = "8", agree_level = "0.95", ba_method = "mover"))
  spec <- build_spec(forms, "E69", fields, values)
  expect_identical(spec$template, "bland_altman")
  expect_identical(spec$target_test$method, "mover")
  expect_identical(spec$target_test$agree_level, 0.95)
  expect_null(spec$target_test$alternative)
  expect_match(test_text(spec), "the Bland-Altman 95% limits of agreement, both within plus and minus 8 at the outer ends of their two-sided 95% MOVER confidence intervals", fixed = TRUE)
  expect_true(runs_long(forms, "E69", spec))
  expect_true("27" %in% names(departures_for(forms, "E69", spec)))
  lu <- build_spec(forms, "E69", fields, modifyList(values, list(ba_method = "lu_formula")))
  expect_false(runs_long(forms, "E69", lu))
  expect_false("27" %in% names(departures_for(forms, "E69", lu)))
  expect_false(runs_long(forms, "E69", build_spec(forms, "E69", fields, form_examples$E69)))
  skip_without_run()
  calc <- run_calculation(lu, run, seed = forms$default_seed)
  expect_identical(calc$status, "ok")
})

test_that("repeated-measures ANOVAs: the Bayes factor version takes the preview and R script route, the F test calculates here", {
  for (ep in c("E8", "E54", "E55", "E20")) {
    fields <- form_fields(form_groups(forms, ep))
    values <- modifyList(form_examples[[ep]], list(test_version = "bayes_factor", evidence_threshold = "10", prior_scale = "0.5",
      inclusion = "all_models", goal = "power", n = "60"))
    expect_equal(form_problems(fields, values), character(), label = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_identical(spec$target_test$method, "bayes_factor", label = ep)
    expect_true(runs_long(forms, ep, spec), label = ep)
    expect_true(has_preview(forms, ep, "power"), label = ep)
    expect_false(full_run_in_app(forms, ep, "power"), label = ep)
    f_test <- build_spec(forms, ep, fields, modifyList(form_examples[[ep]], list(goal = "power", n = "60")))
    expect_false(runs_long(forms, ep, f_test), label = ep)
  }
})

test_that("an interrupted time series result counts time points and shows the Type I error", {
  spec <- powerkit::validate_spec(jsonlite::read_json(system.file("specs/its.json", package = "powerkit")))
  spec$options$nrep <- 100L
  result <- suppressWarnings(powerkit::run_spec(spec))
  words <- result_sentences(spec, result)
  expect_match(words[["headline"]], "time points after the intervention (and 24 before)", fixed = TRUE)
  expect_no_match(words[["headline"]], "participants", fixed = TRUE)
  expect_match(type1_sentence(result), "With no real change, this analysis would still find a significant one", fixed = TRUE)
  expect_null(type1_sentence(list()))
})

test_that("repeated yes/no answers: the simulated Type I error is a limitation only when it is above alpha", {
  high <- list(type1 = list(kind = "repeated_yes_no", rarest = 2, rate = 0.07, nrep = 2000, alpha = 0.05,
    mcse = sqrt(0.07 * 0.93 / 2000)))
  expect_null(type1_sentence(high))
  words <- repeated_yes_no_type1_note(high)
  expect_match(words, "this test was significant in 7.0% of studies this size", fixed = TRUE)
  expect_match(words, "about 2.0 of the rarer answer in the rarest cell", fixed = TRUE)
  expect_match(words, "More answers from each person in each condition", fixed = TRUE)
  near <- high
  near$type1$rate <- 0.052
  expect_null(repeated_yes_no_type1_note(near))
  # Among the analysis's limitations, so the write-up and planning document carry it.
  spec <- list(template = "repeated_glmm", design = "mixed_model")
  expect_true(words %in% planning_warning_notes(spec, high))
})

test_that("a safeguard-power result names the effect the calculation used, with the entered one in brackets", {
  result <- list(goal_type = "sample_size", safeguard = list(effect_name = "Cohen's d", estimate = 0.45, lower = 0.258, conf_level = 0.6, protection = 0.8, n1 = 40, n2 = 40))
  text <- safeguard_wording(c(headline = "You need 634 participants in total for 90% power to detect the effect you entered.",
    reading = "if the true effect is the one you entered, about 9 in 10 studies"), result)
  expect_match(text[["headline"]], "to detect the effect Cohen's d = 0.258 (the safeguard value; the earlier estimate was 0.45)", fixed = TRUE)
  expect_match(text[["reading"]], "if the true effect is Cohen's d = 0.258", fixed = TRUE)
  expect_match(safeguard_sentence(result), "falls below the true effect 80% of the time", fixed = TRUE)
  expect_identical(safeguard_wording("the effect you entered", list()), "the effect you entered")
  expect_identical(a_percent(0.8), "an 80%")
  expect_identical(a_percent(0.9), "a 90%")
  expect_identical(a_percent(0.11), "an 11%")
})

test_that("sample-size searches run in the background while there is room, with the comparison line", {
  expect_true(search_in_background(list(goal = list(type = "sample_size"))))
  expect_false(search_in_background(list(goal = list(type = "power", n = 40L))))
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  # Only while there is room: at the limit a search runs in the app's
  # process, as before, rather than asking the user to wait.
  expect_match(code, "(search_in_background(spec) && background_running() < background_limit(forms))", fixed = TRUE)
  expect_match(code, "cost_powers <- if (!state$endpoint %in% names(forms$background)) cost_line_powers(values)", fixed = TRUE)
  expect_match(code, "options(powerkit.warm_spare = TRUE)", fixed = TRUE)
  # The comparison line uses the sample sizes the background run found.
  spec <- light_spec("E1", goal = list(type = "sample_size", power = 0.9))
  result <- list(goal_type = "sample_size", n_required = list(n = 120), provenance = list(method = "formula"))
  never <- function(spec) stop("no search should run here")
  expect_match(cost_line(spec, result, run = never, ns = c(97, 130, 160)), "80% power needs 97 participants; 90% power needs 130; 95% power needs 160", fixed = TRUE)
})

test_that("the warm spare process gives the same result as the engine, and its comparison-line sizes", {
  skip_without_run()
  skip_on_cran()
  old <- background_spare$session
  on.exit({ if (!is.null(background_spare$session)) background_spare$session$close(); background_spare$session <- old }, add = TRUE)
  background_spare$session <- NULL
  keep_spare(file.path(repo_dir, "engine"))
  waited <- 0
  while (!spare_ready() && waited < 120) { Sys.sleep(0.25); waited <- waited + 0.25 }
  expect_true(spare_ready())
  spec <- light_spec("E1", goal = list(type = "sample_size", power = 0.9))
  spec$options$seed <- 1L
  job <- start_background_calculation(spec, seed = 1L, engine_dir = file.path(repo_dir, "engine"),
    cost_powers = c(0.8, 0.95), spare = TRUE)
  # It took the spare, and a new spare is on its way for the next run.
  expect_false(is.null(background_spare$session))
  job$wait(60000)
  expect_false(job$is_alive())
  calc <- collect_background_calculation(job)
  expect_identical(calc$status, "ok")
  direct <- quiet_run(spec)
  expect_identical(calc$result$n_required$n, direct$n_required$n)
  expect_identical(calc$result$provenance$spec_hash, direct$provenance$spec_hash)
  at <- function(power) { s <- spec; s$goal$power <- power; quiet_run(s)$n_required$n }
  expect_equal(unname(calc$cost_ns), c(at(0.8), at(0.95)))
  # A spare-process run can be cancelled like any other.
  keep_spare(file.path(repo_dir, "engine"))
  waited <- 0
  while (!spare_ready() && waited < 120) { Sys.sleep(0.25); waited <- waited + 0.25 }
  slow <- session_job(take_spare(), function() Sys.sleep(60), list())
  expect_true(slow$is_alive())
  slow$kill()
  expect_false(slow$is_alive())
  expect_match(collect_background_calculation(slow)$message, "stopped unexpectedly", fixed = TRUE)
})

test_that("after a long search the result comes first and its comparison follows (C-16)", {
  skip_without_run()
  skip_on_cran()
  spec <- light_spec("E1", goal = list(type = "sample_size", power = 0.9))
  spec$options$seed <- 1L
  engine <- file.path(repo_dir, "engine")
  # Any search takes more than 0 seconds, so this one is deferred.
  job <- start_background_calculation(spec, seed = 1L, engine_dir = engine, cost_powers = c(0.8, 0.9, 0.95), spare = FALSE, defer_after = 0)
  job$wait(60000)
  calc <- collect_background_calculation(job)
  expect_true(calc$cost_pending)
  expect_null(calc$cost_ns)
  direct <- quiet_run(spec)
  expect_identical(calc$result$n_required$n, direct$n_required$n)
  # The result screen leaves a place for the comparison, and no table yet.
  html <- as.character(result_panel_ui(tree, forms, "E1", form_fields(form_groups(forms, "E1")), form_examples$E1, calc))
  expect_match(html, "id=\"result_cost\"", fixed = TRUE)
  expect_no_match(html, "result-compare-table", fixed = TRUE)
  expect_match(as.character(cost_pending_ui()), "for comparison", fixed = TRUE)
  # The comparison's own searches, then the result with them.
  cost <- start_background_calculation(spec, seed = 1L, engine_dir = engine, cost_powers = c(0.8, 0.9, 0.95), spare = FALSE, cost_only = TRUE)
  cost$wait(60000)
  found <- collect_background_calculation(cost)
  expect_true(is.na(found$cost_ns[[2]]))
  done <- calc_cost_done(calc, found)
  at <- function(power) { s <- spec; s$goal$power <- power; quiet_run(s)$n_required$n }
  expect_equal(unname(done$cost_ns), c(at(0.8), direct$n_required$n, at(0.95)))
  expect_null(done$cost_pending)
  expect_match(as.character(comparison_ui(done$spec, done$cost_line)), "result-compare-table", fixed = TRUE)
  # A quick search keeps them together (the default never defers).
  quick <- start_background_calculation(spec, seed = 1L, engine_dir = engine, cost_powers = c(0.8, 0.9, 0.95), spare = FALSE)
  quick$wait(60000)
  expect_length(collect_background_calculation(quick)$cost_ns, 3)
  # A failed comparison leaves the result without a table rather than searching here.
  expect_null(calc_cost_done(calc, list(status = "error", message = "x"))$cost_line)
})

test_that("the warm spare compiles the spec checker before anyone waits for it", {
  body <- paste(deparse(spare_preload), collapse = "\n")
  expect_match(body, "read_spec", fixed = TRUE)
  expect_match(body, "run_spec", fixed = TRUE)
})

test_that("a generic test's power has no participant count under it", {
  fig <- result_figure(list(design = "generic_test", template = "generic_t", variables = list(), population = list()),
    list(goal_type = "power", curve = data.frame(n = NA_real_, power = 0.68)))
  expect_identical(fig$value, "68%")
  expect_identical(fig$sub, "for the noncentrality you entered")
})

test_that("mediation with a two-group X: X's effects as Cohen's d of the groups", {
  for (ep in c("E16", "E17")) {
    fields <- form_fields(form_groups(forms, ep))
    by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
    values <- modifyList(form_examples[[ep]], list(x_effects = "d", d_M = "0.4", d_Y = "0.3", p_X_M = "", p_X_Y = ""))
    # The d boxes take the place of the paths from X.
    expect_false(field_applies(by_id("p_X_M"), values), label = ep)
    expect_true(field_applies(by_id("d_M"), values), label = ep)
    expect_true(field_applies(by_id("p_X_M"), modifyList(values, list(x_effects = "paths"))), label = ep)
    spec <- build_spec(forms, ep, fields, values)
    expect_identical(spec$population$group_d, list(M = 0.4, Y = 0.3), label = ep)
    expect_null(spec$population$paths[["X->M"]], label = ep)
    expect_silent(suppressWarnings(engine_function("validate_spec")(spec)))
  }
  # A score X has no groups, so its paths stay.
  e17 <- form_fields(form_groups(forms, "E17"))
  score <- modifyList(form_examples$E17, list(x_type = "continuous", x_effects = "d"))
  expect_true(field_applies(Filter(function(f) identical(f$id, "p_X_M"), e17)[[1]], score))
  # The result and the methods paragraph give the paths found.
  result <- list(group_d = list(entered = list(M = 0.4, Y = 0.3), found_paths = list(`X->M` = 0.198182, `X->Y` = 0.202305)))
  expect_identical(group_d_sentence(result), paste0(
    "Paths found for the Cohen's d you gave: the path X -> M = 0.198 gives a Cohen's d of 0.4 between the groups on M, and ",
    "the path X -> Y = 0.202 gives a Cohen's d of 0.3 between the groups on Y overall (found from a simulated sample of 100,000 people)."))
  expect_null(group_d_sentence(list()))
})

test_that("every mediation card says its Monte Carlo interval differs from PROCESS's percentile bootstrap", {
  for (ep in c("E10", "E11", "E12", "E13", "E14", "E16", "E17", "E38", "E40")) {
    spec <- list(target_test = list(method = "monte_carlo_ci"), population = list(), goal = list(type = "power"))
    expect_true("14" %in% known_difference_keys(forms, ep, spec), label = ep)
    spec$target_test$method <- "percentile_bootstrap"
    expect_false("14" %in% known_difference_keys(forms, ep, spec), label = ep)
  }
  expect_match(forms$known_differences_methods[["14"]], "percentile bootstrap", fixed = TRUE)
})

test_that("a simulated number of studies states its interval (review finding M-17)", {
  spec <- jsonlite::read_json(system.file("specs", "meta_mean_effect.json", package = "powerkit"))
  spec$goal <- list(type = "sample_size", power = 0.8)
  result <- list(goal_type = "sample_size", n_required = list(n = 72, lower = 66, upper = 79),
    provenance = list(method = "simulation", nrep = 1000))
  words <- meta_sentences(spec, result)
  expect_match(words[["detail"]], "required number of studies, from the simulation, is 66 to 79", fixed = TRUE)
  result$provenance <- list(method = "exact", backend = "metapower", backend_function = "mpower")
  result$n_required <- list(n = 70, lower = 70, upper = 70)
  expect_false(grepl("interval", meta_sentences(spec, result)[["detail"]]))
})

test_that("the cross-lagged panel asks about measurement error, and says power is optimistic without it (M-14)", {
  fields <- form_fields(form_groups(forms, "E74"))
  perfect <- build_spec(forms, "E74", fields, form_examples$E74)
  expect_equal(perfect$population$reliability, 1)
  expect_match(planning_warning_notes(perfect), "no measurement error", fixed = TRUE)
  known <- build_spec(forms, "E74", fields, modifyList(form_examples$E74, list(reliability_known = "known", reliability = "0.8")))
  expect_equal(known$population$reliability, 0.8)
  expect_false(any(grepl("no measurement error", planning_warning_notes(known), fixed = TRUE)))
})

test_that("repeated counts, yes/no and ordered categories (E75) build valid specs", {
  fields <- form_fields(form_groups(forms, "E75"))
  count <- build_spec(forms, "E75", fields, form_examples$E75)
  expect_identical(count$variables$Y$type, "count")
  expect_identical(count$population$metric, "rate")
  expect_silent(powerkit::validate_spec(count))
  ordered <- build_spec(forms, "E75", fields, modifyList(form_examples$E75, list(Y_label = "Mood rating",
    glmm_outcome = "categorical", Y_levels = "Low, Middle, High, Very high", glmm_rates = NULL, glmm_distribution = NULL,
    glmm_categories = "0.2, 0.3, 0.3, 0.2", glmm_odds_ratios = "1, 1.8", glmm_measurements = "2")))
  expect_identical(ordered$variables$Y$type, "categorical")
  expect_identical(ordered$population$metric, "proportion")
  expect_equal(unlist(ordered$population$odds_ratios), c(1, 1.8))
  expect_null(ordered$population$rates)
  expect_silent(powerkit::validate_spec(ordered))
  # Two groups measured before and after: the group-by-occasion interaction.
  grouped <- build_spec(forms, "E75", fields, modifyList(form_examples$E75, list(glmm_groups = "groups",
    W_label = "Group", W_levels = "Usual teaching, Programme", X_label = "Occasion", X_levels = "Before, After",
    glmm_people = NULL, glmm_rates = NULL, glmm_rates_groups = "2, 2\n2, 1.4", glmm_measurements = "2")))
  expect_identical(grouped$variables$W$type, "between_factor")
  expect_identical(grouped$variables$X$type, "within_factor")
  expect_identical(grouped$target_test$effect, "interaction")
  expect_equal(unlist(grouped$population$rates), c(2, 2, 2, 1.4))
  expect_silent(powerkit::validate_spec(grouped))
})

test_that("Cochran's Q has its own card (E78): one yes/no answer per condition, run here like any simulated card", {
  fields <- form_fields(form_groups(forms, "E78"))
  values <- modifyList(form_examples$E78, list(goal = "power", n = "100"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E78", fields, values)
  expect_identical(spec$template, "repeated_glmm")
  expect_identical(spec$target_test$method, "cochran_q")
  expect_identical(spec$variables$Y$type, "binary")
  expect_identical(spec$variables$X$type, "within_factor")
  expect_equal(spec$population$measurements, 1)
  expect_equal(unlist(spec$population$probabilities), c(0.5, 0.6, 0.65))
  expect_silent(powerkit::validate_spec(spec))
  # Not a long run: power and the sample size both calculate here.
  expect_false(runs_long(forms, "E78", spec))
  skip_without_run()
  spec$options$nrep <- 200L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "Spower")
  w <- writeup_text(forms$forms[["E78"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "Cochran's Q", fixed = TRUE)
})

test_that("the Bayes factor for R-squared (E24) builds a BayesFactor spec and words the result as evidence", {
  fields <- form_fields(form_groups(forms, "E24"))
  values <- list(Y_label = "Wellbeing score", question = "r2_zero", r2_test = "bayes_factor", evidence_threshold = "10", prior_scale = "0.354",
    predictor_model = "random", claim = "one",
    r2_given = "r2", r2 = "0.1", predictors = "3", goal = "power", n = "150", just_type = "smallest_effect_of_interest", just_source = "Example only")
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false("alpha" %in% vapply(applies, function(f) f$id, ""))
  expect_equal(form_problems(applies, values), character())
  spec <- build_spec(forms, "E24", fields, values)
  expect_identical(spec$target_test$method, "bayes_factor")
  expect_null(spec$target_test$alpha)
  # Measured predictors (Departure 39) apply to the Bayes factor too.
  expect_true("predictor_model" %in% vapply(applies, function(f) f$id, ""))
  expect_identical(names(departures_for(forms, "E24", spec)), "39")
  set <- build_spec(forms, "E24", fields, modifyList(values, list(predictor_model = "fixed")))
  expect_length(departures_for(forms, "E24", set), 0)
  skip_without_run()
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "BayesFactor")
  text <- paste(result_sentences(calc$spec, calc$result), collapse = " ")
  expect_match(text, "chance of evidence at the threshold", fixed = TRUE)
  w <- writeup_text(forms$forms[["E24"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "a Bayes factor test of R-squared in a linear regression", fixed = TRUE)
  expect_match(w[["short"]], "a Cauchy analysis prior of r scale 0.354 on the standardised coefficients, testing", fixed = TRUE)
  expect_no_match(w[["short"]], "JASP", fixed = TRUE)
})

test_that("within-person moderation (E41) counts observations, and the result names people and occasions", {
  fields <- form_fields(form_groups(forms, "E41"))
  values <- modifyList(form_examples$E41, list(goal = "power", n = "1120"))
  expect_equal(form_problems(fields, values), character())
  spec <- build_spec(forms, "E41", fields, values)
  expect_identical(spec$template, "two_level")
  expect_identical(spec$goal$unit, "observations")
  expect_identical(spec$target_test$effect, "cross_level_interaction")
  skip_without_run()
  spec$options$nrep <- 100L
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$result$provenance$backend, "simr")
  text <- paste(result_sentences(calc$spec, calc$result), collapse = " ")
  expect_match(text, "1,120 observations (80 people measured on 14 occasions each)", fixed = TRUE)
  w <- writeup_text(forms$forms[["E41"]], calc$spec, calc$result, fields, values)
  expect_match(w[["short"]], "80 people measured on 14 occasions each", fixed = TRUE)
})

test_that("developing a prediction model (E77) shows each criterion's sample size and the one that sets it, without power", {
  skip_without_run()
  skip_if_not_installed("pmsampsize")
  calc_of <- function(v) {
    fields <- form_fields(form_groups(forms, "E77"))
    expect_length(form_problems(fields, v), 0)
    spec <- build_spec(forms, "E77", fields, v)
    list(calc = run_calculation(spec, run, seed = 1L), fields = fields, values = v)
  }
  out <- calc_of(form_examples$E77)
  calc <- out$calc
  expect_identical(calc$status, "ok")
  expect_identical(calc$spec$goal, list(shrinkage = 0.9, type = "criteria"))
  expect_identical(calc$result$provenance$backend, "pmsampsize")
  direct <- pmsampsize::pmsampsize(type = "b", cstatistic = 0.8, parameters = 20, prevalence = 0.2)
  expect_identical(calc$result$prediction$n, as.numeric(direct$sample_size))
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("at least %s participants are needed", whole(direct$sample_size)), fixed = TRUE)
  expect_match(words[["reading"]], "not a power calculation", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E77", out$fields, out$values, calc))
  expect_match(html, "The sample size each criterion needs", fixed = TRUE)
  expect_match(html, "Sets the answer", fixed = TRUE)
  expect_match(html, "pmsampsize", fixed = TRUE)
  w <- planning_writeup(forms, "E77", calc$spec, calc$result, out$fields, out$values)
  expect_match(w[["short"]], "by the criteria of Riley et al.", fixed = TRUE)
  expect_match(w[["short"]], "pmsampsize (version", fixed = TRUE)
  expect_match(w[["ethics"]], "not the result of a power analysis", fixed = TRUE)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
  # A continuous outcome asks for the margin for the mean outcome.
  v <- modifyList(form_examples$E77, list(outcome = "continuous", bin_metric = NULL, c_statistic = NULL, prevalence = NULL,
    r2 = "0.2", mean = "1.9", sd = "0.6", intercept_margin = "1.1"))
  out <- calc_of(v)
  expect_identical(out$calc$status, "ok")
  expect_identical(out$calc$spec$population$metric, "r2")
  expect_identical(nrow(out$calc$result$prediction$criteria), 4L)
  expect_false(grepl("Not met at this size", as.character(result_panel_ui(tree, forms, "E77", out$fields, out$values, out$calc)), fixed = TRUE))
  # pmsampsize does not enforce the mean's precision: with a mean of 1 and
  # an SD of 5 its answer (243) leaves the interval's upper limit at 1.55
  # times the mean; the result and the methods text say so.
  v <- modifyList(v, list(r2 = "0.25", mean = "1", sd = "5", parameters = "8"))
  out <- calc_of(v)
  expect_identical(out$calc$result$prediction$n, 243)
  words <- result_sentences(out$calc$spec, out$calc$result)
  expect_match(words[["reading"]], "is 1.55 times the mean, against a target of 1.1. About 7,206 participants would meet it", fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E77", out$fields, out$values, out$calc))
  expect_match(html, "Not met at this size", fixed = TRUE)
  w <- planning_writeup(forms, "E77", out$calc$spec, out$calc$result, out$fields, out$values)
  expect_match(w[["short"]], "About 7,206 participants would meet it", fixed = TRUE)
})

test_that("validating an existing prediction model (E77) shows pmvalsampsize's criteria, without power", {
  skip_without_run()
  skip_if_not_installed("pmvalsampsize")
  v <- list(purpose = "validation", Y_label = "Relapse within a year", c_statistic = "0.75", prevalence = "0.2",
    lp_distribution = "normal", lp_mean = "-1.6", lp_sd = "1.2", goal = "criteria",
    oe_ci_width = "0.2", cslope_ci_width = "0.2", cstat_ci_width = "0.1",
    just_type = "prior_study", just_source = "Example only", just_adjustment = "Example only: the reported C-statistic, lowered a little")
  fields <- form_fields(form_groups(forms, "E77"))
  expect_length(form_problems(fields, v), 0)
  # The development questions are not asked.
  shown <- vapply(Filter(function(f) field_applies(f, v), fields), `[[`, character(1), "id")
  expect_false(any(c("outcome", "parameters", "shrinkage", "bin_metric") %in% shown))
  expect_true(all(c("lp_mean", "lp_sd", "oe_ci_width", "threshold") %in% shown))
  spec <- build_spec(forms, "E77", fields, v)
  expect_identical(spec$template, "validation")
  expect_identical(spec$variables$Y$type, "binary")
  expect_null(spec$population$parameters)
  calc <- run_calculation(spec, run, seed = 1L)
  expect_identical(calc$status, "ok")
  expect_identical(calc$result$provenance$backend, "pmvalsampsize")
  direct <- suppressMessages(pmvalsampsize::pmvalsampsize(type = "b", prevalence = 0.2, cstatistic = 0.75, lpnormal = c(-1.6, 1.2)))
  expect_identical(calc$result$prediction$n, as.numeric(direct$sample_size))
  words <- result_sentences(calc$spec, calc$result)
  expect_match(words[["headline"]], sprintf("To validate the existing model of Relapse within a year in new data, at least %s participants are needed.",
    whole(direct$sample_size)), fixed = TRUE)
  html <- as.character(result_panel_ui(tree, forms, "E77", fields, v, calc))
  expect_match(html, "A precise estimate of the calibration slope", fixed = TRUE)
  expect_match(html, "Sets the answer", fixed = TRUE)
  expect_match(html, "pmvalsampsize", fixed = TRUE)
  w <- planning_writeup(forms, "E77", calc$spec, calc$result, fields, v)
  expect_match(w[["short"]], "validating an existing prediction model", fixed = TRUE)
  expect_match(w[["short"]], "pmvalsampsize (version", fixed = TRUE)
  expect_true(script_reproduces(script(calc$spec, calc$result)))
})

test_that("a factorial ANOVA's target effect is named with the factors' own names", {
  spec <- list(target_test = list(effect = "interaction_ABC"),
    variables = list(A = list(label = "Vignettes"), B = list(label = "Role"), C = list(label = "Message")))
  expect_identical(anova_effect_words(spec), "the three-way interaction of Vignettes, Role and Message")
  spec$target_test$effect <- "interaction_AC"
  expect_identical(anova_effect_words(spec), "the interaction of Vignettes and Message")
  spec$target_test$effect <- "main_effect_B"
  expect_identical(anova_effect_words(spec), "the main effect of Role")
  expect_identical(anova_effect_words(list(target_test = list(effect = "interaction"), variables = list())),
    "the interaction of the first factor and the second factor")
})

test_that("the short methods paragraph leaves out the Welch caveats and R's build date; the full version keeps them", {
  skip_without_run()
  fields <- form_fields(form_groups(forms, "E2"))
  values <- modifyList(form_examples$E2, list(goal = "sample_size"))
  spec <- build_spec(forms, "E2", fields, values)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  texts <- writeup_text(forms$forms$E2, spec, calc$result, fields, values)
  expect_no_match(texts[["short"]], "equal population SDs", fixed = TRUE)
  expect_no_match(texts[["short"]], "observed SDs are equal", fixed = TRUE)
  expect_no_match(texts[["short"]], "R version [0-9.]+ \\(")
  expect_match(texts[["full"]], "equal population SDs", fixed = TRUE)
  expect_match(texts[["full"]], "observed SDs are equal", fixed = TRUE)
  expect_match(texts[["full"]], "R version [0-9.]+ \\(")
  # The critical effect size: full version always; short version only for the smallest-effect goal.
  expect_no_match(texts[["short"]], "critical effect size", fixed = TRUE)
  expect_match(texts[["full"]], "critical effect size", fixed = TRUE)
  # The preregistration's sample-size rule is in the full version only.
  expect_match(texts[["full"]], "Sample size rule: the power calculation is for [0-9,]+ participants")
  # It asserts no stopping rule the researcher didn't enter: a capped budget
  # and replacement until each group is full can enter the same numbers.
  expect_no_match(texts[["full"]], "data collection stops when", fixed = TRUE)
  expect_match(texts[["full"]], "[State the most that will be recruited, whether people who drop out or are excluded will be replaced, and when data collection stops.]", fixed = TRUE)
  expect_no_match(texts[["short"]], "Sample size rule", fixed = TRUE)
  values$method <- "student_t"; values$goal <- "sensitivity"; values$n <- "128"; values$power <- "0.8"; values$d <- ""
  spec <- build_spec(forms, "E2", fields, values)
  calc <- run_calculation(spec, run, seed = forms$default_seed)
  sens <- writeup_text(forms$forms$E2, spec, calc$result, fields, values)
  expect_match(sens[["short"]], "critical effect size", fixed = TRUE)
})

test_that("the sample-size rule and the ethics count give the design the engine ran: cells, pairs and time points", {
  read_example <- function(name) jsonlite::read_json(system.file("specs", paste0(name, ".json"), package = "powerkit"))
  result_at <- function(n) list(goal_type = "power", curve = data.frame(n = n, power = 0.5))
  # Unequal cells (2, 2, 1, 1): Superpower runs 40, 40, 20 and 20.
  unequal <- read_example("anova_2x2_between_unequal")
  rule <- sample_rule_text(unequal, result_at(120))
  expect_match(rule, "120 participants (40 in Community sample, Standard; 40 in Community sample, Self-compassion; 20 in Clinical sample, Standard; 20 in Clinical sample, Self-compassion)", fixed = TRUE)
  expect_false(grepl("30 per cell", rule, fixed = TRUE))
  equal <- read_example("anova_2x2_between")
  expect_match(sample_rule_text(equal, result_at(120)), "120 participants (30 per cell)", fixed = TRUE)
  # Pairs, with the people in them; time points before and after.
  expect_match(sample_rule_text(read_example("dyadic_apim"), result_at(150)), "is for 150 pairs (300 people) in the analysis", fixed = TRUE)
  its <- read_example("its")
  expect_match(analysed_text(its, 24), "24 time points after the intervention (and 24 before it)", fixed = TRUE)
  expect_false(grepl("participants", sample_rule_text(its, result_at(24)), fixed = TRUE))
})

test_that("the ethics paragraph says what success means: close fit for the test of not-close fit, recovery for E73 and E58", {
  read_example <- function(name) jsonlite::read_json(system.file("specs", paste0(name, ".json"), package = "powerkit"))
  result_at <- function(n, p) list(goal_type = "power", curve = data.frame(n = n, power = p))
  values <- list(situation = "fixed", just_type = "none", just_source = "Example.")
  # Not-close fit: significance supports the model.
  fit <- read_example("sem_model_fit")
  fit$target_test$method <- "chi_square_not_close_fit"
  fit$population$rmsea <- 0.02
  fit$population$rmsea_null <- 0.05
  e <- ethics_text(fit, result_at(200, 0.495), form_fields(form_groups(forms, "E37")), values)
  expect_match(e, "If the model's RMSEA in the population is 0.02, the chance that a study of this size shows it fits closely (that its RMSEA is below 0.05", fixed = TRUE)
  expect_no_match(e, "detects it", fixed = TRUE)
  # The test of exact fit keeps the misfit wording.
  exact <- read_example("sem_model_fit")
  expect_match(ethics_text(exact, result_at(200, 0.5), form_fields(form_groups(forms, "E37")), values), "If our model is wrong by the amount we set", fixed = TRUE)
  # No significance test: no threshold, and success named.
  for (case in list(list(name = "efa", ep = "E73", words = "recovers every factor's loadings"),
                    list(name = "lpa", ep = "E58", words = "finds the 3 profiles we expect"))) {
    spec <- read_example(case$name)
    e <- ethics_text(spec, result_at(300, 0.7), form_fields(form_groups(forms, case$ep)), values)
    expect_match(e, case$words, fixed = TRUE, label = case$ep)
    expect_no_match(e, "NA threshold|statistically significant", label = case$ep)
  }
})

test_that("a mediation write-up and card say the indirect effect is a statistical path unless its causal assumptions hold", {
  read_example <- function(name) jsonlite::read_json(system.file("specs", paste0(name, ".json"), package = "powerkit"))
  path <- mediation_causal_sentence(read_example("mediation_simple"))
  expect_match(path, "statistical path", fixed = TRUE)
  expect_match(path, "which randomising X does not ensure", fixed = TRUE)
  nie <- mediation_causal_sentence(read_example("mediation_binary_mediator"))
  expect_match(nie, "The natural indirect effect is a causal quantity", fixed = TRUE)
  expect_match(nie, "no common cause of the mediator and Y is itself changed by X", fixed = TRUE)
  expect_null(mediation_causal_sentence(read_example("anova_2x2_between")))
  # Every mediation card says so too.
  for (ep in c("E10", "E11", "E12", "E13", "E14", "E16", "E17", "E32", "E38", "E39", "E40", "E42")) {
    expect_true(any(grepl("common causes of M and Y you adjust for", unlist(tree$endpoints[[ep]]$card_points), fixed = TRUE)), info = ep)
  }
})
