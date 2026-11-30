# Checks that need more than the JSON schema: the variables and paths fit
# the template, the implied population is possible, and the goal can be met.
# Each check takes a schema-valid spec and returns a character vector of
# plain-English problems (empty when all is well).

population_problems <- function(spec) {
  design_check <- switch(
    spec$design,
    basic_test = check_basic_test,
    factorial_anova = check_factorial_anova,
    multiple_regression = check_multiple_regression,
    logistic_regression = function(spec) {
      switch(spec$template, factorial = check_logistic_factorial(spec),
        multinomial = c(check_single_predictor_x(spec), check_multinomial(spec)),
        interaction = check_logistic_interaction(spec), multinomial_interaction = c(check_logistic_interaction(spec), check_multinomial_interaction(spec)),
        check_single_predictor_x(spec))
    },
    ordinal_regression = check_ordinal_two_groups,
    mixed_model = function(spec) {
      switch(spec$template, two_level = check_two_level(spec), crossed_conditions = check_crossed_conditions(spec),
        growth_curve = check_growth_curve(spec), repeated_glmm = check_repeated_glmm(spec),
        three_level = check_three_level(spec), item_predictor = check_item_predictor(spec),
        c(check_crossed_two_condition(spec), check_crossed_outcome(spec, conditions = FALSE)))
    },
    poisson_regression = function(spec) {
      if (identical(spec$template, "interaction")) check_count_interaction(spec) else check_single_predictor_x(spec)
    },
    cluster_trial = check_cluster_trial,
    sem = check_sem,
    regression_interaction = check_regression_interaction,
    mediation = function(spec) {
      if (identical(spec$template, "multicategorical")) return(check_mediation_mcx(spec))
      if (identical(spec$template, "binary_mediator")) return(check_mediation_binm(spec))
      if (identical(spec$template, "ordinal_mediator")) return(check_mediation_ordm(spec))
      if (identical(spec$template, "binary_or_count_outcome")) return(check_mediation_yglm(spec))
      c(check_path_model(spec), check_single_predictor_x(spec))
    },
    moderated_mediation = check_path_model,
    generic_test = function(spec) character(),
    equivalence_test = check_equivalence_test,
    meta_analysis = check_meta_analysis,
    precision = function(spec) character(),
    prediction_model = function(spec) character(),
    dyadic = check_apim,
    survival = check_survival,
    reliability = check_reliability,
    irt = check_irt,
    signal_detection = check_dprime,
    mixture = check_lpa,
    factor_analysis = function(spec) searched_value_check(spec, "loading", "the items' loading"),
    time_series = function(spec) character(),
    panel = check_riclpm
  )
  # Precision planning has no test to check, only its interval and goal.
  if (identical(spec$design, "precision")) {
    return(c(check_labels(spec), check_precision(spec), check_screening(spec)))
  }
  # Prediction model development has criteria, not a test.
  if (identical(spec$design, "prediction_model")) {
    return(c(check_labels(spec), check_prediction_model(spec)))
  }
  design_problems <- design_check(spec)
  c(
    check_labels(spec),
    check_reliability_allowed(spec),
    check_allocation_allowed(spec),
    check_cell_ratio_allowed(spec),
    check_group_ratio_allowed(spec),
    check_method_allowed(spec),
    check_df_method(spec),
    check_score_shape_allowed(spec),
    check_two_sided_only(spec),
    check_welch_sds(spec),
    check_bayes_factor(spec),
    check_minimum_effect(spec),
    small_telescopes_problems(spec),
    heterogeneity_problems(spec),
    check_justified_alpha(spec),
    check_precision(spec),
    check_screening(spec),
    check_prediction_model(spec),
    check_proportions_formula_allowed(spec),
    check_correlation_formula_allowed(spec),
    continuity_problems(spec),
    check_direction_allowed(spec),
    check_weights_allowed(spec),
    check_pairwise(spec),
    check_friedman(spec),
    check_art_within(spec),
    check_jonckheere(spec),
    check_yuen(spec),
    check_sd_ratio(spec),
    check_dispersion(spec),
    check_zero_inflation(spec),
    check_within_covariance(spec),
    design_problems,
    # The target effect can only be computed once the design itself is sound.
    check_goal(spec, check_effect = length(design_problems) == 0)
  )
}

# Advice that does not make a spec invalid. Returned as messages and issued
# as warnings by validate_spec().
spec_advice <- function(spec) {
  advice <- character()
  if (identical(spec$effect_justification$type, "pilot_study") && is.null(spec$effect_justification$safeguard)) {
    advice <- c(advice, paste0(
      "The effect size comes from a pilot study. Pilot estimates are very ",
      "imprecise, so a sample size based on one can be far too small or too ",
      "large. Consider a smallest effect of interest instead, plan with the ",
      "safeguard effect size, or adjust the pilot estimate and say how ",
      "(\"How you adjusted it\" on the input screen)."
    ))
  }
  # A benchmark is not evidence about this effect; Lakens (2022; refs.bib
  # Lakens2022_justification) lists it as the weakest basis for a sample
  # size. Recorded, with advice, so that a benchmark is not written up as
  # a smallest effect of interest.
  if (identical(spec$effect_justification$type, "convention")) {
    advice <- c(advice, paste0(
      "The effect size is a convention or rule of thumb, not evidence about ",
      "this effect, so the sample size is only as good as that guess. Look at ",
      "how the answer changes for smaller effects, and replace the convention ",
      "with the smallest effect that would matter or an estimate from ",
      "earlier studies when you can."
    ))
  }
  # Observed power: allowed, with a warning (judgement call 3.1, decided
  # 22 October 2026). Source: Rubin (2025), refs.bib RubinMikael2025_power.
  if (identical(spec$effect_justification$type, "own_study_result")) {
    advice <- c(advice, paste0(
      "The effect size is the one a finished study found, so this is ",
      "'observed power'. It is widely discouraged: \"post hoc power analyses ",
      "are useless at best, misleading at worst\" (Rubin, 2025, p. 14, citing ",
      "Dziak et al., 2020). Reviewers sometimes ask for it (same page); if you ",
      "report it, say how it was calculated. To plan a new study, use a ",
      "smallest effect of interest instead."
    ))
  }
  nrep <- spec$options$nrep
  if (!is.null(nrep) && nrep < 1000 && uses_simulation(spec)) {
    advice <- c(advice, sprintf(
      paste0(
        "'options > nrep' is %s. With fewer than 1,000 replications a power ",
        "estimate of 80%% is only accurate to about +/- %s; use 1,000 or more ",
        "for a final report."
      ),
      format_number(nrep), format_number(round(simulation_margin(nrep, power = 0.8), 3))
    ))
  }
  attrition <- spec$options$attrition
  if (!is.null(attrition) && attrition > 0.5) {
    advice <- c(advice, sprintf(
      paste0(
        "'options > attrition' is %s, so more than half of those recruited ",
        "would not be analysed. Check this is right."
      ),
      format_number(attrition)
    ))
  }
  advice
}

# 2x2 ANOVA designs and the basic tests pwr covers are computed exactly
# unless simulation is requested; every other design is simulated.
uses_simulation <- function(spec) {
  # Welch's t-test too is worked out by pwrss's formula unless simulation is
  # requested (8 November 2026: the formula and a simulation agree, and the
  # formula has no random error), and so is Welch's F, by Levy's
  # approximation (13 November 2026; backend-welch-anova.R).
  default <- if (exact_available(spec)) "exact" else "simulation"
  identical(spec$options$method %||% default, "simulation")
}

# Designs with an exact method: factorial ANOVA (Superpower's
# ANOVA_exact()), the basic tests pwr covers, and the tests pwrss covers
# (one proportion, McNemar, R-squared, Fisher's exact test, goodness of
# fit, two correlations, ANCOVA, contrasts, logistic and Poisson
# regression, and Welch's t-test), and Welch's F by Levy's approximation
# (backend-welch-anova.R).
exact_available <- function(spec) {
  continuity_corrected(spec) || bayes_factor_test(spec) || minimum_effect_test(spec) || mediation_joint_test(spec) ||
    welch_anova(spec) && identical(spec$template, "oneway_between") || !rank_test(spec) && !welch_anova(spec) && !rank_correlation(spec) && !unequal_cells(spec) &&
    !simulated_count_test(spec) && !robust_regression(spec) &&
    !pairwise_comparison(spec) && !levene_test(spec) && !mcnemar_chisq_test(spec) &&
    !identical(spec$template, "paired_variances") && !proportion_trend(spec) && !(identical(spec$template, "manova") && (!manova_two_groups(spec) || permanova_test(spec))) && (
    spec$design %in% c("factorial_anova", "multiple_regression", "generic_test", "equivalence_test") ||
      identical(spec$template, "growth_curve") ||
      pwr_covers(spec) ||
      formula_test(spec) ||
      pwrss_only(spec) ||
      identical(spec$target_test$method, "welch_t")
  )
}

# A 2 x 2 between-participants ANOVA with unequal cells (options >
# cell_ratio): Superpower's ANOVA_exact() takes equal cells only, so these
# are simulated with ANOVA_power() (docs/conventions.md, "Superpower and
# unequal group sizes").
unequal_cells <- function(spec) {
  !is.null(spec$options$cell_ratio)
}

# The relative cell sizes in Superpower's order (a1_b1, a1_b2, a2_b1,
# a2_b2): the spec's rows read in turn.
cell_ratio_vector <- function(spec) {
  as.numeric(unlist(spec$options$cell_ratio))
}

check_cell_ratio_allowed <- function(spec) {
  if (!unequal_cells(spec)) {
    return(character())
  }
  if (!identical(spec$template, "2x2_between")) {
    return(paste0(
      "'options > cell_ratio' only applies to the 2 x 2 between-participants ",
      "ANOVA (template 2x2_between): Superpower can simulate unequal groups ",
      "only when every factor is between participants. Remove it."
    ))
  }
  if (identical(spec$goal$type, "sensitivity")) {
    return(paste0(
      "The smallest detectable effect isn't available with unequal cells: it ",
      "uses Superpower's exact method, which takes equal cells only. Ask ",
      "for the power at a given sample size, or the sample size, instead."
    ))
  }
  if (identical(spec$options$method, "exact")) {
    return(paste0(
      "'options > method' 'exact' isn't available with unequal cells: ",
      "Superpower's exact method takes equal cells only, so power is ",
      "simulated. Remove 'options > method'."
    ))
  }
  character()
}

# Tests with no simulation in powerkit yet: they are computed by formula
# only (pwrss).
simulation_available <- function(spec) {
  !(spec$design %in% c("multiple_regression", "generic_test", "equivalence_test") || pwrss_only(spec) || bayes_factor_test(spec) ||
    identical(spec$template, "growth_curve") ||
    minimum_effect_test(spec))
}

# Basic tests powerkit computes by simulation only: no formula covers
# them (the Pitman-Morgan test, and MANOVA with three or more groups or
# two factors). The variance tests of one or two groups and Hotelling's
# T-squared (one group, or a MANOVA of two groups) have their own formula
# (backend-variance.R, backend-hotelling.R). The rank
# tests are simulated with Spower too (backend-spower.R).
spower_only <- function(spec) {
  identical(spec$template, "paired_variances") || identical(spec$template, "manova") && (!manova_two_groups(spec) || permanova_test(spec)) || rank_test(spec) ||
    rank_correlation(spec) || proportion_trend(spec) || simulated_count_test(spec) || robust_regression(spec) || continuity_corrected(spec) ||
    levene_test(spec) || mcnemar_chisq_test(spec)
}

# Rank-based tests: the Wilcoxon signed-rank test (one sample, paired), the
# Mann-Whitney test (two groups), the Kruskal-Wallis test (three or more
# groups), simulated with Spower's p_wilcox.test() and p_kruskal.test(),
# and the Jonckheere-Terpstra test (groups in order), Friedman's test, the
# Brunner-Munzel test and the aligned rank transform ANOVA, simulated by
# powerkit's own experiments with Spower. Yuen's trimmed-means tests are
# not rank tests, but they are simulated the same way, on scores of a
# chosen shape, so they share this route (yuen_test()).
rank_test <- function(spec) {
  isTRUE(spec$target_test$method %in% c("wilcoxon_signed_rank", "mann_whitney", "brunner_munzel", "kruskal_wallis", "friedman", "jonckheere_terpstra",
    "aligned_rank_transform", "yuen", "dunn", "conover"))
}

# Pairwise rank comparisons (17 November 2026): after the Kruskal-Wallis
# test, a Mann-Whitney test of each pair or Dunn's test; after Friedman's
# test, a signed-rank test of each pair or Conover's test. One pair's power
# is planned, with the p-values of every pair adjusted together
# (p_rank_pairs()).
rank_pair_methods <- list(
  oneway_between = c("mann_whitney", "dunn"),
  oneway_within = c("wilcoxon_signed_rank", "conover")
)
rank_pairs_test <- function(spec) {
  pairwise_comparison(spec) && isTRUE(spec$target_test$method %in% rank_pair_methods[[spec$template %||% ""]])
}

# Yuen's test of trimmed means (WRS2's yuen() for two groups, yuend() for
# the same people measured twice; Yuen, 1974), simulated with Spower on
# scores of the chosen shape: a robust alternative to the t-test that
# compares the means of the middle 1 - 2 * trim of each group's scores.
yuen_test <- function(spec) identical(spec$target_test$method, "yuen")

# The proportion trimmed from each end of each group's scores: WRS2's
# default, 0.2, unless target_test > trim says otherwise.
yuen_trim <- function(spec) spec$target_test$trim %||% 0.2

# The aligned rank transform ANOVA (ARTool's art() and artlm()), on the
# two-factor between-participants templates: a rank-based test of each
# main effect and the interaction.
aligned_rank_test <- function(spec) identical(spec$target_test$method, "aligned_rank_transform")

# The aligned rank transform with a within-participants factor: the 2 x 2
# and larger mixed designs and two within-participants factors.
art_within <- function(spec) aligned_rank_test(spec) && isTRUE(spec$template %in% c("2x2_mixed", "mixed", "factorial_within"))

# The aligned rank transform with a within-participants factor draws each
# person's scores as Friedman's test does: their own level plus a
# deviation, so one correlation for every pair of their scores (one per
# group in a 2 x 2 mixed design), at least 0, and no sphericity
# correction (the scores have it by construction); the cell means are
# needed (not partial eta-squared).
check_art_within <- function(spec) {
  if (!art_within(spec)) {
    return(character())
  }
  problems <- character()
  rs <- as.numeric(unlist(spec$population$r))
  if (length(rs) > 1 && !identical(spec$template, "2x2_mixed") && diff(range(rs)) > 1e-12) {
    problems <- c(problems, paste0(
      "The aligned rank transform with a within-participants factor draws each person's scores as their own level plus a deviation, ",
      "so the correlation is the same for every pair of their scores: give one correlation in 'population > r'."
    ))
  }
  if (length(rs) > 0 && any(rs < 0 | rs >= 1)) {
    problems <- c(problems, paste0(
      "For the aligned rank transform, the correlation between a person's scores ('population > r') must be at least 0 and below 1: ",
      "powerkit draws each score as the person's own level plus a deviation, so the correlation is the share of the variance that is the person's."
    ))
  }
  if (!is.null(spec$target_test$correction) && !identical(spec$target_test$correction, "none")) {
    problems <- c(problems, "The aligned rank transform's scores have one correlation for every pair, so sphericity holds and there is no correction: remove 'target_test > correction'.")
  }
  problems
}

# Negative binomial regression of a count (MASS's glm.nb()), on the count
# template: simulated with Spower by powerkit's own experiment.
negative_binomial_test <- function(spec) identical(spec$target_test$method, "negative_binomial")

# One regression coefficient tested with heteroscedasticity-consistent
# standard errors (HC3 or HC4) or by quantile regression, on the single
# coefficient template: simulated with Spower by powerkit's own experiment.
robust_regression <- function(spec) {
  identical(spec$template, "single_coefficient") &&
    isTRUE(spec$target_test$method %in% c("ols_hc3", "ols_hc4", "quantile_regression"))
}

# Zero-inflated Poisson and negative binomial regression of a count (pscl's
# zeroinfl()), on the count template: simulated with Spower by powerkit's
# own experiment.
zero_inflated_test <- function(spec) {
  isTRUE(spec$target_test$method %in% c("zero_inflated_poisson", "zero_inflated_negative_binomial"))
}

# The count models simulated with Spower: negative binomial regression and
# the zero-inflated models.
simulated_count_test <- function(spec) negative_binomial_test(spec) || zero_inflated_test(spec)

# The count part's distribution is negative binomial.
negative_binomial_counts <- function(spec) {
  isTRUE(spec$target_test$method %in% c("negative_binomial", "zero_inflated_negative_binomial"))
}

# The overdispersion is an input to the negative binomial models only, and
# they need one.
check_dispersion <- function(spec) {
  # Repeated counts (E75): dispersion chooses the negative binomial model
  # itself (check_repeated_glmm()).
  if (identical(spec$template, "repeated_glmm")) return(character())
  # Mediation with a count outcome (E32): population > count_model chooses
  # it (check_mediation_yglm()).
  if (identical(spec$template, "binary_or_count_outcome")) return(character())
  given <- !is.null(spec$population$dispersion)
  if (negative_binomial_counts(spec) && !given) {
    return(paste0(
      if (zero_inflated_test(spec)) "Zero-inflated negative binomial regression" else "Negative binomial regression",
      " needs 'population > dispersion': the overdispersion k, with a count's variance ",
      "mu + k mu^2 (for example 0.5; MASS's and pscl's theta is 1 / k)."
    ))
  }
  if (given && !negative_binomial_counts(spec)) {
    return(paste0(
      "'population > dispersion' is only used by the negative binomial models ('target_test > method' ",
      "\"negative_binomial\" or \"zero_inflated_negative_binomial\"); remove it."
    ))
  }
  character()
}

# The zero-inflated models: the share of extra zeros (people who could
# not have had an event) is an input to them only, and they need it; the
# predictor's odds ratio for being an extra zero, and the tests of the
# zero part, belong to them too. The joint test of both parts has no
# direction.
check_zero_inflation <- function(spec) {
  if (!identical(spec$design, "poisson_regression") || identical(spec$template, "interaction")) {
    return(character())
  }
  pop <- spec$population
  effect <- spec$target_test$effect
  if (!zero_inflated_test(spec)) {
    problems <- character()
    for (field in c("zero_prob", "zero_odds_ratio")) {
      if (!is.null(pop[[field]])) {
        problems <- c(problems, sprintf(
          "'population > %s' is only used by the zero-inflated models ('target_test > method' \"zero_inflated_poisson\" or \"zero_inflated_negative_binomial\"); remove it.",
          field
        ))
      }
    }
    if (!identical(effect, "rate_ratio")) {
      problems <- c(problems, "Only the zero-inflated models have a zero part to test: with Poisson or negative binomial regression, 'target_test > effect' is \"rate_ratio\".")
    }
    return(problems)
  }
  problems <- character()
  if (is.null(pop$zero_prob)) {
    problems <- c(problems, paste0(
      "The zero-inflated models need 'population > zero_prob': the share of people who are extra zeros, who could not have had an event ",
      "(at X's mean, or in X's first group), on top of the zeros the counts themselves give."
    ))
  }
  if (identical(effect, "rate_and_zero") && !identical(spec$target_test$alternative %||% "two_sided", "two_sided")) {
    problems <- c(problems, "The joint test of both parts (\"rate_and_zero\") has no direction: make it two-sided, or test one part.")
  }
  problems
}

# PERMANOVA (vegan's adonis2()), on the MANOVA template: simulated with
# Spower by powerkit's own experiment.
permanova_test <- function(spec) identical(spec$target_test$method, "permanova")

# The Jonckheere-Terpstra test of a trend across groups in order (PMCMRplus's
# jonckheereTest()), on the one-way between-participants template.
jonckheere_test <- function(spec) identical(spec$target_test$method, "jonckheere_terpstra")

# The Brunner-Munzel test (brunnermunzel's brunnermunzel.test()), on the
# independent-groups template: a rank test that allows the groups to
# differ in spread as well as location.
brunner_munzel_test <- function(spec) identical(spec$target_test$method, "brunner_munzel")

# Levene's test and the Brown-Forsythe test of two variances
# (car::leveneTest() with center = mean or median), simulated with Spower on
# scores of a chosen shape (backend-levene.R).
levene_test <- function(spec) {
  identical(spec$template, "two_variances") && isTRUE(spec$target_test$method %in% c("levene", "brown_forsythe"))
}

# McNemar's chi-square test, without or with the continuity correction
# (stats::mcnemar.test()), simulated with Spower's p_mcnemar.test()
# (backend-mcnemar-chisq.R). The exact test stays with pwrss.
mcnemar_chisq_test <- function(spec) {
  identical(spec$template, "mcnemar") && isTRUE(spec$target_test$method %in% c("mcnemar_chisq", "mcnemar_chisq_corrected"))
}

# Both are two-sided tests: their statistics (an F test of absolute
# deviations, a chi-square) have no direction.
check_two_sided_only <- function(spec) {
  if (!levene_test(spec) && !mcnemar_chisq_test(spec)) return(character())
  if (identical(spec$target_test$alternative %||% "two_sided", "two_sided")) return(character())
  sprintf("%s is two-sided: remove 'target_test > alternative' or set it to \"two_sided\". %s",
    if (levene_test(spec)) {
      if (identical(spec$target_test$method, "levene")) "Levene's test" else "The Brown-Forsythe test"
    } else "McNemar's chi-square test",
    if (levene_test(spec)) "For a one-sided test of which group's variance is larger, choose the F test." else
      "For a one-sided test, choose McNemar's exact test.")
}

# Yuen's tests: the trimming proportion goes with them only, and the paired
# test needs the correlation between the two measurements, because yuend()
# trims each measurement separately, so its power depends on how strongly
# they correlate as well as on d_z.
check_yuen <- function(spec) {
  out <- character()
  if (!is.null(spec$target_test$trim) && !yuen_test(spec)) {
    out <- c(out, "'target_test > trim' is only used by Yuen's trimmed-means test; choose it in 'target_test > method', or remove the trim.")
  }
  if (identical(spec$template, "paired_t")) {
    if (!yuen_test(spec) && identical(spec$population$score_shape, "skewed")) {
      out <- c(out, "'population > score_shape' 'skewed' is only available for Yuen's paired test: the signed-rank test assumes the within-person differences are symmetric, so choose 'normal' or 'heavy_tailed'.")
    }
    # [["r"]], not $r, which would also match population > raw.
    r <- spec$population[["r"]]
    if (yuen_test(spec) && is.null(r)) {
      out <- c(out, "Yuen's paired test needs the correlation between the two measurements ('population > r'): it trims each measurement separately, so its power depends on that correlation as well as on d_z.")
    }
    if (!yuen_test(spec) && !is.null(r)) {
      out <- c(out, "'population > r' is only used by Yuen's paired test; the paired t-test and the signed-rank test need only d_z.")
    }
  }
  out
}

