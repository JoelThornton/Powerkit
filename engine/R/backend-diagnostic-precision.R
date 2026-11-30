# Precision planning for a screening or diagnostic measure (design
# "precision", templates "sensitivity_specificity" and "auc"; 29 November
# 2026): the confidence intervals for its sensitivity and specificity at a
# cut-off, or for the area under its ROC curve.
#
# Sensitivity is a proportion among the people who have the condition, and
# specificity one among those who don't, so each interval depends on the
# number in its own group. presize's prec_sens() and prec_spec() find that
# number with prec_prop() and divide it by the prevalence (or by one minus
# it) for the number to recruit, as Machin et al. (2009, Equation 13.16) do
# for their tests of sensitivity. The prevalence is asked for, never
# assumed.
#
# The number recruited gives the expected numbers with and without the
# condition; the number who turn out to have it varies from study to study
# (binomially). The result says how likely the study is to end up with
# fewer than the interval needs, from stats::pbinom(), so a researcher who
# needs the width for certain can recruit more.
#
# The area under the ROC curve (AUC), two methods, both chosen by the
# maintainer (29 November 2026):
#   hanley_mcneil  presize's prec_auc(): the standard error of Hanley and
#                  McNeil (1982), with a normal interval. The default.
#   obuchowski     the binormal standard error of Obuchowski and McClish
#                  (1997), with the two groups' scores normal and of equal
#                  SD, as Machin, Campbell, Tan and Tan (2009, Section 13.4,
#                  Equations 13.19 and 13.20) give it. No package exports
#                  it (pROC computes the same variance internally, for its
#                  power.roc.test(), and the tests check against that), so
#                  it is written here from the book, as CLAUDE.md allows for
#                  a published closed form.
# For a given AUC the two differ: the book's Example 13.5 needs 410 people
# by Obuchowski's method (the book's own software, SSS, gives 410) and 352
# by Hanley and McNeil's (conventions.md, Known difference 20). A
# simulation of normal scores (the validation file) finds both standard
# errors somewhat larger than the true spread of the AUC, Hanley and
# McNeil's less so.

# Sensitivity and specificity -------------------------------------------------

# One row per interval planned or reported: the value, the share of people
# in its group, the number in that group needed for the width (for a width
# goal), and the total that gives it.
diagnostic_parts <- function(spec) {
  pop <- spec$population
  goal <- spec$goal
  level <- precision_conf_level(spec)
  method <- precision_presize_method(spec)
  parts <- data.frame(
    part = c("sensitivity", "specificity"),
    value = c(pop$sensitivity, pop$specificity),
    share = c(pop$prevalence, 1 - pop$prevalence),
    stringsAsFactors = FALSE
  )
  parts$group_needed <- NA_integer_
  parts$n_needed <- NA_integer_
  if (!is.null(goal$width)) {
    for (i in seq_len(nrow(parts))) {
      found <- diagnostic_presize(parts$part[i], parts$value[i], level, method, conf.width = goal$width)
      group <- as.integer(ceiling(found$n - 1e-9))
      if (identical(method, "wald")) group <- max(group, as.integer(ceiling(5 / min(parts$value[i], 1 - parts$value[i]) - 1e-9)))
      if (identical(method, "exact")) group <- precision_exact_prop_n(parts$value[i], level, goal$width, group)
      parts$group_needed[i] <- group
      parts$n_needed[i] <- as.integer(ceiling(group / parts$share[i] - 1e-9))
    }
  }
  parts
}

# presize's call for one of the two intervals, given the number in its
# group (n) or the width wanted (conf.width).
diagnostic_presize <- function(part, value, level, method, n = NULL, conf.width = NULL) {
  call_backend("presize", quietly(if (identical(part, "sensitivity")) {
    presize::prec_sens(sens = value, n = n, conf.width = conf.width, conf.level = level, method = method)
  } else {
    presize::prec_spec(spec = value, n = n, conf.width = conf.width, conf.level = level, method = method)
  }))
}

