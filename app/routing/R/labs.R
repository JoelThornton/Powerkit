# Labs (experimental): optional tools kept apart from the main route.
#
# The first tool is "Pre-replication notes": the three questions of
# Karhulahti, Martončik and Adamkovič (2025, refs.bib key
# Karhulahti2025_prereplication), answered in the user's own words. Nothing
# is scored, required or sent to the server; the notes are kept in the
# browser tab (sessionStorage) so a reload doesn't lose them. The one number
# shown (the original study's smallest detectable effect) comes from the
# engine's sensitivity, as in the main app.

# Called "Labs (experimental)" until 16 November 2026: most of these are
# solid, and the whole app already says it is a prototype.
labs_tab_title <- "Tools"

# The tools on Labs' first screen; each opens on its own (22 October 2026),
# so that more can be added.
labs_tools <- list(
  list(id = "map", title = "Methods map",
       text = "Every analysis Powerkit knows about, arranged by the question a study asks, with which ones Powerkit calculates. Move around it and open any analysis's page.",
       purpose = "For finding your way among designs: what each analysis is and what it is next to.",
       sure = "Drawn from powerkit's design finder. It shows where each question leads, not which analysis is right for your study."),
  list(id = "picture", title = "Power visualiser",
       text = "For seven common tests (t-tests, ANOVA, two proportions, a correlation, chi-square and a regression's R-squared): move the sample size and the effect, choose alpha, and see the two distributions behind power, with power, its complement and the smallest effect that would be significant.",
       purpose = "For learning what power means, not for planning a study.",
       sure = "Power from pwr through powerkit's engine, and the curves from R's t, F, chi-square and normal distributions. Not part of powerkit's validation."),
  list(id = "variation", title = "1,000 studies",
       text = "Repeat a two-group study 1,000 times. See how p-values and effect estimates vary, and how looking only at significant results can exaggerate the effect.",
       purpose = "For learning how results vary from study to study, and how looking only at significant results exaggerates effects.",
       sure = "Simulated by powerkit's engine (R's t.test() and effectsize's cohens_d()). Not part of powerkit's validation."),
  list(id = "bayes", title = "Bayesian planning",
       text = "For a Bayes factor t-test: choose the prior the Bayes factor will use and, separately, what you believe about the effect, and see how often a study of the size you set would give evidence at the threshold for an effect, evidence at the threshold for none, or neither.",
       purpose = "For seeing a Bayes factor t-test's priors and outcomes in detail, and for planning a sequential design that checks the evidence as the data come in. For a fixed sample, the Bayes factor versions of the t-test cards give the same numbers with a write-up and a script.",
       sure = "Every number comes from the R package bfpwr (Pawel and Held) through powerkit's engine, as on the main cards. Not part of powerkit's validation."),
  list(id = "published", title = "Effect size converter",
       text = "Enter an effect as a paper reported it (for example t(58) = 2.5, an F or an odds ratio) and see it as the effect size a power analysis uses, with a safeguard value that allows for published effects being too large.",
       purpose = "For turning a published result into the effect size a power analysis uses. The t-test and correlation cards do the same under “Is your effect size published in another form?”, and the ANOVA screens take a published F.",
       sure = "Conversions and safeguard values from powerkit's engine (psych and effectsize), the same code the cards use. Not part of powerkit's validation.")
)

# The top of every Labs tool: the way back, the tool's name, and one notice
# in the same pattern for every tool: what it is for and how far it is
# checked.
labs_tool_head <- function(id) {
  tool <- Filter(function(t) identical(t$id, id), labs_tools)[[1]]
  tagList(
    tags$button(type = "button", class = "btn btn-link labs-back", onclick = "pkLabsOpen('')", "← All tools"),
    h2(class = "h3 labs-tool-title", tool$title),
    div(class = "labs-notice", role = "note", tool$purpose, " ", tool$sure))
}
labs_tool_sections <- list("For planning" = c("map", "bayes", "published"),
  "For learning" = c("picture", "variation"))
labs_ref_key <- "Karhulahti2025_prereplication"

# The paper's three questions, word for word (its "Pre-replication" section).
labs_questions <- list(
  goals = "What are the epistemic goals in replication and how is the original study related to them?",
  quality = "Is the chosen finding or study sufficiently high in methodological quality for replication?",
  value = "Why has replication been chosen to reach the desired epistemic goals?"
)

# Every free-text box, in the order of the screen and the notes. `label`
# is the notes document's wording (the paper's own questions); `ask` is
# the screen's plain wording, with the paper's question in its help, and
# `fold` puts a part's second box behind a fold (colleague review P-06,
# 15 November 2026: one box per part in view).
labs_fields <- list(
  list(id = "labs_finding", step = "finding", label = "The finding you want to replicate, in a sentence"),
  list(id = "labs_study", step = "finding", label = "The original study (authors, year, title or link)", fold = "The study it comes from"),
  list(id = "labs_goals", step = "goals", label = labs_questions$goals, ask = "What do you want this replication to tell you?"),
  list(id = "labs_smallest", step = "goals", label = "What is the smallest effect that would matter, for theory or in practice? (for example, the smallest benefit worth having for the people involved)",
    fold = "Another question to consider: the smallest effect that would matter"),
  list(id = "labs_quality", step = "quality", label = labs_questions$quality, ask = "Is the original study good enough to be worth replicating?"),
  list(id = "labs_improve", step = "quality", label = "What weaknesses in the original design will the replication improve?",
    fold = "Another question to consider: what the replication will do better"),
  list(id = "labs_value", step = "value", label = labs_questions$value, ask = "Why a replication, rather than another way of learning the same thing?"),
  list(id = "labs_alternatives", step = "value", label = "What else could serve the same goal (for example, a new study of an unexplored part of the theory), and why is a replication better?",
    fold = "Another question to consider: what else could serve the same goal")
)

labs_outcomes <- c(
  go = "Go ahead with a replication",
  change = "Change the plan (for example, a different design or population)",
  not_worth = "Not worth replicating"
)

# The tests the smallest-detectable-effect panel offers: the basic tests,
# by their main-route end point.
labs_tests <- c("E2", "E3", "E1", "E4", "E5", "E6")

# --- The original study's smallest detectable effect ---------------------------

# Builds the end point's spec the same way the input screen does (goal
# "smallest effect", no effect entered) and runs it on the engine.
# `n` is the number analysed in total (both groups together for two
# groups). Returns run_calculation()'s list, or list(status = "problems",
# problems) when an entry needs fixing.
labs_sde <- function(forms, ep_id, n, power = "0.8", alpha = "0.05", p1 = NULL,
                     rows = NULL, cols = NULL, run = engine_function("run_spec")) {
  fields <- unlist(lapply(form_groups(forms, ep_id, 2L, list()), `[[`, "fields"), recursive = FALSE)
  values <- list()
  for (f in fields) if (!is.null(f[["default"]] %||% f$usual)) values[[f$id]] <- as.character(f[["default"]] %||% f$usual)
  values <- labs_route_values(fields, values)
  # What the original study's own design could detect: one study's true
  # effect, so no variation between studies.
  values$het_tau <- NULL
  levels_of <- function(k) {
    k <- suppressWarnings(as.integer(k))
    if (length(k) != 1 || is.na(k) || k < 2) return("")
    paste(paste("Category", seq_len(k)), collapse = ", ")
  }
  values <- utils::modifyList(values, list(
    X_label = "Group", X_level1 = "Group 1", X_level2 = "Group 2", Y_label = "Outcome",
    X_levels = levels_of(rows), Y_levels = levels_of(cols),
    goal = "sensitivity", n = as.character(n %||% ""), power = as.character(power %||% ""),
    alpha = as.character(alpha %||% ""), p1 = as.character(p1 %||% ""), just_type = "none",
    # The input screen no longer pre-fills the direction; Labs looks at the
    # original study's test, taken as two-sided (the packages' default).
    alternative = "two_sided",
    # One test: the original study's.
    claim = "one"
  ))
  # The panel's own boxes are checked first, in their own words: the
  # input screen's messages name fields this panel doesn't show.
  own <- labs_sde_problems(ep_id, n, power, alpha, p1, rows, cols)
  if (length(own)) return(list(status = "problems", problems = own))
  problems <- form_problems(fields, values)
  if (length(problems)) return(list(status = "problems", problems = unname(problems)))
  spec <- build_spec(forms, ep_id, fields, values)
  calc <- run_calculation(spec, run = run, seed = forms$default_seed)
  calc$ep_id <- ep_id
  # An engine refusal in words, without the spec's field paths.
  if (identical(calc$status, "problems")) calc$problems <- labs_plain_problems(calc$problems)
  calc
}

# Small telescopes (Simonsohn, 2015) for the t-tests and the correlation:
# d33, the effect the original study could detect a third of the time, and
# the replication's sample size to show the effect is smaller than d33 if
# the true effect is zero. Built through the input screen's own fields,
# as labs_sde() is; the effect entered only sets the direction. Returns
# run_calculation()'s list, or NULL for a test small telescopes doesn't
# cover or an entry the panel has already refused.
labs_telescope_tests <- c("E1", "E2", "E3", "E4")

labs_telescopes <- function(forms, ep_id, n, alpha = "0.05", run = engine_function("run_spec")) {
  if (!isTRUE(ep_id %in% labs_telescope_tests)) return(NULL)
  total <- suppressWarnings(as.integer(trimws(as.character(n %||% ""))))
  if (length(total) != 1 || is.na(total) || total < 4) return(NULL)
  fields <- unlist(lapply(form_groups(forms, ep_id, 2L, list()), `[[`, "fields"), recursive = FALSE)
  values <- list()
  for (f in fields) if (!is.null(f[["default"]] %||% f$usual)) values[[f$id]] <- as.character(f[["default"]] %||% f$usual)
  values <- labs_route_values(fields, values)
  sizes <- if (identical(ep_id, "E2")) list(st_n1 = as.character(total %/% 2), st_n2 = as.character(total - total %/% 2)) else list(st_n = as.character(total))
  effect <- switch(ep_id, E3 = list(dz = "0.5"), E4 = list(r = "0.3"), list(d = "0.5"))
  values <- utils::modifyList(values, c(list(
    X_label = "Group", X_level1 = "Group 1", X_level2 = "Group 2", Y_label = "Outcome", W_label = "Second measure",
    goal = "sample_size", power = "0.8", alpha = as.character(alpha %||% ""), alternative = "two_sided",
    just_type = "prior_study", just_source = "The original study", sg_use = "telescopes", claim = "one"), effect, sizes))
  if (length(form_problems(fields, values))) return(NULL)
  spec <- build_spec(forms, ep_id, fields, values)
  calc <- run_calculation(spec, run = run, seed = forms$default_seed)
  if (!identical(calc$status, "ok")) return(NULL)
  calc
}

