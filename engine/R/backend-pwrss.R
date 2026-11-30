# Backend adapter: wave 2 tests by exact or analytic formula, via pwrss.
#
# Engine groundwork only (not wired into the app or the question tree):
#   one proportion     basic_test/one_proportion: the exact binomial test,
#                      pwrss::power.exact.oneprop()
#   McNemar's test     basic_test/mcnemar: McNemar's exact test,
#                      pwrss::power.exact.mcnemar(method = "exact")
#   Welch's t-test     basic_test/independent_t with welch_t, unless
#                      options > method = "simulation" is requested:
#                      pwrss::power.t.welch() (Bulus, 2024's formulas).
#                      Spower's simulation is the other route.
#   R-squared          multiple_regression/r2_zero and r2_increase: the F
#                      test, pwrss::power.f.regression(); single_coefficient
#                      (the usual test, method f_test) is the F test of one
#                      predictor (k.tested = 1), the square of its t test.
#                      pwrss's formula treats the predictors as fixed, so
#                      it runs with target_test > predictor_model "fixed";
#                      by default (measured predictors) powerkit's formula
#                      in regression-measured.R gives the power instead
#   Fisher's exact     basic_test/two_proportions with method fisher_exact:
#                      pwrss::power.exact.fisher(method = "exact")
#   goodness of fit    basic_test/chi_square_gof: Cohen's w from
#                      pwrss::probs.to.w() (or given, population > metric
#                      "w"), then pwrss::power.chisq.gof()
#   two correlations   basic_test/two_correlations: Fisher's z test,
#                      pwrss::power.z.twocors()
#   dependent          basic_test/overlapping_correlations (X with Y vs X
#   correlations       with Z) and nonoverlapping_correlations (X1 with Y1
#                      vs X2 with Y2), one group: Steiger's (1980) z test,
#                      pwrss::power.z.twocors.steiger(), unpooled as in
#                      G*Power (Departure 12)
#   ANCOVA             factorial_anova/oneway_ancova and factorial_ancova
#                      (two between factors): Shieh's method,
#                      pwrss::power.f.ancova.shieh(); for two factors the
#                      effect tested is chosen by its rows of pwrss's own
#                      factorial.contrasts() matrix; with covariates fixed
#                      by the design (target_test > covariate_model
#                      "fixed"), pwrss::power.f.ancova() as G*Power does
#   logistic           logistic_regression/single_predictor: the Wald z
#   regression         test of one predictor, pwrss::power.z.logistic()
#                      (Demidenko's 2007 method with its variance
#                      correction, pwrss's default)
#   Poisson            poisson_regression/single_predictor_count: the Wald
#   regression         z test of one predictor, pwrss::power.z.poisson()
#                      (Demidenko's method with its variance correction,
#                      as for logistic regression)
#   ANOVA from an      factorial_anova/oneway_between, 2x2_between,
#   effect size        factorial_between, factorial_three (every factor
#                      between) and the ANCOVAs with population > metric
#                      "eta_squared": the F test of the effect tested from
#                      its partial eta-squared, as G*Power takes it,
#                      pwrss::power.f.ancova() (with the ANCOVA's number of
#                      covariates, which take error df as in G*Power)
#   contrast           factorial_anova/oneway_contrast: a planned
#                      comparison between the levels of one factor, the t
#                      test of a weighted combination of the group means,
#                      pwrss::power.t.test() on power.t.contrasts()'s
#                      noncentrality and df (see the oneway_contrast entry)
# Each is one pwrss call, as a user would make it, at the total sample
# size n. Functions and arguments were checked in pwrss 1.3.3's help pages
# and sources (docs/coverage-roadmap.md, wave 2).

# Templates this adapter runs (Welch's t-test only on request).
pwrss_covers <- function(spec) {
  key <- paste(spec$design, spec$template, sep = "/")
  if (eta_squared_anova(spec) || interaction_r2_change(spec)) return(TRUE)
  key %in% c("basic_test/one_proportion", if (!mcnemar_chisq_test(spec)) "basic_test/mcnemar",
             "basic_test/chi_square_gof", "basic_test/two_correlations",
             "basic_test/overlapping_correlations", "basic_test/nonoverlapping_correlations",
             "factorial_anova/oneway_ancova", "factorial_anova/factorial_ancova",
             "factorial_anova/oneway_contrast",
             "multiple_regression/r2_zero", "multiple_regression/r2_increase",
             if (!robust_regression(spec)) "multiple_regression/single_coefficient",
             "logistic_regression/single_predictor",
             "poisson_regression/single_predictor_count") ||
    (identical(key, "basic_test/two_proportions") &&
      identical(spec$target_test$method, "fisher_exact")) ||
    (identical(key, "basic_test/independent_t") &&
      identical(spec$target_test$method, "welch_t") &&
      !identical(spec$options$method, "simulation"))
}