# The ratio of the groups' SDs is explicit for Brunner-Munzel and Welch.
check_sd_ratio <- function(spec) {
  if (unequal_welch(spec) && (identical(spec$population$metric, "point_biserial") ||
      !is.null(spec$effect_justification$conversion) || !is.null(spec$effect_justification$safeguard))) {
    return("For unequal-SD Welch planning, give raw means and the two SDs, or a mean difference standardised by their root mean square. Point-biserial/published-test conversions and the safeguard need equal-SD assumptions and cannot establish this population.")
  }
  if (is.null(spec$population$sd_ratio) || brunner_munzel_test(spec) || (yuen_test(spec) && identical(spec$template, "independent_t")) ||
      (identical(spec$template, "independent_t") && (identical(spec$target_test$method, "welch_t") ||
        (identical(spec$target_test$method, "student_t") && isTRUE(all.equal(spec$population$sd_ratio, 1)))))) {
    return(character())
  }
  "'population > sd_ratio' is only used by the Brunner-Munzel, Yuen or Welch test; choose one of those methods, or remove it."
}

# The Cochran-Armitage test of a trend in proportions (stats::prop.trend.test()).
proportion_trend <- function(spec) identical(spec$template, "proportion_trend")

# Welch's one-way ANOVA (unequal variances): by Levy's noncentral F
# approximation (backend-welch-anova.R), or simulated with Spower's
# p_anova.test(var.equal = FALSE) on request.
welch_anova <- function(spec) identical(spec$target_test$method, "welch_f")

# Pairwise comparisons after a one-way ANOVA (target_test > effect
# "pairwise"): the t-test of one pair of levels, its p-value adjusted for
# all the pairwise comparisons, simulated with Superpower's ANOVA_power()
# (p_adjust), which adjusts across the pairwise t-tests only.
pairwise_comparison <- function(spec) identical(spec$target_test$effect, "pairwise")

# The chosen pair's positions among A's levels, in level order.
pairwise_levels <- function(spec) {
  sort(match(unlist(spec$target_test$comparison), unlist(spec$variables$A$levels)))
}

check_pairwise <- function(spec) {
  tt <- spec$target_test
  if (!pairwise_comparison(spec)) {
    problems <- character()
    if (!is.null(tt$comparison) || !is.null(tt$p_adjust)) {
      problems <- c(problems, paste0(
        "'target_test > comparison' and 'target_test > p_adjust' only apply to pairwise comparisons ",
        "('target_test > effect' \"pairwise\"); remove them."))
    }
    if (identical(tt$method, "t_test") && identical(spec$design, "factorial_anova")) {
      problems <- c(problems, "'target_test > method' \"t_test\" is for pairwise comparisons: set 'target_test > effect' to \"pairwise\".")
    }
    if (isTRUE(tt$method %in% unlist(rank_pair_methods)) && identical(spec$design, "factorial_anova")) {
      problems <- c(problems, sprintf(
        "'target_test > method' \"%s\" compares pairs of %s: set 'target_test > effect' to \"pairwise\".", tt$method,
        if (identical(spec$template, "oneway_within")) "conditions" else "groups"))
    }
    return(problems)
  }
  if (identical(spec$template, "crossed_conditions")) {
    # Checked with the design (check_crossed_conditions()).
    return(character())
  }
  if (!spec$template %in% c("oneway_between", "oneway_within")) {
    return("Pairwise comparisons are available after a one-way ANOVA (between or within participants) only, so far.")
  }
  problems <- character()
  allowed <- c("t_test", rank_pair_methods[[spec$template]])
  if (!isTRUE(tt$method %in% allowed)) {
    problems <- c(problems, sprintf(
      "Pairwise comparisons here are %s: set 'target_test > method' to one of %s.",
      if (identical(spec$template, "oneway_within")) {
        "paired t-tests, signed-rank tests of each pair or Conover's test"
      } else {
        "t-tests, Mann-Whitney tests of each pair or Dunn's test"
      },
      paste(sprintf("\"%s\"", allowed), collapse = ", ")))
  }
  # Partial eta-squared: check_eta_squared_anova() says the means are needed.
  levels <- unlist(spec$variables$A$levels)
  pair <- unlist(tt$comparison)
  if (length(pair) != 2 || length(unique(pair)) != 2) {
    problems <- c(problems, "'target_test > comparison' should name two different levels of A, the pair whose difference is tested.")
  } else if (!all(pair %in% levels)) {
    problems <- c(problems, sprintf(
      "'target_test > comparison' names %s, which %s not among A's levels (%s).",
      paste(sprintf("'%s'", setdiff(pair, levels)), collapse = " and "),
      if (length(setdiff(pair, levels)) == 1) "is" else "are", paste(levels, collapse = ", ")))
  }
  problems
}

# Friedman's test (one-way repeated measures, rank-based): the scores are
# each person's own level plus a deviation (friedman_scores()), so the
# correlation between conditions is the share of the variance that is the
# person's and must be at least 0 and below 1; the effect is given by the
# condition means.
check_friedman <- function(spec) {
  # Pairwise rank comparisons of conditions draw their scores as Friedman's
  # test does.
  if (!identical(spec$target_test$method, "friedman") && !(rank_pairs_test(spec) && identical(spec$template, "oneway_within"))) {
    return(character())
  }
  problems <- character()
  if (!identical(spec$template, "oneway_within")) {
    problems <- c(problems, "Friedman's test is for one factor with every participant in every condition (template 'oneway_within').")
  }
  # Partial eta-squared: check_eta_squared_anova() says the means are needed.
  r <- spec$population$r
  if (is.numeric(r) && length(r) == 1 && (r < 0 || r >= 1)) {
    problems <- c(problems, paste0(
      "For Friedman's test and its pairwise comparisons, the correlation between conditions ('population > r') must be at least 0 and below 1: ",
      "powerkit draws each score as the person's own level plus a deviation, so the correlation is the share of ",
      "the variance that is the person's."))
  }
  problems
}

# One-way repeated measures with an SD per condition or a correlation per
# pair: one value per condition (k) and per pair (k(k - 1) / 2), a
# correlation matrix that is possible (positive definite), and the means
# themselves (partial eta-squared has no SDs). The sphericity correction
# belongs to this template alone.
check_within_covariance <- function(spec) {
  pop <- spec$population
  correction <- spec$target_test$correction
  problems <- character()
  if (spec$template %in% c("mixed", "factorial_within", "2x2_mixed")) {
    return(check_factorial_covariance(spec))
  }
  if (!identical(spec$template, "oneway_within")) {
    if (!is.null(correction)) {
      problems <- c(problems, paste0(
        "'target_test > correction' only applies to repeated-measures ANOVAs with a within-participants factor of ",
        "three or more levels (templates 'oneway_within', 'mixed' and 'factorial_within'); remove it."))
    }
    return(problems)
  }
  sds <- as.numeric(unlist(pop$sd))
  rs <- as.numeric(unlist(pop$r))
  k <- length(spec$variables$A$levels)
  several <- length(sds) > 1 || length(rs) > 1
  if (several && identical(pop$metric, "eta_squared")) {
    return("An SD per condition or a correlation per pair needs the condition means ('population > means'), not partial eta-squared.")
  }
  if (!is.null(correction) && !identical(correction, "none") && identical(pop$metric, "eta_squared")) {
    return(paste0("A sphericity correction ('target_test > correction') needs the condition means, SDs and correlations: ",
      "from partial eta-squared powerkit assumes sphericity (pwrss's epsilon = 1)."))
  }
  if (several && !spec$target_test$method %in% c("anova_f", "t_test")) {
    problems <- c(problems, if (rank_pairs_test(spec)) {
      "An SD per condition or a correlation per pair is available for the F test and paired t-tests; the rank tests of pairs of conditions take one of each, as Friedman's test does."
    } else {
      "An SD per condition or a correlation per pair is available for the F test and paired t-tests; Friedman's test takes one of each."
    })
  }
  if (length(sds) > 1 && length(sds) != k) {
    problems <- c(problems, sprintf("'population > sd' should have one SD per condition (%d); it has %d.", k, length(sds)))
  }
  if (length(rs) > 1 && length(rs) != k * (k - 1) / 2) {
    problems <- c(problems, sprintf(
      "'population > r' should have one correlation per pair of conditions (%d, in the order (1, 2), (1, 3), ..., (2, 3), ...); it has %d.",
      k * (k - 1) / 2, length(rs)))
  } else if (length(rs) > 1) {
    correlation <- diag(k)
    correlation[upper.tri(correlation)] <- rs
    correlation[lower.tri(correlation)] <- t(correlation)[lower.tri(correlation)]
    if (min(eigen(correlation, symmetric = TRUE, only.values = TRUE)$values) <= 0) {
      problems <- c(problems, "These correlations can't all hold at once (the correlation matrix they make isn't possible): check them, for example pairs that are much higher or lower than the rest.")
    }
  } else if (length(rs) == 1 && k > 1 && rs <= -1 / (k - 1)) {
    problems <- c(problems, sprintf("With %d conditions, one correlation for every pair must be above %s.", k, format_number(round(-1 / (k - 1), 3))))
  }
  problems
}

# Two-factor designs with repeated measures: an SD per cell (one row per
# level of A, one SD per level of B, like the means), and a correlation per
# pair of B's levels (mixed, the same in every group), per group (2 x 2
# mixed, one pair) or per pair of cells (within). Each correlation matrix
# must be possible, the means must be given (partial eta-squared has no
# SDs), and a sphericity correction needs a within factor that can break
# sphericity (three or more levels).
check_factorial_covariance <- function(spec) {
  pop <- spec$population
  k <- length(spec$variables$A$levels)
  m <- length(spec$variables$B$levels)
  sds <- as.numeric(unlist(pop$sd))
  rs <- as.numeric(unlist(pop$r))
  correction <- spec$target_test$correction
  several <- length(sds) > 1 || length(rs) > 1
  if (several && identical(pop$metric, "eta_squared")) {
    return("An SD per cell or more than one correlation needs the cell means ('population > means'), not partial eta-squared.")
  }
  problems <- character()
  if (!is.null(correction) && !identical(correction, "none")) {
    if (identical(spec$template, "2x2_mixed")) {
      problems <- c(problems, "With two repeated measurements sphericity can't fail, so the 2 x 2 mixed ANOVA has no sphericity correction: remove 'target_test > correction'.")
    } else if (identical(pop$metric, "eta_squared")) {
      problems <- c(problems, paste0("A sphericity correction ('target_test > correction') needs the cell means, SDs and correlations: ",
        "from partial eta-squared powerkit assumes sphericity (pwrss's epsilon = 1)."))
    }
  }
  if (length(sds) > 1 && (!is.list(pop$sd) || length(pop$sd) != k || any(lengths(pop$sd) != m))) {
    problems <- c(problems, sprintf(
      "'population > sd' should have one SD per cell, as %d rows (levels of A) of %d SDs (levels of B), like the means.", k, m))
  }
  matrix_possible <- function(size, values) {
    r <- diag(size)
    r[upper.tri(r)] <- values
    r[lower.tri(r)] <- t(r)[lower.tri(r)]
    min(eigen(r, symmetric = TRUE, only.values = TRUE)$values) > 0
  }
  impossible <- "These correlations can't all hold at once (the correlation matrix they make isn't possible): check them, for example pairs that are much higher or lower than the rest."
  if (length(rs) > 1) {
    expected <- switch(spec$template, "2x2_mixed" = k, mixed = m * (m - 1) / 2, factorial_within = k * m * (k * m - 1) / 2)
    what <- switch(spec$template,
      "2x2_mixed" = "one correlation per group (levels of A, in order)",
      mixed = "one correlation per pair of B's levels, in the order (1, 2), (1, 3), ..., (2, 3), ..., the same in every group",
      factorial_within = "one correlation per pair of cells, the cells in the order A1 B1, A1 B2, ..., A2 B1, ... and the pairs in the order (1, 2), (1, 3), ..., (2, 3), ...")
    if (length(rs) != expected) {
      problems <- c(problems, sprintf("'population > r' should have %s: %d in all; it has %d.", what, expected, length(rs)))
    } else if (identical(spec$template, "mixed") && !matrix_possible(m, rs)) {
      problems <- c(problems, impossible)
    } else if (identical(spec$template, "factorial_within") && !matrix_possible(k * m, rs)) {
      problems <- c(problems, impossible)
    }
  } else if (length(rs) == 1 && identical(spec$template, "mixed")) {
    # (The within design's single correlation is checked with its shape.)
    size <- m
    if (size > 2 && rs <= -1 / (size - 1)) {
      problems <- c(problems, sprintf("With %d measurements per participant, one correlation for every pair must be above %s.",
        size, format_number(round(-1 / (size - 1), 3))))
    }
  }
  problems
}

# Spearman's rho and Kendall's tau, simulated with Spower's p_r(method =).
rank_correlation <- function(spec) isTRUE(spec$target_test$method %in% c("spearman", "kendall"))

# Bayes factor t-tests (bfpwr, backend-bfpwr.R): bfpwr takes equal groups
# only, and the uncertainty about the effect is an input to them alone.
check_bayes_factor <- function(spec) {
  if (!bayes_factor_test(spec)) {
    if (!is.null(spec$population$effect_sd)) {
      return(paste0(
        "'population > effect_sd' is only used by the Bayes factor t-tests; ",
        "remove it, or set 'target_test > method' to 'bayes_factor'."
      ))
    }
    if (!is.null(spec$population$p_sd)) {
      return(paste0(
        "'population > p_sd' is only used by the Bayes factor tests of proportions; ",
        "remove it, or set 'target_test > method' to 'bayes_factor'."
      ))
    }
    if (!is.null(spec$population$r_sd)) {
      return(paste0(
        "'population > r_sd' is only used by the Bayes factor test of a correlation; ",
        "remove it, or set 'target_test > method' to 'bayes_factor'."
      ))
    }
    if (!is.null(spec$target_test$prior_concentration) || !is.null(spec$target_test$sampling_plan)) {
      return(paste0(
        "'target_test > prior_concentration' and 'sampling_plan' are only used by the Bayes factor tests of proportions and tables; ",
        "remove it, or set 'target_test > method' to 'bayes_factor'."
      ))
    }
    return(character())
  }
  if (!is.null(spec$target_test$prior_location) || !is.null(spec$target_test$prior_df)) {
    if (!isTRUE(spec$template %in% c("one_sample_t", "paired_t", "independent_t"))) {
      return(paste0(
        "'target_test > prior_location' and 'prior_df' set an informed prior for the Bayes factor t-tests only; ",
        "remove them for this test."
      ))
    }
  }
  if (bftable_test(spec)) {
    return(check_bayes_table(spec))
  }
  if (bffactorial_test(spec)) {
    return(check_bayes_factorial(spec))
  }
  if (bfancova_test(spec)) {
    return(check_bayes_ancova(spec))
  }
  if (bfthree_test(spec)) {
    return(check_bayes_three(spec))
  }
  if (!bfprop_test(spec) && !is.null(spec$target_test$prior_concentration)) {
    return("'target_test > prior_concentration' belongs to the Bayes factor tests of proportions and tables; remove it.")
  }
  if (bfbin_test(spec)) {
    return(check_bayes_binomial(spec))
  }
  if (bfcor_test(spec)) {
    return(check_bayes_correlation(spec))
  }
  if (bfprop_test(spec)) {
    return(check_bayes_proportions(spec))
  }
  if (bfanova_test(spec)) {
    return(check_bayes_anova(spec))
  }
  if (bfreg_test(spec)) {
    return(check_bayes_regression(spec))
  }
  if (bfr2c_test(spec)) {
    return(check_bayes_r2change(spec))
  }
  if (!is.null(spec$target_test$prior_width)) {
    return("'target_test > prior_width' belongs to the Bayes factor test of a correlation; a Bayes factor t-test has a Cauchy prior, set by 'prior_scale'.")
  }
  if (!is.null(spec$target_test$prior_a) || !is.null(spec$target_test$prior_b) || !is.null(spec$target_test$one_sided_null)) {
    return(paste0(
      "'target_test > prior_a', 'prior_b' and 'one_sided_null' belong to the Bayes factor test of one proportion; ",
      "a Bayes factor t-test has a Cauchy prior, set by 'prior_scale'."))
  }
  ratio <- allocation_ratio(spec)
  if (!isTRUE(all.equal(ratio, 1))) {
    return(paste0(
      "The Bayes factor t-test for two groups is calculated for equal groups ",
      "only (bfpwr takes one group size), so 'options > allocation_ratio' ",
      "must be 1."
    ))
  }
  character()
}

# The binomial Bayes factor: a design prior SD the beta distribution can
# have, and the choice of null only for a one-sided test.
check_bayes_binomial <- function(spec) {
  pop <- spec$population
  tt <- spec$target_test
  problems <- character()
  if (!is.null(tt$prior_width)) {
    problems <- c(problems, "'target_test > prior_width' belongs to the Bayes factor test of a correlation; remove it.")
  }
  if (!is.null(tt$prior_scale) || !is.null(pop$effect_sd)) {
    problems <- c(problems, paste0(
      "The Bayes factor test of one proportion has a beta analysis prior ('target_test > prior_a' and 'prior_b') ",
      "and its uncertainty as 'population > p_sd'; 'prior_scale' and 'effect_sd' belong to the Bayes factor t-tests."))
  }
  p_sd <- pop$p_sd %||% 0
  if (is.numeric(pop$p) && is.numeric(p_sd) && p_sd > 0 && p_sd^2 >= pop$p * (1 - pop$p)) {
    problems <- c(problems, sprintf(paste0(
      "'population > p_sd' (%s) is too large for a proportion of %s: a beta distribution with that mean ",
      "has an SD below %s. Give a smaller uncertainty."), format(p_sd), format(pop$p), format(signif(sqrt(pop$p * (1 - pop$p)), 3))))
  }
  if (!is.null(tt$one_sided_null) && identical(tt$alternative %||% "two_sided", "two_sided")) {
    problems <- c(problems, "'target_test > one_sided_null' applies to a one-sided test only; remove it, or set 'target_test > alternative'.")
  }
  problems
}

# The correlation's Bayes factor: a stretched beta analysis prior (its
# width), a design prior SD the stretched beta distribution can have, and
# Pearson's r on normal scores.
check_bayes_correlation <- function(spec) {
  pop <- spec$population
  tt <- spec$target_test
  problems <- character()
  if (!is.null(tt$prior_scale) || !is.null(tt$prior_a) || !is.null(tt$prior_b) || !is.null(tt$one_sided_null) ||
    !is.null(pop$effect_sd) || !is.null(pop$p_sd)) {
    problems <- c(problems, paste0(
      "The Bayes factor test of a correlation has a stretched beta analysis prior, set by 'target_test > prior_width', ",
      "and its uncertainty as 'population > r_sd'; remove the other Bayes factor settings."))
  }
  if (!is.null(pop$score_shape)) {
    problems <- c(problems, "'population > score_shape' belongs to the rank correlations; the Bayes factor test is of Pearson's r on normal scores. Remove it.")
  }
  r_sd <- pop$r_sd %||% 0
  if (is.numeric(pop$r) && is.numeric(r_sd) && r_sd > 0 && r_sd^2 >= 1 - pop$r^2) {
    problems <- c(problems, sprintf(paste0(
      "'population > r_sd' (%s) is too large for a correlation of %s: a stretched beta distribution with that mean ",
      "has an SD below %s. Give a smaller uncertainty."), format(r_sd), format(pop$r), format(signif(sqrt(1 - pop$r^2), 3))))
  }
  if (is.numeric(pop$r) && abs(pop$r) >= 0.95) {
    problems <- c(problems, "For the Bayes factor test, the expected correlation must be between -0.95 and 0.95.")
  }
  problems
}

# The two-proportion Bayes factor: a prior concentration, a design prior SD
# a beta distribution can have for both groups' proportions, and an exact
# calculation (no simulation, no z-test formula options).
check_bayes_proportions <- function(spec) {
  pop <- spec$population
  tt <- spec$target_test
  problems <- character()
  if (!is.null(tt$prior_scale) || !is.null(tt$prior_a) || !is.null(tt$prior_b) || !is.null(tt$one_sided_null) ||
    !is.null(tt$prior_width) || !is.null(pop$effect_sd) || !is.null(pop$r_sd)) {
    problems <- c(problems, paste0(
      "The Bayes factor test of two proportions has a prior concentration, set by 'target_test > prior_concentration', ",
      "and its uncertainty as 'population > p_sd'; remove the other Bayes factor settings."))
  }
  if (!is.null(spec$options$proportions_formula) || identical(spec$options$method, "simulation")) {
    problems <- c(problems, paste0(
      "The Bayes factor test of two proportions is calculated exactly over every possible table; ",
      "remove 'options > proportions_formula' and 'options > method'."))
  }
  for (p in c(pop$p1, pop$p2)) {
    if (is.numeric(p) && (p <= 0 || p >= 1)) {
      problems <- c(problems, "For the Bayes factor test, each group's proportion must be between 0 and 1, not 0 or 1 itself.")
      break
    }
  }
  p_sd <- pop$p_sd %||% 0
  if (is.numeric(p_sd) && p_sd > 0 && length(problems) == 0) {
    limit <- min(sqrt(pop$p1 * (1 - pop$p1)), sqrt(pop$p2 * (1 - pop$p2)))
    if (p_sd >= limit) {
      problems <- c(problems, sprintf(paste0(
        "'population > p_sd' (%s) is too large for proportions of %s and %s: a beta distribution with those means ",
        "has an SD below %s. Give a smaller uncertainty."), format(p_sd), format(pop$p1), format(pop$p2), format(signif(limit, 3))))
    }
  }
  problems
}

# Each group's SD is an input to Welch's F only, and needs one per group.
check_welch_sds <- function(spec) {
  sds <- spec$population$sds
  # With one SD for every group, the means can be in SD units; with an SD
  # for each group there is no single SD to put them in units of.
  if (welch_anova(spec) && identical(spec$population$metric, "standardised") && !is.null(sds)) {
    return(paste0(
      "With an SD for each group there is no single SD to put the means in units of: ",
      "give the means and each group's SD in the outcome's own units (metric 'raw'), ",
      "or one SD for every group ('population > sd')."
    ))
  }
  # MANOVA's sds are one per outcome (check_manova()).
  if (is.null(sds) || spec$template %in% c("manova", "hotelling_one")) {
    return(character())
  }
  if (!welch_anova(spec)) {
    return(paste0(
      "'population > sds' (an SD for each group) is only used by Welch's F ",
      "('target_test > method' 'welch_f'); the F test assumes the same SD in every group. ",
      "Remove it, or choose Welch's F."
    ))
  }
  k <- length(spec$variables$A$levels)
  if (length(sds) != k) {
    return(sprintf("'population > sds' has %d SDs, but there are %d groups: give one SD for each group, in the same order.", length(sds), k))
  }
  character()
}

# The shape of the scores is only an input to the rank tests and Yuen's
# trimmed-means tests: the t-tests
# and ANOVA powerkit computes assume normal scores.
check_score_shape_allowed <- function(spec) {
  # MANOVA and PERMANOVA: check_manova() says so.
  if (is.null(spec$population$score_shape) || rank_test(spec) || rank_correlation(spec) || identical(spec$template, "manova") ||
      levene_test(spec)) {
    return(character())
  }
  paste0(
    "'population > score_shape' is only used by the rank tests (Wilcoxon, ",
    "Mann-Whitney, Brunner-Munzel, Kruskal-Wallis, Jonckheere-Terpstra, Friedman, the aligned rank transform), Yuen's trimmed-means tests, the rank correlations (Spearman, ",
    "Kendall), and Levene's and the Brown-Forsythe tests of two variances; the t-tests, ANOVA, Pearson's r and the F test of two variances assume normal scores. Remove it, ",
    "or choose one of those tests in 'target_test > method'."
  )
}