labs_telescope_sentence <- function(calc) {
  if (is.null(calc)) return(NULL)
  st <- calc$result$small_telescopes
  n <- calc$result$n_required$n
  sprintf(paste0("Small telescopes (Simonsohn, 2015): the original study had a one-in-three chance to detect %s = %s ",
    "(at a two-sided .05). To have 80%% power to show the effect is smaller than that, if the true effect is zero, a replication ",
    "needs %s participants in total, %s times the original sample (Simonsohn's rule of thumb is about 2.5). This fits a close ",
    "replication, and a result below %s says the original study was too small to see an effect that size, not that it was a ",
    "false positive. For a close replication, run the test the original used (for example Student's t-test or the classical F test) ",
    "so the two can be compared, and report Welch's version beside it; a redesigned replication is better planned on the card for its design."),
    st$effect_name, format(round(st$effect, 3), nsmall = 2), n, format(round(n / st$original_n, 1), nsmall = 1), st$effect_name)
}

labs_sde_problems <- function(ep_id, n, power, alpha, p1, rows, cols) {
  num <- function(x) suppressWarnings(as.numeric(trimws(as.character(x %||% ""))))
  is_whole <- function(x, min) { v <- num(x); !is.na(v) && v == round(v) && v >= min }
  out <- character()
  if (!is_whole(n, 4)) out <- c(out, "Enter the number of participants as a whole number, at least 4.")
  if (is.na(num(power)) || num(power) <= 0 || num(power) >= 1) out <- c(out, "Enter the power as a proportion between 0 and 1, for example 0.8.")
  if (is.na(num(alpha)) || num(alpha) <= 0 || num(alpha) > 0.5) out <- c(out, "Enter the significance level as a proportion, for example 0.05.")
  if (identical(ep_id, "E5") && (is.na(num(p1)) || num(p1) <= 0 || num(p1) >= 1)) out <- c(out, "Enter group 1's proportion between 0 and 1, for example 0.3.")
  if (identical(ep_id, "E6") && !(is_whole(rows, 2) && is_whole(cols, 2))) out <- c(out, "Enter each variable's number of categories as a whole number, at least 2.")
  out
}

labs_plain_problems <- function(problems) {
  problems <- sub("^This design spec has an? problems?:\\s*\\*?\\s*", "", unlist(problems))
  problems <- gsub("'goal > n'", "The number of participants", problems, fixed = TRUE)
  gsub("'[a-z_]+( > [a-z_0-9]+)+'", "One of the numbers", problems)
}

# One line for the panel and the notes.
labs_sde_sentence <- function(tree, calc, power) {
  s <- calc$result$sensitivity
  if (is.null(s$effect) || is.na(s$effect)) {
    return(sprintf("For %s, no effect could reach %s%% power at this sample size.",
      tolower(tree$endpoints[[calc$ep_id]]$plain_name), round(100 * as.numeric(power))))
  }
  sprintf("With %s analysed, the original study (%s) would detect an effect of %s or larger %s%% of the time, measured as %s, with a two-sided test at alpha = %s.",
    calc$spec$goal$n, tolower(tree$endpoints[[calc$ep_id]]$plain_name),
    format(round(abs(s$effect), 3), nsmall = 2), round(100 * as.numeric(power)), s$effect_description, calc$spec$target_test$alpha)
}

labs_provenance <- function(calc) {
  p <- calc$result$provenance
  backend <- p$backend %||% "unknown"
  version <- p$packages[[backend]] %||% "unknown"
  sprintf("Calculated by powerkit's engine with the R package %s (version %s), seed %s.",
    if (identical(backend, "stats")) "stats (base R)" else backend, version, calc$spec$options$seed %||% "none")
}

# --- The citation, from refs.bib ---------------------------------------------

labs_citation <- function(path = labs_refs_path(), key = labs_ref_key,
                          fallback = "See https://doi.org/10.15626/MP.2024.4155") {
  if (!nzchar(path) || !file.exists(path)) return(fallback)
  ns <- tryCatch(asNamespace("powerkit"), error = function(e) NULL)
  # A partly loaded engine (no bib reader) or a reading error gives the
  # fallback, never an error page.
  if (is.null(ns) || !is.function(ns$read_bib) || !is.function(ns$bib_entry_text)) return(fallback)
  tryCatch({
    entry <- ns$read_bib(path)[[key]]
    if (is.null(entry)) return(fallback)
    text <- paste(ns$bib_entry_text(entry), collapse = " ")
    gsub("\\s+", " ", gsub("[*_]{1,2}([^*_]+)[*_]{1,2}", "\\1", text))
  }, error = function(e) fallback)
}

labs_refs_path <- function() {
  installed <- system.file("citations", "refs.bib", package = "powerkit")
  if (nzchar(installed)) return(installed)
  local <- file.path(routing_root(), "..", "..", "engine", "inst", "citations", "refs.bib")
  if (file.exists(local)) local else ""
}

# --- The notes as Markdown ---------------------------------------------------------

labs_notes_heading <- function(outcome) {
  switch(outcome %||% "",
    go = "Your notes become a pre-replication section for the replication itself, to put in its preregistration or introduction.",
    change = "Your notes become a pre-replication section for the redesigned study, starting with how the design changes. The aim is to test the finding again with the best design for it, not to copy the original study.",
    not_worth = "Your notes become a short negative pre-replication report: which study, why replicating it wouldn't be informative, and what would be more useful. You can share it as a preprint, on OSF or as a commentary.",
    "The author's own notes, before replicating a finding."
  )
}

# The document for where the user landed (Karhulahti et al., 2025): a
# negative pre-replication report, shaped like the paper's appendix
# examples, when the finding is not worth replicating; otherwise a
# pre-replication section for the replication itself, under the paper's
# three assessments, which the paper says belongs inside the replication
# study. Built from the user's own answers; blank ones are left out. With
# no outcome chosen, the full notes (labs_markdown()).
labs_report <- function(answers, outcome = NULL, sde = NULL, citation = labs_citation()) {
  if (is.null(outcome) || !outcome %in% names(labs_outcomes)) return(labs_markdown(answers, outcome, sde, citation))
  a <- function(id) trimws(answers[[id]] %||% "")
  join <- function(...) { x <- c(...); x <- x[nzchar(x)]; if (length(x)) paste(x, collapse = " ") else character(0) }
  para <- function(...) { x <- join(...); if (length(x)) c(x, "") else character(0) }
  # A heading with nothing under it says so, rather than standing empty.
  answered <- function(...) { x <- para(...); if (length(x)) x else c("_(not answered)_", "") }
  # The sentence keeps its settings and source, so it can be checked in a
  # preregistration.
  sde_text <- if (is.null(sde)) "" else paste(sde$sentence, sde$provenance)
  study <- if (nzchar(a("labs_study"))) a("labs_study") else "[the original study]"
  smallest <- if (nzchar(a("labs_smallest"))) paste("The smallest effect that would matter:", a("labs_smallest")) else ""
  reference <- c("---", "", sprintf("Pre-replication as proposed by %s", citation))
  if (identical(outcome, "not_worth")) {
    lines <- c(sprintf("# Pre-replication of: %s", study), "",
      para(a("labs_finding"), a("labs_goals"), smallest),
      para(a("labs_quality"), a("labs_improve"), sde_text),
      para(a("labs_value"), a("labs_alternatives")),
      reference)
  } else {
    changed <- identical(outcome, "change")
    lines <- c(if (changed) "# Pre-replication: a redesigned replication" else "# Pre-replication", "",
      para(sprintf("**Finding:** %s", if (nzchar(a("labs_finding"))) a("labs_finding") else "[the finding]"),
        sprintf("(original study: %s)", study)),
      "## Epistemic assessment", "", answered(a("labs_goals"), smallest),
      "## Methodological assessment", "",
      if (changed && nzchar(a("labs_improve"))) c(paste("**How the design changes:**", a("labs_improve")), ""),
      if (changed && nzchar(a("labs_improve"))) para(a("labs_quality"), sde_text) else answered(a("labs_quality"), if (!changed) a("labs_improve"), sde_text),
      "## Value assessment", "", answered(a("labs_value"), a("labs_alternatives")),
      reference)
  }
  paste(lines, collapse = "\n")
}

# The file name for the document.
labs_file_stem <- function(outcome) {
  switch(outcome %||% "", not_worth = "negative-pre-replication-report", go = , change = "pre-replication", "pre-replication-notes")
}

# `answers`: named list of the free-text boxes (labs_fields ids);
# `sde`: the panel's sentence and provenance, or NULL.
labs_markdown <- function(answers, outcome = NULL, sde = NULL, citation = labs_citation(), date = Sys.Date()) {
  answer <- function(id) {
    a <- trimws(answers[[id]] %||% "")
    if (nzchar(a)) a else "_(left blank)_"
  }
  section <- function(step) {
    ids <- Filter(function(f) identical(f$step, step), labs_fields)
    unlist(lapply(ids, function(f) c(sprintf("**%s**", f$label), "", answer(f$id), "")))
  }
  c(
    "# Pre-replication notes", "",
    sprintf("_%s_", labs_notes_heading(outcome)), "",
    "## The finding", "", section("finding"),
    "## What I want to learn", "", section("goals"),
    "## The original study's quality", "", section("quality"),
    if (!is.null(sde)) c(sprintf("**The original study's smallest detectable effect.** %s %s", sde$sentence, sde$provenance), ""),
    "## Why a replication", "", section("value"),
    "## Where I landed", "",
    if (!is.null(outcome) && outcome %in% names(labs_outcomes)) labs_outcomes[[outcome]] else "_(not chosen)_", "",
    "---", "",
    sprintf("The questions are from: %s", citation), "",
    sprintf("Written with Powerkit on %s. These are the author's own notes; Powerkit does not score or judge them.", format(date, "%d %B %Y"))
  ) |> paste(collapse = "\n")
}

# --- The screen -----------------------------------------------------------------

labs_box <- function(f, rows = 3) {
  box <- div(class = "form-field", textAreaInput(f$id, f$ask %||% f$label, rows = rows, width = "100%"),
    if (!is.null(f$ask)) p(class = "small text-muted plain-only", sprintf("In Karhulahti, Martončik and Adamkovič's (2025) words: “%s”", f$label)))
  if (is.null(f$fold)) box else tags$details(class = "labs-more-question", tags$summary(class = "small", f$fold), box)
}
labs_boxes <- function(step) lapply(Filter(function(f) identical(f$step, step), labs_fields), labs_box)

labs_tool_card <- function(tool) {
  div(class = "labs-tool-card", h4(class = "h5", tool$title), p(tool$text),
    tags$button(type = "button", class = "btn btn-primary", `data-labs-tool` = tool$id,
      onclick = sprintf("pkLabsOpen('%s')", tool$id), paste("Open", tool$title)))
}

