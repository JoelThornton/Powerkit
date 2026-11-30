# The precision result screen (E46, and a screening measure's accuracy,
# E79): moved out of results.R on 29 November 2026 when the screening
# measure's intervals were added (CLAUDE.md, "Grow the code in place").

# --- Precision planning (E46) ----------------------------------------------------
# The engine's design "precision": the confidence interval's width, not
# power. The result screen, the write-up and the ethics version only word
# the engine's result$precision.

is_precision <- function(spec) identical(spec$design, "precision")

precision_estimate_text <- function(spec) {
  v <- spec$variables
  switch(spec$template,
    two_groups = sprintf("Cohen's d for the difference in %s between %s and %s", v$Y$label, v$X$levels[[1]], v$X$levels[[2]]),
    paired = sprintf("d_z for the change in %s from %s to %s", v$Y$label, v$X$levels[[1]], v$X$levels[[2]]),
    one_group = sprintf("the standardised mean of %s", v$Y$label),
    correlation = sprintf("%s between %s and %s", switch(spec$target_test$method, spearman = "Spearman's rho", kendall = "Kendall's tau", "the correlation"),
      v$X$label, v$Y$label),
    proportion = sprintf("the proportion %s", v$Y$label),
    mean_difference = sprintf("the difference in mean %s between %s and %s", v$Y$label, v$X$levels[[1]], v$X$levels[[2]]),
    odds_ratio = sprintf("the odds ratio of %s, %s against %s", v$Y$label, v$X$levels[[2]], v$X$levels[[1]]),
    icc = sprintf("the ICC of %s", v$Y$label),
    regression_coefficient = sprintf("the standardised coefficient of %s for %s", v$X$label, v$Y$label),
    risk_difference = sprintf("the difference in the proportion %s between %s and %s", v$Y$label, v$X$levels[[2]], v$X$levels[[1]]),
    mean = sprintf("the mean %s", v$Y$label),
    paired_mean_difference = sprintf("the mean change in %s from %s to %s", v$Y$label, v$X$levels[[1]], v$X$levels[[2]]),
    kappa = sprintf("kappa (the raters' agreement on %s)", v$Y$label),
    sensitivity_specificity = diagnostic_part_text(spec, switch(spec$target_test$estimate %||% "both", both = "sensitivity and the specificity",
      spec$target_test$estimate)),
    auc = sprintf("the area under the ROC curve of %s for %s", v$X$label, v$Y$label))
}

# A screening measure's sensitivity or specificity, in words.
diagnostic_part_text <- function(spec, part) {
  v <- spec$variables
  sprintf("the %s of %s for %s", part, v$X$label, v$Y$label)
}

is_diagnostic_precision <- function(spec) isTRUE(spec$template %in% c("sensitivity_specificity", "auc"))

precision_interval_name <- function(spec) {
  level <- sprintf("%s%%", format(100 * (1 - spec$target_test$alpha)))
  kind <- switch(spec$template,
    proportion = switch(spec$target_test$method, wilson = "Wilson", agresti_coull = "Agresti-Coull", exact = "exact (Clopper-Pearson)", wald = "Wald"),
    correlation = if (identical(spec$target_test$method, "pearson")) "Fisher's z" else NULL,
    odds_ratio = switch(spec$target_test$method, indip_smooth = "independence-smoothed logit", gart = "Gart's logit", woolf = "Woolf's logit"),
    sensitivity_specificity = switch(spec$target_test$method, wilson = "Wilson", agresti_coull = "Agresti-Coull", exact = "exact (Clopper-Pearson)", wald = "Wald"),
    auc = switch(spec$target_test$method, obuchowski = "binormal (Obuchowski and McClish)", "Hanley and McNeil"),
    risk_difference = switch(spec$target_test$method, newcombe = "Newcombe hybrid score", mn = "Miettinen-Nurminen", ac = "Agresti-Caffo", wald = "Wald"),
    mean_difference = "t", regression_coefficient = "t", mean = "t", paired_mean_difference = "t", icc = NULL, kappa = NULL,
    "noncentral t")
  if (is.null(kind)) sprintf("%s confidence interval", level) else sprintf("%s %s confidence interval", level, kind)
}

precision_number <- function(x) format(round(x, 3), nsmall = 2)

