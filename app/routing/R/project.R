# Project files: "Save project" and "Open a saved project".
#
# The app never builds the file itself: it hands the spec, the result and
# the route to the engine's write_project(), and opens files with
# read_project(). The route is how the user reached the input screen, so
# opening a project puts them back on the same screen with the same
# values. Nothing is stored by the app; the file stays with the user.

# Preserve the meaning of saved plans created before a dependence choice
# was recorded. New forms default to unknown; missing historical choices
# used the product rule. Explicit saved choices always win.
legacy_claim_values <- function(values, start = NULL, fill_claim = FALSE) {
  if (identical(values$claim, "all") && is.null(values$all_dependence))
    values$all_dependence <- "independent"
  # The claim question had a starting answer, "One test", until 2
  # December 2026, and the corrected claims used Bonferroni's method: a
  # single analysis saved earlier without them meant those. (A claim
  # given by a plan or an older project's start is kept.)
  if (fill_claim && length(values) && is.null(values$claim) && is.null(start$claim)) values$claim <- "one"
  if (isTRUE(values$claim %in% c("related", "any")) && is.null(values$claim_method)) values$claim_method <- "bonferroni"
  # McNemar's screen asks how the proportions are given (28 November
  # 2026); one saved earlier gave the discordant shares.
  if (!is.null(values$p_first_only) && is.null(values$p_given)) values$p_given <- "discordant"
  # The simple, parallel and serial mediation screens ask how the effects
  # are given (29 November 2026); one saved earlier gave the paths. A
  # screen without the question ignores the answer.
  if (any(grepl("^p_X_M", names(values))) && is.null(values$paths_given)) values$paths_given <- "paths"
  # The log-rank screen asks how the groups' difference is given (29
  # November 2026): one saved earlier gave both proportions.
  if (!is.null(values$p_event2) && is.null(values$lr_given)) values$lr_given <- "proportions"
  # Moderation with a yes/no variable asks what you have for the
  # interaction (29 November 2026); one saved earlier gave the correlations.
  if (!is.null(values$r_XW_Y) && is.null(values$interaction_metric)) values$interaction_metric <- "correlation"
  # The variance tests ask for SDs (29 November 2026): a variance saved
  # earlier opens as its square root.
  as_sd <- function(x) {
    v <- suppressWarnings(as.numeric(x))
    if (length(v) == 1 && is.finite(v) && v > 0) format(sqrt(v), digits = 15) else x
  }
  for (pair in list(c("var", "sd_y"), c("var0", "sd_fixed"), c("var1", "var_sd1"), c("var2", "var_sd2"))) {
    if (!is.null(values[[pair[1]]]) && is.null(values[[pair[2]]])) {
      values[[pair[2]]] <- as_sd(values[[pair[1]]])
      values[[pair[1]]] <- NULL
    }
  }
  values
}

# The route part of a project, from the app's state (a list or
# reactiveValues read with isolate()).
project_route <- function(state, form_values) {
  # From the plan, the claim the input screen used is saved as screen A's,
  # and the project reopens like any other (the plan itself isn't saved).
  from_plan <- identical(state$came_from, "plan")
  list(
    app = "routing-prototype",
    route = state$route,
    start = if (from_plan) utils::modifyList(plan_form_start(state$start, state$plan_id, state$primary, state$rule), list(n_tests = NULL)) else state$start,
    endpoint = state$endpoint,
    came_from = if (from_plan) "node" else state$came_from,
    ctx = state$ctx,
    history = lapply(state$history, function(h) list(node = h$node, answer = h$answer, ctx = h$ctx)),
    form_k = state$form_k,
    form_values = form_values
  )
}

# Compare editable answers with the snapshot used for a calculation. JSON
# may restore a number as text, so compare its displayed value.
calculation_matches_values <- function(calc, values) {
  if (!identical(calc$status, "ok") || isFALSE(calc$form_consistent) || is.null(calc$route$form_values)) return(FALSE)
  saved <- legacy_claim_values(calc$route$form_values, calc$route$start, fill_claim = TRUE)
  values <- legacy_claim_values(values, calc$route$start, fill_claim = TRUE)
  ids <- sort(union(names(saved), names(values)))
  normalise <- function(x) vapply(ids, function(id) {
    paste(trimws(as.character(x[[id]] %||% "")), collapse = "\n")
  }, character(1))
  identical(normalise(saved), normalise(values))
}