# Planning a replication is a kind of study plan (since 14 November 2026),
# so its card on Tools starts one rather than opening a tool here.
labs_replication_card <- function() {
  div(class = "labs-tool-card labs-replication-card", h4(class = "h5", "Replication planner"),
    p("Plan a replication of a published finding: decide whether it is worth replicating (the pre-replication notes), describe the original study, set the replication's sample size from what you want it to show, and get a write-up. It is kept as a replication plan, with your other study plans."),
    actionButton("rep_plan_new_labs", "Start a replication plan", class = "btn btn-primary"))
}

labs_menu_section <- function(section) {
  tools <- Filter(function(tool) tool$id %in% labs_tool_sections[[section]], labs_tools)
  cards <- lapply(tools, labs_tool_card)
  if (identical(section, "For planning")) cards <- c(list(labs_replication_card()), cards)
  tagList(h3(class = "h4 mt-4", section), div(class = "labs-menu", cards))
}

labs_ui <- function(tree) {
  div(id = "labs-notes", class = "labs",
    # First screen: the list of tools. A tool's own page starts with its
    # name, not the whole Labs header again.
    conditionalPanel("!input.labs_tool",
      h2("Tools"),
      p(class = "lead", "Tools that help you think about a study before you plan it, or learn how power works. They are not part of the main route, and nothing here is required."),
      lapply(names(labs_tool_sections), labs_menu_section)),
    conditionalPanel("input.labs_tool == 'map'",
      labs_tool_head("map"),
      map_ui(tree)),
    picture_ui(),
    study_variation_ui(),
    bayes_ui(),
    published_ui()
  )
}

# The pre-replication notes (Karhulahti, Martončik & Adamkovič, 2025), the
# first section of a replication plan (R/study-plan-replication.R; in Labs
# until 14 November 2026). Their boxes are kept in the plan.
replication_notes_ui <- function(tree) {
  test_choices <- c("Choose one" = "", stats::setNames(labs_tests,
    vapply(labs_tests, function(e) tree$endpoints[[e]]$plain_name, character(1))))
  tagList(
    p(class = "plain-only", "Before you replicate a finding, think through three questions in your own words: what you want to learn, whether the original study is strong enough to be worth it, and whether a replication is the best way to learn it. Write as much or as little as you like; nothing here is scored or required. The questions are from Karhulahti, Martončik and Adamkovič (2025): each part's help gives their own words, and the reference is at the foot of the plan."),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "1. The finding"),
      rep_note("Name the finding you want to test again, not only the study it came from. A replication can test the same finding with a better design."),
      labs_boxes("finding")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "2. What you want to learn"),
      rep_note("What the replication is meant to tell you, for theory or for practice."),
      labs_boxes("goals")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "3. The original study's quality"),
      rep_note("Was the original design strong enough for its finding to be worth attention, and what should the replication do better? Statistics alone can't answer this. Think about whether the measures and setting fit the finding, who the sample was and who it leaves out, and whether the original data and analysis can be checked."),
      labs_boxes("quality"),
      tags$details(class = "labs-sde",
        tags$summary("Optional: the smallest effect the original study could detect"),
        rep_note("Enter the original study's test and sample size. Powerkit finds the smallest effect that design would detect at the power you choose. Compare it with the smallest effect that matters, from step 2. This is one part of quality, not a verdict on it."),
        selectInput("labs_test", "The original study's test", choices = test_choices, selectize = FALSE, width = "100%"),
        textInput("labs_n", "Participants analysed in the original study (in total, all groups together)", width = "100%"),
        conditionalPanel("input.labs_test == 'E5'",
          textInput("labs_p1", "Group 1's proportion in the original study (for example 0.3)", width = "100%")),
        conditionalPanel("input.labs_test == 'E6'",
          textInput("labs_rows", "Number of categories in the first variable", width = "100%"),
          textInput("labs_cols", "Number of categories in the second variable", width = "100%")),
        # Empty, with one click for the usual levels (22 November 2026).
        shortcut_field("labs_power", "Power (the chance of detecting the effect)", c("0.8", "0.5", "0.9"), c("Use 0.8, a common choice", "0.5", "0.9")),
        p(class = "group-note", "0.8 is a common choice, not a rule; try 0.5 and 0.9 too."),
        textInput("labs_alpha", "The significance level the original study used (often 0.05)", value = "0.05", width = "100%"),
        actionButton("labs_sde_run", "Show the smallest detectable effect", class = "btn btn-primary"),
        uiOutput("labs_sde_result"))),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "4. Why a replication"),
      rep_note("Why a replication, rather than another way of reaching the same goal."),
      labs_boxes("value")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "5. Where you landed"),
      rep_note("All three are good outcomes. Deciding that a finding isn't worth replicating, before spending time and participants on it, is a useful result."),
      radioButtons("labs_outcome", NULL, choices = stats::setNames(names(labs_outcomes), unname(labs_outcomes)), selected = character(0), width = "100%")),
    uiOutput("labs_next"))
}

# Planning the replication from the notes (22 October 2026): the user's own
# words go into "Why these numbers?" on the input screen, never a
# number into a box. NULL when the notes say nothing to carry.
labs_seed_reasoning <- function(answers) {
  a <- function(id) trimws(answers[[id]] %||% "")
  parts <- c(
    if (nzchar(a("labs_finding"))) sprintf("Replicating: %s%s.", sub("[.]$", "", a("labs_finding")),
      if (nzchar(a("labs_study"))) sprintf(" (original study: %s)", a("labs_study")) else ""),
    if (nzchar(a("labs_smallest"))) sprintf("The smallest effect that would matter, from my pre-replication notes: %s", a("labs_smallest"))
  )
  if (!length(parts)) return(NULL)
  paste(parts, collapse = " ")
}

# On the main route's card and input screens while planning from the notes.
labs_return_ui <- function(on_form = FALSE, carried = FALSE) {
  div(class = "labs-return", role = "note",
    "You're planning the replication from your pre-replication notes. Your notes are kept in your replication plan. ",
    actionLink("labs_back", "Back to the notes"),
    if (on_form && carried) p(class = "small mb-0 mt-1", "Your notes' finding and smallest effect that would matter are copied into \u201cWhy these numbers?\u201d below; edit them as you like."))
}


# What comes after the notes depends on where the user landed.
labs_next_ui <- function(outcome, has_test = FALSE) {
  next_step <- tags$button(type = "button", class = "btn btn-primary",
    onclick = "var r = document.querySelector('input[name=rep_section][value=original]'); if (r) { r.click(); r.closest('.replication-workspace').scrollIntoView(); }",
    "Next: the original study")
  switch(outcome %||% "",
    go = tagList(p(labs_notes_heading("go")), next_step),
    change = tagList(p(labs_notes_heading("change")), next_step,
      p(class = "small", "For a redesigned replication, find the new design's analysis under The original study, and say what changes under How the replication differs.")),
    not_worth = tagList(p(labs_notes_heading("not_worth")),
      p(class = "small", "The planning steps aren't needed: the write-up gives your notes as a negative pre-replication report. Save the plan to keep them."),
      tags$button(type = "button", class = "btn btn-primary",
        onclick = "var r = document.querySelector('input[name=rep_section][value=writeup]'); if (r) { r.click(); r.closest('.replication-workspace').scrollIntoView(); }",
        "Next: the write-up")),
    p(class = "small", "Choose where you landed to see what comes next. The write-up includes these notes at any stage.")
  )
}

# The one way in from the main route: shown under the effect size's source
# when it is a previous study, and hidden for the rest of the tab's life
# if the user says so.
labs_signpost_ui <- function() {
  conditionalPanel("input.f_just_type == 'prior_study'",
    div(class = "labs-signpost",
      "Planning a replication? A ", actionLink("rep_plan_new_signpost", "replication plan"),
      " keeps the pre-replication notes, the goals a replication can have and a write-up with this analysis (optional). ",
      tags$button(type = "button", class = "btn btn-link btn-sm labs-hide", onclick = "pkLabsHideHint()", "Hide this")))
}

# Keeps the notes in the browser tab (sessionStorage), restores them after
# a reload, and clears them on request. Nothing is sent anywhere but the
# app's own server session.
labs_js <- "
  (function() {
    var key = 'powerkit-labs-';
    var store = function() { try { return window.sessionStorage; } catch (e) { return null; } };
    var fields = function() { return document.querySelectorAll('#labs-notes textarea, #labs-notes input[type=text], #labs-notes select'); };
    var save = function(el) { var s = store(); if (!s || !el.id) return; try { s.setItem(key + el.id, el.value); } catch (e) {} };
    $(document).on('input change', '#labs-notes textarea, #labs-notes input[type=text], #labs-notes select', function() { save(this); });
    $(document).on('shiny:connected', function() {
      var s = store();
      if (s) { try { if (s.getItem('powerkit-labs-hint-hidden')) document.body.classList.add('labs-hint-hidden'); } catch (e) {} }
      if (!s) return;
      fields().forEach(function(el) {
        var v = null; try { v = s.getItem(key + el.id); } catch (e) {}
        if (v !== null) { el.value = v; $(el).trigger('change'); }
      });
    });
    // Which Labs tool is open, kept for the tab like its fields.
    window.pkLabsOpen = function(tool) {
      var known = Array.from(document.querySelectorAll('[data-labs-tool]')).map(function(el) { return el.getAttribute('data-labs-tool'); });
      tool = known.indexOf(tool) >= 0 ? tool : '';
      Shiny.setInputValue('labs_tool', tool || '', {priority: 'event'});
      window.pkLabsTool = tool || '';
      var s = store(); if (s) { try { if (tool) s.setItem('powerkit-labs-tool', tool); else s.removeItem('powerkit-labs-tool'); } catch (e) {} }
      var top = document.getElementById('labs-notes'); if (top) top.scrollIntoView();
      // The methods map opens full screen.
      if (tool === 'map') window.pkMapWantFull = true;
      if (tool === 'map' && window.pkMapShown) setTimeout(window.pkMapShown, 100);
    };
    $(document).on('shiny:connected', function() {
      var s = store(); var t = null; if (s) { try { t = s.getItem('powerkit-labs-tool'); } catch (e) {} }
      // A shared link (?page=labs&tool=...) opens that tool.
      var linked = new URLSearchParams(window.location.search).get('tool');
      if (linked && /^[a-z]+$/.test(linked)) t = linked;
      if (t) window.pkLabsOpen(t);
    });
    // The map can only measure itself once it is on screen.
    $(document).on('shown.bs.tab shiny:conditional', function() {
      var v = document.getElementById('map-canvas');
      if (v && v.offsetParent && window.pkMapShown) window.pkMapShown();
    });
    Shiny.addCustomMessageHandler('labs_open', function(tool) { window.pkLabsOpen(tool); });
    window.pkLabsHideHint = function() {
      document.body.classList.add('labs-hint-hidden');
      var s = store(); if (s) { try { s.setItem('powerkit-labs-hint-hidden', '1'); } catch (e) {} }
    };
  })();
