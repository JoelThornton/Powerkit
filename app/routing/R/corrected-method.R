# A stepwise correction's own sample size, on a card's result (2 December
# 2026). The card plans each test of a corrected group at the strictest
# level the correction gives one test (alpha / k), which is exact for
# Bonferroni's method and a lower bound for Holm's, Hochberg's and the
# false discovery rate. For several outcomes of one randomised comparison
# the engine's corrected_power() simulates the tests together with PUMP
# and applies the method itself; this offers it under the result, with
# the two extra things it needs: how many of the tests have a real effect,
# and how strongly the outcomes are correlated.

corrected_method_stepwise <- c("holm", "hochberg", "fdr")
corrected_method_titles <- c(holm = "Holm's method: its own sample size", hochberg = "Hochberg's method: its own sample size",
  fdr = "The false discovery rate: its own sample size")

# The correlations tried when the researcher isn't sure.
corrected_method_unsure <- c(0, 0.3, 0.6)

corrected_method_offered <- function(spec, values) {
  if (is.null(spec) || is.null(values)) return(FALSE)
  if (!isTRUE(values$claim %in% c("related", "any")) || !isTRUE(values$claim_method %in% corrected_method_stepwise)) return(FALSE)
  k <- claim_tests(values)
  if (is.na(k) || k < 2 || k > 50) return(FALSE)
  if (!isTRUE(spec$goal$type %in% c("power", "sample_size"))) return(FALSE)
  if (!isTRUE(spec$template %in% c("independent_t", "cluster_randomised", "multisite"))) return(FALSE)
  if (identical(spec$template, "independent_t") && !isTRUE((spec$target_test$method %||% "student_t") %in% c("student_t", "welch_t"))) return(FALSE)
  !(identical(spec$template, "cluster_randomised") && !is.null(spec$population$baseline_r2_within)) &&
    !((spec$population$cluster_size_sd %||% 0) > 0)
}

corrected_method_ui <- function(spec, values) {
  if (!corrected_method_offered(spec, values)) return(NULL)
  k <- claim_tests(values)
  name <- claim_method_name(values$claim_method)
  div(class = "result-corrected-method",
    h4(class = "h6", corrected_method_titles[[values$claim_method]]),
    p(class = "small", sprintf("When several of your %s tests have real effects, your method can need fewer people than the safe number above.", whole(k)),
      explanation_ui("cm_explain", "Why", p(class = "small", sprintf(
        "The number above plans this test at Bonferroni's level, so it holds whatever the other tests show. %s tests every p-value after the smallest at a less strict level, so how many people it needs depends on how many of the tests have real effects and how closely they are related. Powerkit simulates the %s tests together with PUMP to find it.",
        sub("^t", "T", name), whole(k))))),
    numericInput("cm_real", sprintf("How many of the %s tests do you expect to have a real effect this size?", whole(k)),
      value = NA, min = 1, max = k, step = 1),
    selectInput("cm_rho", "How strongly are the outcomes correlated?",
      choices = c(`Not sure (try 0, 0.3 and 0.6, and plan for the least favourable)` = "unsure",
        `Hardly at all (0)` = "0", `Moderately (0.3)` = "0.3", `Strongly (0.6)` = "0.6"),
      selected = "unsure"),
    actionButton("cm_calculate", sprintf("Calculate with %s", sub("^t", "T", name)), class = "btn btn-outline-primary"),
    uiOutput("cm_result"))
}

# The card's spec as corrected_power() takes it: the significance level
# for the whole group (the level entered, before correction).
corrected_method_spec <- function(spec, values) {
  k <- claim_tests(values)
  alpha <- parse_number(values$alpha)
  if (length(alpha) != 1 || is.na(alpha)) alpha <- signif(spec$target_test$alpha * k, 6)
  spec$target_test$alpha <- alpha
  spec
}

# The inputs from the screen, or a plain problem.
corrected_method_inputs <- function(values, real, rho) {
  k <- claim_tests(values)
  real <- suppressWarnings(as.numeric(real))
  if (length(real) != 1 || is.na(real) || real < 1 || real > k || abs(real - round(real)) > 1e-8) {
    return(sprintf("Enter how many of the %s tests you expect to have a real effect: a whole number from 1 to %s.", whole(k), whole(k)))
  }
  rhos <- if (identical(rho, "unsure")) corrected_method_unsure else suppressWarnings(as.numeric(rho))
  if (!length(rhos) || anyNA(rhos)) return("Choose how strongly the outcomes are correlated.")
  list(tests = k, real = round(real), rhos = rhos, unsure = identical(rho, "unsure"))
}

