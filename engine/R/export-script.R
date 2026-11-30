#' Write an R script that reproduces a result
#'
#' Writes a standalone R script that reproduces a [run_spec()] result by
#' calling the package that computed it (pwr, stats, pwrss, Spower, Superpower,
#' InteractionPoweR or power4mome) directly, with the design's values
#' filled in and a comment on each argument. powerkit is not needed to run
#' the script.
#'
#' The script repeats what powerkit did, so it gives the same numbers with
#' the same package versions:
#' * simulations use powerkit's seeds and its split of the replications
#'   into batches (one per core, or for power4mome batches of at most
#'   `provenance$batch_size` replications), each an ordinary call to the
#'   backend with its own seed;
#' * for a sample-size goal it simulates every sample size powerkit
#'   simulated and fits the same probit curve to find the required n and
#'   its 95% interval (powerkit's quicker first pass, which only chose
#'   those sizes, is not repeated);
#' * corrected count-test searches also replay fresh confirmation studies
#'   and the selection-adjusted one-sided binomial lower bound; their
#'   returned sample size is checked, not necessarily the minimum;
#' * exact 2x2 results use `ANOVA_exact()` under the run's seed;
#' * exact basic-test results call pwr's formula, or for two proportions
#'   `power.prop.test()` (equal groups) or pwrss (unequal groups) (for a sample-size goal, at
#'   the sizes powerkit computed, around the required n).
#'
#' When the spec gives `options > attrition`, the script also works out the
#' number to recruit, as [run_spec()] does. It ends by comparing its numbers
#' with powerkit's and printing `sessionInfo()`. It doesn't repeat the check
#' run.
#'
#' @param spec The spec the result was run from: a list, a JSON string or a
#'   path to a JSON file.
#' @param result The `powerkit_result` returned by [run_spec()] for `spec`.
#' @param file Path to write the script to (UTF-8), or `NULL` to only
#'   return it.
#'
#' @return The script as a single string; invisibly if `file` is given.
#' @seealso [export_citations()]
#' @export
#' @examples
#' \donttest{
#' spec <- read_spec(system.file("specs", "anova_2x2_mixed.json", package = "powerkit"))
#' result <- run_spec(spec)
#' cat(export_script(spec, result))
#' }
export_script <- function(spec, result, file = NULL) {
  spec <- spec_for_export(spec, result)
  lines <- if (justified_alpha_goal(spec)) justified_alpha_script(spec, result) else if (precision_goal(spec)) {
    precision_script(spec, result)
  } else if (prediction_goal(spec)) {
    prediction_script(spec, result)
  } else switch(
    result$provenance$backend,
    pwr = ,
    stats = if (is_group_treatment(spec)) {
      powertools_script(spec, result)
    } else if (continuity_corrected(spec)) {
      corrected_exact_script(spec, result)
    } else if (binom_test_method(spec)) {
      binom_test_script(spec, result)
    } else if (heterogeneity_test(spec)) {
      heterogeneity_script(spec, result)
    } else if (variance_formula_test(spec)) {
      variance_script(spec, result)
    } else if (regression_measured(spec)) {
      pwrss_script(spec, result)
    } else if (manova_by_v(spec)) {
      pillai_script(spec, result)
    } else if (welch_levy_test(spec)) {
      welch_levy_script(spec, result)
    } else if (icc_exact_test(spec)) {
      reliability_script(spec, result)
    } else if (hotelling_formula_test(spec)) {
      hotelling_script(spec, result)
    } else {
      pwr_script(spec, result)
    },
    pwrss = if (rmcorr_test(spec)) {
      rmcorr_script(spec, result)
    } else if (spec$template %in% c("tost_correlation", "tost_two_proportions")) {
      toster_script(spec, result)
    } else if (mediation_joint_test(spec)) {
      mediation_joint_script(spec, result)
    } else if (spec$design == "generic_test") {
      generic_script(spec, result)
    } else if (small_telescopes_test(spec)) {
      telescope_script(spec, result)
    } else if (startsWith(spec$template, "noninf_")) {
      noninf_script(spec, result)
    } else if (minimum_effect_test(spec)) {
      met_script(spec, result)
    } else if (pwrss_covers(spec)) {
      pwrss_script(spec, result)
    } else {
      pwr_script(spec, result)
    },
    Spower = if (identical(spec$template, "repeated_glmm")) repeated_glmm_script(spec, result) else
      if (levene_test(spec)) levene_script(spec, result) else
      if (mcnemar_chisq_test(spec)) mcnemar_chisq_script(spec, result) else
      if (cluster_glmer_test(spec)) cluster_glmer_script(spec, result) else
      if (identical(spec$design, "poisson_regression") && identical(spec$template, "interaction")) count_interaction_script(spec, result) else
      if (meta_subgroups(spec)) meta_subgroups_script(spec, result) else
      if (meta_regression(spec) || meta_heterogeneity(spec)) meta_more_script(spec, result) else
      if (identical(spec$design, "meta_analysis")) meta_hk_script(spec, result) else
      if (identical(spec$template, "multicategorical")) mediation_mcx_script(spec, result) else
      if (identical(spec$template, "binary_mediator")) mediation_binm_script(spec, result) else
      if (identical(spec$template, "ordinal_mediator")) mediation_ordm_script(spec, result) else
      if (identical(spec$template, "binary_or_count_outcome")) mediation_yglm_script(spec, result) else spower_script(spec, result),
    Superpower = superpower_script(spec, result),
    InteractionPoweR = interactionpower_script(spec, result),
    power4mome = if (identical(spec$design, "dyadic")) apim_script(spec, result) else power4mome_script(spec, result),
    TOSTER = toster_script(spec, result),
    bfpwr = bfpwr_script(spec, result),
    BayesFactor = bfpwr_script(spec, result),
    metapower = if (meta_subgroups(spec)) meta_subgroups_script(spec, result) else metapower_script(spec, result),
    POMADE = pomade_script(spec, result),
    powertools = powertools_script(spec, result),
    semPower = sempower_script(spec, result),
    WebPower = sempower_script(spec, result),
    Hmisc = ,
    powerSurvEpi = survival_script(spec, result),
    ICC.Sample.Size = ,
    statpsych = ,
    kappaSize = reliability_script(spec, result),
    SimplyAgree = bland_altman_script(spec, result),
    longpower = growth_script(spec, result),
    irtpwr = irt_script(spec, result),
    simr = switch(spec$template, two_level = two_level_script(spec, result), three_level = three_level_script(spec, result),
      item_predictor = item_predictor_script(spec, result),
      crossed_conditions = crossed_conditions_script(spec, result), repeated_glmm = repeated_glmm_script(spec, result),
      simr_script(spec, result)),
    abort_export(sprintf(
      "Script export isn't available for results from %s.", result$provenance$backend
    ))
  )
  lines <- add_recruitment_section(lines, spec, result)
  lines <- add_screening_section(lines, spec, result)
  lines <- c(lines, simulated_data_section(spec, simulated_data_n(spec, result), result$provenance$seed))
  lines <- c(lines, evidence_section(result$provenance$evidence))
  text <- paste(c(lines, ""), collapse = "\n")
  if (is.null(file)) {
    return(text)
  }
  write_utf8(text, file)
  invisible(text)
}

# The validated spec, after checking that `result` was run from it.
spec_for_export <- function(spec, result) {
  if (!inherits(result, "powerkit_result")) {
    abort_export("'result' should be the result of run_spec() (a powerkit result).")
  }
  spec <- withCallingHandlers(
    validate_spec(spec),
    powerkit_spec_warning = function(w) invokeRestart("muffleWarning")
  )
  if (!identical(spec_hash(spec), result$provenance$spec_hash)) {
    abort_export(
      "This result wasn't produced from this spec (their spec hashes differ). Export the spec and the result from the same run."
    )
  }
  if (identical(result$provenance$method, "simulation") && !is.data.frame(result$provenance$simulations)) {
    abort_export(
      "This result doesn't record the seed of each simulated sample size, which the script needs. It may come from an older version of powerkit; run the spec again."
    )
  }
  # A two-group X's paths given as Cohen's d: the script uses the paths the
  # run found (result > group_d).
  for (path in names(result$group_d$found_paths)) spec$population$paths[[path]] <- result$group_d$found_paths[[path]]
  spec
}

abort_export <- function(message) {
  abort_run(message, class = "powerkit_export_error")
}

write_utf8 <- function(text, file) {
  con <- file(file, open = "w", encoding = "UTF-8")
  on.exit(close(con))
  writeLines(text, con, sep = "")
}

# R code for a value: numbers to 15 significant digits (17 if needed to
# give back exactly the same number), strings quoted, vectors in c().
r_code <- function(x) {
  one <- function(v) {
    if (is.character(v)) {
      return(encodeString(v, quote = "\""))
    }
    if (is.logical(v)) {
      return(if (is.na(v)) "NA" else as.character(v))
    }
    if (is.na(v)) {
      return("NA")
    }
    short <- format(v, digits = 15, scientific = FALSE, trim = TRUE)
    if (as.numeric(short) == v) short else sprintf("%.17g", v)
  }
  x <- unlist(x, use.names = FALSE)
  values <- vapply(x, one, character(1), USE.NAMES = FALSE)
  if (length(values) == 1) values else paste0("c(", paste(values, collapse = ", "), ")")
}

# A label or level for use in a comment, on one line.
comment_text <- function(x) gsub("[\r\n]+", " ", as.character(x))

# Lines of a string built from one line per element, as R code.
r_multiline_string <- function(name, lines, comment) {
  c(
    comment,
    sprintf("%s <- paste(", name),
    paste0("  ", vapply(lines, encodeString, character(1), quote = "\"", USE.NAMES = FALSE), ","),
    "  sep = \"\\n\"",
    ")"
  )
}

# Script sections shared by every backend ------------------------------------

# Who did the calculation, and what to cite. Where powerkit computes a
# published formula itself with base R's distributions, base R didn't
# "do" the calculation: the formula's source, named in the comments, is
# what to cite beside R. citation() takes a package's name ("stats").
script_credit <- function(package) {
  if (identical(package, "base R's stats package")) {
    return(c(
      "# powerkit's code for a published formula did this calculation, using base R's",
      "# stats package for the distributions; the comments below set out the formula",
      "# and name its source where it has one. Please cite R (run citation(\"stats\"))",
      "# and the formula's source."
    ))
  }
  c(sprintf("# %s did this calculation. Please cite it: run citation(\"%s\"),", package, package),
    "# and see powerkit's citations export for its method paper.")
}

script_header <- function(spec, result, package, call_description) {
  p <- result$provenance
  versions <- p$packages[names(p$packages) != "powerkit"]
  c(
    sprintf("# Reproduces a powerkit power analysis by calling %s directly.", package),
    "# powerkit itself is not needed to run this script.",
    "#",
    sprintf("# Generated by powerkit %s on %s.", p$packages[["powerkit"]], format(Sys.Date(), "%d %B %Y")),
    sprintf("# Design specification hash (SHA-256): %s", p$spec_hash),
    sprintf("# powerkit's run used %s and %s.", p$r_version, paste(names(versions), versions, collapse = ", ")),
    "# Other versions of these packages may give slightly different numbers.",
    "#",
    sprintf("# Design: %s", design_description(spec)),
    sprintf("# Goal: %s", goal_description(spec)),
    sprintf("# Method: %s", method_description(result)),
    sprintf("# Calculation: %s", call_description),
    "# The checks recorded for this analysis are listed at the end of this script.",
    "#",
    script_credit(package),
    ""
  )
}

# The evidence record, at the end of the script so that the code comes
# first: "no record yet" reads as a failed check when it opens the file.
evidence_section <- function(evidence) {
  c(
    "",
    "# Checks recorded for this analysis ------------------------------------------",
    "# From powerkit's evidence register, for this version of the analysis.",
    paste0("# ", comment_text(evidence_record_text(evidence)))
  )
}

design_description <- function(spec) {
  v <- spec$variables
  factor_kind <- function(role) if (identical(v[[role]]$type, "within_factor")) "within" else "between participants"
  label <- function(role) comment_text(v[[role]]$label)
  levels <- function(role) paste(comment_text(unlist(v[[role]]$levels)), collapse = ", ")
  if (rank_test(spec)) {
    return(rank_design_description(spec, label, levels))
  }
  if (identical(spec$design, "prediction_model")) {
    return(prediction_design_description(spec, label, levels))
  }
  if (bayes_factor_test(spec)) {
    return(bayes_design_description(spec, label, levels))
  }
  if (minimum_effect_test(spec)) {
    base <- spec
    base$target_test$method <- if (identical(spec$template, "independent_t")) "student_t" else "t_test"
    return(sprintf("minimum-effect test (smallest effect of interest %s = %s): %s",
      if (identical(spec$template, "paired_t")) "d_z" else "d", format_number(spec$population$margin), design_description(base)))
  }
  if (meta_subgroups(spec)) {
    return(sprintf("%s meta-analysis of %s: does the average effect differ between %d kinds of study (%s = %s), %s, studies of %s participants with I-squared %s",
      if (identical(spec$target_test$model, "fixed")) "fixed-effect" else "random-effects", label("Y"),
      length(unlist(spec$population$effects)), if (identical(spec$population$metric, "r")) "r" else "Cohen's d",
      paste(format_number(as.numeric(unlist(spec$population$effects))), collapse = ", "),
      if (hartung_knapp_test(spec)) "Hartung-Knapp test" else "Q test", format_number(spec$population$study_size), format_number(spec$population$i2)))
  }
  if (identical(spec$design, "meta_analysis")) {
    return(meta_design_description(spec, label))
  }
  if (identical(spec$design, "survival")) {
    return(survival_design_description(spec, label))
  }
  if (bland_altman_test(spec)) {
    return(bland_altman_design_description(spec, label))
  }
  if (identical(spec$design, "reliability")) {
    return(reliability_design_description(spec, label))
  }
  if (identical(spec$design, "irt")) {
    return(irt_design_description(spec, label))
  }
  if (identical(spec$design, "dyadic")) {
    members <- unlist(spec$population$members %||% list("member 1", "member 2"))
    effect <- switch(spec$target_test$effect, actor = "the actor effect", partner = "the partner effect",
      actor_1 = sprintf("the actor effect for %s", members[1]), actor_2 = sprintf("the actor effect for %s", members[2]),
      partner_12 = sprintf("the partner effect of %s on %s", members[1], members[2]),
      partner_21 = sprintf("the partner effect of %s on %s", members[2], members[1]))
    return(sprintf("actor-partner interdependence model for %s dyads: %s predicting %s; effect tested: %s",
      if (isTRUE(spec$population$distinguishable)) "distinguishable" else "indistinguishable", label("X"), label("Y"), effect))
  }
  switch(
    paste(spec$design, spec$template, sep = "/"),
    "basic_test/one_sample_t" = sprintf("one-sample t-test of %s", label("Y")),
    "basic_test/independent_t" = sprintf(
      "independent-samples t-test (%s) of %s between the groups of %s (%s)",
      if (spec$target_test$method == "welch_t") "Welch's" else "Student's",
      label("Y"), label("X"), levels("X")
    ),
    "basic_test/paired_t" = sprintf(
      "paired-samples t-test of %s between the conditions of %s (%s)", label("Y"), label("X"), levels("X")
    ),
    "basic_test/correlation" = sprintf(
      "%s of %s with %s",
      switch(spec$target_test$method %||% "pearson", spearman = "Spearman's rank correlation (rho)", kendall = "Kendall's rank correlation (tau)", "Pearson correlation"),
      label("X"), label("Y")
    ),
    "basic_test/two_proportions" = sprintf(
      "%s of two proportions: %s between the groups of %s (%s)",
      if (identical(spec$target_test$method, "fisher_exact")) "Fisher's exact test" else "z test",
      label("Y"), label("X"), levels("X")
    ),
    "basic_test/two_correlations" = sprintf(
      "comparison of two correlations (Fisher's z test): %s with %s, between the groups of %s (%s)",
      label("X"), label("Y"), label("G"), levels("G")
    ),
    "basic_test/overlapping_correlations" = sprintf(
      "comparison of two dependent correlations (Steiger's z test), same people: %s with %s against %s with %s",
      label("X"), label("Y"), label("X"), label("Z")
    ),
    "basic_test/nonoverlapping_correlations" = sprintf(
      "comparison of two dependent correlations (Steiger's z test), same people: %s with %s against %s with %s",
      label("X1"), label("Y1"), label("X2"), label("Y2")
    ),
    "basic_test/chi_square_gof" = if (chisq_by_w(spec)) {
      sprintf("chi-square goodness-of-fit test of %s (%s), from Cohen's w", label("Y"), levels("Y"))
    } else {
      sprintf(
        "chi-square goodness-of-fit test of %s (%s) against %s proportions",
        label("Y"), levels("Y"), if (is.null(spec$population$null_probabilities)) "equal" else "fixed"
      )
    },
    "factorial_anova/oneway_ancova" = sprintf(
      "one-way ANCOVA of %s across the %d groups of %s (%s), adjusting for %s covariate%s; omnibus F test",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A"),
      spec$population$covariates, if (spec$population$covariates == 1) "" else "s"
    ),
    "factorial_anova/factorial_ancova" = sprintf(
      "two-way ANCOVA of %s: %s (%s) by %s (%s), adjusting for %s covariate%s; effect tested: %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"),
      spec$population$covariates, if (spec$population$covariates == 1) "" else "s", anova_effect_name(spec)
    ),
    "factorial_anova/oneway_contrast" = sprintf(
      "planned comparison of %s across the %d groups of %s (%s), with weights %s; t test of the contrast",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A"),
      paste(format_number(as.numeric(unlist(spec$target_test$weights))), collapse = ", ")
    ),
    "basic_test/repeated_measures_correlation" = sprintf(
      "repeated-measures correlation: do %s and %s go together within people, each measured %s times?",
      label("X"), label("Y"), spec$population$measurements
    ),
    "basic_test/one_variance" = sprintf(
      "chi-square test of one variance: is the variance of %s different from a fixed value?",
      label("Y")
    ),
    "basic_test/proportion_trend" = sprintf(
      "Cochran-Armitage test of a linear trend in %s = %s across the %d groups of %s in order (%s), scores %s",
      label("Y"), comment_text(unlist(v$Y$levels)[2] %||% "yes"), length(unlist(v$X$levels)), label("X"), levels("X"),
      paste(format_number(trend_scores(spec)), collapse = ", ")
    ),
    "basic_test/two_variances" = sprintf(
      "F test of two variances: does the variance of %s differ between the groups of %s (%s)?",
      label("Y"), label("G"), levels("G")
    ),
    "basic_test/manova" = if (is.null(v$B)) {
      sprintf(
        "%s of %s across the %d groups of %s (%s); %s",
        if (permanova_test(spec)) "one-way PERMANOVA" else "one-way MANOVA",
        paste(vapply(manova_outcomes(spec), label, character(1)), collapse = ", "), length(unlist(v$A$levels)), label("A"), levels("A"),
        if (permanova_test(spec)) {
          sprintf("vegan's adonis2() permutation test on Euclidean distances between the standardised outcomes, %s", score_shape_words(spec$population$score_shape))
        } else {
          paste0("Pillai's trace", if (length(unlist(v$A$levels)) == 2) " (with two groups, Hotelling's T-squared)" else "")
        }
      )
    } else {
      sprintf(
        "%s of %s by %s (%s) and %s (%s); %s of %s",
        if (permanova_test(spec)) "two-way PERMANOVA" else "two-way MANOVA",
        paste(vapply(manova_outcomes(spec), label, character(1)), collapse = ", "), label("A"), levels("A"), label("B"), levels("B"),
        if (permanova_test(spec)) "vegan's adonis2() permutation test" else "Pillai's trace",
        switch(spec$target_test$effect, main_effect_A = label("A"), main_effect_B = label("B"), interaction = "their interaction")
      )
    },
    "basic_test/hotelling_one" = sprintf(
      "one-sample Hotelling's T-squared: do the means of %s differ from the fixed values (%s)?",
      paste(vapply(manova_outcomes(spec), label, character(1)), collapse = ", "),
      paste(format_number(as.numeric(unlist(spec$population$mu0))), collapse = ", ")
    ),
    "basic_test/paired_variances" = sprintf(
      "Pitman-Morgan test of two paired variances: does the variance of %s differ between %s (%s), in the same people?",
      label("Y"), label("X"), levels("X")
    ),
    "basic_test/one_proportion" = sprintf(
      "%s of one proportion: %s = %s, compared with a fixed value",
      if (isTRUE(spec$target_test$method %in% c("z_test", "z_test_corrected"))) "z test (prop.test())" else "exact binomial test",
      label("Y"), comment_text(unlist(v$Y$levels)[2])
    ),
    "basic_test/mcnemar" = sprintf(
      "McNemar's exact test: %s = %s, compared between the conditions of %s (%s), same people",
      label("Y"), comment_text(unlist(v$Y$levels)[2]), label("X"), levels("X")
    ),
    "factorial_anova/oneway_between" = sprintf(
      "one-way between-participants ANOVA of %s across the %d groups of %s (%s); %s",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A"),
      if (welch_anova(spec)) "Welch's F test (variances not assumed equal)" else "omnibus F test"
    ),
    "factorial_anova/oneway_within" = sprintf(
      "one-way repeated-measures ANOVA of %s across the %d conditions of %s (%s), the same people in every condition; omnibus F test, %s",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A"), sphericity_words(spec)
    ),
    "ordinal_regression/ordinal_two_groups" = sprintf(
      "ordinal outcome: %s (%s, in order) compared between the groups of %s (%s), proportional odds",
      label("Y"), levels("Y"), label("X"), levels("X")
    ),
    "logistic_regression/factorial" = sprintf(
      "logistic regression of %s (%s) on %s (%s) by %s (%s), different people in every cell; effect tested: %s",
      label("Y"), levels("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec)
    ),
    "logistic_regression/single_predictor" = sprintf(
      "logistic regression of %s (%s) on %s%s: Wald z test of %s",
      label("Y"), levels("Y"), label("X"),
      if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      if (isTRUE((spec$population$r2_other_predictors %||% 0) > 0)) "its coefficient, adjusting for other predictors" else "its coefficient"
    ),
    "panel/riclpm" = sprintf(
      "random-intercept cross-lagged panel model: %s and %s at %d waves; powRICLPM's simulation, lavaan's Wald z test of %s%s",
      label("X"), label("Y"), as.integer(spec$population$waves),
      switch(spec$target_test$effect, cross_lagged_xy = "the cross-lagged effect of X on Y", cross_lagged_yx = "the cross-lagged effect of Y on X",
        autoregressive_x = "X's autoregressive effect", autoregressive_y = "Y's autoregressive effect"),
      if (identical(spec$population$constraints %||% "none", "lagged")) " (lagged effects equal over time)" else " (from the first wave to the second; lagged effects free over time)"
    ),
    "time_series/its" = sprintf(
      "interrupted time series: %s, %d points before the intervention; PITS's simulated series, nlme's gls() with AR(1) errors (%s), %s",
      label("Y"), as.integer(spec$population$n_pre),
      if (identical(spec$target_test$method, "gls_ml")) "maximum likelihood, PITS's own test" else "REML",
      switch(spec$target_test$effect, level = "the level change", slope = "the slope change", both = "the level and slope changes together")
    ),
    "factor_analysis/efa" = sprintf(
      "exploratory factor analysis: will %d factor%s of %d items each in %s be recovered (loading %s)? psych's fa(), every factor's loadings with Tucker's congruence of at least %s",
      as.integer(spec$population$factors), if (spec$population$factors > 1) "s" else "", as.integer(spec$population$items_per_factor),
      label("Y"), format_number(spec$population$loading), format_number(spec$target_test$congruence %||% 0.95)
    ),
    "mixture/lpa" = sprintf(
      "latent profile analysis: will %d profiles of people on %d indicators (%s) be found? mclust's models with 1 to %d profiles, the BIC choosing among them",
      as.integer(spec$population$profiles), as.integer(spec$population$indicators), label("Y"), as.integer(spec$population$profiles) + 1L
    ),
    "signal_detection/dprime" = sprintf(
      "signal detection: does sensitivity (d') in %s differ between %s (%s, %s)? Each person's d' from their hits and false alarms, then %s",
      label("Y"), label("G"), levels("G"),
      if (identical(v$G$type, "within_factor")) "the same people in both" else "different people in each",
      if (identical(v$G$type, "within_factor")) "the paired t-test" else "Student's t-test"
    ),
    "regression_interaction/group_moderator" = sprintf(
      "moderation by groups: does the slope of %s on %s differ between the %d groups of %s (%s)? F test of the X x A terms",
      label("Y"), label("X"), length(unlist(v$A$levels)), label("A"), levels("A")
    ),
    "logistic_regression/interaction" = sprintf(
      "moderation of a yes/no outcome: logistic regression of %s (%s) on %s%s, %s%s and their product; Wald z test of the product's coefficient",
      label("Y"), levels("Y"), label("X"), if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      label("W"), if (identical(v$W$type, "binary")) sprintf(" (%s)", levels("W")) else ""
    ),
    "logistic_regression/multinomial_interaction" = sprintf(
      "moderation of an outcome in unordered categories: multinomial logistic regression of %s (%s; the first is the reference) on %s%s, %s%s and their product; %s",
      label("Y"), levels("Y"), label("X"), if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      label("W"), if (identical(v$W$type, "binary")) sprintf(" (%s)", levels("W")) else "",
      if (identical(spec$target_test$method, "wald_z")) {
        sprintf("Wald z test of the product's coefficient for %s against %s", multinomial_level(spec, multinomial_category(spec)), multinomial_level(spec, 1))
      } else {
        "likelihood-ratio test of the product's coefficients for every category"
      }
    ),
    "logistic_regression/multinomial" = sprintf(
      "multinomial logistic regression of %s (%s; the first is the reference) on %s%s: %s%s",
      label("Y"), levels("Y"), label("X"),
      if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      if (identical(spec$target_test$method, "wald_z")) {
        sprintf("Wald z test of its coefficient for %s against %s", multinomial_level(spec, multinomial_category(spec)), multinomial_level(spec, 1))
      } else {
        "likelihood-ratio test of its coefficients for every category"
      },
      if (isTRUE((spec$population$r2_other_predictors %||% 0) > 0)) ", adjusting for other predictors" else ""
    ),
    "poisson_regression/interaction" = sprintf(
      "%s regression of %s (a count) on %s%s, %s%s and their product: the Wald z test of the X x W coefficient",
      if ((spec$population$dispersion %||% 0) > 0) "negative binomial" else "Poisson", label("Y"),
      label("X"), if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      label("W"), if (identical(v$W$type, "binary")) sprintf(" (%s)", levels("W")) else ""
    ),
    "poisson_regression/single_predictor_count" = if (zero_inflated_test(spec)) sprintf(
      "zero-inflated %s regression of %s (a count) on %s%s, with %s%% extra zeros: %s%s",
      if (negative_binomial_counts(spec)) "negative binomial" else "Poisson", label("Y"), label("X"),
      if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      format_number(100 * spec$population$zero_prob),
      switch(spec$target_test$effect,
        zero_odds_ratio = "Wald z test of its coefficient in the zero part",
        rate_and_zero = "likelihood-ratio test of its coefficients in both parts",
        "Wald z test of its coefficient in the count part"
      ),
      if (isTRUE((spec$population$r2_other_predictors %||% 0) > 0)) ", adjusting for other predictors" else ""
    ) else sprintf(
      "%s regression of %s (a count) on %s%s: Wald z test of %s",
      if (negative_binomial_test(spec)) "negative binomial" else "Poisson", label("Y"), label("X"),
      if (identical(v$X$type, "binary")) sprintf(" (%s)", levels("X")) else "",
      if (isTRUE((spec$population$r2_other_predictors %||% 0) > 0)) "its coefficient, adjusting for other predictors" else "its coefficient"
    ),
    "multiple_regression/r2_zero" = sprintf(
      "multiple regression of %s on %s predictors: is R-squared greater than 0? (F test)",
      label("Y"), spec$population$predictors
    ),
    "multiple_regression/single_coefficient" = sprintf(
      "multiple regression of %s on %s%s: is its coefficient different from 0? (%s)",
      label("Y"), comment_text(v$X$label %||% "the predictor"),
      if (spec$population$predictors_total > 1) sprintf(" and %s other predictors", spec$population$predictors_total - 1) else "",
      switch(spec$target_test$method,
        ols_hc3 = "t test with HC3 robust standard errors",
        ols_hc4 = "t test with HC4 robust standard errors",
        quantile_regression = sprintf("quantile regression of the %s quantile", format(spec$population$quantile %||% 0.5)),
        "t test, as an F test"
      )
    ),
    "multiple_regression/r2_increase" = sprintf(
      "multiple regression of %s: does adding %s predictors to %s others increase R-squared? (F test)",
      label("Y"), spec$population$predictors_tested,
      spec$population$predictors_total - spec$population$predictors_tested
    ),
    "equivalence_test/tost_independent" = sprintf(
      "equivalence test (two one-sided t-tests, TOST) of %s between the groups of %s (%s)",
      label("Y"), label("X"), levels("X")
    ),
    "equivalence_test/tost_paired" = sprintf(
      "equivalence test (two one-sided paired t-tests, TOST) of %s between %s (%s)",
      label("Y"), label("X"), levels("X")
    ),
    "equivalence_test/tost_one_sample" = sprintf(
      "equivalence test (two one-sided one-sample t-tests, TOST) of %s against a fixed value", label("Y")
    ),
    "equivalence_test/noninf_independent" = sprintf(
      "non-inferiority test (one-sided t-test against the margin) of %s between the groups of %s (%s)", label("Y"), label("X"), levels("X")
    ),
    "equivalence_test/noninf_paired" = sprintf(
      "non-inferiority test (one-sided paired t-test against the margin) of %s between %s (%s)", label("Y"), label("X"), levels("X")
    ),
    "equivalence_test/noninf_one_sample" = sprintf(
      "non-inferiority test (one-sided one-sample t-test against the margin) of %s against a reference value", label("Y")
    ),
    "equivalence_test/noninf_two_proportions" = sprintf(
      "non-inferiority test (one-sided z test against the margin) of %s between the groups of %s (%s)", label("Y"), label("X"), levels("X")
    ),
    "equivalence_test/tost_correlation" = sprintf(
      "equivalence test (two one-sided z tests on Fisher's z, TOST) of the correlation between %s and %s", label("X"), label("Y")
    ),
    "equivalence_test/tost_two_proportions" = sprintf(
      "equivalence test (two one-sided z tests, TOST) of the difference in %s between the groups of %s (%s)",
      label("Y"), label("X"), levels("X")
    ),
    "cluster_trial/cluster_randomised" = sprintf(
      "cluster-randomised trial: %s compared between the conditions of %s (%s), whole groups of %s assigned to each; %s",
      label("Y"), label("X"), levels("X"), spec$population$cluster_size, cluster_test_words(spec, "t test of the difference")
    ),
    "cluster_trial/multisite" = sprintf(
      "multisite trial: %s compared between the conditions of %s (%s), people randomised within each group of %s; %s",
      label("Y"), label("X"), levels("X"), spec$population$cluster_size, cluster_test_words(spec, "t test of the average difference")
    ),
    "cluster_trial/group_treatment" = sprintf(
      "group treatment trial: %s compared between the conditions of %s (%s), people randomised one by one and the second condition delivered in groups of %s; %s",
      label("Y"), label("X"), levels("X"), spec$population$cluster_size,
      if (identical(spec$population$metric, "proportion")) "yes/no outcome, z test of the difference in proportions" else "t test with Satterthwaite degrees of freedom"
    ),
    "sem/model_fit" = if (is.null(spec$population[["rmsea"]])) {
      sprintf("structural equation model: %s on %s degrees of freedom, the RMSEA searched",
        switch(spec$target_test$method %||% "chi_square_exact_fit",
          chi_square_close_fit = "the test of close fit", chi_square_not_close_fit = "the test of not-close fit",
          "chi-square test of exact fit"), sem_df(spec))
    } else {
      sprintf(
        "structural equation model: chi-square test of exact fit, power to reject a model with RMSEA %s on %s degrees of freedom",
        spec$population$rmsea, sem_df(spec)
      )
    },
    "sem/invariance" = sem_invariance_description(spec),
    "sem/factor_correlation" = sprintf(
      "correlation between two factors (%s and %s items, loadings %s and %s): chi-square difference test of r = %s against 0",
      spec$population$indicators[[1]], spec$population$indicators[[2]], spec$population$loadings[[1]],
      spec$population$loadings[[2]], spec$population$r
    ),
    "sem/latent_regression" = sprintf(
      "latent regression: chi-square difference test of slope %s (%s) against 0, %s latent predictor%s, %s items per factor (loading %s)",
      spec$population$tested %||% 1L, spec$population$slopes[[spec$population$tested %||% 1L]],
      length(spec$population$slopes), if (length(spec$population$slopes) == 1) "" else "s",
      spec$population$indicators, spec$population$loading
    ),
    "precision/two_groups" = sprintf("confidence interval for Cohen's d of %s (%s) between %s (expected d = %s; two equal groups)",
      label("Y"), "noncentral t", levels("X"), spec$population$d),
    "precision/one_group" = sprintf("confidence interval for the standardised mean of %s (expected %s; noncentral t)", label("Y"), spec$population$d),
    "precision/paired" = sprintf("confidence interval for d_z, the paired difference in %s between %s (expected d_z = %s; noncentral t)",
      label("Y"), levels("X"), spec$population$dz),
    "precision/correlation" = sprintf("confidence interval for the %s correlation of %s and %s (expected r = %s)",
      spec$target_test$method, label("X"), label("Y"), spec$population$r),
    "precision/mean_difference" = sprintf("confidence interval for the difference in mean %s (expected %s, SD %s; two equal groups)",
      label("Y"), format_number(spec$population$difference), format_number(spec$population$sd)),
    "precision/odds_ratio" = sprintf("confidence interval for the odds ratio of %s (expected proportions %s and %s; two equal groups)",
      label("Y"), format_number(spec$population$p1), format_number(spec$population$p2)),
    "precision/icc" = sprintf("confidence interval for the ICC of %s (expected %s, %s ratings per subject)",
      label("Y"), format_number(spec$population$icc), format_number(spec$population$raters)),
    "precision/regression_coefficient" = sprintf("confidence interval for the standardised coefficient of %s on %s (expected %s; %s predictors, R-squared %s)",
      label("Y"), label("X"), format_number(spec$population$b), format_number(spec$population$predictors), format_number(spec$population$r2)),
    "precision/risk_difference" = sprintf("confidence interval for the difference in the proportion %s (expected proportions %s and %s; %s interval; two equal groups)",
      label("Y"), format_number(spec$population$p1), format_number(spec$population$p2),
      switch(spec$target_test$method, newcombe = "Newcombe's", mn = "Miettinen-Nurminen", ac = "Agresti-Caffo", wald = "Wald")),
    "precision/mean" = sprintf("confidence interval for the mean %s (expected SD %s; t interval)", label("Y"), format_number(spec$population$sd)),
    "precision/paired_mean_difference" = sprintf("confidence interval for the mean paired difference in %s between %s (expected SD of the differences %s; t interval)",
      label("Y"), levels("X"), format_number(spec$population$sd_difference)),
    "precision/kappa" = sprintf("confidence interval for kappa, the agreement of %s raters on %s (expected kappa %s; %s categories)",
      format_number(spec$population$raters), label("Y"), format_number(spec$population$kappa), length(spec$population$proportions)),
    "precision/proportion" = sprintf("confidence interval for the proportion %s (expected %s; %s interval)",
      label("Y"), spec$population$p, switch(spec$target_test$method, wilson = "Wilson", agresti_coull = "Agresti-Coull", exact = "exact (Clopper-Pearson)", wald = "Wald")),
    "generic_test/t" = sprintf("generic t test with %s degrees of freedom", spec$population$df),
    "generic_test/f" = sprintf("generic F test with %s and %s degrees of freedom", spec$population$df1, spec$population$df2),
    "generic_test/chi_square" = sprintf("generic chi-square test with %s degrees of freedom", spec$population$df),
    "generic_test/z" = "generic z test (SD 1 under both hypotheses)",
    "basic_test/chi_square_independence" = sprintf(
      "chi-square test of independence of %s (%s) and %s (%s)", label("X"), levels("X"), label("Y"), levels("Y")
    ),
    "factorial_anova/2x2_between" = sprintf(
      "2 x 2 between-participants ANOVA of %s: %s (%s) by %s (%s); effect tested: %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec)
    ),
    "factorial_anova/mixed" = sprintf(
      "mixed ANOVA of %s: %s (%s, between participants) by %s (%s, within); effect tested: %s; %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec), sphericity_words(spec)
    ),
    "factorial_anova/factorial_between" = sprintf(
      "two-factor between-participants ANOVA of %s: %s (%s) by %s (%s); effect tested: %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec)
    ),
    "factorial_anova/factorial_within" = sprintf(
      "two-factor within-participants ANOVA of %s: %s (%s) by %s (%s), everyone in every condition; effect tested: %s; %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec), sphericity_words(spec)
    ),
    "factorial_anova/factorial_three" = sprintf(
      "three-factor ANOVA of %s: %s (%s, %s) by %s (%s, %s) by %s (%s, %s); effect tested: %s%s",
      label("Y"),
      label("A"), levels("A"), factor_kind("A"),
      label("B"), levels("B"), factor_kind("B"),
      label("C"), levels("C"), factor_kind("C"),
      anova_effect_name(spec),
      if (any(three_factor_within(spec))) "; sphericity assumed" else ""
    ),
    "factorial_anova/2x2_mixed" = sprintf(
      "2 x 2 mixed ANOVA of %s: %s (%s, between participants) by %s (%s, within); effect tested: %s",
      label("Y"), label("A"), levels("A"), label("B"), levels("B"), anova_effect_name(spec)
    ),
    "mixed_model/repeated_glmm" = sprintf(
      "%s of %s, measured %s in %d conditions of %s (%s, %s people); %s mixed model with a random intercept for each person; test: %s",
      if (identical(spec$variables$Y$type, "count")) "counts" else
        if (identical(spec$variables$Y$type, "categorical")) "ordered categories" else "yes/no answers", label("Y"),
      if ((spec$population$measurements %||% 1) == 1) "once" else sprintf("%s times", format_number(spec$population$measurements)),
      length(spec$variables$X$levels), label("X"), levels("X"),
      if (identical(spec$variables$X$type, "between_factor")) "between" else "within",
      if (identical(spec$target_test$method, "cochran_q")) "answers simulated from a logistic" else
        if (identical(spec$variables$Y$type, "binary")) "a logistic" else
        if (identical(spec$variables$Y$type, "categorical")) "a cumulative link (proportional odds)" else
        if ((spec$population$dispersion %||% 0) > 0) "a negative binomial" else "a Poisson",
      paste0(if (identical(spec$target_test$method, "cochran_q")) "Cochran's Q" else
        if (identical(spec$target_test$method, "likelihood_ratio")) "likelihood ratio" else "Wald chi-square",
        if (!is.null(spec$variables$W)) sprintf(" of the interaction with %s (%s, between people)", label("W"), levels("W")) else "")
    ),
    "mixed_model/crossed_conditions" = sprintf(
      "participants responding to %s items in %d conditions of %s (%s, %s participants); effect tested: %s",
      format_number(spec$population$items), length(spec$variables$X$levels), label("X"), levels("X"),
      if (identical(spec$variables$X$type, "between_factor")) "between" else "within",
      if (identical(spec$target_test$effect, "pairwise")) {
        sprintf("%s against %s (%s adjustment for all the pairs)", spec$target_test$comparison[[1]],
          spec$target_test$comparison[[2]], spec$target_test$p_adjust %||% "holm")
      } else {
        "any difference between the conditions"
      }
    ),
    "mixed_model/item_predictor" = sprintf(
      "participants responding to %s items, with %s (measured on each %s, per SD); outcome %s%s",
      format_number(spec$population$items), label("X"), if (identical(spec$population$x_level, "trial")) "trial" else "item", label("Y"),
      if (identical(spec$variables$Y$type, "binary")) " (yes/no, a logistic mixed model)" else ""
    ),
    "mixed_model/three_level" = sprintf(
      "three levels, people in groups of %s in sites of %s groups; %s (%s) assigned to %s; outcome %s%s",
      format_number(spec$population$group_size), format_number(spec$population$groups_per_site), label("X"), levels("X"),
      switch(spec$population$assignment, site = "whole sites", group = "groups within each site", person = "people within each group"),
      label("Y"), if (identical(spec$variables$Y$type, "binary")) " (yes/no, a logistic mixed model)" else ""
    ),
    "mixed_model/growth_curve" = growth_design_description(spec, label, levels),
    "mixed_model/two_level" = if (identical(spec$goal$unit, "observations")) sprintf(
      "occasions within people, each person measured on %s occasions (the sample size counts observations): %s (measured on each occasion, centred within people), %s (measured once per person) predicting %s%s; effect tested: %s",
      format_number(spec$population$cluster_size), label("X"), label("W"), label("Y"),
      if (identical(spec$variables$Y$type, "binary")) " (yes/no, a logistic mixed model)" else "",
      switch(spec$target_test$effect, within_effect = sprintf("%s within people", label("X")),
        between_effect = sprintf("%s between people", label("W")), cross_level_interaction = "the cross-level interaction (moderation by the person-level predictor)",
        within_and_interaction = sprintf("%s within people and the cross-level interaction, both significant in the same study (joint power)", label("X")),
        all_effects = "every effect in the model, all significant in the same study (joint power)")
    ) else sprintf(
      "people in groups of %s%s: %s (measured on each person, centred within groups), %s (measured on each group)%s predicting %s%s; effect tested: %s",
      format_number(spec$population$cluster_size),
      if (!is.null(spec$population$groups_per_site)) sprintf(", %s groups in each site", format_number(spec$population$groups_per_site)) else "",
      label("X"), label("W"), if (!is.null(spec$variables$Z)) sprintf(" and %s (measured on each site)", label("Z")) else "", label("Y"),
      if (identical(spec$variables$Y$type, "binary")) " (yes/no, a logistic mixed model)" else "",
      switch(spec$target_test$effect, within_effect = sprintf("%s within groups", label("X")),
        between_effect = sprintf("%s between groups", label("W")), cross_level_interaction = "the cross-level interaction",
        site_effect = sprintf("%s between sites", label("Z")), site_interaction = sprintf("the interaction of %s with %s", label("X"), label("Z")),
        within_and_interaction = sprintf("%s within groups and the cross-level interaction, both significant in the same study (joint power)", label("X")),
        both_interactions = sprintf("the interactions of %s with %s and with %s, both significant in the same study (joint power)", label("X"), label("W"), label("Z")),
        all_effects = "every effect in the model, all significant in the same study (joint power)")
    ),
    "regression_interaction/three_way" = sprintf(
      "three-way regression interaction: does the interaction of %s (X) and %s (W) on %s (Y) depend on %s (Z)?",
      label("X"), label("W"), label("Y"), label("Z")
    ),
    "regression_interaction/two_way" = sprintf(
      "regression interaction: does the effect of %s (X) on %s (Y) depend on %s (W)?",
      label("X"), label("Y"), label("W")
    ),
    "mediation/process_4" = sprintf(
      "%s mediation (PROCESS model 4); indirect effect tested: %s",
      if (length(path_model(spec)$mediators) > 1) "parallel" else "simple", spec$target_test$path
    ),
    "mediation/multicategorical" = sprintf(
      "mediation with X in %d groups (%s, the first the reference), dummy-coded; relative indirect effect tested: %s",
      length(spec$variables$X$levels), levels("X"),
      if (identical(spec$target_test$group %||% "all", "all")) "all of them" else spec$target_test$group
    ),
    "mediation/binary_mediator" = sprintf(
      "mediation with a yes/no mediator (%s), X %s and Y %s; natural indirect effect tested by regression-based causal mediation analysis",
      spec$variables$M$label %||% "M",
      if (identical(spec$variables$X$type, "binary")) sprintf("in two groups (%s)", levels("X")) else "a score",
      if (identical(spec$variables$Y$type, "binary")) "yes/no" else "a score"
    ),
    "mediation/ordinal_mediator" = sprintf(
      "mediation with a mediator in %d ordered categories (%s), X %s and Y %s; indirect effect tested in a latent-response model (lavaan, the mediator's underlying score)",
      length(spec$population$m_probabilities), spec$variables$M$label %||% "M",
      if (identical(spec$variables$X$type, "binary")) sprintf("in two groups (%s)", levels("X")) else "a score",
      if (identical(spec$variables$Y$type, "binary")) "yes/no" else "a score"
    ),
    "mediation/binary_or_count_outcome" = sprintf(
      "mediation with %s outcome (%s), X %s and the mediator (%s) a score; natural indirect effect tested by regression-based causal mediation analysis",
      switch(yglm_outcome(spec), binary = "a yes/no", poisson = "a count (Poisson)", negbin = "a count (negative binomial)"),
      spec$variables$Y$label %||% "Y",
      if (identical(spec$variables$X$type, "binary")) sprintf("in two groups (%s)", levels("X")) else "a score",
      spec$variables$M$label %||% "M"
    ),
    "mediation/process_6" = sprintf(
      "serial mediation (PROCESS model 6); indirect effect tested: %s", spec$target_test$path
    ),
    "moderated_mediation/process_7" = sprintf(
      "first-stage moderated mediation (PROCESS model 7): %s (W) moderates %s (X) -> %s; index of moderated mediation for Y = %s%s",
      label("W"), label("X"), mediator_words(spec, label), label("Y"), tested_mediator_words(spec, label)
    ),
    "moderated_mediation/process_14" = sprintf(
      "second-stage moderated mediation (PROCESS model 14): %s (W) moderates %s -> %s (Y); index of moderated mediation for X = %s%s",
      label("W"), mediator_words(spec, label), label("Y"), label("X"), tested_mediator_words(spec, label)
    ),
    "moderated_mediation/process_8" = ,
    "moderated_mediation/process_58" = ,
    "moderated_mediation/process_59" = {
      w <- as.numeric(unlist(spec$target_test$w_values %||% list(-1, 1)))
      sprintf("moderated mediation (PROCESS model %s): %s (W) moderates %s; the indirect effect of %s (X) on %s (Y) through %s at W = %s minus that at W = %s (SDs from W's mean)",
        sub("process_", "", spec$template, fixed = TRUE), label("W"),
        switch(spec$template, process_8 = "X -> M and the direct path X -> Y", process_58 = "X -> M and M -> Y", process_59 = "X -> M, M -> Y and X -> Y"),
        label("X"), label("Y"), label("M"), format(w[2]), format(w[1]))
    }
  )
}