"

# Effect size converter (Labs, "Plan from a published result" until 0.25.1): the effect as a paper reported it,
# converted by the engine (convert_effect(): psych's t2d() for t and F into
# d or d_z, effectsize for the rest) into the
# effect size a card uses, and the safeguard effect size (safeguard_effect(),
# Perugini, Gallucci & Costantini, 2014) where the design has one. The app
# only calls the engine. The forms each kind of study takes follow the
# cards' (conversion_choices, R/forms.R).
published_designs <- list(
  independent_t = list(label = "Two separate groups compared on a score (t-test)", effect = "Cohen's d"),
  paired_t = list(label = "The same people measured twice (paired t-test)", effect = "d_z"),
  one_sample_t = list(label = "One group compared with a fixed value", effect = "Cohen's d"),
  correlation = list(label = "Two scores and how they are related (correlation)", effect = "r"),
  oneway_between = list(label = "Different groups in an ANOVA", effect = "partial eta-squared")
)

published_from_choices <- function(design) {
  d <- published_designs[[design]]
  own <- stats::setNames(list("as_is"), sprintf("%s itself", d$effect))
  from <- conversion_choices[[design]]
  labels <- conversion_labels[from]
  if (identical(design, "independent_t")) {
    labels$t <- "A pooled-variance (Student's) t statistic"
    if ("F" %in% from) labels$F <- "An F statistic equivalent to a pooled-variance t-test"
  }
  if (identical(design, "oneway_between")) labels$F <- "An F statistic, with its two degrees of freedom"
  c(own, stats::setNames(as.list(from), unname(unlist(labels))))
}

# What the tool shows, from its inputs: list(lines, problems). `convert`
# and `safeguard` are the engine's convert_effect() and safeguard_effect().
published_result <- function(values, convert, safeguard) {
  entered <- function(x) nzchar(trimws(as.character(x %||% "")))
  num <- function(x) suppressWarnings(as.numeric(trimws(as.character(x %||% ""))))
  whole <- function(x) {
    v <- num(x)
    if (!is.finite(v) || v != round(v) || abs(v) > .Machine$integer.max) NA_integer_ else as.integer(v)
  }
  design <- values$pub_design %||% ""
  from <- values$pub_from %||% "as_is"
  value <- num(values$pub_value)
  problems <- character()
  if (!design %in% names(published_designs)) {
    return(list(lines = character(), problems = "Choose the kind of study first."))
  }
  if (!from %in% unlist(published_from_choices(design))) {
    return(list(lines = character(), problems = "Choose what the paper reported for this kind of study."))
  }
  if (!is.finite(value)) problems <- c(problems, "Enter the published value as a number.")
  df <- whole(values$pub_df)
  df1 <- whole(values$pub_df1)
  if (from %in% c("t", "F") && (is.na(df) || df < 1L)) {
    message <- if (identical(design, "independent_t") && entered(values$pub_df))
      "This conversion needs the positive whole-number degrees of freedom from a pooled-variance test. For Welch's test, use a reported Cohen's d or calculate pooled Cohen's d from the group means, SDs and sample sizes."
    else "Enter its error degrees of freedom as a positive whole number (the df of t, or the second df of F)."
    problems <- c(problems, message)
  }
  if (identical(from, "F") && identical(design, "oneway_between") && (is.na(df1) || df1 < 1L)) {
    problems <- c(problems, "Enter the F statistic's first degrees of freedom (the effect's df) as a positive whole number.")
  }
  size_fields <- switch(design, independent_t = c("pub_n1", "pub_n2"), oneway_between = character(), "pub_n")
  min_size <- if (identical(design, "correlation")) 4L else 2L
  invalid_size <- vapply(size_fields, function(id) {
    x <- whole(values[[id]])
    entered(values[[id]]) && (is.na(x) || x < min_size)
  }, logical(1))
  if (any(invalid_size)) {
    label <- if (identical(design, "independent_t")) sprintf("group %s's sample size", which(invalid_size)) else "the sample size"
    problems <- c(problems, sprintf("Enter %s as a whole number of at least %s.", label, min_size))
  }
  if (length(problems)) return(list(lines = character(), problems = problems))
  # Values no study can report: a typo (15 for .15) is refused rather than
  # explained.
  if (is.finite(value)) {
    kind <- if (identical(from, "as_is")) design else from
    if (kind %in% c("correlation", "r") && abs(value) >= 1) problems <- c(problems, "A correlation must be between -1 and 1 (for example 0.15, not 15).")
    if (identical(kind, "oneway_between") && (value < 0 || value >= 1)) problems <- c(problems, "Partial eta-squared must be at least 0 and less than 1 (for example 0.06).")
    if (identical(kind, "F") && value <= 0) problems <- c(problems, "An F statistic must be more than 0.")
    if (identical(kind, "odds_ratio") && value <= 0) problems <- c(problems, "An odds ratio must be more than 0.")
  }
  n1 <- whole(values$pub_n1)
  n2 <- whole(values$pub_n2)
  if (identical(design, "independent_t") && from %in% c("t", "F") && xor(is.na(n1), is.na(n2))) {
    problems <- c(problems, "Enter both group sizes for the pooled-variance conversion.")
  }
  problems <- c(problems, published_df_problems(design, from, df, whole(values$pub_n), n1, n2))
  if (length(problems)) return(list(lines = character(), problems = problems))
  d <- published_designs[[design]]
  lines <- character()
  estimate <- value
  if (!identical(from, "as_is")) {
    # Two groups of unequal size: the group sizes, when both are given,
    # enter the conversion as well as the safeguard value.
    sized <- identical(design, "independent_t") && !is.na(n1) && !is.na(n2)
    out <- tryCatch(
      convert(from, value, design, df_error = if (from %in% c("t", "F")) df,
              n1 = if (sized) n1, n2 = if (sized) n2,
              df = if (identical(from, "F") && identical(design, "oneway_between")) df1),
      error = function(e) e)
    if (inherits(out, "error")) {
      problem <- if (inherits(out, "powerkit_error")) sub("^This design spec has an? problems?:\n\\* ", "", conditionMessage(out)) else
        "Powerkit couldn't convert this value: something went wrong in its engine. Please report this, with the values you entered."
      return(list(lines = character(), problems = problem))
    }
    estimate <- out$value
    lines <- c(lines, sprintf("Converted: %s = %s, %s.",
      d$effect, format(round(estimate, 3), nsmall = 2), conversion_package_text(out$package$name, out$function_used)))
  }
  sizes <- safeguard_sizes[[design]]
  if (is.null(sizes)) {
    lines <- c(lines, sprintf("Safeguard power isn't available for %s here. You can compare sample sizes at different plausible effects on the ANOVA card.", d$effect))
  } else {
    n <- if (identical(sizes, "n")) list(n = whole(values$pub_n)) else list(n1 = whole(values$pub_n1), n2 = whole(values$pub_n2))
    protection <- num(values$pub_protection %||% "0.8")
    if (any(vapply(n, function(x) is.na(x) || is.null(x), logical(1)))) {
      lines <- c(lines, "For a safeguard value, enter how many people the published study had.")
    } else {
      sg <- tryCatch(do.call(safeguard, c(list(estimate = estimate, template = design), n, list(protection = protection))), error = function(e) e)
      if (inherits(sg, "error") || length(sg$lower) != 1L || !is.finite(sg$lower) ||
          length(sg$conf_level) != 1L || !is.finite(sg$conf_level)) {
        lines <- c(lines, "Powerkit couldn't calculate a safeguard interval for these inputs. Check the reported effect and sample sizes.")
      } else if (sign(sg$lower) != sign(estimate) || sg$lower == 0) {
        lines <- c(lines, sprintf(paste0("Safeguard: the %d%% confidence interval includes zero, so there is no positive safeguard magnitude. ",
          "You can plan from the smallest effect that would matter."), round(100 * sg$conf_level)))
      } else {
        # The cards' own sentence (safeguard_sentence()), read as repeated
        # sampling, as Perugini, Gallucci and Costantini motivate it.
        lines <- c(lines, safeguard_sentence(list(safeguard = c(list(effect_name = d$effect, estimate = estimate,
          lower = sg$lower, conf_level = sg$conf_level, protection = sg$protection), n))))
      }
    }
  }
  lines <- c(lines, paste("Published effects tend to be larger than the true effect, because studies with larger effects are",
    "more likely to be published. A single study's estimate is also uncertain. The safeguard value allows for the",
    "second; neither number corrects for the first."))
  list(lines = lines, problems = character())
}

published_server <- function(input, output, convert = engine_function("convert_effect"), safeguard = engine_function("safeguard_effect")) {
  output$pub_from_ui <- renderUI({
    if (!(input$pub_design %||% "") %in% names(published_designs)) return(NULL)
    selectInput("pub_from", "What did the paper report?", choices = published_from_choices(input$pub_design), selectize = FALSE, width = "100%")
  })
  values <- reactive(lapply(stats::setNames(nm = c("pub_design", "pub_from", "pub_value", "pub_df1",
    "pub_df", "pub_n", "pub_n1", "pub_n2", "pub_protection")), function(id) input[[id]]))
  calculation <- eventReactive(input$pub_run, {
    snapshot <- values()
    list(values = snapshot, result = published_result(snapshot, convert, safeguard))
  })
  output$pub_result <- renderUI({
    calculated <- calculation()
    if (!identical(calculated$values, values())) {
      return(div(class = "alert alert-info mt-2", role = "status",
        "Inputs changed. Select Show the result to calculate again."))
    }
    out <- calculated$result
    if (length(out$problems)) {
      div(class = "form-problems", role = "alert", tags$ul(lapply(out$problems, tags$li)))
    } else {
      div(class = "result-panel mt-2", role = "status", lapply(out$lines, p))
    }
  })
}

# The degrees of freedom and the published study's size must agree, since
# the conversion uses one and the safeguard value the other: n = df + 1
# for one group or pairs, n1 + n2 = df + 2 for two groups and n = df + 2
# for a correlation from its t.
published_df_problems <- function(design, from, df, n, n1, n2) {
  if ((!identical(from, "t") && !(identical(from, "F") && identical(design, "independent_t"))) || is.na(df)) return(character())
  implied <- switch(design, one_sample_t = , paired_t = df + 1, correlation = df + 2, independent_t = df + 2, NA)
  given <- if (identical(design, "independent_t")) { if (is.na(n1) || is.na(n2)) NA else as.double(n1) + n2 } else n
  if (is.na(implied) || is.na(given) || implied == given) return(character())
  sprintf("The degrees of freedom (%d) mean the published study had %d %s, but you entered %d. Check both numbers: the conversion uses the degrees of freedom and the safeguard value uses the study's size.",
    df, implied, if (identical(design, "paired_t")) "pairs" else "people", given)
}

