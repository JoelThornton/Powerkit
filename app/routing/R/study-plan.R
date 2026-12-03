# A study plan any card can join (judgement call D5, decided 30 October
# 2026). "Plan my whole study" covers independent people measured once or
# twice; a nested, repeated-measures or dyadic study finds its analyses
# one card at a time, so after a result any card can add it to one shared
# plan. Each analysis is powered on its own card; the plan lists them,
# names the largest sample size, and says that the chance of all of them
# being significant together is not calculated. The engine writes and
# reads the plan file (write_study_plan(), read_study_plan()).

# An analysis's name in the plan: the card's plain name, never its code.
plan_label <- function(tree, endpoint, fallback = "An analysis") {
  ep <- tree$endpoints[[endpoint]]
  ep$plain_name %||% ep$doc_name %||% ep$label %||% fallback
}

# The sample size an analysis asks for: a power result's N, or the N a
# precision result needs for its width.

plan_entry_sample <- function(entry) entry$sample %||% plan_sample(entry$spec %||% entry$project$spec)

plan_counts_compatible <- function(entries) {
  if (!length(entries)) return(FALSE)
  keys <- lapply(entries, function(entry) plan_entry_sample(entry)$compatibility_key)
  all(vapply(keys, function(key) is.character(key) && length(key) == 1L && nzchar(key), logical(1))) &&
    length(unique(unlist(keys))) == 1L
}

# One analysis in the plan, from a calculation shown on a result screen.
plan_entry <- function(tree, endpoint, calc, route) {
  result <- calc$result
  goal <- result$goal_type
  words <- result_sentences(calc$spec, result)
  list(
    endpoint = endpoint,
    label = plan_label(tree, endpoint),
    headline = words[["headline"]],
    goal = goal,
    n = plan_n(result),
    sample = plan_sample(calc$spec),
    spec = calc$spec,
    result = result,
    route = route
  )
}

# The same analysis, opened again from a saved study plan file.
plan_entry_from_project <- function(tree, project) {
  endpoint <- project$route$endpoint %||% ""
  result <- project$result
  goal <- result$goal_type
  list(
    endpoint = endpoint,
    label = plan_label(tree, endpoint),
    headline = NULL,
    goal = goal,
    n = plan_n(result),
    sample = plan_sample(project$spec),
    project = project,
    # An analysis calculated from the guided plan, so that calculating it
    # again there updates it rather than adding another.
    plan_id = if (is.character(project$route$guided_analysis) && length(project$route$guided_analysis) == 1) project$route$guided_analysis
  )
}

# The analyses to hand to write_study_plan(). An analysis opened from a
# file is saved again from what was read.
plan_analyses <- function(entries) {
  lapply(entries, function(e) {
    a <- if (!is.null(e$project)) e$project else list(spec = e$spec, result = e$result, route = e$route)
    a$plan_role <- e$role
    a$plan_note <- if (nzchar(e$note %||% "")) e$note
    a
  })
}

# The specs of the plan's analyses.
plan_specs <- function(entries) lapply(entries, function(e) e$spec %||% e$project$spec)

# Joint power is offered when every analysis compares the same randomised
# groups on a different outcome (independent t-tests, cluster-randomised
# trials or multisite trials), the designs PUMP covers; the engine's joint_power() checks the
# rest and says plainly when it can't calculate.
joint_power_offered <- function(entries) {
  if (length(entries) < 2) return(FALSE)
  templates <- vapply(plan_specs(entries), function(s) s$template %||% "", character(1))
  if (any(vapply(plan_specs(entries), function(s) identical(s$template, "independent_t") &&
      !identical(s$target_test$method %||% "student_t", "student_t"), logical(1)))) return(FALSE)
  length(unique(templates)) == 1 && templates[[1]] %in% c("independent_t", "cluster_randomised", "multisite")
}

# Two-group t-tests that would get joint power with Student's test: every
# analysis is one, and at least one uses Welch's (the card's default).
joint_power_needs_student <- function(entries) {
  specs <- plan_specs(entries)
  length(specs) >= 2 &&
    all(vapply(specs, function(s) identical(s$template, "independent_t") &&
      (s$target_test$method %||% "student_t") %in% c("student_t", "welch_t"), logical(1))) &&
    any(vapply(specs, function(s) identical(s$target_test$method, "welch_t"), logical(1)))
}