precision_people <- function(spec, n) {
  if (is_diagnostic_precision(spec)) {
    prev <- spec$population$prevalence
    return(sprintf("%s participants in total (about %s with the condition and %s without)", whole(n), whole(round(n * prev)), whole(n - round(n * prev))))
  }
  if (spec$template %in% c("two_groups", "mean_difference", "odds_ratio", "risk_difference")) sprintf("%s participants in total (%s per group)", whole(n), whole(n / 2)) else
    if (identical(spec$template, "icc")) sprintf("%s people, each rated %s times", whole(n), whole(spec$population$raters)) else
    if (identical(spec$template, "kappa")) sprintf("%s subjects, each rated by %s raters", whole(n), whole(spec$population$raters)) else
    if (spec$template %in% c("paired", "paired_mean_difference")) sprintf("%s pairs of scores", whole(n)) else sprintf("%s participants", whole(n))
}

precision_sentences <- function(spec, result) {
  pr <- result$precision
  estimate <- precision_estimate_text(spec)
  interval <- precision_interval_name(spec)
  expected <- if (is.na(pr$lower)) {
    sprintf("If the estimate comes out at %s = %s, its %s is about %s wide (presize gives the width, not the limits).",
      pr$effect_name, format(pr$effect), interval, precision_number(pr$width))
  } else {
    sprintf("If the estimate comes out at %s = %s, its %s runs from %s to %s, a width of %s.",
      pr$effect_name, format(signif(pr$effect, 3)), interval, precision_number(pr$lower), precision_number(pr$upper), precision_number(pr$width))
  }
  how <- if (identical(spec$target_test$method, "obuchowski")) {
    "Calculated by Obuchowski and McClish's formula, as Machin and colleagues (2009) give it, which Powerkit works out with your answers (no package has it)."
  } else {
    sprintf("Calculated by formula with %s (%s()), which Powerkit called with your answers.", result$provenance$backend, pr$function_used)
  }
  if (!is.na(pr$target_width)) {
    headline <- if (is.na(pr$assurance)) {
      sprintf("With %s, the %s for %s is expected to be no wider than %s.", precision_people(spec, pr$n), interval, estimate, format(pr$target_width))
    } else {
      sprintf("With %s, the %s for %s would be no wider than %s in %s of studies like this.", precision_people(spec, pr$n), interval, estimate,
        format(pr$target_width), percent(pr$assurance))
    }
    more <- if (spec$template %in% c("two_groups", "one_group", "paired", "regression_coefficient")) "give a chance (assurance) that it is no wider, or plan a smaller width" else "plan a smaller width"
    reading <- if (!is.na(pr$assurance)) {
      "This is the chance (MBESS's assurance) that the interval is no wider than the width you set."
    } else if (identical(result$provenance$backend, "MBESS")) {
      sprintf("Expected width is an average across studies under your planning assumptions. Individual intervals vary; this does not set the chance of meeting your width target. For more certainty, %s.", more)
    } else {
      "This width is calculated from the values you specified. It does not set the chance that your realised interval will be narrow enough; compare smaller target widths or different planning values if you are unsure."
    }
  } else {
    headline <- sprintf("With %s, the %s for %s would be about %s wide.", precision_people(spec, pr$n), interval, estimate, precision_number(pr$width))
    reading <- "A narrower interval estimates the effect more precisely. Planning interval width answers a different question from whether a test will be significant."
  }
  if (identical(spec$template, "sensitivity_specificity")) expected <- diagnostic_intervals_text(spec, pr)
  c(headline = headline, reading = reading, detail = paste(expected, how))
}

# Both intervals of a screening measure's plan, each from its own group,
# and (for a width plan) the chance its group comes out too small.
diagnostic_intervals_text <- function(spec, pr) {
  parts <- pr$parts
  group_words <- c(sensitivity = "with the condition", specificity = "without it")
  one <- function(i) {
    sprintf("If the %s comes out at %s, its interval runs from %s to %s, a width of %s, from about %s people %s.",
      parts$part[i], format(parts$value[i]), precision_number(parts$lower[i]), precision_number(parts$upper[i]),
      precision_number(parts$width[i]), whole(parts$group[i]), group_words[[parts$part[i]]])
  }
  short <- vapply(which(parts$planned & !is.na(parts$chance_short)), function(i) {
    sprintf("The number %s varies from study to study: with %s recruited, there is a %s chance of fewer than the %s the %s's interval needs, and then it would be wider. Recruiting more lowers that chance.",
      if (identical(parts$part[i], "sensitivity")) "with the condition" else "without the condition",
      whole(pr$n), percent(parts$chance_short[i]), whole(parts$group_needed[i]), parts$part[i])
  }, character(1))
  # Only the larger chance is worth reading (the other group is usually far
  # larger than it needs to be).
  short <- if (length(short)) short[[which.max(parts$chance_short[parts$planned & !is.na(parts$chance_short)])]]
  paste(c(vapply(seq_len(nrow(parts)), one, character(1)), short), collapse = " ")
}