# The mediator, or each parallel mediator, as "Label (M1)".
mediator_words <- function(spec, label) {
  ms <- path_model(spec)$mediators
  words <- vapply(ms, function(m) sprintf("%s (%s)", label(m), m), character(1))
  if (length(ms) == 1) {
    return(words)
  }
  paste("each of", paste(utils::head(words, -1), collapse = ", "), "and", words[length(words)])
}

tested_mediator_words <- function(spec, label) {
  if (length(path_model(spec)$mediators) < 2) {
    return("")
  }
  m <- modmed_mediator(spec)
  sprintf(", through %s (%s)", label(m), m)
}

rank_design_description <- function(spec, label, levels) {
  v <- spec$variables
  if (art_within(spec)) {
    test <- sprintf(
      "aligned rank transform ANOVA of %s: the %s, %s (%s) by %s (%s), %s",
      label("Y"), anova_effect_name(spec), label("A"), levels("A"), label("B"), levels("B"),
      if (identical(spec$template, "factorial_within")) "both within participants" else "the first between participants, the second within"
    )
    return(sprintf("%s, simulated with %s", test, score_shape_words(spec$population$score_shape)))
  }
  if (aligned_rank_test(spec)) {
    test <- sprintf(
      "aligned rank transform ANOVA of %s: the %s, %s (%s) by %s (%s), both between participants",
      label("Y"), anova_effect_name(spec), label("A"), levels("A"), label("B"), levels("B")
    )
    return(sprintf("%s, simulated with %s", test, score_shape_words(spec$population$score_shape)))
  }
  if (rank_pairs_test(spec)) {
    pair <- comment_text(unlist(spec$target_test$comparison))
    within <- identical(spec$template, "oneway_within")
    test <- sprintf(
      "%s of %s across the %d %s of %s (%s)%s: power for %s against %s, the p-values of all the pairs adjusted by %s",
      rank_pair_test_words(spec$target_test$method), label("Y"), length(unlist(v$A$levels)),
      if (within) "conditions" else "groups", label("A"), levels("A"), if (within) ", everyone in every condition" else "",
      pair[1], pair[2], p_adjust_words(spec$target_test$p_adjust %||% "holm")
    )
    return(sprintf("%s, simulated with %s", test, score_shape_words(spec$population$score_shape)))
  }
  test <- switch(
    spec$template,
    one_sample_t = sprintf("one-sample Wilcoxon signed-rank test of %s", label("Y")),
    paired_t = if (yuen_test(spec)) {
      sprintf(
        "Yuen's paired test of %s trimmed means of %s between the conditions of %s (%s), the two measurements correlated %s",
        trim_words(spec), label("Y"), label("X"), levels("X"), format_number(spec$population$r)
      )
    } else {
      sprintf("Wilcoxon signed-rank test of %s between the conditions of %s (%s)", label("Y"), label("X"), levels("X"))
    },
    independent_t = if (yuen_test(spec)) {
      sprintf(
        "Yuen's test of %s trimmed means of %s between the groups of %s (%s), group 2's SD %s times group 1's",
        trim_words(spec), label("Y"), label("X"), levels("X"), format_number(spec$population$sd_ratio %||% 1)
      )
    } else if (brunner_munzel_test(spec)) {
      sprintf(
        "Brunner-Munzel test of %s between the groups of %s (%s), group 2's SD %s times group 1's",
        label("Y"), label("X"), levels("X"), format_number(spec$population$sd_ratio %||% 1)
      )
    } else {
      sprintf("Mann-Whitney (Wilcoxon rank-sum) test of %s between the groups of %s (%s)", label("Y"), label("X"), levels("X"))
    },
    oneway_between = sprintf(
      "%s test of %s across the %d groups of %s (%s)%s",
      if (jonckheere_test(spec)) "Jonckheere-Terpstra" else "Kruskal-Wallis",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A"),
      if (jonckheere_test(spec)) ", a trend in the order given" else ""
    ),
    oneway_within = sprintf(
      "Friedman's test of %s across the %d conditions of %s (%s), everyone in every condition",
      label("Y"), length(unlist(v$A$levels)), label("A"), levels("A")
    )
  )
  sprintf("%s, simulated with %s", test, score_shape_words(spec$population$score_shape))
}

# Pairwise rank comparisons in words.
rank_pair_test_words <- function(method) {
  switch(method,
    mann_whitney = "Mann-Whitney tests of each pair of groups",
    dunn = "Dunn's test of each pair of groups",
    wilcoxon_signed_rank = "Wilcoxon signed-rank tests of each pair of conditions",
    conover = "Conover's test of each pair of conditions")
}

p_adjust_words <- function(p_adjust) {
  switch(p_adjust, holm = "Holm's method", bonferroni = "Bonferroni's method", none = "none (unadjusted)", p_adjust)
}

# The trimming of Yuen's test in words: "20%".
trim_words <- function(spec) sprintf("%g%%", 100 * yuen_trim(spec))

anova_effect_name <- function(spec) {
  v <- spec$variables
  switch(
    spec$target_test$effect,
    main_effect_A = sprintf("main effect of %s", comment_text(v$A$label)),
    main_effect_B = sprintf("main effect of %s", comment_text(v$B$label)),
    interaction = sprintf("%s x %s interaction", comment_text(v$A$label), comment_text(v$B$label)),
    main_effect_C = sprintf("main effect of %s", comment_text(v$C$label)),
    interaction_AB = sprintf("%s x %s interaction", comment_text(v$A$label), comment_text(v$B$label)),
    interaction_AC = sprintf("%s x %s interaction", comment_text(v$A$label), comment_text(v$C$label)),
    interaction_BC = sprintf("%s x %s interaction", comment_text(v$B$label), comment_text(v$C$label)),
    interaction_ABC = sprintf(
      "%s x %s x %s interaction", comment_text(v$A$label), comment_text(v$B$label), comment_text(v$C$label)
    )
  )
}

goal_description <- function(spec) {
  goal <- spec$goal
  if (bayes_factor_test(spec)) {
    return(switch(
      goal$type,
      power = sprintf("the probability of evidence at the threshold (BF10 at least %s) at a total sample size of %s", bayes_threshold(spec), goal$n),
      sample_size = sprintf("the smallest total sample size with a probability of at least %s of evidence at the threshold (BF10 at least %s)", goal$power, bayes_threshold(spec))
    ))
  }
  if (precision_goal(spec)) {
    level <- sprintf("%s%%", format(100 * (1 - spec$target_test$alpha)))
    return(if (!is.null(goal$width)) {
      sprintf("the smallest total sample size whose %s confidence interval is %s no wider than %s", level,
        if (is.null(goal$assurance)) "expected to be" else sprintf("with a %s chance", format(goal$assurance)), format(goal$width))
    } else {
      sprintf("the width of the %s confidence interval expected with a total sample size of %s", level, goal$n)
    })
  }
  if (prediction_goal(spec) && prediction_validation(spec)) {
    return("the smallest total sample size meeting every criterion of Riley and colleagues' method for validating a model (target interval widths for the O/E ratio, the calibration slope and the C-statistic)")
  }
  if (prediction_goal(spec)) {
    return(sprintf("the smallest total sample size meeting every criterion of Riley and colleagues' method (expected shrinkage of at least %s)",
      format(goal$shrinkage %||% prediction_defaults$shrinkage)))
  }
  if (spec$design == "generic_test") {
    return(switch(
      goal$type,
      power = sprintf("power for a noncentrality of %s, alpha = %s", spec$population$ncp, spec$target_test$alpha),
      sensitivity = sprintf("the noncentrality needed for power %s, alpha = %s", goal$power, spec$target_test$alpha)
    ))
  }
  switch(
    goal$type,
    power = sprintf("power at a total sample size of %s, alpha = %s", goal$n, spec$target_test$alpha),
    sample_size = sprintf(
      if (continuity_corrected(spec)) "a checked total sample size for target power %s, alpha = %s (not necessarily the minimum)"
      else "the smallest total sample size with power of at least %s, alpha = %s", goal$power, spec$target_test$alpha
    ),
    sensitivity = sprintf(
      "the smallest effect (of the specified pattern) with power %s at a total sample size of %s, alpha = %s",
      goal$power, goal$n, spec$target_test$alpha
    )
  )
}

method_description <- function(result) {
  p <- result$provenance
  if (p$method == "exact") {
    return("exact (no simulation)")
  }
  if (p$method == "analytic") {
    return("fixed-model formula (no simulation)")
  }
  sprintf("simulation, %s replications per sample size, seed %s", p$nrep, p$seed)
}

# Inputs every script has: alpha, the goal and, for simulation, the
# replications and seed.
goal_inputs <- function(spec, result) {
  goal <- spec$goal
  p <- result$provenance
  c(
    if (spec$template %in% c("lpa", "efa")) {
      "alpha <- 0.5 # not a significance level: the experiment returns 0 on success and 1 otherwise, so Spower's \"power\" counts the 0s"
    } else {
      sprintf("alpha <- %s # significance level", r_code(spec$target_test$alpha))
    },
    if (goal$type != "sample_size") {
      sprintf("n_total <- %s # total sample size (%s)", r_code(goal$n),
        if (identical(goal$unit, "observations")) sprintf("every observation: %s people measured on %s occasions each", format_number(goal$n / spec$population$cluster_size), format_number(spec$population$cluster_size)) else "every participant analysed")
    },
    if (goal$type != "power") {
      sprintf("target_power <- %s", r_code(goal$power))
    },
    if (p$method == "simulation") {
      c(
        sprintf("replications <- %s # simulated data sets per sample size", r_code(p$nrep)),
        sprintf("seed <- %s # powerkit's seed for this run", r_code(p$seed))
      )
    } else if (p$backend %in% c("pwr", "stats", "pwrss", "TOSTER", "powertools", "semPower", "Hmisc", "powerSurvEpi", "ICC.Sample.Size", "statpsych", "kappaSize", "SimplyAgree") || p$method == "analytic") {
      sprintf(
        "# powerkit recorded seed %s for this run; %s's formulas draw no random numbers, so it isn't used.",
        p$seed, p$backend
      )
    } else {
      sprintf("seed <- %s # powerkit's seed for this run (see below)", r_code(p$seed))
    }
  )
}

# simulate_power(n_total, seed): rejections and analysable replications at
# n_total, from run_batch() over powerkit's batches (simulate_in_chunks()).
batch_section <- function(result, function_name) {
  p <- result$provenance
  batched <- !is.na(p$batch_size)
  c(
    "# powerkit splits the replications at each sample size into batches, as",
    "# equal in size as possible. Each batch is one call with its own seed",
    "# (seed, seed + 1, ...), and only its counts are kept. This is powerkit's",
    "# split, so the script simulates exactly the same data sets.",
    if (batched) {
      c(
        sprintf("# Batches hold at most %s replications: %s keeps every", p$batch_size, function_name),
        "# replication's data and fit until it returns, so batches bound memory use.",
        sprintf("batch_size <- %s", r_code(p$batch_size)),
        "batch_sizes <- function(replications) {",
        "  batches <- max(1, min(ceiling(replications / batch_size), replications))"
      )
    } else {
      c(
        sprintf(
          "# powerkit ran on %s %s, with one batch per core.", p$cores, if (p$cores == 1) "core" else "cores"
        ),
        "batch_sizes <- function(replications) {",
        sprintf("  batches <- max(1, min(%s, replications))", r_code(p$cores))
      )
    },
    "  replications %/% batches +",
    "    c(rep(1, replications %% batches), rep(0, batches - replications %% batches))",
    "}",
    "",
    "simulate_power <- function(n_total, seed) {",
    "  sizes <- batch_sizes(replications)",
    "  counts <- vapply(seq_along(sizes), function(i) {",
    "    batch_seed <- (seed + i - 2) %% 2147483646 + 1 # seed + i - 1, kept within R's range of seeds",
    "    run_batch(n_total, sizes[i], batch_seed)",
    "  }, numeric(2))",
    "  c(rejections = sum(counts[1, ]), valid = sum(counts[2, ]))",
    "}",
    ""
  )
}