# The largest sample size in the plan, which joint power is calculated at.
plan_largest_n <- function(entries) {
  n <- unlist(lapply(entries, function(e) e$n %||% e$spec$goal$n %||% e$project$spec$goal$n))
  if (length(n)) max(n)
}

joint_power_ui <- function(entries) {
  div(class = "study-plan-joint-power result-card",
    h3(class = "h5", "The chance that every analysis is significant"),
    p("Your analyses compare the same randomised groups on different outcomes, so Powerkit can calculate the chance that all of them are significant in the same study, with PUMP. It depends on how strongly the outcomes are correlated: enter their correlation, for example 0.3."),
    numericInput("plan_rho", "Correlation between the outcomes", value = NA, min = -0.99, max = 0.99, step = 0.05),
    actionButton("plan_joint", "Calculate joint power", class = "btn btn-outline-primary"),
    uiOutput("plan_joint_result"),
    uiOutput("plan_joint_stale"))
}

# The joint power last calculated for a plan (`kept`: the analyses' hashes
# and the engine's result), if it is still the plan's: the same analyses
# and the correlation now entered. Otherwise NULL, so the plan's downloads
# never carry a result for another correlation or other analyses.
joint_power_current <- function(kept, plan, rho) {
  rho <- suppressWarnings(as.numeric(rho))
  if (is.null(kept) || is.null(plan) || length(rho) != 1 || is.na(rho)) return(NULL)
  if (!identical(kept$analyses, plan_analysis_hashes(plan))) return(NULL)
  if (!isTRUE(all.equal(as.numeric(kept$calc$rho), rho))) return(NULL)
  kept$calc
}

# Said under the result once it no longer matches what is entered.
joint_power_stale_text <- function(kept, plan, rho) {
  if (is.null(kept) || !is.null(joint_power_current(kept, plan, rho))) return(NULL)
  why <- if (!identical(kept$analyses, plan_analysis_hashes(plan))) "the plan's analyses have changed since" else
    sprintf("it was calculated for a correlation of %s", format(kept$calc$rho))
  sprintf("The joint power above is out of date: %s. Calculate it again; until then, the plan's downloads leave it out.", why)
}

joint_power_sentence <- function(calc, entries) {
  pct <- function(x) sprintf("%.0f%%", 100 * x)
  labels <- vapply(entries, function(e) e$label, character(1))
  each <- paste(sprintf("%s for %s", vapply(calc$each, pct, character(1)), labels), collapse = "; ")
  c(headline = sprintf("With N = %s and outcomes correlated %s, the chance that every analysis is significant is %s.",
      whole(calc$n), format(calc$rho), pct(calc$complete)),
    detail = sprintf("Each on its own: %s. Calculated by PUMP %s (pump_power(), design %s, %s simulated test statistics, seed %s), each test at its own significance level. %s Cite PUMP: Hunter, Miratrix and Porter (2024), Journal of Statistical Software 108(6), its own citation().",
      each, calc$provenance$packages$PUMP, calc$design, format(calc$provenance$tnum, big.mark = ","), calc$provenance$seed,
      joint_power_difference(calc$design)))
}

# How PUMP's power for each outcome can differ from its card's
# (docs/conventions.md, Known difference 14).
joint_power_difference <- function(design) {
  if (identical(design, "d1.1_m1c")) {
    return("PUMP pools the two groups' variances, so an independent t-test's power can differ slightly from its card's Welch test.")
  }
  "PUMP draws each test statistic as a central t shifted by its expected size, as PowerUp! does, where the card uses the noncentral t, so with few groups each outcome's power here is a little below its card's (about 3 points with 10 groups; under 1 point from 20)."

}

# An analysis calculated from "Plan my whole study" joins the study plan
# itself, replacing its own earlier result: one plan, not two.
plan_upsert <- function(plan, entry, now = Sys.time()) {
  same <- vapply(plan$entries, function(e) identical(e$plan_id, entry$plan_id), logical(1))
  if (any(same)) plan_update_entry(plan, plan$entries[[which(same)[1]]]$key, entry, now = now)
  else plan_add_entry(plan, entry, now = now)
}

