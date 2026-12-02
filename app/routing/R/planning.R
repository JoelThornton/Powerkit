planning_decision_ui <- function(form) {
  design <- form$base$design
  current <- if (isTRUE(form$criteria))
    "This screen finds the minimum sample size for developing a prediction model (by criteria that limit overfitting and make its key quantities precise) or for validating an existing one (by criteria that make its calibration and discrimination precise). There is no hypothesis test, so no power or significance level." else
    if (isTRUE(form$precision))
    "This screen plans the width of an interval, rather than the chance of rejecting a null hypothesis. Expected width is an average; assurance, where offered, specifies a chance of meeting the width target." else
    if (identical(design, "equivalence_test"))
      "This screen plans evidence relative to your equivalence or non-inferiority bounds. A non-significant ordinary test is not evidence of equivalence." else
    if (identical(design, "sem"))
      "Check whether you selected overall model fit or a particular factor correlation/path. Power to detect poor overall fit is not power for a particular path, and the assumed model matters." else
      "This plans the chance that your test gives a significant result if the effect you enter is the true one. Powering a study for the smallest effect that would matter does not test that the effect is at least that big: a minimum-effect test does that."
  # A form whose test version can be a Bayes factor test (E1-E3) words
  # the line for that version as well.
  bayes_ids <- bayes_factor_fields(form)
  if (length(bayes_ids) && !isTRUE(form$precision) && !identical(design, "equivalence_test") && !identical(design, "sem")) {
    # The Bayes factor chosen in a field that is shown (E24 has one for
    # R-squared and one for a coefficient).
    chosen <- paste(vapply(bayes_ids, function(id) {
      f <- Filter(function(x) identical(x$id, id), form_fields(form$groups))[[1]]
      shown <- shown_if_js(f)
      sprintf("(input.%s == 'bayes_factor'%s)", field_input_id(list(id = id)), if (nzchar(shown)) paste0(" && ", shown) else "")
    }, character(1)), collapse = " || ")
    current <- tagList(conditionalPanel(sprintf("!(%s)", chosen), inline = TRUE, current),
      conditionalPanel(chosen, inline = TRUE,
        "This plans the chance that your study reaches evidence at the threshold (a Bayes factor past your threshold) if the effect you enter is the true one. A Bayes factor test has no significance level."))
  }
  # What each goal on this screen gives you (23 November 2026): the
  # goals themselves first, in plain words, then what the plan does not
  # show, then a pointer to the goals for other questions. The info
  # button opens it directly, with no second fold inside.
  explanation_ui("planning-goal-info", "What each goal gives you", class = "planning-decision small field-more terms-more",
    goal_meanings_ui(form),
    p(current),
    p("Other questions need other plans: showing that an effect is at least a set size (a minimum-effect test, a test version on the t-test screens), that two conditions are practically the same (equivalence planning), or estimating an effect to a set precision (precision planning). The design finder leads to each."))
}

# One line for each goal this screen offers: what Powerkit works out, and
# when that is the goal to choose.
goal_meanings_ui <- function(form) {
  if (isTRUE(form$generic) || isTRUE(form$criteria) || isTRUE(form$precision)) return(NULL)
  labels <- goal_button_labels(form)
  unit <- if (isTRUE(form$meta)) "studies" else if (identical(form$units, "pairs")) "pairs" else "people"
  lines <- list(
    sample_size = sprintf("Powerkit works out how many %s you need for the power you choose, if the true effect is the size you enter. Choose it while you can still decide how many to recruit.", unit),
    power = sprintf("Powerkit works out the chance (power) that your study finds the effect, with the number of %s you have, if the true effect is the size you enter. Choose it when a budget, a participant pool or existing data sets the number.", unit),
    sensitivity = sprintf("Powerkit works out the smallest effect your number of %s would find with the power you choose. Choose it when you don't know what effect to expect: you then judge whether effects that small would matter, or are likely.", unit),
    sensitivity_curve = "The same, across a range of sample sizes, as a curve.",
    justified_alpha = "Powerkit works out the significance level that best balances false positives against missed effects for your sample size (the JustifyAlpha package).")
  offered <- c("sample_size", "power", if (isTRUE(form$sensitivity)) "sensitivity",
    if (isTRUE(form$sensitivity_without_effect)) "sensitivity_curve", if (isTRUE(form$justified_alpha)) "justified_alpha")
  if (!isTRUE(form$sensitivity)) lines$sensitivity_curve <- "Powerkit works out the smallest effect your study could find across a range of sample sizes, as a curve. Choose it when you don't know what effect to expect."
  tags$dl(class = "goal-meanings", lapply(offered, function(g) tagList(tags$dt(labels[[g]]), tags$dd(lines[[g]]))))
}

# The planning document's decision rule (decision-rule.R).
decision_rule_text <- function(spec, result = NULL, form = NULL) decision_rule(spec, result, form)$rule

# Build from the calculation's captured answers, never the live input boxes.
planning_document <- function(tree, forms, calc) {
  stopifnot(identical(calc$status, "ok"), !isFALSE(calc$form_consistent))
  route <- calc$route
  id <- route$endpoint
  values <- route$form_values
  if (is.null(id) || is.null(values)) stop("This result has no captured form answers. Recalculate before downloading a report.")
  if (isTRUE(values$source_stale)) stop("Confirm the current source reasoning and recalculate before keeping this plan.")
  spec <- calc$spec
  result <- calc$result
  fields <- form_fields(form_groups(forms, id, k = route$form_k %||% 2L))
  active <- Filter(function(f) field_applies(f, values) && !blank(values[[f$id]]) && !is.null(f$path), fields)
  assumption <- function(f) {
    value <- as.character(values[[f$id]])
    if (identical(f$type, "select")) value <- f$choices[[value]] %||% value
    paste0("- ", writeup_field_label(f), ": ", value)
  }
  units <- sample_description(spec)
  text <- planning_writeup(forms, id, spec, result, fields, values)
  alternatives <- named_alternative_lines(values, fields)
  c("# Study planning decision document", "",
    sprintf("Planning draft for review, made with %s. This file is not a preregistration, and it can't show that the assumptions are right.", powerkit_cited(result$provenance$packages[["powerkit"]])), "",
    "## Scientific question", if (blank(values$research_question)) "Not recorded." else values$research_question, "",
    "## Analysis and decision", tree$endpoints[[id]]$plain_name %||% tree$endpoints[[id]]$doc_name,
    decision_rule_text(spec, result, forms$forms[[id]]),
    paste("Why these numbers:", values$just_source %||% "Not recorded."),
    if (!blank(values$just_other)) paste("Where the other numbers come from:", values$just_other),
    if (!blank(values$alternative_reason)) paste("One-sided decision reasoning:", values$alternative_reason), "",
    "## Assumptions and sources", "The values below are planning assumptions unless a source you name establishes them. A value left at its default is not evidence about your study.",
    vapply(active, assumption, ""), assumption_record_lines(values, fields), "",
    "## Sample units and recruitment", paste0("N counts ", units$unit, ". ", units$note),
    paste("Group size ratio:", paste(unlist(spec$options$allocation_ratio %||% spec$options$cell_ratio %||% spec$options$group_ratio %||% "as specified by the design"), collapse = ", ")),
    planning_recruitment_lines(result, units), "",
    "## Alternatives considered", alternatives, "",
    "## Result and methods", unname(text["full"]), "",
    "## Validation evidence", evidence_reader_lines(result$provenance$evidence), "",
    "## Reproducibility record", provenance_lines(result), "",
    "Keep the matching analysis file: it holds the full design specification, how any raw values were converted, and the result in a form software can read. Review these assumptions and the selected decision rule before using the plan.")
}