# The goal, for a simulated result.
simulation_goal_section <- function(spec, result, n_step) {
  sims <- result$provenance$simulations
  if (spec$goal$type == "power") {
    return(c(
      "# Power at n_total ----",
      "counts <- simulate_power(n_total, seed)",
      "power <- counts[[\"rejections\"]] / counts[[\"valid\"]]",
      "mcse <- sqrt(power * (1 - power) / counts[[\"valid\"]]) # Monte Carlo standard error",
      "cat(sprintf(\"Power with n = %s: %.4f (Monte Carlo SE %.4f)\\n\", n_total, power, mcse))",
      "",
      "reproduced <- list(power = power)",
      sprintf("powerkit_result <- list(power = %s)", r_code(result$curve$power)),
      ""
    ))
  }
  if (spec$goal$type == "sensitivity") {
    if (simulated_search_available(spec)) return(simulated_search_section(spec, result))
    return(simulated_sensitivity_section(result))
  }
  est <- result$n_required
  c(
    "# Required n ----",
    "# powerkit simulated power at these total sample sizes, each with its own",
    "# seed (it chose them with a quicker first pass, not repeated here).",
    "# `fitted` marks the sizes its power curve was fitted to: those within 20%",
    "# of its first estimate of the required n.",
    "simulated <- data.frame(",
    sprintf("  n = %s,", r_code(sims$n)),
    sprintf("  seed = %s,", r_code(sims$seed)),
    sprintf("  fitted = %s", r_code(sims$fitted)),
    ")",
    "counts <- t(vapply(seq_len(nrow(simulated)), function(i) {",
    "  simulate_power(simulated$n[i], simulated$seed[i])",
    "}, numeric(2)))",
    "simulated$rejections <- counts[, 1]",
    "simulated$valid <- counts[, 2]",
    "simulated$power <- simulated$rejections / simulated$valid",
    "print(simulated)",
    "",
    "# powerkit smooths the simulated power with a probit regression of the",
    "# rejections on sqrt(n): for roughly normal test statistics, power is close",
    "# to pnorm(a + b * sqrt(n)). The required n is the smallest valid n whose",
    "# fitted power reaches the target; its 95% interval runs from the smallest n",
    "# whose upper confidence limit reaches the target to the smallest n whose",
    "# lower limit does.",
    "fitted_points <- simulated[simulated$fitted, ]",
    "fit <- suppressWarnings(glm(",
    "  cbind(rejections, valid - rejections) ~ sqrt(n),",
    "  family = binomial(link = \"probit\"),",
    "  data = fitted_points",
    "))",
    sprintf("n_step <- %s # valid total sample sizes are multiples of this", r_code(n_step)),
    "candidates <- data.frame(n = seq(min(fitted_points$n), max(fitted_points$n), by = n_step))",
    "link <- predict(fit, candidates, se.fit = TRUE)",
    "z <- qnorm(0.975)",
    "first_reaching <- function(p) candidates$n[which(p >= target_power)[1]]",
    "n_required <- first_reaching(pnorm(link$fit))",
    "n_lower <- first_reaching(pnorm(link$fit + z * link$se.fit))",
    "n_upper <- first_reaching(pnorm(link$fit - z * link$se.fit))",
    "cat(sprintf(\"Required n: %s (95%% interval %s to %s)\\n\", n_required, n_lower, n_upper))",
    "",
    "reproduced <- list(n = n_required, lower = n_lower, upper = n_upper, power = simulated$power)",
    "powerkit_result <- list(",
    sprintf("  n = %s, lower = %s, upper = %s,", r_code(est$n), r_code(est$lower), r_code(est$upper)),
    sprintf("  power = %s", r_code(result$curve$power)),
    ")",
    ""
  )
}

# The smallest detectable effect of the other simulated tests
# (simulated_effect_sensitivity()): the simulations at each value of the
# effect, and the same probit curve.
simulated_search_section <- function(spec, result) {
  sims <- result$provenance$simulations
  s <- result$sensitivity
  plan <- simulated_search_plan(spec, spec$goal$n, spec$goal$power)
  c(
    "# Smallest detectable effect ----",
    "# powerkit simulated power at these values of the effect (x, its size),",
    "# each with its own seed, keeping the rest of what you entered (it chose",
    "# them from a formula's answer, not repeated here). `fitted` marks the",
    "# values its power curve was fitted to: those within 20% of its first",
    "# estimate.",
    "set_effect <- function(x) {",
    plan$script_set,
    "}",
    "simulated <- data.frame(",
    sprintf("  scale = %s,", r_code(sims$scale)),
    sprintf("  seed = %s,", r_code(sims$seed)),
    sprintf("  fitted = %s", r_code(sims$fitted)),
    ")",
    "counts <- t(vapply(seq_len(nrow(simulated)), function(i) {",
    "  set_effect(simulated$scale[i])",
    "  simulate_power(n_total, simulated$seed[i])",
    "}, numeric(2)))",
    "simulated$rejections <- counts[, 1]",
    "simulated$valid <- counts[, 2]",
    "simulated$power <- simulated$rejections / simulated$valid",
    "print(simulated)",
    "",
    "# powerkit smooths the simulated power with a probit regression of the",
    "# rejections on x. The smallest detectable effect is where the fitted",
    "# power reaches the target; its 95% interval runs between the values",
    "# where the curve's upper and lower confidence limits reach it.",
    "fitted_points <- simulated[simulated$fitted, ]",
    "fit <- suppressWarnings(glm(",
    "  cbind(rejections, valid - rejections) ~ scale,",
    "  family = binomial(link = \"probit\"),",
    "  data = fitted_points",
    "))",
    "candidates <- data.frame(scale = seq(min(fitted_points$scale), max(fitted_points$scale), length.out = 2001))",
    "link <- predict(fit, candidates, se.fit = TRUE)",
    "z <- qnorm(0.975)",
    "first_reaching <- function(p) {",
    "  hit <- which(p >= target_power)",
    "  if (length(hit) == 0 || hit[1] == 1) NA else candidates$scale[hit[1]]",
    "}",
    "x <- first_reaching(pnorm(link$fit))",
    "x_lower <- first_reaching(pnorm(link$fit + z * link$se.fit))",
    "x_upper <- first_reaching(pnorm(link$fit - z * link$se.fit))",
    sprintf("effect <- %s", plan$effect_script),
    "cat(sprintf(\"Smallest detectable effect: %.4g (the size of x: %.4g, 95%% interval %.4g to %.4g)\\n\", effect, x, x_lower, x_upper))",
    "",
    "reproduced <- list(scale = x, lower = x_lower, upper = x_upper, effect = effect)",
    "powerkit_result <- list(",
    sprintf("  scale = %s, lower = %s, upper = %s,", r_code(s$scale), r_code(s$scale_lower), r_code(s$scale_upper)),
    sprintf("  effect = %s", r_code(s$effect)),
    ")",
    ""
  )
}

# The smallest detectable effect of Welch's F (welch_f_sensitivity()):
# the simulations at each scale of the pattern of means, and the probit
# curve of the rejections on the scale.
simulated_sensitivity_section <- function(result) {
  sims <- result$provenance$simulations
  s <- result$sensitivity
  c(
    "# Smallest detectable effect ----",
    "# powerkit keeps the shape of the pattern of means and scales its size",
    "# (each mean's deviation from the grand mean). It simulated power at these",
    "# scales, each with its own seed (it chose them from the F test's exact",
    "# answer, not repeated here). `fitted` marks the scales its power curve was",
    "# fitted to: those within 20% of its first estimate.",
    "base_means <- means",
    "grand_mean <- mean(base_means)",
    "simulated <- data.frame(",
    sprintf("  scale = %s,", r_code(sims$scale)),
    sprintf("  seed = %s,", r_code(sims$seed)),
    sprintf("  fitted = %s", r_code(sims$fitted)),
    ")",
    "counts <- t(vapply(seq_len(nrow(simulated)), function(i) {",
    "  means <<- grand_mean + simulated$scale[i] * (base_means - grand_mean)",
    "  simulate_power(n_total, simulated$seed[i])",
    "}, numeric(2)))",
    "means <- base_means",
    "simulated$rejections <- counts[, 1]",
    "simulated$valid <- counts[, 2]",
    "simulated$power <- simulated$rejections / simulated$valid",
    "print(simulated)",
    "",
    "# powerkit smooths the simulated power with a probit regression of the",
    "# rejections on the scale. The smallest detectable scale is where the",
    "# fitted power reaches the target; its 95% interval runs between the scales",
    "# where the curve's upper and lower confidence limits reach it.",
    "fitted_points <- simulated[simulated$fitted, ]",
    "fit <- suppressWarnings(glm(",
    "  cbind(rejections, valid - rejections) ~ scale,",
    "  family = binomial(link = \"probit\"),",
    "  data = fitted_points",
    "))",
    "candidates <- data.frame(scale = seq(min(fitted_points$scale), max(fitted_points$scale), length.out = 2001))",
    "link <- predict(fit, candidates, se.fit = TRUE)",
    "z <- qnorm(0.975)",
    "first_reaching <- function(p) {",
    "  hit <- which(p >= target_power)",
    "  if (length(hit) == 0 || hit[1] == 1) NA else candidates$scale[hit[1]]",
    "}",
    "scale <- first_reaching(pnorm(link$fit))",
    "scale_lower <- first_reaching(pnorm(link$fit + z * link$se.fit))",
    "scale_upper <- first_reaching(pnorm(link$fit - z * link$se.fit))",
    "spread <- max(base_means) - min(base_means)",
    "cat(sprintf(\"Smallest detectable largest difference between two means: %.4g (95%% interval %.4g to %.4g)\\n\",",
    "  scale * spread, scale_lower * spread, scale_upper * spread))",
    "cat(\"Scaled means:\", format(signif(grand_mean + scale * (base_means - grand_mean), 4)), \"\\n\")",
    "",
    "reproduced <- list(scale = scale, lower = scale_lower, upper = scale_upper, effect = scale * spread)",
    "powerkit_result <- list(",
    sprintf("  scale = %s, lower = %s, upper = %s,", r_code(s$scale), r_code(s$scale_lower), r_code(s$scale_upper)),
    sprintf("  effect = %s", r_code(s$effect)),
    ")",
    ""
  )
}

# Participants to recruit (run_spec()'s `recruitment`), placed before the
# comparison with powerkit's result and compared with it too. Nothing is
# added when the spec gives no attrition.
add_recruitment_section <- function(lines, spec, result) {
  r <- result$recruitment
  if (!is.list(r)) {
    return(lines)
  }
  at <- match("# Compare with powerkit's result ----", lines)
  analysed <- if (identical(spec$goal$type, "sample_size")) "n_required" else "n_total"
  split <- if (saved_with_ungrouped_recruitment(spec, r)) {
    c("# The saved result applied attrition to the total.",
      "# Recalculate in Powerkit to apply attrition within each group.",
      "groups_analysed <- n_analysed")
  } else analysed_groups_code(spec)
  section <- c(
    "# Participants to recruit ----",
    "# n is the number analysed. To allow for attrition, each group's analysed",
    "# size is divided by (1 - attrition) and rounded up. This is a common but",
    "# crude heuristic: it ignores how missing data will be handled (Rubin, M.,",
    "# 2025, International Journal of Psychology, doi:10.1002/ijop.70017).",
    sprintf("attrition <- %s # proportion of those recruited who won't be analysed", r_code(r$attrition)),
    sprintf("n_analysed <- %s", analysed),
    split,
    "groups_recruit <- ceiling(groups_analysed / (1 - attrition) - 1e-9)",
    "n_recruit <- sum(groups_recruit)",
    "cat(sprintf(\"Analysed: %s. To recruit: %s (%s), allowing for %s%% attrition.\\n\",",
    "  n_analysed, n_recruit, paste(groups_recruit, collapse = \" + \"), 100 * attrition))",
    "",
    "reproduced$n_recruit <- n_recruit",
    sprintf("powerkit_result$n_recruit <- %s", r_code(r$n_recruit)),
    ""
  )
  c(lines[seq_len(at - 1)], section, lines[at:length(lines)])
}

comparison_section <- function() {
  c(
    "# Compare with powerkit's result ----",
    "if (isTRUE(all.equal(reproduced, powerkit_result, tolerance = 1e-10))) {",
    "  cat(\"Reproduced powerkit's result.\\n\")",
    "} else {",
    "  cat(\"These numbers differ from powerkit's result. Check that the package\\n\")",
    "  cat(\"versions match those listed at the top of this script.\\n\")",
    "  str(list(reproduced = reproduced, powerkit = powerkit_result))",
    "}",
    "",
    "sessionInfo()"
  )
}

# The variance tests by formula (backend-variance.R) ------------------------------

# The chi-square or F distribution, in base R: no package to load.
variance_script <- function(spec, result) {
  inputs <- variance_inputs(spec)
  one <- identical(spec$template, "one_variance")
  ratio <- allocation_ratio(spec)
  tails <- switch(
    inputs$alternative,
    two_sided = c(
      "  # Two-sided: alpha / 2 in each tail.",
      sprintf("  lower <- %s(alpha / 2, %s)", if (one) "qchisq" else "qf", if (one) "df" else "df[1], df[2]"),
      sprintf("  upper <- %s(1 - alpha / 2, %s)", if (one) "qchisq" else "qf", if (one) "df" else "df[1], df[2]"),
      sprintf("  %s(lower / ratio, %s) + %s(upper / ratio, %s, lower.tail = FALSE)",
        if (one) "pchisq" else "pf", if (one) "df" else "df[1], df[2]", if (one) "pchisq" else "pf", if (one) "df" else "df[1], df[2]")
    ),
    greater = c(
      "  # One-sided: the first variance is the larger.",
      sprintf("  upper <- %s(1 - alpha, %s)", if (one) "qchisq" else "qf", if (one) "df" else "df[1], df[2]"),
      sprintf("  %s(upper / ratio, %s, lower.tail = FALSE)", if (one) "pchisq" else "pf", if (one) "df" else "df[1], df[2]")
    ),
    less = c(
      "  # One-sided: the first variance is the smaller.",
      sprintf("  lower <- %s(alpha, %s)", if (one) "qchisq" else "qf", if (one) "df" else "df[1], df[2]"),
      sprintf("  %s(lower / ratio, %s)", if (one) "pchisq" else "pf", if (one) "df" else "df[1], df[2]")
    )
  )
  c(
    script_header(spec, result, "base R's stats package", inputs$description),
    "# Inputs ----",
    spower_script_inputs(spec),
    if (!one) {
      sprintf("allocation_ratio <- %s # size of group 2 relative to group 1", r_code(ratio))
    },
    goal_inputs(spec, result),
    "",
    if (one) {
      c(
        "# Under H0, (n - 1) s^2 / variance_null follows the chi-square distribution",
        "# with n - 1 df; under H1, the same distribution times the variance ratio",
        "# (G*Power 3.1 manual, section 26.5)."
      )
    } else {
      c(
        "# Under H0, s1^2 / s2^2 follows the F distribution with n1 - 1 and n2 - 1",
        "# df; under H1, the same distribution times the variance ratio (G*Power",
        "# 3.1 manual, section 15.5)."
      )
    },
    if (one) "ratio <- variance / variance_null" else "ratio <- variances[1] / variances[2]",
    "power_at <- function(n_total) {",
    if (one) {
      "  df <- n_total - 1"
    } else {
      c(
        "  n_group1 <- floor(n_total / (1 + allocation_ratio) + 0.5)",
        "  df <- c(n_group1 - 1, n_total - n_group1 - 1)"
      )
    },
    tails,
    "}",
    "",
    pwr_goal_section(spec, result),
    comparison_section()
  )
}

# The repeated-measures correlation (backend-rmcorr.R): pwrss's exact
# distribution of r at the effective sample size N(k - 1) + 1.
rmcorr_script <- function(spec, result) {
  inputs <- rmcorr_inputs(spec)
  goal <- spec$goal
  v <- spec$variables
  alternative <- if (inputs$alternative == "two_sided") "two.sided" else "one.sided"
  goal_lines <- switch(
    goal$type,
    sensitivity = c(
      "# Smallest detectable correlation ----",
      "# pwrss has no solver for r, so it is searched with power_at(), as powerkit does.",
      sprintf("direction <- %s # the sign of the correlation the test looks for", r_code(sign(result$sensitivity$effect))),
      "r_found <- uniroot(function(r) power_at(n_total, direction * r) - target_power,",
      "  lower = 1e-9, upper = 1 - 1e-9, tol = 1e-10)$root * direction",
      "power <- power_at(n_total, r_found)",
      "cat(sprintf(\"Smallest detectable r_rm with n = %s: %.4f\\n\", n_total, r_found))",
      "",
      "reproduced <- list(effect = r_found, power = power)",
      sprintf("powerkit_result <- list(effect = %s, power = %s)", r_code(result$sensitivity$effect), r_code(result$sensitivity$power)),
      ""
    ),
    pwr_goal_section(spec, result)
  )
  c(
    script_header(spec, result, "pwrss", inputs$description),
    "library(pwrss)",
    "",
    "# Inputs ----",
    sprintf("r_rm <- %s # repeated-measures correlation of %s and %s within people", r_code(inputs$r), comment_text(v$X$label), comment_text(v$Y$label)),
    sprintf("measurements <- %s # times each person is measured on both scores (k)", r_code(inputs$k)),
    goal_inputs(spec, result),
    "",
    "# The repeated-measures correlation (Bakdash and Marusich, 2017; the rmcorr",
    "# package) is tested with N(k - 1) - 1 degrees of freedom for N people, so",
    "# its power is a Pearson correlation's at the effective sample size",
    "# N(k - 1) + 1, here from the exact distribution of r.",
    "power_at <- function(n_people, r = r_rm) {",
    "  power.exact.onecor(",
    "    rho = if (r == 0) .Machine$double.eps else r, null.rho = 0,",
    "    n = n_people * (measurements - 1) + 1, alpha = alpha,",
    sprintf("    alternative = %s, verbose = 0", r_code(alternative)),
    "  )$power",
    "}",
    "",
    goal_lines,
    comparison_section()
  )
}

# Hotelling's T-squared (one group against fixed values, or two groups) by
# its noncentral F distribution, in base R (backend-hotelling.R).
hotelling_script <- function(spec, result) {
  inputs <- hotelling_inputs(spec)
  two <- inputs$groups == 2
  c(
    script_header(spec, result, "base R's stats package", inputs$description),
    "# Inputs ----",
    spower_script_inputs(spec),
    goal_inputs(spec, result),
    "",
    if (two) {
      c(
        "# With two equal groups, T^2 (N - p - 1) / ((N - 2) p) follows the noncentral",
        "# F distribution with p and N - p - 1 df and noncentrality N1 N2 / N = N / 4",
        "# times the squared Mahalanobis distance between the groups' means (the",
        "# standard distribution of the two-sample Hotelling's T-squared)."
      )
    } else {
      c(
        "# (T^2 / (n - 1)) (n - p) / p follows the noncentral F distribution with p",
        "# and n - p df and noncentrality n times the squared Mahalanobis distance",
        "# of the means from the fixed values (the standard distribution of the",
        "# one-sample Hotelling's T-squared)."
      )
    },
    "p <- length(sds)",
    "sigma <- matrix(r, p, p)",
    "diag(sigma) <- 1",
    "sigma <- sigma * outer(sds, sds) # covariance matrix of the outcomes",
    if (two) "difference <- means[2, ] - means[1, ]" else "difference <- means - mu0",
    "distance2 <- as.numeric(t(difference) %*% solve(sigma, difference))",
    "power_at <- function(n_total) {",
    if (two) {
      c(
        "  df2 <- n_total - p - 1",
        "  ncp <- n_total / 4 * distance2"
      )
    } else {
      c(
        "  df2 <- n_total - p",
        "  ncp <- n_total * distance2"
      )
    },
    "  critical <- qf(1 - alpha, p, df2)",
    "  pf(critical, p, df2, ncp = ncp, lower.tail = FALSE)",
    "}",
    "",
    pwr_goal_section(spec, result),
    comparison_section()
  )
}

# Welch's F by Levy's noncentral F approximation, as Jan and Shieh (2014)
# program it (Appendices C and D), in base R (backend-welch-anova.R).
welch_levy_script <- function(spec, result) {
  inputs <- welch_levy_inputs(spec)
  sensitivity <- identical(spec$goal$type, "sensitivity")
  c(
    script_header(spec, result, "base R's stats package", inputs$description),
    "# Inputs ----",
    spower_script_inputs(spec),
    goal_inputs(spec, result),
    "",
    "# Levy's approximation, as Jan and Shieh (2014, equation 4) give and recommend: Welch's W is",
    "# close to the noncentral F distribution with g - 1 and (g^2 - 1) / (3 tau)",
    "# df and noncentrality sum(omega (mean - weighted mean)^2), where",
    "# omega = group size / variance. The groups are the same size.",
    "g <- length(means)",
    "power_at <- function(n_total, mu = means) {",
    "  sizes <- rep(n_total / g, g)",
    "  omega <- sizes / sds^2",
    "  weighted_mean <- sum(omega * mu) / sum(omega)",
    "  ncp <- sum(omega * (mu - weighted_mean)^2)",
    "  tau <- sum((1 - omega / sum(omega))^2 / (sizes - 1))",
    "  df2 <- (g^2 - 1) / (3 * tau)",
    "  critical <- qf(1 - alpha, g - 1, df2)",
    "  pf(critical, g - 1, df2, ncp = ncp, lower.tail = FALSE)",
    "}",
    "",
    if (sensitivity) c(
      "# Smallest detectable effect ----",
      "# The pattern of means keeps its shape and its spread about the grand mean",
      "# is scaled; power rises with the scale, so uniroot() finds it.",
      "mu_at <- function(scale) mean(means) + scale * (means - mean(means))",
      "upper <- 1",
      "while (power_at(n_total, mu_at(upper)) < target_power) upper <- upper * 2",
      "scale <- uniroot(function(k) power_at(n_total, mu_at(k)) - target_power, c(0, upper), tol = 1e-10)$root",
      "found <- mu_at(scale)",
      "cat(sprintf(\"Smallest detectable largest difference between two means with n = %s: %.4f\\n\", n_total, max(found) - min(found)))",
      "",
      "reproduced <- list(effect = max(found) - min(found))",
      sprintf("powerkit_result <- list(effect = %s)", r_code(result$sensitivity$effect)),
      ""
    ) else pwr_goal_section(spec, result),
    comparison_section()
  )
}

# A MANOVA given by Pillai's V, by Faul et al.'s (2007) O'Brien and Shieh
# approximation, in base R (backend-hotelling.R, pillai_backend()).
pillai_script <- function(spec, result) {
  inputs <- pillai_inputs(spec)
  sensitivity <- identical(spec$goal$type, "sensitivity")
  c(
    script_header(spec, result, "base R's stats package", inputs$description),
    "# Inputs ----",
    if (!sensitivity) sprintf("v <- %s # Pillai's V of the effect tested (the population value)", r_code(inputs$v)),
    sprintf("outcomes <- %d # number of outcomes", inputs$outcomes),
    sprintf("groups <- %d # number of groups (every combination of the factors)", inputs$groups),
    sprintf("effect_df <- %d # the effect's degrees of freedom", inputs$effect_df),
    goal_inputs(spec, result),
    "",
    "# Faul, Erdfelder, Lang & Buchner (2007), Table 5, Pillai's V with the",
    "# O'Brien and Shieh algorithm: f^2 = V / (s - V), F with df1 = outcomes x",
    "# effect_df and df2 = s (N - groups - outcomes + s), noncentrality N s f^2.",
    "s <- min(outcomes, effect_df)",
    "power_at <- function(n_total, v_effect = v) {",
    "  f2 <- v_effect / (s - v_effect)",
    "  df1 <- outcomes * effect_df",
    "  df2 <- s * (n_total - groups - outcomes + s)",
    "  critical <- qf(1 - alpha, df1, df2)",
    "  pf(critical, df1, df2, ncp = n_total * s * f2, lower.tail = FALSE)",
    "}",
    "",
    if (sensitivity) c(
      "# Smallest detectable V ----",
      "# Power rises with V, so the V that gives the target power is found by",
      "# uniroot() between 0 and s.",
      "v_found <- uniroot(function(v) power_at(n_total, v) - target_power, c(1e-10, s * (1 - 1e-9)), tol = 1e-10)$root",
      "cat(sprintf(\"Smallest detectable Pillai's V with n = %s: %.4f\\n\", n_total, v_found))",
      "",
      "reproduced <- list(v = v_found)",
      sprintf("powerkit_result <- list(v = %s)", r_code(result$sensitivity$effect)),
      ""
    ) else pwr_goal_section(spec, result),
    comparison_section()
  )
}

# pwr -----------------------------------------------------------------------------

pwr_script <- function(spec, result) {
  inputs <- pwr_inputs(spec)
  if (correlation_exact(spec) && identical(spec$goal$type, "sensitivity")) {
    # The search looks in the direction of the test, so power_at() is
    # written for a correlation in that direction (pwr_sensitivity_r_exact()).
    found <- spec
    found$population$r <- result$sensitivity$effect
    inputs <- pwr_inputs(found)
  }
  c(
    script_header(spec, result, inputs$package, inputs$description),
    switch(
      inputs$package,
      stats = c("# power.prop.test() is in base R's stats package.", ""),
      c(sprintf("library(%s)", inputs$package), "")
    ),
    "# Inputs ----",
    spower_script_inputs(spec),
    goal_inputs(spec, result),
    "",
    sprintf("# Power at a total sample size, from %s's formula.", inputs$package),
    "power_at <- function(n_total) {",
    pwr_script_call_lines(spec, inputs),
    "}",
    "",
    pwr_goal_section(spec, result),
    comparison_section()
  )
}

# The body of power_at(): group sizes if needed, then the pwr call with a
# comment on each argument. powerkit passes the same values (pwr_inputs()).
pwr_script_call_lines <- function(spec, inputs) {
  alternative <- pwr_alternative(spec$target_test$alternative %||% "two_sided")
  alt <- sprintf("alternative = %s # %s", r_code(alternative), switch(
    alternative,
    two.sided = "two-sided test",
    greater = "one-sided: the effect is positive",
    less = "one-sided: the effect is negative"
  ))
  groups <- c(
    "  n_group1 <- floor(n_total / (1 + allocation_ratio) + 0.5)",
    "  n_group2 <- n_total - n_group1"
  )
  ratio <- allocation_ratio(spec)
  if (identical(inputs$fun, "power.exact.onecor")) {
    return(exact_correlation_script_lines(inputs))
  }
  if (inputs$fun %in% c("power.prop.test", "power.z.twoprops")) {
    return(prop_test_script_lines(spec, inputs))
  }
  call <- switch(
    spec$template,
    one_sample_t = list(head = "pwr.t.test(", args = c(
      "n = n_total", "d = d", "sig.level = alpha", "type = \"one.sample\"", alt
    )),
    independent_t = if (isTRUE(all.equal(ratio, 1))) {
      list(head = "pwr.t.test(", args = c(
        "n = n_total / 2 # pwr's n is the size of each group",
        "d = d # group 2 minus group 1; pwr's \"greater\" means d > 0",
        "sig.level = alpha",
        "type = \"two.sample\" # Student's t-test (equal variances)",
        alt
      ))
    } else {
      list(pre = groups, head = "pwr.t2n.test(", args = c(
        "n1 = n_group1", "n2 = n_group2",
        "d = d # group 2 minus group 1; pwr's \"greater\" means d > 0",
        "sig.level = alpha", alt
      ))
    },
    paired_t = list(head = "pwr.t.test(", args = c(
      "n = n_total # number of pairs", "d = dz # for a paired test, pwr's d is d_z",
      "sig.level = alpha", "type = \"paired\"", alt
    )),
    correlation = list(head = "pwr.r.test( # Fisher's z approximation", args = c(
      "n = n_total", "r = r", "sig.level = alpha", alt
    )),
    two_proportions = list(
      pre = groups,
      head = "pwr.2p2n.test( # Cohen's h (arcsine approximation), no continuity correction",
      args = c(
        "h = ES.h(proportions[2], proportions[1]) # positive when group 2's proportion is higher",
        "n1 = n_group1", "n2 = n_group2", "sig.level = alpha", alt
      )
    ),
    chi_square_independence = list(head = "pwr.chisq.test(", args = c(
      if (chisq_by_w(spec)) "w = w" else "w = ES.w2(probabilities) # Cohen's w for the table of proportions",
      "N = n_total",
      "df = df",
      "sig.level = alpha"
    ))
  )
  c(call$pre, paste0("  ", call$head), paste0("    ", ensure_commas(call$args)), "  )$power")
}

# The body of power_at() for Pearson's correlation by the exact
# distribution of r (pwrss's power.exact.onecor(), as G*Power). pwrss's
# one-sided test is in the direction of rho, so a one-sided test against
# the specified correlation is the two-sided power at 2 x alpha minus the
# one-sided power (pwr_power()).
exact_correlation_script_lines <- function(inputs) {
  args <- inputs$args(4)
  call <- function(alternative, sig) {
    c(
      "  power.exact.onecor( # the exact distribution of r",
      paste0("    ", ensure_commas(c(
        if (identical(args$rho, .Machine$double.eps)) {
          "rho = .Machine$double.eps # pwrss stops at a correlation of exactly 0, where the power is alpha"
        } else "rho = r",
        "null.rho = 0", "n = n_total",
        sprintf("alpha = %s", sig),
        sprintf("alternative = %s", r_code(alternative)),
        "verbose = 0"
      ))),
      "  )$power"
    )
  }
  if (!isTRUE(inputs$against_effect)) {
    note <- if (args$alternative == "one.sided") {
      "  # One-sided, in the direction of the specified correlation."
    }
    return(c(note, call(args$alternative, "alpha")))
  }
  c(
    "  # One-sided, against the specified correlation: power.exact.onecor()",
    "  # tests in the direction of rho, so the power is the two-sided power at",
    "  # 2 x alpha minus the one-sided power at alpha (the tail away from r).",
    sub("^  power", "  both_tails <- power", call("two.sided", "2 * alpha")),
    sub("^  power", "  toward_effect <- power", call("one.sided", "alpha")),
    "  both_tails - toward_effect"
  )
}