# A JavaScript string literal for a confirm() or similar in an onclick
# attribute: any name or text, quotes and all, stays a string.
js_string <- function(x) as.character(jsonlite::toJSON(x, auto_unbox = TRUE))

# The Study plans tab's name: how many plans there are, and a marker when
# any has changes not saved to a file (the only warning that work is
# kept in this browser alone).
study_plans_tab_label_ui <- function(k, unsaved = FALSE) {
  tags$span(class = "study-plans-tab", title = if (isTRUE(unsaved)) "Some study plans are not saved to a file" else "Your study plans: the analyses for each of your studies",
    if (k > 0) sprintf("Study plans (%d)", k) else "Study plans",
    if (isTRUE(unsaved)) tagList(tags$span(class = "plan-unsaved-dot", `aria-hidden` = "true"),
      tags$span(class = "visually-hidden", ", some not saved to a file")))
}

# Under a result, in "Keep this result": add it to a plan (choosing which
# when there are several), or, for a result opened from a plan and then
# changed, update it there or add it as a new analysis.
study_plan_bar_ui <- function(plans, current, hash, origin = NULL, from_guided = FALSE, just_added = NULL) {
  esc_name <- function(id) plans[[id]]$name
  in_plan <- function(id) !is.null(plans[[id]]) && plan_has_result(plans[[id]], hash)
  see <- function(id) actionLink("plan_view", "See the study plan")
  save_note <- function(id) if (!is.null(plans[[id]]) && plan_unsaved(plans[[id]]))
    span(class = "plan-status-unsaved small", " It is only in this browser until you save it.")
  if (!is.null(just_added) && identical(just_added$hash, hash) && !is.null(plans[[just_added$plan]])) {
    return(div(class = "study-plan-bar nav-buttons mt-2",
      span(class = "study-plan-added", role = "status",
        sprintf("%s \u201c%s\u201d.", if (isTRUE(just_added$updated)) "Updated in" else "Added to", esc_name(just_added$plan)),
        save_note(just_added$plan)),
      see(just_added$plan)))
  }
  if (!is.null(origin)) {
    if (identical(origin$hash, hash)) {
      return(div(class = "study-plan-bar nav-buttons mt-2",
        span(class = "study-plan-added", role = "status", sprintf("From your plan \u201c%s\u201d.", esc_name(origin$plan))),
        see(origin$plan)))
    }
    return(div(class = "study-plan-bar nav-buttons mt-2",
      span(class = "small", sprintf("You opened this analysis from \u201c%s\u201d and changed it.", esc_name(origin$plan))),
      actionButton("plan_entry_update", "Update it in the plan", class = "btn btn-outline-primary"),
      actionButton("plan_entry_add_new", "Add it as a new analysis", class = "btn btn-outline-secondary")))
  }
  if (from_guided && !is.null(current) && in_plan(current)) {
    return(div(class = "study-plan-bar nav-buttons mt-2",
      span(class = "study-plan-added", role = "status",
        sprintf("This analysis is in your study plan \u201c%s\u201d, with the other analyses of your study plan.", esc_name(current))),
      see(current)))
  }
  if (!is.null(current) && in_plan(current)) {
    return(div(class = "study-plan-bar nav-buttons mt-2",
      span(class = "study-plan-added", role = "status", sprintf("Already in \u201c%s\u201d.", esc_name(current))), see(current)))
  }
  ids <- names(plans)
  ordered <- c(intersect(current, ids), setdiff(ids, current))
  div(class = "study-plan-bar nav-buttons mt-2",
    actionButton("plan_add", "Add this to my study plan", class = "btn btn-primary"),
    if (length(ids) >= 2) span(class = "plan-target",
      tags$label(`for` = "plan_target", class = "small", "Add to"),
      tags$select(id = "plan_target", class = "form-select form-select-sm",
        onchange = "Shiny.setInputValue('plan_target', this.value)",
        lapply(ordered, function(id) tags$option(value = id, plans[[id]]$name)),
        tags$option(value = "new", "A new plan")),
      tags$script(HTML(sprintf("Shiny.setInputValue('plan_target', %s);", js_string(ordered[[1]]))))))
}