diagnostic_calculate <- function(spec, level, goal) {
  parts <- diagnostic_parts(spec)
  estimate <- diagnostic_estimate(spec)
  planned <- if (identical(estimate, "both")) parts$part else estimate
  n <- if (!is.null(goal$width)) max(parts$n_needed[parts$part %in% planned]) else as.integer(goal$n)
  method <- precision_presize_method(spec)
  # Each interval at the total n: its group is the expected number in it,
  # rounded up, as presize's prec_sens(ntot, prev) rounds it.
  parts$group <- as.integer(ceiling(n * parts$share - 1e-9))
  parts$planned <- parts$part %in% planned
  parts$lower <- NA_real_
  parts$upper <- NA_real_
  parts$width <- NA_real_
  for (i in seq_len(nrow(parts))) {
    at <- diagnostic_presize(parts$part[i], parts$value[i], level, method, n = parts$group[i])
    if (identical(method, "exact")) at <- utils::modifyList(at, precision_exact_prop(parts$value[i], parts$group[i], level))
    parts$lower[i] <- at$lwr
    parts$upper[i] <- at$upr
    parts$width[i] <- at$conf.width
  }
  # The chance that fewer people than the interval needs turn out to be in
  # its group, when n are recruited (the number with the condition is
  # binomial): for a width goal only.
  parts$chance_short <- if (!is.null(goal$width)) {
    ifelse(is.na(parts$group_needed), NA_real_, stats::pbinom(parts$group_needed - 1L, n, parts$share))
  } else {
    NA_real_
  }
  binding <- diagnostic_binding(spec)
  row <- parts[parts$part == binding, ]
  list(
    n = n, lower = row$lower, upper = row$upper, width = row$width, parts = parts,
    function_used = if (identical(binding, "specificity")) "presize::prec_spec" else "presize::prec_sens",
    package = "presize"
  )
}

# The area under the ROC curve -----------------------------------------------

# The binormal model's separation, a = (mean with the condition minus mean
# without) / their common SD: from the AUC, AUC = pnorm(a / sqrt(2)); from a
# sensitivity and specificity at one cut-off, a = qnorm(Se) + qnorm(Sp)
# (Machin et al., 2009, Section 13.4: A = z(1 - FPR) - z(1 - TPR)).
auc_binormal_a <- function(auc) sqrt(2) * stats::qnorm(auc)

# The expected AUC: as entered, or from a sensitivity and specificity at a
# cut-off under the binormal model with equal SDs.
auc_value <- function(spec) {
  pop <- spec$population
  if (!is.null(pop$auc)) return(pop$auc)
  if (!is.null(pop$sensitivity) && !is.null(pop$specificity)) {
    return(stats::pnorm((stats::qnorm(pop$sensitivity) + stats::qnorm(pop$specificity)) / sqrt(2)))
  }
  NULL
}

# Obuchowski and McClish's (1997) binormal standard deviation of the AUC per
# person with the condition (Machin et al., 2009, Equation 13.20), with
# R people without the condition for each with it.
auc_obuchowski_sd <- function(auc, prevalence) {
  a <- auc_binormal_a(auc)
  r <- (1 - prevalence) / prevalence
  exp(-a^2 / 4) / (2 * sqrt(pi)) * sqrt(1 + 1 / r + 5 * a^2 / 8 + a^2 / (8 * r))
}

# The interval at a total of n: list(lower, upper, width).
auc_interval <- function(spec, n, level) {
  auc <- auc_value(spec)
  prev <- spec$population$prevalence
  if (identical(spec$target_test$method, "obuchowski")) {
    se <- auc_obuchowski_sd(auc, prev) / sqrt(n * prev)
    z <- stats::qnorm(1 - (1 - level) / 2)
    return(list(lower = auc - z * se, upper = auc + z * se, width = 2 * z * se))
  }
  at <- call_backend("presize", quietly(presize::prec_auc(auc = auc, prev = prev, n = n, conf.level = level)))
  list(lower = at$lwr, upper = at$upr, width = at$conf.width)
}