precision_writeup <- function(form, spec, result, fields, values, departures = character()) {
  if (isTRUE(values$source_stale)) return(NULL)
  if (blank(values$just_source)) {
    values$just_source <- no_reason_token
    return(without_reason(precision_writeup(form, spec, result, fields, values, departures), "[Say where this expected value comes from.]"))
  }
  pr <- result$precision
  p <- result$provenance
  estimate <- precision_estimate_text(spec)
  interval <- precision_interval_name(spec)
  source_words <- writeup_source[[values$just_type %||% "smallest_effect_of_interest"]] %||% "our reasoning"
  basis <- if (is_diagnostic_precision(spec)) {
    sprintf("The expected values (%s) were based on %s: %s.", diagnostic_values_text(spec, pr), source_words, writeup_quote(values$just_source))
  } else {
    sprintf("The expected value (%s = %s) was based on %s: %s.", pr$effect_name, format(pr$effect), source_words, writeup_quote(values$just_source))
  }
  aim <- if (!is.na(pr$target_width)) {
    sprintf("We planned the sample size for precision rather than power: the %s for %s should be no wider than %s%s%s. This requires %s.",
      interval, estimate, format(pr$target_width),
      if (is.na(pr$assurance)) precision_width_basis(result) else sprintf(" with %s assurance (the chance that it is no wider)", percent(pr$assurance)),
      if (!is.na(pr$assurance) && !blank(values$assurance_reason)) sprintf(", chosen because %s", sub("[.]\\s*$", "", trimws(values$assurance_reason))) else "",
      precision_people(spec, pr$n))
  } else {
    sprintf("With %s, the %s for %s is expected to be %s wide.", precision_people(spec, pr$n), interval, estimate, precision_number(pr$width))
  }
  recruit <- result$recruitment
  recruit_line <- if (is.list(recruit)) sprintf("Allowing for %s attrition, we will recruit %s.", percent_attrition(recruit$attrition), whole(recruit$n_recruit))
  software <- if (identical(spec$target_test$method, "obuchowski")) {
    sprintf("The AUC's standard error was Obuchowski and McClish's (1997) binormal formula, as given by Machin, Campbell, Tan and Tan (2009, Equations 13.19 and 13.20), worked out by %s in %s.",
      powerkit_cited(p$packages[["powerkit"]]), p$r_version)
  } else {
    sprintf("The calculation used the R package %s (version %s; %s()), set up by %s in %s.",
      p$backend, p$packages[[p$backend]], pr$function_used, powerkit_cited(p$packages[["powerkit"]]), p$r_version)
  }
  # A screening measure's plan: both intervals' widths, and the chance of
  # too few in a group (the full version).
  diagnostic_more <- if (identical(spec$template, "sensitivity_specificity")) diagnostic_intervals_text(spec, pr)
  short <- paste(c(aim, basis, recruit_line, software), collapse = " ")
  full <- paste(c(short, diagnostic_more,
    if (length(departures)) paste("Where these methods differ from common defaults:", paste(unname(departures), collapse = " ")),
    sprintf("The Powerkit specification's hash is %s.", p$spec_hash)), collapse = "\n\n")
  ethics <- paste(c(
    sprintf("We plan to include %s.", precision_people(spec, pr$n)), recruit_line,
    "This number comes from planning how precisely the study can estimate the result, not from a power analysis.",
    sprintf("With this many, the range of plausible values the study reports (its %s) is expected to be about %s wide, which we judged narrow enough to be informative. Fewer people would give a wider, less informative range.",
      interval, precision_number(pr$width)),
    basis,
    if (identical(spec$target_test$method, "obuchowski")) {
      sprintf("The calculation was made with %s, using Obuchowski and McClish's (1997) formula for the AUC's standard error, and can be reproduced from the saved plan.", powerkit_cited(p$packages[["powerkit"]]))
    } else {
      sprintf("The calculation was made with %s and the R package %s (version %s) and can be reproduced from the saved plan.", powerkit_cited(p$packages[["powerkit"]]), p$backend, p$packages[[p$backend]])
    }
  ), collapse = " ")
  c(short = short, full = full, ethics = ethics)
}