# The body of power_at() for two proportions by the z test with pooled
# variance under the null, as G*Power does: stats::power.prop.test() for
# equal groups (both tails counted, strict = TRUE), pwrss's
# power.z.twoprops() for unequal groups. A one-sided test against the
# specified direction is the two-sided power at 2 x alpha minus the
# one-sided power (pwr_power()).
prop_test_script_lines <- function(spec, inputs) {
  args <- inputs$args(2)
  pwrss <- identical(inputs$package, "pwrss")
  call <- function(alternative, sig) {
    if (pwrss) {
      return(c(
        "  n_group1 <- floor(n_total / (1 + allocation_ratio) + 0.5)",
        "  n_group2 <- n_total - n_group1",
        "  power.z.twoprops(",
        paste0("    ", ensure_commas(c(
          "prob1 = proportions[1]",
          if (args$prob2 != spec$population$p2) {
            "prob2 = proportions[2] + 2e-6 # pwrss refuses equal proportions (to 1e-6); the power there is alpha"
          } else "prob2 = proportions[2]",
          "n2 = n_group2",
          "n.ratio = n_group1 / n_group2 # pwrss's n.ratio is n1 / n2",
          "ceil.n = FALSE # pwrss otherwise rounds n2 * n.ratio up",
          sprintf("alpha = %s", sig),
          sprintf("alternative = %s", r_code(alternative)),
          "std.error = \"pooled\" # pooled variance under the null",
          "verbose = FALSE"
        ))),
        "  )$power"
      ))
    }
    c(
      "  power.prop.test(",
      paste0("    ", ensure_commas(c(
        "n = n_total / 2 # power.prop.test()'s n is the size of each group (equal groups)",
        "p1 = proportions[1]", "p2 = proportions[2]",
        sprintf("sig.level = %s", sig),
        sprintf("alternative = %s", r_code(alternative)),
        if (alternative == "two.sided") {
          "strict = TRUE # count rejections in both tails"
        } else {
          "strict = TRUE # no effect on a one-sided test"
        }
      ))),
      "  )$power"
    )
  }
  if (!isTRUE(inputs$against_effect)) {
    note <- if (args$alternative == "one.sided") {
      "  # One-sided, in the direction of the specified difference."
    }
    return(c(note, call(args$alternative, "alpha")))
  }
  c(
    sprintf("  # One-sided, against the specified difference: %s() uses", inputs$fun),
    "  # |p1 - p2|, so the power is the two-sided power at 2 x alpha minus the",
    "  # one-sided power at alpha (the tail away from the difference).",
    sub("^  power", "  both_tails <- power", call("two.sided", "2 * alpha")),
    sub("^  power", "  toward_effect <- power", call("one.sided", "alpha")),
    "  both_tails - toward_effect"
  )
}

pwr_goal_section <- function(spec, result) {
  switch(
    spec$goal$type,
    power = c(
      "# Power at n_total ----",
      "power <- power_at(n_total)",
      "cat(sprintf(\"Power with n = %s: %.4f\\n\", n_total, power))",
      "",
      "reproduced <- list(power = power)",
      sprintf("powerkit_result <- list(power = %s)", r_code(result$curve$power)),
      ""
    ),
    sample_size = c(
      "# Required n ----",
      "# Power at the required n that powerkit found and at three valid sizes",
      sprintf("# either side (valid sizes are multiples of %s). Power rises with n, so", valid_n_step(spec)),
      "# the required n is the first of these that reaches the target power: the",
      "# size before it doesn't.",
      sprintf("sizes <- %s", r_code(result$curve$n)),
      "power <- vapply(sizes, power_at, numeric(1))",
      "n_required <- sizes[which(power >= target_power)[1]]",
      "print(data.frame(n = sizes, power = power))",
      "cat(sprintf(\"Required n: %s\\n\", n_required))",
      "",
      "reproduced <- list(n = n_required, power = power)",
      sprintf(
        "powerkit_result <- list(n = %s, power = %s)",
        r_code(result$n_required$n), r_code(result$curve$power)
      ),
      ""
    ),
    sensitivity = if (formula_search_available(spec)) formula_search_section(spec, result) else pwr_sensitivity_section(spec, result)
  )
}

# The smallest detectable effect for a basic test, found the way powerkit
# finds it (pwr_sensitivity()): pwr solves for the effect when it is left
# NULL; for two proportions, p2 is searched with power_at().
pwr_sensitivity_section <- function(spec, result) {
  s <- result$sensitivity
  alternative <- pwr_alternative(spec$target_test$alternative %||% "two_sided")
  two_sided <- alternative == "two.sided"
  ratio <- allocation_ratio(spec)
  solve <- function(variable, call, field) {
    c(
      "# pwr finds the effect itself when it is left NULL (see the help for",
      "# the function below: exactly one parameter is passed as NULL).",
      sprintf("found <- %s$%s", call, field),
      if (two_sided) {
        c(
          "# For a two-sided test pwr returns a positive effect; keep the sign",
          "# of the effect you specified (positive if you gave none).",
          sprintf("%s <- if (%s < 0) -abs(found) else found", variable, variable)
        )
      } else {
        sprintf("%s <- found", variable)
      }
    )
  }
  alt <- sprintf("alternative = %s", r_code(alternative))
  find <- switch(
    spec$template,
    one_sample_t = solve("d", sprintf(
      "pwr.t.test(n = n_total, d = NULL, sig.level = alpha, power = target_power, type = \"one.sample\", %s)", alt
    ), "d"),
    independent_t = if (isTRUE(all.equal(ratio, 1))) {
      solve("d", sprintf(
        "pwr.t.test(n = n_total / 2, d = NULL, sig.level = alpha, power = target_power, type = \"two.sample\", %s)", alt
      ), "d")
    } else {
      c(
        "n_group1 <- floor(n_total / (1 + allocation_ratio) + 0.5)",
        solve("d", sprintf(
          "pwr.t2n.test(n1 = n_group1, n2 = n_total - n_group1, d = NULL, sig.level = alpha, power = target_power, %s)", alt
        ), "d")
      )
    },
    paired_t = solve("dz", sprintf(
      "pwr.t.test(n = n_total, d = NULL, sig.level = alpha, power = target_power, type = \"paired\", %s)", alt
    ), "d"),
    correlation = if (correlation_exact(spec)) {
      direction <- switch(spec$target_test$alternative %||% "two_sided",
        two_sided = if (isTRUE(spec$population$r < 0)) -1 else 1, greater = 1, less = -1)
      c(
        "# pwrss has no solver for the correlation, so it is searched with",
        "# power_at(): the smallest r, in the direction below, with the target power.",
        sprintf("direction <- %s # the sign of the correlation looked for", r_code(direction)),
        "power_for <- function(size) {",
        "  r <<- direction * size",
        "  power_at(n_total)",
        "}",
        "r <- direction * uniroot(function(size) power_for(size) - target_power, lower = 1e-12, upper = 1 - 1e-9, tol = 1e-10)$root"
      )
    } else {
      solve("r", sprintf(
        "pwr.r.test(n = n_total, r = NULL, sig.level = alpha, power = target_power, %s)", alt
      ), "r")
    },
    chi_square_independence = c(
      "w <- pwr.chisq.test(N = n_total, w = NULL, df = df, sig.level = alpha, power = target_power)$w",
      "# The power at that w, with the same pwr call as for power.",
      "power_at <- function(n_total) {",
      "  pwr.chisq.test(w = w, N = n_total, df = df, sig.level = alpha)$power",
      "}"
    ),
    two_proportions = c(
      "# Keep group 1's proportion and move group 2's away from it, in the",
      "# direction you specified (up if you gave none), until power reaches",
      "# the target.",
      "p1 <- proportions[1]",
      "limit <- if (proportions[2] >= p1) 1 - 1e-9 else 1e-9",
      "power_with_p2 <- function(p2) {",
      "  proportions[2] <<- p2",
      "  power_at(n_total)",
      "}",
      "p2 <- uniroot(function(p) power_with_p2(p) - target_power,",
      "  lower = min(p1, limit), upper = max(p1, limit), tol = 1e-10)$root",
      "proportions[2] <- p2"
    )
  )
  effect <- switch(
    spec$template,
    independent_t = "d", one_sample_t = "d", paired_t = "dz",
    correlation = "r", chi_square_independence = "w", two_proportions = "p2"
  )
  c(
    "# Smallest detectable effect ----",
    find,
    "power <- power_at(n_total)",
    sprintf(
      "cat(sprintf(\"Smallest detectable effect: %s = %%.4g (power %%.4f)\\n\", %s, power))",
      gsub("%", "%%", gsub("\"", "'", comment_text(s$effect_description)), fixed = TRUE), effect
    ),
    "",
    sprintf("reproduced <- list(effect = %s, power = power)", effect),
    sprintf("powerkit_result <- list(effect = %s, power = %s)", r_code(s$effect), r_code(s$power)),
    ""
  )
}

# Spower -------------------------------------------------------------------------

spower_script <- function(spec, result) {
  if (continuity_corrected(spec)) return(corrected_count_script(spec, result))
  inputs <- spower_inputs(spec)
  one_sided <- inputs$alternative != "two_sided"
  c(
    script_header(spec, result, "Spower", inputs$description),
    "library(Spower)",
    "",
    "# Inputs ----",
    spower_script_inputs(spec),
    goal_inputs(spec, result),
    "",
    # Spower reads its experiment unevaluated, so values computed from the
    # inputs are given to it by name.
    if (length(spower_derived_lines(spec)) > 0) c(spower_derived_lines(spec), ""),
    "# One batch of simulated data sets: rejections and analysable data sets.",
    "run_batch <- function(batch_n, batch_replications, batch_seed) {",
    spower_group_size_lines(spec),
    "  set.seed(batch_seed) # Spower draws its own seeds from R's random-number generator",
    "  result <- Spower(",
    paste0("    ", spower_experiment_lines(spec, inputs, one_sided)),
    "    sig.level = alpha,",
    "    replications = batch_replications,",
    "    parallel = FALSE,",
    "    verbose = FALSE",
    "  )",
    "  c(round(result$power * batch_replications), batch_replications)",
    "}",
    "",
    batch_section(result, "Spower()"),
    simulation_goal_section(spec, result, valid_n_step(spec)),
    comparison_section()
  )
}

# The user's values, in the spec's terms.
spower_script_inputs <- function(spec) {
  if (rank_test(spec)) {
    return(rank_script_inputs(spec))
  }
  pop <- spec$population
  v <- spec$variables
  lv <- function(role, i) comment_text(unlist(v[[role]]$levels)[i])
  ratio <- allocation_ratio(spec)
  ratio_line <- sprintf(
    "allocation_ratio <- %s # size of group 2 (%s) relative to group 1 (%s)",
    r_code(ratio), lv("X", 2), lv("X", 1)
  )
  if (welch_anova(spec)) {
    groups <- paste(comment_text(unlist(v$A$levels)), collapse = ", ")
    return(c(
      sprintf("means <- %s # mean of %s in each group (%s)", r_code(as.numeric(unlist(pop$means))), comment_text(v$Y$label), groups),
      sprintf("sds <- %s # SD in each group, in the same units", r_code(welch_sds(spec)))
    ))
  }
  switch(
    spec$template,
    one_sample_t = sprintf(
      "d <- %s # Cohen's d: (expected mean of %s minus the fixed value) / SD", r_code(pop$d), comment_text(v$Y$label)
    ),
    independent_t = c(
      sprintf("d <- %s # standardised mean difference (%s minus %s) / %s", r_code(pop$d), lv("X", 2), lv("X", 1),
        if (unequal_welch(spec)) "root mean square SD" else "pooled SD"),
      if (unequal_welch(spec)) c("# With unequal spreads, d uses sqrt((SD1^2 + SD2^2)/2), independent of allocation.",
        sprintf("sds <- %s # group SDs in RMS-SD units", r_code(welch_population_sds(spec)))),
      ratio_line
    ),
    paired_t = sprintf(
      "dz <- %s # d_z: mean of the differences (%s minus %s) / SD of the differences",
      r_code(pop$dz), lv("X", 2), lv("X", 1)
    ),
    correlation = c(
      sprintf("r <- %s # population correlation (Pearson's r of the scores)", r_code(pop$r)),
      if (shaped_rank_correlation(spec)) sprintf("score_shape <- %s # the shape of both scores: %s",
        r_code(pop$score_shape), score_shape_words(pop$score_shape))
    ),
    manova = c(
      sprintf("# Mean of each outcome (columns: %s) in each group (rows: %s).",
        paste(vapply(manova_outcomes(spec), function(y) comment_text(v[[y]]$label), character(1)), collapse = ", "),
        if (is.null(v$B)) {
          paste(comment_text(unlist(v$A$levels)), collapse = ", ")
        } else {
          paste(apply(expand.grid(b = comment_text(unlist(v$B$levels)), a = comment_text(unlist(v$A$levels)))[, 2:1], 1,
            paste, collapse = " with "), collapse = ", ")
        }),
      if (!is.null(v$B)) c(
        sprintf("b <- %d # levels of %s; the rows are %s's levels by %s's, %s's fastest",
          length(unlist(v$B$levels)), comment_text(v$B$label), comment_text(v$A$label), comment_text(v$B$label), comment_text(v$B$label)),
        sprintf("term <- %s # the effect tested", r_code(manova_term(spec)))
      ),
      sprintf("means <- matrix(%s, nrow = %d, byrow = TRUE)", r_code(as.numeric(t(manova_means(spec)))), length(pop$means)),
      sprintf("sds <- %s # SD of each outcome within the groups", r_code(as.numeric(unlist(pop$sds)))),
      sprintf("r <- %s # correlation between every pair of outcomes", r_code(pop$r)),
      if (permanova_test(spec)) sprintf("shape <- %s # the shape of the scores: %s", r_code(pop$score_shape %||% "normal"), score_shape_words(pop$score_shape))
    ),
    hotelling_one = c(
      sprintf("# Outcomes, in order: %s.",
        paste(vapply(manova_outcomes(spec), function(y) comment_text(v[[y]]$label), character(1)), collapse = ", ")),
      sprintf("means <- %s # expected mean of each outcome", r_code(as.numeric(unlist(pop$means)))),
      sprintf("mu0 <- %s # the fixed value each mean is compared with", r_code(as.numeric(unlist(pop$mu0)))),
      sprintf("sds <- %s # SD of each outcome", r_code(as.numeric(unlist(pop$sds)))),
      sprintf("r <- %s # correlation between every pair of outcomes", r_code(pop$r))
    ),
    paired_variances = c(
      variance_sds_comment(pop),
      sprintf("var1 <- %s # variance of %s in %s", r_code(pop$var1), comment_text(v$Y$label), lv("X", 1)),
      sprintf("var2 <- %s # variance of %s in %s", r_code(pop$var2), comment_text(v$Y$label), lv("X", 2)),
      sprintf("rho12 <- %s # correlation between the two measurements", r_code(pop$r))
    ),
    two_proportions = c(
      sprintf(
        "proportions <- %s # proportion with %s = %s in %s, then in %s",
        r_code(c(pop$p1, pop$p2)), comment_text(v$Y$label), lv("Y", 2), lv("X", 1), lv("X", 2)
      ),
      ratio_line
    ),
    one_variance = c(
      variance_sds_comment(pop),
      sprintf("variance <- %s # expected variance of %s", r_code(pop$var), comment_text(v$Y$label)),
      sprintf("variance_null <- %s # the fixed variance it is compared with", r_code(pop$var0))
    ),
    two_variances = c(
      variance_sds_comment(pop),
      sprintf(
        "variances <- %s # variance of %s in %s, then in %s",
        r_code(c(pop$var1, pop$var2)), comment_text(v$Y$label),
        comment_text(unlist(v$G$levels)[1]), comment_text(unlist(v$G$levels)[2])
      )
    ),
    factorial = c(
      sprintf(
        "# Proportion with %s = %s in each cell: rows are %s (%s), columns %s (%s).",
        comment_text(v$Y$label), lv("Y", 2),
        comment_text(v$A$label), paste(comment_text(unlist(v$A$levels)), collapse = ", "),
        comment_text(v$B$label), paste(comment_text(unlist(v$B$levels)), collapse = ", ")
      ),
      sprintf(
        "probabilities <- matrix(%s, nrow = %d, byrow = TRUE)",
        r_code(t(logistic_factorial_probabilities(spec))), nrow(logistic_factorial_probabilities(spec))
      )
    ),
    single_coefficient = c(
      sprintf("partial_r2 <- %s # partial R-squared of %s: the share of the variance the other predictors leave that it explains",
        r_code(pop$partial_r2), comment_text(v$X$label %||% "the predictor")),
      sprintf("predictors <- %s # predictors in the model, counting the tested one", r_code(pop$predictors_total)),
      sprintf("variance_ratio <- %s # error variance 1 SD above the predictor's mean over 1 SD below (1: the same spread)", r_code(pop$variance_ratio %||% 1)),
      sprintf("shape <- %s # the errors' shape: %s", r_code(pop$error_shape %||% "normal"), sub(" scores", " errors", score_shape_words(pop$error_shape))),
      sprintf("method <- %s # %s", r_code(spec$target_test$method), switch(spec$target_test$method,
        ols_hc3 = "least squares, tested with HC3 standard errors",
        ols_hc4 = "least squares, tested with HC4 standard errors",
        quantile_regression = "quantile regression"
      )),
      if (identical(spec$target_test$method, "quantile_regression")) {
        sprintf("quantile <- %s # the quantile of the outcome tested (0.5: the median)", r_code(pop$quantile %||% 0.5))
      }
    ),
    riclpm = c(
      sprintf("# X: %s; Y: %s (powRICLPM's A and B).", comment_text(v$X$label), comment_text(v$Y$label)),
      sprintf("waves <- %s # measurement occasions", r_code(as.integer(pop$waves))),
      sprintf("icc <- %s # share of each score's variance that is stable between people", r_code(as.numeric(pop$icc))),
      sprintf("ri_cor <- %s # correlation between the random intercepts", r_code(as.numeric(pop$ri_correlation %||% 0))),
      sprintf("ar_x <- %s # autoregressive effect of X (standardised, within people)", r_code(as.numeric(pop$autoregressive_x))),
      sprintf("ar_y <- %s # autoregressive effect of Y", r_code(as.numeric(pop$autoregressive_y))),
      sprintf("cl_xy <- %s # cross-lagged effect of X on Y", r_code(as.numeric(pop$cross_lagged_xy))),
      sprintf("cl_yx <- %s # cross-lagged effect of Y on X", r_code(as.numeric(pop$cross_lagged_yx))),
      sprintf("within_cor <- %s # correlation of X's and Y's within-person parts at each wave", r_code(as.numeric(pop$within_correlation %||% 0))),
      sprintf("reliability <- %s # each score's reliability (1: no measurement error)", r_code(as.numeric(pop$reliability %||% 1))),
      sprintf("constraints <- %s # \"none\": lagged effects free over time; \"lagged\": equal over time", r_code(pop$constraints %||% "none")),
      sprintf("effect <- %s # the lagged effect tested", r_code(spec$target_test$effect))
    ),
    its = c(
      sprintf("# The outcome: %s. batch_n below is the number of time points after the intervention.", comment_text(v$Y$label)),
      sprintf("n_pre <- %s # time points before the intervention", r_code(as.integer(pop$n_pre))),
      sprintf("baseline <- %s # mean at the first time point", r_code(as.numeric(pop$baseline %||% 0))),
      sprintf("pre_trend <- %s # trend per time point before the intervention", r_code(as.numeric(pop$pre_trend %||% 0))),
      sprintf("level <- %s # immediate change in level at the intervention", r_code(as.numeric(pop$level_change %||% 0))),
      sprintf("slope <- %s # change in trend per time point after it", r_code(as.numeric(pop$slope_change %||% 0))),
      sprintf("sigma <- %s # SD of the errors around the line", r_code(as.numeric(pop$sigma))),
      sprintf("rho <- %s # AR(1) autocorrelation of the errors", r_code(as.numeric(pop$rho %||% 0))),
      sprintf("test <- %s # \"level\", \"slope\" or \"both\"", r_code(spec$target_test$effect)),
      sprintf("method <- %s # \"gls_reml\" (powerkit's default) or \"gls_ml\" (PITS's own test)", r_code(spec$target_test$method))
    ),
    efa = c(
      sprintf("factors <- %s # the number of factors", r_code(as.integer(pop$factors))),
      sprintf("items <- %s # items loading on each factor (%s)", r_code(as.integer(pop$items_per_factor)), comment_text(v$Y$label)),
      if (is.null(pop$loading)) "loading <- NA # set by the search below" else
        sprintf("loading <- %s # each item's standardised loading on its factor", r_code(pop$loading)),
      sprintf("phi <- %s # correlation between factors", r_code(pop$factor_correlation %||% 0)),
      sprintf("congruence <- %s # Tucker's congruence each factor must reach", r_code(spec$target_test$congruence %||% 0.95))
    ),
    lpa = c(
      sprintf("profiles <- %s # the number of profiles in the population", r_code(as.integer(pop$profiles))),
      sprintf("indicators <- %s # the number of indicators (%s)", r_code(as.integer(pop$indicators)), comment_text(v$Y$label)),
      if (is.null(pop$separation)) "separation <- NA # set by the search below" else
        sprintf("separation <- %s # distance between neighbouring profiles on each indicator, in SD units", r_code(pop$separation)),
      sprintf("shares <- %s # each profile's share of the population", r_code(as.numeric(unlist(pop$shares %||% rep(1 / pop$profiles, pop$profiles)))))
    ),
    dprime = c(
      sprintf("# The %s of %s, in order: %s.", if (identical(v$G$type, "within_factor")) "conditions" else "groups",
        comment_text(v$G$label), paste(comment_text(unlist(v$G$levels)), collapse = ", ")),
      sprintf("d1 <- %s # average true d' in the first", r_code(as.numeric(pop$dprime[[1]]))),
      sprintf("d2 <- %s # average true d' in the second", r_code(as.numeric(pop$dprime[[2]]))),
      sprintf("trials_signal <- %s # signal trials per person in each condition", r_code(pop$trials_signal)),
      sprintf("trials_noise <- %s # noise trials per person in each condition", r_code(pop$trials_noise)),
      sprintf("sd_d <- %s # SD of people's true d'", r_code(pop$sd_dprime %||% 0)),
      sprintf("r_d <- %s # correlation of a person's true d' in the two conditions (same people only)", r_code(pop$r_dprime %||% 0.5)),
      sprintf("criterion <- %s # average response criterion c", r_code(pop$criterion %||% 0)),
      sprintf("sd_c <- %s # SD of people's criterion", r_code(pop$sd_criterion %||% 0)),
      sprintf("within <- %s # TRUE: the same people in both conditions", r_code(identical(v$G$type, "within_factor")))
    ),
    group_moderator = c(
      sprintf("# The groups of %s, in order: %s.", comment_text(v$A$label), paste(comment_text(unlist(v$A$levels)), collapse = ", ")),
      sprintf("r <- %s # correlation between %s and %s in each group", r_code(as.numeric(unlist(pop$r_xy))), comment_text(v$X$label), comment_text(v$Y$label)),
      sprintf("means <- %s # mean of %s in each group, in SD units", r_code(as.numeric(unlist(pop$means %||% rep(0, length(unlist(v$A$levels)))))), comment_text(v$Y$label)),
      sprintf("group_ratio <- %s # each group's share of the sample", r_code(trend_group_shares(spec)))
    ),
    interaction = c(
      sprintf("base_prob <- %s # proportion of %s with X and W at their means or in their first groups", r_code(pop$base_prob), lv("Y", 2)),
      sprintf("or_x <- %s # odds ratio for %s, with W at its mean or in its first group", r_code(pop$odds_ratio_x), comment_text(v$X$label)),
      sprintf("or_w <- %s # odds ratio for %s, with X at its mean or in its first group", r_code(pop$odds_ratio_w), comment_text(v$W$label)),
      sprintf("or_xw <- %s # the interaction: how many times X's odds ratio is multiplied per SD (or group) of W", r_code(pop$odds_ratio_xw)),
      sprintf("x_binary <- %s # %s", r_code(identical(v$X$type, "binary")), if (identical(v$X$type, "binary")) "X is a yes/no group, coded 0 and 1" else "X is a score, standardised"),
      sprintf("w_binary <- %s # %s", r_code(identical(v$W$type, "binary")), if (identical(v$W$type, "binary")) "W is a yes/no group, coded 0 and 1" else "W is a score, standardised"),
      sprintf("x_prob <- %s # proportion in X's second group (yes/no X only)", r_code(pop$x_prob %||% 0.5)),
      sprintf("w_prob <- %s # proportion in W's second group (yes/no W only)", r_code(pop$w_prob %||% 0.5)),
      sprintf("r <- %s # correlation between X and W (two scores only)", r_code(pop$r_xw %||% 0))
    ),
    multinomial_interaction = c(
      sprintf("# The categories of %s, in order (the first is the reference): %s.", comment_text(v$Y$label),
        paste(comment_text(unlist(v$Y$levels)), collapse = ", ")),
      sprintf("probabilities <- %s # share in each category with X and W at their means (or in their first groups)", r_code(as.numeric(unlist(pop$probabilities)))),
      sprintf("odds_ratios_x <- %s # each category's odds ratio against the first for X", r_code(as.numeric(unlist(pop$odds_ratios_x)))),
      sprintf("odds_ratios_w <- %s # each category's odds ratio against the first for W", r_code(as.numeric(unlist(pop$odds_ratios_w)))),
      sprintf("odds_ratios_xw <- %s # the interaction: how many times X's odds ratio is multiplied per SD (or group) of W", r_code(as.numeric(unlist(pop$odds_ratios_xw)))),
      sprintf("x_binary <- %s # %s", r_code(identical(v$X$type, "binary")), if (identical(v$X$type, "binary")) "X is a yes/no group, coded 0 and 1" else "X is a score, standardised"),
      sprintf("w_binary <- %s # %s", r_code(identical(v$W$type, "binary")), if (identical(v$W$type, "binary")) "W is a yes/no group, coded 0 and 1" else "W is a score, standardised"),
      sprintf("x_prob <- %s # proportion in X's second group (yes/no X only)", r_code(pop$x_prob %||% 0.5)),
      sprintf("w_prob <- %s # proportion in W's second group (yes/no W only)", r_code(pop$w_prob %||% 0.5)),
      sprintf("r <- %s # correlation between X and W (two scores only)", r_code(pop$r_xw %||% 0)),
      sprintf("test <- %s # %s", r_code(spec$target_test$method %||% "likelihood_ratio"),
        if (identical(spec$target_test$method, "wald_z")) "the Wald z test of one category's X x W coefficient" else "the likelihood-ratio test of the X x W terms, every category together"),
      if (identical(spec$target_test$method, "wald_z")) {
        sprintf("category <- %d # the category tested against the first: %s", multinomial_category(spec), comment_text(spec$target_test$category))
      }
    ),
    multinomial = c(
      sprintf("# The categories of %s, in order (the first is the reference): %s.", comment_text(v$Y$label),
        paste(comment_text(unlist(v$Y$levels)), collapse = ", ")),
      sprintf("probabilities <- %s # share in each category %s", r_code(as.numeric(unlist(pop$probabilities))),
        if (identical(v$X$type, "binary")) sprintf("in %s", lv("X", 1)) else "at the predictor's mean"),
      if (!is.null(pop$odds_ratios)) {
        sprintf("odds_ratios <- %s # each category's odds ratio against the first, %s", r_code(as.numeric(unlist(pop$odds_ratios))),
          if (identical(v$X$type, "binary")) sprintf("%s over %s", lv("X", 2), lv("X", 1)) else "per SD of the predictor")
      } else {
        sprintf("probabilities_second <- %s # share in each category %s", r_code(as.numeric(unlist(pop$probabilities_second))),
          if (identical(v$X$type, "binary")) sprintf("in %s", lv("X", 2)) else "one SD above the predictor's mean")
      },
      sprintf("binary <- %s # %s", r_code(identical(v$X$type, "binary")), if (identical(v$X$type, "binary")) "the predictor is a yes/no group" else "the predictor is a score, standardised"),
      sprintf("x_prob <- %s # proportion of people in the second group (a yes/no predictor only)", r_code(pop$x_prob %||% 0.5)),
      sprintf("r2_other <- %s # R-squared of the predictor on the other predictors (0: none)", r_code(pop$r2_other_predictors %||% 0)),
      sprintf("test <- %s # %s", r_code(spec$target_test$method),
        if (identical(spec$target_test$method, "wald_z")) "the Wald z test of one category against the first" else "the likelihood-ratio test of the predictor, every category together"),
      if (identical(spec$target_test$method, "wald_z")) {
        sprintf("category <- %d # the category tested against the first: %s", multinomial_category(spec), comment_text(spec$target_test$category))
      }
    ),
    single_predictor_count = c(
      sprintf("rate_ratio <- %s # rate ratio for %s: %s", r_code(pop$rate_ratio), comment_text(v$X$label),
        if (identical(v$X$type, "binary")) sprintf("the rate in %s over the rate in %s", lv("X", 2), lv("X", 1)) else "the multiple of the rate per SD of the predictor"),
      sprintf("base_rate <- %s # expected events per unit of exposure %s", r_code(pop$base_rate),
        if (identical(v$X$type, "binary")) sprintf("in %s", lv("X", 1)) else "at the predictor's mean"),
      sprintf("dispersion <- %s # overdispersion k: a count with mean mu has variance mu + k mu^2 (%s)", r_code(pop$dispersion %||% 0),
        if (zero_inflated_test(spec) && !negative_binomial_counts(spec)) "0: Poisson counts" else "MASS's and pscl's theta = 1 / k"),
      if (zero_inflated_test(spec)) {
        c(
          sprintf("zero_prob <- %s # share of extra zeros %s (people who could not have had an event)", r_code(pop$zero_prob),
            if (identical(v$X$type, "binary")) sprintf("in %s", lv("X", 1)) else "at the predictor's mean"),
          sprintf("zero_odds_ratio <- %s # odds ratio for the predictor of being an extra zero (1: no change)", r_code(pop$zero_odds_ratio %||% 1)),
          sprintf("part <- %s # %s", r_code(spec$target_test$effect), switch(spec$target_test$effect,
            zero_odds_ratio = "the test of the predictor in the zero part",
            rate_and_zero = "the likelihood-ratio test of the predictor in both parts",
            "the test of the predictor in the count part"
          ))
        )
      },
      sprintf("exposure <- %s # exposure per person (the time over which events are counted)", r_code(pop$mean_exposure %||% 1)),
      sprintf("binary <- %s # %s", r_code(identical(v$X$type, "binary")), if (identical(v$X$type, "binary")) "the predictor is a yes/no group" else "the predictor is a score, standardised"),
      sprintf("x_prob <- %s # proportion of people in the second group (a yes/no predictor only)", r_code(pop$x_prob %||% 0.5)),
      sprintf("r2_other <- %s # R-squared of the predictor on the other predictors (0: none)", r_code(pop$r2_other_predictors %||% 0))
    ),
    proportion_trend = c(
      sprintf(
        "proportions <- %s # proportion with %s = %s in each group, in order (%s)",
        r_code(as.numeric(unlist(pop$proportions))), comment_text(v$Y$label), lv("Y", 2),
        paste(comment_text(unlist(v$X$levels)), collapse = ", ")
      ),
      sprintf("scores <- %s # each group's score in the trend test%s", r_code(trend_scores(spec)),
        if (is.null(pop$scores)) " (1, 2, 3, ...: equally spaced, prop.trend.test()'s default)" else ""),
      group_ratio_line(spec)
    ),
    chi_square_independence = if (chisq_by_w(spec)) {
      c(
        sprintf("w <- %s # Cohen's w for the association of %s and %s, taken as the population value",
          r_code(spec$population$w), comment_text(v$X$label), comment_text(v$Y$label)),
        sprintf("df <- %d # degrees of freedom: (%d categories - 1) x (%d categories - 1)", as.integer(chisq_df(spec)),
          length(v$X$levels), length(v$Y$levels))
      )
    } else {
      c(
        sprintf(
          "# Probability of each combination: rows are %s (%s), columns %s (%s).",
          comment_text(v$X$label), paste(comment_text(unlist(v$X$levels)), collapse = ", "),
          comment_text(v$Y$label), paste(comment_text(unlist(v$Y$levels)), collapse = ", ")
        ),
        sprintf(
          "probabilities <- matrix(%s, nrow = %d, byrow = TRUE)",
          r_code(t(probability_matrix(spec))), nrow(probability_matrix(spec))
        ),
        "df <- (nrow(probabilities) - 1) * (ncol(probabilities) - 1) # degrees of freedom"
      )
    }
  )
}