# Runs corrected_power() at each correlation and keeps the least favourable
# (the largest sample size, or the lowest power), with the range.
corrected_method_run <- function(fn, spec, values, inputs) {
  runs <- lapply(inputs$rhos, function(rho) fn(corrected_method_spec(spec, values), tests = inputs$tests, real = inputs$real,
    rho = rho, method = values$claim_method, claim = values$claim))
  by_n <- identical(spec$goal$type, "sample_size")
  key <- vapply(runs, function(r) if (by_n) r$corrected$n else -r$corrected$power, numeric(1))
  worst <- runs[[which.max(key)]]
  c(worst, list(runs = runs, unsure = inputs$unsure))
}

corrected_method_sentences <- function(out, values) {
  name <- sub("^t", "T", claim_method_name(values$claim_method))
  what <- if (identical(out$claim, "any")) "the chance that at least one test is significant" else "each test with a real effect"
  real <- if (out$real == out$tests) sprintf("all %s tests have", whole(out$tests)) else sprintf("%s of the %s tests have", whole(out$real), whole(out$tests))
  rho <- if (isTRUE(out$unsure)) sprintf("the outcomes are correlated %s (the least favourable of 0, 0.3 and 0.6)", format(out$rho)) else sprintf("the outcomes are correlated %s", format(out$rho))
  by_n <- identical(out$goal$type, "sample_size")
  range <- if (isTRUE(out$unsure) && length(out$runs) > 1) {
    values_found <- vapply(out$runs, function(r) if (by_n) r$corrected$n else r$corrected$power, numeric(1))
    if (by_n) sprintf(" Across those correlations it needs %s to %s people.", whole(min(values_found)), whole(max(values_found)))
    else sprintf(" Across those correlations the power is %s to %s.", percent(min(values_found)), percent(max(values_found)))
  } else ""
  headline <- if (by_n) {
    sprintf("With %s, if %s a real effect of this size and %s, about %s people give %s %s power. Bonferroni's method needs %s in the same simulation.",
      name, real, rho, whole(out$corrected$n), what, percent(out$goal$power), whole(out$bonferroni$n))
  } else {
    sprintf("With %s, if %s a real effect of this size and %s, %s people give %s %s power. Under Bonferroni's method it is %s in the same simulation.",
      name, real, rho, whole(out$goal$n), what, percent(out$corrected$power), percent(out$bonferroni$power))
  }
  bound <- if (isTRUE(out$lower_bound)) " PUMP has no Hochberg procedure, so this is Holm's, which Hochberg's method always matches or beats (Hochberg, 1988): Hochberg's own number is at most this." else ""
  fewer <- if (out$real == 1) " With only one real effect, a stepwise method gains nothing over Bonferroni's." else ""
  detail <- sprintf(paste0(
    "Simulated by PUMP %s (Hunter, Miratrix and Porter, 2024; design %s, %s simulated test statistics, seed %s), which applies %s to the %s tests' correlated statistics. ",
    "This depends on how many effects are real and how they are correlated, so the safe number above stays the card's result; if you plan with this one, say so in your write-up.%s%s%s"),
    out$provenance$packages$PUMP, out$design, format(out$provenance$tnum, big.mark = ","), out$provenance$seed,
    name, whole(out$tests), range, bound, fewer)
  c(headline = headline, detail = detail, writeup = corrected_method_writeup(out, values))
}

# A sentence for the write-up, for a researcher who plans with the
# method's own number.
corrected_method_writeup <- function(out, values) {
  name <- claim_method_name(values$claim_method)
  by_n <- identical(out$goal$type, "sample_size")
  sprintf(paste0(
    "We will correct the %s tests with %s (familywise significance level %s). Simulating the %s tests together with PUMP (Hunter, Miratrix and Porter, 2024), ",
    "assuming %s of them have a real effect of the size above and their outcomes correlate %s, %s people give %s %s power (Bonferroni's method: %s)."),
    whole(out$tests), name, format(out$alpha), whole(out$tests), whole(out$real), format(out$rho),
    whole(if (by_n) out$corrected$n else out$goal$n),
    if (identical(out$claim, "any")) "the chance that at least one test is significant" else "each test with a real effect",
    percent(if (by_n) out$goal$power else out$corrected$power),
    if (by_n) sprintf("%s people", whole(out$bonferroni$n)) else sprintf("%s power", percent(out$bonferroni$power)))
}