# The values a screening measure's plan assumed, for the write-up.
diagnostic_values_text <- function(spec, pr) {
  pop <- spec$population
  prev <- sprintf("%s%% of those recruited with the condition", format(100 * pop$prevalence))
  if (identical(spec$template, "sensitivity_specificity")) {
    sprintf("sensitivity %s, specificity %s, %s", format(pop$sensitivity), format(pop$specificity), prev)
  } else if (!is.null(pop$auc)) {
    sprintf("AUC %s, %s", format(pop$auc), prev)
  } else {
    sprintf("AUC %s, from a sensitivity of %s and a specificity of %s at one cut-off under the binormal model with equal SDs, %s",
      format(round(pr$effect, 3)), format(pop$sensitivity), format(pop$specificity), prev)
  }
}

# How a width without assurance is met: MBESS plans the interval's
# expected width ("on average"); presize and the formula routes give the
# width at the values assumed (for example the expected proportion), not
# an average over samples.
precision_width_basis <- function(result) {
  if (identical(result$provenance$backend, "MBESS")) " on average" else " at the values assumed"
}

# The precision result's big figure: the sample size for a width, or the
# width a sample size gives, with what it assumes beside it.
precision_hero_ui <- function(spec, result) {
  pr <- result$precision
  people <- precision_people(spec, pr$n)
  count <- sub("^[0-9,]+ ", "", people)
  interval <- precision_interval_name(spec)
  fig <- if (!is.na(pr$target_width)) {
    list(value = whole(pr$n), label = sub(" \\(.*$", "", count), sub = if (grepl("(", count, fixed = TRUE)) sub("^.*\\((.*)\\)$", "\\1", count))
  } else {
    list(value = precision_number(pr$width), label = "the expected width of the interval", sub = sprintf("with %s", people))
  }
  assumes <- c(
    if (identical(spec$template, "sensitivity_specificity")) {
      c(sprintf("Expected sensitivity = %s", format(spec$population$sensitivity)), sprintf("Expected specificity = %s", format(spec$population$specificity)))
    } else sprintf("Expected %s = %s", pr$effect_name, format(signif(pr$effect, 3))),
    if (is_diagnostic_precision(spec)) sprintf("%s%% of those recruited have the condition", format(100 * spec$population$prevalence)),
    paste0(toupper(substr(interval, 1, 1)), substr(interval, 2, nchar(interval))),
    if (!is.na(pr$target_width)) sprintf("Width no more than %s%s", format(pr$target_width),
      if (is.na(pr$assurance)) precision_width_basis(result) else sprintf(", %s assurance", percent(pr$assurance))))
  div(class = "result-hero",
    div(class = "result-figure",
      tags$span(class = "result-figure-value", fig$value),
      tags$span(class = "result-figure-label", fig$label),
      if (!is.null(fig$sub)) tags$span(class = "result-figure-sub", fig$sub)),
    div(class = "result-assumes",
      tags$span(class = "result-assumes-title", "Assuming"),
      tags$ul(lapply(assumes, tags$li))))
}

# The sample size for the same width planned on average and at 80%, 90%
# and 95% assurance, side by side, as cost_line() does for target power
# (MBESS's routes only: four more engine calls, each a formula).
assurance_cost_line <- function(spec, result, run = engine_function("run_spec"), seed = 1L) {
  pr <- result$precision
  if (is.na(pr$target_width) || !identical(result$provenance$backend, "MBESS")) return(NULL)
  n_at <- function(assurance) {
    if (isTRUE(all.equal(assurance, spec$goal$assurance %||% NA))) return(pr$n)
    s <- spec
    s$goal$assurance <- assurance
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) calc$result$precision$n else NA
  }
  n <- c(n_at(NULL), vapply(c(0.8, 0.9, 0.95), function(a) as.numeric(n_at(a)), numeric(1)))
  if (anyNA(n)) return(NULL)
  sprintf(paste("For comparison: %s give this width on average (about half of intervals would be wider); %s give it with 80%% assurance,",
    "%s with 90%% and %s with 95%%. Which you choose, and why, belongs in your write-up."),
    precision_people(spec, n[[1]]), whole(n[[2]]), whole(n[[3]]), whole(n[[4]]))
}