spower_group_size_lines <- function(spec) {
  if (art_within(spec)) {
    return(character())
  }
  if (aligned_rank_test(spec)) {
    return(c(
      "  # The experiment's n is one share of the total: each cell has n times",
      "  # its share in cell_ratio.",
      "  n_share <- batch_n / sum(cell_ratio)"
    ))
  }
  if (jonckheere_test(spec) || spec$template == "proportion_trend") {
    return(c(
      "  # The experiment's n is one share of the total: each group has n times",
      "  # its share in group_ratio.",
      "  n_share <- batch_n / sum(group_ratio)"
    ))
  }
  if (spec$template == "oneway_between") {
    return(c(
      "  # Spower's n is the size of each group; the groups are equal.",
      "  n_group <- batch_n / length(means)"
    ))
  }
  if (spec$template == "manova") {
    return(c(
      "  # The experiment's n is the size of each group; the groups are equal.",
      "  n_group <- batch_n / nrow(means)"
    ))
  }
  if (spec$template %in% c("independent_t", "two_proportions")) {
    return(c(
      "  # Spower's n is the size of group 1, and group 2 is n2_n1 times as large:",
      "  # the groups rounded to whole people, group 2 the rest of the total (n2_n1",
      "  # is nudged up by a relative 1e-12 so that rounding error can't drop a person).",
      "  n_group1 <- floor(batch_n / (1 + allocation_ratio) + 0.5)",
      "  n2_n1 <- (batch_n - n_group1) / n_group1 * (1 + 1e-12)",
      if (spec$template == "two_proportions") "  group_ratios <- c(1, n2_n1) # group sizes relative to group 1"
    ))
  }
  if (spec$template == "two_variances") {
    return(c(
      "  # Spower's n is the size of one group; the two groups are equal.",
      "  n_group1 <- round(batch_n / 2)"
    ))
  }
  if (spec$template == "factorial") {
    return(c(
      "  # p_glm() takes the design itself: the same number of people in every cell.",
      "  X <- cells[rep(seq_len(nrow(cells)), each = batch_n / nrow(cells)), ]"
    ))
  }
  character()
}

# The arguments of Spower's experiment function, one per line, with a
# comment on each. powerkit passes the same values (spower_inputs()).
spower_experiment_lines <- function(spec, inputs, one_sided) {
  if (rank_test(spec)) {
    return(rank_experiment_lines(spec, inputs, one_sided))
  }
  welch <- identical(spec$target_test$method, "welch_t")
  args <- switch(
    spec$template,
    oneway_between = c(
      "n = n_group, # size of each group",
      "k = length(means), # number of groups",
      "means = means,",
      "sds = sds,",
      "var.equal = FALSE # Welch's F test (stats::oneway.test())"
    ),
    one_sample_t = c(
      "n = batch_n, # sample size",
      "d = d, # Cohen's d",
      "type = \"one.sample\""
    ),
    independent_t = c(
      "n = n_group1, # size of group 1",
      "d = d_spower, # -d (see above)",
      "type = \"two.sample\",",
      "n2_n1 = n2_n1, # size of group 2 relative to group 1",
      if (unequal_welch(spec)) "sds = sds, # each group's population SD in RMS-SD units",
      sprintf("var.equal = %s # %s", if (welch) "FALSE" else "TRUE", if (welch) "FALSE: Welch's t-test" else "TRUE: Student's t-test")
    ),
    paired_t = c(
      "n = batch_n, # number of participants (pairs)",
      "d = d_spower, # -sqrt(2) * d_z (see above)",
      "type = \"paired\""
    ),
    correlation = c(
      "n = batch_n, # sample size",
      "r = r, # population correlation",
      if (rank_correlation(spec)) sprintf("method = \"%s\" # %s", spec$target_test$method,
        if (identical(spec$target_test$method, "spearman")) "Spearman's rho" else "Kendall's tau"),
      if (shaped_rank_correlation(spec)) c("gen_fun = shaped_pair, # scores of the chosen shape (above)", "shape = score_shape")
    ),
    paired_variances = c(
      "n = batch_n, # number of people",
      "r = 0, # p_r()'s own argument; the generator below ignores it",
      "gen_fun = pitman_morgan_scores, # the sum and difference of the paired scores",
      "var1 = var1,",
      "var2 = var2,",
      "rho12 = rho12"
    ),
    two_proportions = c(
      "n = n_group1, # size of group 1",
      "prop = proportions, # proportion in group 1, then group 2",
      "n.ratios = group_ratios, # group sizes relative to group 1",
      "correct = FALSE # no continuity correction (Spower's default is TRUE; powerkit's Departure 5)"
    ),
    one_variance = c(
      "n = batch_n, # sample size",
      "vars = variance, # one variance: p_var.test() then runs the chi-square test",
      "sigma2 = variance_null # the fixed variance under the null"
    ),
    two_variances = c(
      "n = n_group1, # size of each group",
      "vars = variances # two variances: p_var.test() then runs the F test (var.test)"
    ),
    manova = c(
      "n = n_group, # size of each group",
      "means = means,",
      "sds = sds,",
      if (permanova_test(spec)) "shape = shape,",
      if (is.null(spec$variables$B)) "r = r" else c("r = r,", "b = b,", "term = term")
    ),
    hotelling_one = c(
      "n = batch_n, # the number of people",
      "means = means,",
      "mu0 = mu0,",
      "sds = sds,",
      "r = r"
    ),
    factorial = c(
      "formula = y ~ A * B, # both factors and their interaction",
      "X = X, # the design (above)",
      "betas = betas, # coefficients that give each cell's proportion (above)",
      if (logistic_factorial_lr(spec) || logistic_factorial_firth(spec)) {
        sprintf("tested = tested, # %s", logistic_factorial_effect_words(spec))
      } else sprintf("test = test, # %s", logistic_factorial_effect_words(spec)),
      "family = binomial() # logistic regression"
    ),
    chi_square_independence = c(
      "n = batch_n, # total sample size",
      "P = probabilities, # probability of each combination",
      "correct = FALSE # no continuity correction (Spower's default is TRUE; powerkit's Departure 5)"
    ),
    proportion_trend = c(
      "n = n_share, # one share of the total",
      "proportions = proportions,",
      "scores = scores,",
      "n.ratios = group_ratio # each group's share"
    ),
    single_coefficient = c(
      "n = batch_n, # sample size",
      "partial_r2 = partial_r2,",
      "predictors = predictors,",
      "variance_ratio = variance_ratio,",
      "shape = shape,",
      "method = method",
      if (identical(spec$target_test$method, "quantile_regression")) "quantile = quantile"
    ),
    riclpm = c(
      "n = batch_n, # sample size (people)",
      "waves = waves,", "icc = icc,", "ri_cor = ri_cor,", "ar_x = ar_x,", "ar_y = ar_y,", "cl_xy = cl_xy,",
      "cl_yx = cl_yx,", "within_cor = within_cor,", "reliability = reliability,", "constraints = constraints,", "effect = effect"
    ),
    its = c(
      "n = batch_n, # time points after the intervention",
      "n_pre = n_pre,", "baseline = baseline,", "pre_trend = pre_trend,", "level = level,", "slope = slope,",
      "sigma = sigma,", "rho = rho,", "test = test,", "method = method"
    ),
    efa = c(
      "n = batch_n, # sample size",
      "factors = factors,", "items = items,", "loading = loading,", "phi = phi,", "congruence = congruence"
    ),
    lpa = c(
      "n = batch_n, # sample size",
      "profiles = profiles,", "indicators = indicators,", "separation = separation,", "shares = shares"
    ),
    dprime = c(
      "n = batch_n, # sample size (people in all)",
      "d1 = d1,", "d2 = d2,", "trials_signal = trials_signal,", "trials_noise = trials_noise,",
      "sd_d = sd_d,", "r_d = r_d,", "criterion = criterion,", "sd_c = sd_c,", "within = within"
    ),
    group_moderator = c(
      "n = batch_n, # sample size",
      "r = r,", "means = means,", "group_ratio = group_ratio"
    ),
    interaction = c(
      "n = batch_n, # sample size",
      "base_prob = base_prob,", "or_x = or_x,", "or_w = or_w,", "or_xw = or_xw,",
      "x_binary = x_binary,", "w_binary = w_binary,", "x_prob = x_prob,", "w_prob = w_prob,",
      "r = r"
    ),
    multinomial_interaction = c(
      "n = batch_n, # sample size",
      "intercepts = intercepts,", "bx = bx,", "bw = bw,", "bxw = bxw,",
      "x_binary = x_binary,", "w_binary = w_binary,", "x_prob = x_prob,", "w_prob = w_prob,", "r = r,",
      if (identical(spec$target_test$method, "wald_z")) c("test = test,", "category = category") else "test = test"
    ),
    multinomial = c(
      "n = batch_n, # sample size",
      "intercepts = intercepts,",
      "slopes = slopes,",
      "binary = binary,",
      "x_prob = x_prob,",
      "r2_other = r2_other,",
      "test = test",
      if (identical(spec$target_test$method, "wald_z")) "category = category"
    ),
    single_predictor_count = c(
      "n = batch_n, # sample size",
      "rate_ratio = rate_ratio,",
      "base_rate = base_rate,",
      if (zero_inflated_test(spec)) c("zero_prob = zero_prob,", "zero_odds_ratio = zero_odds_ratio,"),
      "dispersion = dispersion,",
      "exposure = exposure,",
      "binary = binary,",
      "x_prob = x_prob,",
      "r2_other = r2_other",
      if (zero_inflated_test(spec)) "part = part"
    )
  )
  if (one_sided) {
    args <- c(args, spower_alternative_line(spec, inputs))
  }
  args <- ensure_commas(args)
  c(sprintf("%s(", inputs$experiment), paste0("  ", args), "),")
}

# A one-sided test: Spower's `alternative` (Spower 0.7 and later), in
# Spower's orientation (powerkit's spower_alternative()).
spower_alternative_line <- function(spec, inputs) {
  alternative <- spower_alternative(spec$template, inputs$alternative)
  positive <- inputs$alternative == "greater"
  why <- switch(
    spec$template,
    independent_t = sprintf(
      "your test expects group 2's mean to be %s; Spower tests group 1 minus group 2",
      if (positive) "higher" else "lower"
    ),
    paired_t = sprintf(
      "your test expects the second condition to be %s; Spower tests first minus second",
      if (positive) "higher" else "lower"
    ),
    two_proportions = sprintf(
      "your test expects p2 to be %s than p1; Spower tests p1 minus p2",
      if (positive) "higher" else "lower"
    ),
    one_variance = sprintf(
      "your test expects the variance to be %s than the fixed value",
      if (positive) "larger" else "smaller"
    ),
    two_variances = sprintf(
      "your test expects group 1's variance to be %s than group 2's",
      if (positive) "larger" else "smaller"
    ),
    paired_variances = sprintf(
      "your test expects the first measurement's variance to be %s than the second's (the sum and difference correlate %s)",
      if (positive) "larger" else "smaller", if (positive) "positively" else "negatively"
    ),
    oneway_between = sprintf("your test expects the scores to %s across the groups in order", if (positive) "rise" else "fall"),
    proportion_trend = sprintf("your test expects the proportion to %s with the scores", if (positive) "rise" else "fall"),
    sprintf("one-sided: the effect is expected to be %s", if (positive) "positive" else "negative")
  )
  sprintf("alternative = %s # %s", r_code(alternative), why)
}

# A trend test's relative group sizes (options > group_ratio; 1 each for
# equal groups).
group_ratio_line <- function(spec) {
  levels <- unlist(if (proportion_trend(spec)) spec$variables$X$levels else spec$variables$A$levels)
  sprintf("group_ratio <- %s # relative size of each group (%s)%s", r_code(trend_group_shares(spec)),
    paste(comment_text(levels), collapse = ", "), if (unequal_groups(spec)) "" else ": equal groups")
}

# How a repeated-measures design treats sphericity: with one SD and one
# correlation it holds; otherwise the covariances may break it, and the F
# test is corrected only if asked (target_test > correction).
sphericity_words <- function(spec) {
  pop <- spec$population
  if (length(unlist(pop$sd)) == 1 && length(unlist(pop$r)) == 1) {
    return("sphericity assumed")
  }
  switch(spec$target_test$correction %||% "none",
    none = "SDs and correlations as given, F test not corrected for sphericity",
    GG = "SDs and correlations as given, Greenhouse-Geisser correction",
    HF = "SDs and correlations as given, Huynh-Feldt correction")
}

# Put a comma after every argument but the last, before any comment.
ensure_commas <- function(args) {
  code <- sub(" #.*$", "", args)
  comment <- ifelse(grepl(" #", args), sub("^.*?( #.*)$", "\\1", args, perl = TRUE), "")
  code <- sub(",$", "", code)
  last <- length(code)
  code[-last] <- paste0(code[-last], ",")
  paste0(code, comment)
}