auc_calculate <- function(spec, level, goal) {
  obuchowski <- identical(spec$target_test$method, "obuchowski")
  if (!is.null(goal$width)) {
    auc <- auc_value(spec)
    prev <- spec$population$prevalence
    start <- if (obuchowski) {
      # Machin et al. (2009), Equation 13.19: m = 4 sigma^2 z^2 / width^2
      # with the condition, so n = m / prevalence in all.
      z <- stats::qnorm(1 - (1 - level) / 2)
      4 * auc_obuchowski_sd(auc, prev)^2 * z^2 / goal$width^2 / prev
    } else {
      call_backend("presize", quietly(presize::prec_auc(auc = auc, prev = prev, conf.width = goal$width, conf.level = level)))$n
    }
    # The smallest whole n whose interval is no wider than wanted (presize's
    # optimize() can stop a little either side of it).
    fits <- function(n) auc_interval(spec, n, level)$width <= goal$width + 1e-12
    n <- max(as.integer(ceiling(start - 1e-9)), 4L)
    while (!fits(n)) n <- n + 1L
    while (n > 4L && fits(n - 1L)) n <- n - 1L
  } else {
    n <- as.integer(goal$n)
  }
  c(list(n = n), auc_interval(spec, n, level), list(
    # The formula is written in powerkit with base R's normal quantiles.
    function_used = if (obuchowski) "auc_obuchowski_sd (Obuchowski & McClish, 1997; Machin et al., 2009, Eq. 13.19-13.20)" else "presize::prec_auc",
    package = if (obuchowski) "stats" else "presize"
  ))
}

# The R scripts (export_script()) -------------------------------------------