pwrss_backend <- function(spec, seed = NULL) {
  inputs <- pwrss_inputs(spec)
  step <- valid_n_step(spec)
  n_min <- step * ceiling(minimum_n(spec) / step)
  if (spec$template %in% c("independent_t", "two_correlations")) {
    # pwrss's Welch formula needs at least 3 degrees of freedom, and Fisher's
    # z more than 3 people per group; four in each group gives both.
    while (min(analysed_groups(spec, n_min)) < 4) n_min <- n_min + step
  }
  power_at <- function(n) pwrss_power(inputs, n)
  measured <- !is.null(inputs$measured)
  list(
    name = if (measured) "stats" else "pwrss",
    packages = if (measured) "stats" else "pwrss",
    methods = "exact",
    default_method = "exact",
    functions = c(exact = inputs$description),
    n_step = step,
    exact_min_n = n_min,
    exact_power = power_at,
    bracket_power = power_at,
    simulate = NULL,
    # The smallest detectable effect: pwrss's own power searched over the
    # effect at n (sensitivity-pwrss.R; regression since 6 November 2026,
    # the other formula tests since 16 November 2026).
    sensitivity = if (pwrss_search_available(spec)) {
      function(n, power) pwrss_sensitivity(spec, n, power)
    } else if (identical(spec$template, "independent_t")) {
      function(n, power) welch_sensitivity(spec, n, power)
    },
    details = function(n) {
      if (measured) inputs$measured_details(n) else pwrss_details(pwrss_output(inputs$fun, inputs$args(n)), inputs$fun)
    },
    # Exact tests of counts: power goes up and down with n.
    sawtooth = spec$template %in% c("one_proportion", "mcnemar") ||
      identical(spec$target_test$method, "fisher_exact"),
    check_run = function() pwrss_check_run(spec, inputs)
  )
}

# A between-participants ANOVA given by the partial eta-squared of the
# effect tested (G*Power's input) rather than by group means.
eta_squared_anova <- function(spec) {
  identical(spec$design, "factorial_anova") && identical(spec$population$metric, "eta_squared") &&
    spec$template %in% eta_squared_templates
}

# Every template that takes an effect given by its partial eta-squared.
eta_squared_templates <- c(
  "oneway_between", "2x2_between", "factorial_between", "factorial_three", "oneway_ancova", "factorial_ancova",
  "oneway_within", "2x2_mixed", "mixed"
)

# Repeated-measures and mixed ANOVA (factor A between, B within, or one
# within factor): pwrss's power.f.mixed.anova().
eta_squared_mixed_templates <- c("oneway_within", "2x2_mixed", "mixed")

# A two-way or three-way interaction given by its R-squared change
# (G*Power's input) rather than by InteractionPoweR's correlations: the F
# test of the highest product term in a model with X, W and XW (two-way),
# or with X, W, Z, their three two-way products and XWZ (three-way).
interaction_r2_change <- function(spec) {
  identical(spec$design, "regression_interaction") && isTRUE(spec$template %in% c("two_way", "three_way")) &&
    identical(spec$population$metric, "r2_change")
}

# The predictors in the interaction's model: 3 for X, W and XW; 7 for X,
# W, Z, XW, XZ, WZ and XWZ.
interaction_r2_predictors <- function(spec) if (identical(spec$template, "three_way")) 7 else 3

# The key each switch in this adapter dispatches on: the template, or
# "anova_eta_squared" for an ANOVA given by its partial eta-squared, or
# "interaction_r2_change" for an interaction given by its R-squared change.
pwrss_key <- function(spec) {
  if (eta_squared_anova(spec)) return("anova_eta_squared")
  if (interaction_r2_change(spec)) return("interaction_r2_change")
  spec$template
}

# The factor levels and pwrss's name for the effect tested, for
# power.f.ancova(): one factor (no target needed), or two (A, B or A:B).
eta_anova_design <- function(spec) {
  k <- length(spec$variables$A$levels)
  if (identical(spec$template, "oneway_within")) {
    return(list(levels = c(1, k), target = "within", df = k - 1, mixed = TRUE))
  }
  if (spec$template %in% eta_squared_mixed_templates) {
    m <- length(spec$variables$B$levels)
    effect <- spec$target_test$effect %||% "interaction"
    return(list(
      levels = c(k, m),
      target = switch(effect, main_effect_A = "between", main_effect_B = "within", interaction = "interaction"),
      df = switch(effect, main_effect_A = k - 1, main_effect_B = m - 1, interaction = (k - 1) * (m - 1)),
      mixed = TRUE
    ))
  }
  if (spec$template %in% c("oneway_between", "oneway_ancova")) {
    return(list(levels = k, target = NULL, df = k - 1))
  }
  if (identical(spec$template, "factorial_three")) {
    sizes <- c(A = k, B = length(spec$variables$B$levels), C = length(spec$variables$C$levels))
    factors <- switch(spec$target_test$effect %||% "interaction_ABC",
      main_effect_A = "A", main_effect_B = "B", main_effect_C = "C",
      interaction_AB = c("A", "B"), interaction_AC = c("A", "C"), interaction_BC = c("B", "C"),
      interaction_ABC = c("A", "B", "C"))
    return(list(levels = unname(sizes), target = paste(factors, collapse = ":"), df = prod(sizes[factors] - 1)))
  }
  m <- length(spec$variables$B$levels)
  effect <- spec$target_test$effect %||% "interaction"
  list(
    levels = c(k, m),
    target = switch(effect, main_effect_A = "A", main_effect_B = "B", interaction = "A:B"),
    df = switch(effect, main_effect_A = k - 1, main_effect_B = m - 1, interaction = (k - 1) * (m - 1))
  )
}