# Tests powerkit computes with pwrss's formulas only (and clustered
# designs, with powertools' formulas only).
pwrss_only <- function(spec) {
  (spec$design %in% c("logistic_regression", "poisson_regression", "cluster_trial", "sem", "ordinal_regression") &&
    !isTRUE(spec$template %in% c("factorial", "multinomial", "interaction", "multinomial_interaction"))) ||
    spec$template %in% c("one_proportion", if (!mcnemar_chisq_test(spec)) "mcnemar", "chi_square_gof", "two_correlations",
                         "oneway_ancova", "factorial_ancova", "oneway_contrast") ||
    spec$template %in% dependent_correlation_templates() ||
    identical(spec$target_test$method, "fisher_exact")
}

# Variables -----------------------------------------------------------------

var_label <- function(spec, role) {
  label <- spec$variables[[role]]$label
  if (is.null(label)) role else sprintf("%s (%s)", label, role)
}

check_labels <- function(spec) {
  labels <- vapply(spec$variables, function(v) v$label, character(1))
  dups <- unique(labels[duplicated(labels)])
  vapply(dups, function(label) {
    roles <- names(labels)[labels == label]
    sprintf(
      "Variables %s have the same label, '%s'. Give each variable its own name so the diagram and write-up are clear.",
      quote_list(roles, "and"), label
    )
  }, character(1), USE.NAMES = FALSE)
}

check_reliability_allowed <- function(spec) {
  if (spec$design %in% c("regression_interaction", "mediation", "moderated_mediation")) {
    return(character())
  }
  has_rel <- vapply(spec$variables, function(v) !is.null(v$reliability), logical(1))
  vapply(names(has_rel)[has_rel], function(role) {
    sprintf(
      "'variables > %s > reliability' can't be used with %s designs yet; remove it.",
      role, gsub("_", " ", spec$design)
    )
  }, character(1), USE.NAMES = FALSE)
}

check_allocation_allowed <- function(spec) {
  if (is.null(spec$options$allocation_ratio)) {
    return(character())
  }
  # The two-variance test has two groups, but Spower can only simulate
  # equal ones: gen_var.test() builds a data frame of the wrong length when
  # the group sizes differ (docs/upstream-questions.md).
  if (identical(spec$template, "two_variances") && identical(spec$options$method, "simulation") && !levene_test(spec)) {
    return(paste0(
      "'options > allocation_ratio' isn't available for the simulated ",
      "two-variance test: the simulation can only draw groups of the same ",
      "size. Remove it, or use the formula (remove 'options > method')."
    ))
  }
  if (spec$template %in% c("independent_t", "two_proportions", "two_correlations", "two_variances", "tost_independent", "invariance",
                           "noninf_independent", "noninf_two_proportions", "ordinal_two_groups", "log_rank", "growth_curve")) {
    return(character())
  }
  paste0(
    "'options > allocation_ratio' only applies to two-group designs ",
    "(independent t-test, two proportions, two correlations, equivalence of ",
    "two groups, measurement invariance, the log-rank test); remove it."
  )
}

check_method_allowed <- function(spec) {
  if (identical(spec$options$method, "simulation") && !simulation_available(spec)) {
    return(paste0(
      "'options > method' 'simulation' isn't available for this test yet; ",
      "its power is calculated by formula. Remove 'options > method'."
    ))
  }
  # Unequal cells: check_cell_ratio_allowed() explains.
  if (!identical(spec$options$method, "exact") || exact_available(spec) || unequal_cells(spec)) {
    return(character())
  }
  if (pairwise_comparison(spec)) {
    return(paste0(
      "'options > method' 'exact' isn't available for pairwise comparisons: Superpower adjusts ",
      "the p-values for the number of comparisons only in its simulation (ANOVA_power()). ",
      "Remove 'options > method'."
    ))
  }
  if (spower_only(spec)) {
    return(paste0(
      "'options > method' 'exact' isn't available for this test: none of the ",
      "packages powerkit uses has a formula for it, so its power is ",
      "simulated. Remove 'options > method'."
    ))
  }
  paste0(
    "'options > method' 'exact' is only available for 2x2 ANOVA designs and ",
    "basic tests; remove it or use 'simulation'."
  )
}

# The formula choice for a correlation (exact or Fisher's z) applies only
# to Pearson's correlation calculated by formula.
check_correlation_formula_allowed <- function(spec) {
  if (is.null(spec$options$correlation_formula)) {
    return(character())
  }
  if (!identical(spec$template, "correlation") || !identical(spec$target_test$method %||% "pearson", "pearson")) {
    return("'options > correlation_formula' only applies to the test of Pearson's correlation; remove it.")
  }
  if (identical(spec$options$method, "simulation")) {
    return(paste0(
      "'options > correlation_formula' only applies when power is calculated by formula; ",
      "remove it or remove 'options > method' 'simulation'."
    ))
  }
  character()
}

# The formula choice for two proportions (z test or arcsine) applies only
# to that test, and only when power is calculated by formula.
check_proportions_formula_allowed <- function(spec) {
  if (is.null(spec$options$proportions_formula)) {
    return(character())
  }
  if (spec$template != "two_proportions") {
    return("'options > proportions_formula' only applies to the two-proportions test; remove it.")
  }
  if (continuity_corrected(spec)) return("Remove 'options > proportions_formula': a continuity-corrected test is worked out from R's corrected test itself, not from an uncorrected formula.")
  if (identical(spec$options$method, "simulation")) {
    return(paste0(
      "'options > proportions_formula' only applies when power is calculated by formula; ",
      "remove it or remove 'options > method' 'simulation'."
    ))
  }
  character()
}

# pwrss's one-sided tests (one proportion, McNemar, Fisher's exact test,
# two correlations, dependent correlations, logistic and Poisson
# regression, Welch's t-test by formula, a planned contrast) run in the direction of the
# specified effect, so a one-sided test pointing the
# other way can't be computed with them.
check_direction_allowed <- function(spec) {
  alternative <- spec$target_test$alternative %||% "two_sided"
  one_sided <- c("one_proportion", "mcnemar", "independent_t", "two_proportions", "two_correlations",
                 dependent_correlation_templates(), "single_predictor", if (identical(spec$design, "logistic_regression")) "interaction", "growth_curve",
                 "single_predictor_count", "one_variance", "two_variances", "repeated_measures_correlation",
                 "cluster_randomised", "multisite", "group_treatment", "oneway_contrast", "t", "z")
  if (alternative == "two_sided" || !spec$template %in% one_sided) {
    return(character())
  }
  pop <- spec$population
  # Generic tests: only the power for a given noncentrality has a direction
  # to check; the noncentrality needed is solved in the direction asked.
  if (identical(spec$design, "generic_test") && spec$goal$type != "power") {
    return(character())
  }
  diff <- switch(
    spec$template,
    t = ,
    z = pop$ncp,
    one_proportion = pop$p - pop$p0,
    mcnemar = pop$p_second_only - pop$p_first_only,
    two_correlations = pop$r2 - pop$r1,
    overlapping_correlations = ,
    nonoverlapping_correlations = dependent_correlation_difference(spec),
    # "greater" means the odds go up with X (odds ratio above 1).
    single_predictor = log(pop$odds_ratio),
    # "greater" means X's odds ratio rises with W (a ratio above 1).
    interaction = log(pop$odds_ratio_xw),
    # "greater" means group 2 changes faster than group 1.
    growth_curve = pop$slope_difference,
    # "greater" means the event rate goes up with X (rate ratio above 1),
    # or, for the zero part of a zero-inflated model, the odds of an extra
    # zero do.
    single_predictor_count = if (identical(spec$target_test$effect, "zero_odds_ratio")) log(pop$zero_odds_ratio %||% 1) else log(pop$rate_ratio),
    # "greater" means the variance is the larger one: Y's against the fixed
    # value, or the first group's against the second.
    one_variance = pop$var - pop$var0,
    two_variances = pop$var1 - pop$var2,
    # "greater" means the weighted sum of the means is above 0.
    oneway_contrast = sum(as.numeric(unlist(spec$target_test$weights)) * as.numeric(unlist(pop$means))),
    # "greater" means the two scores rise together within people.
    repeated_measures_correlation = pop$r,
    # "greater" means the second condition's mean is higher.
    cluster_randomised = ,
    multisite = ,
    group_treatment = if (identical(pop$metric, "proportion")) pop$p2 - pop$p1 else pop$d,
    two_proportions = if (identical(spec$target_test$method, "fisher_exact")) pop$p2 - pop$p1,
    independent_t = if (identical(spec$target_test$method, "welch_t") &&
      !identical(spec$options$method, "simulation")) pop$d
  )
  if (is.null(diff) || diff == 0 || (alternative == "greater") == (diff > 0)) {
    return(character())
  }
  sprintf(
    paste0(
      "'target_test > alternative' is '%s', but the effect you specified goes ",
      "the other way. A one-sided test against the expected direction can't be ",
      "calculated for this test; use 'two_sided', or check the population values."
    ),
    alternative
  )
}

# Participants and items in two conditions (mixed_model) ------------------------

# Items between conditions are split in half, so their number must be
# even; a by-item condition slope exists only when every item is in both
# conditions.
check_crossed_two_condition <- function(spec) {
  pop <- spec$population
  within <- identical(pop$item_design %||% "between", "within")
  problems <- character()
  # The number of items as the sample size: the participants are given,
  # and the items are what the goal finds or fixes.
  if (identical(spec$goal$unit, "items")) {
    if (is.null(pop$participants)) {
      problems <- c(problems, "With the number of items as the sample size ('goal > unit' \"items\"), give 'population > participants', the participants you will have.")
    } else if (identical(spec$variables$X$type, "between_factor") && pop$participants %% 2 == 1) {
      problems <- c(problems, sprintf("'population > participants' is %s, but with the conditions between participants half go in each, so it must be even.", format_number(pop$participants)))
    }
    if (!is.null(pop$items)) {
      problems <- c(problems, "With the number of items as the sample size, 'goal > n' is the number of items: remove 'population > items'.")
    }
    if (!is.null(spec$options$attrition)) {
      problems <- c(problems, "'options > attrition' is for participants who drop out; with the number of items as the sample size, give the participants you expect to analyse.")
    }
    return(problems)
  }
  if (is.null(pop$items)) problems <- c(problems, "Give 'population > items', the number of items each participant responds to.")
  if (!is.null(pop$participants)) {
    problems <- c(problems, "'population > participants' is for 'goal > unit' \"items\" (the number of items as the sample size); here 'goal > n' is the participants, so remove it.")
  }
  if (!within && !is.null(pop$items) && pop$items %% 2 == 1) {
    problems <- c(problems, sprintf(
      "'population > items' is %s, but with each item in one condition half the items go in each, so the number must be even.",
      format_number(pop$items)
    ))
  }
  if (!within && !is.null(pop$sd_item_slope)) {
    problems <- c(problems, paste0(
      "'population > sd_item_slope' only applies when every item appears in both conditions ",
      "('population > item_design' \"within\"); remove it, or set item_design to \"within\"."
    ))
  }
  # Conditions between participants: each participant is in one condition,
  # so there is no participant condition slope (nor its correlation).
  if (identical(spec$variables$X$type, "between_factor")) {
    for (key in c("sd_participant_slope", "r_participant")) {
      if (!is.null(pop[[key]])) {
        problems <- c(problems, sprintf(paste0(
          "'population > %s' only applies when every participant takes part in both conditions; ",
          "with the conditions between participants each has one condition, so remove it."), key))
      }
    }
  } else if (is.null(pop$sd_participant_slope)) {
    problems <- c(problems, paste0(
      "Give 'population > sd_participant_slope', how much the difference between conditions varies across participants ",
      "(0 if it doesn't), or make X a between factor if each participant is in one condition."))
  }
  problems
}

# A predictor measured on each item (E67): a score outcome takes a
# residual SD and Satterthwaite's test; a yes/no outcome a probability and
# glmer's tests.
check_item_predictor <- function(spec) {
  pop <- spec$population
  binary <- identical(spec$variables$Y$type, "binary")
  problems <- character()
  if (!is.null(pop$sd_item_slope) && !identical(pop$x_level, "trial")) {
    problems <- c(problems, "'population > sd_item_slope' is how much X's effect varies between items, which needs X to vary within items: set 'population > x_level' to \"trial\", or remove it.")
  }
  if (binary) {
    if (!identical(pop$metric, "probability") || is.null(pop$probability)) {
      problems <- c(problems, "With a yes/no outcome, set 'population > metric' to \"probability\" and give 'population > probability', the chance of 'yes' at the items' average X.")
    }
    if (!is.null(pop$sd_residual)) problems <- c(problems, "A yes/no outcome has no residual SD: remove 'population > sd_residual'.")
    allowed <- c("wald", "likelihood_ratio")
  } else {
    if (is.null(pop$sd_residual)) problems <- c(problems, "Give 'population > sd_residual'.")
    if (!is.null(pop$probability)) problems <- c(problems, "'population > probability' is for a yes/no outcome; remove it.")
    allowed <- "satterthwaite_t"
  }
  if (!spec$target_test$method %in% allowed) {
    problems <- c(problems, sprintf("'target_test > method' should be %s for this outcome.", paste(sprintf("\"%s\"", allowed), collapse = " or ")))
  }
  problems
}

# People in groups (E62): a score outcome takes a residual SD and
# Satterthwaite's test; a yes/no outcome a probability and glmer's tests.
check_two_level <- function(spec) {
  pop <- spec$population
  binary <- identical(spec$variables$Y$type, "binary")
  problems <- character()
  if (binary) {
    if (!identical(pop$metric, "probability") || is.null(pop$probability)) {
      problems <- c(problems, "With a yes/no outcome, set 'population > metric' to \"probability\" and give 'population > probability', the chance of 'yes' for a typical group at the average X and W.")
    }
    if (!is.null(pop$sd_residual)) problems <- c(problems, "A yes/no outcome has no residual SD: remove 'population > sd_residual'.")
    allowed <- c("wald", "likelihood_ratio")
  } else {
    if (!identical(pop$metric, "raw")) problems <- c(problems, "With a score outcome, set 'population > metric' to \"raw\".")
    if (is.null(pop$sd_residual)) problems <- c(problems, "Give 'population > sd_residual', how much people differ within a group.")
    if (!is.null(pop$probability)) problems <- c(problems, "'population > probability' is for a yes/no outcome; remove it.")
    allowed <- "satterthwaite_t"
  }
  if (!spec$target_test$method %in% allowed) {
    problems <- c(problems, sprintf("'target_test > method' should be %s for this outcome.", paste(sprintf("\"%s\"", allowed), collapse = " or ")))
  }
  # Three levels: groups_per_site makes the design three-level, and then
  # the site's predictor and SDs are needed; without it they don't apply.
  three <- !is.null(pop$groups_per_site)
  site_keys <- c("b_Z", "b_XZ", "sd_site")
  if (three) {
    missing <- site_keys[vapply(site_keys, function(k) is.null(pop[[k]]), logical(1))]
    if (length(missing)) {
      problems <- c(problems, sprintf("With the groups in sites ('population > groups_per_site'), give %s.",
        paste(sprintf("'population > %s'", missing), collapse = ", ")))
    }
    if (is.null(spec$variables$Z)) problems <- c(problems, "With the groups in sites, give 'variables > Z', the predictor measured on each site.")
  } else {
    extra <- intersect(c(site_keys, "sd_site_slope"), names(pop))
    if (length(extra)) {
      problems <- c(problems, sprintf("%s only apply when the groups are in sites: give 'population > groups_per_site', or remove them.",
        paste(sprintf("'population > %s'", extra), collapse = ", ")))
    }
    if (spec$target_test$effect %in% c("site_effect", "site_interaction", "both_interactions")) {
      problems <- c(problems, sprintf("'target_test > effect' \"%s\" needs the groups in sites: give 'population > groups_per_site' and the site's predictor.",
        spec$target_test$effect))
    }
  }
  problems
}

# Three levels (E68): the shares of variance leave some within groups;
# half of what is assigned goes in each condition, so that number is even;
# an effect can vary only across the levels above the one assigned.
check_three_level <- function(spec) {
  pop <- spec$population
  problems <- character()
  binary <- identical(spec$variables$Y$type, "binary")
  score_keys <- c("d", "icc_site", "icc_group", "icc_effect_site", "icc_effect_group")
  binary_keys <- c("probabilities", "sd_site", "sd_group", "sd_effect_site", "sd_effect_group")
  if (binary) {
    if (!identical(pop$metric, "probability") || length(unlist(pop$probabilities)) != 2) {
      problems <- c(problems, "With a yes/no outcome, set 'population > metric' to \"probability\" and give 'population > probabilities', the chance of 'yes' in each condition for a typical site and group.")
    }
    for (key in c("sd_site", "sd_group")) {
      if (is.null(pop[[key]])) problems <- c(problems, sprintf("Give 'population > %s', on the log-odds scale (0 if they don't differ).", key))
    }
    wrong <- intersect(score_keys, names(pop))
    allowed <- c("wald", "likelihood_ratio")
  } else {
    if (!identical(pop$metric, "standardised")) problems <- c(problems, "With a score outcome, set 'population > metric' to \"standardised\".")
    for (key in c("d", "icc_site", "icc_group")) {
      if (is.null(pop[[key]])) problems <- c(problems, sprintf("Give 'population > %s'.", key))
    }
    wrong <- intersect(binary_keys, names(pop))
    allowed <- "satterthwaite_t"
  }
  for (key in wrong) {
    problems <- c(problems, sprintf("'population > %s' is for a %s outcome; remove it.", key, if (binary) "score" else "yes/no"))
  }
  if (!spec$target_test$method %in% allowed) {
    problems <- c(problems, sprintf("'target_test > method' should be %s for this outcome.", paste(sprintf("\"%s\"", allowed), collapse = " or ")))
  }
  effect_site <- if (binary) "sd_effect_site" else "icc_effect_site"
  effect_group <- if (binary) "sd_effect_group" else "icc_effect_group"
  if (!binary && !is.null(pop$icc_site) && !is.null(pop$icc_group) && pop$icc_site + pop$icc_group >= 1) {
    problems <- c(problems, sprintf("'population > icc_site' and 'icc_group' add up to %s, but together they must be below 1: some of the variance lies between people in the same group.",
      format_number(pop$icc_site + pop$icc_group)))
  }
  if (identical(pop$assignment, "group") && pop$groups_per_site %% 2 == 1) {
    problems <- c(problems, sprintf("With groups assigned within each site, half of each site's groups go in each condition, so 'population > groups_per_site' (%s) must be even.", format_number(pop$groups_per_site)))
  }
  if (identical(pop$assignment, "person") && pop$group_size %% 2 == 1) {
    problems <- c(problems, sprintf("With people assigned within each group, half of each group goes in each condition, so 'population > group_size' (%s) must be even.", format_number(pop$group_size)))
  }
  if (identical(pop$assignment, "site") && !is.null(pop[[effect_site]])) {
    problems <- c(problems, sprintf("'population > %s' is how much the effect varies between sites, which needs both conditions in every site: remove it when whole sites are assigned.", effect_site))
  }
  if (!identical(pop$assignment, "person") && !is.null(pop[[effect_group]])) {
    problems <- c(problems, sprintf("'population > %s' is how much the effect varies between groups, which needs both conditions in every group: remove it unless people are assigned within groups.", effect_group))
  }
  problems
}

# The outcome of the participants-and-items designs (E33, E63): a score,
# with means or a difference in its units, a residual SD and Satterthwaite's
# tests; or yes/no, with probabilities, no residual SD and glmer's tests.
check_crossed_outcome <- function(spec, conditions) {
  pop <- spec$population
  tt <- spec$target_test
  binary <- identical(spec$variables$Y$type, "binary")
  pairwise <- identical(tt$effect, "pairwise")
  k <- length(spec$variables$X$levels)
  problems <- character()
  score_values <- if (conditions) "means" else "difference"
  if (binary) {
    if (!identical(pop$metric, "probability")) {
      problems <- c(problems, "With a yes/no outcome, set 'population > metric' to \"probability\" and give the chance of 'yes' in each condition ('population > probabilities').")
    }
    if (length(unlist(pop$probabilities)) != k) {
      problems <- c(problems, sprintf("Give 'population > probabilities', the chance of 'yes' in each of the %d conditions for a typical participant and item.", k))
    }
    for (key in c(score_values, "sd_residual")) {
      if (!is.null(pop[[key]])) {
        problems <- c(problems, sprintf("'population > %s' is for a score outcome; with a yes/no outcome the conditions are given as probabilities and there is no residual SD, so remove it.", key))
      }
    }
    allowed <- c("wald", "likelihood_ratio")
  } else {
    if (!identical(pop$metric %||% "raw", "raw") || !is.null(pop$probabilities)) {
      problems <- c(problems, "'population > probabilities' and the metric \"probability\" are for a yes/no outcome; with a score, give the outcome's means and residual SD.")
    }
    for (key in c(score_values, "sd_residual")) {
      if (is.null(pop[[key]])) problems <- c(problems, sprintf("Give 'population > %s'.", key))
    }
    allowed <- if (pairwise || !conditions) "satterthwaite_t" else "satterthwaite_f"
  }
  if (!tt$method %in% allowed) {
    problems <- c(problems, sprintf("'target_test > method' should be %s for this outcome and test.",
      paste(sprintf("\"%s\"", allowed), collapse = " or ")))
  }
  problems
}

# Participants and items in three or more conditions (E63): a mean per
# condition, items split equally between the conditions (or every item in
# every condition, the only design with an item-by-condition SD), and for
# a pairwise comparison two of X's levels and the t test.
check_crossed_conditions <- function(spec) {
  pop <- spec$population
  tt <- spec$target_test
  levels <- unlist(spec$variables$X$levels)
  k <- length(levels)
  within <- identical(pop$item_design %||% "between", "within")
  problems <- character()
  if (!identical(spec$variables$Y$type, "binary") && length(unlist(pop$means)) != k) {
    problems <- c(problems, sprintf("'population > means' has %d values, but X has %d conditions: give one mean per condition, in the order of its levels.",
      length(unlist(pop$means)), k))
  }
  if (!within && pop$items %% k != 0) {
    problems <- c(problems, sprintf(
      "'population > items' is %s, but with each item in one condition the items are split equally between the %d conditions, so the number must be a multiple of %d.",
      format_number(pop$items), k, k))
  }
  if (!within && !is.null(pop$sd_item_condition)) {
    problems <- c(problems, paste0(
      "'population > sd_item_condition' only applies when every item appears in every condition ",
      "('population > item_design' \"within\"); remove it, or set item_design to \"within\"."))
  }
  if (identical(spec$variables$X$type, "between_factor")) {
    if (!is.null(pop$sd_participant_condition)) {
      problems <- c(problems, paste0("'population > sd_participant_condition' only applies when every participant takes part in every condition; ",
        "with the conditions between participants each has one condition, so remove it."))
    }
  } else if (is.null(pop$sd_participant_condition)) {
    problems <- c(problems, paste0("Give 'population > sd_participant_condition', how much participants' condition effects vary ",
      "(0 if they don't), or make X a between factor if each participant is in one condition."))
  }
  pairwise <- identical(tt$effect, "pairwise")
  problems <- c(problems, check_crossed_outcome(spec, conditions = TRUE))
  if (!pairwise && (!is.null(tt$comparison) || !is.null(tt$p_adjust))) {
    problems <- c(problems, paste0("'target_test > comparison' and 'target_test > p_adjust' only apply to a pairwise comparison ",
      "('target_test > effect' \"pairwise\"); remove them."))
  }
  if (pairwise) {
    pair <- unlist(tt$comparison)
    if (length(pair) != 2 || length(unique(pair)) != 2 || !all(pair %in% levels)) {
      problems <- c(problems, sprintf("'target_test > comparison' should name two different conditions of X (%s), the pair whose difference is tested.",
        paste(levels, collapse = ", ")))
    }
  }
  problems
}

