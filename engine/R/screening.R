# Testing a screening or diagnostic measure's accuracy (target_test >
# accuracy, on the basic_test templates one_proportion, two_proportions
# and mcnemar). The test itself is the template's own: a sensitivity is a
# proportion among the people with the condition, a specificity a
# proportion among those without it, so the template's n counts those
# people. The number to recruit divides each group's number by its share
# of the recruits, the prevalence (or one minus it), rounded up: Machin,
# Campbell, Tan and Tan (2009, Sample Size Tables for Clinical Studies,
# 3rd ed., Equation 13.16; refs.bib Machin2009_sample_size_tables).
#
# How many recruits turn out to have the condition varies from study to
# study: with N recruited and share s, the number is binomial(N, s), so a
# plan at the expected count leaves about half of studies short of it.
# The record gives that chance for each group, so researchers can recruit
# more if it matters to them.

screening_templates <- c("one_proportion", "two_proportions", "mcnemar")

screening_test <- function(spec) {
  identical(spec$design, "basic_test") && !is.null(spec$target_test$accuracy)
}

# The share of recruits the tested proportion is counted among.
screening_share <- function(spec) {
  prevalence <- spec$population$prevalence
  if (identical(spec$target_test$accuracy, "specificity")) 1 - prevalence else prevalence
}

# Refusals, in plain words (validate_spec()).
check_screening <- function(spec) {
  accuracy <- spec$target_test$accuracy
  prevalence <- spec$population$prevalence
  problems <- character()
  if (is.null(accuracy)) {
    if (!is.null(prevalence) && identical(spec$design, "basic_test")) {
      problems <- c(problems, "'population > prevalence' is for testing a screening measure's accuracy: add 'target_test > accuracy' (\"sensitivity\" or \"specificity\"), or remove the prevalence.")
    }
    return(problems)
  }
  if (!identical(spec$design, "basic_test") || !isTRUE(spec$template %in% screening_templates)) {
    return(c(problems, "'target_test > accuracy' is for testing a screening measure's sensitivity or specificity with one proportion (\"one_proportion\"), two measures in different people (\"two_proportions\") or two measures in the same people (\"mcnemar\")."))
  }
  if (is.null(prevalence)) {
    problems <- c(problems, "Testing a sensitivity or specificity needs the share of recruits expected to have the condition: add 'population > prevalence', between 0 and 1.")
  }
  if (isTRUE((spec$options$attrition %||% 0) > 0)) {
    problems <- c(problems, "Attrition isn't combined with a screening measure's prevalence yet: remove 'options > attrition' and allow for it in the number to recruit.")
  }
  if (identical(spec$target_test$method, "bayes_factor")) {
    problems <- c(problems, "A screening measure's sensitivity or specificity is tested here with a p-value test: choose another 'target_test > method'.")
  }
  problems
}

# The record: run_spec()'s `screening`. NA without target_test > accuracy.
screening_target <- function(spec, n) {
  if (!screening_test(spec) || length(n) != 1 || is.na(n)) {
    return(NA)
  }
  share <- screening_share(spec)
  groups <- analysed_groups(spec, n)
  # The small tolerance keeps exact quotients (90 / 0.9) from rounding up
  # through floating-point error, as recruitment_target() does.
  recruit <- ceiling(groups / share - 1e-9)
  list(
    accuracy = spec$target_test$accuracy,
    prevalence = spec$population$prevalence,
    share = share,
    n_counted = n,
    groups_counted = groups,
    n_recruit = sum(recruit),
    groups_recruit = recruit,
    # The chance that a group recruited at this size has fewer than the
    # number counted, with the counted people binomial(recruited, share).
    chance_short = stats::pbinom(ceiling(groups - 1e-9) - 1, recruit, share),
    unit = group_unit(spec),
    rule = "each group's number with (or, for a specificity, without) the condition / its share of recruits, rounded up"
  )
}

# The exported script's section (export_script()), placed before the
# comparison with powerkit's result.
add_screening_section <- function(lines, spec, result) {
  r <- result$screening
  if (!is.list(r)) {
    return(lines)
  }
  at <- match("# Compare with powerkit's result ----", lines)
  analysed <- if (identical(spec$goal$type, "sample_size")) "n_required" else "n_total"
  counted <- if (identical(r$accuracy, "sensitivity")) "with" else "without"
  section <- c(
    "# People to recruit ----",
    sprintf("# n counts the people %s the condition, among whom the %s is a", counted, r$accuracy),
    "# proportion. Each group's number is divided by its expected share of the",
    "# recruits and rounded up (Machin, Campbell, Tan & Tan, 2009, Sample Size",
    "# Tables for Clinical Studies, 3rd ed., Equation 13.16).",
    sprintf("prevalence <- %s # share of recruits expected to have the condition", r_code(r$prevalence)),
    sprintf("share <- %s", if (identical(r$accuracy, "sensitivity")) "prevalence" else "1 - prevalence"),
    sprintf("n_analysed <- %s", analysed),
    analysed_groups_code(spec),
    "groups_recruit <- ceiling(groups_analysed / share - 1e-9)",
    "n_recruit <- sum(groups_recruit)",
    "# The chance that fewer than planned turn out to be counted in a group.",
    "chance_short <- pbinom(ceiling(groups_analysed - 1e-9) - 1, groups_recruit, share)",
    sprintf("cat(sprintf(\"%s the condition: %%s. To recruit: %%s (%%s).\\n\",", if (identical(counted, "with")) "With" else "Without"),
    "  n_analysed, n_recruit, paste(groups_recruit, collapse = \" + \")))",
    "",
    "reproduced$n_recruit <- n_recruit",
    sprintf("powerkit_result$n_recruit <- %s", r_code(r$n_recruit)),
    ""
  )
  c(lines[seq_len(at - 1)], section, lines[at:length(lines)])
}