# The partial eta-squared passed to pwrss's power.f.mixed.anova() at total
# sample size n. A published one (as SPSS, R and JASP report it) is the
# effect's sum of squares over the error sum of squares, so the F test's
# noncentrality is f^2 times the error df: (n - groups) x (measurements - 1)
# for a within effect or the interaction, n - groups for the between
# effect. This is how Superpower's ANOVA_exact() relates its partial
# eta-squared to its noncentrality, and how G*Power's "as in SPSS" setting
# converts f (Superpower's vignette "More ANOVA designs"). pwrss, with
# rho.within = NA, takes the noncentrality as f^2 x n, which agrees only
# with two measurements; so f^2 is rescaled by error df / n before it is
# passed. The G*Power kind ('planned') is passed unchanged.
pwrss_mixed_eta <- function(pop, design, n) {
  if (!identical(pop$eta_source, "published")) return(pop$eta_squared)
  k <- design$levels[1]
  m <- design$levels[2]
  df_error <- (n - k) * if (identical(design$target, "between")) 1 else (m - 1)
  f2 <- pop$eta_squared / (1 - pop$eta_squared) * df_error / n
  f2 / (1 + f2)
}

# pwrss's alternative: its one-sided tests run in the direction of the
# specified effect (validate_spec() refuses a one-sided test pointing the
# other way for these templates).
pwrss_alternative <- function(spec) {
  if (identical(spec$target_test$alternative %||% "two_sided", "two_sided")) "two.sided" else "one.sided"
}

# pwrss's exact one-sided tests of one proportion and Fisher's test take
# the tail from the sign of the effect, so with no difference at all (the
# false-positive rate of a one-sided test) they pick a tail themselves: the
# upper tail for one proportion ("greater"), group 1's upper tail for
# Fisher's test ("less"). The two tails' rates differ for a discrete test
# (a null proportion other than 0.5, or unequal groups), so the other
# direction is run as its mirror image: the proportion of the other answer
# (1 - p against 1 - p0), or the two groups swapped. TRUE when that is needed.
pwrss_mirror_tie <- function(spec) {
  alternative <- spec$target_test$alternative %||% "two_sided"
  pop <- spec$population
  switch(
    pwrss_key(spec),
    one_proportion = identical(alternative, "less") && isTRUE(pop$p == pop$p0),
    two_proportions = identical(alternative, "greater") && isTRUE(pop$p1 == pop$p2),
    FALSE
  )
}

# Welch's t-test: the smallest standardised mean difference (in the
# spec's units, the root mean square of the two SDs when they differ) at
# which pwrss's power.t.welch() reaches the target power at n, with the
# spread ratio and allocation kept: its own power, searched over d (no new
# formula). The sign is the specified effect's (positive if none was
# given), or the one-sided test's direction.
welch_sensitivity <- function(spec, n, target) {
  alternative <- spec$target_test$alternative %||% "two_sided"
  negative <- identical(alternative, "less") ||
    (identical(alternative, "two_sided") && isTRUE(spec$population$d < 0))
  sign <- if (negative) -1 else 1
  at <- function(d) {
    s <- spec
    s$population$d <- sign * d
    pwrss_power(pwrss_inputs(s), n)
  }
  upper <- 10
  if (at(upper) < target) abort_run("No standardised mean difference below 10 reaches the target power at this n.")
  d <- stats::uniroot(function(x) at(x) - target, lower = 1e-6, upper = upper, tol = 1e-10)$root
  description <- if (unequal_welch(spec)) {
    "standardised mean difference (group 2 minus group 1, in the root mean square of the two SDs)"
  } else {
    "Cohen's d (group 2 minus group 1, in SDs)"
  }
  list(effect = sign * d, effect_name = "d", effect_description = description, power = at(d))
}

# Partial R-squared of the tested set: R-squared change over what the
# reduced model leaves unexplained, (R2_full - R2_reduced) / (1 - R2_reduced).
# pwrss's power.f.regression() turns its r.squared.change into Cohen's f^2
# as r / (1 - r), so passing the partial R-squared gives
# f^2 = (R2_full - R2_reduced) / (1 - R2_full), Cohen's (1988) f^2 for an
# R-squared increase. For R-squared against 0 it is R-squared itself.
partial_r_squared <- function(spec) {
  pop <- spec$population
  if (spec$template == "r2_zero") {
    return(pop$r2)
  }
  if (spec$template == "single_coefficient") {
    return(pop$partial_r2)
  }
  (pop$r2_full - pop$r2_reduced) / (1 - pop$r2_reduced)
}

