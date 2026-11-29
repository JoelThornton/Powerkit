# Pick the backend adapter for a validated spec, by design and template.
# Each adapter is a list with:
#   name, packages      for the provenance record;
#   methods, default_method  "exact" and/or "simulation";
#   functions           the backend function used by each method;
#   n_step              valid sample sizes are multiples of this (1 when
#                       two groups are rounded at each total);
#   exact_min_n         smallest n exact_power() (or bracket_power()) accepts;
#   exact_power(n)      exact power at n (only if "exact" is a method);
#   bracket_power(n)    fast power at n, used only to bracket the required n
#                       before simulating (exact or analytic); NULL means
#                       bracket with a coarse simulation;
#   simulate(n, nrep, seed, cores)  -> list(rejections, nrep);
#   batch_size          most replications simulated in one backend call
#                       (bounds memory; simulate_in_chunks()), or NULL if
#                       the backend runs one call per core;
#   sensitivity(n, power)           -> smallest detectable effect, or NULL
#                       if sensitivity isn't available for the design;
#   check_run()         -> data frame: parameter, specified, recovered, ok;
#   sawtooth            optional; TRUE when exact power goes up and down
#                       with n (exact tests of counts), so search_n_exact()
#                       checks every smaller n.

route_spec <- function(spec, seed = NULL) {
  # Some backends call their package while being set up (semPower works
  # out a model's degrees of freedom); one in Suggests may not be installed.
  tryCatch(
    route_backend(spec, seed),
    packageNotFoundError = function(e) {
      abort_run(missing_packages_message(e$package), class = "powerkit_missing_package")
    }
  )
}