# presize's prec_sens() and prec_spec() for the number in each group, the
# total from the prevalence, and each interval at that total.
diagnostic_script <- function(spec, result) {
  pr <- result$precision
  pop <- spec$population
  goal <- spec$goal
  method <- precision_presize_method(spec)
  estimate <- diagnostic_estimate(spec)
  exact <- identical(method, "exact")
  wald <- identical(method, "wald")
  group_lines <- function(part, value_name, fun, arg) {
    c(
      sprintf("%s_group <- ceiling(%s(%s = %s, conf.width = width, conf.level = conf_level, method = method)$n - 1e-9)",
        part, fun, arg, value_name),
      if (wald) sprintf("%s_group <- max(%s_group, ceiling(5 / min(%s, 1 - %s) - 1e-9)) # the Wald interval needs 5 expected in each outcome",
        part, part, value_name, value_name),
      if (exact) c(sprintf("while (diff(cp(%s, %s_group)) > width + 1e-12) %s_group <- %s_group + 1", value_name, part, part, part),
        sprintf("while (%s_group > 1 && diff(cp(%s, %s_group - 1)) <= width + 1e-12) %s_group <- %s_group - 1", part, value_name, part, part, part))
    )
  }
  planned <- if (identical(estimate, "both")) c("sensitivity", "specificity") else estimate
  totals <- c(sensitivity = "ceiling(sensitivity_group / prevalence - 1e-9)", specificity = "ceiling(specificity_group / (1 - prevalence) - 1e-9)")
  find <- if (is.null(goal$width)) {
    sprintf("n <- %s # the total recruited", r_code(pr$n))
  } else {
    c(
      if ("sensitivity" %in% planned) group_lines("sensitivity", "sensitivity", "prec_sens", "sens"),
      if ("specificity" %in% planned) group_lines("specificity", "specificity", "prec_spec", "spec"),
      "# The number to recruit so that the expected number in each group is enough.",
      sprintf("n <- max(%s)", paste(totals[planned], collapse = ", "))
    )
  }
  interval_lines <- function(part, value_name, fun, arg, share) {
    c(
      sprintf("%s_n <- ceiling(n * %s - 1e-9) # the expected number in its group, rounded up", part, share),
      if (exact) sprintf("%s_limits <- cp(%s, %s_n)", part, value_name, part) else c(
        sprintf("%s_ci <- %s(%s = %s, n = %s_n, conf.level = conf_level, method = method)", part, fun, arg, value_name, part),
        sprintf("%s_limits <- c(lower = %s_ci$lwr, upper = %s_ci$upr)", part, part, part)),
      sprintf("cat(sprintf(\"%s: %%d in the group, interval %%.4f to %%.4f (width %%.4f)\\n\", %s_n, %s_limits[[1]], %s_limits[[2]], diff(%s_limits)))",
        part, part, part, part, part)
    )
  }
  exact_lines <- c(
    "# The exact (Clopper-Pearson) limits at the expected count, as powerkit",
    "# works them out (presize 0.3.11 sets the upper limit to 1 when the count",
    "# is 1; the convention, as in binom.test(), is 1 only when every",
    "# observation is a success).",
    "cp <- function(p, n) {",
    "  x <- p * n",
    "  a <- (1 - conf_level) / 2",
    "  c(lower = if (x == 0) 0 else qbeta(a, x, n - x + 1), upper = if (x == n) 1 else qbeta(1 - a, x + 1, n - x))",
    "}"
  )
  binding <- pr$effect_name
  c(
    script_header(spec, result, "presize", "presize's prec_sens() and prec_spec() (the confidence intervals' widths, not power)"),
    "library(presize)",
    "",
    "# Inputs ----",
    sprintf("sensitivity <- %s # among people with the condition", r_code(pop$sensitivity)),
    sprintf("specificity <- %s # among people without it", r_code(pop$specificity)),
    sprintf("prevalence <- %s # the share of people recruited who have the condition", r_code(pop$prevalence)),
    sprintf("conf_level <- %s # the confidence level", r_code(pr$conf_level)),
    if (!is.null(goal$width)) sprintf("width <- %s # the full width wanted for %s (upper limit minus lower)", r_code(goal$width),
      if (identical(estimate, "both")) "each interval" else paste("the", estimate, "interval")),
    sprintf("method <- %s", r_code(method)),
    if (exact) c("", exact_lines),
    "",
    "# Sample size ----",
    find,
    if (!is.null(goal$width)) c(
      "# The chance that fewer people than an interval needs turn out to be in",
      "# its group when n are recruited (the number with the condition varies).",
      if ("sensitivity" %in% planned) "cat(sprintf(\"Chance of too few with the condition: %.3f\\n\", pbinom(sensitivity_group - 1, n, prevalence)))",
      if ("specificity" %in% planned) "cat(sprintf(\"Chance of too few without it: %.3f\\n\", pbinom(specificity_group - 1, n, 1 - prevalence)))"
    ),
    "",
    "# The intervals at that total ----",
    interval_lines("sensitivity", "sensitivity", "prec_sens", "sens", "prevalence"),
    interval_lines("specificity", "specificity", "prec_spec", "spec", "(1 - prevalence)"),
    "",
    sprintf("reproduced <- list(n = n, width = unname(diff(%s_limits)))", binding),
    sprintf("powerkit_result <- list(n = %s, width = %s)", r_code(pr$n), r_code(pr$width)),
    "",
    comparison_section()
  )
}