# Whether a plan has been saved, said where the plan is shown. The
# browser's copy can be cleared without warning, so a plan that is only
# there says so.
plan_status_ui <- function(plan) {
  if (isTRUE(plan$too_large)) {
    return(span(class = "plan-status plan-status-unsaved", "This plan is too large to keep in this browser: save it to your computer."))
  }
  # An empty plan's page says so in its own box; the status adds nothing.
  if (!plan_has_content(plan)) return(NULL)
  if (plan_unsaved(plan)) {
    return(span(class = "plan-status plan-status-unsaved", "Only in this browser: save it to your computer."))
  }
  when <- format(plan$saved_at, "%Y-%m-%d %H:%M:%S UTC", tz = "UTC")
  span(class = "plan-status plan-status-saved",
    if (identical(plan$saved_how, "link")) "Copied as a link " else "Saved to a file ", saved_time_ui(when), ".", .noWS = "inside")
}

# The largest comparable requirement among a plan's analyses, or NULL.
plan_largest_entry <- function(entries) {
  known_n <- function(e) is.numeric(e$n) && length(e$n) == 1L && is.finite(e$n) && e$n > 0
  comparable <- if (plan_counts_compatible(entries) && all(vapply(entries, known_n, logical(1)))) entries else list()
  if (length(comparable)) comparable[[which.max(vapply(comparable, function(e) e$n, numeric(1)))]]
}

# The shared sample size, checked (audit of the exports, 21 November 2026):
# the largest separate requirement need not give every analysis its target,
# since power can drop when one person is added (two one-proportion tests
# needing 20 and 21 have 76.9% and 85.2% at 21, and first both reach 80% at
# 24). Each analysis is run again by the engine at the shared N, stepping up
# until every target is met. An analysis whose power is simulated, or that
# has no power target, isn't rerun, and the N is then an unchecked
# candidate. Each test's own power, not the chance that all succeed.
plan_shared_n <- function(entries, run = engine_function("run_spec"), max_steps = 200L) {
  largest <- plan_largest_entry(entries)
  if (is.null(largest) || length(entries) < 2) return(NULL)
  calcs <- lapply(entries, plan_entry_calc)
  labels <- vapply(entries, function(e) e$label %||% "an analysis", character(1))
  checkable <- vapply(calcs, function(calc) {
    r <- calc$result
    identical(r$goal_type, "sample_size") && !simulated(r) && is.numeric(calc$spec$goal$power)
  }, logical(1))
  out <- list(largest = largest$n, largest_label = largest$label, labels = labels, checked = all(checkable) && !is.null(run),
    unchecked = labels[!checkable], targets = vapply(calcs, function(calc) calc$spec$goal$power %||% NA_real_, numeric(1)))
  if (!out$checked) return(out)
  power_at <- function(calc, n) {
    spec <- calc$spec
    spec$goal$type <- "power"
    spec$goal$n <- n
    spec$goal$power <- NULL
    at <- tryCatch(run_calculation(spec, run, seed = calc$result$provenance$seed %||% 1L), error = function(e) NULL)
    if (is.null(at) || !identical(at$status, "ok")) return(NA_real_)
    at$result$curve$power[1] %||% NA_real_
  }
  powers <- function(n) vapply(calcs, power_at, numeric(1), n = n)
  out$at_largest <- powers(largest$n)
  n <- largest$n
  p <- out$at_largest
  steps <- 0L
  # A size the engine refuses (an odd total for two equal groups, say) is
  # passed over.
  while ((anyNA(p) || any(p < out$targets - 1e-9)) && steps < max_steps) {
    n <- n + 1L
    steps <- steps + 1L
    p <- powers(n)
  }
  if (anyNA(p) || any(p < out$targets - 1e-9)) {
    out$checked <- FALSE
    out$unchecked <- labels[is.na(p) | p < out$targets - 1e-9]
    return(out)
  }
  out$shared <- n
  out$at_shared <- p
  out
}