# The card's write-up (short and full methods paragraphs) from the
# calculation's captured answers.
planning_writeup <- function(forms, id, spec, result, fields, values) {
  if (identical(spec$design, "prediction_model")) return(prediction_writeup(forms$forms[[id]], spec, result, fields, values, departures_for(forms, id, spec)))
  if (identical(spec$design, "precision")) return(precision_writeup(forms$forms[[id]], spec, result, fields, values, departures_for(forms, id, spec)))
  writeup_text(forms$forms[[id]], spec, result, fields, values,
    departures = departures_methods_for(forms, departures_for(forms, id, spec)),
    known_methods = vapply(known_difference_keys(forms, id, spec), function(k) forms$known_differences_methods[[k]], ""),
    known = known_differences_for(forms, id, spec))
}

# The full methods paragraph alone, as the planning document's "Result and
# methods" has it: for a study plan's document, one per analysis.
planning_methods_text <- function(tree, forms, calc) {
  route <- calc$route
  id <- route$endpoint
  values <- route$form_values
  if (is.null(id) || is.null(values)) stop("This result has no captured form answers.")
  fields <- form_fields(form_groups(forms, id, k = route$form_k %||% 2L))
  unname(planning_writeup(forms, id, calc$spec, calc$result, fields, values)["full"])
}

planning_recruitment_lines <- function(result, units) {
  if (is.list(result$screening)) return(screening_planning_lines(result))
  r <- result$recruitment
  if (!is.list(r)) return("No allowance for people or observations lost from the analysis was added. Say in your plan whether you expect any losses.")
  c(sprintf("Analysed: %s %s. Recruitment target: %s %s.", r$n_analysed, units$unit, r$n_recruit, units$unit),
    if (length(r$groups_analysed) > 1) paste("Analysed counts in allocation order:", paste(r$groups_analysed, collapse = ", ")),
    if (length(r$groups_recruit) > 1) paste("Recruitment counts in allocation order:", paste(r$groups_recruit, collapse = ", ")),
    paste("Assumed loss proportion:", r$attrition, ". The adjustment applies to the counted units; partial-pair or other missing-data mechanisms are not simulated by this inflation."))
}

input_guide <- function(f) {
  if (!f$type %in% c("number", "numbers", "table")) return(NULL)
  key <- tolower(paste(f$id, f$label, f$path, f$writeup_label))
  specialist <- f$id %in% c("ncp", "df", "df1", "df2", "d", "dz", "ni_d", "ni_dz", "w", "eta_squared",
    "bound", "raw_bound", "margin", "raw_margin", "ni_margin", "evidence_threshold", "width", "conf_level", "assurance",
    "w_from", "w_to", "weights", "scores", "retention", "d1", "d2", "criterion", "trials_signal", "trials_noise", "sd_dprime", "dispersion", "glmm_dispersion", "med_dispersion", "separation", "b_XW", "meta_tau", "het_tau", "zero_prob", "base_rate", "slope_difference", "difference", "mean_difference",
    "raw_mean", "raw_mean_1", "raw_mean_2", "raw_test_value", "mu0", "means", "m11", "m12", "m21", "m22", "pillai_v") ||
    grepl("^(odds_ratio|zero_odds_ratio|rate_ratio|hazard_ratio|prior_|conv_|irt_|meta_effect|fc_loading)", f$id)
  specific <- if (specialist) additional_input_guide(f) else NULL
  guide <- if (!is.null(specific)) specific else if (identical(f$path, "target_test.alpha") || grepl("significance level", key) || (identical(f$id, "alpha") && is.null(f$path))) list(
    meaning = "The false-positive probability for the specified test under its null assumptions, not the probability that a significant finding is false.",
    example = "0.05 means a 5% long-run false-positive rate for this test under those assumptions.",
    source = "Use your planned decision rule, field requirements and consequences of the two kinds of error.") else if (identical(f$id, "power")) list(
    meaning = "The chance that the selected test succeeds under the population effect and model you specify. It is not the probability that your hypothesis is true.",
    example = "0.90 means about 90 in 100 repeated studies under those assumptions.", source = "Choose a target from the cost of missing an effect and the feasibility of recruitment.") else if (grepl("intraclass|icc", key)) list(
    meaning = "An intraclass correlation describes similarity within the stated grouping or reliability model; the grouping and ICC definition matter.",
    example = "An ICC of 0.10 can mean 10% of variance is between clusters in a random-intercept model.", source = "A comparable multilevel or reliability study, or a pilot fitted with the same model and grouping.") else if (grepl("reliability|rel_", key)) list(
    meaning = "Reliability describes how much of the variation is reproducible signal under the measurement model. It is distinct from the effect being tested.",
    example = "A reliability of 0.80 is entered as 0.80, not 80.", source = "Reliability evidence for the same instrument, population and scoring procedure.") else if (grepl("correlation|rho|(^| )r($| )", key)) list(
    meaning = "A correlation describes how two measurements vary together. Check whether this field asks for an ordinary, within-person, residual or latent correlation; these are not interchangeable.",
    example = "0.30 is a positive correlation; -0.30 is negative. A correlation matrix must also be jointly possible.", source = "A comparable dataset or paper's correlation matrix, matched to the variables and model in this field.") else if (identical(f$id, "f2") || grepl("f-squared", key)) list(
    meaning = "Cohen's f-squared is the variance a test explains as a ratio to the variance left unexplained: R-squared / (1 - R-squared) for a whole model, or the R-squared a set of predictors adds divided by 1 minus the full model's R-squared.",
    example = "0.15 is the same as an R-squared of about 0.13 for a whole model against zero; 0.02, 0.15 and 0.35 are Cohen's labels, not evidence about your effect.",
    source = "The R-squared values of a comparable model fitted to data, converted; or the f-squared reported for that model.") else if (grepl("r.squared|r-squared|r2|explained variance", key)) list(
    meaning = "R-squared is a share of outcome variance explained by a specified model. An increase compares two models and is distinct from total R-squared.",
    example = "0.20 means 20% of the outcome variance; a change from 0.20 to 0.25 is an increase of 0.05.", source = "A comparable model fitted to data, with the same outcome and predictor sets.") else if (grepl("variance|(^| )var[012]?($| )", key) && !grepl("covariance", key)) list(
    meaning = "Variance measures spread in squared outcome units. It is the square of the standard deviation (SD), not another name for the SD.",
    example = "An SD of 10 corresponds to variance 100.", source = "A paper's variance estimate, or square the SD from the same measure and population.") else if (identical(f$id, "sds") || grepl("standard deviation|(^|[ ._])sd[012]?([ ._]|$)|sigma", key)) list(
    meaning = "A standard deviation (SD) describes spread in the stated measure's units. The SD of changes, residual SD and between-person SD describe different variation.",
    example = "For scores measured in points, an SD of 10 is also in points. If this field asks for a ratio, SDs 10 and 15 give a ratio of 1.5.", source = "A comparable sample's descriptive statistics or the relevant variance component from the same analysis model.") else if (grepl("dprime|d'|response bias|criterion c", key)) list(
    meaning = "A signal detection quantity: d' is sensitivity, how far apart the signal and noise distributions are in SD units (0 is chance); the criterion c is the response bias (0 none, positive a tendency to say no).",
    example = "d' of 1 means about 69% correct when signal and noise trials are equally common and there is no bias; d' of 2, about 84%.", source = "Earlier studies of the same task and trial numbers, reporting d' (and c) per condition.") else if (grepl("level_change|slope_change|pre_trend|baseline|n_pre|time points before", key)) list(
    meaning = "A feature of the time series in the outcome's own units: its starting level, its trend per time point, or the change in level or trend at the intervention; or the number of equally spaced points before it.",
    example = "A fall of 3 admissions a month at the intervention is a level change of -3; a trend that falls 0.2 a month faster afterwards is a slope change of -0.2.",
    source = "The series before the intervention (its level, trend, noise and autocorrelation), and the smallest change that would matter for the intervention.") else if (grepl("retention|still in the study", key)) list(
    example = "d' of 1 means about 69% correct when signal and noise trials are equally common and there is no bias; d' of 2, about 84%.", source = "Earlier studies of the same task and trial numbers, reporting d' (and c) per condition.") else if (grepl("lagged|autoregressive", key)) list(
    meaning = "A standardised lagged effect within people: how many SDs of a person's ups and downs around their own usual level one score moves at the next wave when a score was 1 SD above that person's usual level at the wave before.",
    example = "0.15 means a person 1 SD above their usual X is expected to be 0.15 SD above their usual Y at the next wave, holding their Y then constant; 0 means no effect.",
    source = "Earlier panel studies analysed with a random-intercept cross-lagged panel model; effects from ordinary cross-lagged panel models mix in stable differences between people.") else if (grepl("retention|still in the study", key)) list(
    meaning = "For each occasion, the share of the people who started that is still being measured; it starts at 1 and never rises. People who leave keep their earlier measurements in the analysis, unlike recruitment inflation.",
    example = "1, 0.9, 0.8 means everyone at the first occasion, 90% at the second and 80% at the third.", source = "Retention at each wave in comparable longitudinal studies with the same schedule and population.") else if (grepl("attrition|lose|dropout", key)) list(
    meaning = "The proportion expected to be excluded from the analysed sample. Recruitment inflation does not simulate missing values or correct bias from missingness.",
    example = "0.10 means losing 10% of recruits.", source = "Retention in comparable studies, with the same follow-up period and eligibility rules.") else if (grepl("proportion|probability|prevalence", key)) list(
    meaning = "A proportion is the fraction with the specified event or category in the population. Check the reference group, time window and denominator.",
    example = "0.20 means 20%, or about 20 in 100; it is not entered as 20.", source = "Comparable event counts divided by the correct total, or a justified scenario range.") else if (grepl("path|coefficient", key)) list(
    meaning = "A regression/path coefficient describes change in an outcome for a unit change in its predictor, holding the other model terms fixed. Use the raw or standardised units specified here; it is not generally the zero-order correlation.",
    example = "For a continuous score predictor standardised to SD 1, a coefficient of 0.20 represents 0.20 outcome SDs per predictor SD. Binary and interaction terms need the model's stated coding/scaling; do not assume every term is per predictor SD.", source = "The same regression/path model fitted to comparable data. Separate component paths are needed for mediation; the product alone is insufficient.") else if (grepl("allocation|relative.*size|group.*ratio|cell.*ratio", key)) list(
    meaning = "Allocation weights describe the relative numbers in the listed groups or cells, in their displayed order.",
    example = "Weights 1 and 2 allocate twice as many people to the second group. Whole-number constraints can change the final total.", source = "Your recruitment plan, treatment capacity or available populations.") else if (identical(f$type, "table")) list(
    meaning = "This table specifies the population or model in the row/column order stated above. Keep variable ordering consistent across means, spreads and correlations.",
    example = "A correlation table has 1 on its diagonal; a means table uses the outcome's units. Use only the kind of table requested here.", source = "A comparable dataset/model or the paper's full parameter table, with variable definitions and units.") else NULL
  if (is.null(guide)) guide <- additional_input_guide(f)
  if (is.null(guide)) return(NULL)
  guide$unknown <- guide$unknown %||% "Run the plan at both ends of a plausible range and report both."
  guide
}