# Logistic and Poisson regression ----------------------------------------------

# 'x_prob' (the proportion in X's second level) only means something for a
# yes/no X.
check_single_predictor_x <- function(spec) {
  if (!is.null(spec$population$x_prob) && !identical(spec$variables$X$type, "binary")) {
    return(sprintf(
      "'population > x_prob' is the proportion in the second group of a yes/no X, but %s is a score; remove 'x_prob', or make X binary.",
      var_label(spec, "X")
    ))
  }
  character()
}

# Moderation by a factor with three or more groups: one correlation (and,
# if given, one mean) per group; no reliabilities (the simulation draws the
# scores as measured).
check_group_moderator <- function(spec) {
  pop <- spec$population
  k <- length(spec$variables$A$levels)
  problems <- character()
  if (length(unlist(pop$r_xy)) != k) {
    problems <- c(problems, sprintf("'population > r_xy' needs one correlation for each of A's %d groups; it has %d.", k, length(unlist(pop$r_xy))))
  }
  if (!is.null(pop$means) && length(unlist(pop$means)) != k) {
    problems <- c(problems, sprintf("'population > means' needs one mean for each of A's %d groups; it has %d.", k, length(unlist(pop$means))))
  }
  if (any(vapply(c("X", "Y"), function(v) !is.null(spec$variables[[v]]$reliability), logical(1)))) {
    problems <- c(problems, "Reliability isn't used for moderation by groups: the simulation draws the scores as measured. Remove 'reliability'.")
  }
  problems
}

# Moderation with a yes/no outcome: the proportions of a yes/no X and W
# belong to yes/no variables, and the correlation between X and W to two
# scores (powerkit draws a yes/no X or W on its own).
check_logistic_interaction <- function(spec) {
  pop <- spec$population
  v <- spec$variables
  problems <- character()
  for (role in c("X", "W")) {
    field <- paste0(tolower(role), "_prob")
    if (!is.null(pop[[field]]) && !identical(v[[role]]$type, "binary")) {
      problems <- c(problems, sprintf("'population > %s' is the proportion in the second group of a yes/no %s, but %s is a score; remove it, or make %s binary.",
        field, role, var_label(spec, role), role))
    }
  }
  if (!is.null(pop$r_xw) && (identical(v$X$type, "binary") || identical(v$W$type, "binary"))) {
    problems <- c(problems, "'population > r_xw' (the correlation between X and W) is only used when both are scores: powerkit draws a yes/no X or W on its own. Remove it.")
  }
  problems
}

# Multinomial logistic regression: the outcome's categories, the shares in
# each (adding up to 1, one per category), the effect given one way only
# (the shares at the second point or the odds ratios, one per category but
# the first), and the category the Wald z test compares with the first.
check_multinomial <- function(spec) {
  pop <- spec$population
  levels <- unlist(spec$variables$Y$levels)
  k <- length(levels)
  label <- var_label(spec, "Y")
  second <- if (identical(spec$variables$X$type, "binary")) "X's second group" else "one SD above X's mean"
  problems <- character()
  shares <- function(field, where) {
    p <- as.numeric(unlist(pop[[field]]))
    if (length(p) != k) {
      return(sprintf("'population > %s' needs one share for each of %s's %d categories (%s), %s; it has %d.",
        field, label, k, paste(levels, collapse = ", "), where, length(p)))
    }
    if (abs(sum(p) - 1) > 1e-6) {
      return(sprintf("The shares in 'population > %s' (%s) add up to %s; they must add up to 1.",
        field, where, format_number(sum(p))))
    }
    character()
  }
  start <- if (identical(spec$variables$X$type, "binary")) "in X's first group" else "at X's mean"
  problems <- c(problems, shares("probabilities", start))
  given <- c(!is.null(pop$probabilities_second), !is.null(pop$odds_ratios))
  if (all(given)) {
    problems <- c(problems, "Give the effect once: either 'population > probabilities_second' (the shares at the second point) or 'population > odds_ratios', not both.")
  } else if (!any(given)) {
    problems <- c(problems, sprintf(
      "Give the effect: 'population > probabilities_second' (the share in each category %s) or 'population > odds_ratios' (each category's odds ratio against '%s').",
      second, levels[1]
    ))
  } else if (given[1]) {
    problems <- c(problems, shares("probabilities_second", second))
  } else if (length(unlist(pop$odds_ratios)) != k - 1) {
    problems <- c(problems, sprintf(
      "'population > odds_ratios' needs one odds ratio for each category but the first ('%s', the reference): %d for %s's %d categories; it has %d.",
      levels[1], k - 1, label, k, length(unlist(pop$odds_ratios))
    ))
  }
  wald <- identical(spec$target_test$method, "wald_z")
  category <- spec$target_test$category
  if (wald && is.null(category)) {
    problems <- c(problems, sprintf(
      "The Wald z test compares one category with the first ('%s'): name it in 'target_test > category' (one of %s).",
      levels[1], paste(levels[-1], collapse = ", ")
    ))
  } else if (wald && !isTRUE(category %in% levels[-1])) {
    problems <- c(problems, sprintf(
      "'target_test > category' is '%s', but it must be one of %s's categories other than the first ('%s', the reference): %s.",
      category, label, levels[1], paste(levels[-1], collapse = ", ")
    ))
  } else if (!wald && !is.null(category)) {
    problems <- c(problems, "'target_test > category' is only used by the Wald z test of one category ('target_test > method' \"wald_z\"); the likelihood-ratio test covers every category together. Remove it.")
  }
  problems
}

# Equivalence tests -------------------------------------------------------------

# An equivalence test shows that the true difference lies between -bound
# and +bound. If the expected difference is beyond the bound, TOSTER
# doesn't calculate power (power_t_TOST(): "True mean difference greater
# than bounds"), and it would be below alpha anyway. At the bound itself
# power is about alpha, however many people take part, so no sample size
# reaches a target power.
check_equivalence_test <- function(spec) {
  pop <- spec$population
  if (startsWith(spec$template, "noninf_")) {
    return(check_noninferiority(spec))
  }
  effect <- switch(
    spec$template,
    tost_paired = pop$dz,
    tost_correlation = pop$r,
    tost_two_proportions = if (!is.null(pop$p1) && !is.null(pop$p2)) pop$p2 - pop$p1,
    pop$d
  )
  # The smallest detectable effect of an equivalence test is the narrowest
  # bound it can show (sensitivity-search.R), so only then may the bound
  # be left out.
  sensitivity <- identical(spec$goal$type, "sensitivity")
  if (is.null(pop$bound) && is.null(pop$raw$bound) && !sensitivity) {
    return("Give the equivalence bound (population > bound, or population > raw > bound): the smallest difference that would matter.")
  }
  if (is.null(effect) || is.null(pop$bound) || sensitivity) {
    return(character())
  }
  outside <- abs(effect) > pop$bound + 1e-12
  at_bound <- abs(effect) >= pop$bound - 1e-12
  if (!outside && !(at_bound && identical(spec$goal$type, "sample_size"))) {
    return(character())
  }
  paste0(
    "The difference you expect is ", if (outside) "larger than" else "as large as",
    " the equivalence bound, so the study would be unlikely to show ",
    "equivalence however many people took part. Check the expected ",
    "difference and the bound: the expected difference has to lie inside the ",
    "bounds (0 means no difference)."
  )
}

# Non-inferiority: the expected effect has to be better than the margin
# (beyond it, the new condition is expected to be worse than allowed, and
# no study would show non-inferiority; pwrss would also test the wrong
# side). At the margin itself, power is about alpha.
check_noninferiority <- function(spec) {
  effect <- noninf_effect(spec)
  margin <- spec$population$margin
  if (is.null(effect) || length(effect) == 0 || is.null(margin)) {
    return(character())
  }
  beyond <- effect < -margin - 1e-12
  at <- effect <= -margin + 1e-12
  if (!beyond && !at) {
    return(character())
  }
  paste0(
    "The difference you expect is ", if (beyond) "worse than" else "exactly at",
    " the non-inferiority margin, so the study ", if (beyond) "couldn't" else "would be unlikely to",
    " show non-inferiority however many people took part. The expected difference has to be ",
    "better than minus the margin (0, no difference, is common); check its direction and ",
    "whether higher or lower values are better ('population > better')."
  )
}

# Clustered designs --------------------------------------------------------------

# Group sizes that vary: powertools' adjustment (its relative efficiency,
# re.clustsize.cont()) is an approximation that breaks down when they vary
# a lot, giving a value of 0 or below.
check_cluster_trial <- function(spec) {
  pop <- spec$population
  m_sd <- pop$cluster_size_sd %||% 0
  if (m_sd <= 0) {
    return(character())
  }
  # Yes/no outcome: multisite.bin() has no adjustment for groups of
  # different sizes, and crt.parallel.bin()'s (re.clustsize.bin()) is an
  # open question upstream (docs/upstream-questions.md), so groups of equal
  # size only.
  if (identical(pop$metric, "proportion")) {
    return(paste0(
      "For a yes/no outcome, powerkit plans for groups of the same size only: ",
      "remove 'population > cluster_size_sd' or set it to 0, and give the average group size."
    ))
  }
  # A multisite trial's adjustment uses the ICC of the effect (icc1).
  icc <- if (identical(spec$template, "multisite")) pop$icc_effect else pop$icc
  re <- quietly(powertools::re.clustsize.cont(m = pop$cluster_size, m.sd = m_sd, icc = icc))
  if (re > 0) {
    return(character())
  }
  sprintf(
    paste0(
      "'population > cluster_size_sd' (%s) is too large for an average group ",
      "size of %s: the adjustment for groups of different sizes isn't valid when ",
      "their sizes vary this much. Check the values, or plan with a smaller spread."
    ),
    format_number(m_sd), format_number(pop$cluster_size)
  )
}

# Structural equation models -----------------------------------------------------

# Model fit: the model is given either by its df or by the number of items
# and factors of a CFA, not both; each factor needs two items, and the
# model needs at least one degree of freedom to be tested.
check_sem <- function(spec) {
  pop <- spec$population
  if (identical(spec$template, "invariance")) {
    return(check_sem_invariance(spec))
  }
  if (identical(spec$template, "latent_regression")) {
    return(check_sem_latent_regression(spec))
  }
  if (identical(spec$template, "factor_correlation")) {
    return(character())
  }
  # The smallest detectable misfit searches the RMSEA, so only then may it
  # be left out (sensitivity-search.R).
  sensitivity <- identical(spec$goal$type, "sensitivity")
  if (is.null(pop[["rmsea"]]) && !sensitivity) {
    return("Give the model's RMSEA in the population ('population > rmsea'): the misfit the test should detect, or, for the test of not-close fit, how well you expect the model to fit.")
  }
  fit_problem <- if (sensitivity) character() else check_sem_fit_test(spec)
  if (sensitivity && identical(spec$target_test$method %||% "chi_square_exact_fit", "chi_square_exact_fit") && !is.null(pop$rmsea_null)) {
    fit_problem <- "'population > rmsea_null' is used only by the tests of close and not-close fit; remove it, or choose one of those tests."
  }
  if (length(fit_problem)) {
    return(fit_problem)
  }
  shape <- !is.null(pop$indicators) || !is.null(pop$factors)
  if (!is.null(pop$df) && shape) {
    return(paste0(
      "Give either 'population > df' or 'population > indicators' and ",
      "'population > factors', not both."
    ))
  }
  if (!is.null(pop$df)) {
    return(character())
  }
  if (is.null(pop$indicators) || is.null(pop$factors)) {
    return(paste0(
      "Give the model's degrees of freedom ('population > df'), or both the number of ",
      "items ('population > indicators') and of factors ('population > factors')."
    ))
  }
  if (pop$indicators < 2 * pop$factors) {
    return(sprintf(
      "%s items can't measure %s factors: each factor needs at least two items (three for a model with one factor).",
      format_number(pop$indicators), format_number(pop$factors)
    ))
  }
  df <- sem_df(spec)
  if (df < 1) {
    return(sprintf(
      paste0(
        "A model with %s items on %s factor%s has %s degrees of freedom, so its fit can't be ",
        "tested. Add items: a single factor needs at least four."
      ),
      format_number(pop$indicators), format_number(pop$factors),
      if (pop$factors == 1) "" else "s", format_number(df)
    ))
  }
  character()
}

# The tests of close and not-close fit: the population RMSEA on the side
# of rmsea_null that the alternative hypothesis states.
check_sem_fit_test <- function(spec) {
  pop <- spec$population
  method <- spec$target_test$method %||% "chi_square_exact_fit"
  null <- pop$rmsea_null %||% 0.05
  if (identical(method, "chi_square_exact_fit")) {
    if (!is.null(pop$rmsea_null)) {
      return("'population > rmsea_null' is used only by the tests of close and not-close fit; remove it, or choose one of those tests.")
    }
    return(character())
  }
  if (identical(method, "chi_square_close_fit") && pop$rmsea <= null) {
    return(sprintf(paste0(
      "The test of close fit asks whether the model's RMSEA is above %s, so the population RMSEA must be above it (you gave %s). ",
      "To show that a model fits closely, choose the test of not-close fit instead."), format_number(null), format_number(pop$rmsea)))
  }
  if (identical(method, "chi_square_not_close_fit") && pop$rmsea >= null) {
    return(sprintf(paste0(
      "The test of not-close fit asks whether the model's RMSEA is below %s, so the population RMSEA must be below it (you gave %s). ",
      "To detect misfit, choose the test of close or exact fit instead."), format_number(null), format_number(pop$rmsea)))
  }
  character()
}

# Invariance: the values that set the difference belong to the level
# tested, and at least one item must stay invariant (if every item
# differed alike, the difference would be one in the factor itself).
check_sem_invariance <- function(spec) {
  pop <- spec$population
  metric <- identical(pop$level, "metric")
  over_time <- identical(pop$over, "occasions")
  if (over_time && is.null(pop$stability)) {
    return(paste0(
      "Invariance over two occasions needs the factor's correlation between them ",
      "('population > stability'): how stable people's standing is from one occasion to the next."
    ))
  }
  if (!over_time && !is.null(pop$stability)) {
    return("'population > stability' is only used for invariance over occasions ('population > over' 'occasions'); remove it.")
  }
  if (over_time && !is.null(spec$options$allocation_ratio)) {
    return("Invariance over occasions measures the same people every time, so there are no groups to split: remove 'options > allocation_ratio'.")
  }
  if (over_time && !is.null(pop$n_groups)) {
    return("'population > n_groups' is only used for invariance across groups; over occasions, give 'population > n_occasions'.")
  }
  if (!over_time && !is.null(pop$n_occasions)) {
    return("'population > n_occasions' is only used for invariance over occasions ('population > over' 'occasions'); across groups, give 'population > n_groups'.")
  }
  if ((pop$n_groups %||% 2) > 2 && !identical(as.numeric(allocation_ratio(spec)), 1)) {
    return("With three or more groups, the groups are equal in size: remove 'options > allocation_ratio' (or set it to 1), which is for two groups.")
  }
  several <- (pop$factors %||% 1) > 1
  if (several && is.null(pop$factor_correlation)) {
    return("With two or more factors, give the correlation between them ('population > factor_correlation').")
  }
  if (!several && !is.null(pop$factor_correlation)) {
    return("'population > factor_correlation' is only used with two or more factors ('population > factors'); remove it.")
  }
  if (metric && (is.null(pop$loading_group2) || !is.null(pop$intercept_difference))) {
    return(paste0(
      "Metric invariance is about loadings: give the loading of the items that differ in ",
      "the second group ('population > loading_group2'), and no 'intercept_difference'."
    ))
  }
  if (!metric && (is.null(pop$intercept_difference) || !is.null(pop$loading_group2))) {
    return(paste0(
      "Scalar invariance is about intercepts: give how far the intercepts of the items that ",
      "differ are shifted in the second group ('population > intercept_difference'), and no 'loading_group2'."
    ))
  }
  if (pop$noninvariant >= pop$indicators) {
    return(sprintf(
      paste0(
        "%s of %s items differ between the groups. At least one item must be the same in every ",
        "group: if every item differed alike, the difference would be one in the factor itself, ",
        "which invariance testing can't tell apart."
      ),
      format_number(pop$noninvariant), format_number(pop$indicators)
    ))
  }
  character()
}

# Latent regression: the slope tested exists, and the slopes and the
# predictors' correlation describe a possible population (the explained
# variance of the outcome below 1, the correlations a valid matrix).
check_sem_latent_regression <- function(spec) {
  pop <- spec$population
  slopes <- unlist(pop$slopes)
  k <- length(slopes)
  tested <- pop$tested %||% 1L
  if (tested > k) {
    return(sprintf(
      "'population > tested' is %s, but there %s only %s slope%s.",
      format_number(tested), if (k == 1) "is" else "are", format_number(k), if (k == 1) "" else "s"
    ))
  }
  r <- pop$predictor_correlation %||% 0
  if (k > 1) {
    rxx <- sem_predictor_correlations(k, r)
    if (min(eigen(rxx, symmetric = TRUE, only.values = TRUE)$values) <= 0) {
      return(sprintf(
        "%s predictors can't all correlate %s with each other: below %s, the correlations contradict each other.",
        format_number(k), format_number(r), format_number(round(-1 / (k - 1), 3))
      ))
    }
  } else {
    rxx <- matrix(1)
  }
  r2 <- as.numeric(t(slopes) %*% rxx %*% slopes)
  if (r2 >= 1) {
    return(sprintf(
      paste0(
        "These slopes and correlations would explain %s%% of the outcome's variance, which is ",
        "impossible. Lower the slopes, or the correlation between the predictors if they share ",
        "the same direction."
      ),
      format_number(round(100 * r2))
    ))
  }
  character()
}

# Basic tests ----------------------------------------------------------------

# A chi-square test given by Cohen's w: worked out by formula, as in
# G*Power; a simulation needs the proportions to draw from.
check_chisq_w <- function(spec) {
  if (identical(spec$options$method, "simulation")) {
    return("With Cohen's w, power is worked out by formula; a simulation needs the proportions ('population > metric' \"proportion\").")
  }
  character()
}

check_basic_test <- function(spec) {
  switch(
    spec$template,
    chi_square_independence = if (chisq_by_w(spec)) check_chisq_w(spec) else check_probability_table(spec),
    chi_square_gof = if (chisq_by_w(spec)) check_chisq_w(spec) else check_gof_probabilities(spec),
    mcnemar = check_discordant_proportions(spec),
    manova = if (manova_by_v(spec)) check_manova_v(spec) else check_manova(spec),
    hotelling_one = check_hotelling_one(spec),
    overlapping_correlations = ,
    nonoverlapping_correlations = check_dependent_correlations(spec),
    proportion_trend = check_proportion_trend(spec),
    character()
  )
}

# The Cochran-Armitage test: one proportion and (if given) one score per
# group, in the order of the groups; the scores must not all be the same,
# or there is no trend to test.
check_proportion_trend <- function(spec) {
  k <- length(spec$variables$X$levels)
  pop <- spec$population
  problems <- character()
  if (length(pop$proportions) != k) {
    problems <- c(problems, sprintf(
      "'population > proportions' should have one proportion per group: X has %d levels, and %d proportions were given.",
      k, length(pop$proportions)))
  }
  if (!is.null(pop$scores)) {
    scores <- as.numeric(unlist(pop$scores))
    if (length(scores) != k) {
      problems <- c(problems, sprintf(
        "'population > scores' should have one score per group: X has %d levels, and %d scores were given.", k, length(scores)))
    } else if (length(unique(scores)) < 2) {
      problems <- c(problems, "'population > scores' are all the same, so there is no order to test a trend along: give each group its score (for example its dose).")
    }
  }
  if (identical(spec$options$method, "exact")) {
    problems <- c(problems, "'options > method' 'exact' isn't available for the Cochran-Armitage test: it is simulated. Remove 'options > method'.")
  }
  problems
}

# Unequal groups in a trend test (options > group_ratio): the
# Jonckheere-Terpstra and Cochran-Armitage tests only, one whole number per
# group in the groups' order.
unequal_groups <- function(spec) {
  !is.null(spec$options$group_ratio) && (jonckheere_test(spec) || proportion_trend(spec) || mixed_unequal_groups(spec) ||
    identical(spec$template, "group_moderator"))
}

# A mixed design (A between, B within) with unequal groups.
mixed_unequal_groups <- function(spec) {
  !is.null(spec$options$group_ratio) && identical(spec$design, "factorial_anova") && spec$template %in% c("mixed", "2x2_mixed")
}

group_ratio_vector <- function(spec) as.numeric(unlist(spec$options$group_ratio))

check_group_ratio_allowed <- function(spec) {
  ratio <- spec$options$group_ratio
  if (is.null(ratio)) {
    return(character())
  }
  mixed <- mixed_unequal_groups(spec)
  if (!jonckheere_test(spec) && !proportion_trend(spec) && !mixed && !identical(spec$template, "group_moderator")) {
    return(paste0(
      "'options > group_ratio' only applies to the trend tests (the Jonckheere-Terpstra ",
      "and Cochran-Armitage tests), to mixed designs (a between factor A by a within factor B) and to moderation by groups. Remove it."
    ))
  }
  if (mixed) {
    # Unequal groups in a mixed design are simulated (Spower and afex):
    # Superpower's exact method takes equal groups only.
    if (identical(spec$goal$type, "sensitivity")) {
      return("The smallest detectable effect isn't available with unequal groups: it uses Superpower's exact method, which takes equal groups only. Under \u201cWhat do you want to find out?\u201d, choose the power at a given sample size, or the sample size you need.")
    }
    if (identical(spec$options$method, "exact")) {
      return("'options > method' 'exact' isn't available with unequal groups: Superpower's exact method takes equal groups only, so power is simulated. Remove 'options > method'.")
    }
  }
  k <- length(if (proportion_trend(spec)) spec$variables$X$levels else spec$variables$A$levels)
  if (length(ratio) != k) {
    return(sprintf(
      "'options > group_ratio' should have one number per group: there are %d groups, and %d numbers were given.",
      k, length(ratio)
    ))
  }
  character()
}

# The scores of a trend in proportions: those given, or 1, 2, ..., k
# (prop.trend.test()'s default).
trend_scores <- function(spec) {
  scores <- spec$population$scores
  if (is.null(scores)) seq_along(spec$population$proportions) else as.numeric(unlist(scores))
}

# The Jonckheere-Terpstra test is for groups in order: the one-way
# between-participants template, with its means (not eta-squared).
check_jonckheere <- function(spec) {
  if (!jonckheere_test(spec)) {
    return(character())
  }
  if (!identical(spec$template, "oneway_between")) {
    return("The Jonckheere-Terpstra test is for three or more groups of different people in a set order (template 'oneway_between').")
  }
  if (identical(spec$target_test$effect, "pairwise")) {
    return("The Jonckheere-Terpstra test tests a trend across all the groups, not one pair: set 'target_test > effect' to \"main_effect_A\".")
  }
  character()
}