# Power visualiser (Labs, "A picture of power" until 0.25.1): the engine's power_picture() gives the curves
# and the numbers (pwr's power, base R's t densities); the app draws them.
picture_alphas <- c("0.005", "0.01", "0.05", "0.10")

picture_ui <- function() {
  conditionalPanel("input.labs_tool == 'picture'",
    labs_tool_head("picture"),
    selectInput("picture_design", "Which test?", choices = c("A two-group t-test (equal groups)" = "t",
      "A paired-samples t-test (the same people twice)" = "paired", "A one-way ANOVA (equal groups)" = "anova",
      "Two groups' proportions (equal groups)" = "two_proportions", "A correlation (Pearson's r)" = "r",
      "A chi-square test (goodness of fit or a table)" = "chisq", "A regression's R-squared (the F test)" = "regression"),
      selected = "t", selectize = FALSE, width = "100%"),
    conditionalPanel("input.picture_design == 't'",
      p("A two-group t-test with equal groups. The grey curve is the t statistic you would see if there were no effect; the blue curve is the t statistic for the effect you set. A result beyond the dashed lines is significant."),
      sliderInput("picture_n", "Total number of participants (two equal groups)", min = 10, max = 400, value = 64, step = 2, width = "100%"),
      sliderInput("picture_d", "Cohen's d in the population", min = 0, max = 1.5, value = 0.5, step = 0.05, width = "100%")),
    conditionalPanel("input.picture_design == 'paired'",
      p("A paired-samples t-test: each person measured twice (or one score per person against a fixed value). The grey curve is the t statistic if there were no effect; the blue curve is the t statistic for the effect you set. Because each person is compared with themselves, the same d needs far fewer people than with two groups."),
      sliderInput("picture_n_paired", "Number of participants", min = 5, max = 200, value = 34, step = 1, width = "100%"),
      sliderInput("picture_dz", "Cohen's d_z in the population", min = 0, max = 1.5, value = 0.5, step = 0.05, width = "100%")),
    conditionalPanel("input.picture_design == 'anova'",
      p("A one-way ANOVA with equal groups. The grey curve is the F statistic if the groups' means were all the same; the blue curve is the F statistic for the effect you set. Only large F values are significant, so there is one dashed line."),
      sliderInput("picture_k", "Number of groups", min = 2, max = 6, value = 3, step = 1, width = "100%"),
      sliderInput("picture_n_per", "Participants in each group", min = 3, max = 150, value = 52, step = 1, width = "100%"),
      sliderInput("picture_f", "Cohen's f in the population", min = 0, max = 0.8, value = 0.25, step = 0.05, width = "100%")),
    conditionalPanel("input.picture_design == 'two_proportions'",
      p("Two groups compared on a yes/no outcome, as pwr's formula treats it (Cohen's h, the arcsine approximation). The grey curve is the test statistic if the groups didn't differ; the blue curve is the test statistic for the proportions you set."),
      sliderInput("picture_n_2p", "Total number of participants (two equal groups)", min = 10, max = 600, value = 194, step = 2, width = "100%"),
      sliderInput("picture_p1", "Proportion of 'yes' in group 1", min = 0.05, max = 0.95, value = 0.4, step = 0.05, width = "100%"),
      sliderInput("picture_p2", "Proportion of 'yes' in group 2", min = 0.05, max = 0.95, value = 0.6, step = 0.05, width = "100%")),
    conditionalPanel("input.picture_design == 'r'",
      p("A correlation, tested two-sided. The curves are the correlation you would observe, on the scale of Fisher's z, as pwr's formula treats it: grey if there were no correlation, blue for the correlation you set. A result beyond the dashed lines is significant."),
      sliderInput("picture_n_r", "Number of participants", min = 10, max = 400, value = 84, step = 1, width = "100%"),
      sliderInput("picture_r", "Correlation in the population", min = 0, max = 0.8, value = 0.3, step = 0.05, width = "100%")),
    conditionalPanel("input.picture_design == 'chisq'",
      p(class = "small text-muted", "Cohen's w measures how far the observed counts depart from what no effect predicts. The degrees of freedom are the categories minus 1 for goodness of fit, or (rows - 1) × (columns - 1) for a table."),
      sliderInput("picture_n_chisq", "Number of participants", min = 10, max = 500, value = 88, step = 1, width = "100%"),
      sliderInput("picture_w", "Cohen's w in the population", min = 0, max = 0.8, value = 0.3, step = 0.05, width = "100%"),
      sliderInput("picture_df_chisq", "Degrees of freedom", min = 1, max = 8, value = 1, step = 1, width = "100%")),
    conditionalPanel("input.picture_design == 'regression'",
      p(class = "small text-muted", "The F test of whether the predictors together explain any of the outcome's variance. Cohen's f² = R² / (1 - R²)."),
      sliderInput("picture_n_reg", "Number of participants", min = 10, max = 400, value = 80, step = 1, width = "100%"),
      sliderInput("picture_r2", "R-squared in the population", min = 0, max = 0.5, value = 0.13, step = 0.01, width = "100%"),
      sliderInput("picture_u", "Number of predictors", min = 1, max = 10, value = 3, step = 1, width = "100%")),
    conditionalPanel("input.picture_design == 't' || input.picture_design == 'paired'",
      radioButtons("picture_sides", "Test", choices = c("Two-sided" = "two_sided", "One-sided (an effect in the expected direction)" = "greater"),
        selected = "two_sided", inline = TRUE)),
    radioButtons("picture_alpha", "Alpha", choices = picture_alphas, selected = "0.05", inline = TRUE),
    plotOutput("picture_plot", height = "380px"),
    uiOutput("picture_numbers"))
}

# Which test a picture is for (the first two pictures carry no `design`).
picture_design <- function(picture) picture$design %||% if (!is.null(picture$r)) "r" else "t"

# The engine's picture for the inputs on the Labs screen (`value(id,
# default)` reads one), or an error from the engine.
picture_for <- function(value, alpha) {
  num <- function(id, default) as.numeric(value(id) %||% default)
  switch(value("picture_design") %||% "t",
    r = engine_function("power_picture_r")(num("picture_n_r", 84), num("picture_r", 0.3), alpha = alpha),
    paired = engine_function("power_picture_paired")(num("picture_n_paired", 34), num("picture_dz", 0.5), alpha = alpha,
      alternative = value("picture_sides") %||% "two_sided"),
    chisq = engine_function("power_picture_chisq")(num("picture_n_chisq", 88), num("picture_w", 0.3), df = num("picture_df_chisq", 1), alpha = alpha),
    regression = engine_function("power_picture_f2")(num("picture_n_reg", 80), num("picture_r2", 0.13), u = num("picture_u", 3), alpha = alpha),
    anova = {
      k <- num("picture_k", 3)
      engine_function("power_picture_anova")(k * num("picture_n_per", 52), num("picture_f", 0.25), k = k, alpha = alpha)
    },
    two_proportions = engine_function("power_picture_2p")(num("picture_n_2p", 194), num("picture_p1", 0.4), num("picture_p2", 0.6), alpha = alpha),
    engine_function("power_picture")(num("picture_n", 64), num("picture_d", 0.5), alpha = alpha,
      alternative = value("picture_sides") %||% "two_sided"))
}

# Pictures with one critical value on the right: the F and chi-square
# tests, and one-sided t-tests.
picture_one_tail <- function(picture) {
  picture_design(picture) %in% c("anova", "chisq", "regression") || identical(picture$sides, 1)
}

# A sentence describing the picture, for screen readers.
picture_alt <- function(picture) {
  if (is.null(picture)) return("The picture of power")
  power <- sprintf("%.1f%%", 100 * picture$power)
  switch(picture_design(picture),
    r = sprintf("Two distributions of the observed correlation: power is %s for r = %s with %s participants at alpha = %s.",
      power, format(picture$r), format(picture$n), format(picture$alpha)),
    paired = sprintf("Two t distributions: power is %s for d_z = %s with %s participants at alpha = %s.",
      power, format(picture$dz), format(picture$n), format(picture$alpha)),
    anova = sprintf("Two F distributions: power is %s for f = %s with %s groups of %s at alpha = %s.",
      power, format(picture$f), format(picture$k), format(picture$n / picture$k), format(picture$alpha)),
    two_proportions = sprintf("Two distributions of the test statistic: power is %s for proportions of %s and %s with %s participants at alpha = %s.",
      power, format(picture$p1), format(picture$p2), format(picture$n), format(picture$alpha)),
    chisq = sprintf("Two chi-square distributions: power is %s for w = %s with %s participants and %s at alpha = %s.",
      power, format(picture$w), format(picture$n), count_words(picture$df, "degree of freedom", "degrees of freedom"), format(picture$alpha)),
    regression = sprintf("Two F distributions: power is %s for R-squared = %s with %s and %s participants at alpha = %s.",
      power, format(picture$r2), count_words(picture$u, "predictor", "predictors"), format(picture$n), format(picture$alpha)),
    sprintf("Two t distributions: power is %s for d = %s with %s participants at alpha = %s.",
      power, format(picture$d), format(picture$n), format(picture$alpha)))
}

# "1 degree of freedom", "3 degrees of freedom".
count_words <- function(x, one, many) paste(format(x), if (identical(as.numeric(x), 1)) one else many)

# The F and chi-square curves with one degree of freedom (the effect's)
# rise without limit at 0: that is their shape, so the chart says so.
picture_df1 <- function(picture) {
  switch(picture_design(picture), chisq = identical(as.numeric(picture$df), 1), regression = identical(as.numeric(picture$u), 1),
    anova = identical(as.numeric(picture$k), 2), FALSE)
}

# The chart's height. The F and chi-square densities can be very tall near
# 0 with one or two degrees of freedom, so the chart is cut at three times
# the blue curve's height, and picture_note() says so.
picture_top <- function(picture) {
  curves <- picture$curves
  if (picture_design(picture) %in% c("anova", "chisq", "regression")) {
    min(max(curves$null, curves$alternative), 3 * max(curves$alternative))
  } else max(curves$null, curves$alternative)
}

# What the chart can't show by itself: a curve cut off at the top, and why
# the curves rise at 0. NULL when there is nothing to say.
picture_note <- function(picture) {
  clipped <- max(picture$curves$null, picture$curves$alternative) > picture_top(picture) * 1.05
  words <- c(if (picture_df1(picture)) "With 1 degree of freedom both curves rise steeply at 0: that is the shape of these distributions, not an error.",
    if (clipped) "Near 0 the grey curve runs above the top of the chart and is cut off there. The areas that matter, beyond the dashed line, are drawn in full.")
  if (length(words)) paste(words, collapse = " ")
}