# Translate a validated spec into pwrss's terms: the function and its
# arguments at total sample size n.
pwrss_inputs <- function(spec) {
  pop <- spec$population
  alpha <- spec$target_test$alpha
  alternative <- pwrss_alternative(spec)
  call <- switch(
    pwrss_key(spec),
    anova_eta_squared = if (isTRUE(eta_anova_design(spec)$mixed)) {
      design <- eta_anova_design(spec)
      # 'published': partial eta-squared as a repeated-measures ANOVA reports
      # it (SPSS, R, JASP), which already reflects the correlation between
      # measurements, so pwrss doesn't adjust it (rho.within = NA).
      # 'planned': G*Power's default, without the correlation, which pwrss
      # then takes from rho.within.
      rho <- if (identical(pop$eta_source, "published")) NA else pop$r
      list(
        fun = "power.f.mixed.anova",
        design = design,
        args = function(n) list(
          eta.squared = pwrss_mixed_eta(pop, design, n), factor.levels = design$levels, rho.within = rho, epsilon = 1,
          n.total = n, alpha = alpha, effect = design$target, ceil.n = FALSE, verbose = 0
        )
      )
    } else {
      design <- eta_anova_design(spec)
      list(
        fun = "power.f.ancova",
        design = design,
        args = function(n) c(
          list(eta.squared = pop$eta_squared, factor.levels = design$levels),
          if (!is.null(design$target)) list(target.effect = design$target),
          list(k.covariates = pop$covariates %||% 0, n.total = n, alpha = alpha, ceil.n = FALSE, verbose = 0)
        )
      )
    },
    one_proportion = {
      mirror <- pwrss_mirror_tie(spec)
      list(
        fun = "power.exact.oneprop",
        args = function(n) list(
          prob = if (mirror) 1 - pop$p else pop$p, null.prob = if (mirror) 1 - pop$p0 else pop$p0,
          n = n, alpha = alpha, alternative = alternative, verbose = 0
        )
      )
    },
    mcnemar = list(
      fun = "power.exact.mcnemar",
      # pwrss's prob10 is "success in case (or after) but failure in matched
      # control (or before)": yes in the second condition only.
      args = function(n) list(
        prob10 = pop$p_second_only, prob01 = pop$p_first_only, n.paired = n,
        alpha = alpha, alternative = alternative, method = "exact",
        ceil.n = FALSE, verbose = 0
      )
    ),
    independent_t = {
      ratio <- allocation_ratio(spec)
      list(
        fun = "power.t.welch",
        args = function(n) {
          n1 <- floor(n / (1 + ratio) + 0.5)
          n2 <- n - n1
          # pwrss uses n1/n2, SD1^2/SD2^2 and a weighted pooled-SD effect.
          list(
            d = welch_backend_d(spec, n1, n2), var.ratio = 1 / (pop$sd_ratio %||% 1)^2,
            n.ratio = n1 / n2, n2 = n2, alpha = alpha,
            alternative = alternative, claim.basis = "md.pval", verbose = 0
          )
        }
      )
    },
    two_proportions = {
      ratio <- allocation_ratio(spec)
      mirror <- pwrss_mirror_tie(spec)
      list(
        fun = "power.exact.fisher",
        args = function(n) {
          n1 <- floor(n / (1 + ratio) + 0.5)
          n2 <- n - n1
          if (mirror) {
            n2 <- n1
            n1 <- n - n2
          }
          # pwrss's n.ratio is n1 / n2.
          list(
            prob1 = pop$p1, prob2 = pop$p2, n.ratio = n1 / n2, n2 = n2,
            alpha = alpha, alternative = alternative, method = "exact",
            ceil.n = FALSE, verbose = 0
          )
        }
      )
    },
    two_correlations = {
      ratio <- allocation_ratio(spec)
      list(
        fun = "power.z.twocors",
        args = function(n) {
          n1 <- floor(n / (1 + ratio) + 0.5)
          n2 <- n - n1
          # pwrss's power.z.twocors() rounds n2 * n.ratio up even with
          # ceil.n = FALSE, and 27 / 21 * 21 is a hair above 27, so it
          # scored 28 + 21; a ratio a hair below n1 / n2 gives n1.
          list(
            rho1 = pop$r1, rho2 = pop$r2, n.ratio = (n1 - 1e-9) / n2, n2 = n2,
            alpha = alpha, alternative = alternative, ceil.n = FALSE, verbose = 0
          )
        }
      )
    },
    # pwrss numbers the variables 1 to 4. Overlapping: 1 = X (shared),
    # 2 = Y, 3 = Z, so rho12 and rho13 are compared. Non-overlapping:
    # 1 = X1, 2 = Y1, 3 = X2, 4 = Y2, so rho12 and rho34 are compared.
    # pooled = FALSE: the covariance of the two correlations under the null
    # uses the specified correlations, as G*Power does; pwrss's default
    # (TRUE) uses their average (Departure 12).
    overlapping_correlations = list(
      fun = "power.z.twocors.steiger",
      args = function(n) list(
        rho12 = pop$r_X_Y, rho13 = pop$r_X_Z, rho23 = pop$r_Y_Z,
        n = n, alpha = alpha, alternative = alternative,
        pooled = FALSE, common.index = TRUE, ceil.n = FALSE, verbose = 0
      )
    ),
    nonoverlapping_correlations = list(
      fun = "power.z.twocors.steiger",
      args = function(n) list(
        rho12 = pop$r_X1_Y1, rho34 = pop$r_X2_Y2, rho13 = pop$r_X1_X2,
        rho14 = pop$r_X1_Y2, rho23 = pop$r_Y1_X2, rho24 = pop$r_Y1_Y2,
        n = n, alpha = alpha, alternative = alternative,
        pooled = FALSE, common.index = FALSE, ceil.n = FALSE, verbose = 0
      )
    ),
    chi_square_gof = {
      # Cohen's w and its df from pwrss's own conversion; equal fixed
      # proportions unless given (probs.to.w()'s default).
      w <- gof_w(spec)
      list(
        fun = "power.chisq.gof",
        w = w,
        args = function(n) list(w = w$w, df = w$df, n = n, alpha = alpha, ceil.n = FALSE, verbose = 0)
      )
    },
    oneway_ancova = if (ancova_fixed(spec)) ancova_fixed_inputs(spec, alpha) else {
      k <- length(spec$variables$A$levels)
      list(
        fun = "power.f.ancova.shieh",
        args = function(n) list(
          mu.vector = as.numeric(unlist(pop$means)), sd.vector = rep(pop$sd, k),
          n.vector = rep(n / k, k), r.squared = pop$r2_covariates,
          k.covariates = pop$covariates, alpha = alpha, ceil.n = FALSE, verbose = 0
        )
      )
    },
    factorial_ancova = if (ancova_fixed(spec)) ancova_fixed_inputs(spec, alpha) else {
      k <- length(spec$variables$A$levels)
      m <- length(spec$variables$B$levels)
      contrasts <- ancova_effect_contrasts(k, m, spec$target_test$effect)
      list(
        fun = "power.f.ancova.shieh",
        contrasts = contrasts,
        args = function(n) list(
          mu.vector = as.numeric(unlist(pop$means)), sd.vector = rep(pop$sd, k * m),
          n.vector = rep(n / (k * m), k * m), factor.levels = c(k, m),
          r.squared = pop$r2_covariates, k.covariates = pop$covariates,
          contrast.matrix = contrasts, alpha = alpha, ceil.n = FALSE, verbose = 0
        )
      )
    },
    single_predictor = {
      distribution <- pwrss_predictor_distribution(spec)
      list(
        fun = "power.z.logistic",
        distribution = distribution,
        args = function(n) list(
          base.prob = pop$base_prob, odds.ratio = pop$odds_ratio, n = n,
          r.squared.predictor = pop$r2_other_predictors %||% 0,
          alpha = alpha, alternative = alternative, method = "demidenko(vc)",
          distribution = distribution, ceil.n = FALSE, verbose = 0
        )
      )
    },
    single_predictor_count = {
      distribution <- pwrss_predictor_distribution(spec)
      list(
        fun = "power.z.poisson",
        distribution = distribution,
        args = function(n) list(
          base.rate = pop$base_rate, rate.ratio = pop$rate_ratio, n = n,
          mean.exposure = pop$mean_exposure %||% 1,
          r.squared.predictor = pop$r2_other_predictors %||% 0,
          alpha = alpha, alternative = alternative, method = "demidenko(vc)",
          distribution = distribution, ceil.n = FALSE, verbose = 0
        )
      )
    },
    oneway_contrast = {
      # pwrss 1.3.3's power.t.contrasts() computes, with no covariates, the
      # noncentral t of psi / SE(psi) on n - k df, but calls power.t.test()
      # without its alpha (so always at 0.05) and two-sided only
      # (docs/upstream-questions.md). powerkit makes the same call to
      # pwrss's power.t.test() with the alpha and sidedness asked for: the
      # contrast psi = sum(w * mu), its standard error
      # SD * sqrt(sum(w^2 / n_i)), and df = n - k, as in pwrss's own code.
      k <- length(spec$variables$A$levels)
      weights <- as.numeric(unlist(spec$target_test$weights))
      means <- as.numeric(unlist(pop$means))
      psi <- sum(weights * means)
      list(
        fun = "power.t.test",
        weights = weights, means = means, psi = psi,
        args = function(n) list(
          ncp = psi / (pop$sd * sqrt(sum(weights^2 / rep(n / k, k)))), df = n - k,
          alpha = alpha, alternative = alternative, plot = FALSE, verbose = 0
        )
      )
    },
    interaction_r2_change = {
      # pwrss turns r.squared.change into f^2 = r / (1 - r); passing the
      # partial R-squared change, R2_change / (1 - R2_main), gives Cohen's
      # f^2 = R2_change / (1 - R2_full), as G*Power uses.
      partial <- pop$r2_change / (1 - (pop$r2_main %||% 0))
      list(
        fun = "power.f.regression",
        args = function(n) list(
          r.squared.change = partial, k.total = interaction_r2_predictors(spec), k.tested = 1,
          n = n, alpha = alpha, verbose = 0
        )
      )
    },
    r2_zero = ,
    r2_increase = ,
    single_coefficient = {
      k_total <- if (spec$template == "r2_zero") pop$predictors else pop$predictors_total
      k_tested <- switch(spec$template, r2_zero = pop$predictors, single_coefficient = 1, pop$predictors_tested)
      partial <- partial_r_squared(spec)
      call <- list(
        fun = "power.f.regression",
        args = function(n) list(
          r.squared.change = partial, k.total = k_total, k.tested = k_tested,
          n = n, alpha = alpha, verbose = 0
        )
      )
      # Measured predictors (the default, Departure 39): the fixed-predictor
      # power averaged over the predictors (regression-measured.R).
      if (regression_measured(spec)) {
        f2 <- partial / (1 - partial)
        call$measured <- function(n) regression_measured_power(f2, n, k_total, k_tested, alpha)
        call$measured_details <- function(n) regression_measured_details(f2, n, k_total, k_tested, alpha)
        call$description <- regression_measured_description()
      }
      call
    }
  )
  call$description <- call$description %||% sprintf("pwrss::%s", call$fun)
  call
}