# Spower's values computed from the user's (powerkit's spower_inputs()).
spower_derived_lines <- function(spec) {
  if (rank_test(spec)) {
    return(rank_derived_lines(spec))
  }
  if (shaped_rank_correlation(spec)) {
    return(c(
      "# Two scores of the chosen shape (mean 0, SD 1) with Pearson's correlation r:",
      "# the second is r times the first plus sqrt(1 - r^2) times another draw.",
      "shaped_pair <- function(n, r, shape, ...) {",
      "  draw <- function(n) switch(shape,",
      "    skewed = (rchisq(n, df = 10) - 10) / sqrt(20), # standardised chi-square, 10 df",
      "    heavy_tailed = rt(n, df = 3) / sqrt(3) # t with 3 df, rescaled to SD 1",
      "  )",
      "  x <- draw(n)",
      "  data.frame(x = x, y = r * x + sqrt(1 - r^2) * draw(n))",
      "}"
    ))
  }
  switch(
    spec$template,
    independent_t = "d_spower <- -d # Spower puts the effect in group 1, so d (group 2 minus group 1) changes sign",
    paired_t = c(
      "# Spower's paired generator draws the two time points with SD 1 and the",
      "# effect in the first, so the differences have SD sqrt(2): Spower's d is",
      "# -sqrt(2) * d_z.",
      "d_spower <- -sqrt(2) * dz"
    ),
    single_coefficient = c(
      "# The experiment, as powerkit runs it: the tested predictor x and the other",
      "# predictors z1, z2, ... as independent standard normal scores (only the part",
      "# of x the others don't share matters, which partial_r2 describes), then the",
      "# error, of the chosen shape with variance exp(g x - g^2 / 2) (averaging 1;",
      "# g = log(variance_ratio) / 2), moved to have its quantile at 0 for quantile",
      "# regression. The outcome is sqrt(partial_r2 / (1 - partial_r2)) * x plus the",
      "# error. The p-value is the two-sided test of x's coefficient: least squares",
      "# with HC3 or HC4 standard errors (car's linearHypothesis()), or quantile",
      "# regression (quantreg's rq(), tested by summary.rq(se = \"nid\")).",
      "p_coefficient <- function(n, partial_r2, predictors, variance_ratio = 1, shape = \"normal\",",
      "                          method = \"ols_hc3\", quantile = 0.5) {",
      "  quantile_fit <- method == \"quantile_regression\"",
      "  x <- rnorm(n)",
      "  data <- data.frame(x = x)",
      "  for (j in seq_len(predictors - 1)) data[[paste0(\"z\", j)]] <- rnorm(n)",
      "  draw <- switch(shape,",
      "    normal = function(n) rnorm(n),",
      "    skewed = function(n) (rchisq(n, df = 10) - 10) / sqrt(20), # standardised chi-square, 10 df",
      "    heavy_tailed = function(n) rt(n, df = 3) / sqrt(3) # t with 3 df, rescaled to SD 1",
      "  )",
      "  error <- draw(n)",
      "  if (quantile_fit) {",
      "    error <- error - switch(shape,",
      "      normal = qnorm(quantile),",
      "      skewed = (qchisq(quantile, df = 10) - 10) / sqrt(20),",
      "      heavy_tailed = qt(quantile, df = 3) / sqrt(3)",
      "    )",
      "  }",
      "  g <- log(variance_ratio) / 2",
      "  data$y <- sqrt(partial_r2 / (1 - partial_r2)) * x + exp((g * x - g^2 / 2) / 2) * error",
      "  if (quantile_fit) {",
      "    fit <- quantreg::rq(y ~ ., tau = quantile, data = data)",
      "    return(coef(summary(fit, se = \"nid\"))[\"x\", \"Pr(>|t|)\"])",
      "  }",
      "  fit <- lm(y ~ ., data = data)",
      "  car::linearHypothesis(fit, \"x = 0\", white.adjust = sub(\"ols_\", \"\", method))[2, \"Pr(>F)\"]",
      "}"
    ),
    riclpm = c(
      "# The experiment, as powerkit runs it: powRICLPM simulates one study and",
      "# fits the random-intercept cross-lagged panel model with lavaan (with one",
      "# replication, its \"average\" is the estimate and \"SEAvg\" the standard",
      "# error); the lagged effect is tested by the Wald z test. Phi has outcomes",
      "# in rows and predictors in columns; X is A and Y is B. With constraints",
      "# \"none\" the effect from the first wave to the second is tested. A fit",
      "# that fails or is inadmissible (discarded by powRICLPM) gives NA.",
      "p_riclpm <- function(n, waves, icc, ri_cor, ar_x, ar_y, cl_xy, cl_yx, within_cor, reliability, constraints,",
      "                     effect, alternative = \"two.sided\") {",
      "  phi <- matrix(c(ar_x, cl_yx, cl_xy, ar_y), 2, byrow = TRUE)",
      "  out <- tryCatch(suppressMessages(suppressWarnings(powRICLPM::powRICLPM(sample_size = n, time_points = waves,",
      "    ICC = icc, RI_cor = ri_cor, Phi = phi, within_cor = within_cor, reliability = reliability, reps = 1,",
      "    constraints = constraints))), error = function(e) NULL)",
      "  if (is.null(out)) return(NA_real_)",
      "  est <- out$conditions[[1]]$estimates",
      "  parameter <- switch(effect, cross_lagged_xy = \"wB2~wA1\", cross_lagged_yx = \"wA2~wB1\",",
      "    autoregressive_x = \"wA2~wA1\", autoregressive_y = \"wB2~wB1\")",
      "  row <- est[est$parameter == parameter, ]",
      "  if (!nrow(row) || !is.finite(row$SEAvg[1]) || row$SEAvg[1] <= 0) return(NA_real_)",
      "  z <- row$average[1] / row$SEAvg[1]",
      "  switch(alternative, two.sided = 2 * pnorm(-abs(z)), greater = pnorm(z, lower.tail = FALSE), less = pnorm(z))",
      "}"
    ),
    its = c(
      "# The experiment, as powerkit runs it: PITS simulates one series (the",
      "# segmented regression with AR(1) errors whose SD is sigma), and nlme's",
      "# gls() fits the same model with AR(1) errors: by REML (powerkit's default),",
      "# testing the level change or the slope change by its t test and both by",
      "# the F test of the two coefficients; or, with method \"gls_ml\", by PITS's",
      "# own fit_its_model() (maximum likelihood; both by a likelihood-ratio test).",
      "p_its <- function(n, n_pre, baseline, pre_trend, level, slope, sigma, rho, test, method,",
      "                  alternative = \"two.sided\") {",
      "  data <- PITS::simulate_its_data(n_pre = as.integer(n_pre), n_post = as.integer(n), baseline = baseline,",
      "    level_change = level, slope_change = slope, sigma = sigma, rho = rho, pre_trend = pre_trend)",
      "  if (method == \"gls_ml\") return(PITS::fit_its_model(data, test))",
      "  fit <- tryCatch(nlme::gls(y ~ time + D + time_after, data = data, correlation = nlme::corAR1(form = ~time),",
      "    method = \"REML\"), error = function(e) NULL)",
      "  if (is.null(fit)) return(NA_real_)",
      "  switch(test, level = summary(fit)$tTable[\"D\", \"p-value\"], slope = summary(fit)$tTable[\"time_after\", \"p-value\"],",
      "    both = anova(fit, Terms = c(\"D\", \"time_after\"))[[\"p-value\"]])",
      "}"
    ),
    efa = c(
      "# The experiment, as powerkit runs it: simple structure (each item loads",
      "# `loading` on one factor), factors correlating phi, item variances 1;",
      "# psych's fa() with its defaults (minimum residual, oblimin rotation); each",
      "# true factor matched one-to-one to an estimated factor so the congruences",
      "# are largest in total; 0 when every factor's Tucker congruence reaches the",
      "# level asked, 1 when not (Spower counts the 0s).",
      "p_efa <- function(n, factors, items, loading, phi, congruence) {",
      "  lambda <- kronecker(diag(factors), matrix(loading, items, 1))",
      "  correlation <- matrix(phi, factors, factors); diag(correlation) <- 1",
      "  sigma <- lambda %*% correlation %*% t(lambda); diag(sigma) <- 1",
      "  x <- matrix(rnorm(n * nrow(sigma)), n) %*% chol(sigma)",
      "  fit <- tryCatch(suppressWarnings(psych::fa(x, nfactors = factors, rotate = if (factors > 1) \"oblimin\" else \"none\",",
      "    fm = \"minres\", warnings = FALSE)), error = function(e) NULL)",
      "  if (is.null(fit)) return(1)",
      "  est <- unclass(fit$loadings)",
      "  tucker <- abs(crossprod(est, lambda) / sqrt(outer(colSums(est^2), colSums(lambda^2))))",
      "  perms <- function(k) if (k == 1) matrix(1, 1, 1) else do.call(rbind, lapply(seq_len(k), function(i) cbind(i, matrix(setdiff(seq_len(k), i)[perms(k - 1)], nrow = factorial(k - 1)))))",
      "  orders <- perms(factors)",
      "  best <- orders[which.max(apply(orders, 1, function(o) sum(tucker[cbind(o, seq_len(factors))]))), ]",
      "  if (all(tucker[cbind(best, seq_len(factors))] >= congruence)) 0 else 1",
      "}"
    ),
    lpa = c(
      "# The experiment, as powerkit runs it: each person in profile k with",
      "# probability shares[k]; their indicators independent normal scores with",
      "# SD 1 and mean (k - 1) * separation. mclust's EEI models (equal variances,",
      "# local independence) with 1 to profiles + 1 profiles are fitted, and the",
      "# experiment returns 0 when the BIC is best at the true number, 1 when it",
      "# isn't: Spower's power is then the chance the right number is found.",
      "p_lpa <- function(n, profiles, indicators, separation, shares) {",
      "  g <- sample.int(profiles, n, replace = TRUE, prob = shares)",
      "  x <- matrix(rnorm(n * indicators), n) + (g - 1) * separation",
      "  bic <- mclust::mclustBIC(x, G = seq_len(profiles + 1), modelNames = \"EEI\", verbose = FALSE)",
      "  chosen <- which.max(bic[, \"EEI\"])",
      "  if (length(chosen) == 1 && chosen == profiles) 0 else 1",
      "}"
    ),
    dprime = c(
      "# The experiment, as powerkit runs it: the equal-variance Gaussian signal",
      "# detection model. Each person's true d is drawn around the average (with",
      "# the same people in both conditions, the two are correlated r_d) and their",
      "# criterion around its average; a person says yes on a signal trial with",
      "# probability pnorm(d / 2 - c) and on a noise trial with pnorm(-d / 2 - c).",
      "# Each person's d' is estimated with the log-linear correction (Hautus,",
      "# 1995: 0.5 added to each count, 1 to each number of trials), then the",
      "# second condition is compared with the first by a t-test.",
      "p_dprime <- function(n, d1, d2, trials_signal, trials_noise, sd_d, r_d, criterion, sd_c, within,",
      "                     alternative = \"two.sided\") {",
      "  estimate <- function(hits, fas) qnorm((hits + 0.5) / (trials_signal + 1)) - qnorm((fas + 0.5) / (trials_noise + 1))",
      "  if (within) {",
      "    z1 <- rnorm(n)",
      "    z2 <- r_d * z1 + sqrt(1 - r_d^2) * rnorm(n)",
      "    true <- cbind(d1 + sd_d * z1, d2 + sd_d * z2)",
      "  } else {",
      "    cond <- rep(1:2, each = n / 2)",
      "    true <- matrix(c(d1, d2)[cond] + sd_d * rnorm(n), ncol = 1)",
      "  }",
      "  crit <- criterion + sd_c * rnorm(n)",
      "  draw <- function(d) {",
      "    hits <- rbinom(length(d), trials_signal, pnorm(d / 2 - crit))",
      "    fas <- rbinom(length(d), trials_noise, pnorm(-d / 2 - crit))",
      "    estimate(hits, fas)",
      "  }",
      "  if (within) {",
      "    first <- draw(true[, 1])",
      "    second <- draw(true[, 2])",
      "    return(t.test(second, first, paired = TRUE, alternative = alternative)$p.value)",
      "  }",
      "  e <- draw(true[, 1])",
      "  t.test(e[cond == 2], e[cond == 1], var.equal = TRUE, alternative = alternative)$p.value",
      "}"
    ),
    group_moderator = c(
      "# The experiment, as powerkit runs it: n split between the groups in the",
      "# ratio given; in each group in turn, X standard normal and Y = mean + r X +",
      "# sqrt(1 - r^2) e (Y has SD 1 within a group and correlates r with X). The",
      "# p-value is the F test comparing lm(y ~ x * a) with lm(y ~ x + a).",
      "p_group_moderator <- function(n, r, means, group_ratio) {",
      "  sizes <- as.integer(round(n * group_ratio / sum(group_ratio)))",
      "  data <- do.call(rbind, lapply(seq_along(sizes), function(g) {",
      "    x <- rnorm(sizes[g])",
      "    data.frame(a = g, x = x, y = means[g] + r[g] * x + sqrt(1 - r[g]^2) * rnorm(sizes[g]))",
      "  }))",
      "  data$a <- factor(data$a, levels = seq_along(sizes))",
      "  anova(lm(y ~ x + a, data = data), lm(y ~ x * a, data = data))[2, \"Pr(>F)\"]",
      "}"
    ),
    interaction = c(
      "# The experiment, as powerkit runs it: two scores X and W standard normal",
      "# with correlation r, or a yes/no X with round(n * x_prob) in its second",
      "# group (coded 1) and a yes/no W that is 1 with probability w_prob, each on",
      "# its own; then each outcome, yes with probability plogis(qlogis(base_prob)",
      "# + log(or_x) x + log(or_w) w + log(or_xw) x w). glm() is fitted and the",
      "# p-value is the Wald z test of the x:w coefficient (one-sided in the",
      "# direction asked).",
      "p_logistic_interaction <- function(n, base_prob, or_x, or_w, or_xw, x_binary, w_binary, x_prob, w_prob, r,",
      "                                   alternative = \"two.sided\") {",
      "  if (!x_binary && !w_binary) {",
      "    x <- rnorm(n)",
      "    w <- r * x + sqrt(1 - r^2) * rnorm(n)",
      "  } else {",
      "    x <- if (x_binary) sample(rep(c(0, 1), c(n - round(n * x_prob), round(n * x_prob)))) else rnorm(n)",
      "    w <- if (w_binary) as.numeric(runif(n) < w_prob) else rnorm(n)",
      "  }",
      "  eta <- qlogis(base_prob) + log(or_x) * x + log(or_w) * w + log(or_xw) * x * w",
      "  y <- rbinom(n, 1, plogis(eta))",
      "  fit <- suppressWarnings(glm(y ~ x * w, family = binomial()))",
      "  z <- coef(summary(fit))[\"x:w\", \"z value\"]",
      "  switch(alternative,",
      "    two.sided = 2 * pnorm(-abs(z)),",
      "    greater = pnorm(z, lower.tail = FALSE),",
      "    less = pnorm(z)",
      "  )",
      "}"
    ),
    multinomial_interaction = c(
      "# The model: the log odds of category k against the first are",
      "# intercepts[k - 1] + bx[k - 1] x + bw[k - 1] w + bxw[k - 1] x w, for k = 2, ..., K.",
      "intercepts <- log(probabilities[-1] / probabilities[1]) # at the starting point",
      "bx <- log(odds_ratios_x)",
      "bw <- log(odds_ratios_w)",
      "bxw <- log(odds_ratios_xw)",
      "# The experiment, as powerkit runs it: X and W (two scores standard normal",
      "# with correlation r; a yes/no X has round(n * x_prob) people in its second",
      "# group in random order, a yes/no W is 1 with chance w_prob), then each",
      "# person's category from the model's shares. nnet's multinom() is fitted;",
      "# a data set with nobody in some category can't be, and counts as not",
      "# significant. The p-value is the likelihood-ratio test of y ~ x * w",
      "# against y ~ x + w (K - 1 df) or the Wald z test of one category's x:w",
      "# coefficient against the first.",
      "p_multinomial_interaction <- function(n, intercepts, bx, bw, bxw, x_binary, w_binary, x_prob, w_prob, r,",
      "                                      test = \"likelihood_ratio\", category = NULL) {",
      "  if (!x_binary && !w_binary) {",
      "    x <- rnorm(n)",
      "    w <- r * x + sqrt(1 - r^2) * rnorm(n)",
      "  } else {",
      "    x <- if (x_binary) sample(rep(c(0, 1), c(n - round(n * x_prob), round(n * x_prob)))) else rnorm(n)",
      "    w <- if (w_binary) as.numeric(runif(n) < w_prob) else rnorm(n)",
      "  }",
      "  eta <- cbind(0, rep(intercepts, each = n) + outer(x, bx) + outer(w, bw) + outer(x * w, bxw))",
      "  p <- exp(eta - apply(eta, 1, max))",
      "  p <- p / rowSums(p)",
      "  k <- ncol(p)",
      "  below <- t(apply(p, 1, cumsum))[, -k, drop = FALSE]",
      "  data <- data.frame(x = x, w = w, y = factor(1L + rowSums(runif(n) > below), levels = seq_len(k)))",
      "  if (any(tabulate(data$y, k) == 0)) return(1)",
      "  wald <- test == \"wald_z\"",
      "  full <- nnet::multinom(y ~ x * w, data = data, trace = FALSE, Hess = wald)",
      "  if (wald) {",
      "    fit <- summary(full)",
      "    z <- fit$coefficients[category - 1, \"x:w\"] / fit$standard.errors[category - 1, \"x:w\"]",
      "    p <- 2 * pnorm(-abs(z))",
      "  } else {",
      "    reduced <- nnet::multinom(y ~ x + w, data = data, trace = FALSE)",
      "    p <- pchisq(deviance(reduced) - deviance(full), df = length(bxw), lower.tail = FALSE)",
      "  }",
      "  if (is.finite(p)) p else 1",
      "}"
    ),
    multinomial = c(
      "# The model: the log odds of category k against the first are",
      "# intercepts[k - 1] + slopes[k - 1] * x, for k = 2, ..., K.",
      "intercepts <- log(probabilities[-1] / probabilities[1]) # at the starting point",
      if (!is.null(spec$population$odds_ratios)) {
        "slopes <- log(odds_ratios)"
      } else {
        "slopes <- log(probabilities_second[-1] / probabilities_second[1]) - intercepts"
      },
      "# The experiment, as powerkit runs it: the predictor x (a standard normal",
      "# score, or a yes/no group with round(n * x_prob) in the second group, in",
      "# random order), then another predictor z if r2_other is above 0 (x's",
      "# R-squared on z is r2_other; z has no effect of its own), then each",
      "# person's category from the model's shares at their x. nnet's multinom()",
      "# is fitted; a data set with nobody in some category can't be, and counts",
      "# as not significant. The p-value is the likelihood-ratio test of x (all",
      "# its coefficients, K - 1 df) or the Wald z test of its coefficient for one",
      "# category against the first.",
      "p_multinomial <- function(n, intercepts, slopes, binary, x_prob, r2_other,",
      "                          test = \"likelihood_ratio\", category = NULL) {",
      "  x <- if (binary) sample(rep(c(0, 1), c(n - round(n * x_prob), round(n * x_prob)))) else rnorm(n)",
      "  data <- data.frame(x = x)",
      "  if (r2_other > 0) {",
      "    standard <- if (binary) (x - mean(x)) / sd(x) else x",
      "    data$z <- sqrt(r2_other) * standard + sqrt(1 - r2_other) * rnorm(n)",
      "  }",
      "  eta <- cbind(0, outer(x, slopes) + rep(intercepts, each = n))",
      "  p <- exp(eta - apply(eta, 1, max))",
      "  p <- p / rowSums(p)",
      "  k <- ncol(p)",
      "  below <- t(apply(p, 1, cumsum))[, -k, drop = FALSE]",
      "  data$y <- factor(1L + rowSums(runif(n) > below), levels = seq_len(k))",
      "  if (any(tabulate(data$y, k) == 0)) return(1)",
      "  others <- if (r2_other > 0) \" + z\" else \"\"",
      "  wald <- test == \"wald_z\"",
      "  full <- nnet::multinom(as.formula(paste0(\"y ~ x\", others)), data = data, trace = FALSE, Hess = wald)",
      "  if (wald) {",
      "    fit <- summary(full)",
      "    z <- fit$coefficients[category - 1, \"x\"] / fit$standard.errors[category - 1, \"x\"]",
      "    return(2 * pnorm(-abs(z)))",
      "  }",
      "  reduced <- nnet::multinom(as.formula(paste0(\"y ~ 1\", others)), data = data, trace = FALSE)",
      "  pchisq(deviance(reduced) - deviance(full), df = length(slopes), lower.tail = FALSE)",
      "}"
    ),
    single_predictor_count = if (zero_inflated_test(spec)) c(
      "# The experiment, as powerkit runs it: the predictor x (a standard normal",
      "# score, or a yes/no group with round(n * x_prob) in the second group, in",
      "# random order), then another predictor z if r2_other is above 0 (x's",
      "# R-squared on z is r2_other; z has no effect of its own), then each count,",
      "# Poisson (dispersion 0) or negative binomial with mean exposure * base_rate",
      "# * rate_ratio^x, then the extra zeros, each person with probability",
      "# plogis(qlogis(zero_prob) + log(zero_odds_ratio) * x). pscl's zeroinfl()",
      "# is fitted with the predictors in both parts (its default) and",
      "# log(exposure) as the count part's offset; a data set with no zeros or no",
      "# counts above 0, or whose fit fails, counts as not significant. The",
      "# p-value is the Wald z test of x in the count or the zero part (one-sided",
      "# in the direction asked), or the likelihood-ratio test of x in both (2 df).",
      "p_zero_inflated <- function(n, rate_ratio, base_rate, zero_prob, zero_odds_ratio, dispersion, exposure,",
      "                            binary, x_prob, r2_other, part = \"rate_ratio\", alternative = \"two.sided\") {",
      "  x <- if (binary) sample(rep(c(0, 1), c(n - round(n * x_prob), round(n * x_prob)))) else rnorm(n)",
      "  data <- data.frame(x = x)",
      "  if (r2_other > 0) {",
      "    standard <- if (binary) (x - mean(x)) / sd(x) else x",
      "    data$z <- sqrt(r2_other) * standard + sqrt(1 - r2_other) * rnorm(n)",
      "  }",
      "  mu <- exposure * base_rate * rate_ratio^x",
      "  counts <- if (dispersion > 0) rnbinom(n, size = 1 / dispersion, mu = mu) else rpois(n, mu)",
      "  extra <- runif(n) < plogis(qlogis(zero_prob) + log(zero_odds_ratio) * x)",
      "  data$y <- ifelse(extra, 0, counts)",
      "  data$exposure <- exposure",
      "  if (all(data$y == 0) || all(data$y > 0)) return(1)",
      "  formula_of <- function(with_x) {",
      "    predictors <- paste(c(if (with_x) \"x\", if (r2_other > 0) \"z\"), collapse = \" + \")",
      "    if (!nzchar(predictors)) predictors <- \"1\"",
      "    as.formula(sprintf(\"y ~ %s + offset(log(exposure)) | %s\", predictors, predictors))",
      "  }",
      "  dist <- if (dispersion > 0) \"negbin\" else \"poisson\"",
      "  fit_of <- function(with_x) tryCatch(suppressWarnings(pscl::zeroinfl(formula_of(with_x), data = data, dist = dist)),",
      "    error = function(e) NULL)",
      "  fit <- fit_of(TRUE)",
      "  if (is.null(fit)) return(1)",
      "  if (part == \"rate_and_zero\") {",
      "    reduced <- fit_of(FALSE)",
      "    if (is.null(reduced)) return(1)",
      "    p <- pchisq(2 * (as.numeric(logLik(fit)) - as.numeric(logLik(reduced))), df = 2, lower.tail = FALSE)",
      "    return(if (is.finite(p)) p else 1)",
      "  }",
      "  z <- summary(fit)$coefficients[[if (part == \"zero_odds_ratio\") \"zero\" else \"count\"]][\"x\", \"z value\"]",
      "  if (!is.finite(z)) return(1)",
      "  switch(alternative,",
      "    two.sided = 2 * pnorm(-abs(z)),",
      "    greater = pnorm(z, lower.tail = FALSE),",
      "    less = pnorm(z)",
      "  )",
      "}"
    ) else c(
      "# The experiment, as powerkit runs it: the predictor x (a standard normal",
      "# score, or a yes/no group with round(n * x_prob) in the second group, in",
      "# random order), then another predictor z if r2_other is above 0 (x's",
      "# R-squared on z is r2_other; z has no effect of its own), then each count,",
      "# negative binomial with mean exposure * base_rate * rate_ratio^x. MASS's",
      "# glm.nb() is fitted with log(exposure) as offset, and the p-value is the",
      "# Wald z test of x's coefficient (one-sided in the direction asked).",
      "p_negative_binomial <- function(n, rate_ratio, base_rate, dispersion, exposure, binary, x_prob, r2_other,",
      "                                alternative = \"two.sided\") {",
      "  x <- if (binary) sample(rep(c(0, 1), c(n - round(n * x_prob), round(n * x_prob)))) else rnorm(n)",
      "  data <- data.frame(x = x)",
      "  if (r2_other > 0) {",
      "    standard <- if (binary) (x - mean(x)) / sd(x) else x",
      "    data$z <- sqrt(r2_other) * standard + sqrt(1 - r2_other) * rnorm(n)",
      "  }",
      "  data$y <- rnbinom(n, size = 1 / dispersion, mu = exposure * base_rate * rate_ratio^x)",
      "  data$exposure <- exposure",
      "  formula <- if (r2_other > 0) y ~ x + z + offset(log(exposure)) else y ~ x + offset(log(exposure))",
      "  z <- coef(summary(MASS::glm.nb(formula, data = data)))[\"x\", \"z value\"]",
      "  switch(alternative,",
      "    two.sided = 2 * pnorm(-abs(z)),",
      "    greater = pnorm(z, lower.tail = FALSE),",
      "    less = pnorm(z)",
      "  )",
      "}"
    ),
    proportion_trend = c(
      "# The experiment, as powerkit runs it: each group's count of yes out of n,",
      "# drawn from its proportion, and the p-value of the Cochran-Armitage test",
      "# of a linear trend along the scores (prop.trend.test(), chi-square, 1 df).",
      "# prop.trend.test() is two-sided; a one-sided test halves its p-value when",
      "# the observed trend goes the way predicted (\"greater\": the proportion",
      "# rises with the scores), and otherwise gives 1 minus half of it.",
      "p_cochran_armitage <- function(n, proportions, scores, n.ratios = rep(1, length(proportions)),",
      "                               alternative = \"two.sided\") {",
      "  sizes <- n * n.ratios",
      "  yes <- rbinom(length(proportions), sizes, proportions)",
      "  p <- prop.trend.test(yes, sizes, score = scores)$p.value",
      "  if (alternative == \"two.sided\") return(p)",
      "  rising <- sum(yes * (scores - sum(sizes * scores) / sum(sizes))) > 0",
      "  if (rising == (alternative == \"greater\")) p / 2 else 1 - p / 2",
      "}"
    ),
    factorial = c(
      "# The cells, with sum-to-zero (effect) coding, so that each factor's",
      "# coefficients are its main effect averaged over the other factor.",
      "cells <- expand.grid(A = factor(seq_len(nrow(probabilities))), B = factor(seq_len(ncol(probabilities))))",
      "contrasts(cells$A) <- contr.sum(nrow(probabilities))",
      "contrasts(cells$B) <- contr.sum(ncol(probabilities))",
      "# The logistic model's coefficients that give each cell's proportion exactly",
      "# (all terms, solved on the log-odds scale).",
      "model <- model.matrix(~ A * B, cells)",
      "betas <- drop(solve(model, qlogis(probabilities[cbind(as.integer(cells$A), as.integer(cells$B))])))",
      if (logistic_factorial_firth(spec)) c(
        sprintf("# Firth's penalised likelihood-ratio test of %s: logistf's", logistic_factorial_effect_words(spec)),
        "# logistf() fits each study with Firth's penalty, and logistftest() tests",
        "# these coefficients together against the model with them set to 0.",
        sprintf("tested <- %s", r_code(logistic_factorial_design(spec)$tested)),
        "p_logistic_factorial_firth <- function(formula, X, betas, tested, family = binomial()) {",
        "  fit <- p_glm(formula = formula, X = X, betas = betas, test = NULL, family = family, return_analysis = TRUE)",
        "  firth <- logistf::logistf(formula, data = fit$data, pl = FALSE)",
        "  logistf::logistftest(firth, test = which(names(coef(firth)) %in% tested))$prob[[1]]",
        "}"
      ) else if (logistic_factorial_lr(spec)) c(
        sprintf("# The likelihood-ratio test of %s: the model against the same", logistic_factorial_effect_words(spec)),
        "# model without these coefficients' columns (type III, as",
        "# car::Anova(type = 3, test.statistic = \"LR\") reports it).",
        sprintf("tested <- %s", r_code(logistic_factorial_design(spec)$tested)),
        "p_logistic_factorial_lr <- function(formula, X, betas, tested, family = binomial()) {",
        "  fit <- p_glm(formula = formula, X = X, betas = betas, test = NULL, family = family, return_analysis = TRUE)",
        "  design <- model.matrix(fit)",
        "  keep <- !colnames(design) %in% tested",
        "  reduced <- glm.fit(design[, keep, drop = FALSE], model.response(model.frame(fit)), family = family)",
        "  pchisq(reduced$deviance - fit$deviance, df = sum(!keep), lower.tail = FALSE)",
        "}"
      ) else c(
        sprintf("# The Wald test of %s: all of its coefficients are 0.", logistic_factorial_effect_words(spec)),
        sprintf("test <- %s", r_code(logistic_factorial_design(spec)$test))
      )
    ),
    manova = if (permanova_test(spec)) c(
      "# The experiment, as powerkit runs it: each group's scores, multivariate",
      "# normal, or for another shape each person's common level (a share r of the",
      "# variance) plus a deviation of that shape for each outcome; then the",
      "# outcomes standardised, Euclidean distances, and the p-value of vegan's",
      "# adonis2() permutation test (999 permutations) of the groups or the effect.",
      "permanova_scores <- function(n, means, sds, r, shape) {",
      "  p <- ncol(means)",
      "  if (shape == \"normal\") {",
      "    correlation <- matrix(r, p, p)",
      "    diag(correlation) <- 1",
      "    sigma <- diag(sds, p) %*% correlation %*% diag(sds, p)",
      "    y <- do.call(rbind, lapply(seq_len(nrow(means)), function(g) SimDesign::rmvnorm(n, means[g, ], sigma)))",
      "  } else {",
      "    draw <- switch(shape,",
      "      skewed = function(n) (rchisq(n, df = 10) - 10) / sqrt(20), # standardised chi-square, 10 df",
      "      heavy_tailed = function(n) rt(n, df = 3) / sqrt(3) # t with 3 df, rescaled to SD 1",
      "    )",
      "    y <- do.call(rbind, lapply(seq_len(nrow(means)), function(g) {",
      "      common <- rnorm(n)",
      "      vapply(seq_len(p), function(j) means[g, j] + sds[j] * (sqrt(r) * common + sqrt(1 - r) * draw(n)), numeric(n))",
      "    }))",
      "    y <- matrix(y, ncol = p)",
      "  }",
      "  colnames(y) <- paste0(\"Y\", seq_len(p))",
      "  data.frame(group = factor(rep(seq_len(nrow(means)), each = n)), y)",
      "}",
      if (is.null(spec$variables$B)) c(
        "p_permanova <- function(n, means, sds, shape, r) {",
        "  data <- permanova_scores(n, means, sds, r, shape)",
        "  y <- scale(as.matrix(data[, -1]))",
        "  fit <- vegan::adonis2(y ~ group, data = data, method = \"euclidean\", permutations = 999, by = \"terms\")",
        "  fit[\"group\", \"Pr(>F)\"]",
        "}"
      ) else c(
        "p_permanova <- function(n, means, sds, shape, r, b, term) {",
        "  data <- permanova_scores(n, means, sds, r, shape)",
        "  y <- scale(as.matrix(data[, -1]))",
        "  group <- as.integer(data$group)",
        "  design <- data.frame(A = factor((group - 1) %/% b + 1), B = factor((group - 1) %% b + 1))",
        "  fit <- vegan::adonis2(y ~ A * B, data = design, method = \"euclidean\", permutations = 999, by = \"terms\")",
        "  fit[term, \"Pr(>F)\"]",
        "}"
      )
    ) else c(
      "# The experiment, as powerkit runs it: multivariate normal scores for each",
      "# group, then the p-value of Pillai's trace from stats::manova().",
      "manova_scores <- function(n, means, sds, r) {",
      "  p <- ncol(means)",
      "  correlation <- matrix(r, p, p)",
      "  diag(correlation) <- 1",
      "  sigma <- diag(sds, p) %*% correlation %*% diag(sds, p)",
      "  y <- do.call(rbind, lapply(seq_len(nrow(means)), function(g) SimDesign::rmvnorm(n, means[g, ], sigma)))",
      "  colnames(y) <- paste0(\"Y\", seq_len(p))",
      "  data.frame(group = factor(rep(seq_len(nrow(means)), each = n)), y)",
      "}",
      if (is.null(spec$variables$B)) c(
        "p_manova <- function(n, means, sds, r) {",
        "  data <- manova_scores(n, means, sds, r)",
        "  fit <- stats::manova(as.matrix(data[, -1]) ~ data$group)",
        "  summary(fit, test = \"Pillai\")$stats[1, \"Pr(>F)\"]",
        "}"
      ) else c(
        "# Two factors: the groups are A's levels by B's (B fastest); the model is",
        "# A * B, and the groups are equal, so the sequential test is the adjusted one.",
        "p_manova <- function(n, means, sds, r, b, term) {",
        "  data <- manova_scores(n, means, sds, r)",
        "  group <- as.integer(data$group)",
        "  A <- factor((group - 1) %/% b + 1)",
        "  B <- factor((group - 1) %% b + 1)",
        "  fit <- stats::manova(as.matrix(data[, -1]) ~ A * B)",
        "  summary(fit, test = \"Pillai\")$stats[term, \"Pr(>F)\"]",
        "}"
      )
    ),
    hotelling_one = c(
      "# The experiment, as powerkit runs it: one group's multivariate normal",
      "# scores, then the p-value of one-sample Hotelling's T-squared, the test of",
      "# the intercept of lm(scores - mu0 ~ 1) (exact with one group).",
      "hotelling_one_scores <- function(n, means, sds, r) {",
      "  p <- length(means)",
      "  correlation <- matrix(r, p, p)",
      "  diag(correlation) <- 1",
      "  sigma <- diag(sds, p) %*% correlation %*% diag(sds, p)",
      "  SimDesign::rmvnorm(n, means, sigma)",
      "}",
      "p_hotelling_one <- function(n, means, mu0, sds, r) {",
      "  differences <- sweep(hotelling_one_scores(n, means, sds, r), 2, mu0)",
      "  stats::anova(stats::lm(differences ~ 1), test = \"Pillai\")[1, \"Pr(>F)\"]",
      "}"
    ),
    paired_variances = c(
      "# The Pitman-Morgan test: two paired variances are equal exactly when the",
      "# sum and the difference of the two measurements are uncorrelated, so",
      "# p_r() tests that correlation on paired normal scores.",
      "pitman_morgan_scores <- function(n, r, var1, var2, rho12, ...) {",
      "  z1 <- rnorm(n)",
      "  z2 <- rho12 * z1 + sqrt(1 - rho12^2) * rnorm(n)",
      "  x <- sqrt(var1) * z1",
      "  y <- sqrt(var2) * z2",
      "  data.frame(x = x + y, y = x - y)",
      "}"
    ),
    character()
  )
}

# Rank tests (Spower's p_wilcox.test() and p_kruskal.test()) -------------------

rank_script_inputs <- function(spec) {
  pop <- spec$population
  v <- spec$variables
  lv <- function(role, i) comment_text(unlist(v[[role]]$levels)[i])
  shape <- sprintf(
    "score_shape <- %s # the shape of the scores: %s",
    r_code(pop$score_shape %||% "normal"), score_shape_words(pop$score_shape)
  )
  if (art_within(spec)) {
    cells <- art_cells(spec)
    a <- nrow(cells$means)
    rows <- sprintf("one row per level of %s (%s), one column per level of %s (%s)",
      comment_text(v$A$label), paste(comment_text(unlist(v$A$levels)), collapse = ", "),
      comment_text(v$B$label), paste(comment_text(unlist(v$B$levels)), collapse = ", "))
    within_both <- identical(spec$template, "factorial_within")
    ratio <- if (mixed_unequal_groups(spec)) group_ratio_vector(spec) else rep(1, a)
    return(c(
      sprintf("means <- matrix(%s, nrow = %d, byrow = TRUE) # cell means: %s", r_code(as.numeric(t(cells$means))), a, rows),
      sprintf("sds <- matrix(%s, nrow = %d, byrow = TRUE) # each cell's SD, in the same layout", r_code(as.numeric(t(cells$sds))), a),
      sprintf("r <- %s # correlation between any two of a person's scores%s", r_code(art_within_r(spec)), if (within_both) "" else " (one per group)"),
      if (!within_both) sprintf("group_ratio <- %s # each group's share of the sample", r_code(ratio)),
      sprintf("within_both <- %s # %s", r_code(within_both), if (within_both) "both factors within participants" else "the first factor between participants, the second within"),
      sprintf("type3 <- %s # %s", r_code(mixed_unequal_groups(spec)),
        if (mixed_unequal_groups(spec)) "unequal groups: a random intercept per person, Type III F tests" else "equal groups: the participants as an error term in aov()"),
      sprintf("term <- %s # the effect tested: %s", r_code(art_term(spec$target_test$effect)), anova_effect_name(spec)),
      shape
    ))
  }
  if (aligned_rank_test(spec)) {
    cells <- art_cells(spec)
    a <- nrow(cells$means)
    rows <- sprintf("one row per level of %s (%s), one column per level of %s (%s)",
      comment_text(v$A$label), paste(comment_text(unlist(v$A$levels)), collapse = ", "),
      comment_text(v$B$label), paste(comment_text(unlist(v$B$levels)), collapse = ", "))
    return(c(
      sprintf("means <- matrix(%s, nrow = %d, byrow = TRUE) # cell means: %s", r_code(as.numeric(t(cells$means))), a, rows),
      sprintf("sds <- matrix(%s, nrow = %d, byrow = TRUE) # each cell's SD, in the same layout", r_code(as.numeric(t(cells$sds))), a),
      sprintf("cell_ratio <- matrix(%s, nrow = %d, byrow = TRUE) # each cell's share of the sample", r_code(as.numeric(t(cells$n.ratios))), a),
      sprintf("term <- %s # the effect tested: %s", r_code(art_term(spec$target_test$effect)), anova_effect_name(spec)),
      shape
    ))
  }
  effect <- switch(
    spec$template,
    one_sample_t = sprintf(
      "d <- %s # Cohen's d: (expected mean of %s minus the fixed value) / SD", r_code(pop$d), comment_text(v$Y$label)
    ),
    paired_t = c(
      sprintf(
        "dz <- %s # d_z: mean of the differences (%s minus %s) / SD of the differences",
        r_code(pop$dz), lv("X", 2), lv("X", 1)
      ),
      if (yuen_test(spec)) sprintf("r <- %s # correlation between the two measurements", r_code(pop$r))
    ),
    independent_t = c(
      sprintf("d <- %s # Cohen's d: (mean of %s minus mean of %s) / SD", r_code(pop$d), lv("X", 2), lv("X", 1)),
      sprintf(
        "allocation_ratio <- %s # size of group 2 (%s) relative to group 1 (%s)",
        r_code(allocation_ratio(spec)), lv("X", 2), lv("X", 1)
      ),
      if (brunner_munzel_test(spec) || yuen_test(spec)) sprintf("sd_ratio <- %s # SD of group 2 over SD of group 1", r_code(pop$sd_ratio %||% 1))
    ),
    oneway_between = c(
      sprintf(
        "means <- %s / %s # group means (%s) in SD units: the means over the SD",
        r_code(as.numeric(unlist(pop$means))), r_code(pop$sd),
        paste(comment_text(unlist(v$A$levels)), collapse = ", ")
      ),
      if (jonckheere_test(spec)) group_ratio_line(spec)
    ),
    oneway_within = c(
      sprintf(
        "means <- %s / %s # condition means (%s) in SD units: the means over the SD",
        r_code(as.numeric(unlist(pop$means))), r_code(pop$sd),
        paste(comment_text(unlist(v$A$levels)), collapse = ", ")
      ),
      sprintf("r <- %s # correlation between any two conditions, within a participant", r_code(pop$r))
    )
  )
  pair_lines <- if (rank_pairs_test(spec)) {
    pair <- pairwise_levels(spec)
    names <- comment_text(unlist(v$A$levels)[pair])
    c(
      sprintf("test <- %s # %s", r_code(spec$target_test$method), rank_pair_test_words(spec$target_test$method)),
      sprintf("first <- %d; second <- %d # the pair powered: %s and %s, by their places among the levels", pair[1], pair[2], names[1], names[2]),
      sprintf("p_adjust <- %s # adjustment across all the pairs: %s", r_code(spec$target_test$p_adjust %||% "holm"),
        p_adjust_words(spec$target_test$p_adjust %||% "holm"))
    )
  }
  c(
    effect,
    if (yuen_test(spec)) sprintf("trim <- %s # the share trimmed from each end of each sample (%s)", r_code(yuen_trim(spec)), trim_words(spec)),
    pair_lines,
    shape
  )
}