# presize's prec_auc(), or Obuchowski and McClish's formula in base R.
auc_script <- function(spec, result) {
  pr <- result$precision
  pop <- spec$population
  goal <- spec$goal
  obuchowski <- identical(spec$target_test$method, "obuchowski")
  package <- if (obuchowski) "stats" else "presize"
  auc_line <- if (!is.null(pop$auc)) {
    sprintf("auc <- %s # the expected area under the ROC curve", r_code(pop$auc))
  } else {
    c(sprintf("sensitivity <- %s # at one cut-off", r_code(pop$sensitivity)),
      sprintf("specificity <- %s # at the same cut-off", r_code(pop$specificity)),
      "# The AUC of the binormal ROC curve with equal SDs through that point",
      "# (Machin, Campbell, Tan & Tan, 2009, Section 13.4).",
      "auc <- pnorm((qnorm(sensitivity) + qnorm(specificity)) / sqrt(2))")
  }
  width_at <- if (obuchowski) {
    c(
      "# Obuchowski and McClish's (1997) binormal SD of the AUC per person with",
      "# the condition, equal SDs (Machin et al., 2009, Equation 13.20), with",
      "# R people without the condition for each with it.",
      "auc_sd <- function(auc, prevalence) {",
      "  a <- sqrt(2) * qnorm(auc)",
      "  r <- (1 - prevalence) / prevalence",
      "  exp(-a^2 / 4) / (2 * sqrt(pi)) * sqrt(1 + 1 / r + 5 * a^2 / 8 + a^2 / (8 * r))",
      "}",
      "z <- qnorm(1 - (1 - conf_level) / 2)",
      "limits_at <- function(n) {",
      "  se <- auc_sd(auc, prevalence) / sqrt(n * prevalence)",
      "  c(lower = auc - z * se, upper = auc + z * se)",
      "}"
    )
  } else {
    c("limits_at <- function(n) {",
      "  ci <- prec_auc(auc = auc, prev = prevalence, n = n, conf.level = conf_level)",
      "  c(lower = ci$lwr, upper = ci$upr)",
      "}")
  }
  find <- if (is.null(goal$width)) {
    sprintf("n <- %s # the total recruited", r_code(pr$n))
  } else {
    c(
      if (obuchowski) c("# Equation 13.19: m = 4 sd^2 z^2 / width^2 with the condition, so m / prevalence in all.",
        "n <- max(ceiling(4 * auc_sd(auc, prevalence)^2 * z^2 / width^2 / prevalence - 1e-9), 4)") else
        "n <- max(ceiling(prec_auc(auc = auc, prev = prevalence, conf.width = width, conf.level = conf_level)$n - 1e-9), 4)",
      "# The smallest whole n whose interval is no wider than wanted.",
      "fits <- function(n) diff(limits_at(n)) <= width + 1e-12",
      "while (!fits(n)) n <- n + 1",
      "while (n > 4 && fits(n - 1)) n <- n - 1"
    )
  }
  c(
    script_header(spec, result, package, if (obuchowski) {
      "Obuchowski and McClish's (1997) binormal standard error of the AUC, as given by Machin et al. (2009, Equations 13.19 and 13.20), in base R"
    } else "presize's prec_auc() (Hanley and McNeil's standard error; the confidence interval's width, not power)"),
    if (!obuchowski) "library(presize)",
    "",
    "# Inputs ----",
    auc_line,
    sprintf("prevalence <- %s # the share of people recruited who have the condition", r_code(pop$prevalence)),
    sprintf("conf_level <- %s # the confidence level", r_code(pr$conf_level)),
    if (!is.null(goal$width)) sprintf("width <- %s # the full width wanted (upper limit minus lower)", r_code(goal$width)),
    "",
    width_at,
    "",
    "# Sample size and interval ----",
    find,
    "limits <- limits_at(n)",
    "cat(sprintf(\"n = %d (about %.0f with the condition): interval %.4f to %.4f (width %.4f)\\n\", n, n * prevalence, limits[[1]], limits[[2]], diff(limits)))",
    "",
    "reproduced <- list(n = n, width = unname(diff(limits)))",
    sprintf("powerkit_result <- list(n = %s, width = %s)", r_code(pr$n), r_code(pr$width)),
    "",
    comparison_section()
  )
}