route_backend <- function(spec, seed = NULL, rounded = TRUE) {
  # Two groups in a ratio other than 1: the groups are rounded at each
  # total, and each total is worked out at its own whole groups.
  if (rounded && !is.null(rounded_ratio(spec))) {
    return(rounded_ratio_backend(spec, function(s) route_backend(s, seed, rounded = FALSE)))
  }
  key <- paste(spec$design, spec$template, sep = "/")
  # A between-participants ANOVA given by its partial eta-squared (as
  # G*Power takes it), not by group means: pwrss's F test.
  if (eta_squared_anova(spec)) {
    return(pwrss_backend(spec, seed))
  }
  # Small telescopes: the replication's one-sided test against the
  # original's d33 (or r33), by pwrss's formula (small-telescopes.R).
  if (identical(spec$design, "basic_test") && small_telescopes_test(spec)) {
    return(telescope_backend(spec, seed))
  }
  # A t-test whose true effect varies between studies (Kenny & Judd, 2019):
  # pwr with their adjustment (heterogeneity.R).
  if (heterogeneity_test(spec) && !bayes_factor_test(spec) && !minimum_effect_test(spec)) {
    return(heterogeneity_backend(spec, seed))
  }
  switch(
    key,
    "factorial_anova/2x2_between" = if (bffactorial_test(spec)) {
      # The Bayes factor of an effect (inclusion BF), simulated with Spower.
      bffactorial_backend(spec, seed)
    } else if (rank_test(spec)) {
      spower_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/2x2_mixed" = ,
    "factorial_anova/mixed" = ,
    "factorial_anova/oneway_between" = if (bfanova_test(spec)) {
      # The Bayes factor ANOVA, exactly, via BayesFactor.
      bfanova_backend(spec, seed)
    } else if (bffactorial_test(spec)) {
      # Mixed designs: the Bayes factor of an effect, simulated.
      bffactorial_backend(spec, seed)
    } else if (welch_levy_test(spec)) {
      # Welch's F by Levy's approximation (backend-welch-anova.R), unless
      # simulation is asked for.
      welch_anova_backend(spec, seed)
    } else if (rank_test(spec) || welch_anova(spec)) {
      # The Kruskal-Wallis test, Welch's F on request and the aligned rank
      # transform (2 x 2 between and mixed designs), simulated with Spower.
      spower_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/oneway_within" = if (bffactorial_test(spec)) {
      bffactorial_backend(spec, seed)
    } else if (rank_test(spec)) {
      # Friedman's test, simulated with Spower.
      spower_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/factorial_between" = if (bffactorial_test(spec)) {
      bffactorial_backend(spec, seed)
    } else if (rank_test(spec)) {
      # The aligned rank transform ANOVA, simulated with Spower.
      spower_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/factorial_within" = if (bffactorial_test(spec)) {
      bffactorial_backend(spec, seed)
    } else if (rank_test(spec)) {
      # The aligned rank transform ANOVA, simulated with Spower.
      spower_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/factorial_three" = if (bfthree_test(spec)) {
      # The Bayes factor of a three-factor ANOVA effect, simulated
      # (backend-bayesfactor-three.R).
      bfthree_backend(spec, seed)
    } else {
      superpower_backend(spec, seed)
    },
    "factorial_anova/oneway_ancova" = ,
    "factorial_anova/factorial_ancova" = if (bfancova_test(spec)) {
      # The Bayes factor of an ANCOVA effect, simulated
      # (backend-bayesfactor-ancova.R).
      bfancova_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    "factorial_anova/oneway_contrast" = ,
    "basic_test/one_proportion" = if (bayes_factor_test(spec)) {
      bfbin_backend(spec, seed)
    } else if (binom_test_method(spec)) {
      # binom.test()'s two-sided p-value, summed exactly (backend-binom-test.R).
      binom_test_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    # McNemar's chi-square test, simulated (backend-mcnemar-chisq.R); the
    # exact test is pwrss's.
    "basic_test/mcnemar" = if (mcnemar_chisq_test(spec)) mcnemar_chisq_backend(spec, seed) else pwrss_backend(spec, seed),
    "basic_test/chi_square_gof" = ,
    "basic_test/two_correlations" = ,
    "basic_test/overlapping_correlations" = ,
    "basic_test/nonoverlapping_correlations" = ,
    "multiple_regression/single_coefficient" = if (bfr2c_test(spec)) {
      bfr2c_backend(spec, seed)
    } else if (robust_regression(spec)) {
      # Robust standard errors or quantile regression, simulated with Spower.
      spower_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    "poisson_regression/interaction" = count_interaction_backend(spec, seed),
    "multiple_regression/r2_zero" = if (bfreg_test(spec)) {
      # The Bayes factor for R-squared, by BayesFactor's linearReg.R2stat().
      bfreg_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    "multiple_regression/r2_increase" = if (bfr2c_test(spec)) {
      # The Bayes factor of the full model over the model without the
      # tested predictors, simulated (backend-bayesfactor-r2change.R).
      bfr2c_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    "logistic_regression/single_predictor" = ,
    "poisson_regression/single_predictor_count" = if (simulated_count_test(spec)) {
      # Negative binomial and zero-inflated regression, simulated with
      # Spower.
      spower_backend(spec, seed)
    } else {
      pwrss_backend(spec, seed)
    },
    "basic_test/independent_t" = if (bayes_factor_test(spec)) {
      bfpwr_backend(spec, seed)
    } else if (minimum_effect_test(spec)) {
      met_backend(spec, seed)
    } else if (pwrss_covers(spec)) {
      pwrss_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      pwr_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/one_sample_t" = ,
    "basic_test/paired_t" = if (bayes_factor_test(spec)) {
      bfpwr_backend(spec, seed)
    } else if (minimum_effect_test(spec)) {
      met_backend(spec, seed)
    } else if (pwrss_covers(spec)) {
      pwrss_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      pwr_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/repeated_measures_correlation" = rmcorr_backend(spec, seed),
    "basic_test/correlation" = if (bayes_factor_test(spec)) {
      bfcor_backend(spec, seed)
    } else if (pwrss_covers(spec)) {
      pwrss_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      pwr_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/two_proportions" = if (bayes_factor_test(spec)) {
      bfprop_backend(spec, seed)
    } else if (continuity_corrected(spec) && basic_test_method(spec) == "exact") {
      corrected_exact_backend(spec, seed)
    } else if (pwrss_covers(spec)) {
      pwrss_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      pwr_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "equivalence_test/tost_independent" = ,
    "equivalence_test/tost_paired" = ,
    "equivalence_test/tost_one_sample" = ,
    "equivalence_test/tost_correlation" = ,
    "equivalence_test/tost_two_proportions" = toster_backend(spec, seed),
    "equivalence_test/noninf_independent" = ,
    "equivalence_test/noninf_paired" = ,
    "equivalence_test/noninf_one_sample" = ,
    "equivalence_test/noninf_two_proportions" = noninf_backend(spec, seed),
    # The Cochran-Armitage test, simulated with Spower.
    "basic_test/proportion_trend" = spower_backend(spec, seed),
    "basic_test/one_variance" = ,
    "basic_test/two_variances" = if (levene_test(spec)) {
      # Levene's and the Brown-Forsythe test, simulated (backend-levene.R).
      levene_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      variance_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/paired_variances" = ,
    "basic_test/manova" = if (manova_by_v(spec)) {
      pillai_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      hotelling_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/hotelling_one" = if (basic_test_method(spec) == "exact") {
      hotelling_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "basic_test/chi_square_independence" = if (bayes_factor_test(spec)) {
      bftable_backend(spec, seed)
    } else if (continuity_corrected(spec) && basic_test_method(spec) == "exact") {
      corrected_exact_backend(spec, seed)
    } else if (basic_test_method(spec) == "exact") {
      pwr_backend(spec, seed)
    } else {
      spower_backend(spec, seed)
    },
    "ordinal_regression/ordinal_two_groups" = propodds_backend(spec),
    "dyadic/apim" = apim_backend(spec, seed),
    "survival/log_rank" = ,
    "survival/cox_predictor" = survival_backend(spec, seed),
    "reliability/icc" = ,
    "reliability/cronbach_alpha" = ,
    "reliability/kappa" = reliability_backend(spec, seed),
    "reliability/bland_altman" = bland_altman_backend(spec, seed),
    # Differential item functioning in a 2PL model, by irtpwr's analytical
    # method.
    "irt/dif" = irt_backend(spec, seed),
    # d' in two conditions or groups (signal detection), simulated with
    # Spower: hits and false alarms, d' with the log-linear correction,
    # and a t-test.
    "signal_detection/dprime" = spower_backend(spec, seed),
    # Latent profile analysis: the chance the BIC finds the right number
    # of profiles, simulated with Spower around mclust.
    "mixture/lpa" = spower_backend(spec, seed),
    # Exploratory factor analysis: the chance the loadings are recovered,
    # simulated with Spower around psych's fa().
    "factor_analysis/efa" = spower_backend(spec, seed),
    # Interrupted time series: Spower around PITS's series and nlme's gls().
    "time_series/its" = spower_backend(spec, seed),
    # Random-intercept cross-lagged panel model: Spower around powRICLPM.
    "panel/riclpm" = spower_backend(spec, seed),
    "meta_analysis/subgroups" = if (hartung_knapp_test(spec)) meta_hk_mod_backend(spec, seed) else metapower_mod_backend(spec, seed),
    "meta_analysis/mean_effect" = if (hartung_knapp_test(spec)) meta_hk_backend(spec, seed) else metapower_backend(spec, seed),
    "meta_analysis/dependent_effects" = pomade_backend(spec, seed),
    "meta_analysis/meta_regression" = meta_regression_backend(spec, seed),
    "meta_analysis/heterogeneity" = meta_heterogeneity_backend(spec, seed),
    "mixed_model/crossed_two_condition" = simr_backend(spec, seed),
    "mixed_model/two_level" = simr_backend(spec, seed),
    "mixed_model/crossed_conditions" = simr_backend(spec, seed),
    "mixed_model/three_level" = simr_backend(spec, seed),
    "mixed_model/item_predictor" = simr_backend(spec, seed),
    # Repeated counts or yes/no: simr (Poisson, logistic) or Spower with
    # glmer.nb() (negative binomial).
    "mixed_model/repeated_glmm" = repeated_glmm_backend(spec, seed),
    # Growth curves, by Diggle and colleagues' formula (longpower).
    "mixed_model/growth_curve" = growth_backend(spec, seed),
    "logistic_regression/factorial" = ,
    # Multinomial logistic regression, simulated with Spower (nnet's
    # multinom()).
    "logistic_regression/multinomial" = ,
    "logistic_regression/multinomial_interaction" = ,
    # Moderation with a yes/no outcome, simulated with Spower (glm()).
    "logistic_regression/interaction" = spower_backend(spec, seed),
    "regression_interaction/two_way" = if (interaction_r2_change(spec)) {
      # Given by its R-squared change, as G*Power takes it: pwrss's F test.
      pwrss_backend(spec, seed)
    } else {
      interactionpower_backend(spec, seed)
    },
    "regression_interaction/three_way" = if (interaction_r2_change(spec)) {
      # Given by its R-squared change: pwrss's F test, as for two-way.
      pwrss_backend(spec, seed)
    } else {
      interactionpower_3way_backend(spec)
    },
    # Moderation by a factor with three or more groups, simulated with
    # Spower (lm()).
    "regression_interaction/group_moderator" = spower_backend(spec, seed),
    # Simple mediation's quick estimate: the joint-significance test by
    # pwrss's formula (backend-mediation-joint.R).
    "mediation/multicategorical" = mcx_backend(spec, seed),
    "mediation/binary_mediator" = binm_backend(spec, seed),
    "mediation/ordinal_mediator" = ordm_backend(spec, seed),
    "mediation/binary_or_count_outcome" = yglm_backend(spec, seed),
    "mediation/process_4" = if (mediation_joint_test(spec)) mediation_joint_backend(spec, seed) else power4mome_backend(spec, seed),
    "mediation/process_6" = ,
    "moderated_mediation/process_7" = ,
    "moderated_mediation/process_14" = ,
    "moderated_mediation/process_8" = ,
    "moderated_mediation/process_58" = ,
    "moderated_mediation/process_59" = power4mome_backend(spec, seed),
    # A yes/no outcome may be simulated with glmer() instead of the
    # package's formula (backend-cluster-glmer.R).
    "cluster_trial/cluster_randomised" = ,
    "cluster_trial/multisite" = if (cluster_glmer_test(spec)) cluster_glmer_backend(spec, seed) else powertools_backend(spec, seed),
    "cluster_trial/group_treatment" = powertools_backend(spec, seed),
    "sem/model_fit" = ,
    "sem/invariance" = ,
    "sem/factor_correlation" = ,
    "sem/latent_regression" = sempower_backend(spec, seed),
    abort_not_available(sprintf(
      "Power analysis for this design (%s, template '%s') isn't available yet; it is planned for a later version of powerkit.",
      gsub("_", " ", spec$design), spec$template
    ))
  )
}

# Basic tests use an exact formula unless simulation is requested or
# no formula covers the test (Welch's t-test, the rank tests, the
# Pitman-Morgan test), when Spower simulates: pwr's, or for one or two
# variances the chi-square and F distributions (backend-variance.R).
# Welch's t-test by formula (pwrss) only when options > method = "exact".
basic_test_method <- function(spec) {
  spec$options$method %||% if (pwr_covers(spec) || formula_test(spec) || continuity_corrected(spec)) "exact" else "simulation"
}

abort_not_available <- function(message) {
  abort_run(message, class = "powerkit_not_available")
}

# Rejections out of nrep, splitting the replications into seeded chunks
# (number_of_chunks()) that run on up to `cores` cores. For a backend with
# a batch size, the chunks are the fewest batches of at most batch_size
# replications (as equal as possible), whatever the number of cores, so
# the seed and batch size alone determine the result; cores only change
# how fast it runs (some may be idle on small runs). Other backends get
# one chunk per core. `run_chunk(nrep, seed)` returns the chunk's
# rejections, or c(rejections, valid) if some replications can fail; only
# these counts are kept, so memory is bounded by one chunk per core,
# whatever nrep. Chunk seeds are seed, seed + 1, ...; with
# nrep <= batch_size (or one core, unbatched) this is a single
# run_chunk(nrep, seed) call, so it equals one direct call to the backend
# with that seed.
simulate_in_chunks <- function(nrep, seed, cores, run_chunk, batch_size = Inf) {
  chunks <- split_replications(nrep, number_of_chunks(nrep, cores, batch_size))
  seeds <- offset_seed(seed, seq_along(chunks) - 1)
  results <- run_in_parallel(
    seq_along(chunks),
    function(i) {
      out <- run_chunk(chunks[i], seeds[i])
      if (!length(out) %in% c(1, 2, 4) || any(!is.finite(out))) abort_run("The simulation returned invalid outcome counts.")
      if (length(out) == 1) c(out, chunks[i], chunks[i], chunks[i]) else
        if (length(out) == 2) c(out, chunks[i], out[2]) else out
    },
    cores
  )
  results <- matrix(results, nrow = 4)
  denominator <- sum(results[2, ])
  if (denominator == 0) {
    abort_run("None of the simulated data sets could be analysed. Check the population values, or try a larger n.")
  }
  attempted <- sum(results[3, ]); valid <- sum(results[4, ])
  if (valid > attempted || sum(results[1, ]) > valid) abort_run("The simulation returned inconsistent outcome counts.")
  list(rejections = sum(results[1, ]), nrep = denominator,
    attempted = attempted, valid = valid, failed = attempted - valid)
}

# Check runs for simulation backends: a recovered value from one large
# simulated data set agrees with the specified value if it is within 5
# standard errors of it. Chance alone puts a correct translation outside
# 5 SEs about once in 1.7 million checks; a translation error (a swapped
# sign, group or path) is many SEs out at n = 100,000.
check_run_rows <- function(parameter, specified, recovered, se) {
  data.frame(
    parameter = parameter,
    specified = specified,
    recovered = recovered,
    ok = abs(recovered - specified) <= 5 * se
  )
}

check_run_n <- function() 100000L

# Smallest step between valid sample sizes (1 unless groups must split
# evenly); every multiple of it is valid.
valid_n_step <- function(spec) {
  groups <- group_split(spec)
  if (is.null(groups)) {
    return(1)
  }
  allocation <- sample_allocation(spec)
  step <- allocation_step(allocation)
  if (is.null(step) || !is.finite(step) || step < 1 || !isTRUE(groups$valid(step))) {
    abort_run("This allocation cannot be represented as whole groups reliably. Use simple relative group sizes, such as 1 : 2 or 2 : 3.")
  }
  step
}

# Run `expr` for its value only: silence a backend's console output,
# messages and warnings. Errors still propagate (to call_backend()).
quietly <- function(expr) {
  result <- NULL
  utils::capture.output(
    result <- suppressWarnings(suppressMessages(suppressPackageStartupMessages(expr)))
  )
  result
}

# Chunks for nrep replications. With a batch size: the fewest chunks with
# at most batch_size replications each, never depending on the cores.
# Without one (batch_size = Inf): one chunk per core.
number_of_chunks <- function(nrep, cores, batch_size = Inf) {
  if (is.finite(batch_size)) {
    return(as.integer(max(1, ceiling(nrep / batch_size))))
  }
  as.integer(max(1, cores))
}

# Replications per chunk: as equal as possible, at most `chunks` chunks.
split_replications <- function(nrep, chunks) {
  k <- max(1L, min(as.integer(chunks), as.integer(nrep)))
  base <- nrep %/% k
  base + c(rep(1L, nrep %% k), rep(0L, k - nrep %% k))
}

# Deterministic, distinct seeds derived from one seed, kept in R's valid
# range (1 to 2^31 - 1).
offset_seed <- function(seed, offset) {
  as.integer((seed - 1 + offset) %% 2147483646 + 1)
}

run_in_parallel <- function(x, f, cores) {
  if (cores > 1 && .Platform$OS.type == "unix") {
    results <- parallel::mclapply(x, f, mc.cores = cores, mc.set.seed = FALSE)
    failed <- vapply(results, inherits, logical(1), what = "try-error")
    if (any(failed)) {
      abort_run(paste0(
        "The power simulation failed: ",
        conditionMessage(attr(results[[which(failed)[1]]], "condition"))
      ))
    }
    return(unlist(results))
  }
  unlist(lapply(x, f))
}

# Cores for simulation: option powerkit.cores, else the POWERKIT_CORES
# environment variable, else 1.
powerkit_cores <- function() {
  cores <- getOption("powerkit.cores", Sys.getenv("POWERKIT_CORES", "1"))
  cores <- suppressWarnings(as.integer(cores))
  if (is.na(cores) || cores < 1) 1L else cores
}

# Evaluate a backend call, turning its errors into a plain-English powerkit
# error and silencing its console messages.
call_backend <- function(backend, expr) {
  tryCatch(
    suppressMessages(expr),
    error = function(e) {
      # Nested calls (a backend run inside another's simulation) report once.
      if (inherits(e, "powerkit_run_error")) stop(e)
      # A backend in Suggests that isn't installed.
      if (inherits(e, "packageNotFoundError")) {
        abort_run(missing_packages_message(e$package), class = "powerkit_missing_package")
      }
      abort_run(sprintf(
        "%s could not run this design. It reported: %s",
        backend, trimws(conditionMessage(e))
      ))
    }
  )
}

# Evaluate `expr` with the random-number generator seeded, then restore the
# caller's RNG state. With seed = NULL, just evaluate `expr`.
with_seed <- function(seed, expr) {
  if (is.null(seed)) {
    return(expr)
  }
  env <- globalenv()
  old <- if (exists(".Random.seed", envir = env, inherits = FALSE)) get(".Random.seed", envir = env)
  on.exit(
    if (is.null(old)) {
      rm(".Random.seed", envir = env)
    } else {
      assign(".Random.seed", old, envir = env)
    }
  )
  set.seed(seed)
  expr
}