# The score generators powerkit uses (score_shape_sampler(), and the
# parents in rank_test_inputs()).
rank_derived_lines <- function(spec) {
  draw <- c(
    "# Scores with mean 0 and SD 1 in the chosen shape.",
    "draw_scores <- function(n) {",
    "  switch(score_shape,",
    "    normal = rnorm(n),",
    "    skewed = (rchisq(n, df = 10) - 10) / sqrt(20), # standardised chi-square, 10 df (as in Spower's examples)",
    "    heavy_tailed = rt(n, df = 3) / sqrt(3) # t with 3 df, rescaled to SD 1",
    "  )",
    "}"
  )
  if (art_within(spec)) {
    return(c(draw, "",
      "# The experiment, as powerkit runs it: each score is the cell's mean plus",
      "# its SD times (sqrt(r) times the person's own level plus sqrt(1 - r) times",
      "# a deviation of the chosen shape), so any two of a person's scores",
      "# correlate r. In a mixed design the groups have n split by group_ratio,",
      "# and in each group in turn the people's levels are drawn, then the",
      "# deviations in each level of B in turn; with both factors within, the",
      "# levels of n people, then the deviations in each cell, row by row.",
      "# ARTool's art() aligns and ranks the scores for every effect, with the",
      "# participants as an error term (aov(), equal groups) or a random",
      "# intercept for each person (car's Anova(type = 3) with Kenward-Roger F",
      "# tests, unequal groups).",
      "p_art_within <- function(n, means, sds, r, group_ratio = 1, term, within_both = FALSE, type3 = FALSE) {",
      "  k <- nrow(means)",
      "  m <- ncol(means)",
      "  person_scores <- function(size, first_id, r, cells) {",
      "    level <- rnorm(size)",
      "    do.call(rbind, lapply(seq_len(nrow(cells)), function(i) {",
      "      a <- cells$a[i]",
      "      b <- cells$b[i]",
      "      data.frame(id = first_id + seq_len(size), A = a, B = b,",
      "        Y = means[a, b] + sds[a, b] * (sqrt(r) * level + sqrt(1 - r) * draw_scores(size)))",
      "    }))",
      "  }",
      "  data <- if (within_both) {",
      "    person_scores(n, 0, r[1], expand.grid(b = seq_len(m), a = seq_len(k)))",
      "  } else {",
      "    sizes <- as.integer(round(n * group_ratio / sum(group_ratio)))",
      "    first <- c(0, cumsum(sizes))",
      "    do.call(rbind, lapply(seq_len(k), function(a) {",
      "      person_scores(sizes[a], first[a], r[min(a, length(r))], data.frame(a = a, b = seq_len(m)))",
      "    }))",
      "  }",
      "  data$id <- factor(data$id)",
      "  data$A <- factor(data$A, levels = seq_len(k))",
      "  data$B <- factor(data$B, levels = seq_len(m))",
      "  if (type3) {",
      "    model <- ARTool::art(Y ~ A * B + (1 | id), data = data)",
      "    return(car::Anova(ARTool::artlm(model, term), type = 3, test.statistic = \"F\")[term, \"Pr(>F)\"])",
      "  }",
      "  model <- ARTool::art(Y ~ A * B + Error(id), data = data)",
      "  for (stratum in summary(ARTool::artlm(model, term))) {",
      "    table <- stratum[[1]]",
      "    at <- match(term, trimws(rownames(table)))",
      "    if (!is.na(at)) return(table[at, \"Pr(>F)\"])",
      "  }",
      "  NA",
      "}"
    ))
  }
  if (aligned_rank_test(spec)) {
    return(c(draw, "",
      "# The experiment, as powerkit runs it: n times its share in each cell,",
      "# each score the cell's mean plus its SD times a draw of the chosen shape,",
      "# the cells drawn row by row (the first level of A with each level of B in",
      "# turn, then the second level of A, ...). ARTool's art() aligns and ranks",
      "# the scores for every effect, artlm() gives the model for the effect",
      "# tested, and car's Anova() its Type III F test (the row anova() on",
      "# art()'s model reports).",
      "p_art <- function(n, means, sds, n.ratios, term) {",
      "  cells <- expand.grid(b = seq_len(ncol(means)), a = seq_len(nrow(means)))",
      "  data <- do.call(rbind, lapply(seq_len(nrow(cells)), function(i) {",
      "    a <- cells$a[i]",
      "    b <- cells$b[i]",
      "    data.frame(A = a, B = b, Y = means[a, b] + sds[a, b] * draw_scores(round(n * n.ratios[a, b])))",
      "  }))",
      "  data$A <- factor(data$A, levels = seq_len(nrow(means)))",
      "  data$B <- factor(data$B, levels = seq_len(ncol(means)))",
      "  model <- ARTool::art(Y ~ A * B, data = data)",
      "  car::Anova(ARTool::artlm(model, term), type = 3)[term, \"Pr(>F)\"]",
      "}"
    ))
  }
  rest <- switch(
    spec$template,
    one_sample_t = c(
      "shifted <- function(n, d) d + draw_scores(n) # scores shifted by d"
    ),
    paired_t = if (yuen_test(spec)) c(
      "# The experiment, as powerkit runs it: each measurement is the person's",
      "# own level (normal, variance r) plus a deviation in the chosen shape",
      "# (variance 1 - r), so both have SD 1 and correlate r; the second is",
      "# shifted by d_z times the SD of the differences, sqrt(2 * (1 - r)). The",
      "# levels are drawn first, then the first measurement's deviations, then",
      "# the second's. Then the p-value of WRS2's yuend(), Yuen's test of the",
      "# trimmed means of paired measurements. yuend()'s t is first minus",
      "# second, so \"less\" is the alternative in which the second is higher.",
      "p_yuend <- function(n, dz, r, trim, alternative = \"two.sided\") {",
      "  person <- sqrt(r) * rnorm(n)",
      "  first <- person + sqrt(1 - r) * draw_scores(n)",
      "  second <- dz * sqrt(2 * (1 - r)) + person + sqrt(1 - r) * draw_scores(n)",
      "  yuen_p(WRS2::yuend(first, second, tr = trim), alternative)",
      "}",
      yuen_p_lines()
    ) else c(
      "# The signed-rank test ranks the within-person differences, so the",
      "# differences are drawn directly: first minus second condition, shifted",
      "# by -d_z, against a second sample of 0.",
      "shifted <- function(n, d) d + draw_scores(n)",
      "zero <- function(n, d) rep(0, n)",
      "d_spower <- -dz"
    ),
    independent_t = if (yuen_test(spec)) c(
      "# The experiment, as powerkit runs it: group 1's scores and group 2's,",
      "# in the chosen shape, group 2's SD sd_ratio times group 1's (the two",
      "# scaled so that sqrt((SD1^2 + SD2^2) / 2) is 1) and its mean d higher;",
      "# then the p-value of WRS2's yuen(), Yuen's test of trimmed means.",
      "# yuen()'s difference is group 1 minus group 2, so \"less\" is the",
      "# alternative in which group 2 is higher.",
      "p_yuen <- function(n, n2_n1, d, sd_ratio, trim, alternative = \"two.sided\") {",
      "  sd1 <- sqrt(2 / (1 + sd_ratio^2))",
      "  first <- sd1 * draw_scores(n)",
      "  second <- d + sd_ratio * sd1 * draw_scores(round(n * n2_n1))",
      "  data <- data.frame(y = c(first, second), group = factor(rep(1:2, c(length(first), length(second)))))",
      "  yuen_p(WRS2::yuen(y ~ group, data = data, tr = trim), alternative)",
      "}",
      yuen_p_lines()
    ) else if (brunner_munzel_test(spec)) c(
      "# The experiment, as powerkit runs it: group 1's scores and group 2's,",
      "# in the chosen shape, group 2's SD sd_ratio times group 1's (the two",
      "# scaled so that sqrt((SD1^2 + SD2^2) / 2) is 1) and its mean d higher;",
      "# then the p-value of brunnermunzel's Brunner-Munzel test.",
      "# brunnermunzel.test(x, y) estimates P(X < Y): \"less\" is the",
      "# alternative in which group 2 tends to be higher.",
      "p_brunner_munzel <- function(n, n2_n1, d, sd_ratio, alternative = \"two.sided\") {",
      "  sd1 <- sqrt(2 / (1 + sd_ratio^2))",
      "  first <- sd1 * draw_scores(n)",
      "  second <- d + sd_ratio * sd1 * draw_scores(round(n * n2_n1))",
      "  brunnermunzel::brunnermunzel.test(first, second, alternative = alternative)$p.value",
      "}"
    ) else c(
      "shifted <- function(n, d) d + draw_scores(n) # group 1, shifted by d",
      "unshifted <- function(n, d) draw_scores(n) # group 2",
      "d_spower <- -d # Spower compares group 1 with group 2, so d (group 2 minus group 1) changes sign"
    ),
    oneway_between = c(
      "# Each group's scores: its mean plus scores in the chosen shape.",
      "gen_groups <- function(n, k, n.ratios, means, ...) {",
      "  lapply(seq_len(k), function(g) means[g] + draw_scores(n * n.ratios[g]))",
      "}",
      if (rank_pairs_test(spec)) rank_pairs_script_lines(spec),
      if (jonckheere_test(spec)) c(
        "# The experiment, as powerkit runs it: the groups in the order of their",
        "# levels, and the p-value of PMCMRplus's Jonckheere-Terpstra test (its",
        "# default: the normal approximation, no continuity correction; \"greater\"",
        "# is a rise across the groups). The scores and their groups go in as x and",
        "# g: given a list of groups, jonckheereTest() ignores `alternative`.",
        "p_jonckheere <- function(n, k, means, gen_fun, n.ratios = rep(1, k), alternative = \"two.sided\") {",
        "  groups <- gen_fun(n, k, n.ratios, means)",
        "  g <- factor(rep(seq_len(k), lengths(groups)))",
        "  unname(PMCMRplus::jonckheereTest(unlist(groups), g, alternative = alternative)$p.value)",
        "}"
      )
    ),
    oneway_within = if (rank_pairs_test(spec)) c(
      "# Each person's scores, as powerkit draws them: the condition's mean, the",
      "# person's own level (normal, variance r) and a deviation in the chosen",
      "# shape (variance 1 - r). The people's levels are drawn first, then each",
      "# condition's deviations in turn.",
      "condition_scores <- function(n, means, r) {",
      "  person <- sqrt(r) * rnorm(n)",
      "  matrix(vapply(seq_along(means), function(j) means[j] + person + sqrt(1 - r) * draw_scores(n), numeric(n)), nrow = n)",
      "}",
      rank_pairs_script_lines(spec)
    ) else c(
      "# The experiment, as powerkit runs it: each score is the condition's mean,",
      "# the person's own level (normal, variance r) and a deviation in the chosen",
      "# shape (variance 1 - r), so every score has SD 1 and two conditions",
      "# correlate r. The people's levels are drawn first, then each condition's",
      "# deviations in turn. Then the p-value of Friedman's test.",
      "p_friedman <- function(n, means, r) {",
      "  person <- sqrt(r) * rnorm(n)",
      "  y <- vapply(seq_along(means), function(j) means[j] + person + sqrt(1 - r) * draw_scores(n), numeric(n))",
      "  friedman.test(matrix(y, nrow = n))$p.value",
      "}"
    )
  )
  c(draw, "", rest)
}

# The experiment for pairwise rank comparisons, as powerkit runs it
# (p_rank_pairs() and rank_pair_p_values()).
rank_pairs_script_lines <- function(spec) {
  within <- identical(spec$template, "oneway_within")
  test_line <- switch(spec$target_test$method,
    mann_whitney = "  p <- p.adjust(apply(pairs, 2, function(ij) wilcox.test(groups[[ij[1]]], groups[[ij[2]]])$p.value), p_adjust)",
    wilcoxon_signed_rank = "  p <- p.adjust(apply(pairs, 2, function(ij) wilcox.test(y[, ij[1]], y[, ij[2]], paired = TRUE)$p.value), p_adjust)",
    dunn = c(
      "  g <- factor(rep(seq_along(groups), lengths(groups)))",
      "  p_all <- PMCMRplus::kwAllPairsDunnTest(unlist(groups), g, p.adjust.method = p_adjust)$p.value",
      "  p <- p_all[cbind(as.character(pairs[2, ]), as.character(pairs[1, ]))]"
    ),
    conover = c(
      "  # With any adjustment but \"single-step\", Conover's test uses the t distribution.",
      "  p_all <- PMCMRplus::frdAllPairsConoverTest(c(y), factor(rep(seq_len(ncol(y)), each = n)),",
      "    factor(rep(seq_len(n), ncol(y))), p.adjust.method = p_adjust)$p.value",
      "  p <- p_all[cbind(as.character(pairs[2, ]), as.character(pairs[1, ]))]"
    ))
  c(
    "# The experiment, as powerkit runs it: every pair is tested, the p-values are",
    "# adjusted together, and the chosen pair's adjusted p-value is returned.",
    if (within) "p_rank_pairs <- function(n, means, r, test, first, second, p_adjust) {" else
      "p_rank_pairs <- function(n, k, means, gen_fun, test, first, second, p_adjust) {",
    if (within) "  y <- condition_scores(n, means, r)" else "  groups <- gen_fun(n, k, rep(1, k), means)",
    "  pairs <- combn(length(means), 2)",
    test_line,
    "  unname(p[pairs[1, ] == first & pairs[2, ] == second])",
    "}"
  )
}

# The one-sided p-value of Yuen's test, as yuen_p_value() computes it.
yuen_p_lines <- function() {
  c(
    "# WRS2 reports a two-sided p-value; a one-sided one comes from t, given",
    "# the sign of the difference (yuen() reports |t|).",
    "yuen_p <- function(fit, alternative) {",
    "  if (alternative == \"two.sided\") return(fit$p.value)",
    "  t <- sign(fit$diff) * abs(fit$test)",
    "  pt(t, fit$df, lower.tail = alternative == \"less\")",
    "}"
  )
}

rank_experiment_lines <- function(spec, inputs, one_sided) {
  if (art_within(spec)) {
    within_both <- identical(spec$template, "factorial_within")
    args <- ensure_commas(c(
      "n = batch_n, # participants",
      "means = means, # cell means",
      "sds = sds, # cell SDs",
      "r = r,",
      if (!within_both) "group_ratio = group_ratio,",
      "term = term,",
      "within_both = within_both,",
      "type3 = type3"
    ))
    return(c(sprintf("%s(", inputs$experiment), paste0("  ", args), "),"))
  }
  if (aligned_rank_test(spec)) {
    args <- ensure_commas(c(
      "n = n_share, # one share of the total",
      "means = means, # cell means",
      "sds = sds, # cell SDs",
      "n.ratios = cell_ratio, # each cell's share",
      "term = term"
    ))
    return(c(sprintf("%s(", inputs$experiment), paste0("  ", args), "),"))
  }
  args <- switch(
    spec$template,
    one_sample_t = c(
      "n = batch_n, # sample size",
      "d = d, # Cohen's d",
      "type = \"one.sample\",",
      "parent1 = shifted"
    ),
    paired_t = if (yuen_test(spec)) c(
      "n = batch_n, # number of participants (pairs)",
      "dz = dz, # d_z (second minus first)",
      "r = r, # correlation between the measurements",
      "trim = trim"
    ) else c(
      "n = batch_n, # number of participants (pairs)",
      "d = d_spower, # -d_z (see above)",
      "type = \"paired\",",
      "parent1 = shifted,",
      "parent2 = zero"
    ),
    independent_t = if (brunner_munzel_test(spec) || yuen_test(spec)) c(
      "n = n_group1, # size of group 1",
      "n2_n1 = n2_n1, # size of group 2 relative to group 1",
      "d = d, # Cohen's d (group 2 minus group 1)",
      "sd_ratio = sd_ratio",
      if (yuen_test(spec)) "trim = trim"
    ) else c(
      "n = n_group1, # size of group 1",
      "d = d_spower, # -d (see above)",
      "type = \"two.sample\",",
      "n2_n1 = n2_n1, # size of group 2 relative to group 1",
      "parent1 = shifted,",
      "parent2 = unshifted"
    ),
    oneway_between = if (rank_pairs_test(spec)) c(
      "n = n_group, # size of each group",
      "k = length(means), # number of groups",
      "means = means, # group means in SD units",
      "gen_fun = gen_groups,",
      "test = test,",
      "first = first,",
      "second = second,",
      "p_adjust = p_adjust"
    ) else if (jonckheere_test(spec)) c(
      "n = n_share, # one share of the total",
      "k = length(means), # number of groups",
      "means = means, # group means in SD units",
      "gen_fun = gen_groups,",
      "n.ratios = group_ratio # each group's share"
    ) else c(
      "n = n_group, # size of each group",
      "k = length(means), # number of groups",
      "means = means, # group means in SD units",
      "gen_fun = gen_groups"
    ),
    oneway_within = c(
      "n = batch_n, # number of participants",
      "means = means, # condition means in SD units",
      "r = r",
      if (rank_pairs_test(spec)) c("test = test,", "first = first,", "second = second,", "p_adjust = p_adjust")
    )
  )
  if (one_sided) {
    args <- c(args, spower_alternative_line(spec, inputs))
  }
  args <- ensure_commas(args)
  c(sprintf("%s(", inputs$experiment), paste0("  ", args), "),")
}

# Superpower ----------------------------------------------------------------------

superpower_script <- function(spec, result) {
  inputs <- superpower_inputs(spec)
  p <- result$provenance
  call_description <- if (p$method == "exact") {
    "Superpower::ANOVA_exact()"
  } else if (!is.null(inputs$group_ratio)) {
    "Spower::Spower() with afex::aov_car(), on Superpower::ANOVA_design()'s means and covariances"
  } else {
    "Superpower::ANOVA_power()"
  }
  c(
    script_header(spec, result, "Superpower", call_description),
    "library(Superpower)",
    "",
    "# Inputs ----",
    superpower_script_inputs(spec, inputs),
    goal_inputs(spec, result),
    "",
    "# Superpower's design. ANOVA_design() draws random numbers, so powerkit",
    "# builds it under the run's seed.",
    "build_design <- function(n_total, means = mu) {",
    "  set.seed(seed)",
    "  ANOVA_design(",
    "    design = design_string,",
    if (!is.null(inputs$group_ratio)) {
      "    n = n_total / groups, # only the means and covariances are used: the groups are drawn at their own sizes below"
    } else if (is.null(inputs$cell_ratio)) {
      "    n = n_total / groups, # Superpower's n is per between-participants group"
    } else {
      "    n = n_total * cell_ratio / sum(cell_ratio), # Superpower's n for each cell: unequal cells"
    },
    "    mu = means,",
    "    sd = cell_sd,",
    "    r = r,",
    "    plot = FALSE",
    "  )",
    "}",
    "",
    if (p$method == "exact") {
      superpower_exact_sections(spec, result, inputs)
    } else if (!is.null(inputs$group_ratio)) {
      mixed_unequal_script_sections(spec, result, inputs)
    } else {
      c(
        "# One batch of simulated data sets: rejections and analysable data sets.",
        "# The design is built before ANOVA_power() is called, as in powerkit.",
        "run_batch <- function(batch_n, batch_replications, batch_seed) {",
        "  design <- build_design(batch_n)",
        "  result <- ANOVA_power(",
        "    design,",
        "    alpha_level = alpha,",
        if (spec$template %in% c("oneway_within", "mixed", "factorial_within")) "    correction = correction, # sphericity correction of the F test",
        if (!is.null(inputs$pairwise_row)) "    p_adjust = p_adjust, # adjusts the p-values of all the pairwise t-tests",
        "    nsims = batch_replications,",
        "    seed = batch_seed,",
        "    verbose = FALSE",
        "  )",
        if (is.null(inputs$pairwise_row)) {
          "  power <- result$main_results[paste0(\"anova_\", effect_row), \"power\"] / 100"
        } else {
          "  power <- result$pc_results[pairwise_row, \"power\"] / 100 # the chosen pair's t-test"
        },
        "  c(round(power * batch_replications), batch_replications)",
        "}",
        "",
        batch_section(result, "ANOVA_power()"),
        simulation_goal_section(spec, result, inputs$groups)
      )
    },
    comparison_section()
  )
}

mixed_group_ratio_line <- function(inputs) {
  if (!is.null(inputs$group_ratio)) sprintf(
    "group_ratio <- %s # relative group sizes, A's levels in order (Superpower takes equal groups only in a mixed design, so power is simulated with Spower and afex)",
    r_code(inputs$group_ratio)
  )
}

# A mixed design with unequal groups: each group's scores drawn from
# ANOVA_design()'s means and covariances at its own size, and the effect
# tested by afex::aov_car(), as p_mixed_anova() does.
mixed_unequal_script_sections <- function(spec, result, inputs) {
  c(
    "library(Spower)",
    "library(afex)",
    "",
    "# Each group's scores (A's level g: its n_g people, a score in every level",
    "# of B), drawn from the multivariate normal with that group's means and",
    "# covariances; people in different groups are independent.",
    "mixed_unequal_scores <- function(n_groups, mu, sigma, m) {",
    "  rows <- lapply(seq_along(n_groups), function(g) {",
    "    cells <- (g - 1) * m + seq_len(m)",
    "    y <- SimDesign::rmvnorm(n_groups[g], mu[cells], sigma[cells, cells, drop = FALSE])",
    "    data.frame(",
    "      subject = rep(sprintf(\"g%d_s%d\", g, seq_len(n_groups[g])), times = m),",
    "      a = factor(paste0(\"a\", g), levels = paste0(\"a\", seq_along(n_groups))),",
    "      b = factor(rep(paste0(\"b\", seq_len(m)), each = n_groups[g]), levels = paste0(\"b\", seq_len(m))),",
    "      y = as.vector(y)",
    "    )",
    "  })",
    "  do.call(rbind, rows)",
    "}",
    "",
    "# The experiment: the p-value of the effect from afex's ANOVA, Type III",
    "# sums of squares, with the sphericity correction asked for.",
    "p_mixed_anova <- function(n, group_ratio, mu, sigma, m, effect, correction = \"none\") {",
    "  n_groups <- as.integer(round(n * group_ratio / sum(group_ratio)))",
    "  data <- mixed_unequal_scores(n_groups, mu, sigma, m)",
    "  fit <- suppressMessages(aov_car(y ~ a * b + Error(subject / b), data = data, type = 3,",
    "    anova_table = list(correction = correction, es = \"none\")))",
    "  fit$anova_table[effect, \"Pr(>F)\"]",
    "}",
    "",
    "# One batch of simulated data sets: rejections and analysable data sets.",
    "run_batch <- function(batch_n, batch_replications, batch_seed) {",
    "  design <- build_design(groups * ceiling(batch_n / groups)) # only its means and covariances are used",
    "  mu_cells <- as.numeric(design$mu)",
    "  sigma <- unname(as.matrix(design$sigmatrix))",
    "  m <- length(mu_cells) / groups # levels of B",
    "  # Spower reads its experiment's arguments unevaluated, so each is a name.",
    "  set.seed(batch_seed)",
    "  result <- Spower(",
    "    p_mixed_anova(",
    "      n = batch_n, group_ratio = group_ratio, mu = mu_cells, sigma = sigma,",
    "      m = m, effect = effect_row,",
    sprintf("      correction = %s", r_code(inputs$correction %||% "none")),
    "    ),",
    "    sig.level = alpha, replications = batch_replications, parallel = FALSE, verbose = FALSE",
    "  )",
    "  c(round(result$power * batch_replications), batch_replications)",
    "}",
    "",
    batch_section(result, "Spower()"),
    simulation_goal_section(spec, result, cell_ratio_step(inputs$group_ratio))
  )
}

# Pairwise comparisons: the chosen pair's row of pc_results and the
# adjustment, or nothing.
superpower_pairwise_lines <- function(inputs) {
  if (is.null(inputs$pairwise_row)) {
    return(character())
  }
  c(
    sprintf("pairwise_row <- %s # Superpower's row of pc_results for the pair compared", r_code(inputs$pairwise_row)),
    sprintf("p_adjust <- %s # adjustment across all the pairwise comparisons (stats::p.adjust())", r_code(inputs$p_adjust))
  )
}

superpower_script_inputs <- function(spec, inputs) {
  v <- spec$variables
  factor_line <- function(role, letter) {
    lv <- comment_text(unlist(v[[role]]$levels))
    sprintf(
      "#   %s = %s: %s1 = %s, %s2 = %s", letter, comment_text(v[[role]]$label), letter, lv[1], letter, lv[2]
    )
  }
  if (spec$template == "oneway_between") {
    lv <- comment_text(unlist(v$A$levels))
    return(c(
      sprintf("# Superpower names the factor a and its levels a1 to a%d:", length(lv)),
      sprintf("#   a = %s: %s", comment_text(v$A$label), paste(sprintf("a%d = %s", seq_along(lv), lv), collapse = ", ")),
      sprintf("design_string <- %s # one between-participants factor with %d levels", r_code(inputs$design), length(lv)),
      sprintf("mu <- %s # mean of %s in each group, a1 to a%d", r_code(inputs$mu), comment_text(v$Y$label), length(lv)),
      sprintf("cell_sd <- %s # SD in every group", r_code(inputs$sd)),
      "r <- 0 # correlation between repeated measures (none in a between design)",
      sprintf("groups <- %s # groups: the total n is split equally across them", inputs$groups),
      "effect_row <- \"a\" # Superpower's row for the factor's main effect (the omnibus F test)",
      superpower_pairwise_lines(inputs)
    ))
  }
  if (spec$template == "oneway_within") {
    lv <- comment_text(unlist(v$A$levels))
    return(c(
      sprintf("# Superpower names the factor a and its levels a1 to a%d:", length(lv)),
      sprintf("#   a = %s: %s", comment_text(v$A$label), paste(sprintf("a%d = %s", seq_along(lv), lv), collapse = ", ")),
      sprintf("design_string <- %s # one within-participants factor with %d levels", r_code(inputs$design), length(lv)),
      sprintf("mu <- %s # mean of %s in each condition, a1 to a%d", r_code(inputs$mu), comment_text(v$Y$label), length(lv)),
      sprintf("cell_sd <- %s # %s", r_code(inputs$sd), if (length(inputs$sd) == 1) "SD in every condition" else sprintf("SD in each condition, a1 to a%d", length(lv))),
      sprintf("r <- %s # %s", r_code(inputs$r), if (length(inputs$r) == 1) {
        "correlation between any two conditions, within a participant"
      } else {
        "correlation between each pair of conditions: (a1, a2), (a1, a3), ..., (a2, a3), ..."
      }),
      sprintf("correction <- %s # sphericity correction of the F test (none, GG or HF)", r_code(inputs$correction)),
      "groups <- 1 # one group: everyone is in every condition",
      "effect_row <- \"a\" # Superpower's row for the factor's main effect (the omnibus F test)",
      superpower_pairwise_lines(inputs)
    ))
  }
  if (spec$template == "factorial_three") {
    level_line <- function(role, letter) {
      lv <- comment_text(unlist(v[[role]]$levels))
      sprintf("#   %s = %s (%s): %s", letter, comment_text(v[[role]]$label),
              if (identical(v[[role]]$type, "within_factor")) "within participants" else "between participants",
              paste(sprintf("%s%d = %s", letter, seq_along(lv), lv), collapse = ", "))
    }
    return(c(
      "# Superpower names the factors a, b and c and their levels a1, a2, ..., b1, ..., c1, ...:",
      level_line("A", "a"),
      level_line("B", "b"),
      level_line("C", "c"),
      sprintf("design_string <- %s # b: between participants, w: within", r_code(inputs$design)),
      sprintf(
        "mu <- %s # cell means of %s, in Superpower's order a1_b1_c1, a1_b1_c2, ..., a1_b2_c1, ...",
        r_code(inputs$mu), comment_text(v$Y$label)
      ),
      sprintf("cell_sd <- %s # SD in every cell", r_code(inputs$sd)),
      sprintf("r <- %s # %s", r_code(inputs$r), if (any(three_factor_within(spec))) {
        "correlation between any two cells, within a participant"
      } else {
        "no repeated measures: every cell is different people"
      }),
      sprintf("groups <- %s # %s", inputs$groups, if (inputs$groups == 1) {
        "one group: everyone is in every cell"
      } else {
        "between-participants groups: the total n is split equally across them"
      }),
      sprintf("effect_row <- %s # Superpower's row for the effect tested (\"a\", \"a:b\", \"a:b:c\", ...)", r_code(inputs$effect))
    ))
  }
  if (spec$template %in% c("mixed", "factorial_between", "factorial_within")) {
    level_line <- function(role, letter) {
      lv <- comment_text(unlist(v[[role]]$levels))
      sprintf("#   %s = %s: %s", letter, comment_text(v[[role]]$label),
              paste(sprintf("%s%d = %s", letter, seq_along(lv), lv), collapse = ", "))
    }
    k <- length(unlist(v$A$levels))
    m <- length(unlist(v$B$levels))
    return(c(
      "# Superpower names the factors a and b and their levels a1, a2, ..., b1, b2, ...:",
      level_line("A", "a"),
      level_line("B", "b"),
      sprintf("design_string <- %s # %s", r_code(inputs$design), switch(
        spec$template,
        mixed = sprintf("a between participants (%d levels), b within (%d levels)", k, m),
        factorial_between = sprintf("a (%d levels) and b (%d levels), both between participants", k, m),
        factorial_within = sprintf("a (%d levels) and b (%d levels), both within participants", k, m)
      )),
      sprintf(
        "mu <- %s # cell means of %s, in Superpower's order a1_b1, a1_b2, ..., a2_b1, ...",
        r_code(inputs$mu), comment_text(v$Y$label)
      ),
      sprintf("cell_sd <- %s # %s", r_code(inputs$sd), if (length(inputs$sd) == 1) "SD in every cell" else "SD of each cell, in the same order"),
      sprintf("r <- %s # %s", r_code(inputs$r), switch(
        spec$template,
        mixed = if (length(inputs$r) == 1) "correlation between any two levels of b, within a participant" else
          "correlations: the upper triangle of the cells' correlation matrix, row by row (0 between different groups)",
        factorial_between = "no repeated measures: every cell is different people",
        factorial_within = if (length(inputs$r) == 1) "correlation between any two cells, within a participant" else
          "correlation between each pair of cells: (a1_b1, a1_b2), (a1_b1, a1_b3), ..., (a1_b2, a1_b3), ..."
      )),
      if (spec$template != "factorial_between") sprintf(
        "correction <- %s # sphericity correction of the within-participants F tests (none, GG or HF)", r_code(inputs$correction)
      ),
      sprintf("groups <- %s # %s", inputs$groups, if (inputs$groups == 1) {
        "one group: everyone is in every cell"
      } else if (!is.null(inputs$group_ratio)) {
        "between-participants groups: the total n is split in the ratio below"
      } else {
        "between-participants groups: the total n is split equally across them"
      }),
      mixed_group_ratio_line(inputs),
      sprintf("effect_row <- %s # Superpower's row for the effect tested (\"a\", \"b\" or \"a:b\")", r_code(inputs$effect))
    ))
  }
  between <- spec$template == "2x2_between"
  c(
    "# Superpower names the factors a and b and their levels a1, a2, b1, b2:",
    factor_line("A", "a"),
    factor_line("B", "b"),
    sprintf(
      "design_string <- %s # %s",
      r_code(inputs$design),
      if (between) "two between-participants factors" else "a between participants, b within"
    ),
    sprintf(
      "mu <- %s # cell means of %s, in Superpower's order a1_b1, a1_b2, a2_b1, a2_b2",
      r_code(inputs$mu), comment_text(v$Y$label)
    ),
    sprintf(
      "cell_sd <- %s # %s", r_code(inputs$sd),
      if (length(inputs$sd) == 1) "SD in every cell" else "SD of each cell, in the same order"
    ),
    sprintf(
      "r <- %s # %s", r_code(inputs$r),
      if (between) "correlation between repeated measures (none in a between design)" else if (length(inputs$r) == 1)
        "correlation between the two measurements of b" else
        "correlations: the upper triangle of the cells' correlation matrix, row by row (one per group, 0 between groups)"
    ),
    sprintf(
      "groups <- %s # between-participants groups: %s", inputs$groups,
      if (is.null(inputs$cell_ratio) && is.null(inputs$group_ratio)) "the total n is split equally across them" else "the total n is split in the ratio below"
    ),
    if (!is.null(inputs$cell_ratio)) sprintf(
      "cell_ratio <- %s # relative cell sizes, in the same order (ANOVA_exact() takes equal cells only, so power is simulated)",
      r_code(inputs$cell_ratio)
    ),
    mixed_group_ratio_line(inputs),
    sprintf(
      "effect_row <- %s # Superpower's row for the effect tested (\"a\", \"b\" or \"a:b\")", r_code(inputs$effect)
    )
  )
}