# MANOVA: one row of means per group and one mean per outcome, outcomes
# named Y1, Y2, ... in order, one SD per outcome, and a correlation that
# gives a valid covariance matrix (with the same correlation between every
# pair of p outcomes, it must be above -1 / (p - 1)).
manova_outcomes <- function(spec) {
  sort(grep("^Y[1-9]$", names(spec$variables), value = TRUE))
}

# The number of groups: A's levels, or with a second factor B every
# combination of A and B.
manova_groups <- function(spec) {
  length(spec$variables$A$levels) * if (is.null(spec$variables$B)) 1L else length(spec$variables$B$levels)
}

check_manova <- function(spec) {
  pop <- spec$population
  outcomes <- manova_outcomes(spec)
  p <- length(outcomes)
  k <- manova_groups(spec)
  two <- !is.null(spec$variables$B)
  problems <- character()
  if (!identical(outcomes, paste0("Y", seq_len(p)))) {
    problems <- c(problems, sprintf("The outcomes should be named Y1 to Y%d, with none missing.", p))
  }
  if (!two && !identical(spec$target_test$effect, "main_effect_A")) {
    problems <- c(problems, "With one factor the test is of A ('target_test > effect' \"main_effect_A\"); B's effect and the interaction need a second factor B.")
  }
  if (length(pop$means) != k) {
    problems <- c(problems, if (two) {
      sprintf("'population > means' should have one row per combination of A and B (%d), A's levels outer; it has %d.", k, length(pop$means))
    } else {
      sprintf("'population > means' should have one row per group of A (%d); it has %d.", k, length(pop$means))
    })
  }
  if (any(lengths(pop$means) != p)) {
    problems <- c(problems, sprintf("Each row of 'population > means' should have one mean per outcome (%d).", p))
  }
  if (length(pop$sds) != p) {
    problems <- c(problems, sprintf("'population > sds' should have one SD per outcome (%d); it has %d.", p, length(pop$sds)))
  }
  if (!is.null(pop$score_shape) && !permanova_test(spec)) {
    problems <- c(problems, "'population > score_shape' is only used by PERMANOVA ('target_test > method' \"permanova\"); MANOVA's test of Pillai's trace assumes multivariate normal scores. Remove it, or choose PERMANOVA.")
  }
  if (permanova_test(spec) && !identical(pop$score_shape %||% "normal", "normal") && pop$r < 0) {
    problems <- c(problems, paste0(
      "For PERMANOVA with scores that aren't normal, the correlation between the outcomes ('population > r') must be at least 0: ",
      "powerkit draws each score as the person's common level plus a deviation, so the correlation is the share of the variance they share."))
  }
  if (p > 1 && pop$r <= -1 / (p - 1)) {
    problems <- c(problems, sprintf(
      "With %d outcomes, the correlation between every pair can't be %s or lower (it must be above %s), or the outcomes couldn't all be correlated that way at once.",
      p, format_number(-1 / (p - 1)), format_number(round(-1 / (p - 1), 3))))
  }
  problems
}

# MANOVA given by Pillai's V: V lies between 0 and s, the smaller of the
# number of outcomes and the effect's degrees of freedom; the formula has
# no simulation, and PERMANOVA needs the means and the scores' shape.
check_manova_v <- function(spec) {
  outcomes <- manova_outcomes(spec)
  p <- length(outcomes)
  two <- !is.null(spec$variables$B)
  problems <- character()
  if (!identical(outcomes, paste0("Y", seq_len(p)))) {
    problems <- c(problems, sprintf("The outcomes should be named Y1 to Y%d, with none missing.", p))
  }
  if (!two && !identical(spec$target_test$effect, "main_effect_A")) {
    problems <- c(problems, "With one factor the test is of A ('target_test > effect' \"main_effect_A\"); B's effect and the interaction need a second factor B.")
  }
  if (permanova_test(spec)) {
    problems <- c(problems, "PERMANOVA needs the groups' means and the shape of the scores; Pillai's V gives MANOVA's test of Pillai's trace only.")
  }
  if (identical(spec$options$method, "simulation")) {
    problems <- c(problems, "With Pillai's V, power is worked out by formula; a simulation needs the groups' means ('population > metric' \"raw\").")
  }
  s <- min(p, manova_effect_df(spec))
  v <- spec$population$pillai_v
  if (is.numeric(v) && v >= s) {
    problems <- c(problems, sprintf(
      "Pillai's V must be less than %d here, the smaller of the number of outcomes (%d) and the effect's degrees of freedom (%d); it is %s.",
      s, p, manova_effect_df(spec), format_number(v)))
  }
  problems
}

# One-sample Hotelling's T-squared: one mean and one fixed value per
# outcome, outcomes Y1, Y2, ... in order, one SD per outcome, and a
# correlation that gives a valid covariance matrix (as for MANOVA).
check_hotelling_one <- function(spec) {
  pop <- spec$population
  outcomes <- manova_outcomes(spec)
  p <- length(outcomes)
  problems <- character()
  if (!identical(outcomes, paste0("Y", seq_len(p)))) {
    problems <- c(problems, sprintf("The outcomes should be named Y1 to Y%d, with none missing.", p))
  }
  for (field in c("means", "mu0", "sds")) {
    if (length(pop[[field]]) != p) {
      problems <- c(problems, sprintf("'population > %s' should have one value per outcome (%d); it has %d.", field, p, length(pop[[field]])))
    }
  }
  if (p > 1 && pop$r <= -1 / (p - 1)) {
    problems <- c(problems, sprintf(
      "With %d outcomes, the correlation between every pair can't be %s or lower (it must be above %s), or the outcomes couldn't all be correlated that way at once.",
      p, format_number(-1 / (p - 1)), format_number(round(-1 / (p - 1), 3))))
  }
  problems
}

# Dependent correlations (one group): X with Y against X with Z
# (overlapping), or X1 with Y1 against X2 with Y2 (non-overlapping).
dependent_correlation_templates <- function() {
  c("overlapping_correlations", "nonoverlapping_correlations")
}

# The correlation matrix of the variables, in pwrss's order (X, Y, Z; or
# X1, Y1, X2, Y2).
dependent_correlation_matrix <- function(spec) {
  pop <- spec$population
  if (spec$template == "overlapping_correlations") {
    r <- matrix(c(
      1, pop$r_X_Y, pop$r_X_Z,
      pop$r_X_Y, 1, pop$r_Y_Z,
      pop$r_X_Z, pop$r_Y_Z, 1
    ), nrow = 3)
    dimnames(r) <- list(c("X", "Y", "Z"), c("X", "Y", "Z"))
    return(r)
  }
  r <- matrix(c(
    1, pop$r_X1_Y1, pop$r_X1_X2, pop$r_X1_Y2,
    pop$r_X1_Y1, 1, pop$r_Y1_X2, pop$r_Y1_Y2,
    pop$r_X1_X2, pop$r_Y1_X2, 1, pop$r_X2_Y2,
    pop$r_X1_Y2, pop$r_Y1_Y2, pop$r_X2_Y2, 1
  ), nrow = 4)
  dimnames(r) <- list(c("X1", "Y1", "X2", "Y2"), c("X1", "Y1", "X2", "Y2"))
  r
}

# The second compared correlation minus the first: r_X_Z - r_X_Y, or
# r_X2_Y2 - r_X1_Y1 ("greater" means the second is larger).
dependent_correlation_difference <- function(spec) {
  pop <- spec$population
  if (spec$template == "overlapping_correlations") pop$r_X_Z - pop$r_X_Y else pop$r_X2_Y2 - pop$r_X1_Y1
}

check_dependent_correlations <- function(spec) {
  r <- dependent_correlation_matrix(spec)
  if (min(eigen(r, symmetric = TRUE, only.values = TRUE)$values) <= 1e-8) {
    return(paste0(
      "These correlations are impossible together: no population could have all of them at once. ",
      "Change one or more of them (the correlations that aren't compared are often the ones to check)."
    ))
  }
  # pwrss's Steiger test has no power for two equal correlations with a
  # two-sided test (there is no difference to detect).
  if (identical(spec$goal$type, "power") && abs(dependent_correlation_difference(spec)) < 1e-12 &&
    identical(spec$target_test$alternative %||% "two_sided", "two_sided")) {
    compared <- if (spec$template == "overlapping_correlations") "r_X_Y and r_X_Z" else "r_X1_Y1 and r_X2_Y2"
    return(sprintf(
      "The two correlations compared (%s) are equal, so a two-sided test has no difference to detect and its power can't be calculated. Give them different values (for a Type I error check, use a one-sided test).",
      compared
    ))
  }
  character()
}

# The two discordant proportions are parts of one population, so together
# they can't exceed 1.
check_discordant_proportions <- function(spec) {
  pop <- spec$population
  total <- pop$p_first_only + pop$p_second_only
  if (total > 1) {
    return(sprintf(
      "'population > p_first_only' and 'p_second_only' add up to %s, but together they can't be more than 1 (they are proportions of the same people).",
      format_number(total)
    ))
  }
  character()
}

# Goodness of fit: one proportion per level of Y, adding up to 1, and the
# same for the fixed proportions if given.
check_gof_probabilities <- function(spec) {
  pop <- spec$population
  k <- length(spec$variables$Y$levels)
  problems <- character()
  for (name in c("probabilities", "null_probabilities")) {
    p <- as.numeric(unlist(pop[[name]]))
    if (length(p) == 0) next
    if (length(p) != k) {
      problems <- c(problems, sprintf(
        "'population > %s' has %d values, but %s has %d levels. Give one proportion for each level, in the same order.",
        name, length(p), var_label(spec, "Y"), k
      ))
    } else if (abs(sum(p) - 1) > 1e-6) {
      problems <- c(problems, sprintf(
        "'population > %s' must add up to 1, but they add up to %s.",
        name, format_number(round(sum(p), 6))
      ))
    }
  }
  problems
}

check_probability_table <- function(spec) {
  rows <- spec$population$probabilities
  widths <- lengths(rows)
  if (length(unique(widths)) != 1) {
    return(paste0(
      "'population > probabilities' must be a table: every row needs the same ",
      "number of entries (one per level of Y). The rows have ",
      paste(widths, collapse = ", "), " entries."
    ))
  }
  p <- matrix(as.numeric(unlist(rows)), nrow = length(rows), byrow = TRUE)
  problems <- character()
  n_x <- length(spec$variables$X$levels)
  n_y <- length(spec$variables$Y$levels)
  if (nrow(p) != n_x || ncol(p) != n_y) {
    problems <- c(problems, sprintf(
      "'population > probabilities' is %d x %d, but %s has %d levels (rows) and %s has %d levels (columns).",
      nrow(p), ncol(p), var_label(spec, "X"), n_x, var_label(spec, "Y"), n_y
    ))
  }
  total <- sum(p)
  if (abs(total - 1) > 1e-6) {
    problems <- c(problems, sprintf(
      "'population > probabilities' must add up to 1, but they add up to %s. Each cell is the proportion of the population with that combination of X and Y.",
      format_number(round(total, 6))
    ))
  }
  if (any(rowSums(p) == 0) || any(colSums(p) == 0)) {
    problems <- c(problems, paste0(
      "'population > probabilities' has a row or column that is all zero, so ",
      "that level never occurs. Remove the level or give it some probability."
    ))
  }
  problems
}

# Factorial ANOVA ------------------------------------------------------------

check_factorial_anova <- function(spec) {
  pop <- spec$population
  covariate <- check_ancova_covariate(spec)
  if (length(covariate)) return(covariate)
  if (identical(pop$metric, "eta_squared")) {
    return(check_eta_squared_anova(spec))
  }
  if (identical(pop$metric, "standardised") && any(unlist(pop[["sd"]]) != 1)) {
    return(paste0(
      "With metric 'standardised' the means are in SD units, so ",
      "'population > sd' must be 1. To use your own units, set metric to 'raw'."
    ))
  }
  if (spec$template %in% c("oneway_between", "oneway_within", "oneway_ancova", "oneway_contrast")) {
    k <- length(spec$variables$A$levels)
    if (length(pop$means) != k) {
      return(sprintf(
        "'population > means' has %d values, but %s has %d levels. Give one mean for each level, in the same order.",
        length(pop$means), var_label(spec, "A"), k
      ))
    }
  }
  if (identical(spec$template, "oneway_contrast")) {
    return(check_contrast_weights(spec))
  }
  if (spec$template %in% c("mixed", "factorial_between", "factorial_within", "factorial_ancova")) {
    return(check_mixed_shape(spec))
  }
  if (spec$template == "factorial_three") {
    return(check_three_shape(spec))
  }
  character()
}

# Three factors: one array of means per level of A, one per level of B
# within it, one mean per level of C; a correlation exactly when a factor
# is within participants, above -1 / (cells - 1) for the cells a
# participant is measured in.
check_three_shape <- function(spec) {
  pop <- spec$population
  levels <- vapply(c("A", "B", "C"), function(v) length(spec$variables[[v]]$levels), integer(1))
  shape_ok <- length(pop$means) == levels[1] &&
    all(vapply(pop$means, function(a) length(a) == levels[2] && all(lengths(a) == levels[3]), logical(1)))
  if (!shape_ok) {
    return(sprintf(
      paste0(
        "'population > means' should have %d arrays (one per level of %s), each with %d arrays ",
        "(one per level of %s) of %d means (one per level of %s), in the same order as the levels."
      ),
      levels[1], var_label(spec, "A"), levels[2], var_label(spec, "B"), levels[3], var_label(spec, "C")
    ))
  }
  within <- vapply(c("A", "B", "C"), function(v) identical(spec$variables[[v]]$type, "within_factor"), logical(1))
  if (!any(within) && !is.null(pop$r)) {
    return("Every factor is between participants, so there are no repeated measurements to correlate: remove 'population > r'.")
  }
  if (any(within) && is.null(pop$r)) {
    return("At least one factor is within participants: give 'population > r', the correlation between a participant's scores in any two conditions.")
  }
  cells <- prod(levels[within])
  if (any(within) && pop$r <= -1 / (cells - 1)) {
    return(sprintf(
      "With %d conditions per participant, one correlation between every pair of them must be above %s. Check 'population > r'.",
      cells, format(round(-1 / (cells - 1), 3))
    ))
  }
  character()
}

# The larger mixed design: one row of means per level of A, each with one
# mean per level of B, and at least one factor with three or more levels
# (a 2 x 2 design has its own template).
check_mixed_shape <- function(spec) {
  k <- length(spec$variables$A$levels)
  m <- length(spec$variables$B$levels)
  if (k == 2 && m == 2 && spec$template == "mixed") {
    return("Both factors have two levels: use the template '2x2_mixed' for a 2 x 2 mixed design.")
  }
  if (k == 2 && m == 2 && spec$template == "factorial_between") {
    return("Both factors have two levels: use the template '2x2_between' for a 2 x 2 between-participants design.")
  }
  rows <- lengths(spec$population$means)
  if (length(rows) != k || any(rows != m)) {
    return(sprintf(
      "'population > means' should have %d rows (one per level of %s), each with %d means (one per level of %s), in the same order as the levels.",
      k, var_label(spec, "A"), m, var_label(spec, "B")
    ))
  }
  if (spec$template == "factorial_within" && length(unlist(spec$population$r)) == 1 && spec$population$r <= -1 / (k * m - 1)) {
    # The same correlation between every pair of the k x m cells is only
    # possible above -1 / (cells - 1).
    return(sprintf(
      "With %d conditions, one correlation between every pair of them must be above %s. Check 'population > r'.",
      k * m, format(round(-1 / (k * m - 1), 3))
    ))
  }
  character()
}

# 'weights' say which combination of means a contrast tests, so they mean
# nothing for any other test.
check_weights_allowed <- function(spec) {
  if (is.null(spec$target_test$weights) || identical(spec$template, "oneway_contrast")) {
    return(character())
  }
  "'target_test > weights' are the weights of a planned comparison, which only the 'oneway_contrast' template tests. Remove them, or use that template."
}

# A contrast's weights: one per level, adding up to 0, and not all 0. The
# scale doesn't matter, so (-3, -1, 1, 3) and (-1.5, -0.5, 0.5, 1.5) are the
# same contrast.
check_contrast_weights <- function(spec) {
  weights <- as.numeric(unlist(spec$target_test$weights))
  k <- length(spec$variables$A$levels)
  if (length(weights) != k) {
    return(sprintf(
      "'target_test > weights' has %d values, but %s has %d levels. Give one weight for each level, in the same order.",
      length(weights), var_label(spec, "A"), k
    ))
  }
  if (all(weights == 0)) {
    return("'target_test > weights' are all 0, so they don't compare anything. Give negative weights to the levels on one side of the comparison and positive weights to the other.")
  }
  # The same tolerance as the whole-number checks elsewhere in this file.
  if (abs(sum(weights)) > 1e-9) {
    return(sprintf(
      "'target_test > weights' add up to %s, but a contrast's weights must add up to 0. For example, to compare the first two levels with the last two, use -0.5, -0.5, 0.5, 0.5.",
      format_number(sum(weights))
    ))
  }
  character()
}

# Three factors: the target effect's largest departure from no effect, from
# the ANOVA decomposition of the cell means (each effect's terms are the
# marginal means with the lower-order effects removed). Zero only when the
# effect is absent.
three_factor_effect_size <- function(spec) {
  levels <- vapply(c("A", "B", "C"), function(v) length(spec$variables[[v]]$levels), integer(1))
  m <- aperm(array(as.numeric(unlist(spec$population$means)), dim = rev(levels)), 3:1)
  centre <- function(x) x - mean(x)
  margin <- function(dims) apply(m, dims, mean)
  a <- centre(margin(1))
  b <- centre(margin(2))
  c <- centre(margin(3))
  ab <- margin(c(1, 2)) - outer(a, b, "+") - mean(m)
  ac <- margin(c(1, 3)) - outer(a, c, "+") - mean(m)
  bc <- margin(c(2, 3)) - outer(b, c, "+") - mean(m)
  abc <- m - mean(m) -
    outer(outer(a, rep(1, levels[2])), rep(1, levels[3])) -
    outer(outer(rep(1, levels[1]), b), rep(1, levels[3])) -
    outer(outer(rep(1, levels[1]), rep(1, levels[2])), c) -
    outer(ab, rep(1, levels[3])) -
    aperm(outer(ac, rep(1, levels[2])), c(1, 3, 2)) -
    aperm(outer(bc, rep(1, levels[1])), c(3, 1, 2))
  terms <- list(
    main_effect_A = a, main_effect_B = b, main_effect_C = c,
    interaction_AB = ab, interaction_AC = ac, interaction_BC = bc, interaction_ABC = abc
  )
  max(abs(terms[[spec$target_test$effect]]))
}

anova_contrast <- function(spec) {
  if (identical(spec$population$metric, "eta_squared")) {
    return(spec$population$eta_squared)
  }
  if (identical(spec$template, "oneway_contrast")) {
    # The contrast itself: zero when the weighted means cancel out, which
    # includes every mean being equal.
    weights <- as.numeric(unlist(spec$target_test$weights))
    return(sum(weights * as.numeric(unlist(spec$population$means))))
  }
  if (spec$template %in% c("oneway_between", "oneway_within", "oneway_ancova")) {
    # Largest difference between group means: zero only if all are equal.
    means <- as.numeric(unlist(spec$population$means))
    return(max(means) - min(means))
  }
  if (spec$template == "factorial_three") {
    return(three_factor_effect_size(spec))
  }
  if (spec$template %in% c("mixed", "factorial_between", "factorial_within", "factorial_ancova")) {
    # Each effect's largest departure from no effect: zero only when the
    # effect is absent.
    m <- do.call(rbind, lapply(spec$population$means, function(row) as.numeric(unlist(row))))
    residual <- m - outer(rowMeans(m), colMeans(m), "+") + mean(m)
    return(switch(
      spec$target_test$effect,
      main_effect_A = diff(range(rowMeans(m))),
      main_effect_B = diff(range(colMeans(m))),
      interaction = max(abs(residual))
    ))
  }
  m <- matrix(as.numeric(unlist(spec$population$means)), nrow = 2, byrow = TRUE)
  switch(
    spec$target_test$effect,
    main_effect_A = sum(m[1, ]) - sum(m[2, ]),
    main_effect_B = sum(m[, 1]) - sum(m[, 2]),
    interaction = m[1, 1] - m[1, 2] - m[2, 1] + m[2, 2]
  )
}

# Multiple regression ---------------------------------------------------------

# One coefficient: the error's spread and shape are inputs to the simulated
# tests only (the usual test's formula assumes normal errors of constant
# spread), and the quantile to quantile regression only.
check_single_coefficient <- function(spec) {
  pop <- spec$population
  method <- spec$target_test$method
  problems <- character()
  simulated <- c(variance_ratio = "the spread of the errors", error_shape = "the shape of the errors")
  for (field in names(simulated)) {
    if (!is.null(pop[[field]]) && !robust_regression(spec)) {
      problems <- c(problems, sprintf(
        "'population > %s' (%s) is only used by the simulated tests ('target_test > method' \"ols_hc3\", \"ols_hc4\" or \"quantile_regression\"): the usual test's formula assumes normal errors with the same spread everywhere. Remove it, or choose one of those tests.",
        field, simulated[[field]]
      ))
    }
  }
  if (!is.null(pop$quantile) && !identical(method, "quantile_regression")) {
    problems <- c(problems, "'population > quantile' is only used by quantile regression ('target_test > method' \"quantile_regression\"); remove it.")
  }
  problems
}

check_multiple_regression <- function(spec) {
  pop <- spec$population
  # Measured or set predictors (Departure 39) describe the model of the F
  # test and the Bayes factors.
  if (!is.null(spec$target_test$predictor_model) && !isTRUE(spec$target_test$method %in% regression_predictor_methods)) {
    return("'target_test > predictor_model' applies to the F test (method \"f_test\") and the Bayes factor (\"bayes_factor\") only; remove it for this test.")
  }
  if (identical(spec$template, "single_coefficient")) {
    return(check_single_coefficient(spec))
  }
  if (spec$template != "r2_increase") {
    return(character())
  }
  problems <- character()
  if (pop$predictors_tested > pop$predictors_total) {
    problems <- c(problems, sprintf(
      "'population > predictors_tested' (%s) can't be more than 'predictors_total' (%s): the tested set is part of the full model.",
      format_number(pop$predictors_tested), format_number(pop$predictors_total)
    ))
  }
  if (pop$r2_reduced > pop$r2_full) {
    problems <- c(problems, sprintf(
      "'population > r2_reduced' (%s) can't be more than 'r2_full' (%s): adding predictors can't lower R-squared.",
      format_number(pop$r2_reduced), format_number(pop$r2_full)
    ))
  }
  if (pop$predictors_tested == pop$predictors_total && pop$r2_reduced > 0) {
    problems <- c(problems, paste0(
      "The tested set is every predictor, so the reduced model has none and ",
      "'population > r2_reduced' must be 0. To test R-squared against 0, you ",
      "can also use template 'r2_zero'."
    ))
  }
  problems
}

# Regression interaction -----------------------------------------------------