# Check restored answers against the saved calculation too. Older files may
# have been saved after editing a form without calculating again.
project_form_matches_spec <- function(project, forms,
                                      validate = engine_validator(), hash = engine_function("spec_hash")) {
  if (is.null(validate) || is.null(hash)) return(FALSE)
  route <- project$route
  tryCatch({
    fields <- form_fields(form_groups(forms, route$endpoint, route$form_k %||% 2L, route$start %||% list()))
    built <- build_spec(forms, route$endpoint, fields, route$form_values %||% list())
    built$options$seed <- built$options$seed %||% project$spec$options$seed
    checked <- suppressWarnings(validate(built))
    identical(hash(checked), hash(project$spec))
  }, error = function(e) FALSE)
}

calculation_stale_ui <- function() {
  div(class = "alert alert-warning", role = "status",
    tags$strong("These answers need recalculating."),
    " The result below may use different answers. Press \u201cCalculate\u201d again before saving or adding it to a plan.")
}

# What to put back into the app's state when a project is opened, or a
# plain-English problem (a string) if it can't be reopened here.
# `fill_claim`: a saved calculation without a claim was for one test; a
# draft is mid-edit, so an unanswered claim stays unanswered.
restore_from_project <- function(route, tree, forms, fill_claim = TRUE) {
  if (!identical(route$app, "routing-prototype")) {
    return("This project wasn't saved from the app, so there is no screen to reopen. You can still run it with powerkit's read_project() and reproduce_project().")
  }
  endpoint <- route$endpoint
  supported <- !is.null(endpoint) && (form_calculates(forms, endpoint) || endpoint %in% names(forms$simulations$endpoints))
  if (is.null(endpoint) || is.null(tree$endpoints[[endpoint]]) || !has_form(forms, endpoint) || !supported) {
    return("This project is for a calculation this version of the app doesn't offer.")
  }
  list(
    screen = "form",
    route = route$route %||% "choose",
    start = route$start %||% list(),
    endpoint = endpoint,
    came_from = route$came_from %||% "node",
    ctx = route$ctx %||% list(),
    history = route$history %||% list(),
    form_k = as.integer(route$form_k %||% 2L),
    form_values = legacy_claim_values(route$form_values %||% list(), route$start, fill_claim = fill_claim),
    node = NULL
  )
}

# The notice shown on the input screen after a project is opened. With
# `shown` TRUE the saved result is on screen below it, as it was saved,
# not run again (a simulation can take minutes); "Run it again to check"
# runs it, as "Calculate" does.
project_opened_ui <- function(project, shown = FALSE, from_browser = FALSE) {
  saved <- project$result
  div(
    class = "alert alert-info", role = "status",
    if (from_browser) tagList(tags$strong("Your last result is back."),
      " It was kept in this browser only: save the analysis file, or share it as a link, to keep it.")
    else tagList(tags$strong("Project opened."),
      sprintf(" Saved %s with Powerkit %s.", project$saved, project$powerkit_version)),
    if (shown) {
      tagList(
        " The saved result is below. It is shown as saved and it hasn't been run again. You can recalculate it with this version of Powerkit. ",
        actionButton("rerun_saved", "Run it again to check", class = "btn btn-outline-primary btn-sm")
      )
    } else if (!is.null(saved)) {
      " Press \u201cCalculate\u201d to run it with this version of Powerkit."
    } else {
      " Press \u201cCalculate\u201d to run it."
    },
    if (length(project$notes) > 0) tags$ul(lapply(project$notes, tags$li))
  )
}

# The saved result of an opened project, ready for the result screen, or
# NULL to run it (a file without one, or from an earlier powerkit).
saved_calc <- function(project, saved = engine_function("saved_result")) {
  if (is.null(saved)) return(NULL)
  result <- tryCatch(saved(project), error = function(e) NULL)
  if (is.null(result)) return(NULL)
  list(status = "ok", spec = unclass(project$spec), result = result, route = project$route,
    notes = character(), saved = TRUE)
}