# The shared N in words, for the plan's page and its document.
plan_shared_n_text <- function(shared) {
  if (is.null(shared)) return(NULL)
  each <- function(p) paste(sprintf("%s %.1f%%", shared$labels, 100 * p), collapse = ", ")
  own <- "This is each analysis's own power at that N, not the chance that all of them succeed in the same study."
  if (!isTRUE(shared$checked)) {
    return(sprintf("N = %s is an unchecked candidate: the power of %s at that N couldn't be worked out here, so check each analysis at the common N before using it.",
      whole(shared$largest), paste(shared$unchecked, collapse = " and ")))
  }
  if (identical(shared$shared, shared$largest)) {
    return(paste(sprintf("At N = %s, every analysis reaches its target (%s).", whole(shared$shared), each(shared$at_shared)), own))
  }
  paste(sprintf("At N = %s, not every analysis reaches its target (%s). The first N at which each one does is N = %s (%s).",
    whole(shared$largest), each(shared$at_largest), whole(shared$shared), each(shared$at_shared)), own)
}

# One analysis on its plan's page: what it found, its N, its role and
# note, and Open and Remove.
plan_item_ui <- function(e, sets = FALSE) {
  sample <- plan_entry_sample(e)
  key <- e$key
  note_id <- paste0("plan_note_", key)
  tags$li(class = paste("plan-item", if (sets) "plan-item-sets"),
    div(class = "plan-item-body",
      tags$strong(class = "plan-item-name", e$label),
      if (sets) tags$span(class = "plan-item-tag", "Largest comparable requirement"),
      if (!is.null(e$headline)) p(class = "small", e$headline)
      else if (!is.null(e$n)) p(class = "small", sprintf("Sample size from the saved result: %s.", whole(e$n))),
      p(class = "small", sample$note),
      if (nzchar(e$note %||% "")) p(class = "small plan-item-note", tags$strong("Note: "), e$note),
      div(class = "plan-item-controls",
        tags$button(type = "button", class = "btn btn-sm btn-outline-primary",
          onclick = sprintf("Shiny.setInputValue('plan_entry_open', %s, {priority: 'event'})", js_string(key)),
          `aria-label` = sprintf("Open %s", e$label), "Open"),
        tags$label(class = "small", `for` = paste0("plan_role_", key), "Role"),
        tags$select(id = paste0("plan_role_", key), class = "form-select form-select-sm plan-role",
          onchange = sprintf("Shiny.setInputValue('plan_entry_role', {key: %s, role: this.value}, {priority: 'event'})", js_string(key)),
          lapply(names(plan_roles), function(r) tags$option(value = r, selected = if (identical(e$role, r)) NA, plan_roles[[r]]))),
        tags$details(class = "plan-note-edit",
          tags$summary(class = "small", if (nzchar(e$note %||% "")) "Edit note" else "Add a note"),
          tags$label(class = "visually-hidden", `for` = note_id, sprintf("Note on %s", e$label)),
          tags$textarea(id = note_id, class = "form-control form-control-sm", rows = 2, maxlength = plan_note_max, e$note %||% ""),
          tags$button(type = "button", class = "btn btn-sm btn-outline-secondary mt-1",
            onclick = sprintf("Shiny.setInputValue('plan_entry_note', {key: %s, note: document.getElementById(%s).value}, {priority: 'event'})",
              js_string(key), js_string(note_id)), "Save note")),
        tags$button(type = "button", class = "btn btn-link btn-sm plan-remove",
          `aria-label` = sprintf("Remove %s from the plan", e$label),
          onclick = sprintf("if (confirm('Remove this analysis from your study plan?')) Shiny.setInputValue('plan_remove', %s, {priority: 'event'})", js_string(key)),
          "Remove"))),
    if (!is.null(e$n)) div(class = "plan-item-n",
      tags$span(class = "plan-item-n-value", whole(e$n)),
      tags$span(class = "plan-item-n-unit", paste(sample$unit, "needed"))))
}