check_regression_interaction <- function(spec) {
  pop <- spec$population
  if (identical(spec$template, "group_moderator")) {
    return(check_group_moderator(spec))
  }
  # Three-way interactions: InteractionPoweR builds the full correlation
  # matrix of the seven terms itself, and the backend refuses an impossible
  # one in plain English (interactionpower_3way_power()).
  if (identical(spec$template, "three_way") && !identical(pop$metric, "r2_change")) {
    return(character())
  }
  # Given by its R-squared change (two-way or three-way) (pwrss's F test, as in G*Power): no
  # correlations to check; the reliability adjustment needs
  # InteractionPoweR's correlations. A yes/no X or W is allowed (29
  # November 2026): the F test of the product term in the fixed-model
  # regression depends on the predictors only through the R-squared
  # values, whatever their scale (Cohen's f-squared, as G*Power's fixed-
  # model R-squared increase takes it).
  if (identical(pop$metric, "r2_change")) {
    problems <- character()
    if ((pop$r2_main %||% 0) + pop$r2_change >= 1) {
      problems <- c(problems, "'population > r2_main' plus 'r2_change' must be below 1: together they are the model's R-squared.")
    }
    if (any(vapply(c("X", "W", "Z", "Y"), function(v) !is.null(spec$variables[[v]]$reliability), logical(1)))) {
      problems <- c(problems, paste0("Reliability is used with the correlations (InteractionPoweR); with the R-squared change ",
        "the measures are taken as measured. Remove 'reliability', or give the correlations instead."))
    }
    return(problems)
  }
  # A yes/no variable has no reliability to enter: misclassification in a
  # 0/1 variable is a different problem from unreliable scores (decided 16
  # October 2026; for E15, only the score's reliability is asked).
  binary_rel <- Filter(function(v) identical(spec$variables[[v]]$type, "binary") && !is.null(spec$variables[[v]]$reliability), c("X", "W"))
  if (length(binary_rel)) {
    return(sprintf(
      "'variables > %s > reliability' can't be used for a yes/no variable: misclassification isn't the same as unreliable scores. Remove it.",
      binary_rel[1]
    ))
  }
  # Correlations among X, W and their product, assuming X and W are centred
  # and jointly normal (as InteractionPoweR does): XW is uncorrelated with
  # X and W.
  predictors <- matrix(
    c(1, pop$r_X_W, 0, pop$r_X_W, 1, 0, 0, 0, 1),
    nrow = 3,
    dimnames = list(c("X", "W", "XW"), c("X", "W", "XW"))
  )
  with_y <- c(pop$r_X_Y, pop$r_W_Y, pop$r_XW_Y)
  r2 <- drop(t(with_y) %*% solve(predictors, with_y))
  if (r2 < 1 - 1e-8) {
    return(character())
  }
  sprintf(
    paste0(
      "These correlations are impossible together: they imply that %s, %s ",
      "and their interaction explain %s%% of the variance in %s (R-squared = %s), ",
      "but R-squared must be below 1. Make one or more of the correlations ",
      "with Y ('population > r_X_Y', 'r_W_Y' and 'r_XW_Y') smaller, or change ",
      "the correlation of X with W ('r_X_W')."
    ),
    var_label(spec, "X"), var_label(spec, "W"), format_number(round(100 * r2, 1)),
    var_label(spec, "Y"), format_number(round(r2, 3))
  )
}

# Mediation and moderated mediation -------------------------------------------

# The structure of each PROCESS template: which variable is regressed on
# which, which product terms exist, and the order in which to build them.
path_model <- function(spec) {
  roles <- names(spec$variables)
  mediators <- sort(grep("^M[1-9]?$", roles, value = TRUE))
  switch(
    spec$template,
    process_4 = list(
      exogenous = "X",
      mediators = mediators,
      products = list(),
      equations = c(
        stats::setNames(rep(list("X"), length(mediators)), mediators),
        list(Y = c("X", mediators))
      )
    ),
    process_6 = list(
      exogenous = "X",
      mediators = mediators,
      serial = TRUE,
      products = list(),
      equations = c(
        stats::setNames(
          lapply(seq_along(mediators), function(i) c("X", mediators[seq_len(i - 1)])),
          mediators
        ),
        list(Y = c("X", mediators))
      )
    ),
    # Moderated mediation with one mediator (M) or parallel mediators (M1,
    # M2, ...). Model 7: W moderates X -> each mediator. Model 14: W
    # moderates each mediator -> Y (the product of mediator Mk and W is
    # MkW, or MW for a single mediator).
    process_7 = list(
      exogenous = c("X", "W"),
      mediators = mediators,
      products = list(XW = c("X", "W")),
      equations = c(
        stats::setNames(rep(list(c("X", "W", "XW")), length(mediators)), mediators),
        list(Y = c("X", mediators))
      )
    ),
    process_14 = {
      products <- stats::setNames(lapply(mediators, function(m) c(m, "W")), paste0(mediators, "W"))
      list(
        exogenous = c("X", "W"),
        mediators = mediators,
        products = products,
        equations = c(
          stats::setNames(rep(list("X"), length(mediators)), mediators),
          list(Y = c("X", mediators, "W", names(products)))
        )
      )
    },
    # W on both links or the direct path too (1 November 2026), one
    # mediator M. Model 8: W moderates X -> M and X -> Y. Model 58: X -> M
    # and M -> Y. Model 59: all three.
    process_8 = list(
      exogenous = c("X", "W"),
      mediators = mediators,
      products = list(XW = c("X", "W")),
      equations = list(M = c("X", "W", "XW"), Y = c("X", "M", "W", "XW"))
    ),
    process_58 = list(
      exogenous = c("X", "W"),
      mediators = mediators,
      products = list(XW = c("X", "W"), MW = c("M", "W")),
      equations = list(M = c("X", "W", "XW"), Y = c("X", "M", "W", "MW"))
    ),
    process_59 = list(
      exogenous = c("X", "W"),
      mediators = mediators,
      products = list(XW = c("X", "W"), MW = c("M", "W")),
      equations = list(M = c("X", "W", "XW"), Y = c("X", "M", "W", "XW", "MW"))
    )
  )
}

model_paths <- function(model) {
  unlist(lapply(names(model$equations), function(outcome) {
    paste0(model$equations[[outcome]], "->", outcome)
  }), use.names = FALSE)
}

check_path_model <- function(spec) {
  model <- path_model(spec)
  problems <- check_mediator_names(spec, model)
  if (length(problems) > 0) {
    return(problems)
  }
  problems <- c(
    check_path_names(spec, model),
    check_correlation_names(spec, model),
    check_target_path(spec, model),
    check_modmed_binary(spec),
    check_modmed_effect(spec),
    check_mediation_joint(spec, model)
  )
  if (length(problems) > 0) {
    return(problems)
  }
  check_implied_variances(spec, model)
}

# The joint-significance estimate (backend-mediation-joint.R) is pwrss's
# formula for one mediator; it has no confidence interval to draw.
check_mediation_joint <- function(spec, model) {
  if (!identical(spec$target_test$method, "joint_significance")) return(character())
  problems <- character()
  if (!identical(spec$template, "process_4") || !identical(model$mediators, "M")) {
    problems <- c(problems, "The joint-significance estimate ('target_test > method' \"joint_significance\") is for simple mediation with one mediator (template \"process_4\", mediator M); use \"monte_carlo_ci\" for this model.")
  }
  if (!is.null(spec$options$ci_draws)) {
    problems <- c(problems, "The joint-significance estimate draws no confidence interval: remove 'options > ci_draws'.")
  }
  if (identical(spec$options$method, "simulation")) {
    problems <- c(problems, "The joint-significance estimate is a formula with nothing to simulate: remove 'options > method', or choose \"monte_carlo_ci\" for the simulated test.")
  }
  problems
}

# A yes/no X or W in moderated mediation (E17): each proportion only with a
# yes/no variable, and no correlation of X with W, since rbinary_rs() draws
# a yes/no variable on its own (as for a randomised condition).
check_modmed_binary <- function(spec) {
  if (!identical(spec$design, "moderated_mediation")) return(character())
  problems <- character()
  for (role in c("X", "W")) {
    key <- paste0(tolower(role), "_prob")
    if (!is.null(spec$population[[key]]) && !identical(spec$variables[[role]]$type, "binary")) {
      problems <- c(problems, sprintf("'population > %s' is the proportion in the second group of a yes/no %s, but %s is a score; remove it, or make %s binary.",
        key, role, var_label(spec, role), role))
    }
  }
  binary <- vapply(c("X", "W"), function(r) identical(spec$variables[[r]]$type, "binary"), logical(1))
  r <- as.numeric(spec$population$correlations[["X<->W"]] %||% 0)
  if (any(binary) && r != 0) {
    problems <- c(problems, sprintf("With a yes/no %s, X and W must be uncorrelated (a yes/no variable is drawn on its own, as a randomised condition is): remove 'population > correlations > X<->W' or set it to 0.",
      paste(names(binary)[binary], collapse = " and ")))
  }
  problems
}

# Models 8, 58 and 59 test the difference between conditional indirect
# effects; models 7 and 14 the index of moderated mediation.
check_modmed_effect <- function(spec) {
  if (!identical(spec$design, "moderated_mediation")) return(character())
  difference <- spec$template %in% c("process_8", "process_58", "process_59")
  effect <- spec$target_test$effect
  problems <- character()
  if (difference && !identical(effect, "conditional_indirect_difference")) {
    problems <- c(problems, "Models 8, 58 and 59 have no single index of moderated mediation: set 'target_test > effect' to \"conditional_indirect_difference\", the difference between the indirect effects at two values of W ('target_test > w_values').")
  }
  if (!difference && identical(effect, "conditional_indirect_difference")) {
    problems <- c(problems, "'target_test > effect' \"conditional_indirect_difference\" is for models 8, 58 and 59; models 7 and 14 test the index of moderated mediation.")
  }
  w <- as.numeric(unlist(spec$target_test$w_values %||% list(-1, 1)))
  if (difference && w[1] == w[2]) problems <- c(problems, "'target_test > w_values' must be two different values of W.")
  problems
}

check_mediator_names <- function(spec, model) {
  mediators <- model$mediators
  numbered <- paste0("M", seq_along(mediators))
  ok <- switch(
    spec$template,
    process_8 = ,
    process_58 = ,
    process_59 = identical(mediators, "M"),
    process_4 = ,
    process_7 = ,
    process_14 = identical(mediators, "M") ||
      (length(mediators) >= 2 && setequal(mediators, numbered)),
    process_6 = length(mediators) >= 2 && setequal(mediators, numbered),
    TRUE
  )
  if (ok) {
    return(character())
  }
  advice <- if (spec$template %in% c("process_8", "process_58", "process_59")) {
    "Models 8, 58 and 59 take one mediator, named 'M'"
  } else if (spec$template != "process_6") {
    "Name a single mediator 'M', or several mediators M1, M2, M3, ... with no gaps"
  } else {
    "Name the mediators M1, M2, ... in causal order, with no gaps"
  }
  sprintf("%s. The mediators are currently named %s.", advice, quote_list(mediators, "and"))
}

check_path_names <- function(spec, model) {
  required <- model_paths(model)
  given <- names(spec$population$paths)
  problems <- character()
  missing <- setdiff(required, given)
  if (length(missing) > 0) {
    problems <- c(problems, sprintf(
      "'population > paths' is missing %s. Give every path in the model a value (use 0 for no effect).",
      quote_list(missing, "and")
    ))
  }
  for (extra in setdiff(given, required)) {
    hint <- if (spec$template == "process_4" && grepl("^M[0-9]->M[0-9]$", extra)) {
      " Paths between mediators belong in serial mediation (template 'process_6')."
    } else {
      suggestion(extra, missing)
    }
    problems <- c(problems, sprintf(
      "'population > paths' has '%s', which is not a path in %s.%s",
      extra, template_name(spec$template), hint
    ))
  }
  problems
}

template_name <- function(template) {
  sprintf("PROCESS model %s", sub("process_", "", template, fixed = TRUE))
}

check_correlation_names <- function(spec, model) {
  if (spec$design == "moderated_mediation") {
    return(c(
      check_correlation_field(spec, model, "correlations", c("X", "W")),
      check_correlation_field(spec, model, "residual_correlations", model$mediators)
    ))
  }
  check_correlation_field(spec, model, "residual_correlations", model$mediators)
}

# One map of correlations ('A<->B': r) among `allowed_vars`. Residual
# correlations are only for two or more (parallel) mediators.
check_correlation_field <- function(spec, model, field, allowed_vars) {
  correlations <- spec$population[[field]]
  if (length(correlations) == 0) {
    return(character())
  }
  if (field == "residual_correlations" && length(model$mediators) < 2) {
    return(sprintf(
      "'population > %s' is only used when there are two or more mediators; remove it.",
      field
    ))
  }
  problems <- character()
  pairs <- character()
  for (key in names(correlations)) {
    ends <- trimws(strsplit(key, "<->", fixed = TRUE)[[1]])
    if (length(ends) != 2 || !all(ends %in% allowed_vars) || ends[1] == ends[2]) {
      problems <- c(problems, sprintf(
        "'population > %s > %s' isn't a valid pair. Write pairs as 'A<->B' using %s.",
        field, key, quote_list(allowed_vars)
      ))
      next
    }
    pair <- paste(sort(ends), collapse = "<->")
    if (pair %in% pairs) {
      problems <- c(problems, sprintf(
        "'population > %s' gives the correlation %s twice; keep only one.",
        field, pair
      ))
    }
    pairs <- c(pairs, pair)
  }
  problems
}

indirect_paths <- function(model) {
  mediators <- model$mediators
  if (!isTRUE(model$serial)) {
    return(paste0("X->", mediators, "->Y"))
  }
  # Serial mediation: every ordered subset of the mediators is a path.
  chains <- lapply(seq_along(mediators), function(k) {
    vapply(
      utils::combn(mediators, k, simplify = FALSE),
      function(m) paste(c("X", m, "Y"), collapse = "->"),
      character(1)
    )
  })
  unlist(chains)
}

check_target_path <- function(spec, model) {
  path <- spec$target_test$path
  if (is.null(path)) {
    if (spec$design == "moderated_mediation" && length(model$mediators) > 1) {
      return(sprintf(
        "With several mediators, say which mediator's index of moderated mediation to test in 'target_test > path': one of %s.",
        quote_list(indirect_paths(model))
      ))
    }
    return(character())
  }
  normalised <- paste(trimws(strsplit(path, "->", fixed = TRUE)[[1]]), collapse = "->")
  valid <- indirect_paths(model)
  if (normalised %in% valid) {
    return(character())
  }
  sprintf(
    "'target_test > path' is '%s', which isn't an indirect path in this model. Choose one of %s.",
    path, quote_list(valid)
  )
}

# Build the model-implied covariance matrix one variable at a time, with all
# observed variables standardised. Exogenous variables are standardised and
# correlated as given; a product term of two standardised, jointly normal
# variables with correlation r has variance 1 + r^2 and is uncorrelated with
# every other variable. Each endogenous variable's explained variance is
# b' S b; its residual variance (1 - R-squared) must be positive. Stops at
# the first variable where it is not.
implied_r_squared <- function(spec, model) {
  if (isTRUE(spec$template %in% c("process_58", "process_59"))) {
    return(path_product_moments(spec, model))
  }
  paths <- spec$population$paths
  correlations <- correlation_lookup(spec)
  order <- c(model$exogenous, endogenous_order(model))
  s <- matrix(0, 0, 0)
  r_squared <- c()
  residual_var <- c()
  for (v in order) {
    if (v %in% model$exogenous) {
      covs <- vapply(rownames(s), function(u) correlations(u, v), numeric(1))
      s <- grow_cov(s, v, covs, 1)
    } else if (v %in% names(model$products)) {
      parts <- model$products[[v]]
      s <- grow_cov(s, v, rep(0, nrow(s)), 1 + s[parts[1], parts[2]]^2)
    } else {
      preds <- model$equations[[v]]
      b <- vapply(preds, function(p) as.numeric(paths[[paste0(p, "->", v)]]), numeric(1))
      explained <- drop(t(b) %*% s[preds, preds, drop = FALSE] %*% b)
      r_squared[v] <- explained
      if (explained >= 1 - 1e-8) {
        # Later variables would be built on an impossible covariance matrix.
        break
      }
      residual_var[v] <- 1 - explained
      covs <- drop(t(b) %*% s[preds, , drop = FALSE])
      # Correlated residuals between parallel mediators.
      for (u in intersect(names(residual_var), rownames(s))) {
        rho <- correlations(u, v, residual = TRUE)
        if (rho != 0 && residual_var[u] > 0 && residual_var[v] > 0) {
          covs[u] <- covs[u] + rho * sqrt(residual_var[u] * residual_var[v])
        }
      }
      s <- grow_cov(s, v, covs, 1)
    }
  }
  list(r_squared = r_squared, cov = s)
}

endogenous_order <- function(model) {
  products <- names(model$products)
  steps <- character()
  for (v in names(model$equations)) {
    # Add any product term as soon as both its parts exist.
    for (p in setdiff(products, steps)) {
      if (all(model$products[[p]] %in% c(model$exogenous, steps)) && p %in% model$equations[[v]]) {
        steps <- c(steps, p)
      }
    }
    steps <- c(steps, v)
  }
  steps
}

grow_cov <- function(s, name, covs, variance) {
  k <- nrow(s)
  out <- matrix(0, k + 1, k + 1, dimnames = list(c(rownames(s), name), c(rownames(s), name)))
  if (k > 0) {
    out[seq_len(k), seq_len(k)] <- s
    out[k + 1, seq_len(k)] <- covs
    out[seq_len(k), k + 1] <- covs
  }
  out[k + 1, k + 1] <- variance
  out
}

correlation_lookup <- function(spec) {
  exo <- spec$population$correlations
  resid <- spec$population$residual_correlations
  lookup <- function(values, a, b) {
    for (key in names(values)) {
      ends <- trimws(strsplit(key, "<->", fixed = TRUE)[[1]])
      if (setequal(ends, c(a, b))) {
        return(as.numeric(values[[key]]))
      }
    }
    0
  }
  function(a, b, residual = FALSE) {
    lookup(if (residual) resid else exo, a, b)
  }
}

check_implied_variances <- function(spec, model) {
  problems <- check_residual_correlation_matrix(spec, model)
  if (length(problems) > 0) {
    return(problems)
  }
  r2 <- implied_r_squared(spec, model)$r_squared
  for (v in names(r2)) {
    if (r2[[v]] >= 1 - 1e-8) {
      preds <- model$equations[[v]]
      problems <- c(problems, sprintf(
        paste0(
          "The paths into %s are impossible together: they would explain %s%% ",
          "of its variance (R-squared = %s), but R-squared must be below 1. ",
          "Make one or more of these paths smaller: %s."
        ),
        var_label(spec, v), format_number(round(100 * r2[[v]], 1)),
        format_number(round(r2[[v]], 3)), quote_list(paste0(preds, "->", v))
      ))
    }
  }
  problems
}

check_residual_correlation_matrix <- function(spec, model) {
  mediators <- model$mediators
  if (length(mediators) < 3 ||
    length(spec$population$residual_correlations) == 0) {
    return(character())
  }
  lookup <- correlation_lookup(spec)
  r <- outer(mediators, mediators, Vectorize(function(a, b) {
    if (a == b) 1 else lookup(a, b, residual = TRUE)
  }))
  if (min(eigen(r, symmetric = TRUE, only.values = TRUE)$values) > 1e-8) {
    return(character())
  }
  paste0(
    "The residual correlations between the mediators are impossible together ",
    "(no population could have all of them at once). Make some of them closer to 0."
  )
}

# Goal --------------------------------------------------------------------------

check_goal <- function(spec, check_effect = TRUE) {
  goal <- spec$goal
  alpha <- spec$target_test$alpha
  problems <- character()
  if (!is.null(goal$power) && !is.null(alpha) && goal$power <= alpha) {
    problems <- c(problems, sprintf(
      paste0(
        "'goal > power' (%s) must be greater than alpha (%s): even with no ",
        "real effect, a test is significant alpha of the time."
      ),
      format_number(goal$power), format_number(alpha)
    ))
  }
  if (!is.null(goal$n)) {
    problems <- c(problems, check_n(spec, goal$n))
  }
  # What n counts: items for crossed participants and items in two
  # conditions; observations (occasions within people) for a two-level
  # model (E41).
  if (identical(goal$unit, "items") && !identical(spec$template, "crossed_two_condition")) {
    problems <- c(problems, "'goal > unit' \"items\" is for participants and items in two conditions (mixed_model / crossed_two_condition) only.")
  }
  if (identical(goal$unit, "observations") && !(identical(spec$template, "two_level") && is.null(spec$population$groups_per_site))) {
    problems <- c(problems, "'goal > unit' \"observations\" is for a two-level model (mixed_model / two_level, without population > groups_per_site) only: people measured on several occasions.")
  }
  # For the basic tests, the smallest detectable effect needs no effect
  # size: pwr solves for it directly (for two proportions, a search keeps
  # group 1's proportion), so a zero effect (no effect size given) is
  # allowed and the result is positive (an increase in group 2).
  needs_effect <- goal$type == "sample_size" || !(
    identical(spec$design, "basic_test") &&
      spec$template %in% c(
        "one_sample_t", "independent_t", "paired_t", "correlation", "repeated_measures_correlation",
        "two_proportions", "chi_square_independence"
      )
  ) && !identical(spec$design, "generic_test") && !identical(spec$design, "cluster_trial") &&
    # The formula tests pwrss's power is searched over (sensitivity-pwrss.R)
    # for an effect that needs no pattern to scale, so none is needed.
    !(identical(goal$type, "sensitivity") && pwrss_covers(spec) && pwrss_search_available(spec) &&
      !spec$template %in% c("oneway_contrast", "oneway_ancova", "factorial_ancova")) &&
    # Likewise the other formula tests searched (sensitivity-search.R).
    !(identical(goal$type, "sensitivity") && formula_search_available(spec) && !formula_search_scales_pattern(spec)) &&
    !(identical(goal$type, "sensitivity") && simulated_search_available(spec) && !simulated_search_scales_pattern(spec))
  if (check_effect && goal$type %in% c("sample_size", "sensitivity") &&
    needs_effect && target_effect_is_zero(spec)) {
    consequence <- if (goal$type == "sample_size") {
      "no sample size can reach the target power"
    } else {
      "there is no effect pattern to scale for a sensitivity analysis"
    }
    problems <- c(problems, paste0(
      "The effect you want to detect is zero in this population, so ",
      consequence, ". Check the population values, or, to check the false-positive rate, ",
      "choose the power at a given sample size under \u201cWhat do you want to find out?\u201d."
    ))
  }
  problems
}

check_n <- function(spec, n) {
  minimum <- minimum_n(spec)
  if (n < minimum) {
    return(sprintf(
      "'goal > n' is %s, but this design needs at least %s participants.",
      format_number(n), format_number(minimum)
    ))
  }
  groups <- group_split(spec)
  if (is.null(groups)) {
    return(character())
  }
  if (groups$valid(n)) {
    return(character())
  }
  step <- tryCatch(valid_n_step(spec), powerkit_run_error = function(e) e)
  if (inherits(step, "powerkit_run_error")) return(conditionMessage(step))
  nearby <- unique(c(step * floor(n / step), step * ceiling(n / step)))
  nearby <- nearby[nearby >= minimum & nearby != n]
  sprintf(
    "'goal > n' must %s; %s doesn't. The nearest that do: %s.",
    groups$rule, format_number(n), paste(nearby, collapse = " and ")
  )
}