# The predictor's distribution for pwrss's logistic and Poisson regression:
# a standardised score (normal, mean 0, SD 1), so the odds or rate ratio is
# per SD and the base probability or rate is at X's mean; or a yes/no group
# (Bernoulli, with the proportion in X's second level).
pwrss_predictor_distribution <- function(spec) {
  if (identical(spec$variables$X$type, "binary")) {
    list(dist = "bernoulli", prob = spec$population$x_prob %||% 0.5)
  } else {
    list(dist = "normal", mean = 0, sd = 1)
  }
}

# Cohen's w for a goodness-of-fit spec, by pwrss::probs.to.w().
gof_w <- function(spec) {
  pop <- spec$population
  # Cohen's w given directly (as G*Power takes it), with its df.
  if (chisq_by_w(spec)) return(list(w = pop$w, df = chisq_df(spec)))
  # The spec's check accepts proportions that sum to 1 within rounding
  # (1/3 each, written to 15 digits); probs.to.w() demands an exact sum,
  # so they are rescaled to sum to 1 first.
  exact <- function(p) {
    p <- as.numeric(unlist(p))
    p / sum(p)
  }
  args <- list(prob.matrix = exact(pop$probabilities), verbose = 0)
  if (!is.null(pop$null_probabilities)) args$null.prob.matrix <- exact(pop$null_probabilities)
  call_backend("pwrss", quietly(do.call(pwrss::probs.to.w, args)))
}