# A plan's page on the Study plans page: its name and description, the
# largest comparable sample size, its analyses, and saving.
# On a plan's page: the guided whole-study plan it holds ("Plan my whole
# study"), the last whole-study simulation's result, and the way back to
# the guided screens.
plan_guided_ui <- function(record) {
  summary <- record$plan$ws_result
  ticked <- length(unlist(record$plan$ticked))
  div(class = "plan-guided result-card",
    h3(class = "h5", "The study's variables and analyses"),
    p(sprintf("Made with “Plan a whole study”: %s chosen, with the values you entered for each.",
      if (ticked == 1) "1 analysis" else sprintf("%d analyses", ticked))),
    if (is.list(summary)) p(class = "plan-guided-result", tags$strong("Last whole-study simulation: "), whole_study_summary_text(summary))
    else p(class = "small", "No whole-study simulation has been run for it yet."),
    actionButton("plan_open_guided", "Change the variables and analyses", class = "btn btn-outline-primary"))
}

# The plan page's and the study-wide document's wording on sample sizes.
plan_common_recruitment_caveat <- "The recorded sample units and design structures match. A common recruitment plan also needs the same population, eligibility, allocation and measurement schedule; the maximum alone does not establish those."
# Why a plan's analyses have no single study-wide sample size, in the
# case that applies (19 November 2026): a sample size missing, different
# units, or the same unit counted in different designs. The first
# sentence is the reason; the rest is behind an info button with
# explanations off.
plan_incomparable_text <- function(entries) {
  samples <- lapply(entries, plan_entry_sample)
  units <- unique(vapply(samples, function(x) as.character(x$unit %||% "")[1], ""))
  keys <- lapply(samples, `[[`, "compatibility_key")
  known_n <- vapply(entries, function(e) is.numeric(e$n) && length(e$n) == 1L && is.finite(e$n) && e$n > 0, logical(1))
  rest <- "Their counts are kept separate. If one sample is to serve every analysis, it needs each analysis's own requirement, with an allocation and a measurement schedule that fit every design."
  lead <- if (!all(known_n)) {
    "Some of these analyses have no sample size to compare (their goal was power or the smallest detectable effect), so there is no single study-wide sample size here."
  } else if (any(vapply(keys, function(k) !is.character(k) || !nzchar(k[1] %||% ""), logical(1)))) {
    "The sample unit of at least one of these analyses isn't known, so there is no single study-wide sample size here."
  } else if (length(units) > 1L || !nzchar(units[1])) {
    sprintf("These analyses count different things (%s), so there is no single study-wide sample size here.", paste(units[nzchar(units)], collapse = ", "))
  } else {
    sprintf("These analyses all count %s, but in different designs (for example, separate groups in one and the same people measured more than once in another), so there is no single study-wide sample size here.", units)
  }
  paste(lead, rest)
}

# Runs still going for this plan (kept from an input screen, 16 November
# 2026): each with a bar the server updates in place (kept_progress) and
# a Stop button.
plan_running_ui <- function(runs) {
  if (!length(runs)) return(NULL)
  div(class = "plan-running result-card",
    h3(class = "h5", "Still running"),
    p(class = "small", "Each is added to this plan when it finishes. Keep this browser tab open: closing it stops them."),
    tags$ul(class = "plan-running-list", lapply(runs, function(r) {
      tags$li(class = "plan-running-item",
        tags$strong(r$label),
        tags$progress(id = paste0("kept-bar-", r$id), class = "kept-bar", max = "100", style = "width: 100%; height: 1rem;",
          `aria-label` = sprintf("Progress of %s, estimated", r$label)),
        p(id = paste0("kept-text-", r$id), class = "small mb-1", progress_text(0, r$usual)),
        tags$button(type = "button", class = "btn btn-sm btn-outline-danger",
          onclick = sprintf("Shiny.setInputValue('kept_stop', %s, {priority: 'event'})", js_string(r$id)),
          `aria-label` = sprintf("Stop %s", r$label), "Stop"))
    })))
}