minimum_n <- function(spec) {
  # Two groups rounded at each total (rounded_ratio()): each group needs
  # what one of two equal groups needs, and the smallest total is the
  # first whose smaller rounded group has that many.
  ratio <- rounded_ratio(spec)
  if (!is.null(ratio)) {
    equal <- spec
    equal$options$allocation_ratio <- 1
    per_group <- ceiling(minimum_n_design(equal) / 2)
    n <- 2 * per_group
    while (min(rounded_groups(n, ratio)) < per_group) n <- n + 1
    return(n)
  }
  minimum_n_design(spec)
}

minimum_n_design <- function(spec) {
  # A whole study (experimental): the smallest n its schema allows.
  if (identical(spec$kind, "whole_study")) {
    if (whole_study_is_experiment(spec)) return(whole_study_experiment_min_n(whole_study_experiment_inputs(spec)))
    return(20)
  }
  switch(
    spec$design,
    basic_test = switch(
      spec$template,
      one_sample_t = 3,
      paired_t = 3,
      # Two people in the smaller group (pwr.t2n.test() needs them): with
      # an allocation of 1 : 3, eight in all, not four.
      # Welch's test: four in the smaller group, so that Satterthwaite's df
      # (at least the smaller group's n - 1) reaches the 3 pwrss's
      # power.t.welch() needs whatever the SDs.
      independent_t = {
        ratio <- allocation_ratio(spec)
        smallest <- if (identical(spec$target_test$method, "welch_t")) 4 else 2
        max(2 * smallest, ceiling(smallest * (1 + ratio) / min(1, ratio)))
      },
      chi_square_independence = length(spec$variables$X$levels) * length(spec$variables$Y$levels),
      chi_square_gof = length(spec$variables$Y$levels),
      # Two people in each group.
      proportion_trend = if (unequal_groups(spec)) {
        w <- group_ratio_vector(spec)
        ceiling(2 * sum(w) / min(w))
      } else {
        2 * length(spec$variables$X$levels)
      },
      # Fisher's z needs more than 3 people in each group (its SE is
      # 1 / sqrt(n - 3)).
      two_correlations = 10,
      # Steiger's z, on Fisher's z scale too, needs more than 3 people;
      # pwrss's own search for n starts at 5.
      overlapping_correlations = ,
      nonoverlapping_correlations = 5,
      # One degree of freedom for the chi-square test of one variance; two
      # people per group for the F test of two.
      one_variance = 2,
      two_variances = 4,
      # The repeated-measures correlation's effective sample size,
      # N(k - 1) + 1, must exceed 3 for pwrss's exact distribution of r,
      # and the analysis needs two people.
      repeated_measures_correlation = max(2, ceiling(3 / (as.integer(spec$population$measurements %||% 2) - 1)) + 1),
      # Pillai's trace needs more people than outcomes in the residual
      # degrees of freedom: at least p + 2 people in each group.
      manova = manova_groups(spec) * (length(manova_outcomes(spec)) + 2),
      # Hotelling's T-squared with one group has n - p denominator df: at
      # least p + 2 people, as each MANOVA group needs.
      hotelling_one = length(manova_outcomes(spec)) + 2,
      4
    ),
    # TOSTER's power_t_TOST() needs two people per group (one in a
    # one-sample or paired design); powerkit asks for one more, as for the
    # t-tests.
    equivalence_test = switch(
      spec$template,
      tost_independent = 4,
      # TOSTER's z test of a correlation uses Fisher's z, whose SE is
      # 1 / sqrt(n - 3).
      tost_correlation = 5,
      # TOSTER's twoprop_test() refuses fewer than 10 people in a group.
      tost_two_proportions = 20,
      # pwrss's t tests need at least 3 degrees of freedom.
      noninf_independent = 6,
      noninf_paired = ,
      noninf_one_sample = 5,
      noninf_two_proportions = 4,
      3
    ),
    factorial_anova = switch(
      spec$template,
      # Two participants in the smallest cell.
      "2x2_between" = if (unequal_cells(spec)) {
        w <- cell_ratio_vector(spec)
        ceiling(2 * sum(w) / min(w))
      } else {
        8
      },
      # Two participants per between-participants group (in the smallest
      # group when they are unequal, options > group_ratio).
      "2x2_mixed" = if (is.null(spec$options$group_ratio)) 4 else {
        w <- group_ratio_vector(spec)
        ceiling(2 * sum(w) / min(w))
      },
      mixed = if (is.null(spec$options$group_ratio)) 2 * length(spec$variables$A$levels) else {
        w <- group_ratio_vector(spec)
        ceiling(2 * sum(w) / min(w))
      },
      # Two participants per cell when every cell is different people;
      # Superpower's exact data set needs at least five people in a
      # within design (backend-superpower.R, exact_min_n).
      factorial_between = 2 * length(spec$variables$A$levels) * length(spec$variables$B$levels),
      factorial_within = 5,
      # Two participants per between-participants group (one group when
      # every factor is within); Superpower's exact data set needs at
      # least five participants per group (backend-superpower.R).
      factorial_three = 5 * prod(vapply(c("A", "B", "C"), function(v) {
        if (identical(spec$variables[[v]]$type, "within_factor")) 1L else length(spec$variables[[v]]$levels)
      }, integer(1))),
      # Two participants per group, so the error df is at least the number
      # of groups.
      oneway_between = if (unequal_groups(spec)) {
        w <- group_ratio_vector(spec)
        ceiling(2 * sum(w) / min(w))
      } else {
        2 * length(spec$variables$A$levels)
      },
      oneway_contrast = 2 * length(spec$variables$A$levels),
      # Everyone is in every condition: Superpower's exact data set needs at
      # least five participants (backend-superpower.R, exact_min_n).
      oneway_within = 5,
      # Two per group, plus one error df for each covariate.
      oneway_ancova = 2 * length(spec$variables$A$levels) + spec$population$covariates,
      # Two per cell, plus one error df for each covariate.
      factorial_ancova = 2 * length(spec$variables$A$levels) * length(spec$variables$B$levels) + spec$population$covariates
    ),
    # The intercept, every predictor, and at least one residual df.
    multiple_regression = (spec$population$predictors %||% spec$population$predictors_total) + 2,
    # pwrss's own search for n starts at 2; at least the intercept and X's
    # coefficient, plus one.
    # A logistic factorial design: ten in every cell, so that most simulated
    # data sets have both answers in each cell.
    logistic_regression = switch(spec$template,
      factorial = 10 * length(spec$variables$A$levels) * length(spec$variables$B$levels),
      # Multinomial: ten for each of the categories' coefficients (an
      # intercept and X's slope for each category but the first), so that
      # most simulated data sets have someone in every category.
      multinomial = 10 * 2 * (length(spec$variables$Y$levels) - 1),
      # Moderation: ten for each of the four coefficients (for each
      # category but the first, with an outcome in categories).
      interaction = 40,
      multinomial_interaction = 10 * 4 * (length(spec$variables$Y$levels) - 1),
      3
    ),
    # The zero-inflated models: thirty, so that most simulated data sets
    # have enough zeros and counts to fit both parts.
    # Moderation of a count: ten for each of the four coefficients, as for
    # moderation of a yes/no outcome.
    poisson_regression = if (identical(spec$template, "interaction")) 40 else if (zero_inflated_test(spec)) 30 else 3,
    # powertools::propodds() needs at least 2 in group 1; 2 in each group.
    ordinal_regression = 4,
    # Enough participants to estimate a random intercept and slope.
    # Two-level: at least ten groups, for the groups' variances.
    mixed_model = if (identical(spec$template, "two_level")) {
      pop2 <- spec$population
      if (is.null(pop2$groups_per_site)) 10 * pop2$cluster_size else 6 * pop2$cluster_size * pop2$groups_per_site
    } else
      if (identical(spec$template, "three_level")) 6 * spec$population$group_size * spec$population$groups_per_site else
      if (identical(spec$template, "growth_curve")) 4 else
      # Repeated counts or yes/no: two people in each condition between
      # people, and enough for the person SD within.
      if (identical(spec$template, "repeated_glmm")) {
        if (!is.null(spec$variables$W)) max(6, 2 * length(spec$variables$W$levels)) else
        if (identical(spec$variables$X$type, "between_factor")) 2 * length(spec$variables$X$levels) else 6
      } else 6,
    # A meta-analysis: n is the number of studies; metapower needs at
    # least two.
    # Subgroups: two studies of each kind, so the within-kind variance has
    # a degree of freedom.
    meta_analysis = if (identical(spec$template, "subgroups")) 2 * length(unlist(spec$population$effects)) else
      if (identical(spec$template, "dependent_effects")) 3 else if (identical(spec$template, "meta_regression")) 4 else 2,
    # Dyads: enough pairs for lavaan to fit the APIM's 10 parameters.
    dyadic = 20,
    # Time to event: the formulas count expected events, so a few people in
    # each group at least.
    survival = 10,
    # Reliability: the formulas are for large samples; kappaSize warns when
    # an expected cell count is below 5.
    reliability = 10,
    # DIF: enough people in each group for the multigroup model.
    irt = 20,
    signal_detection = if (identical(spec$variables$G$type, "within_factor")) 3 else 4,
    mixture = 10 * (spec$population$profiles + 1),
    factor_analysis = spec$population$factors * spec$population$items_per_factor + 2,
    # Two groups in each condition (cluster-randomised), or two groups
    # (multisite), or two groups and as many people again (group
    # treatment): the fewest powertools accepts.
    cluster_trial = (if (identical(spec$template, "multisite")) 2 else 4) * spec$population$cluster_size,
    # The intercept and every term (3 for two-way, 7 for three-way), plus
    # at least two residual df.
    # Moderation by groups: five in each group beyond its two coefficients.
    regression_interaction = switch(spec$template, three_way = 10, group_moderator = 5 * length(spec$variables$A$levels), 6),
    # More participants than items, so that the sample covariance matrix
    # can be positive definite; 2 when only the df are known.
    sem = switch(
      spec$template,
      model_fit = if (is.null(spec$population$indicators)) 2 else spec$population$indicators + 1,
      # Each group needs more people than items.
      # Over occasions, more people than items across all the occasions.
      invariance = if (identical(spec$population$over, "occasions")) {
        (spec$population$n_occasions %||% 2) * (spec$population$factors %||% 1) * spec$population$indicators + 1
      } else {
        (spec$population$n_groups %||% 2) * ((spec$population$factors %||% 1) * spec$population$indicators + 1)
      },
      factor_correlation = sum(unlist(spec$population$indicators)) + 1,
      latent_regression = spec$population$indicators * (length(spec$population$slopes) + 1) + 1
    ),
    # Interrupted time series: at least three points after the
    # intervention, so the slope after it can be estimated.
    time_series = 3,
    # More people than observed scores (two at each wave), so that the
    # sample covariance matrix can be positive definite.
    panel = 2 * spec$population$waves + 1,
    # Mediation with k groups: Y's regression has k + 1 coefficients; two
    # people in each group at least.
    mediation = if (identical(spec$template, "multicategorical")) {
      k <- length(spec$variables$X$levels)
      max(2 * k, k + 3)
    } else if (spec$template %in% c("binary_mediator", "ordinal_mediator", "binary_or_count_outcome")) {
      # Y's regression has three coefficients; two people per group of X
      # at least.
      6
    } else max(lengths(path_model(spec)$equations)) + 3,
    # Enough for the largest regression in the model plus two residual df.
    max(lengths(path_model(spec)$equations)) + 3
  )
}

group_split <- function(spec) {
  whole <- function(x) abs(x - round(x)) < 1e-9
  # Two groups in a ratio other than 1 are rounded at every total.
  if (!is.null(rounded_ratio(spec))) return(NULL)
  if (identical(spec$design, "meta_analysis") && identical(spec$template, "subgroups")) {
    g <- length(unlist(spec$population$effects))
    return(list(rule = sprintf("split equally between the %d kinds of study", g), valid = function(n) n %% g == 0))
  }
  if (spec$template == "2x2_between" && unequal_cells(spec)) {
    w <- cell_ratio_vector(spec)
    return(list(
      rule = sprintf("split into 4 whole cells in the ratio %s", paste(format_number(w), collapse = " : ")),
      valid = function(n) all(whole(n * w / sum(w)))
    ))
  }
  if (spec$template == "2x2_between") {
    return(list(rule = "split into 4 equal cells for a 2x2 between-participants design", valid = function(n) n %% 4 == 0))
  }
  if (spec$template == "2x2_mixed" && !unequal_groups(spec)) {
    return(list(rule = "split into 2 equal groups for the between-participants factor", valid = function(n) n %% 2 == 0))
  }
  if (spec$template == "tost_two_proportions") {
    return(list(rule = "split into 2 equal groups (TOSTER takes one group size)", valid = function(n) n %% 2 == 0))
  }
  if (identical(spec$design, "irt")) {
    return(list(rule = "split into 2 equal groups, as irtpwr's DIF model assumes", valid = function(n) n %% 2 == 0))
  }
  if (identical(spec$design, "signal_detection") && identical(spec$variables$G$type, "binary")) {
    return(list(rule = "split into 2 equal groups", valid = function(n) n %% 2 == 0))
  }
  if (spec$template == "growth_curve") {
    w <- c(1, allocation_ratio(spec))
    if (isTRUE(all.equal(w[2], 1))) {
      return(list(rule = "split into 2 equal groups", valid = function(n) n %% 2 == 0))
    }
    return(list(rule = sprintf("split into 2 whole groups in the ratio %s", paste(format_number(w), collapse = " : ")),
      valid = function(n) all(whole(n * w / sum(w)))))
  }
  if (identical(spec$template, "manova") && !is.null(spec$variables$B)) {
    cells <- manova_groups(spec)
    return(list(rule = sprintf("split into %d equal groups, one per combination of A and B", cells), valid = function(n) n %% cells == 0))
  }
  if (identical(spec$template, "crossed_two_condition") && identical(spec$goal$unit, "items")) {
    if (identical(spec$population$item_design %||% "between", "within")) return(NULL)
    return(list(rule = "an even number of items, half in each condition", valid = function(n) n %% 2 == 0))
  }
  if (identical(spec$template, "crossed_two_condition") && identical(spec$variables$X$type, "between_factor")) {
    return(list(rule = "split into 2 equal groups, one per condition", valid = function(n) n %% 2 == 0))
  }
  if (identical(spec$template, "repeated_glmm") && !is.null(spec$variables$W)) {
    g <- length(spec$variables$W$levels)
    return(list(rule = sprintf("split into %d equal groups, one per group of %s", g, spec$variables$W$label %||% "W"),
      valid = function(n) n %% g == 0))
  }
  if (spec$template %in% c("binary_mediator", "ordinal_mediator", "binary_or_count_outcome") && identical(spec$variables$X$type, "binary")) {
    return(list(rule = "split into 2 equal groups, one per group of X", valid = function(n) n %% 2 == 0))
  }
  if (identical(spec$template, "multicategorical")) {
    k <- length(spec$variables$X$levels)
    return(list(rule = sprintf("split into %d equal groups, one per group of X", k), valid = function(n) n %% k == 0))
  }
  if (spec$template %in% c("crossed_conditions", "repeated_glmm") && identical(spec$variables$X$type, "between_factor")) {
    k <- length(spec$variables$X$levels)
    return(list(rule = sprintf("split into %d equal groups, one per condition", k), valid = function(n) n %% k == 0))
  }
  if (identical(spec$template, "three_level")) {
    site <- spec$population$group_size * spec$population$groups_per_site
    step <- if (identical(spec$population$assignment, "site")) 2 * site else site
    return(list(rule = sprintf("a whole number of sites of %d people%s", site,
      if (identical(spec$population$assignment, "site")) ", an even number of them" else ""), valid = function(n) n %% step == 0))
  }
  if (identical(spec$template, "two_level")) {
    m <- spec$population$cluster_size
    k <- spec$population$groups_per_site
    if (!is.null(k)) {
      return(list(rule = sprintf("a whole number of sites of %d groups of %d", k, m), valid = function(n) n %% (m * k) == 0))
    }
    return(list(rule = sprintf("a whole number of groups of %d", m), valid = function(n) n %% m == 0))
  }
  if (unequal_groups(spec)) {
    w <- group_ratio_vector(spec)
    return(list(
      rule = sprintf("split into %d whole groups in the ratio %s", length(w), paste(format_number(w), collapse = " : ")),
      valid = function(n) all(whole(n * w / sum(w)))
    ))
  }
  if (spec$template %in% c("oneway_between", "oneway_ancova", "oneway_contrast", "mixed", "manova", "group_moderator")) {
    k <- length(spec$variables$A$levels)
    return(list(rule = sprintf("split into %d equal groups", k), valid = function(n) n %% k == 0))
  }
  if (identical(spec$template, "invariance") && !identical(spec$population$over, "occasions") && (spec$population$n_groups %||% 2) > 2) {
    k <- spec$population$n_groups
    return(list(rule = sprintf("split into %d equal groups", k), valid = function(n) n %% k == 0))
  }
  if (identical(spec$template, "proportion_trend")) {
    k <- length(spec$variables$X$levels)
    return(list(rule = sprintf("split into %d equal groups", k), valid = function(n) n %% k == 0))
  }
  if (spec$template %in% c("factorial_between", "factorial_ancova", "factorial")) {
    cells <- length(spec$variables$A$levels) * length(spec$variables$B$levels)
    return(list(rule = sprintf("split into %d equal groups, one per cell", cells), valid = function(n) n %% cells == 0))
  }
  if (spec$template == "factorial_three") {
    groups <- three_factor_groups(spec)
    if (groups == 1) {
      return(NULL)
    }
    return(list(
      rule = sprintf("split into %d equal groups, one per combination of the between-participants factors", groups),
      valid = function(n) n %% groups == 0
    ))
  }
  if (spec$template == "multisite") {
    m <- spec$population$cluster_size
    return(list(
      rule = sprintf("be a whole number of groups of %s", format_number(m)),
      valid = function(n) n %% m == 0
    ))
  }
  if (spec$template == "group_treatment") {
    m <- spec$population$cluster_size
    return(list(
      rule = sprintf("be a whole number of groups of %s in the grouped condition, with as many people again taking part individually", format_number(m)),
      valid = function(n) n %% (2 * m) == 0
    ))
  }
  if (spec$template == "cluster_randomised") {
    m <- spec$population$cluster_size
    return(list(
      rule = sprintf("be a whole number of groups of %s, the same number of groups in each condition", format_number(m)),
      valid = function(n) n %% (2 * m) == 0
    ))
  }
  if (spec$template %in% c("independent_t", "two_proportions", "two_correlations", "two_variances", "ordinal_two_groups", "tost_independent",
                           "noninf_independent", "noninf_two_proportions", "log_rank") ||
      (identical(spec$template, "invariance") && !identical(spec$population$over, "occasions") && (spec$population$n_groups %||% 2) == 2)) {
    ratio <- allocation_ratio(spec)
    return(list(
      rule = sprintf("split into two whole groups in the ratio 1 : %s", format_number(ratio)),
      valid = function(n) whole(n / (1 + ratio)) && whole(n * ratio / (1 + ratio))
    ))
  }
  NULL
}