superpower_exact_sections <- function(spec, result, inputs) {
  exact <- c(
    "# Exact power for the effect tested, and Superpower's Cohen's f.",
    "# ANOVA_exact() also draws random numbers (its results vary around the",
    "# 15th decimal place), so powerkit runs it under the run's seed too.",
    if (spec$template == "2x2_mixed") {
      c(
        "# powerkit uses ANOVA_exact() rather than ANOVA_exact2() for mixed",
        "# designs: it reproduces the published values in Superpower's vignette (powerkit's Departure 2)."
      )
    },
    "exact_result <- function(n_total, means = mu) {",
    "  design <- build_design(n_total, means)",
    "  set.seed(seed)",
    if (spec$template %in% c("oneway_within", "mixed", "factorial_within")) {
      "  result <- ANOVA_exact(design, alpha_level = alpha, correction = correction, verbose = FALSE)"
    } else {
      "  result <- ANOVA_exact(design, alpha_level = alpha, verbose = FALSE)"
    },
    "  row <- result$main_results[effect_row, ]",
    "  list(power = row$power / 100, cohen_f = row$cohen_f)",
    "}",
    "exact_power <- function(n_total, means = mu) exact_result(n_total, means)$power",
    ""
  )
  goal <- switch(
    spec$goal$type,
    power = c(
      "# Power at n_total ----",
      "power <- exact_power(n_total)",
      "cat(sprintf(\"Power with n = %s: %.4f\\n\", n_total, power))",
      "",
      "reproduced <- list(power = power)",
      sprintf("powerkit_result <- list(power = %s)", r_code(result$curve$power)),
      ""
    ),
    sample_size = c(
      "# Required n ----",
      "# Exact power at the required n that powerkit found and at three valid",
      sprintf(
        "# sizes either side (valid sizes are multiples of %s). Power rises with n,", inputs$groups
      ),
      "# so the required n is the first of these that reaches the target power:",
      "# the size before it doesn't.",
      sprintf("sizes <- %s", r_code(result$curve$n)),
      "power <- vapply(sizes, exact_power, numeric(1))",
      "n_required <- sizes[which(power >= target_power)[1]]",
      "print(data.frame(n = sizes, power = power))",
      "cat(sprintf(\"Required n: %s\\n\", n_required))",
      "",
      "reproduced <- list(n = n_required, power = power)",
      sprintf(
        "powerkit_result <- list(n = %s, power = %s)",
        r_code(result$n_required$n), r_code(result$curve$power)
      ),
      ""
    ),
    sensitivity = superpower_sensitivity_section(spec, result)
  )
  c(exact, goal)
}

superpower_sensitivity_section <- function(spec, result) {
  s <- result$sensitivity
  contrast <- switch(
    spec$target_test$effect,
    main_effect_A = "mean(means[1, ]) - mean(means[2, ])",
    main_effect_B = "mean(means[, 1]) - mean(means[, 2])",
    interaction = "(means[1, 1] - means[1, 2]) - (means[2, 1] - means[2, 2])"
  )
  c(
    "# Smallest detectable effect ----",
    "# powerkit keeps the shape of your pattern of means and scales its size",
    "# (each cell mean's distance from the grand mean) until the effect tested",
    "# reaches the target power at n_total. Scale 1 is the pattern as given;",
    "# scale 0 makes all means equal.",
    "grand_mean <- mean(mu)",
    "means_at <- function(scale) grand_mean + scale * (mu - grand_mean)",
    "power_at <- function(scale) exact_power(n_total, means_at(scale))",
    "upper <- 1",
    "while (power_at(upper) < target_power) upper <- upper * 2",
    "scale <- uniroot(function(k) power_at(k) - target_power, lower = 0, upper = upper, tol = 1e-10)$root",
    "at_scale <- exact_result(n_total, means_at(scale))",
    "means <- matrix(means_at(scale), nrow = 2, byrow = TRUE) # rows: a1, a2; columns: b1, b2",
    sprintf("effect <- %s # %s", contrast, comment_text(s$effect_description)),
    "print(means)",
    "cat(sprintf(\"Smallest detectable effect: %.4g (Cohen's f = %.3f, power %.4f)\\n\",",
    "  effect, at_scale$cohen_f, at_scale$power))",
    "",
    "reproduced <- list(scale = scale, effect = effect, cohen_f = at_scale$cohen_f, power = at_scale$power)",
    "powerkit_result <- list(",
    sprintf("  scale = %s, effect = %s,", r_code(s$scale), r_code(s$effect)),
    sprintf("  cohen_f = %s, power = %s", r_code(s$cohen_f), r_code(s$power)),
    ")",
    ""
  )
}

# InteractionPoweR -----------------------------------------------------------------

interactionpower_script <- function(spec, result) {
  if (identical(spec$template, "three_way")) {
    return(interactionpower_3way_script(spec, result))
  }
  inputs <- interactionpower_inputs(spec)
  v <- spec$variables
  label <- function(role) comment_text(v[[role]]$label)
  c(
    script_header(spec, result, "InteractionPoweR", paste0(result$provenance$backend_function, "()")),
    "library(InteractionPoweR)",
    "",
    "# Inputs ----",
    sprintf("# InteractionPoweR's x1 is X (%s), x2 is W (%s, the moderator), y is Y (%s);", label("X"), label("W"), label("Y")),
    "# x1x2 is their product. Correlations are among the true scores.",
    sprintf("r_x1_y <- %s # X with Y", r_code(inputs$r.x1.y)),
    sprintf("r_x2_y <- %s # W with Y", r_code(inputs$r.x2.y)),
    sprintf("r_x1x2_y <- %s # the interaction XW with Y", r_code(inputs$r.x1x2.y)),
    sprintf("r_x1_x2 <- %s # X with W", r_code(inputs$r.x1.x2)),
    sprintf("rel_x1 <- %s # reliability of X (1 = no measurement error)", r_code(inputs$rel.x1)),
    sprintf("rel_x2 <- %s # reliability of W", r_code(inputs$rel.x2)),
    sprintf("rel_y <- %s # reliability of Y", r_code(inputs$rel.y)),
    if (inputs$k.x1 > 0 || inputs$k.x2 > 0) c(
      sprintf("k_x1 <- %s # %s", inputs$k.x1, if (inputs$k.x1 > 0) "X is yes/no: two levels, split 50/50" else "X is a score"),
      sprintf("k_x2 <- %s # %s", inputs$k.x2, if (inputs$k.x2 > 0) "W is yes/no: two levels, split 50/50" else "W is a score"),
      "# With a yes/no variable, its correlations are those of the observed 0/1",
      "# data (point-biserial with Y): adjust.correlations = TRUE, the default."
    ),
    goal_inputs(spec, result),
    "",
    if (spec$goal$type == "sensitivity" && !any(interaction_binary(spec))) {
      interactionpower_sensitivity_section(result)
    } else {
      interactionpower_simulation_lines(spec, result)
    }
  )
}

# Three-way interactions: InteractionPoweR's analytic
# power_interaction_3way_r2(), called with the spec's values.
interactionpower_3way_script <- function(spec, result) {
  inputs <- interactionpower_3way_inputs(spec)
  label <- function(role) comment_text(spec$variables[[role]]$label %||% role)
  line <- function(name, value, comment) sprintf("%s <- %s # %s", name, r_code(value), comment)
  c(
    script_header(spec, result, "InteractionPoweR", "InteractionPoweR::power_interaction_3way_r2()"),
    "library(InteractionPoweR)",
    "",
    "# Inputs ----",
    sprintf(
      "# InteractionPoweR's x1 is X (%s), x2 is W (%s), x3 is Z (%s), y is Y (%s).",
      label("X"), label("W"), label("Z"), label("Y")
    ),
    "# Correlations are among the true scores; the three-way effect is the",
    "# standardised regression coefficient of the product x1x2x3.",
    line("b_x1x2x3", inputs$b.x1x2x3, "the three-way interaction: the coefficient of XWZ, the product of standardised X, W and Z"),
    line("r_x1_y", inputs$r.x1.y, "X with Y"),
    line("r_x2_y", inputs$r.x2.y, "W with Y"),
    line("r_x3_y", inputs$r.x3.y, "Z with Y"),
    line("r_x1x2_y", inputs$r.x1x2.y, "the product XW with Y"),
    line("r_x1x3_y", inputs$r.x1x3.y, "the product XZ with Y"),
    line("r_x2x3_y", inputs$r.x2x3.y, "the product WZ with Y"),
    line("r_x1_x2", inputs$r.x1.x2, "X with W"),
    line("r_x1_x3", inputs$r.x1.x3, "X with Z"),
    line("r_x2_x3", inputs$r.x2.x3, "W with Z"),
    line("rel_x1", inputs$rel.x1, "reliability of X (1 = no measurement error)"),
    line("rel_x2", inputs$rel.x2, "reliability of W"),
    line("rel_x3", inputs$rel.x3, "reliability of Z"),
    line("rel_y", inputs$rel.y, "reliability of Y"),
    goal_inputs(spec, result),
    "",
    "# Power of the test of the three-way coefficient at a total sample size:",
    "# InteractionPoweR's analytic formula (the change in R-squared when XWZ is",
    "# added to the model with every lower-order term).",
    "power_at <- function(n_total) {",
    "  power_interaction_3way_r2(",
    "    N = n_total, b.x1x2x3 = b_x1x2x3,",
    "    r.x1.y = r_x1_y, r.x2.y = r_x2_y, r.x3.y = r_x3_y,",
    "    r.x1x2.y = r_x1x2_y, r.x1x3.y = r_x1x3_y, r.x2x3.y = r_x2x3_y,",
    "    r.x1.x2 = r_x1_x2, r.x1.x3 = r_x1_x3, r.x2.x3 = r_x2_x3,",
    "    rel.x1 = rel_x1, rel.x2 = rel_x2, rel.x3 = rel_x3, rel.y = rel_y, alpha = alpha",
    "  )$pwr[1]",
    "}",
    "",
    pwr_goal_section(spec, result),
    comparison_section()
  )
}

# The smallest detectable interaction: the search powerkit ran, with
# InteractionPoweR's fixed-model power_interaction_r2().
interactionpower_sensitivity_section <- function(result) {
  s <- result$sensitivity
  c(
    "# Smallest detectable interaction ----",
    "# Keep the other correlations and the reliabilities, and move the",
    "# interaction's correlation with Y away from 0 (in the direction you gave;",
    "# positive if you gave none) until power reaches the target. This uses",
    "# InteractionPoweR's fixed-model formula, power_interaction_r2(), which",
    "# gives slightly higher power than simulation (powerkit's conventions,",
    "# Known difference 1), so the effect is slightly smaller than simulation",
    "# would give.",
    "direction <- if (r_x1x2_y < 0) -1 else 1",
    "power_with_r <- function(r) {",
    "  tryCatch(power_interaction_r2(",
    "    N = n_total, r.x1.y = r_x1_y, r.x2.y = r_x2_y, r.x1x2.y = direction * r, r.x1.x2 = r_x1_x2,",
    "    rel.x1 = rel_x1, rel.x2 = rel_x2, rel.y = rel_y, alpha = alpha",
    "  )$pwr[1], error = function(e) NA_real_) # NA: correlations impossible together",
    "}",
    "lower <- 0",
    "upper <- NA",
    "for (r in seq(0.01, 0.99, by = 0.01)) {",
    "  p <- power_with_r(r)",
    "  if (is.na(p)) break",
    "  if (p >= target_power) {",
    "    upper <- r",
    "    break",
    "  }",
    "  lower <- r",
    "}",
    "r <- uniroot(function(r) power_with_r(r) - target_power, lower = lower, upper = upper, tol = 1e-10)$root",
    "effect <- direction * r",
    "power <- power_with_r(r)",
    "cat(sprintf(\"Smallest detectable correlation of the interaction with Y: %.4g (power %.4f)\\n\", effect, power))",
    "",
    "reproduced <- list(effect = effect, power = power)",
    sprintf("powerkit_result <- list(effect = %s, power = %s)", r_code(s$effect), r_code(s$power)),
    "",
    comparison_section()
  )
}

interactionpower_simulation_lines <- function(spec, result) {
  c(
    "# One batch of simulated data sets: rejections and analysable data sets.",
    "# Each data set is analysed with lm(y ~ x1 + x2 + x1x2), testing the",
    "# product of the observed X and W. powerkit reports this simulated power;",
    "# fixed-model calculations such as InteractionPoweR's power_interaction_r2()",
    "# give slightly higher power (powerkit's conventions, Known difference 1).",
    "run_batch <- function(batch_n, batch_replications, batch_seed) {",
    "  set.seed(batch_seed) # power_interaction() has no seed argument; on one core it uses R's generator",
    "  result <- power_interaction(",
    "    n.iter = batch_replications, # simulated data sets",
    "    N = batch_n, # sample size",
    "    r.x1.y = r_x1_y,",
    "    r.x2.y = r_x2_y,",
    "    r.x1x2.y = r_x1x2_y,",
    "    r.x1.x2 = r_x1_x2,",
    "    rel.x1 = rel_x1,",
    "    rel.x2 = rel_x2,",
    "    rel.y = rel_y,",
    if (spec$variables$X$type == "binary" || spec$variables$W$type == "binary") "    k.x1 = k_x1, k.x2 = k_x2,",
    "    alpha = alpha",
    "  )",
    "  c(round(result$pwr[1] * batch_replications), batch_replications)",
    "}",
    "",
    batch_section(result, "power_interaction()"),
    simulation_goal_section(spec, result, 1),
    comparison_section()
  )
}

# power4mome --------------------------------------------------------------------------

power4mome_script <- function(spec, result) {
  inputs <- power4mome_inputs(spec)
  args <- inputs$test_args
  monte_carlo <- inputs$ci_type == "mc"
  roles <- c("x", "m", "y", "w")
  roles <- roles[roles %in% names(args)]
  role_lines <- vapply(roles, function(r) sprintf("%s = %s,", r, r_code(args[[r]])), character(1))
  difference <- identical(inputs$test_name, "test_cond_indirect_diff")
  # The direct Monte Carlo interval (fast-mediation-test.R) for a lavaan fit;
  # bootstrap intervals and OLS fits use the original test.
  fast_kind <- switch(inputs$test_name, test_indirect_effect = "indirect", test_index_of_mome = "index",
    test_cond_indirect_diff = "difference", NULL)
  fast <- monte_carlo && !identical(inputs$fit_function, "lm") && !is.null(fast_kind)
  original_name <- inputs$test_name
  tested <- if (difference) {
    sprintf("# the indirect effect at W = %s minus that at W = %s", format(args$w_to), format(args$w_from))
  } else if (spec$design == "mediation") {
    sprintf("# the indirect effect tested: %s", spec$target_test$path)
  } else if (!is.null(spec$target_test$path)) {
    sprintf("# the index of moderated mediation through %s", modmed_mediator(spec))
  } else {
    "# the index of moderated mediation"
  }
  c(
    script_header(spec, result, "power4mome", result$provenance$backend_function),
    "library(power4mome)",
    "",
    "# Inputs ----",
    r_multiline_string(
      "model", strsplit(inputs$model, "\n", fixed = TRUE)[[1]],
      c(
        "# The model fitted to each data set, in lavaan syntax.",
        if (spec$design == "moderated_mediation") {
          "# A product such as X:W is the interaction of X and W."
        },
        if (identical(inputs$fit_function, "lm")) c(
          "# Each equation is fitted by ordinary least squares through lmhelprs.",
          "# Whole independent observations are resampled; intervals are percentile bootstrap.",
          "# This is PROCESS-style planning, not a call to PROCESS or a match to all its options."
        ) else c(
          "# power4mome fits it with lavaan (maximum likelihood). PROCESS uses OLS,",
          "# which gives the same estimates and slightly larger standard errors",
          "# (powerkit's Departure 6)."
        ),
        if (any(grepl("~~", strsplit(inputs$model, "\n", fixed = TRUE)[[1]]))) {
          c(
            "# The mediators' residuals are free to correlate, as in PROCESS",
            "# (powerkit's Departure 7)."
          )
        }
      )
    ),
    r_multiline_string(
      "pop_es", strsplit(inputs$pop_es, "\n", fixed = TRUE)[[1]],
      c(
        "# Population values, \"outcome ~ predictor: value\", all standardised.",
        power4mome_covariance_comment(spec)
      )
    ),
    if (!is.null(inputs$fit_model)) r_multiline_string(
      "fit_model", strsplit(inputs$fit_model, "\n", fixed = TRUE)[[1]],
      if (identical(inputs$fit_function, "lm")) "# Regression equations for OLS; covariance lines belong to population generation only." else
      c("# The model fitted to each data set, given explicitly: power4mome's own adds",
        "# a residual covariance of M with W, which can't be estimated when W also",
        "# predicts M, so it is left out here.")
    ),
    if (difference) c(
      "",
      "# The test: the difference between the conditional indirect effects at two",
      "# values of W, from manymome (power4mome has no test for it). This is",
      "# powerkit's function, in the shape power4mome's own test functions take.",
      sprintf("test_cond_indirect_diff <- %s", paste(deparse(test_cond_indirect_diff, width.cutoff = 100L), collapse = "\n")),
      ""
    ),
    if (fast) c(
      "",
      "# A faster way to compute the same Monte Carlo interval. manymome, which",
      "# power4mome's test uses, formats labels for every one of the draws, which",
      "# takes most of the run time. These functions take the same draws, multiply",
      "# each path's coefficient (at the moderator's value) along the path, and",
      "# take the same percentile interval (boot::boot.ci(type = \"perc\")), so every",
      "# simulated study gets the same interval and decision, several times faster.",
      "# To use power4mome's own test instead, set test_fun_used below to",
      sprintf("# %s.", original_name),
      sprintf("mc_path_effect <- %s", paste(deparse(mc_path_effect, width.cutoff = 100L), collapse = "\n")),
      sprintf("mc_statistic <- %s", paste(deparse(mc_statistic, width.cutoff = 100L), collapse = "\n")),
      sprintf("fast_mediation_test <- %s", paste(deparse(fast_mediation_test, width.cutoff = 100L), collapse = "\n")),
      sprintf("test_fun_used <- fast_mediation_test(%s, %s)", r_code(fast_kind), original_name),
      ""
    ),
    sprintf(
      "ci_draws <- %s # %s per confidence interval (power4mome's R)",
      r_code(inputs$ci_draws), if (monte_carlo) "Monte Carlo draws" else "bootstrap resamples"
    ),
    goal_inputs(spec, result),
    "",
    "# Boos and Zhang's (2000) method off: powerkit always tests with the",
    "# confidence interval (powerkit's Departure 8). power4mome 0.2.1's test",
    "# functions don't read this option, so test_method = \"ci\" below asks for",
    "# the CI rule explicitly; power4mome's summaries do read it.",
    "options(power4mome.bz = FALSE)",
    "",
    "# One batch of simulated data sets: rejections and analysable data sets.",
    "run_batch <- function(batch_n, batch_replications, batch_seed) {",
    "  # iseed sets the simulated data sets. set.seed() as well, because for a",
    "  # model with a product term power4test() first standardises the",
    "  # population by Monte Carlo, using R's generator as it finds it.",
    "  set.seed(batch_seed)",
    "  result <- power4test(",
    "    nrep = as.integer(batch_replications), # simulated data sets",
    "    model = model,",
    "    pop_es = pop_es,",
    if (isFALSE(inputs$standardized)) "    standardized = FALSE, # residual variances are supplied explicitly",
    "    n = batch_n, # sample size",
    if (!is.null(inputs$x_prob) || !is.null(inputs$w_prob)) sprintf(
      "    x_fun = list(%s), # yes/no: %s, rescaled to mean 0 and SD 1",
      paste(c(if (!is.null(inputs$x_prob)) sprintf("X = list(rbinary_rs, p1 = %s)", r_code(inputs$x_prob)),
        if (!is.null(inputs$w_prob)) sprintf("W = list(rbinary_rs, p1 = %s)", r_code(inputs$w_prob))), collapse = ", "),
      paste(c(if (!is.null(inputs$x_prob)) sprintf("%s of X in its second level", r_code(inputs$x_prob)),
        if (!is.null(inputs$w_prob)) sprintf("%s of W in its second level", r_code(inputs$w_prob))), collapse = " and ")
    ),
    if (!is.null(inputs$fit_model)) {
      if (identical(inputs$fit_function, "lm")) "    fit_model_args = list(model = fit_model, fit_function = \"lm\"),"
      else "    fit_model_args = list(model = fit_model),"
    },
    "    R = ci_draws,",
    sprintf(
      "    ci_type = %s, # %s", r_code(inputs$ci_type),
      if (monte_carlo) "Monte Carlo confidence intervals" else "percentile bootstrap confidence intervals"
    ),
    if (fast) "    test_fun = test_fun_used, # the faster test above (same results)" else sprintf("    test_fun = %s,", inputs$test_name),
    "    test_args = list(",
    paste0("      ", role_lines[1], " ", tested),
    if (length(role_lines) > 1) paste0("      ", role_lines[-1]),
    if (difference) sprintf("      w_from = %s, w_to = %s, # the two values of W (in SDs)", r_code(args$w_from), r_code(args$w_to)),
    sprintf("      mc_ci = %s,", r_code(args$mc_ci)),
    sprintf("      boot_ci = %s,", r_code(args$boot_ci)),
    "      level = 1 - alpha, # confidence level",
    "      test_method = \"ci\" # significant if the confidence interval excludes 0",
    "    ),",
    "    iseed = batch_seed,",
    "    parallel = FALSE,",
    "    progress = FALSE",
    "  )",
    "  rates <- rejection_rates(result)",
    "  # power4mome drops data sets whose model can't be fitted.",
    "  valid <- round(rates$pvalid[1] * batch_replications)",
    "  successful <- if (valid == 0) 0 else round(rates$reject[1] * valid)",
    "  c(successful, valid)",
    "}",
    "",
    batch_section(result, "power4test()"),
    simulation_goal_section(spec, result, 1),
    comparison_section()
  )
}

power4mome_covariance_comment <- function(spec) {
  model <- path_model(spec)
  if (spec$design == "mediation" && !isTRUE(model$serial) && length(model$mediators) > 1) {
    return(c(
      "# Between two mediators, \"~~\" is their residual covariance: each",
      "# residual correlation you gave, times the two residual SDs, sqrt(1 - R^2)."
    ))
  }
  if (spec$design == "moderated_mediation") {
    return("# \"X ~~ W\" is the correlation of X and W.")
  }
  character()
}

# The test of a clustered design, in words: the t test for a score, or the
# z test of the log odds ratio for a yes/no outcome.
cluster_test_words <- function(spec, score_words) {
  if (identical(spec$population$metric, "proportion")) {
    "yes/no outcome, z test of the log odds ratio (mixed-effects logistic model)"
  } else {
    score_words
  }
}

logistic_factorial_effect_words <- function(spec) {
  switch(
    spec$target_test$effect,
    main_effect_A = sprintf("the main effect of %s", comment_text(spec$variables$A$label)),
    main_effect_B = sprintf("the main effect of %s", comment_text(spec$variables$B$label)),
    interaction = "the interaction"
  )
}

# simr ----------------------------------------------------------------------------

# Participants responding to many items in two conditions (E33): simr's
# powerSim() on the model makeLmer() builds, testing the condition with
# lmerTest's Satterthwaite t test.
simr_script <- function(spec, result) {
  inputs <- simr_inputs(spec)
  pop <- spec$population
  v <- spec$variables
  levels <- comment_text(unlist(v$X$levels))
  item_slope <- length(inputs$VarCorr$item) > 1
  c(
    script_header(spec, result, "simr", sprintf("simr::powerSim() with fixed(\"cond\", \"%s\")", inputs$method)),
    "library(simr)",
    if (inputs$binary) "# A yes/no outcome: a logistic mixed model (glmer), every SD on the log-odds scale." else
      simr_test_comment(inputs$method),
    "",
    "# Inputs ----",
    sprintf("# The outcome, %s, in its own units; cond is %s coded -0.5 (%s) and 0.5 (%s),", comment_text(v$Y$label), comment_text(v$X$label), levels[1], levels[2]),
    "# so its coefficient is the difference between the conditions.",
    if (inputs$binary) {
      sprintf("probabilities <- %s # the chance of 'yes' in %s and in %s, for a typical participant and item",
        r_code(as.numeric(unlist(pop$probabilities))), levels[1], levels[2])
    } else {
      sprintf("difference <- %s # mean in %s minus mean in %s", r_code(pop$difference), levels[2], levels[1])
    },
    sprintf("sd_participant <- %s # SD of participants' intercepts", r_code(pop$sd_participant)),
    if (!inputs$participants_between) c(
      sprintf("sd_participant_slope <- %s # SD of participants' condition slopes", r_code(pop$sd_participant_slope)),
      sprintf("r_participant <- %s # correlation of participants' intercepts and slopes", r_code(pop$r_participant %||% 0))
    ),
    sprintf("sd_item <- %s # SD of items' intercepts", r_code(pop$sd_item)),
    if (item_slope) sprintf("sd_item_slope <- %s # SD of items' condition slopes", r_code(pop$sd_item_slope)),
    if (!inputs$binary) sprintf("sd_residual <- %s # residual SD", r_code(pop$sd_residual)),
    if (isTRUE(inputs$vary_items)) {
      c(sprintf("participants <- %s # the participants, fixed: the sample size below is the number of items", r_code(pop$participants)),
        "items <- NA # set for each number of items tried")
    } else sprintf("items <- %s # number of items", r_code(pop$items)),
    sprintf("item_design <- %s # %s", r_code(if (inputs$within) "within" else "between"),
      if (inputs$within) "every item in both conditions" else "each item in one condition: the first half in the first"),
    sprintf("participant_design <- %s # %s", r_code(if (inputs$participants_between) "between" else "within"),
      if (inputs$participants_between) "each participant in one condition: the first half in the first" else "every participant in both conditions"),
    goal_inputs(spec, result),
    "",
    "# One data set's design: with the conditions within participants, every",
    "# participant responds to every item; between participants, each responds",
    "# to every item (items within) or to their own condition's half (between).",
    "design_for <- function(n_participants) {",
    "  if (participant_design == \"between\") {",
    "    data <- expand.grid(participant = seq_len(n_participants), item = seq_len(items))",
    "    data$cond <- ifelse(data$participant <= n_participants / 2, -0.5, 0.5)",
    "    if (item_design == \"between\") data <- data[(data$item <= items / 2) == (data$cond < 0), ]",
    "  } else if (item_design == \"within\") {",
    "    data <- expand.grid(participant = seq_len(n_participants), item = seq_len(items), cond = c(-0.5, 0.5))",
    "  } else {",
    "    data <- expand.grid(participant = seq_len(n_participants), item = seq_len(items))",
    "    data$cond <- ifelse(data$item <= items / 2, -0.5, 0.5)",
    "  }",
    "  data$participant <- factor(data$participant)",
    "  data$item <- factor(data$item)",
    "  data",
    "}",
    "",
    "# The population model: fixed effects, random-effect variances and residual SD.",
    "model_for <- function(n_participants) {",
    if (inputs$participants_between) {
      "  participant <- sd_participant^2"
    } else {
      c("  participant <- matrix(c(sd_participant^2, r_participant * sd_participant * sd_participant_slope,",
        "    r_participant * sd_participant * sd_participant_slope, sd_participant_slope^2), nrow = 2)")
    },
    if (inputs$binary) {
      c(sprintf("  makeGlmer(%s, family = \"binomial\",", deparse1(inputs$formula)),
        "    fixef = c(mean(qlogis(probabilities)), diff(qlogis(probabilities))),",
        sprintf("    VarCorr = list(participant = participant, item = %s),", if (item_slope) "diag(c(sd_item^2, sd_item_slope^2))" else "sd_item^2"),
        "    data = design_for(n_participants))")
    } else {
      c(sprintf("  makeLmer(%s,", deparse1(inputs$formula)),
        "    fixef = c(0, difference),",
        sprintf("    VarCorr = list(participant = participant, item = %s),", if (item_slope) "diag(c(sd_item^2, sd_item_slope^2))" else "sd_item^2"),
        "    sigma = sd_residual, data = design_for(n_participants))")
    },
    "}",
    "",
    if (isTRUE(inputs$vary_items)) c(
      "# The sample size searched is the number of items, with the participants fixed.",
      "model_for_participants <- model_for",
      "model_for <- function(n_items) {",
      "  items <<- n_items",
      "  model_for_participants(participants)",
      "}",
      ""
    ),
    "# One batch of simulated data sets: significant results and data sets.",
    "# simr counts a data set whose fit or test fails as not significant.",
    if (!inputs$binary) c(
      "# powerkit tests with Satterthwaite's t test (\"sa\"), not simr's default",
      "# \"z\", an asymptotic approximation (powerkit's Departure 16)."
    ),
    "run_batch <- function(batch_n, batch_replications, batch_seed) {",
    sprintf("  result <- powerSim(model_for(batch_n), test = fixed(\"cond\", \"%s\"),", inputs$method),
    "    nsim = batch_replications, alpha = alpha, seed = batch_seed, progress = FALSE)",
    "  c(result$x, result$n)",
    "}",
    "",
    batch_section(result, "powerSim()"),
    simulation_goal_section(spec, result, simr_backend(spec)$n_step),
    comparison_section()
  )
}