plan_page_ui <- function(plan, plans_n = 1L, running = list(), shared = NULL) {
  entries <- plan$entries
  k <- length(entries)
  largest <- plan_largest_entry(entries)
  esc <- function(x) htmltools::htmlEscape(x)
  saveable <- plan_has_content(plan)
  tagList(
    actionLink("plans_back", "← All study plans", class = "btn btn-link plans-back"),
    if (plan_is_replication(plan)) p(class = "card-eyebrow", "Study plan \u00b7 Replication"),
    # Delete is a small red button beside the title (19 November 2026),
    # not a link at the foot of the page.
    div(class = "plan-header",
      h2(class = "plan-title", plan$name),
      plan_delete_button(plan, input = "plan_delete", class = "btn btn-sm btn-outline-danger plan-delete-btn", label = "Delete plan")),
    tags$details(class = "plan-rename",
      tags$summary(class = "small", "Rename"),
      textInput("plan_name", "Name of this plan", value = plan$name, width = "100%"),
      actionButton("plan_name_save", "Save name", class = "btn btn-sm btn-outline-secondary")),
    # Kept as soon as the box is left, like every other box (P-10); the
    # plan's id goes with the text, so it can only reach this plan.
    # Folded until it has text, so the plan's work starts higher up the
    # page (18 November 2026).
    tags$details(class = "plan-description-fold", open = if (nzchar(plan$description %||% "")) NA,
      tags$summary(class = "small", "About this study (optional)"),
      div(class = "plan-description form-field",
      tags$label(class = "form-label visually-hidden", `for` = "plan_description", "About this study (optional)"),
      tags$textarea(id = "plan_description", class = "form-control", rows = 2, maxlength = plan_description_max,
        placeholder = "For example the question, the population and the design.",
        onchange = sprintf("Shiny.setInputValue('plan_description_edit', {id: %s, text: this.value}, {priority: 'event'})", js_string(plan$id)),
        plan$description %||% ""))),
    # Its own output (filled by the server), so that saving or copying a
    # link doesn't redraw the page under the share button.
    p(class = "plan-status-line", uiOutput("plan_status", inline = TRUE)),
    if (!plan_is_replication(plan)) plan_settings_ui(plan),
    if (is.list(plan$guided)) plan_guided_ui(plan$guided),
    plan_running_ui(running),
    if (k == 0 && !length(running) && !is.list(plan$guided) && !plan_is_replication(plan)) div(class = "plan-empty result-card",
      p(tags$strong("This plan has no analyses yet.")),
      tags$ol(
        tags$li("Press “Help me choose an analysis”, or “I know my analysis” to search the list, and calculate its sample size."),
        tags$li("Under the result, press “Add this to my study plan”."),
        tags$li("Do the same for every analysis your conclusions rest on, then save the plan."))),
    if (k > 0) div(class = "plan-overview",
      h3(class = "h5", "Overview"),
      p(class = "plan-role-counts", plan_role_counts_text(entries))),
    if (!is.null(largest)) div(class = "result-hero plan-hero",
      div(class = "result-figure",
        tags$span(class = "result-figure-value", whole(largest$n)),
        tags$span(class = "result-figure-label", paste("largest requirement in", plan_entry_sample(largest)$unit)),
        tags$span(class = "result-figure-sub", if (k == 1) "from your one analysis so far" else sprintf("the largest of your %d analyses", k))),
      p(class = "plan-hero-text", HTML(sprintf(
        "The largest comparable requirement is <strong>N = %s</strong>, for %s. %s%s",
        whole(largest$n), esc(largest$label), if (is.null(shared)) "" else paste0(esc(plan_shared_n_text(shared)), " "),
        esc(plan_common_recruitment_caveat))))),
    if (k > 0) tags$ol(class = "study-plan-list",
      lapply(entries, function(e) plan_item_ui(e, sets = !is.null(largest) && identical(e$key, largest$key)))),
    if (k > 1 && is.null(largest)) div(class = "plan-note", rep_note(plan_incomparable_text(entries), keep = TRUE)),
    if (joint_power_offered(entries)) joint_power_ui(entries)
    else if (joint_power_needs_student(entries)) div(class = "study-plan-joint plan-note", rep_note(keep = TRUE,
      "Each analysis has the power its card shows. The chance that all of them are significant in the same study is calculated for Student's t-test only (PUMP's test), and these analyses use Welch's: choose Student's test on each card to see it. If your conclusion needs every one of them, say so in your plan and consider a higher target power for each."))
    else if (k >= 2) div(class = "study-plan-joint plan-note", rep_note(keep = TRUE,
      "The chance that all of these analyses are significant in the same study is lower than each one's power, and Powerkit doesn't calculate it for these designs yet. Each analysis has the power its card shows. If your conclusion needs every one of them, say so in your plan and consider a higher target power for each.")),
    # Two groups (19 November 2026), so the buttons that add to the plan
    # and those that keep it are told apart, as the replication planner's
    # routes are.
    div(class = "plan-actions",
      if (!plan_is_replication(plan)) div(class = "plan-action-group plan-action-add",
        h3(class = "h6 plan-action-title", "Add an analysis"),
        div(class = "nav-buttons",
          actionButton("plan_more", "Help me choose an analysis", class = if (k) "btn btn-outline-primary" else "btn btn-primary"),
          actionButton("plan_more_known", "I know my analysis", class = "btn btn-outline-primary"))),
      if (saveable || k || plan_is_replication(plan)) div(class = "plan-action-group plan-action-keep",
        h3(class = "h6 plan-action-title", "Keep or share this plan"),
        div(class = "nav-buttons",
          if (saveable) download_button("download_study_plan", "Save plan", class = "btn btn-primary"),
          if (saveable) share_link_ui("study_plan"),
          if (k && !plan_is_replication(plan)) document_menu("plan_document", "plan_download_docx", "plan_download_md", "Study plan report", "the study plan report"),
          if (k || plan_is_replication(plan)) download_button("download_plan_bundle", "Download plan and files (.zip)", class = "btn btn-outline-primary")),
        if (saveable) rep_note("Save plan keeps every analysis, with this plan's name, description, roles and notes, in one file: open it on the Study plans page or the start screen, on any computer. Share, at the top of the page, puts the same inside a link. The study plan report is the study-wide document (every analysis, a Registered Report study design table and the references) to print or edit. The ZIP adds each analysis's own reports and R scripts. Open it in Powerkit to return to the whole plan.")))
  )
}