pwrss_power <- function(inputs, n) {
  if (!is.null(inputs$measured)) return(inputs$measured(n))
  fun <- getExportedValue("pwrss", inputs$fun)
  call_backend("pwrss", quietly(do.call(fun, inputs$args(n))))$power
}

# Check run: no simulated data, so the check confirms pwrss receives the
# values the spec gives (and, for R-squared, that the f^2 it will use is
# Cohen's f^2 for the specified R-squared values).
pwrss_check_run <- function(spec, inputs) {
  args <- inputs$args(1000)
  pop <- spec$population
  row <- function(parameter, specified, passed) {
    data.frame(
      parameter = parameter, specified = specified, recovered = passed,
      ok = isTRUE(all.equal(specified, passed))
    )
  }
  switch(
    pwrss_key(spec),
    anova_eta_squared = {
      # pwrss's own result: the df of the effect it tested, and Cohen's f^2
      # recovered from its noncentrality (lambda = f^2 * N, as in G*Power).
      out <- pwrss_output(inputs$fun, args)
      if (isTRUE(eta_anova_design(spec)$mixed)) {
        rbind(
          row(if (identical(pop$eta_source, "published")) {
                "partial eta-squared passed to pwrss, rescaled so its noncentrality is f^2 x error df (eta.squared)"
              } else "partial eta-squared passed to pwrss (eta.squared)",
              pwrss_mixed_eta(pop, eta_anova_design(spec), args$n.total), args$eta.squared),
          row("numerator df of the effect pwrss tested (df1)", eta_anova_design(spec)$df, out$df1),
          if (identical(pop$eta_source, "published")) {
            row("noncentrality: Cohen's f^2 from the eta-squared entered x pwrss's error df",
                pop$eta_squared / (1 - pop$eta_squared) * out$df2, out$ncp)
          },
          row("correlation between measurements passed to pwrss (rho.within; NA = already in the eta-squared)",
              if (identical(pop$eta_source, "published")) NA_real_ else pop$r, as.numeric(args$rho.within))
        )
      } else {
        rbind(
          row("partial eta-squared passed to pwrss (eta.squared)", pop$eta_squared, args$eta.squared),
          row("numerator df of the effect pwrss tested (df1)", eta_anova_design(spec)$df, out$df1),
          row("Cohen's f^2 = eta^2 / (1 - eta^2), from pwrss's noncentrality / N",
              pop$eta_squared / (1 - pop$eta_squared), out$ncp / args$n.total),
          # Error df as in G*Power: N minus the cells minus the covariates.
          row("error df: N minus the groups minus the covariates (df2)",
              args$n.total - prod(eta_anova_design(spec)$levels) - (pop$covariates %||% 0), out$df2)
        )
      }
    },
    one_proportion = if (pwrss_mirror_tie(spec)) {
      # The lower tail, run as the other answer's upper tail.
      rbind(
        row("1 - p passed to pwrss (prob)", 1 - pop$p, args$prob),
        row("1 - p0 passed to pwrss (null.prob)", 1 - pop$p0, args$null.prob)
      )
    } else {
      rbind(
        row("p passed to pwrss (prob)", pop$p, args$prob),
        row("p0 passed to pwrss (null.prob)", pop$p0, args$null.prob)
      )
    },
    mcnemar = rbind(
      row("yes in the second condition only, passed to pwrss (prob10)", pop$p_second_only, args$prob10),
      row("yes in the first condition only, passed to pwrss (prob01)", pop$p_first_only, args$prob01)
    ),
    independent_t = {
      sds <- welch_population_sds(spec)
      n1 <- args$n.ratio * args$n2
      pooled <- sqrt(((n1 - 1) * sds[1]^2 + (args$n2 - 1) * sds[2]^2) / (n1 + args$n2 - 2))
      rbind(row("mean difference in RMS-SD units", pop$d, args$d * pooled),
        row("SD1 squared / SD2 squared", 1 / (pop$sd_ratio %||% 1)^2, args$var.ratio))
    },
    two_proportions = rbind(
      row("p1 passed to pwrss (prob1)", pop$p1, args$prob1),
      row("p2 passed to pwrss (prob2)", pop$p2, args$prob2)
    ),
    two_correlations = rbind(
      row("r1 passed to pwrss (rho1)", pop$r1, args$rho1),
      row("r2 passed to pwrss (rho2)", pop$r2, args$rho2)
    ),
    overlapping_correlations = rbind(
      row("r_X_Y passed to pwrss (rho12)", pop$r_X_Y, args$rho12),
      row("r_X_Z passed to pwrss (rho13)", pop$r_X_Z, args$rho13),
      row("r_Y_Z passed to pwrss (rho23)", pop$r_Y_Z, args$rho23)
    ),
    nonoverlapping_correlations = rbind(
      row("r_X1_Y1 passed to pwrss (rho12)", pop$r_X1_Y1, args$rho12),
      row("r_X2_Y2 passed to pwrss (rho34)", pop$r_X2_Y2, args$rho34),
      row("r_X1_X2 passed to pwrss (rho13)", pop$r_X1_X2, args$rho13),
      row("r_X1_Y2 passed to pwrss (rho14)", pop$r_X1_Y2, args$rho14),
      row("r_Y1_X2 passed to pwrss (rho23)", pop$r_Y1_X2, args$rho23),
      row("r_Y1_Y2 passed to pwrss (rho24)", pop$r_Y1_Y2, args$rho24)
    ),
    chi_square_gof = if (chisq_by_w(spec)) {
      rbind(
        row("Cohen's w passed to pwrss (w)", pop$w, args$w),
        row("degrees of freedom (categories - 1)", length(spec$variables$Y$levels) - 1, args$df)
      )
    } else {
      p <- as.numeric(unlist(pop$probabilities))
      p0 <- as.numeric(unlist(pop$null_probabilities %||% rep(1 / length(p), length(p))))
      rbind(
        row("fixed proportions pwrss used (null.prob.matrix)", p0, as.numeric(inputs$w$null.prob.matrix)),
        row("degrees of freedom (categories - 1)", length(p) - 1, args$df)
      )
    },
    oneway_ancova = if (ancova_fixed(spec)) ancova_fixed_rows(spec, inputs, args, row) else rbind(
      row("adjusted means passed to pwrss (mu.vector)", as.numeric(unlist(pop$means)), args$mu.vector),
      row("covariates' R-squared passed to pwrss (r.squared)", pop$r2_covariates, args$r.squared)
    ),
    factorial_ancova = if (ancova_fixed(spec)) ancova_fixed_rows(spec, inputs, args, row) else {
      k <- length(spec$variables$A$levels)
      m <- length(spec$variables$B$levels)
      rbind(
        row("adjusted cell means passed to pwrss (mu.vector, A1:B1, A1:B2, ...)", as.numeric(unlist(pop$means)), args$mu.vector),
        row("covariates' R-squared passed to pwrss (r.squared)", pop$r2_covariates, args$r.squared),
        row("numerator df of the effect tested (contrast rows)",
            switch(spec$target_test$effect, main_effect_A = k - 1, main_effect_B = m - 1, interaction = (k - 1) * (m - 1)),
            nrow(args$contrast.matrix))
      )
    },
    single_predictor = rbind(
      row("odds ratio passed to pwrss (odds.ratio)", pop$odds_ratio, args$odds.ratio),
      row("base probability passed to pwrss (base.prob)", pop$base_prob, args$base.prob),
      row("R-squared of X on the other predictors (r.squared.predictor)", pop$r2_other_predictors %||% 0, args$r.squared.predictor),
      if (identical(args$distribution$dist, "bernoulli")) {
        row("proportion in X's second level (distribution prob)", pop$x_prob %||% 0.5, args$distribution$prob)
      } else {
        row("X standardised: mean and SD passed to pwrss", c(0, 1), c(args$distribution$mean, args$distribution$sd))
      }
    ),
    single_predictor_count = rbind(
      row("rate ratio passed to pwrss (rate.ratio)", pop$rate_ratio, args$rate.ratio),
      row("base rate passed to pwrss (base.rate)", pop$base_rate, args$base.rate),
      row("mean exposure passed to pwrss (mean.exposure)", pop$mean_exposure %||% 1, args$mean.exposure),
      row("R-squared of X on the other predictors (r.squared.predictor)", pop$r2_other_predictors %||% 0, args$r.squared.predictor),
      if (identical(args$distribution$dist, "bernoulli")) {
        row("proportion in X's second level (distribution prob)", pop$x_prob %||% 0.5, args$distribution$prob)
      } else {
        row("X standardised: mean and SD passed to pwrss", c(0, 1), c(args$distribution$mean, args$distribution$sd))
      }
    ),
    oneway_contrast = {
      k <- length(inputs$weights)
      rbind(
        row("value of the contrast, sum of weight x mean", sum(as.numeric(unlist(spec$target_test$weights)) * as.numeric(unlist(pop$means))), inputs$psi),
        row("noncentrality passed to pwrss at 1,000 people: contrast / (SD x sqrt(sum(weight^2 / group size)))",
            inputs$psi / (pop$sd * sqrt(sum(inputs$weights^2) / (1000 / k))), args$ncp),
        row("degrees of freedom passed to pwrss at 1,000 people (n - groups)", 1000 - k, args$df),
        row("alpha passed to pwrss", spec$target_test$alpha, args$alpha)
      )
    },
    interaction_r2_change = {
      r <- args$r.squared.change
      r2_main <- pop$r2_main %||% 0
      rbind(
        row("Cohen's f^2 pwrss will use, R2_change / (1 - R2_full)", pop$r2_change / (1 - r2_main - pop$r2_change), r / (1 - r)),
        row(if (identical(spec$template, "three_way")) "predictors in the model (X, W, Z, XW, XZ, WZ, XWZ) and tested (XWZ)" else
          "predictors in the model (X, W, XW) and tested (XW)", c(interaction_r2_predictors(spec), 1), c(args$k.total, args$k.tested))
      )
    },
    r2_zero = ,
    r2_increase = ,
    single_coefficient = {
      r <- args$r.squared.change
      expected_f2 <- if (spec$template == "r2_zero") {
        pop$r2 / (1 - pop$r2)
      } else if (spec$template == "single_coefficient") {
        pop$partial_r2 / (1 - pop$partial_r2)
      } else {
        (pop$r2_full - pop$r2_reduced) / (1 - pop$r2_full)
      }
      if (regression_measured(spec)) {
        k_total <- args$k.total
        k_tested <- args$k.tested
        rbind(
          row("Cohen's f^2 the formula uses (partial R-squared / (1 - partial R-squared))", expected_f2, r / (1 - r)),
          row("predictors in the model and tested", c(
            if (spec$template == "r2_zero") pop$predictors else pop$predictors_total,
            switch(spec$template, r2_zero = pop$predictors, single_coefficient = 1, pop$predictors_tested)
          ), c(k_total, k_tested)),
          row("with no effect the formula gives alpha (at 1,000 people)", spec$target_test$alpha,
              regression_measured_power(0, 1000, k_total, k_tested, spec$target_test$alpha))
        )
      } else {
        row("Cohen's f^2 pwrss will use (r.squared.change / (1 - r.squared.change))", expected_f2, r / (1 - r))
      }
    }
  )
}