# The picture: both densities, the critical values, power shaded under the
# blue curve beyond them and alpha hatched under the grey one (so that
# where they overlap, both still read, in colour or in grey), in the
# result page's chart style. The height of a density means little to a
# reader, so it has no axis numbers.
picture_plot <- function(picture) {
  curves <- picture$curves
  design <- picture_design(picture)
  # The axis: t for the t-tests, Fisher's z for a correlation, z for two
  # proportions, F (one-sided) for the ANOVA.
  t <- switch(design, r = curves$z, two_proportions = curves$z, anova = curves$F, regression = curves$F, chisq = curves$x, curves$t)
  crit <- switch(design, r = picture$z_crit, two_proportions = picture$z_crit, anova = picture$f_crit, regression = picture$f_crit,
    chisq = picture$chi_crit, picture$t_crit)
  one_tail <- picture_one_tail(picture)
  skewed <- design %in% c("anova", "chisq", "regression")
  beyond <- if (one_tail) t >= crit else abs(t) >= crit
  blue <- chart_colours$blue
  red <- chart_colours$red
  grey <- chart_colours$grey
  power_fill <- grDevices::adjustcolor(blue, alpha.f = 0.3)
  shade <- function(y, keep, colour, density = NULL) {
    runs <- split(seq_along(t)[keep], cumsum(c(1, diff(seq_along(t)[keep]) != 1)))
    for (i in runs) graphics::polygon(c(t[i], rev(t[i])), c(y[i], rep(0, length(i))), col = colour, border = NA,
      density = density, angle = 45, lwd = 1.2)
  }
  top <- picture_top(picture)
  labels <- switch(design,
    r = c("No correlation", sprintf("r = %s", format(picture$r))),
    paired = c("No effect (central t)", sprintf("d_z = %s (noncentral t)", format(picture$dz))),
    anova = c("No effect (central F)", sprintf("f = %s (noncentral F)", format(picture$f))),
    regression = c("No effect (central F)", sprintf("R² = %s (noncentral F)", format(picture$r2))),
    chisq = c("No effect (central chi-square)", sprintf("w = %s (noncentral chi-square)", format(picture$w))),
    two_proportions = c("No difference", sprintf("%s against %s", format(picture$p1), format(picture$p2))),
    c("No effect (central t)", sprintf("d = %s (noncentral t)", format(picture$d))))
  op <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(op))
  chart_start(chart_key_rows(4), left = 1.5)
  graphics::plot(t, curves$null, type = "n", ylim = c(0, top * 1.05), axes = FALSE, ylab = "",
    xlab = switch(design, r = "Observed correlation, as Fisher's z", two_proportions = "Test statistic (z)", anova = "F statistic",
      regression = "F statistic", chisq = "Chi-square statistic", "t statistic"))
  chart_axes(y = FALSE)
  shade(curves$alternative, beyond, power_fill)
  shade(curves$null, beyond, red, density = 22)
  graphics::lines(t, curves$null, col = grey, lwd = 2.5)
  graphics::lines(t, curves$alternative, col = blue, lwd = 2.5)
  graphics::abline(v = if (one_tail) crit else c(-1, 1) * crit, lty = 2, col = chart_colours$navy)
  chart_key(legend = c(labels, "Power: the blue area", "Type I error (alpha): the red hatched area"),
    col = c(grey, blue, NA, NA), lwd = c(2.5, 2.5, NA, NA), fill = c("transparent", "transparent", power_fill, red),
    density = c(NA, NA, NA, 30), border = c("transparent", "transparent", blue, red))
}

# The numbers behind the picture, in words.
picture_numbers <- function(picture) {
  pct <- function(x) sprintf("%.1f%%", 100 * x)
  power_line <- function(what) tags$li(tags$strong("Power: "), pct(picture$power),
    sprintf(" (the blue area beyond the dashed %s), so beta, the chance of missing %s, is %s.",
      if (picture_one_tail(picture)) "line" else "lines", what, pct(picture$beta)))
  # A t-test's critical value and the words for its sides.
  t_crit_text <- function() if (identical(picture$sides, 1)) sprintf("%.3f", picture$t_crit) else sprintf("±%.3f", picture$t_crit)
  sides_text <- function() if (identical(picture$sides, 1)) "a one-sided test (an effect in the expected direction)" else "a two-sided test"
  source_line <- function(curves) p(class = "small text-muted", sprintf("Power from %s; curves from R's %s.", picture$function_used, curves))
  reaches <- function(effect) {
    if (identical(picture$sides, 1)) sprintf("An observed %s must reach this threshold in the direction you expect, shown here as positive; an expected decrease works the same way, mirrored.", effect)
    else sprintf("An observed %s reaches this threshold when its absolute value is at least this large, in either direction.", effect)
  }
  switch(picture_design(picture),
    r = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the correlation"),
        tags$li(tags$strong("Spread: "), sprintf("%.3f", picture$se), sprintf(" = 1 / √(n - 3), the standard error of Fisher's z with %s participants; it shrinks as n grows, so the curves overlap less.", format(picture$n))),
        tags$li(tags$strong("Centre of the blue curve: "), sprintf("%.3f", picture$z_r), sprintf(" = Fisher's z of r = %s, with pwr's small bias correction.", format(picture$r))),
        tags$li(tags$strong("Critical value: "), sprintf("±%.3f", picture$z_crit), sprintf(" on the z scale, from the critical t of ±%.3f with %s degrees of freedom (n - 2) at alpha = %s.", picture$t_crit, picture$df, format(picture$alpha))),
        tags$li(tags$strong("Smallest significant r: "), sprintf("%.3f", picture$r_crit),
          " = critical t / √(critical t² + n - 2). ", reaches("correlation"))),
      source_line("dnorm()")),
    paired = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the effect"),
        tags$li(tags$strong("Degrees of freedom: "), picture$df, " (n - 1)."),
        tags$li(tags$strong("Noncentrality: "), sprintf("%.3f", picture$ncp), " = d_z × √n, where the blue curve is centred."),
        tags$li(tags$strong("Critical t: "), t_crit_text(), sprintf(" for %s at alpha = %s.", sides_text(), format(picture$alpha))),
        tags$li(tags$strong("Smallest significant d_z: "), sprintf("%.3f", picture$dz_crit),
          " = critical t / √n, since the paired t is d_z × √n. ", reaches("d_z"))),
      source_line("dt()")),
    anova = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the effect"),
        tags$li(tags$strong("Degrees of freedom: "), sprintf("%s and %s", picture$df1, picture$df2),
          sprintf(" (k - 1 groups, and n - k with %s in each of %s groups).", format(picture$n / picture$k), format(picture$k))),
        tags$li(tags$strong("Noncentrality: "), sprintf("%.3f", picture$ncp), " = f² × n (all participants): the larger it is, the further right the blue curve sits."),
        tags$li(tags$strong("Critical F: "), sprintf("%.3f", picture$f_crit), sprintf(" at alpha = %s. Only large F values count, so the test has one critical value.", format(picture$alpha))),
        tags$li(tags$strong("Smallest significant f: "), sprintf("%.3f", picture$effect_crit),
          " = √(critical F × df1 / df2). Any observed f smaller than this isn't significant, whatever the true effect.")),
      source_line("df()")),
    regression = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the effect"),
        tags$li(tags$strong("Cohen's f²: "), sprintf("%.3f", picture$f2), sprintf(" = R² / (1 - R²) for R² = %s.", format(picture$r2))),
        tags$li(tags$strong("Degrees of freedom: "), sprintf("%s and %s", picture$u, picture$v),
          sprintf(" (u = %s predictors, and v = n - u - 1).", format(picture$u))),
        tags$li(tags$strong("Noncentrality: "), sprintf("%.3f", picture$ncp), " = f² × n: the larger it is, the further right the blue curve sits."),
        tags$li(tags$strong("Critical F: "), sprintf("%.3f", picture$f_crit), sprintf(" at alpha = %s. Only large F values count, so the test has one critical value.", format(picture$alpha))),
        tags$li(tags$strong("Smallest significant R²: "), sprintf("%.3f", picture$r2_crit),
          sprintf(" (f² = %.3f = critical F × u / v). Any observed R² smaller than this isn't significant, whatever the true one.", picture$effect_crit))),
      source_line("df()")),
    chisq = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the effect"),
        tags$li(tags$strong("Degrees of freedom: "), picture$df, "."),
        tags$li(tags$strong("Noncentrality: "), sprintf("%.3f", picture$ncp), " = w² × n: the larger it is, the further right the blue curve sits."),
        tags$li(tags$strong("Critical chi-square: "), sprintf("%.3f", picture$chi_crit), sprintf(" at alpha = %s. Only large values count, so the test has one critical value.", format(picture$alpha))),
        tags$li(tags$strong("Smallest significant w: "), sprintf("%.3f", picture$effect_crit),
          " = √(critical chi-square / n). Any observed w smaller than this isn't significant, whatever the true effect.")),
      source_line("dchisq()")),
    two_proportions = tagList(
      tags$ul(class = "picture-numbers",
        power_line("the difference"),
        tags$li(tags$strong("Cohen's h: "), sprintf("%.3f", picture$h), sprintf(" = 2 asin(√%s) - 2 asin(√%s): the difference between the proportions on the arcsine scale pwr uses.", format(picture$p2), format(picture$p1))),
        tags$li(tags$strong("Centre of the blue curve: "), sprintf("%.3f", picture$centre), sprintf(" = |h| × √(n per group / 2), with %s in each group.", format(picture$n / 2))),
        tags$li(tags$strong("Critical z: "), sprintf("±%.3f", picture$z_crit), sprintf(" for a two-sided test at alpha = %s.", format(picture$alpha))),
        tags$li(tags$strong("Smallest significant h: "), sprintf("%.3f", picture$h_crit),
          " = critical z × √(2 / n per group). ", reaches("Cohen's h on the arcsine scale"))),
      source_line("dnorm()")),
    tagList(
      tags$ul(class = "picture-numbers",
        power_line("the effect"),
        tags$li(tags$strong("Degrees of freedom: "), picture$df, sprintf(" (n - 2, with %s in each group).", format(picture$n / 2))),
        tags$li(tags$strong("Noncentrality: "), sprintf("%.3f", picture$ncp), " = d × √(n per group / 2), where the blue curve is centred."),
        tags$li(tags$strong("Critical t: "), t_crit_text(), sprintf(" for %s at alpha = %s.", sides_text(), format(picture$alpha))),
        tags$li(tags$strong("Smallest significant d: "), sprintf("%.3f", picture$d_crit),
          " = critical t × √(1/n1 + 1/n2) (Lakens, 2013). ", reaches("Cohen's d"))),
      source_line("dt()")))
}