# The plan's settings for every analysis (queue item 29): the significance
# level and target power each analysis added from this plan starts with.
# Kept as soon as one is chosen; the plan's id goes with the choice, so it
# can only reach this plan (as the description box does).
plan_settings_ui <- function(plan) {
  s <- plan_settings_clean(plan$settings) %||% list()
  choose <- function(field, label, choices, help) {
    id <- paste0("plan_setting_", field)
    current <- s[[field]] %||% ""
    if (nzchar(current) && !current %in% choices) choices <- c(stats::setNames(current, current), choices)
    help_id <- paste0(id, "_help")
    # The help follows the explanations switch, as the replication
    # planner's does (19 November 2026): under the box with explanations
    # on, behind an info button beside the label with them off.
    div(class = "form-field has-rep-field-more",
      tags$label(class = "form-label control-label", `for` = id, label),
      explanation_ui(paste0(id, "_info"), label, class = "rep-field-more", p(class = "small mb-1", help)),
      tags$select(id = id, class = "form-select", `aria-describedby` = help_id,
        onchange = sprintf("Shiny.setInputValue('plan_settings_edit', {id: %s, field: %s, value: this.value}, {priority: 'event'})",
          js_string(plan$id), js_string(field)),
        lapply(seq_along(choices), function(k) tags$option(value = choices[[k]], selected = if (identical(unname(choices[[k]]), current)) NA, names(choices)[k]))),
      p(class = "small text-muted mb-0 rep-field-help", id = help_id, help))
  }
  tags$fieldset(class = "plan-settings form-group-box",
    tags$legend(class = "h6", "Settings for every analysis in this plan"),
    rep_note("Each analysis you add from this plan starts with these, so you enter them once. You can still change them on an analysis's card."),
    div(class = "row g-3",
      div(class = "col-sm-6", choose("alpha", "Significance level",
        c("Choose on each card" = "", "0.05, the usual level" = "0.05", "0.01" = "0.01", "0.005" = "0.005"),
        "The level for the whole set of tests, before any correction: each analysis's question \u201cHow many tests does your conclusion rest on?\u201d adjusts it for several tests.")),
      div(class = "col-sm-6", choose("power", "Target power",
        c("Choose on each card" = "", "80%" = "0.8", "90%" = "0.9", "95%" = "0.95"),
        "For analyses planned for a sample size."))))
}