# An ANCOVA whose covariates are fixed by the design rather than measured
# on each person (target_test > covariate_model "fixed", 17 November 2026).
# Shieh's (2020) method, the default, allows for a measured covariate
# varying from sample to sample; with fixed covariates the F test's
# noncentrality is N gamma^2, as G*Power takes it, where gamma^2 is the
# standardised effect of Shieh's equations: (C mu)' (C Q C')^-1 (C mu) /
# sigma_e^2, with C the effect's rows of pwrss's own contrast matrix, Q =
# diag(N / n_i) (the number of cells, for equal groups) and sigma_e^2 =
# SD^2 (1 - R-squared), the error variance after adjusting
# (Shieh2020_ancova; pwrss's power.f.ancova.shieh() computes the same
# gamma^2 internally, unexported). The power is then pwrss's
# power.f.ancova() from the partial eta-squared gamma^2 / (1 + gamma^2),
# the route an effect given as partial eta-squared already takes, with
# error df N minus the cells minus the covariates. For one factor this is
# pwrss's power.f.ancova.keppel(), which the tests check.
ancova_fixed <- function(spec) {
  identical(spec$target_test$covariate_model, "fixed") &&
    spec$template %in% c("oneway_ancova", "factorial_ancova") &&
    !identical(spec$population$metric, "eta_squared")
}