precision_panel_ui <- function(tree, forms, ep_id, fields, values, calc) {
  ep <- tree$endpoints[[ep_id]]
  spec <- calc$spec
  result <- calc$result
  words <- precision_sentences(spec, result)
  # Known differences (E79's AUC by Hanley and McNeil) are shown and
  # written up beside the departures.
  departures <- c(departures_for(forms, ep_id, spec), known_differences_for(forms, ep_id, spec))
  cost <- tryCatch(assurance_cost_line(spec, result), error = function(e) NULL)
  p_ <- result$provenance
  can_export <- !isTRUE(values$source_stale)
  hero <- tryCatch(precision_hero_ui(spec, result), error = function(e) NULL)
  # The same order as a power result: the answer, then the write-up and
  # downloads, then how it was calculated.
  div(
    class = "result-panel", role = "status", tabindex = "-1",
    result_sections_ui(list(`result-answer` = "The answer", `result-take` = "Write it up", `result-how-card` = "How it was calculated")),
    div(class = paste("result-card result-main", if (!is.null(hero)) "has-hero"), id = "result-answer",
      h3(class = "h4", id = "result-heading", tabindex = "-1", `data-result-focus` = "true", "Your result"),
      simulation_failures_ui(result),
      hero,
      p(class = "result-headline lead", words[["headline"]]),
      p(class = "result-reading", words[["reading"]]),
      if (!is.null(line <- reasoning_line(values))) p(class = "result-reasoning", line),
      source_stale_ui(fields, values),
      if (!is.null(recruit <- recruitment_lines(result, spec))) div(class = "result-recruitment",
        p(tags$strong(recruit[["analysed"]])), p(tags$strong(recruit[["recruit"]])),
        p(class = "small", recruit[["caveat"]])),
      if (!is.null(cost)) p(class = "result-cost-line", cost),
      p(class = "result-detail", words[["detail"]]),
      if (length(calc$notes)) tagList(h4(class = "h6", "Notes"), tags$ul(class = "result-notes", lapply(calc$notes, tags$li))),
      keep_result_ui(can_export, plan = !is.na(result$precision$target_width), kept = isTRUE(calc$saved) && !isTRUE(calc$from_browser))),
    div(class = "result-card result-save", id = "result-take",
      h4(class = "h5", "Write it up"),
      writeup_ui(precision_writeup(forms$forms[[ep_id]], spec, result, fields, values, departures)),
      if (blank(values$just_source)) p(class = "export-needs-reasoning",
        tags$strong("No reason for the effect size is recorded yet. "),
        "The write-up marks the place for it in square brackets. To fill it in, write it under \u201cWhere these numbers come from\u201d and press \u201cCalculate\u201d again."),
      documents_ui(can_export, p_$backend, document_menu("planning_document", "download_planning_docx", "download_planning_document",
        "Print or save PDF", "the report")),
      simulated_data_ui(spec, result)),
    div(class = "result-card result-how", id = "result-how-card",
      h4(class = "h5", "How it was calculated"),
      if (identical(spec$target_test$method, "obuchowski")) {
        p(class = "result-credit",
          "Calculated by Powerkit from Obuchowski and McClish's (1997) formula, as Machin, Campbell, Tan and Tan (2009, Equations 13.19 and 13.20) give it, in R. ",
          "No package offers it; the engine's tests check it against pROC's own version and the book's worked example. Cite both: see Citations above.")
      } else {
        p(class = "result-credit",
          "Calculated by the R package ", tags$strong(p_$backend), sprintf(" (version %s), with %s(). ", p_$packages[[p_$backend]], p_$backend_function),
          "Powerkit checked the values it passes to the package. Cite the package: see Citations above.")
      },
      validation_ui(ep, result),
      if (length(departures)) tagList(
        h4(class = "h6", "Where Powerkit differs from other tools' defaults"),
        tags$ul(class = "result-departures", lapply(unname(departures), tags$li))),
      tags$details(class = "result-more",
        tags$summary("More about this result: the values it used"),
        tags$ul(class = "result-inputs", lapply(entered_lines(fields, values), tags$li))),
      tags$details(class = "result-more", tags$summary("Reproducibility record"), tags$ul(lapply(provenance_lines(result), tags$li))),
      tags$details(class = "result-more", tags$summary("The settings that were run (JSON)"), tags$pre(class = "spec-json", spec_json(spec))))
  )
}