published_ui <- function() {
  designs <- stats::setNames(names(published_designs), vapply(published_designs, `[[`, "", "label"))
  conditionalPanel("input.labs_tool == 'published'",
    labs_tool_head("published"),
    p("Convert a published result to an effect size. For t-tests and correlations, you can also calculate a safeguard effect from the study's sample size."),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "The published result"),
      selectInput("pub_design", "What kind of study was it?", choices = c("Choose one" = "", designs), selectize = FALSE, width = "100%"),
      uiOutput("pub_from_ui"),
      textInput("pub_value", "The published value", width = "100%"),
      conditionalPanel("input.pub_design == 'independent_t' && (input.pub_from == 't' || input.pub_from == 'F')",
        p(class = "small text-muted", "For Welch's test, use a reported pooled Cohen's d or calculate it from the group means, SDs and sample sizes. Welch's t and degrees of freedom alone do not identify pooled Cohen's d. For a pooled-variance test, enter both group sizes if the groups were unequal.")),
      conditionalPanel("input.pub_from == 'F' && input.pub_design == 'oneway_between'",
        textInput("pub_df1", "Its first degrees of freedom (df1)", width = "100%")),
      conditionalPanel("input.pub_from == 't' || input.pub_from == 'F'",
        textInput("pub_df", "Its error degrees of freedom (the second df of F, or the df of t)", width = "100%"))),
    # The safeguard value is for the t-tests and the correlation, so an
    # ANOVA isn't asked for the study's size or a protection.
    conditionalPanel("input.pub_design != 'oneway_between'",
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "The published study's size (for the safeguard value, and for converting a t or F from groups of different sizes)"),
      conditionalPanel("input.pub_design == 'independent_t'",
        textInput("pub_n1", "People in group 1 of the published study", width = "100%"),
        textInput("pub_n2", "People in group 2 of the published study", width = "100%")),
      conditionalPanel("input.pub_design == 'paired_t' || input.pub_design == 'one_sample_t' || input.pub_design == 'correlation'",
        textInput("pub_n", "People in the published study", width = "100%")),
      selectInput("pub_protection", "Protection against the estimate being too large", selectize = FALSE, width = "100%",
        choices = c("80% (the lower end of a 60% confidence interval)" = "0.8", "95% (the lower end of a 90% confidence interval)" = "0.95")))),
    actionButton("pub_run", "Show the result", class = "btn btn-primary"),
    uiOutput("pub_result"))
}

# Bayesian planning (Labs): the engine's bayes_planning() gives every chance
# (bfpwr's ptbf01(), powertbf01() and tbf01()) and the prior densities; the
# app draws them. The analysis prior and the design prior are set apart, as
# bfpwr keeps them (its vignette "using-bfpwr"), and no single power figure
# is shown: the three outcomes appear under the belief and with no effect.
bayes_types <- c("Two groups (people in each group)" = "two.sample",
  "One group against a fixed value (people)" = "one.sample",
  "Paired or repeated measures (pairs)" = "paired")
bayes_thresholds <- c("3" = "3", "6" = "6", "10" = "10", "30" = "30")
bayes_designs <- c("Once, at the sample size above (a fixed design)" = "fixed",
  "As the data come in, stopping when the evidence is strong (a sequential design)" = "sequential")
bayes_directions <- c("Either direction (two-sided)" = "two.sided",
  "A positive effect (one-sided)" = "greater", "A negative effect (one-sided)" = "less")

bayes_ui <- function() {
  conditionalPanel("input.labs_tool == 'bayes'",
    labs_tool_head("bayes"),
    p("A Bayes factor compares how well two hypotheses predict the data: an effect against no effect. A study can end three ways: evidence at the threshold for an effect, evidence at the threshold for no effect, or neither. This tool shows how often each happens, for the study size you set, in two worlds: if the effect is what you believe, and if there is no effect."),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "1. The study"),
      selectInput("bayes_type", "The design", choices = bayes_types, selectize = FALSE, width = "100%"),
      numericInput("bayes_n", "Sample size (in each group, for two groups)", value = NA, min = 3, max = 10000, step = 1, width = "100%"),
      radioButtons("bayes_alternative", "The hypothesis", choices = bayes_directions, selected = "two.sided", width = "100%")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "2. The analysis prior: what the Bayes factor will assume"),
      p(class = "group-note", "When the data are in, the Bayes factor compares no effect with a spread of possible effects: a Cauchy distribution centred on 0. Its scale says how large effects are expected to be; 0.707 is the usual default. A reader should be able to accept it, so it is chosen before the data and reported."),
      numericInput("bayes_scale", "Scale of the analysis prior (a Cauchy distribution centred on 0)", value = 0.707, min = 0.05, max = 5, step = 0.05, width = "100%")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "3. The design prior: what you believe about the effect now"),
      p(class = "group-note", "Separate from the analysis prior. This is your honest belief about the true standardised effect (Cohen's d, or d_z for pairs), with your uncertainty about it as an SD. An SD of 0 plans for exactly that effect, as most power analyses do; a larger SD averages over the effects you think plausible, which usually lowers the chances."),
      numericInput("bayes_effect", "The effect you expect", value = NA, min = -5, max = 5, step = 0.05, width = "100%"),
      numericInput("bayes_effect_sd", "How unsure you are about the effect, as an SD (0 = exactly this effect)", value = NA, min = 0, max = 5, step = 0.05, width = "100%")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "4. Your evidence threshold"),
      radioButtons("bayes_threshold", "Evidence threshold (the Bayes factor to reach)", choices = bayes_thresholds, selected = character(0), inline = TRUE),
      p(class = "group-note", "The threshold is a BF10 for an effect and a BF01 for no effect. There is no correct threshold: a higher one asks more of the data, and evidence for no effect needs larger studies than evidence for an effect."),
      numericInput("bayes_target", "Chance of reaching the threshold", value = NA, min = 0.05, max = 0.99, step = 0.05, width = "100%"),
      p(class = "group-note", "The sample size found gives evidence at the threshold for an effect with this chance. 0.8 is a common starting point, not a rule: choose the chance your study needs.")),
    tags$fieldset(class = "form-group-box", tags$legend(class = "h6", "5. When you look at the data"),
      radioButtons("bayes_design", NULL, choices = bayes_designs, selected = "fixed", width = "100%"),
      conditionalPanel("input.bayes_design == 'sequential'",
        p(class = "group-note", "A sequential design computes the Bayes factor as the data come in, and stops as soon as it is strong either way, or at the largest sample size you can afford: the sample size in section 1. Decide every setting before the data, and report them."),
        numericInput("bayes_n_min", "First look, after this many (in each group, for two groups)", value = 20, min = 3, max = 10000, step = 1, width = "100%"),
        numericInput("bayes_step", "Then look again after every", value = 1, min = 1, max = 1000, step = 1, width = "100%"),
        radioButtons("bayes_threshold_null", "Stop for no effect at a Bayes factor of at least", choices = bayes_thresholds, selected = character(0), inline = TRUE),
        p(class = "group-note", "It can differ from the threshold for an effect: a lower one for no effect stops sooner when there is none, at the cost of more misleading evidence for no effect."))),
    actionButton("bayes_run", "Show the result", class = "btn btn-primary"),
    uiOutput("bayes_result"))
}

# The engine's refusal in the words of the form: its messages name the
# argument, which is swapped for the field's label; anything else is a
# plain apology, never R's own text.
bayes_problem <- function(e) {
  if (!inherits(e, "powerkit_error")) {
    return("Powerkit couldn't work this out: something went wrong in its engine. Please report this, with the values you entered.")
  }
  labels <- c("'n'" = "The sample size", "'effect_sd' (the uncertainty about the effect)" = "How unsure you are about the effect",
    "'effect'" = "The effect you expect", "'prior_scale'" = "The scale of the analysis prior",
    "'threshold'" = "The threshold", "'target'" = "The chance to aim for",
    "'n_min' (the first look)" = "The first look", "'n_max' (the largest sample size)" = "The sample size",
    "'step' (participants between looks)" = "The number between looks",
    "'threshold_null' (the threshold for no effect)" = "The threshold for no effect")
  message <- conditionMessage(e)
  for (arg in names(labels)) message <- sub(arg, labels[[arg]], message, fixed = TRUE)
  message
}

bayes_ref_key <- "bfpwr_method"
bayes_citation <- function(path = labs_refs_path()) {
  labs_citation(path, key = bayes_ref_key, fallback = "Pawel, S., & Held, L. (2025), the R package bfpwr.")
}

# Fewer than 50 degrees of freedom: where powerkit's validation finds bfpwr's
# normal approximation a few points below simulation (conventions.md,
# "Known differences").
bayes_small <- function(plan) {
  df <- if (identical(plan$type, "two.sample")) 2 * plan$n - 2 else plan$n - 1
  df < 50
}

bayes_size_words <- function(plan) {
  if (identical(plan$type, "two.sample")) sprintf("%s in each group", format(plan$n)) else
    sprintf("%s %s", format(plan$n), if (identical(plan$type, "paired")) "pairs" else "people")
}

# The three outcomes under the belief and with no effect, as a table, with
# the misleading outcomes named.
bayes_numbers <- function(plan) {
  pct <- function(x) sprintf("%.1f%%", 100 * x)
  o <- plan$outcomes
  belief <- o[o$truth == "belief", ]
  null <- o[o$truth == "null", ]
  k <- format(plan$threshold)
  belief_words <- if (plan$effect_sd > 0) sprintf("If the effect is about %s (give or take %s)", format(plan$effect), format(plan$effect_sd)) else
    sprintf("If the effect is exactly %s", format(plan$effect))
  target <- paste0(format(100 * plan$target), "%")
  a_target <- paste(if (grepl("^(8|11|18)", target)) "an" else "a", target)
  needed <- if (is.na(plan$n_needed)) sprintf("More than 10,000 %s would be needed for %s chance of evidence at the threshold for an effect.",
      if (identical(plan$type, "two.sample")) "in each group" else "participants", a_target) else
    sprintf("For %s chance of evidence at the threshold for an effect, under your belief: %s %s.", a_target, format(plan$n_needed),
      if (identical(plan$type, "two.sample")) "in each group" else if (identical(plan$type, "paired")) "pairs" else "people")
  tagList(
    h4(class = "h5 mt-3", sprintf("With %s", bayes_size_words(plan))),
    tags$table(class = "table table-sm bayes-outcomes",
      tags$caption(sprintf("How often the study ends each way (evidence threshold: a Bayes factor of at least %s).", k)),
      tags$thead(tags$tr(tags$th(scope = "col", ""), tags$th(scope = "col", "Evidence at the threshold for an effect"),
        tags$th(scope = "col", "Evidence at the threshold for no effect"), tags$th(scope = "col", "Neither"))),
      tags$tbody(
        tags$tr(tags$th(scope = "row", belief_words), tags$td(pct(belief$for_effect)),
          tags$td(pct(belief$for_null), if (plan$effect != 0) " (misleading)"), tags$td(pct(belief$neither))),
        tags$tr(tags$th(scope = "row", "If there is no effect"), tags$td(pct(null$for_effect), " (misleading)"),
          tags$td(pct(null$for_null)), tags$td(pct(null$neither))))),
    tags$ul(class = "bayes-notes",
      tags$li(needed),
      if (plan$effect_sd > 0) tags$li(sprintf(
        "Averaged over your uncertainty like this, the %s chance of evidence at the threshold for an effect is the average power over your uncertainty: the chance it succeeds given what you believe now, rather than if one guessed effect were exactly right (O'Hagan, Stevens and Campbell, 2005, who call it assurance and define it for clinical trials).",
        pct(belief$for_effect))),
      if (!is.na(plan$largest_bf01)) tags$li(sprintf(
        "The most evidence for no effect this study can give is a Bayes factor of %.1f (when the observed effect is exactly 0)%s.",
        plan$largest_bf01, if (plan$largest_bf01 < plan$threshold) sprintf(", so it can never reach %s in favour of no effect, however true that is", k) else "")),
      tags$li("These chances are not power in the usual sense: they don't depend on a significance level, and a study can end with neither, which is a result, not a failure."),
      if (bayes_small(plan)) tags$li("With this few participants, bfpwr's calculation (which treats the effect estimate as normally distributed) gives a chance of evidence at the threshold for an effect a few points lower than simulated Bayes factors do.")),
    p(class = "small text-muted", sprintf("From %s, bfpwr version %s.", plan$function_used, plan$package$version)),
    p(class = "small text-muted", "Reference: ", bayes_citation()),
    if (plan$effect_sd > 0) p(class = "small text-muted", "Assurance: ", labs_citation(key = "OHagan2005_assurance",
      fallback = "O'Hagan, A., Stevens, J. W., & Campbell, M. J. (2005). Assurance in clinical trial design. Pharmaceutical Statistics.")))
}