ancova_fixed_contrasts <- function(spec) {
  k <- length(spec$variables$A$levels)
  if (identical(spec$template, "oneway_ancova")) {
    return(call_backend("pwrss", quietly(pwrss::factorial.contrasts(
      factor.levels = k, intercept = FALSE, verbose = 0
    )))$contrast.matrix)
  }
  ancova_effect_contrasts(k, length(spec$variables$B$levels), spec$target_test$effect)
}

ancova_fixed_gamma2 <- function(spec) {
  pop <- spec$population
  mu <- matrix(as.numeric(unlist(pop$means)), ncol = 1)
  contrasts <- ancova_fixed_contrasts(spec)
  q <- diag(length(mu), length(mu))
  difference <- contrasts %*% mu
  as.numeric(t(difference) %*% solve(contrasts %*% q %*% t(contrasts)) %*% difference) /
    (pop$sd^2 * (1 - pop$r2_covariates))
}

ancova_fixed_inputs <- function(spec, alpha) {
  design <- eta_anova_design(spec)
  gamma2 <- ancova_fixed_gamma2(spec)
  list(
    fun = "power.f.ancova",
    design = design,
    gamma2 = gamma2,
    args = function(n) c(
      list(eta.squared = gamma2 / (1 + gamma2), factor.levels = design$levels),
      if (!is.null(design$target)) list(target.effect = design$target),
      list(k.covariates = spec$population$covariates, n.total = n, alpha = alpha, ceil.n = FALSE, verbose = 0)
    )
  )
}

ancova_fixed_rows <- function(spec, inputs, args, row) {
  out <- pwrss_output(inputs$fun, args)
  rbind(
    row("partial eta-squared passed to pwrss, from the adjusted means, SD and R-squared (eta.squared)",
        inputs$gamma2 / (1 + inputs$gamma2), args$eta.squared),
    row("numerator df of the effect pwrss tested (df1)", inputs$design$df, out$df1),
    row("error df: N minus the cells minus the covariates (df2)",
        args$n.total - prod(inputs$design$levels) - spec$population$covariates, out$df2),
    row("noncentrality: N x the standardised effect gamma^2 (fixed covariates)", args$n.total * inputs$gamma2, out$ncp)
  )
}

# The rows of pwrss's own contrast matrix for a k x m design (deviation
# coding, pwrss::factorial.contrasts()) that test one effect: rows named
# A1, A2, ... for A's main effect, B1, ... for B's, and A1:B1, ... for the
# interaction. pwrss's power.f.ancova.shieh() tests only the interaction
# when given factor.levels and no contrast matrix.
ancova_effect_contrasts <- function(k, m, effect) {
  full <- call_backend("pwrss", quietly(pwrss::factorial.contrasts(
    factor.levels = c(k, m), intercept = FALSE, verbose = 0
  )))$contrast.matrix
  pattern <- switch(effect, main_effect_A = "^A[0-9]+$", main_effect_B = "^B[0-9]+$", interaction = ":")
  full[grepl(pattern, rownames(full)), , drop = FALSE]
}