target_effect_is_zero <- function(spec) {
  pop <- spec$population
  paths <- pop$paths
  value <- switch(
    spec$design,
    basic_test = switch(
      spec$template,
      one_sample_t = pop$d,
      independent_t = pop$d,
      paired_t = pop$dz,
      one_proportion = pop$p - pop$p0,
      mcnemar = pop$p_second_only - pop$p_first_only,
      correlation = ,
      repeated_measures_correlation = pop$r,
      two_proportions = pop$p1 - pop$p2,
      two_correlations = pop$r1 - pop$r2,
      overlapping_correlations = ,
      nonoverlapping_correlations = dependent_correlation_difference(spec),
      one_variance = pop$var - pop$var0,
      # No trend when every group has the same proportion.
      proportion_trend = diff(range(as.numeric(unlist(pop$proportions)))),
      two_variances = ,
      paired_variances = pop$var1 - pop$var2,
      # The largest difference between two groups on any outcome.
      manova = if (manova_by_v(spec)) pop$pillai_v else {
        means <- do.call(rbind, lapply(pop$means, as.numeric))
        if (is.null(spec$variables$B)) {
          max(apply(means, 2, function(x) diff(range(x))))
        } else {
          # Each outcome's cell means as an A by B table: the spread of the
          # effect tested (row means, column means, or what is left after
          # both, for the interaction).
          k <- length(spec$variables$A$levels)
          max(apply(means, 2, function(x) {
            cells <- matrix(x, nrow = k, byrow = TRUE)
            switch(spec$target_test$effect,
              main_effect_A = diff(range(rowMeans(cells))),
              main_effect_B = diff(range(colMeans(cells))),
              interaction = max(abs(cells - outer(rowMeans(cells), colMeans(cells), "+") + mean(cells))))
          }))
        }
      },
      # The largest difference between a mean and its fixed value.
      hotelling_one = max(abs(as.numeric(unlist(pop$means)) - as.numeric(unlist(pop$mu0)))),
      chi_square_gof = if (chisq_by_w(spec)) pop$w else {
        p <- as.numeric(unlist(pop$probabilities))
        p0 <- as.numeric(unlist(pop$null_probabilities %||% rep(1 / length(p), length(p))))
        max(abs(p - p0))
      },
      chi_square_independence = if (chisq_by_w(spec)) pop$w else {
        p <- matrix(as.numeric(unlist(pop$probabilities)), nrow = length(pop$probabilities), byrow = TRUE)
        max(abs(p - outer(rowSums(p), colSums(p))))
      }
    ),
    factorial_anova = if (pairwise_comparison(spec)) {
      # The chosen pair's difference (an unknown pair is reported by
      # check_pairwise()).
      pair <- pairwise_levels(spec)
      if (length(pair) == 2 && !anyNA(pair)) diff(as.numeric(unlist(pop$means))[pair]) else 1
    } else {
      anova_contrast(spec)
    },
    # An equivalence test has something to show whenever the bound is above
    # 0 (the schema requires it), whatever the expected difference.
    equivalence_test = pop$bound %||% pop$margin,
    multiple_regression = switch(spec$template, r2_zero = pop$r2, single_coefficient = pop$partial_r2, pop$r2_full - pop$r2_reduced),
    logistic_regression = switch(spec$template,
      factorial = {
        design <- logistic_factorial_design(spec)
        max(abs(design$betas[design$tested]))
      },
      # Multinomial: X's coefficient for the category tested, or for any
      # category when all are tested together.
      multinomial = {
        slopes <- multinomial_coefficients(spec)$slopes
        k <- multinomial_category(spec)
        if (is.null(k) || is.na(k)) max(abs(slopes)) else slopes[[k - 1]]
      },
      interaction = log(pop$odds_ratio_xw),
      # Moderation of an outcome in categories: the X x W coefficient for
      # the category tested, or for any category when all are tested.
      multinomial_interaction = {
        bxw <- log(as.numeric(unlist(pop$odds_ratios_xw)))
        k <- multinomial_category(spec)
        if (!length(bxw)) 1 else if (is.null(k) || is.na(k)) max(abs(bxw)) else bxw[[k - 1]]
      },
      log(pop$odds_ratio)
    ),
    ordinal_regression = log(pop$odds_ratio),
    mixed_model = if (identical(spec$template, "growth_curve")) {
      pop$slope_difference
    } else if (identical(spec$template, "two_level")) {
      # Several effects tested together: joint power needs every one, so
      # the smallest of them counts.
      b <- c(x = pop$b_X, w = pop$b_W, z = pop$b_Z %||% NA, "x:w" = pop$b_XW, "x:z" = pop$b_XZ %||% NA)
      min(abs(b[two_level_terms(spec$target_test$effect, !is.null(pop$groups_per_site))]))
    } else if (identical(spec$template, "three_level")) {
      if (identical(spec$variables$Y$type, "binary")) diff(as.numeric(unlist(pop$probabilities))) else pop$d
    } else if (identical(spec$template, "item_predictor")) {
      pop$slope
    } else if (identical(spec$template, "repeated_glmm") && !is.null(spec$variables$W)) {
      # The group-by-condition interaction: no effect when every group
      # changes alike (every interaction coefficient 0).
      inputs <- tryCatch(repeated_glmm_inputs(spec), error = function(e) NULL)
      if (is.null(inputs)) 1 else max(abs(inputs$fixef[grepl(":", inputs$fixef_names, fixed = TRUE)]), 0)
    } else if (identical(spec$template, "repeated_glmm")) {
      # The conditions' log rates (or log odds): no difference when all are
      # equal.
      centre <- if (identical(spec$variables$Y$type, "count")) log(as.numeric(unlist(pop$rates))) else
        if (identical(spec$variables$Y$type, "categorical")) log(as.numeric(unlist(pop$odds_ratios))) else
        stats::qlogis(as.numeric(unlist(pop$probabilities)))
      if (length(centre)) max(abs(centre - mean(centre))) else 1
    } else if (identical(spec$template, "crossed_conditions")) {
      means <- as.numeric(unlist(pop$means %||% pop$probabilities))
      pair <- match(unlist(spec$target_test$comparison), unlist(spec$variables$X$levels))
      if (identical(spec$target_test$effect, "pairwise")) {
        if (length(pair) == 2 && !anyNA(pair)) diff(means[pair]) else 1
      } else {
        max(abs(means - mean(means)))
      }
    } else if (identical(spec$variables$Y$type, "binary")) {
      p <- as.numeric(unlist(pop$probabilities))
      if (length(p) == 2) diff(p) else 1
    } else {
      pop$difference
    },
    poisson_regression = switch(spec$target_test$effect %||% "rate_ratio",
      interaction = log(pop$rate_ratio_xw),
      zero_odds_ratio = log(pop$zero_odds_ratio %||% 1),
      rate_and_zero = max(abs(log(c(pop$rate_ratio, pop$zero_odds_ratio %||% 1)))),
      log(pop$rate_ratio)
    ),
    cluster_trial = if (identical(pop$metric, "proportion")) pop$p2 - pop$p1 else pop$d,
    # Never 0 in practice for model fit: the schema refuses it, as
    # semPower does.
    sem = switch(
      spec$template,
      model_fit = pop$rmsea,
      invariance = if (identical(pop$level, "metric")) pop$loading_group2 - pop$loading else pop$intercept_difference,
      factor_correlation = pop$r,
      latent_regression = pop$slopes[[pop$tested %||% 1L]]
    ),
    regression_interaction = if (identical(pop$metric, "r2_change")) pop$r2_change else if (identical(spec$template, "three_way")) pop$b_XWZ else if (identical(spec$template, "group_moderator")) diff(range(as.numeric(unlist(pop$r_xy)))) else if (identical(pop$metric, "r2_change")) pop$r2_change else pop$r_XW_Y,
    mediation = if (identical(spec$template, "multicategorical")) mcx_tested_effect(spec) else
      if (identical(spec$template, "binary_mediator")) binm_tested_effect(spec) else
      if (identical(spec$template, "ordinal_mediator")) ordm_tested_effect(spec) else
      if (identical(spec$template, "binary_or_count_outcome")) yglm_tested_effect(spec) else {
      nodes <- trimws(strsplit(spec$target_test$path, "->", fixed = TRUE)[[1]])
      prod(vapply(seq_len(length(nodes) - 1), function(i) {
        as.numeric(paths[[paste0(nodes[i], "->", nodes[i + 1])]])
      }, numeric(1)))
    },
    moderated_mediation = switch(
      spec$template,
      process_7 = paths[[paste0("XW->", modmed_mediator(spec))]] * paths[[paste0(modmed_mediator(spec), "->Y")]],
      process_14 = paths[[paste0("X->", modmed_mediator(spec))]] * paths[[paste0(modmed_mediator(spec), "W->Y")]],
      process_8 = ,
      process_58 = ,
      process_59 = cond_indirect_difference_value(spec)
    ),
    meta_analysis = if (identical(spec$template, "subgroups")) {
      e <- as.numeric(unlist(pop$effects))
      max(abs(e - mean(e)))
    } else if (identical(spec$template, "meta_regression")) {
      pop$slope
    } else if (identical(spec$template, "heterogeneity")) {
      pop$i2
    } else {
      pop$effect
    },
    irt = max(abs(c(unlist(pop$b_shift %||% 0), unlist(pop$a_change %||% 0)))),
    signal_detection = diff(as.numeric(unlist(pop$dprime))),
    mixture = pop$separation,
    factor_analysis = pop$loading,
    time_series = switch(spec$target_test$effect %||% "level", level = pop$level_change %||% 0,
      slope = pop$slope_change %||% 0, both = max(abs(c(pop$level_change %||% 0, pop$slope_change %||% 0)))),
    panel = switch(spec$target_test$effect %||% "cross_lagged_xy", cross_lagged_xy = pop$cross_lagged_xy,
      cross_lagged_yx = pop$cross_lagged_yx, autoregressive_x = pop$autoregressive_x, autoregressive_y = pop$autoregressive_y),
    reliability = switch(spec$template,
      icc = pop$icc - pop$icc_null,
      cronbach_alpha = pop$reliability - pop$reliability_null,
      kappa = pop$kappa - pop$kappa_null,
      # The room between the limits of agreement and the margin.
      bland_altman = pop$margin - abs(pop$bias) - stats::qnorm(1 - (1 - (spec$target_test$agree_level %||% 0.95)) / 2) * pop$sd_difference
    ),
    survival = if (identical(spec$template, "log_rank")) {
      p <- as.numeric(unlist(pop$p_event))
      p[2] - p[1]
    } else {
      log(pop$hazard_ratio)
    },
    dyadic = {
      # Several effects tested together: joint power needs every one, so
      # the smallest of them counts.
      b <- apim_paths(spec)
      at <- apim_effect_labels[[spec$target_test$effect]]
      values <- b[at]
      if (is.null(at) || anyNA(values)) 1 else min(abs(values))
    }
  )
  isTRUE(abs(value) < 1e-12)
}

# Three factors: how many groups of different people (the combinations of
# the between-participants factors' levels; 1 when every factor is within).
three_factor_groups <- function(spec) {
  as.integer(prod(vapply(c("A", "B", "C"), function(v) {
    if (identical(spec$variables[[v]]$type, "within_factor")) 1L else length(spec$variables[[v]]$levels)
  }, integer(1))))
}

# The mediator whose index of moderated mediation is tested: the middle of
# 'target_test > path' (X->Mk->Y) with several mediators, else M.
modmed_mediator <- function(spec) {
  path <- spec$target_test$path
  if (is.null(path)) {
    return("M")
  }
  nodes <- trimws(strsplit(path, "->", fixed = TRUE)[[1]])
  nodes[2]
}

# Ordinal outcome, two groups ------------------------------------------------

# One share per category of Y, summing to 1 (powertools::propodds() needs
# both).
# Meta-analysis -------------------------------------------------------------

# A planned meta-analysis (metapower): a correlation between -1 and 1, a
# one-sided test in the direction of the effect, and no sensitivity
# analysis yet (metapower solves for power only).
# Dyadic data (E44): the paths that match how the members are told apart,
# the effect tested among them, and variances that stay positive.
check_apim <- function(spec) {
  pop <- spec$population
  distinguishable <- isTRUE(pop$distinguishable)
  w <- apim_has_w(spec)
  own <- if (distinguishable) c("actor_1", "actor_2", "partner_12", "partner_21") else c("actor", "partner")
  other <- if (distinguishable) c("actor", "partner") else c("actor_1", "actor_2", "partner_12", "partner_21")
  w_own <- if (distinguishable) c("moderation_1", "moderation_2", "w_y_1", "w_y_2") else c("moderation", "w_y")
  w_other <- if (distinguishable) c("moderation", "w_y") else c("moderation_1", "moderation_2", "w_y_1", "w_y_2")
  if (w) {
    own <- c(own, w_own, "r_xw")
    other <- c(other, w_other)
  } else {
    other <- c(other, w_own, w_other, "r_xw")
  }
  effects <- c(
    if (distinguishable) c("actor_1", "actor_2", "partner_12", "partner_21", "both_actors", "both_partners", "all_four") else c("actor", "partner", "actor_and_partner"),
    if (w && distinguishable) c("moderation_1", "moderation_2", "both_moderations", "actors_and_moderations"),
    if (w && !distinguishable) c("moderation", "actor_and_moderation")
  )
  problems <- character()
  missing <- own[vapply(own, function(k) is.null(pop[[k]]), logical(1))]
  if (length(missing)) {
    problems <- c(problems, sprintf("Give %s (0 for no effect).", paste(sprintf("'population > %s'", missing), collapse = ", ")))
  }
  extra <- other[!vapply(other, function(k) is.null(pop[[k]]), logical(1))]
  no_w <- if (!w) intersect(extra, c(w_own, w_other, "r_xw")) else character()
  extra <- setdiff(extra, no_w)
  if (length(no_w)) {
    problems <- c(problems, sprintf("%s %s only with a pair-level moderator ('variables > W'); add W or remove %s.",
      paste(sprintf("'population > %s'", no_w), collapse = ", "), if (length(no_w) == 1) "applies" else "apply",
      if (length(no_w) == 1) "it" else "them"))
  }
  if (length(extra)) {
    problems <- c(problems, sprintf("%s %s for %s members; remove %s.", paste(sprintf("'population > %s'", extra), collapse = ", "),
      if (length(extra) == 1) "is" else "are", if (distinguishable) "indistinguishable" else "distinguishable",
      if (length(extra) == 1) "it" else "them"))
  }
  if (!distinguishable && !is.null(pop$members)) {
    problems <- c(problems, "'population > members' names the members of distinguishable dyads; remove it, or set 'distinguishable' to true.")
  }
  if (!spec$target_test$effect %in% effects) {
    problems <- c(problems, sprintf("'target_test > effect' should be one of %s for %s members%s.",
      paste(sprintf("\"%s\"", effects), collapse = ", "), if (distinguishable) "distinguishable" else "indistinguishable",
      if (w) " with a moderator" else ""))
  }
  if (length(problems)) return(problems)
  r2 <- apim_r_squared(spec)
  bad <- names(r2)[r2 >= 1]
  if (length(bad)) {
    problems <- c(problems, sprintf("These effects are impossible together: they explain all of the variance in a member's %s (R-squared %s). Make them smaller.",
      var_label(spec, "Y"), format_number(round(max(r2), 3))))
  }
  problems
}

check_meta_analysis <- function(spec) {
  pop <- spec$population
  problems <- character()
  subgroups <- meta_subgroups(spec)
  effects <- as.numeric(unlist(if (subgroups) pop$effects else pop$effect))
  if (identical(pop$metric, "r") && any(abs(effects) >= 1)) {
    problems <- c(problems, sprintf("A correlation ('population > %s' with metric \"r\") must be between -1 and 1.",
      if (subgroups) "effects" else "effect"))
  }
  if (identical(pop$metric, "d") && pop$study_size %% 2 != 0) {
    problems <- c(problems, sprintf(paste0(
      "With Cohen's d each study has two groups of equal size, so 'population > study_size' must be even; ",
      "%d isn't."), as.integer(pop$study_size)))
  }
  alternative <- spec$target_test$alternative %||% "two_sided"
  if (identical(spec$template, "dependent_effects") && !identical(alternative, "two_sided")) {
    problems <- c(problems, "POMADE's test of the average effect is two-sided: remove 'target_test > alternative' or set it to \"two_sided\".")
  }
  if (subgroups && !identical(alternative, "two_sided")) {
    problems <- c(problems, "The test that kinds of study differ has no direction (a Q test): remove 'target_test > alternative' or set it to \"two_sided\".")
  }
  if (!subgroups && !spec$template %in% c("meta_regression", "heterogeneity") && !identical(alternative, "two_sided") && pop$effect != 0 &&
      !identical(alternative, if (pop$effect > 0) "greater" else "less")) {
    problems <- c(problems, "A one-sided test of a meta-analysis runs in the direction of the expected effect.")
  }
  if (identical(spec$goal$type, "sensitivity") && !identical(spec$template, "mean_effect")) {
    problems <- c(problems, paste0(
      "For this meta-analysis question powerkit gives power, or the number of studies needed; the smallest detectable ",
      "effect is available for the average effect only."))
  }
  # The Hartung-Knapp test is for the random-effects model and is
  # simulated; the z test is metapower's formula.
  if (identical(spec$target_test$model, "fixed") && identical(spec$target_test$test, "hartung_knapp")) {
    problems <- c(problems, "The Hartung-Knapp test is for the random-effects model; the fixed-effect model uses the z test.")
  }
  method <- spec$options$method
  simulated <- hartung_knapp_test(spec) || spec$template %in% c("meta_regression", "heterogeneity")
  if (spec$template %in% c("meta_regression", "heterogeneity") && !identical(alternative, "two_sided")) {
    problems <- c(problems, sprintf("%s is two-sided here: remove 'target_test > alternative' or set it to \"two_sided\".",
      if (identical(spec$template, "heterogeneity")) "The test of heterogeneity (a Q test) has no direction and" else "The test of the moderator's slope"))
  }
  if (!hartung_knapp_test(spec) && spec$template %in% c("meta_regression", "heterogeneity") && identical(method, "exact")) {
    problems <- c(problems, "No package has a formula for this test's power, so it is simulated: remove 'options > method' \"exact\".")
  }
  if (hartung_knapp_test(spec) && identical(method, "exact")) {
    problems <- c(problems, paste0(
      "The Hartung-Knapp test is simulated (no package has a formula for its power); for metapower's formula, ",
      "set 'target_test > test' to \"z\"."))
  }
  if (!simulated && (identical(method, "simulation") || !is.null(spec$options$nrep))) {
    problems <- c(problems, sprintf("%s, so there is nothing to simulate; remove 'options > nrep'.",
      if (identical(spec$template, "dependent_effects")) "POMADE works out power by formula" else "The z test is worked out by formula (metapower)"))
  }
  problems
}

check_ordinal_two_groups <- function(spec) {
  p <- as.numeric(unlist(spec$population$probabilities))
  levels <- unlist(spec$variables$Y$levels)
  problems <- character()
  if (length(p) != length(levels)) {
    problems <- c(problems, sprintf(
      "'population > probabilities' has %d values, but %s has %d categories; give one share for each category, in the same order.",
      length(p), var_label(spec, "Y"), length(levels)
    ))
  }
  if (abs(sum(p) - 1) > 1e-6) {
    problems <- c(problems, sprintf(
      "The shares of group 1 in each category must add up to 1; they add up to %s.",
      format_number(round(sum(p), 4))
    ))
  }
  problems
}

# Logistic factorial ---------------------------------------------------------

# One row of proportions per level of A, one value per level of B.
check_logistic_factorial <- function(spec) {
  rows <- spec$population$probabilities
  a <- length(spec$variables$A$levels)
  b <- length(spec$variables$B$levels)
  if (length(rows) == a && all(lengths(rows) == b)) {
    return(character())
  }
  sprintf(
    "'population > probabilities' needs %d rows (one per level of %s), each with %d proportions (one per level of %s).",
    a, var_label(spec, "A"), b, var_label(spec, "B")
  )
}

# An ANOVA given by its partial eta-squared (pwrss's F test, as in G*Power):
# equal groups and the ANOVA F test only, since the group means that
# Welch's F, the Kruskal-Wallis test and unequal cells need aren't given.
# Whether the ANCOVA's covariates are measured on each person ("random",
# Shieh's method, the default) or fixed by the design ("fixed", as G*Power
# takes them), 17 November 2026.
check_ancova_covariate <- function(spec) {
  model <- spec$target_test$covariate_model
  if (is.null(model)) return(character())
  if (!spec$template %in% c("oneway_ancova", "factorial_ancova")) {
    return("'target_test > covariate_model' describes an ANCOVA's covariates; remove it for this design.")
  }
  if (identical(spec$target_test$method, "bayes_factor") && identical(model, "fixed")) {
    return(paste0(
      "The Bayes factor ANCOVA is simulated with covariates measured on each person; ",
      "set 'target_test > covariate_model' to \"random\" or remove it."))
  }
  if (identical(spec$population$metric, "eta_squared") && identical(model, "random")) {
    return(paste0(
      "An effect given as partial eta-squared is planned with the covariates fixed: ",
      "Shieh's method for measured covariates needs the adjusted means. Give the means, or set ",
      "'target_test > covariate_model' to \"fixed\"."))
  }
  character()
}

check_eta_squared_anova <- function(spec) {
  if (!spec$template %in% eta_squared_templates) {
    return(paste0(
      "An effect given as partial eta-squared ('population > metric' \"eta_squared\") is available for ",
      "between-participants ANOVA (templates oneway_between, 2x2_between, factorial_between and factorial_three), ",
      "ANCOVA (oneway_ancova, factorial_ancova) and repeated-measures or mixed ANOVA with one within factor ",
      "(oneway_within, 2x2_mixed, mixed) only."))
  }
  if (identical(spec$template, "factorial_three") &&
      any(vapply(c("A", "B", "C"), function(v) identical(spec$variables[[v]]$type, "within_factor"), logical(1)))) {
    return(paste0(
      "With three factors, partial eta-squared is available when every factor is between participants (different ",
      "people in every cell). With a within-participants factor, give the cell means, the SD and the ",
      "correlation instead."))
  }
  ancova <- spec$template %in% c("oneway_ancova", "factorial_ancova")
  method <- spec$target_test$method %||% if (ancova) "ancova_f" else "anova_f"
  if (!identical(method, if (ancova) "ancova_f" else "anova_f")) {
    test <- switch(method, welch_f = "Welch's F test", kruskal_wallis = "The Kruskal-Wallis test", friedman = "Friedman's test",
      jonckheere_terpstra = "The Jonckheere-Terpstra test", aligned_rank_transform = "The aligned rank transform", bayes_factor = "The Bayes factor ANOVA",
      t_test = "Pairwise comparisons, which need to know which groups differ,", sprintf("The test '%s'", method))
    return(sprintf(paste0(
      "Partial eta-squared works only with the ANOVA F test. %s needs the mean in each group or condition and the SD: ",
      "give the means instead ('population > metric' \"raw\" or \"standardised\")."), test))
  }
  if (!is.null(spec$options$cell_ratio) && length(unique(as.numeric(unlist(spec$options$cell_ratio)))) > 1) {
    return("With partial eta-squared the groups are equal in size; for unequal groups, give the cell means instead.")
  }
  if (identical(spec$options$method, "simulation")) {
    return("With partial eta-squared power is worked out by formula (pwrss); simulation needs the group means.")
  }
  character()
}

# The population difference between the conditional indirect effects at
# W = w_to and W = w_from (models 8, 58 and 59): (a1 + a3 w)(b1 + b3 w)
# at each, with b3 0 for model 8 (its moderation of the direct path
# doesn't enter the indirect effect).
cond_indirect_difference_value <- function(spec) {
  paths <- spec$population$paths
  get <- function(name) as.numeric(paths[[name]] %||% 0)
  w <- as.numeric(unlist(spec$target_test$w_values %||% list(-1, 1)))
  at <- function(v) (get("X->M") + get("XW->M") * v) * (get("M->Y") + get("MW->Y") * v)
  at(w[2]) - at(w[1])
}

# Signal detection (d' in two conditions): the correlation of a person's d'
# belongs to the same people in both conditions.
check_dprime <- function(spec) {
  pop <- spec$population
  if (!is.null(pop$r_dprime) && !identical(spec$variables$G$type, "within_factor")) {
    return("'population > r_dprime' is the correlation of a person's d' in the two conditions, so it belongs to the same people in both (G a within factor); with two groups, remove it.")
  }
  character()
}

# Latent profile analysis: one share for each profile, adding up to 1.
# A value the smallest-detectable-effect search finds may be left out for
# that goal only.
searched_value_check <- function(spec, name, words) {
  if (is.null(spec$population[[name]]) && !identical(spec$goal$type, "sensitivity")) {
    return(sprintf("Give %s ('population > %s'): it may be left out only when the goal is the smallest detectable effect.", words, name))
  }
  character()
}

check_lpa <- function(spec) {
  pop <- spec$population
  problems <- searched_value_check(spec, "separation", "the separation between neighbouring profiles")
  if (is.null(pop$shares)) return(problems)
  shares <- as.numeric(unlist(pop$shares))
  if (length(shares) != pop$profiles) {
    problems <- c(problems, sprintf("'population > shares' needs one share for each of the %d profiles.", pop$profiles))
  } else if (abs(sum(shares) - 1) > 1e-6) {
    problems <- c(problems, sprintf("'population > shares' should add up to 1; they add up to %s.", format(signif(sum(shares), 4))))
  }
  problems
}

# Random-intercept cross-lagged panel model: the lagged effects must make a
# stationary process (the eigenvalues of Phi inside the unit circle, as
# powRICLPM requires), and with the within-person parts at variance 1 and
# correlating within_correlation, the residual covariance left after the
# lagged effects must be a valid covariance matrix.
check_riclpm <- function(spec) {
  pop <- spec$population
  needed <- c("autoregressive_x", "autoregressive_y", "cross_lagged_xy", "cross_lagged_yx")
  if (!all(vapply(needed, function(k) is.numeric(pop[[k]]), logical(1)))) return(character())
  phi <- riclpm_phi(pop$autoregressive_x, pop$autoregressive_y, pop$cross_lagged_xy, pop$cross_lagged_yx)
  if (any(Mod(eigen(phi, only.values = TRUE)$values) >= 1)) {
    return("These autoregressive and cross-lagged effects are too large together: the scores would grow without limit over the waves. Use smaller lagged effects.")
  }
  r <- pop$within_correlation %||% 0
  within <- matrix(c(1, r, r, 1), 2)
  residual <- within - phi %*% within %*% t(phi)
  if (any(eigen(residual, symmetric = TRUE, only.values = TRUE)$values <= 0)) {
    return("These lagged effects and the correlation between X and Y at the same wave can't all hold: together they would explain more than all of a score's within-person variation. Use smaller lagged effects or a different correlation.")
  }
  character()
}

# The degrees of freedom of a mixed model's t or F test (17 November
# 2026): Satterthwaite's or Kenward and Roger's, for the simr mixed models
# with a score. A yes/no outcome is tested by glmer's Wald or
# likelihood-ratio test, which have no such correction.
check_df_method <- function(spec) {
  df_method <- spec$target_test$df_method
  if (is.null(df_method)) return(character())
  simr_templates <- c("crossed_two_condition", "crossed_conditions", "two_level", "three_level", "item_predictor")
  if (!identical(spec$design, "mixed_model") || !spec$template %in% simr_templates) {
    return("'target_test > df_method' chooses the degrees of freedom of a mixed model's t or F test (participants and items, people in groups or three levels); remove it here.")
  }
  if (identical(spec$variables$Y$type, "binary") && identical(df_method, "kenward_roger")) {
    return("Kenward and Roger's degrees of freedom are for a score; a yes/no outcome is tested by glmer's Wald or likelihood-ratio test. Remove 'target_test > df_method'.")
  }
  character()
}