# A sequential design (the engine's bayes_sequential()): how often the study
# stops each way, and how large it is when it stops, under the belief and
# with no effect, beside a single test at the largest sample size.
bayes_sequential_numbers <- function(plan) {
  pct <- function(x) sprintf("%.1f%%", 100 * x)
  o <- plan$outcomes
  belief <- o[o$truth == "belief", ]
  null <- o[o$truth == "null", ]
  unit <- if (identical(plan$type, "two.sample")) " in each group" else if (identical(plan$type, "paired")) " pairs" else ""
  size <- function(row) sprintf("%s (80%% stop by %s)", format(row$n_median), format(row$n_80))
  belief_words <- if (plan$effect_sd > 0) sprintf("If the effect is about %s (give or take %s)", format(plan$effect), format(plan$effect_sd)) else
    sprintf("If the effect is exactly %s", format(plan$effect))
  looks <- if (plan$step == 1) "after every participant" else sprintf("after every %s participants", format(plan$step))
  if (identical(plan$type, "two.sample")) looks <- paste(looks, "in each group")
  at_max_words <- function(row, truth) {
    if (is.na(row$at_max_toward_effect) || row$at_max == 0) return(NULL)
    sprintf("%s: of the %s that reach %s, %s end with a BF10 above 3, %s below 1/3, and %s in between.",
      truth, pct(row$at_max), format(plan$n_max), pct(row$at_max_toward_effect), pct(row$at_max_toward_null), pct(row$at_max_neither))
  }
  f <- plan$fixed
  mc <- max(1.96 * o$mcse_for_effect, engine_function("simulation_margin")(plan$nsim))
  tagList(
    h4(class = "h5 mt-3", sprintf("Looking from %s%s, %s, up to %s%s", format(plan$n_min), unit, looks, format(plan$n_max), unit)),
    tags$table(class = "table table-sm bayes-outcomes",
      tags$caption(sprintf("How often the study stops each way (evidence threshold: a BF10 of at least %s for an effect, a BF01 of at least %s for no effect), and its size when it stops.",
        format(plan$threshold), format(plan$threshold_null))),
      tags$thead(tags$tr(tags$th(scope = "col", ""), tags$th(scope = "col", "Stops with evidence at the threshold for an effect"),
        tags$th(scope = "col", "Stops with evidence at the threshold for no effect"), tags$th(scope = "col", "Reaches the largest size without either"),
        tags$th(scope = "col", sprintf("Size when it stops: median%s", unit)))),
      tags$tbody(
        tags$tr(tags$th(scope = "row", belief_words), tags$td(pct(belief$for_effect)),
          tags$td(pct(belief$for_null), if (plan$effect != 0) " (misleading)"), tags$td(pct(belief$at_max)), tags$td(size(belief))),
        tags$tr(tags$th(scope = "row", "If there is no effect"), tags$td(pct(null$for_effect), " (misleading)"),
          tags$td(pct(null$for_null)), tags$td(pct(null$at_max)), tags$td(size(null))))),
    tags$ul(class = "bayes-notes",
      tags$li(sprintf("Testing once at %s%s instead: evidence at the threshold for an effect %s of the time under your belief, and misleading evidence at the threshold for an effect %s of the time if there is none.",
        format(plan$n_max), unit, pct(f$for_effect[f$truth == "belief"]), pct(f$for_effect[f$truth == "null"]))),
      if (!is.null(at_max_words(belief, "Under your belief"))) tags$li(at_max_words(belief, "Under your belief"), " ",
        at_max_words(null, "With no effect")),
      tags$li("Looking more often raises the chance of misleading evidence a little, and most of it happens at the early looks, so a later first look, or a higher threshold, lowers it (Schönbrodt and Wagenmakers, 2018)."),
      tags$li(sprintf("Simulated: %s studies under your belief and %s with no effect (seed %s), each with its own true effect drawn from your design prior; each chance is within about %s points either way.",
        format(plan$nsim, big.mark = ","), format(plan$nsim, big.mark = ","), format(plan$seed), sprintf("%.1f", 100 * mc)))),
    p(class = "small text-muted", sprintf("From %s, with the Bayes factor from bfpwr version %s (tbf01()).", plan$function_used, plan$package$version)),
    p(class = "small text-muted", "References: ", bayes_sequential_citations()))
}

bayes_sequential_citations <- function(path = labs_refs_path()) {
  paste(
    labs_citation(path, key = "Schonbrodt2017_sequential",
      fallback = "Schönbrodt, F. D., Wagenmakers, E.-J., Zehetleitner, M., & Perugini, M. (2017). Psychological Methods."),
    labs_citation(path, key = "SchonbrodtWagenmakers2018_bfda",
      fallback = "Schönbrodt, F. D., & Wagenmakers, E.-J. (2018). Psychonomic Bulletin & Review."),
    bayes_citation(path)
  )
}

# The share of simulated studies that have stopped by each sample size,
# under the belief and with no effect.
bayes_stops_plot <- function(plan) {
  st <- plan$stops
  op <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(op))
  chart_start(chart_key_rows(2))
  belief <- st[st$truth == "belief", ]
  null <- st[st$truth == "null", ]
  graphics::plot(belief$n, 100 * cumsum(belief$count) / plan$nsim, type = "n", ylim = c(0, 100), xlim = range(st$n), axes = FALSE,
    xlab = if (identical(plan$type, "two.sample")) "Sample size in each group" else "Sample size",
    ylab = "Studies stopped by this size")
  chart_axes(yat = seq(0, 100, 20), ylabels = paste0(seq(0, 100, 20), "%"))
  graphics::lines(belief$n, 100 * cumsum(belief$count) / plan$nsim, type = "s", lwd = 2.5, col = chart_colours$blue)
  graphics::lines(null$n, 100 * cumsum(null$count) / plan$nsim, type = "s", lwd = 2.5, col = chart_colours$red, lty = 2)
  chart_key(lwd = 2.5, col = c(chart_colours$blue, chart_colours$red), lty = c(1, 2),
    legend = c("If your belief is right", "If there is no effect"))
}

# The two priors: the analysis prior (Cauchy) and the design prior (normal,
# or a line at the effect when there is no uncertainty). Densities, so no
# axis numbers.
bayes_priors_plot <- function(plan) {
  pr <- plan$priors
  top <- max(pr$analysis, pr$design, na.rm = TRUE) * 1.05
  op <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(op))
  chart_start(chart_key_rows(2), left = 1.5)
  graphics::plot(pr$x, pr$analysis, type = "n", ylim = c(0, top), axes = FALSE, xlab = "True standardised effect", ylab = "")
  chart_axes(y = FALSE)
  graphics::lines(pr$x, pr$analysis, lwd = 2.5, col = chart_colours$grey)
  if (plan$effect_sd > 0) graphics::lines(pr$x, pr$design, lwd = 2.5, col = chart_colours$blue) else
    graphics::abline(v = plan$effect, lwd = 2.5, col = chart_colours$blue)
  chart_key(lwd = 2.5, col = c(chart_colours$grey, chart_colours$blue),
    legend = c(sprintf("Analysis prior (Cauchy, scale %s)", format(signif(plan$prior_scale, 3))),
      if (plan$effect_sd > 0) sprintf("Design prior (normal, %s ± %s)", format(plan$effect), format(plan$effect_sd)) else
        sprintf("Design prior (exactly %s)", format(plan$effect))))
}

# The chance of strong evidence for an effect (under the belief) and for no
# effect (with none), as the sample size grows.
bayes_curves_plot <- function(plan) {
  cu <- plan$curves
  op <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(op))
  chart_start(chart_key_rows(2))
  graphics::plot(cu$n, 100 * cu$for_effect, type = "n", ylim = c(0, 100), axes = FALSE,
    xlab = if (identical(plan$type, "two.sample")) "Sample size in each group" else "Sample size",
    ylab = "Chance of evidence at the threshold")
  chart_axes(yat = seq(0, 100, 20), ylabels = paste0(seq(0, 100, 20), "%"))
  graphics::lines(cu$n, 100 * cu$for_effect, lwd = 2.5, col = chart_colours$blue)
  graphics::lines(cu$n, 100 * cu$for_null, lwd = 2.5, col = chart_colours$red, lty = 2)
  graphics::abline(v = plan$n, lty = 3, col = chart_colours$navy)
  chart_key(lwd = 2.5, col = c(chart_colours$blue, chart_colours$red), lty = c(1, 2),
    legend = c("For an effect, if your belief is right", "For no effect, if there is none"))
}

# The input screens ask how the effect is given with nothing chosen
# (28 November 2026); these tools work in the effect size itself, so they
# answer it as the engine's own effect-size inputs.
labs_route_starts <- list(effect_units = "standardised", chisq_metric = "proportion", interaction_metric = "r2_change",
  x_effects = "paths", r2_given = "r2", manova_metric = "raw", p_given = "discordant", paths_given = "paths", lr_given = "proportions")
labs_route_values <- function(fields, values) {
  ids <- vapply(fields, `[[`, "", "id")
  for (id in intersect(names(labs_route_starts), ids)) if (is.null(values[[id]])) values[[id]] <- labs_route_starts[[id]]
  values
}