project_file_name <- function(endpoint) {
  sprintf("powerkit-%s-project.powerkit.json", endpoint)
}

# Where both words appear (colleague review P-11, 15 November 2026).
project_or_plan_note <- "An analysis, a study plan or a zip saved from Powerkit: an analysis file holds one analysis and its result, a study plan several analyses of one study."

# On the start screen: open a file saved earlier.
open_project_ui <- function() {
  div(
    class = "open-project mt-4",
    fileInput("open_project", "Open a saved file", accept = c(".json", "application/json", ".zip", "application/zip"),
      buttonLabel = "Choose file…", placeholder = "a .powerkit.json file, or the zip"),
    p(class = "small text-muted", project_or_plan_note),
    uiOutput("open_project_message")
  )
}

# --- The plan checker (optional feature, 19 October 2026) --------------------
# For a supervisor, reviewer or colleague given a saved project: what the
# plan says, in plain words, and the questions worth asking about it. It
# reads the saved file only (nothing is calculated here; "Open it in the
# app" reruns it), and the questions point to what the plan leaves
# unstated. They are prompts for a conversation, not a pass or fail.

# On the start screen, under "Open a saved project".
check_project_ui <- function() {
  div(
    class = "check-project mt-2",
    fileInput("check_project", "Check a plan someone shared with you", accept = c(".json", "application/json"),
      buttonLabel = "Choose file…", placeholder = "a .powerkit.json file"),
    p(class = "small", "For supervisors, reviewers and colleagues: see what the plan assumes and what to ask about it, without changing it."),
    uiOutput("check_project_message")
  )
}

# The questions, from the saved answers (values) and result. Each is a
# plain sentence; character(0) when nothing stands out.
plan_questions <- function(values, result, alpha_default = 0.05) {
  v <- function(id) if (blank(values[[id]])) NULL else trimws(as.character(values[[id]]))
  out <- character()
  goal <- result$goal_type %||% v("goal") %||% ""
  if (is.null(v("just_source"))) {
    out <- c(out, "No reasoning is given for the effect size. Ask where the number comes from.")
  }
  type <- v("just_type") %||% ""
  if (identical(type, "none")) {
    out <- c(out, "The plan says no effect size could be justified, so it reports the smallest effect the study could detect. Ask whether effects that small would matter, and whether smaller ones would.")
  }
  if (identical(type, "own_study_result")) {
    out <- c(out, "The effect size is the finished study's own result, so this is observed power. Ask why it was needed: observed power is widely discouraged, and a new study should be planned from a smallest effect of interest.")
  }
  if (identical(type, "pilot_study")) {
    out <- c(out, sprintf("The effect size comes from a pilot study%s. A pilot is usually small, so its estimate is uncertain. Ask how far the true effect could be from it, and what happens to the plan if it is smaller.",
      if (!is.null(v("just_adjustment"))) sprintf(", adjusted as follows: “%s”", v("just_adjustment")) else ""))
  }
  if (identical(type, "prior_study")) {
    out <- c(out, sprintf("The effect size comes from a previous study%s. Ask how the adjustment was chosen and whether that study is like this one.",
      if (!is.null(v("just_adjustment"))) sprintf(", adjusted as follows: “%s”", v("just_adjustment")) else ""))
  }
  if (goal %in% c("sample_size", "sensitivity") && is.null(v("power_reason"))) {
    out <- c(out, "No reason is given for the target power. Ask why this chance of finding the effect was chosen.")
  }
  alpha <- suppressWarnings(as.numeric(v("alpha") %||% alpha_default))
  if (!is.na(alpha) && !isTRUE(all.equal(alpha, alpha_default)) && is.null(v("alpha_reason"))) {
    out <- c(out, sprintf("The significance level is %s rather than %s, with no reason given. Ask why.", format(alpha), format(alpha_default)))
  }
  # A level that looks already divided, then divided again for the claim.
  if (!is.null(claim_double_correction(values))) {
    out <- c(out, "The significance level looks as if it was already adjusted for the number of tests before Powerkit adjusted it again. Ask whether the tests were corrected twice.")
  }
  if (!is.null(v("alternative")) && !identical(v("alternative"), "two_sided") && is.null(v("alternative_reason"))) {
    out <- c(out, "The test is one-sided, with no reason given. Ask why an effect in the other direction wouldn't count.")
  }
  if (identical(goal, "sample_size") && is.null(v("attrition"))) {
    out <- c(out, "There is no allowance for people who drop out or are excluded. Ask whether everyone recruited will be analysed.")
  }
  # Plans made before 19 October 2026 have no number of tests for "all of
  # several", and power at a fixed N isn't raised for it.
  if (identical(v("claim"), "all") && (is.null(v("n_tests")) || !goal %in% c("sample_size", "sensitivity"))) {
    out <- c(out, "The claim needs every one of several tests to be significant. The chance that all of them succeed is lower than the power of each one. Ask whether the plan allows for that.")
  }
  out
}