# Specialized fields use their existing, model-specific help where present.
# Illustrations explain units and notation; they never populate an input.
additional_input_guide <- function(f) {
  key <- tolower(paste(f$id, f$label, f$path, f$writeup_label, f$help))
  make <- function(meaning, example, source, unknown = NULL) list(
    meaning = f$help %||% meaning, example = example, source = source, unknown = unknown)
  if (identical(f$id, "retention")) return(make("Cumulative shares still observed at each occasion, in the stated time order, not separate dropout percentages. The first is 1 and later shares cannot increase.",
    "1, 0.9, 0.8 means everyone starts, 90% remain at the second occasion and 80% at the third.", "Retention schedules from comparable longitudinal studies or a defensible protocol scenario. This does not identify a non-random missingness mechanism."))
  if (f$id %in% c("d1", "d2")) return(make("Average true signal-detection sensitivity d-prime in the named condition. This is distinct from Cohen's d for a difference between participant scores and from response bias.",
    "Sensitivities 0.8 and 1.1 differ by 0.3 d-prime units; that is not automatically Cohen's d = 0.3 for the planned t-test.", "Comparable signal-detection results from the same task, with trial counts, bias and measurement variability considered; magnitude labels are task-dependent."))
  if (identical(f$id, "criterion")) return(make("The signal-detection response criterion c. It describes response bias separately from sensitivity: positive values favour saying no under this parameterisation.",
    "c = 0 represents the unbiased-observer scenario; it is not evidence that your participants have no bias.", "A matched signal-detection fit or justified bias scenario, using criterion c rather than an unconverted alternative bias index."))
  if (f$id %in% c("trials_signal", "trials_noise")) return(make("The number of that kind of trial each person completes in each condition; this is not the number of participants.",
    "40 signal and 60 noise trials means 100 trials per condition per person, rather than N = 100 people.", "Your task protocol and feasible testing duration, with enough trials to estimate individual performance."))
  if (identical(f$id, "measurements") && identical(f$path, "population.measurements")) return(make("How many times each person is measured on both scores, the same number for everyone. The repeated-measures correlation uses each person's ups and downs around their own average, so every extra occasion adds information.",
    "Measured on 3 days, each person gives 3 pairs of scores; 100 people then give the test 199 degrees of freedom, N(k - 1) - 1.", "Your study protocol: the number of diary days, sessions or sampling prompts everyone completes.",
    "If some people will miss occasions, run the plan with the number you expect most people to complete and with a smaller number, and report both."))
  # Developing a prediction model (E77).
  if (identical(f$id, "shrinkage") && identical(f$path, "goal.shrinkage")) return(make("How much the model's predictor effects may be overestimated through overfitting: the expected uniform shrinkage factor, which Riley et al.'s first criterion keeps at or above this value.",
    "0.9 means the effects estimated in the development data are expected to be at most about 10% too large; 0.95 asks for less overfitting and needs a larger sample.",
    "Riley et al. (2019) propose 0.9, pmsampsize's default; a higher value suits a model whose predictions will be used without later recalibration.",
    "Keep 0.9 unless you have a reason to ask for less overfitting."))
  if (identical(f$id, "rate") && identical(f$path, "population.rate")) return(make("The overall event rate: the number of events divided by the total person-time of follow-up, in the time unit you use for the time point.",
    "120 events over 2,000 person-years of follow-up is a rate of 0.06 a year.",
    "A cohort or registry study of the same population and outcome, reporting events and person-time (or the rate itself).",
    "Run the plan at a lower and a higher plausible rate, and report both."))
  if (identical(f$id, "timepoint") && identical(f$path, "population.timepoint")) return(make("The time at which the model will predict each person's risk, in the same unit as the event rate and the mean follow-up.",
    "2 with a rate per year means the model predicts the risk of the event within 2 years.",
    "The prediction horizon your model is for: the time over which its users need a person's risk.",
    "Choose the horizon the model will be used for; it must lie within the follow-up you expect."))
  # Validating an existing prediction model (E77, pmvalsampsize).
  if (identical(f$id, "lp_mean") && identical(f$path, "population.lp_mean")) return(make("The average of the existing model's linear predictor (its predicted log-odds) in the population where it will be validated.",
    "-1.4 corresponds to a typical predicted risk of about 20%; -3 to about 5%.",
    "The development paper's distribution of the linear predictor, or the model applied to a sample of the new population.",
    "Check that it agrees with the outcome proportion you entered: the average predicted risk should be close to it."))
  if (identical(f$id, "lp_sd") && identical(f$path, "population.lp_sd")) return(make("How widely the existing model's linear predictor varies between people: the SD of the predicted log-odds.",
    "An SD of 1.2 means most people's predicted log-odds lie within about 2.4 of the mean.",
    "The development paper's distribution of the linear predictor, or the model applied to a sample of the new population.",
    "A model that discriminates well spreads people widely; if unsure, check the plan with a smaller SD as well."))
  if (identical(f$id, "beta_a") && identical(f$path, "population.beta_a")) return(make("The first shape parameter of a beta distribution describing the existing model's predicted risks.",
    "Shape parameters 1 and 4 describe predicted risks averaging 20%, most of them low.",
    "A beta distribution fitted to the model's predicted risks in the development paper or a sample of the new population.",
    "Its mean, a / (a + b), should be close to the outcome proportion you entered."))
  if (identical(f$id, "beta_b") && identical(f$path, "population.beta_b")) return(make("The second shape parameter of a beta distribution describing the existing model's predicted risks.",
    "With a first shape parameter of 1, a second of 4 gives a mean predicted risk of 20%.",
    "A beta distribution fitted to the model's predicted risks in the development paper or a sample of the new population.",
    "Its mean, a / (a + b), should be close to the outcome proportion you entered."))
  if (identical(f$id, "oe") && identical(f$path, "population.oe")) return(make("The ratio of the number of people who will have the outcome to the number the model predicts: 1 when it is calibrated in the large.",
    "0.9 means the model is expected to predict about 10% more outcomes than occur.",
    "A previous validation of the model, or 1 when you have no reason to expect miscalibration.",
    "Leave it at 1 unless a previous validation suggests otherwise."))
  if (identical(f$id, "calibration_slope") && identical(f$path, "population.calibration_slope")) return(make("The calibration slope you expect: 1 when the model's predictions are neither too extreme nor too modest.",
    "0.9 means the predictions are a little too extreme, as after mild overfitting.",
    "A previous validation of the model, or 1 when you have no reason to expect otherwise.",
    "Leave it at 1 unless a previous validation suggests otherwise."))
  if (identical(f$id, "threshold") && identical(f$path, "population.threshold")) return(make("A predicted risk above which people would be treated or referred, to plan a precise standardised net benefit at it as well.",
    "0.1 means everyone with a predicted risk above 10% would be referred.",
    "The decision the model supports: a clinical guideline or the risk at which the harms and benefits of acting balance.",
    "Leave it empty if the model will not be used with a fixed threshold."))
  # A screening measure's accuracy (precision of sensitivity, specificity or
  # the AUC): sensitivity and specificity here are a measure's at its
  # cut-off, not a prediction model's at a risk threshold.
  screening <- f$id %in% c("auc", "auc_sensitivity", "auc_specificity") ||
    (f$id %in% c("sensitivity", "specificity") && grepl("^expected ", f$writeup_label %||% ""))
  if (screening && f$id %in% c("sensitivity", "auc_sensitivity")) return(make("The share of people with the condition whom the measure flags at its cut-off.",
    "0.85 means 85 of every 100 people with the condition score above the cut-off.",
    "A previous study of the same measure, at the same cut-off, in a similar setting (a clinic sample can differ from a community one).",
    "Use a value nearer 0.5 than you expect: intervals are widest there, so the plan is then the cautious one."))
  if (screening && f$id %in% c("specificity", "auc_specificity")) return(make("The share of people without the condition whom the measure does not flag at its cut-off.",
    "0.80 means 80 of every 100 people without the condition score below the cut-off.",
    "A previous study of the same measure, at the same cut-off, in a similar setting.",
    "Use a value nearer 0.5 than you expect: intervals are widest there, so the plan is then the cautious one."))
  if (screening && identical(f$id, "auc")) return(make("The area under the ROC curve: the chance that a randomly chosen person with the condition scores higher than a randomly chosen person without it.",
    "0.80 means that in 80% of such pairs the person with the condition has the higher score; 0.5 is no better than chance.",
    "A previous study of the same measure in a similar setting, or its sensitivity and specificity at one cut-off (choose that way of giving it above).",
    "Run the plan at both ends of a plausible range: an AUC nearer 0.5 has a wider interval for the same number of people."))
  # Testing a screening measure's sensitivity or specificity (E80).
  tested <- f$writeup_label %||% ""
  if (tested %in% c("expected value", "measure 1's expected value", "measure 2's expected value")) return(make("The sensitivity (or specificity) you expect the measure to have: the share of people with the condition it flags (or of people without it that it doesn't).",
    "0.90 means it flags 90 of every 100 people with the condition.",
    "A previous study of the same measure, at the same cut-off, in a similar setting.",
    "Run the plan at both ends of a plausible range: a value closer to the benchmark, or to the other measure's, needs more people."))
  if (identical(tested, "benchmark")) return(make("The value the measure's sensitivity (or specificity) must beat for the study to show it is good enough.",
    "0.80 means testing whether the measure flags more than 80 of every 100 people with the condition.",
    "The lowest value that would make the measure worth using, or a published value for the measure it would replace. Decide it before the study, from what the measure is for.",
    "Choose it from what the measure is for; there is no usual value."))
  if (identical(tested, "correlation between the two measures' results")) return(make("How much the people one measure flags are the same people the other flags, as a correlation (phi) between the two yes/no results.",
    "0 means the measures' results are unrelated; 0.4 means the people one flags are often those the other flags too.",
    "A study that gave both measures to the same people, reporting their 2-by-2 table, or a pilot.",
    "Run the plan at 0, the cautious value Machin and colleagues' formula assumes, and at a plausible higher value."))
  if (identical(f$id, "sensitivity") && identical(f$path, "population.sensitivity")) return(make("The share of people with the outcome whose predicted risk is above the threshold.",
    "0.8 means 80% of those who have the outcome would be flagged.",
    "A previous validation reporting sensitivity at the same threshold.",
    "Leave it and specificity empty to let pmvalsampsize estimate both from the model's predictions."))
  if (identical(f$id, "specificity") && identical(f$path, "population.specificity")) return(make("The share of people without the outcome whose predicted risk is below the threshold.",
    "0.75 means 75% of those without the outcome would not be flagged.",
    "A previous validation reporting specificity at the same threshold.",
    "Leave it and sensitivity empty to let pmvalsampsize estimate both from the model's predictions."))
  if (identical(f$id, "oe_ci_width") && identical(f$path, "goal.oe_ci_width")) return(make("How narrow the 95% confidence interval for the observed/expected ratio should be.",
    "0.2 means an interval about as wide as 0.9 to 1.1.",
    "Riley et al. (2021) suggest 0.2, pmvalsampsize's default; a wider target can suit a rare outcome.",
    "Keep 0.2 unless the outcome is rare enough that it would need an impractical sample, and report the target you chose."))
  if (identical(f$id, "cslope_ci_width") && identical(f$path, "goal.cslope_ci_width")) return(make("How narrow the 95% confidence interval for the calibration slope should be.",
    "0.2 means an interval about as wide as 0.9 to 1.1.",
    "Riley et al. (2021) suggest 0.2, pmvalsampsize's default.",
    "Keep 0.2 unless you have a reason to accept less precision, and report the target you chose."))
  if (identical(f$id, "cstat_ci_width") && identical(f$path, "goal.cstat_ci_width")) return(make("How narrow the 95% confidence interval for the C-statistic should be.",
    "0.1 means an interval about as wide as 0.75 to 0.85.",
    "Riley et al. (2021) suggest 0.1, pmvalsampsize's default.",
    "Keep 0.1 unless you have a reason to accept less precision, and report the target you chose."))
  if (identical(f$id, "nb_ci_width") && identical(f$path, "goal.nb_ci_width")) return(make("How narrow the 95% confidence interval for the standardised net benefit at the threshold should be.",
    "0.2 means an interval about as wide as 0.5 to 0.7.",
    "pmvalsampsize's default of 0.2.",
    "Used only with a risk threshold; leave it empty for the default."))
  # Mediation with a mediator in ordered categories (E39, the latent-response model).
  if (identical(f$id, "ordm_m_probabilities")) return(make("How people spread across the mediator's categories without X: in the first (comparison) group, or at X's average if X is a score. Powerkit cuts an underlying score at these shares.",
    "0.3, 0.3, 0.25, 0.15 means 30% of people given the usual information say booking is unlikely, 30% unsure, 25% likely and 15% certain.",
    "The answers to the same question in the comparison group of a similar study, a pilot or a survey.",
    "Power is usually highest when the shares are fairly even; if most people give one answer, check the plan with that spread."))
  if (identical(f$id, "ordm_a")) return(make("How far X moves the mediator's underlying score, in its SD (path a): the second group against the first, or per SD of a score. It is the coefficient of an ordered probit regression of the mediator on X.",
    "0.4 with the shares above means about 56% of people sent a reminder letter say booking is likely or certain, against 40% without one.",
    "An ordered probit coefficient from a similar study, or the two groups' category shares converted to a shift on the underlying score.",
    "Run the plan with the smallest change in the mediator you would care about."))
  if (identical(f$id, "ordm_b")) return(make("How much the outcome changes per SD of the mediator's underlying score, at the same X (path b): in the outcome's SD for a score, or on the outcome's own underlying score for yes or no.",
    "0.3 means people one SD higher on intention to book score 0.3 SD higher on the outcome, in the same condition.",
    "A structural equation model with the mediator declared ordered in a comparable study, or a polyserial correlation of the mediator and the outcome.",
    "If you know only that the mediator matters, run the plan with the smallest change you would care about."))
  if (identical(f$id, "ordm_direct")) return(make("X's effect on the outcome that doesn't run through the mediator, on the same scale as path b (c'). The test of the indirect effect depends little on it.",
    "0.1 means the reminder letter raises the outcome by 0.1 SD at the same intention to book.",
    "The direct effect in a published mediation model, or 0 if you expect the mediator to carry the whole effect.",
    "Leave it empty for 0."))
  if (identical(f$id, "ordm_y_baseline")) return(make("How often the outcome is 'yes' for people in the first group (or at X's average) at the middle of the mediator's underlying score.",
    "0.3 means 30% of people who got the usual information and are of average intention go on to book.",
    "The outcome's rate in the comparison group of a similar study or routine records.",
    "Check the plan with a rate further from a half, where power is usually lower."))
  # Mediation with a yes/no mediator (E39).
  if (identical(f$id, "binm_m_baseline")) return(make("How often the mediator is 'yes' without X: in the first (comparison) group, or at X's average if X is a score.",
    "0.3 means 30% of people given the usual information book an appointment.",
    "The rate in the comparison condition of a similar study, or routine records such as booking or uptake rates.",
    "Power is usually highest when this chance is near a half; if unsure, check the plan with a rate further from it."))
  if (identical(f$id, "binm_m_or")) return(make("How much X changes the odds that the mediator is 'yes' (path a): the second group's odds against the first's, or the change per SD of a score. 1 means no change.",
    "2.5 with a comparison rate of 0.3 means about 52% book an appointment after a reminder letter, against 30% without one.",
    "The odds ratio for the mediator in a trial of a similar intervention, or the two groups' rates converted to an odds ratio.",
    "Run the plan with the smallest change in the mediator you would care about."))
  if (identical(f$id, "binm_b")) return(make("How much higher (or lower) the outcome is for people whose mediator is 'yes' than for those whose is 'no', at the same X, in the outcome's SD: path b, like Cohen's d.",
    "0.5 means people who booked an appointment score half an SD higher on health knowledge than those who didn't, in the same condition.",
    "The outcome's means for people with and without the mediator in a comparable study, adjusted for the condition if possible.",
    "If you know only that the mediator matters, run the plan with the smallest difference you would care about."))
  if (identical(f$id, "binm_direct")) return(make("X's effect on the outcome that doesn't run through the mediator, in the outcome's SD (c'). The test of the indirect effect depends little on it.",
    "0.1 means the reminder letter raises health knowledge by 0.1 SD even among people who didn't book.",
    "The direct effect in a published mediation model, or 0 if you expect the mediator to carry the whole effect.",
    "Leave it empty for 0."))
  if (identical(f$id, "binm_y_baseline")) return(make("How often the outcome is 'yes' for people in the first group (or at X's average) whose mediator is 'no'.",
    "0.2 means 20% of people who got the usual information and didn't book are screened anyway.",
    "The outcome's rate among people without the mediator in a similar study or routine records.",
    "Check the plan with a rate further from a half, where power is usually lower."))
  if (identical(f$id, "binm_b_or")) return(make("How much a 'yes' on the mediator changes the odds that the outcome is 'yes', at the same X (path b, as an odds ratio).",
    "3 means people who booked have three times the odds of being screened as those who didn't, in the same condition.",
    "The adjusted odds ratio for the mediator in a comparable study.",
    "Run the plan with the smallest odds ratio you would care about."))
  if (identical(f$id, "binm_direct_or")) return(make("How much X changes the odds of the outcome without going through the mediator (as an odds ratio; 1 means no direct effect).",
    "1.2 means the letter raises the odds of screening by a fifth even among people who didn't book.",
    "The direct effect in a published model, or 1 if you expect the mediator to carry the whole effect.",
    "Leave it empty for 1."))
  # Mediation with X in three or more groups (E42).
  if (identical(f$id, "mcx_m_differences")) return(make("How far each group's mean on the mediator M lies from the first group's, in M's standard deviation within a group (Cohen's d), one number for each group after the first. Each is that group's path a to M under dummy coding.",
    "With no message, a gain-framed and a loss-framed message, 0.4, 0.6 means the gain-framed group scores 0.4 SD and the loss-framed group 0.6 SD higher than the no-message group on perceived risk.",
    "The group means and SDs on the mediator in a comparable study or pilot, or a manipulation check with the same measure.",
    "If you know only that the groups differ, run the plan with the smallest differences you would care about."))
  if (identical(f$id, "mcx_b")) return(make("How strongly the mediator M predicts Y within a group, holding the groups fixed: the correlation of M and Y within a group, which is the standardised path b. Each group's relative indirect effect is its d on M times this path.",
    "0.3 means that within a group, people 1 SD higher on perceived risk are 0.3 SD higher on intention, on average.",
    "The correlation of the mediator and outcome in a comparable sample, ideally within one condition, or the standardised b path of a published mediation model.",
    "Correlations between measures of attitudes and intentions are often between 0.2 and 0.5; run the plan at the lower end of what is plausible for your measures."))
  if (identical(f$id, "mcx_direct")) return(make("Each group's difference from the first group on Y that does not run through M, in Y's within-group SD, one number for each group after the first. The test of the relative indirect effects does not depend much on these.",
    "0, 0.1 means the gain-framed group differs from no message on intention only through perceived risk, while the loss-framed group is 0.1 SD higher besides.",
    "The direct effects (c' paths) of a published mediation model with the same groups, or 0 if you expect M to carry the whole effect.",
    "Leave it empty for 0 in every group, and check the plan with small direct effects too."))
  if (identical(f$id, "trim") && identical(f$path, "target_test.trim")) return(make("The share of each sample's scores set aside from each end before the means are compared: 0.2 drops the lowest 20% and the highest 20%.",
    "With 50 people in a group and 0.2, the 10 lowest and 10 highest scores are trimmed and the mean of the middle 30 is compared.", "The analysis plan or preregistration: use the trimming you will analyse with. 0.2 is WRS2's default.",
    "If no trimming is fixed yet, keep 0.2; 0.1 trims less and stays closer to the t-test when scores are well behaved."))
  if (identical(f$id, "glmm_rates")) return(make("The count you expect from one measurement of a typical person in each condition, in the order the conditions are listed: a typical person is one whose own level is average (a person intercept of zero). The model compares these on the log scale, as rate ratios.",
    "If a typical pupil shows 2 disruptive acts per lesson as usual and 1.6 with the programme, enter 2, 1.6: a rate ratio of 0.8.", "A pilot, routine records or a published study of the same count over the same observation length; the effect you want to detect sets the gap between the values.",
    "If unsure, plan with the smallest difference that would matter in practice, and check it with a second, smaller ratio."))
  if (identical(f$id, "glmm_categories")) return(make("How a typical person's answers spread over the categories in the first condition, lowest category first: the shares add up to 1. A typical person is one whose own level is average (a person intercept of zero). These set where the scale's cut-points lie; the odds ratios then shift the answers in the other conditions.",
    "On a five-point mood rating, 0.1, 0.2, 0.4, 0.2, 0.1 means a typical person answers 3 on 40% of days in the usual condition.", "A pilot or published study using the same scale with similar people, in the comparison condition.",
    "If unsure, take the shares observed across everyone in a similar study; they spread a little wider than a typical person's, which plans slightly conservatively."))
  if (identical(f$id, "glmm_odds_ratios")) return(make("For each condition, the odds of answering in a higher category rather than a lower one, compared with the first condition, the same at every cut-point of the scale (proportional odds). The first condition's is 1; above 1 means higher answers.",
    "1, 1.8: in the second condition the odds of a higher answer are 1.8 times those in the first; if 20% of a typical person's answers are in the top category in the first condition, about 31% are in the second.", "A published ordinal analysis of a similar comparison (its odds ratio), or the shift in the answers you would want to detect, converted to an odds ratio.",
    "If unsure, plan with the smallest shift that would matter in practice, and check a second, smaller odds ratio."))
  if (identical(f$id, "ba_bias")) return(make("The average difference you expect between the two methods' measurements of the same subject (method 1 minus method 2), in the measure's own units: the bias.",
    "A wrist monitor expected to read 0.5 mmHg higher than the reference cuff, on average, has a bias of 0.5.", "A pilot or published comparison of the same two methods in a similar sample; 0 if the methods are calibrated to agree on average.",
    "If you have no estimate, plan with 0 and with a plausible non-zero bias, and report both: a bias moves the limits towards the margin and costs power."))
  if (identical(f$id, "ba_sd")) return(make("How much the differences between the two methods vary from subject to subject, as an SD in the measure's own units. It is the SD of the differences, not of either method's measurements.",
    "With a bias of 0.5 and an SD of the differences of 2.5, 95% of differences are expected between about -4.4 and 5.4 (0.5 plus and minus 1.96 times 2.5).", "A pilot or published method-comparison study: its SD of the differences, or its limits of agreement (the distance between them divided by 3.92 for 95% limits).",
    "If the estimate is uncertain, plan with a larger SD as well: the limits widen with it."))
  if (identical(f$id, "ba_margin")) return(make("The largest difference between the two methods that would not matter in practice. Agreement is shown when both limits of agreement, at the outer ends of their confidence intervals, lie within plus and minus this value.",
    "If a difference of up to 8 mmHg in blood pressure would not change a clinical decision, the margin is 8.", "Clinical or practical grounds, set before the data are collected: a guideline, a standard for the device, or what changes a decision. Not the limits you hope to see.",
    "If no standard exists, say how the margin was chosen in the write-up; the plan is only as convincing as the margin."))
  if (identical(f$id, "agree_level") && identical(f$path, "target_test.agree_level")) return(make("The share of subjects' differences the limits of agreement should contain: 0.95 gives the usual 95% limits, the bias plus and minus 1.96 SDs of the differences.",
    "0.95 means the limits are expected to contain 95 of every 100 subjects' differences.", "The analysis plan: use the level you will report. 0.95 is Bland and Altman's usual choice and SimplyAgree's default.",
    "Keep 0.95 unless your field reports other limits."))
  if (identical(f$id, "sd_dprime")) return(make("Between-person spread of true sensitivity, separate from estimation noise caused by finite trial counts.",
    "An observed SD of estimated d-prime from a short task cannot simply be treated as a noise-free SD of true sensitivity.", "A comparable model that separates individual variation from trial noise, or explicitly labelled assumptions when that information is unavailable."))
  if (identical(f$id, "guess")) return(make("Your optional guess for the teaching comparison; it does not enter the power calculation.",
    "A guess of 100 is compared with the calculated answer, in the unit requested.", "Your intuition; no empirical source is required.", "Leave it blank if you do not want to guess."))
  if (identical(f$id, "seed")) return(make("A fixed random-number starting point lets a simulation be repeated; it is not a study assumption or an effect size.",
    "Seed 123 is a possible identifier, not a recommended scientific value.", "Keep the recorded software setting with the result.", "You can leave the existing seed unchanged; you do not need a number from a paper."))
  if (f$id %in% c("nrep", "ci_draws")) return(make(
    if (f$id == "nrep") "The number of repeated studies at each sample size." else "The number of draws used to approximate an interval inside each repeated study; distinct from the number of repeated studies.",
    "1,000 repeated studies and 1,000 draws per interval describe different parts of a simulation.", "The analysis method and desired numerical stability, rather than a population estimate.", "Use an accuracy preset or retain the documented default. More draws cost time and do not establish that the population assumptions are right."))
  if (grepl("(^|[ .])r_|(^|[ .])c_|(^|[ .])rc_", key)) return(make(
    "A correlation for the named pair; check whether ordinary, residual, within-person or latent correlations are requested.",
    "0.30 is positive association, -0.30 negative; these are proportions, not percentages.", "A matched correlation matrix or fitted model for the same variables and population."))
  if (grepl("degrees of freedom|(^|[ ._])df[12]?([ ._]|$)", key)) return(make(
    "A parameter of the test statistic's reference distribution, determined by the design/model; it is not generally the participant count.",
    "For F(2, 97), numerator df is 2 and denominator df is 97. A t(58) has 58 df.", "The same published test's output, or the planned model's software output; SEM df come from the model specification."))
  if (identical(f$id, "ncp")) return(make("The noncentrality parameter describes the selected statistic's distribution under the alternative. Your design, effect and sample size determine it; it is not an observed t or F value.",
    "A generic t example can specify noncentrality 2.5 and 30 df; this does not mean copying an observed t = 2.5.", "A derivation for your exact model or its power-method documentation. If you have no derivation, use a design-specific card or ask a statistical colleague."))
  if (identical(f$id, "conv_value")) return(make("Copy the value of the published statistic/effect selected in the conversion menu, with its matching sample sizes and df; a p-value is a different quantity.",
    "When converting t(58) = 2.1, enter t = 2.1 and df = 58, not the p-value.", "The results table or analysis output for that same test. Do not combine df or N from another analysis."))
  if (grepl("evidence_threshold|bayes factor.*reach", key)) return(make("The evidence threshold for the stated Bayes factor, under its models and priors; not a significance level or the probability a hypothesis is true.",
    "A Bayes factor of 10 favours the numerator model over the denominator; an inclusion factor compares the selected sets of models with/without an effect.", "Your planned evidence rule, together with the exact analysis prior and model-comparison convention."))
  if (grepl("prior_scale|prior_location|prior_df|prior_concentration|prior_[ab]([ .]|$)", key)) return(make("A parameter of the analysis prior used by the selected Bayes factor. Its family and parameterisation matter; it is separate from the population effect.",
    if (f$id %in% c("prior_a", "prior_b", "prior_concentration")) "Beta(1, 1) is uniform over a proportion; other a and b values describe different priors." else if (identical(f$id, "prior_location")) "A location of 0.3 centres the analysis prior on d = 0.3; it is the prior's centre, not the effect you expect the study to have." else if (identical(f$id, "prior_df")) "1 degree of freedom is a Cauchy prior; more degrees of freedom give thinner tails, approaching a normal prior." else "A Cauchy scale of 1 is wider than 0.5; this does not double the assumed true effect.", "The prior in your analysis protocol and the selected package's documented parameterisation."))
  if (f$id %in% c("cost_ratio", "prior_odds", "sg_protection")) return(make("A planning decision/protection setting, rather than a descriptive effect estimate. Use the specific definition above.",
    if (f$id == "cost_ratio") "4 means treating a false positive as four times as costly as a miss." else if (f$id == "prior_odds") "Prior odds of 1 describe equal prior odds, not a known population effect." else "Protection 0.80 uses the lower end of a 60% interval in this safeguard method.", "An explicit decision rationale or the stated safeguard method; compare alternatives if uncertain."))
  if (grepl("bound|margin", key)) return(make("A substantively justified decision boundary, distinct from the effect you expect. Equivalence, non-inferiority and minimum-effect tests use boundaries differently.",
    "For a minimum-effect plan, an expected d of 0.5 and a threshold of 0.2 are separate inputs. A symmetric equivalence bound of 0.2 denotes limits -0.2 and 0.2.", "The smallest change that would matter in this setting, justified in measure units or the stated effect-size units."))
  if (identical(f$id, "pillai_v")) return(make(
    "Pillai's V (Pillai's trace) summarises how far apart the groups' mean vectors are on all the outcomes at once, relative to the spread within groups; it is not a proportion of variance in one outcome.",
    "0.10 with three groups and three outcomes is an illustrative input, not a recommendation; it can run from 0 up to the smaller of the outcomes and the groups minus 1.",
    "A MANOVA with the same outcomes and groups, or the means you expect, from which Powerkit could work out V; a published sample V tends to be too large."))
  if (f$id %in% c("d", "dz", "ni_d", "ni_dz", "w", "eta_squared")) return(make(
    if (f$id == "w") "Cohen's w is an effect size for a population pattern of categorical probabilities, not a raw proportion." else if (f$id == "eta_squared") "Partial eta-squared uses an effect and its error sums of squares; ordinary eta-squared uses total sums of squares. Match the requested definition." else "A standardised mean difference in this screen's stated SD units. d_z uses the SD of within-person differences; other denominators are not interchangeable.",
    if (f$id %in% c("w", "eta_squared")) "0.10 is an illustrative effect-size input, not a recommendation to call your effect small or to assume that value." else "A difference of 0.30 means 0.30 of the SD unit defined by this screen; raw means/SDs are safer when a paper uses another denominator.", "Comparable data with the same effect-size definition, a synthesis, or a justified meaningful difference. A rule-of-thumb value is also a choice you can make: pick \u201cA convention or rule of thumb\u201d as the source and the write-up says so. It says nothing about your own study, so the answer can be far from the sample you need."))
  if (grepl("dispersion$", f$id)) return(make("The overdispersion parameter in the specific negative-binomial definition above; it is not the raw variance or SD and some software reports its inverse.",
    "Do not copy a fitted theta into this k field unchanged: the existing field help states the conversion used by this model.", "A matched negative-binomial fit or comparable count data, using the stated parameterisation and exposure units."))
  if (identical(f$id, "zero_prob")) return(make("The population share in the structural extra-zero component, distinct from all observed zeros; the count component can also produce zeros.",
    "30% observed zero counts does not by itself establish 30% structural zeros.", "A comparable fitted zero-inflated model or a defensible structural scenario; do not substitute the raw fraction of observed zeros."))
  if (grepl("odds.ratio|hazard.ratio|rate.ratio", key)) return(make("A multiplicative contrast for the quantity named here. Odds, event rates, hazards and probabilities are different quantities.",
    if (grepl("hazard", key)) "A hazard ratio of 2 doubles the modelled instantaneous hazard, not necessarily the cumulative event probability." else if (grepl("rate.ratio", key)) "A rate ratio of 2 doubles the event rate under the model; it is not necessarily a risk ratio." else "An odds ratio of 2 means double the odds, not necessarily double the probability; a ratio of 1 is no change.", "The matching logistic, count or survival model, with the same reference group, predictor units and adjustment set."))
  if (grepl("irt_a|irt_b|b_shift|a_change|dif_items", key)) return(make("An item-response parameter or item index in the stated 2PL parameterisation. Keep reference/focal groups, ability scale and item order consistent.",
    if (f$id == "irt_a") "Discriminations 1, 1.2, 0.8 give one slope for each of three items." else if (f$id == "irt_b") "Difficulties -0.5, 0, 1 are in the reference ability scale; larger b means a harder item at the same ability." else if (f$id == "dif_items") "1, 3 selects the first and third items, not their parameter values." else if (f$id == "a_change") "Discriminations 1.2 in the focal group and 1.0 in the reference group give a change of 0.2." else "Difficulties 0.7 in the focal group and 0.3 in the reference group give a shift of 0.4.", "A matched item calibration or published parameter table, using the same metric and anchoring conventions."))
  if (grepl("loading|intercept_difference|rmsea|i.squared|i2|quantile", key) || f$id %in% c("kappa", "kappa_null")) return(make(
    if (grepl("loading", key)) "A factor loading describes the relationship of an item to its latent factor; standardised loadings are not ordinary item means or reliabilities." else if (grepl("rmsea", key)) "A population model-fit quantity for the selected SEM test; it does not describe power for a particular path." else if (grepl("kappa", key)) "Agreement beyond the selected chance-agreement model, affected by the rating design and category distribution; not raw percent agreement." else if (grepl("quantile", key)) "The part of the outcome distribution your quantile regression targets, rather than necessarily its mean." else "The model-specific shift or heterogeneity quantity named above; retain its stated standardised units or proportion scale.",
    if (grepl("loading", key)) "A standardised loading of 0.7 is an illustrative item-factor relationship, not a universal recommended loading." else if (grepl("rmsea", key)) "RMSEA 0 represents exact population fit; positive values represent misfit, whose importance needs substantive justification." else if (grepl("quantile", key)) "0.5 is the median; 0.75 is the 75th percentile." else if (grepl("i2", key)) "I-squared of 0.50 is entered as 0.50, not 50." else if (grepl("kappa", key)) "Kappa 0.60 is entered as 0.60, not 60; it is not necessarily 60% raw agreement." else "An intercept shift of 0.3 is in the item SD units named in this field.", "A comparable fitted model or agreement/meta-analysis study, matched to the factor, rating or effect-size definition."))
  if (identical(f$id, "slope_difference")) return(make("The difference between groups' average rates of change, per unit of time in the outcome's units; not a difference at one occasion.",
    "A value of -1 can mean the outcome falls one point more per month in group 2 than group 1, when all times are in months.", "A comparable longitudinal model or a justified clinically/substantively important difference in change rates."))
  if (identical(f$id, "het_tau")) return(make("The between-study SD (tau) of the true effect: how much the true effect differs from one study to the next, on the effect's own scale. 0 means every study has the same true effect.",
    "A tau of 0.1 in Cohen's d means studies' true effects typically differ by about 0.1 d around the average; 0.1 in Fisher's z is similar for a correlation.", "Heterogeneity estimates from meta-analyses of the same kind of effect, or a range of values to see how power changes."))
  if (identical(f$id, "separation")) return(make("How far apart neighbouring latent profiles are on each indicator, in SD units (Cohen's d). Larger separation makes the profiles easier to tell apart.",
    "A separation of 1.5 means neighbouring profiles' means differ by 1.5 SDs on every indicator.", "A comparable latent profile analysis, or the smallest separation at which you would still want the profiles recovered."))
  if (identical(f$id, "base_rate")) return(make("The starting expected event count per unit of exposure/time, at the predictor/reference value stated above; not an event probability.",
    "A starting rate of 2 events per month is entered as 2 when the time unit is a month, not as a 20% probability.", "Comparable event counts and exposure/person-time using the same time unit, population and reference condition."))
  if (grepl("actor|partner|moderation|cross-level|(^|[ .])w_y|standardised slope", key)) return(make("A conditional regression/path effect in the model described above. Actor, partner and moderator effects are distinct; use the stated raw or standardised units.",
    "For a continuous score predictor standardised to SD 1, a main-effect slope of 0.20 means 0.20 outcome SDs per predictor SD, conditional on the other terms. Interaction terms require their stated product/coding convention.", "A matched regression/path model and substantive hypothesis, including the component paths and interactions."))
  if (grepl("width|conf_level|assurance", key)) return(make("An interval-planning target. Width, confidence level and assurance of reaching a width are different quantities.",
    if (f$id == "width") "Intervals [-0.2, 0.2] and [0.2, 0.6] are both 0.4 wide; actual interval width can vary across studies." else if (f$id == "assurance") "Assurance 0.80 targets an 80% chance of meeting the width under the specified population; average width alone does not set this chance." else "Confidence level 0.95 describes the procedure's long-run coverage under its assumptions, not a posterior probability for this fixed parameter.", "Your desired estimation precision and coverage/assurance rule, together with the selected interval method."))
  if (grepl("w_from|w_to|weights|^scores[ .]", key)) return(make("The requested moderator values, contrast weights or trend scores define the comparison. Their order and spacing can change the hypothesis.",
    if (f$id %in% c("w_from", "w_to")) "Moderator values -1 and 1 are two SDs apart when this screen standardises W." else if (f$id == "weights") "Weights -2, 1, 1 compare the first group with the average of the next two, in that group order." else "Doses 0, 10, 20, 40 are not equally spaced; use the actual scale if the trend test depends on it.", "The prespecified comparison or actual moderator/dose scale; do not choose weights after seeing the result."))
  if (grepl("meta_effect", key)) return(make("The average effect across the stated studies or study categories, in the selected metric. A standardised mean difference and a correlation are different measures.",
    "Values 0.2 and 0.5 describe two assumed average effects in the chosen metric; do not mix d and r in the same list.", "A comparable synthesis, or a justified target average effect with explicit assumptions about publication bias and heterogeneity."))
  if (grepl("mean|mu0|raw_test_value", key)) return(make("The population mean or mean difference named here, in the units selected above. Use adjusted means if requested; an individual score and a standard error are different quantities.",
    "In raw score units, expected means 20 and 24 differ by 4 points. Standardised inputs must use the stated SD definition instead.", "Comparable descriptive/model results or a justified meaningful difference; a fixed comparison value may come from a norm or decision benchmark."))
  if (grepl("probabilit|_prob([ .]|$)|share of", key)) return(make("A population share for the group/category named above, with the stated denominator and ordering.",
    "0.30 means 30%; a vector of category shares must satisfy this screen's sum and ordering rules.", "Comparable category counts, a sampling/recruitment plan or an explicit population scenario."))
  if (grepl("lr_time|accrual|follow_up", key)) return(make("A duration for the recruitment/follow-up design, in the same time unit as every other duration on this screen.",
    "Use 12 throughout for twelve months; do not mix a value in years with other fields in months.", "The study schedule and comparable event/follow-up information, with the same time origin."))
  # Counts (22 November 2026): people are counted after exclusions and
  # dropout; other units are named so a pair or a term isn't taken for a
  # person. The example used to describe pairs and term indices on every
  # count, whatever it counted.
  if (grepl("participants|people", key) && !grepl("pairs", key)) return(make("A count of the people whose data are analysed, after exclusions and dropout, not the number recruited.",
    "If you recruit 100 and expect 10 to drop out, 90 are analysed.", "Your recruitment plan or budget, less the exclusions and dropout you expect, or the earlier study's reported count."))
  if (grepl("number|how many|items|pairs|predictors|covariates|groups|occasions|tested|study_size|effects_per_study|conv_n[12]", key)) return(make("A count of exactly the unit the question names: pairs, items, studies and model terms are each counted as themselves, not as people.",
    "40 pairs is entered as 40, not as the 80 people in them.", "The study protocol, sampling frame, model specification or the same earlier study's reported count."))
  return(NULL)
}

input_guide_ui <- function(f) {
  guide <- input_guide(f)
  if (is.null(guide)) return(NULL)
  # Shown straight away inside the field's info panel (2 December 2026):
  # it used to be a second closed fold there, so pressing the info button
  # opened only another line to press. The field's own help is shown just
  # above and says what the field means, so the family's general meaning
  # is left out (it repeated it, 22 November 2026).
  div(class = "input-guide small",
    tags$dl(if (is.null(f$help)) tagList(tags$dt("Meaning"), tags$dd(guide$meaning)), tags$dt("Example"), tags$dd(guide$example),
      tags$dt("Where to look"), tags$dd(guide$source), tags$dt("If unknown"), tags$dd(guide$unknown)))
}