# The checker screen for an opened project.
plan_check_ui <- function(tree, forms, project) {
  route <- project$route
  ep_id <- route$endpoint
  ep <- tree$endpoints[[ep_id]]
  values <- route$form_values %||% list()
  result <- project$result
  fields <- form_fields(form_groups(forms, ep_id, as.integer(route$form_k %||% 2L), route$start %||% list()))
  tool <- forms$tool_defaults[[forms$forms[[ep_id]]$tool]]
  questions <- plan_questions(values, result, tool[["alpha"]] %||% 0.05)
  quote <- function(label, id) if (!blank(values[[id]])) tags$li(tags$strong(label), " ", writeup_quote(values[[id]]))
  reasons <- list(quote("The numbers:", "just_source"), quote("The other numbers:", "just_other"), quote("The adjustment:", "just_adjustment"),
    quote("The target power:", "power_reason"), quote("The significance level:", "alpha_reason"),
    quote("A one-sided test:", "alternative_reason"))
  reasons <- Filter(Negate(is.null), reasons)
  div(
    class = "plan-check",
    h2(class = "h4", "Checking a shared plan"),
    p(class = "small", sprintf("Saved %s with Powerkit %s. Nothing here changes the file.", project$saved %||% "(date unknown)", project$powerkit_version %||% "(unknown)")),
    h3(class = "h5", "What the plan is for"),
    p(tags$strong(ep$plain_name %||% ep_id), if (!is.null(ep$doc_name)) sprintf(" (%s)", ep$doc_name)),
    h3(class = "h5", "What it found"),
    if (is.null(result)) p("The file has no saved result. Open it in the app and press “Calculate” to run it.") else
      p(result_sentences(project$spec, result)[["headline"]]),
    if (!is.null(result) && identical(result$goal_type, "power") && !is.null(result$curve$power)) {
      pw <- as.numeric(unlist(result$curve$power))[1]
      p(sprintf("If the effect is the size the plan assumes, a study like this would miss it about %d times in 100.", round(100 * (1 - pw))))
    },
    if (!is.null(result) && identical(result$goal_type, "sample_size")) {
      p(sprintf("If the effect is the size the plan assumes, a study like this would miss it about %d times in 100.", round(100 * (1 - project$spec$goal$power))))
    },
    h3(class = "h5", "Questions to ask"),
    if (length(questions)) tags$ul(class = "plan-questions", lapply(questions, tags$li)) else
      p("Nothing stood out in these checks."),
    p(class = "small", "These checks only look at what the plan states and leaves out. They can't tell whether the effect size, the design or the measures are right for the research question. They are prompts for a conversation, not a pass or fail."),
    h3(class = "h5", "The reasons given, in the author's words"),
    if (length(reasons)) tags$ul(reasons) else p("None."),
    h3(class = "h5", "Everything the plan entered"),
    tags$ul(class = "result-inputs", lapply(entered_lines(fields, values), tags$li)),
    if (length(project$notes)) tagList(h3(class = "h5", "About the file"), tags$ul(lapply(project$notes, tags$li))),
    div(class = "nav-buttons",
      pick_button("Open it in the app and rerun it", "check_open", class = "btn btn-primary"),
      pick_button("Start again", "home", class = "btn btn-link"))
  )
}
