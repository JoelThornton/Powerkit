# Every screen renders from the data file, shows the prototype banner, and
# the app never calculates power itself: it builds specs and calls the
# engine (validate_spec(), run_spec() and the exports).

test_that("the banner says in plain words which designs calculate (judgement call B14)", {
  expect_match(tree$banner, "^Prototype, still being checked\\.")
  expect_match(tree$banner, "R script for the full run on your computer", fixed = TRUE)
  # No internal codes such as E1 or E10-E14.
  expect_false(grepl("E[0-9]", tree$banner))
  expect_match(as.character(prototype_banner(tree)), tree$banner, fixed = TRUE)
})

test_that("only cards that don't calculate say 'No numbers are calculated'", {
  for (id in c(unlist(forms$calculates), names(forms$simulations$endpoints))) {
    expect_no_match(as.character(card_ui(tree, id)), "No numbers are calculated", fixed = TRUE, label = id)
  }
  for (id in c("E65")) {
    expect_match(as.character(card_ui(tree, id)), "No numbers are calculated", fixed = TRUE, label = id)
  }
})

test_that("every end-point card renders, with its status and inputs", {
  for (id in names(tree$endpoints)) {
    html <- as.character(card_ui(tree, id))
    expect_match(html, htmltools::htmlEscape(tree$endpoints[[id]]$plain_name), fixed = TRUE, label = id)
    # A card that runs lists what you'll need openly; the others fold it.
    runs <- tree$endpoints[[id]]$status %in% c("runs_validated", "runs_validation_in_progress", "coming_soon")
    # A guide page (E-bayes) lists the designs that run instead.
    if (!is.null(tree$endpoints[[id]]$guide)) {
      expect_match(html, "designs Powerkit plans with a Bayes factor", fixed = TRUE, label = id)
      next
    }
    if (!is.null(tree$endpoints[[id]]$inputs)) expect_match(html, if (runs) "What you('|&#39;)ll need" else "What you would enter", label = id)
    expected <- if (isTRUE(tree$endpoints[[id]]$generic)) tree$endpoints[[id]]$card_heading %||% "Not in Powerkit yet." else switch(tree$endpoints[[id]]$status,
      runs_validated = "Checks for this analysis in general: ", runs_validation_in_progress = "What has been checked so far: ",
      coming_soon = "Coming soon.",
      not_in_powerkit = if (isTRUE(tree$endpoints[[id]]$no_ready_made_tool)) "Not in Powerkit yet." else tree$endpoints[[id]]$not_in_powerkit_heading %||% "Not in Powerkit yet: use")
    expect_match(html, expected, fixed = TRUE, label = id)
  }
})

test_that("validated cards link to the validation log", {
  html <- as.character(card_ui(tree, "E7"))
  expect_match(html, tree$links$validation_log, fixed = TRUE)
})

test_that("in-progress cards are labelled differently from validated ones", {
  # No end point is in progress at the moment, so mark one on a copy.
  staged <- tree
  staged$endpoints$E9$status <- "runs_validation_in_progress"
  in_progress <- as.character(card_ui(staged, "E9"))
  expect_match(in_progress, "Validation in progress", fixed = TRUE)
  expect_match(in_progress, "What has been checked so far: ", fixed = TRUE)
  expect_no_match(in_progress, "status-runs\"", fixed = TRUE)
  expect_no_match(as.character(card_ui(tree, "E7")), "What has been checked so far", fixed = TRUE)
})

test_that("an in-progress card says so once, and its input screen in one line", {
  staged <- tree
  staged$endpoints$E9$status <- "runs_validation_in_progress"
  card <- as.character(card_ui(staged, "E9"))
  # The facts say "Validation in progress"; the note below says how far.
  expect_identical(lengths(regmatches(card, gregexpr("Validation in progress", card, fixed = TRUE))), 1L)
  # How far the checks have got is folded under "More about this
  # analysis", not a box at the top of the card.
  expect_match(card, "(?s)<summary>More about this analysis[^<]*</summary>.*What has been checked so far: ", perl = TRUE)
  expect_no_match(card, "status-in-progress", fixed = TRUE)
  # The input screen shows the label only.
  form <- as.character(form_ui(staged, forms, "E9", form_groups(forms, "E9")))
  expect_match(form, "class=\"validation-line\"", fixed = TRUE)
  expect_no_match(form, "form-validation-info", fixed = TRUE)
  expect_no_match(form, staged$endpoints$E9$validation$note, fixed = TRUE)
})

test_that("a group's info button follows its heading instead of repeating it as a link", {
  html <- as.character(form_ui(tree, forms, "E16", form_groups(forms, "E16")))
  expect_match(html, "</legend>\\s*<details id=\"group-[0-9]+-info\" class=\"explanation-help group-more\"")
  # A choice's note is labelled as such, not with the field's label again.
  expect_match(html, "data-label=\"About this choice\"", fixed = TRUE)
  # A glossary term reads "term: meaning", with no space before the colon.
  expect_no_match(as.character(card_ui(tree, "E41")), "</dfn> :", fixed = TRUE)
})

test_that("end points with no ready-made tool say so plainly, with the two options", {
  text <- htmltools::htmlEscape(tree$no_ready_made_tool_text)
  expect_match(text, "custom simulation in R", fixed = TRUE)
  expect_match(text, "statistician", fixed = TRUE)
  # No whole card has no tool at present (E39, the last, calculates since
  # 14 November 2026), so a card that doesn't calculate is marked as one.
  t2 <- tree
  t2$endpoints$E65$no_ready_made_tool <- TRUE
  t2$endpoints$E65$card_text <- NULL
  t2$endpoints$E65$established_tools <- NULL
  t2$endpoints$E65$generic <- NULL
  html <- as.character(card_ui(t2, "E65"))
  expect_match(html, "No ready-made tool.", fixed = TRUE)
  expect_match(html, text, fixed = TRUE)
  # E32 calculates moderation and mediation of a yes/no or count outcome;
  # mediation of a categorical outcome has no tool (its moderation
  # calculates since 17 November 2026).
  e32 <- as.character(card_ui(tree, "E32"))
  expect_match(e32, htmltools::htmlEscape("Mediation of a categorical outcome (three or more unordered answers):"), fixed = TRUE)
  expect_match(e32, text, fixed = TRUE)
  # Cochran's Q calculates on its own card (E78) since 17 November 2026;
  # E26 points to it.
  e26 <- as.character(card_ui(tree, "E26"))
  expect_false(grepl(text, e26, fixed = TRUE))
  expect_match(e26, htmltools::htmlEscape("Cochran's Q, which has its own card"), fixed = TRUE)
  expect_false(grepl(text, as.character(card_ui(tree, "E78")), fixed = TRUE))
})

test_that("end points outside the five tools say so", {
  for (id in names(tree$endpoints)) {
    if (!identical(tree$endpoints[[id]]$five_tools, "not covered")) next
    expect_match(as.character(card_ui(tree, id)), "Not covered by the packages", fixed = TRUE, label = id)
  }
})

test_that("every question screen renders with a back button", {
  for (id in names(Filter(Negate(is_automatic), tree$nodes))) {
    html <- as.character(node_ui(tree, id, list()))
    expect_match(html, htmltools::htmlEscape(tree$nodes[[id]]$text), fixed = TRUE, label = id)
    expect_match(html, "&#39;back&#39;", fixed = TRUE, label = id)
  }
})

test_that("'I know my analysis' can skip the screening; the other routes can't", {
  skip <- tree$routes$skip_screening
  screening <- names(Filter(function(n) n$doc_id %in% c("S1", "S2", "S3", "S4", "O5a", "T1"), tree$nodes))
  expect_gte(length(screening), 4)
  for (id in screening) {
    known <- as.character(node_ui(tree, id, list(), list(), "known"))
    expect_match(known, "&#39;skip_screening&#39;", fixed = TRUE, label = id)
    expect_match(known, htmltools::htmlEscape(skip$label), fixed = TRUE, label = id)
    # The design finder and the guided plan need the answers to route at
    # all, so neither offers the skip.
    for (route in c("choose", "guided")) {
      expect_no_match(as.character(node_ui(tree, id, list(), list(), route)),
        "skip_screening", fixed = TRUE, label = paste(id, route))
    }
  }
  # A question that isn't screening doesn't offer it either.
  expect_no_match(as.character(node_ui(tree, "q1", list(), list(), "known")),
    "skip_screening", fixed = TRUE)
})

test_that("'I know my analysis' lists every analysis in closed family groups, with a search box", {
  all_of_them <- as.character(known_ui(tree, list(), NULL))
  for (id in names(tree$endpoints)) {
    expect_match(all_of_them, sprintf("&#39;ep:%s&#39;", id), fixed = TRUE, label = id)
  }
  # Every analysis but the safety net is in exactly one family.
  in_families <- unlist(lapply(tree$analysis_families, `[[`, "endpoints"))
  expect_false(anyDuplicated(in_families) > 0)
  expect_setequal(in_families, setdiff(names(tree$endpoints), tree$safety_net$endpoint))
  # The groups start closed, and the search box filters them.
  expect_equal(lengths(regmatches(all_of_them, gregexpr("<details class=\"known-family", all_of_them))), length(tree$analysis_families))
  expect_no_match(all_of_them, "<details[^>]* open", perl = TRUE)
  # Two columns that stand on their own, so opening a group on one side
  # never pushes the groups on the other side apart: the first half of
  # the groups on the left, in order.
  expect_equal(lengths(regmatches(all_of_them, gregexpr("class=\"known-groups-column\"", all_of_them))), 2L)
  columns <- strsplit(all_of_them, "class=\"known-groups-column\"", fixed = TRUE)[[1]][-1]
  family_ids <- vapply(tree$analysis_families, `[[`, "", "id")
  left_ids <- regmatches(columns[1], gregexpr("(?<=data-family=\")[^\"]+", columns[1], perl = TRUE))[[1]]
  expect_identical(left_ids, family_ids[seq_len(ceiling(length(family_ids) / 2))])
  expect_match(all_of_them, "id=\"known_search\"", fixed = TRUE)
  expect_match(all_of_them, "powerkitFilterAnalyses", fixed = TRUE)
  expect_no_match(all_of_them, "that fit your screening answers", fixed = TRUE)
  # Someone unsure can still answer the questions.
  expect_match(all_of_them, "&#39;route:choose&#39;", fixed = TRUE)

  # With screening answers the list is filtered, and says so.
  ctx <- list(outcome = "score", times = "once")
  filtered <- as.character(known_ui(tree, list(), ctx))
  fits <- length(endpoints_for_context(tree, ctx))
  expect_lt(fits, length(tree$endpoints))
  expect_match(filtered, sprintf("Showing the %d of %d analyses", fits, length(tree$endpoints)), fixed = TRUE)
})

test_that("the analysis list offers common starting points and labels what doesn't run yet", {
  html <- as.character(known_ui(tree, list(), NULL))
  # Every shortcut is a real analysis in one of the families, and opens its card.
  shortcuts <- unlist(tree$known_shortcuts)
  expect_true(length(shortcuts) > 0)
  expect_true(all(shortcuts %in% unlist(lapply(tree$analysis_families, `[[`, "endpoints"))))
  for (id in shortcuts) expect_match(html, sprintf("class=\"known-shortcut\" data-ep=\"%s\"", id), fixed = TRUE, label = id)
  # Status is a small label, not a run-on sentence; validated analyses have none.
  n_not <- sum(vapply(tree$endpoints[setdiff(names(tree$endpoints), tree$safety_net$endpoint)],
    function(ep) identical(ep$status, "not_in_powerkit") && is.null(ep$guide), logical(1)))
  expect_equal(lengths(regmatches(html, gregexpr("known-badge-not\">Not in Powerkit yet<", html, fixed = TRUE))), n_not)
  expect_no_match(html, "the card points to tools that do it", fixed = TRUE)
  # A live count, and a way back from no matches to the questions.
  expect_match(html, "id=\"known_count\"", fixed = TRUE)
  expect_match(html, "aria-live=\"polite\"", fixed = TRUE)
  expect_match(html, "powerkitRestoreAnalyses()", fixed = TRUE)
  # The search and open groups are remembered in the page only.
  expect_no_match(known_search_js, "localStorage|sessionStorage")
})

test_that("the skip is part of 'where you are', so Back and Forward restore it", {
  expect_true("skip_screening" %in% nav_fields)
})

test_that("undecided settings show a labelled placeholder; decided ones show the decision", {
  s <- setting_by_key(tree, "simple_effects_target")
  expect_null(s$value)
  expect_match(as.character(placeholder_ui(s)), "Undecided: for the maintainer", fixed = TRUE)
  html <- as.character(placeholder_ui(setting_by_key(tree, "observed_power")))
  expect_match(html, "Maintainer decision", fixed = TRUE)
  expect_match(html, "Warn and allow", fixed = TRUE)
})

test_that("cards show undecided settings as compact labelled placeholders, in the maintainer's view", {
  withr::local_options(powerkit.maintainer_view = TRUE)
  html <- as.character(card_ui(tree, "E7"))
  expect_match(html, "Undecided, for the maintainer", fixed = TRUE)
  expect_match(html, "Judgement call 3.1", fixed = TRUE)
  # No card outside powerkit is non-generic now (E41 calculates since 14
  # November 2026), so E65 stands in as one.
  t3 <- tree
  t3$endpoints$E65$generic <- NULL
  html_not <- as.character(card_ui(t3, "E65"))
  expect_match(html_not, "Open question 6", fixed = TRUE)
})

test_that("the public view shows no settings for the maintainer, decided or not", {
  withr::local_options(powerkit.maintainer_view = FALSE)
  for (id in names(tree$endpoints)) {
    html <- as.character(card_ui(tree, id))
    expect_false(grepl("for the maintainer|Maintainer decision|Judgement call|Open question [0-9]", html), label = id)
  }
  expect_false(grepl("for the maintainer|Maintainer decision", as.character(start_ui(tree))))
  expect_null(placeholders_at(tree, "card"))
})

test_that("the maintainer's view is asked for by the environment or the address", {
  withr::local_envvar(POWERKIT_MAINTAINER_VIEW = "")
  expect_false(maintainer_view_requested(""))
  expect_false(maintainer_view_requested("?view=public"))
  expect_true(maintainer_view_requested("?view=maintainer"))
  withr::local_envvar(POWERKIT_MAINTAINER_VIEW = "true")
  expect_true(maintainer_view_requested(""))
  # The tab is only built into the page in that view.
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, 'if (maintainer_view_requested(req$QUERY_STRING)) tabPanel("For the maintainer', fixed = TRUE)
})

test_that("deciding against the guided route hides it, with no code change", {
  expect_match(as.character(start_ui(tree)), "Plan a whole study", fixed = TRUE)
  t2 <- tree
  for (i in seq_along(t2$settings)) if (t2$settings[[i]]$key == "guided_route") t2$settings[[i]]$value <- "no"
  expect_false(grepl("Plan a whole study", as.character(start_ui(t2)), fixed = TRUE))
})

test_that("the plan screen offers the experimental whole-study simulation only where it applies, and shows no numbers before any calculation", {
  answers <- list(x = "cond2", outcome = "score", mediators = "one", moderator = "score", covariate = "baseline")
  html <- as.character(guided_plan_ui(tree, answers, c("compare", "moderation", "mediation"), c("compare", "moderation", "mediation"),
    list(compare = "ANCOVA: the outcome adjusting for the baseline"), "any"))
  expect_match(html, "Simulating the whole study isn.{1,5}t available for this plan")
  expect_false(grepl("guided:simulate", html, fixed = TRUE))
  # The plan the simulation covers leads with it, and folds the separate
  # calculations below.
  covered <- list(x = "score", outcome = "score", mediators = "one", moderator = "none", covariate = "none", times = "once")
  html2 <- as.character(guided_plan_ui(tree, covered, c("compare", "mediation"), c("compare", "mediation"), list(), "all", forms = forms))
  expect_match(html2, "Your whole study in one go", fixed = TRUE)
  expect_match(html2, "guided:simulate", fixed = TRUE)
  expect_lt(regexpr("Your whole study in one go", html2, fixed = TRUE), regexpr("Or calculate each analysis on its own", html2, fixed = TRUE))
  expect_match(html, "The plan then shows the largest", fixed = TRUE)
  expect_false(grepl("N = ", html, fixed = TRUE))
  expect_false(grepl("once the engine is connected", html, fixed = TRUE))
  expect_match(html, "The effect of x on the outcome appears in", ignore.case = TRUE)
  expect_match(html, "needs an alpha correction", fixed = TRUE)
  expect_match(html, "E23", fixed = TRUE)
  expect_match(html, "E15", fixed = TRUE)
  expect_match(html, "E16", fixed = TRUE)
})

test_that("the plan opens each analysis's input screen, where Powerkit has one", {
  answers <- list(x = "cond2", outcome = "score", mediators = "one", moderator = "score", covariate = "baseline", times = "once")
  ticked <- c("compare", "moderation", "mediation")
  asks <- list(compare = "ANCOVA: the outcome adjusting for the baseline")
  html <- as.character(guided_plan_ui(tree, answers, ticked, c("compare", "mediation"), asks, "any", forms = forms))
  # ANCOVA (E23) and the condition x score interaction (E15) have input
  # screens; mediation with a two-group X (E16) doesn't yet.
  for (id in ticked) {
    ep <- resolve_analysis(tree, analysis_by_id(tree, id), answers, asks[[id]])$endpoint
    expect_identical(grepl(sprintf("gform:%s&#39;", id), html, fixed = TRUE), has_form(forms, ep), label = id)
  }
  expect_match(html, "gform:compare&#39;", fixed = TRUE)
  # Two main analyses and "any one": the claim and the number of tests go to
  # the input screen. An extra analysis, or a lone main one, stands alone.
  expect_identical(plan_form_start(list(aim = "predict"), "compare", c("compare", "mediation"), "any")[c("claim", "n_tests")],
    list(claim = "any", n_tests = 2L))
  expect_identical(plan_form_start(list(), "compare", c("compare", "mediation"), "each")$claim, "each")
  expect_null(plan_form_start(list(), "compare", c("compare", "mediation"), "each")$n_tests)
  expect_identical(plan_form_start(list(claim = "all"), "moderation", c("compare", "mediation"), "all")$claim, "one")
  expect_identical(plan_form_start(list(claim = "all"), "compare", "compare", "all")$claim, "one")
  # The input screen's back button returns to the plan.
  expect_match(as.character(form_ui(tree, forms, "E23", form_groups(forms, "E23"), from_plan = TRUE)), "Back to my plan", fixed = TRUE)
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, 'kind == "gform"', fixed = TRUE)
  expect_match(code, 'if (identical(state$came_from, "plan")) "g_plan" else "card"', fixed = TRUE)
})

test_that("the plan's combined sample size is the largest N among the main analyses, named", {
  # A score X with one mediator and a score moderator: the comparison is a
  # correlation (E4) and the moderation is E9, both with input screens.
  answers <- list(x = "score", outcome = "score", mediators = "none", moderator = "score", covariate = "none", times = "once")
  ticked <- c("compare", "moderation")
  ep <- function(id) resolve_analysis(tree, analysis_by_id(tree, id), answers)$endpoint
  expect_true(has_form(forms, ep("compare")) && has_form(forms, ep("moderation")))
  plan <- function(results, primary = ticked) as.character(guided_plan_ui(tree, answers, ticked, primary, list(), "all", forms = forms, results = results))
  one <- list(compare = list(endpoint = ep("compare"), goal = "sample_size", n = 84))
  html <- plan(one)
  expect_match(html, "Largest so far: <strong>N = 84</strong>", fixed = TRUE)
  expect_match(html, "Still to calculate: Whether the effect of X depends on the moderator", fixed = TRUE)
  expect_match(html, "Change your values", fixed = TRUE)
  both <- c(one, list(moderation = list(endpoint = ep("moderation"), goal = "sample_size", n = 1200)))
  html <- plan(both)
  expect_match(html, "Your study needs <strong>N = 1,200</strong>", fixed = TRUE)
  expect_match(html, "(Whether the effect of X depends on the moderator (X x W))", fixed = TRUE)
  expect_false(grepl("Still to calculate", html, fixed = TRUE))
  # An extra analysis doesn't count, however large its N.
  html <- plan(both, primary = "compare")
  expect_match(html, "Your study needs <strong>N = 84</strong>", fixed = TRUE)
  # Power instead of N: not counted, and the plan says why.
  html <- plan(list(compare = list(endpoint = ep("compare"), goal = "power", n = NULL)))
  expect_match(html, "calculate the sample size", fixed = TRUE)
  expect_false(grepl("<strong>N = ", html, fixed = TRUE))
  # A result for an end point the analysis no longer leads to is ignored.
  html <- plan(list(compare = list(endpoint = "E2", goal = "sample_size", n = 50)))
  expect_false(grepl("N = 50", html, fixed = TRUE))
  # A main analysis powerkit can't calculate is named as one to work out elsewhere.
  # (Mediation within people, E41.)
  med <- list(x = "within2", outcome = "score", mediators = "one", moderator = "none", covariate = "none", times = "once")
  med_compare <- resolve_analysis(tree, analysis_by_id(tree, "compare"), med)$endpoint
  html <- as.character(guided_plan_ui(tree, med, c("compare", "mediation"), c("compare", "mediation"), list(), "each", forms = forms,
    results = list(compare = list(endpoint = med_compare, goal = "sample_size", n = 128))))
  expect_match(html, "work out their sample size elsewhere", fixed = TRUE)
  expect_match(html, "Largest so far", fixed = TRUE)
  # The calculations are kept from the input screen and restored with Back.
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "state$plan_results[[state$plan_id]] <-", fixed = TRUE)
  expect_true("plan_results" %in% nav_fields)
})

test_that("a value two analyses on the plan share is entered once and fills the other's input screen", {
  # Every shared value names a real field on each input screen it lists.
  for (v in tree$guided$shared_values) for (ep in names(v$fields)) {
    ids <- vapply(form_fields(form_groups(forms, ep)), `[[`, "", "id")
    expect_true(v$fields[[ep]] %in% ids, label = paste(v$id, ep))
  }
  # Mediation (E10) and moderated mediation (E13) share the X -> M path.
  shared <- harvest_shared(tree, "E10", list(p_X_M = "0.3", p_M_Y = "0.25", p_X_Y = "", n = "200"), "mediation")
  expect_identical(shared$p_x_m, list(value = "0.3", from = "mediation"))
  expect_null(shared$p_x_y)  # empty values aren't shared
  start <- plan_form_values(tree, "E13", own = list(p_X_M = "0.1", p_W_M = "0.2"), shared = shared)
  expect_identical(start$values$p_X_M, "0.3")   # the latest shared value wins
  expect_identical(start$values$p_W_M, "0.2")   # the analysis's own values stay
  expect_identical(start$values$p_M_Y, "0.25")
  expect_setequal(names(start$filled), c("p_x_m", "p_m_y"))
  note <- as.character(carried_note_ui(tree, start$filled))
  expect_match(note, "Filled in from your plan", fixed = TRUE)
  expect_match(note, "Path X -&gt; M", fixed = TRUE)
  expect_match(note, "from Whether X affects the outcome through the mediator(s)", fixed = TRUE)
  expect_null(carried_note_ui(tree, character()))
  # An end point that asks for none of them gets nothing.
  expect_identical(plan_form_values(tree, "E2", list(d = "0.5"), shared)$values, list(d = "0.5"))
  # On the plan: a score X and moderator, with the comparison (E4) and the
  # moderation (E9) ticked, share the correlation of X with the outcome.
  answers <- list(x = "score", outcome = "score", mediators = "none", moderator = "score", covariate = "none", times = "once")
  html <- as.character(guided_plan_ui(tree, answers, c("compare", "moderation"), "compare", list(), "each", forms = forms,
    shared = list(r_x_y = list(value = "0.3", from = "compare"))))
  expect_match(html, "Enter these once", fixed = TRUE)
  expect_match(html, "<strong>Correlation of X with the outcome</strong>", fixed = TRUE)
  expect_match(html, "0.3 (entered for The effect of X on the outcome)", fixed = TRUE)
  # The correlation of X with the moderator is asked by E9 only here.
  expect_false(grepl("Correlation of X with the moderator", html, fixed = TRUE))
  # The input screen shows the note when values were carried.
  expect_match(as.character(form_ui(tree, forms, "E13", form_groups(forms, "E13"), from_plan = TRUE, carried = carried_note_ui(tree, start$filled))),
    "Filled in from your plan", fixed = TRUE)
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "plan_form_values(tree, res$endpoint, state$plan_values[[value]], state$plan_shared)", fixed = TRUE)
  expect_true(all(c("plan_values", "plan_shared", "plan_filled") %in% nav_fields))
})

test_that("the app never computes power itself: it only calls the engine's run_spec(), validate_spec(), exports and whole-study checks", {
  files <- c(file.path(routing_dir, "app.R"), list.files(file.path(routing_dir, "R"), full.names = TRUE))
  code <- paste(unlist(lapply(files, readLines)), collapse = "\n")
  # No backend package, power formula or engine internals are called directly.
  for (pattern in c("powerkit::", "powerkit:::", "Spower::", "Superpower::", "power4mome::", "InteractionPoweR::", "power.t.test", "pwr::", "search_n(")) {
    expect_false(grepl(pattern, code, fixed = TRUE), label = pattern)
  }
  # Engine functions are taken by name through engine_function(), and only
  # these (CLAUDE.md: the app builds specs and calls the engine).
  used <- regmatches(code, gregexpr('engine_function\\("[^"]+"', code))[[1]]
  used <- unique(sub('engine_function\\("', "", sub('"$', "", used)))
  expect_setequal(used, c("validate_spec", "run_spec", "export_script", "export_citations", "export_run_script", "simulated_data", "simulated_data_available", "simulated_data_note", "power_interval", "power_picture", "power_picture_r", "power_picture_paired", "power_picture_anova", "power_picture_2p", "power_picture_chisq", "power_picture_f2", "bayes_planning", "bayes_sequential", "bayes_companion", "bayes_robustness", "replication_planning", "replication_planning_script", "replication_bucss", "replication_anova_smallest", "replication_recruitment",
    "implied_group_difference", "implied_effect_size", "write_project", "read_project", "validate_whole_study", "whole_study_parameters", "export_whole_study_script",
    "convert_effect", "safeguard_effect", "write_study_plan", "read_study_plan", "joint_power", "corrected_power", "runs_simulation", "saved_result", "spec_hash", "study_variation", "sample_structure", "analysis_requirements", "all_tests_target", "analysis_evidence", "simulation_margin"))
  # Calculations run only for the end points listed in forms.yaml.
  expect_setequal(unlist(forms$calculates), c(paste0("E", 1:9), "E18", "E19", "E20", "E21", "E23", "E24", "E25", "E26", "E27", "E28", "E34", "E36", "E37", "E48", "E49", "E50", "E51", "E52", "E53", "E54", "E55", "E56", "E57", "E31", "E29", "E47", "E22", "E15", "E59", "E60", "E61", "E64", "E66", "E46", "E79", "E80", "E44", "E43", "E69", "E70", "E32", "E30", "E35", "E71", "E72", "E58", "E73", "E45", "E76", "E39", "E77", "E78"))
})

test_that("each card lists only the closing questions that apply to it", {
  e5 <- as.character(card_ui(tree, "E5"))
  expect_no_match(e5, "how reliable your measures are", fixed = TRUE)
  expect_match(e5, "Which version of the test?", fixed = TRUE) # the z test or Fisher's exact test
  expect_match(e5, "Which directions will your statistical decision test?", fixed = TRUE)
  e6 <- as.character(card_ui(tree, "E6"))
  expect_no_match(e6, "Which version of the test?", fixed = TRUE)
  e9 <- as.character(card_ui(tree, "E9"))
  expect_match(e9, "how reliable your measures are", fixed = TRUE)
  expect_no_match(e9, "Which directions will your statistical decision test?", fixed = TRUE)
  e2 <- as.character(card_ui(tree, "E2"))
  expect_match(e2, "Student&#39;s or Welch&#39;s t-test.|Student's or Welch's t-test.")
  e7 <- as.character(card_ui(tree, "E7"))
  expect_match(e7, "All three are available for this design.", fixed = TRUE)
  expect_match(e5, "isn&#39;t available for this design yet|isn't available for this design yet")
})

test_that("every technical term in 'What you would enter' has a plain-English hint beside it", {
  jargon <- c("Cohen", "d_z", "\\bSD", "correlation", "cell", "reliab", "standardised", "Monte Carlo", "residual",
    "indirect", "contrast", "adjusted", "covariate", "R-squared", "discordant", "odds", "coefficient", "rate ratio",
    "product", "fixed effects", "variance", "ICC", "cluster", "equivalence", "RMSEA", "breakpoint", "autocorrelation",
    "prior", "mediator", "predictor", "interaction", "factor", "\\bCI\\b", "parameters", "Welch")
  for (id in names(tree$endpoints)) {
    for (input in tree$endpoints[[id]]$inputs) {
      hits <- jargon[vapply(jargon, function(j) grepl(j, input, ignore.case = TRUE, perl = TRUE), logical(1))]
      if (length(hits) == 0) next
      expect_gt(length(glossary_for(tree, input)), 0, label = paste(id, input))
    }
  }
  html <- as.character(card_ui(tree, "E26"))
  expect_match(html, "<dfn>discordant proportions</dfn>", fixed = TRUE)
})

test_that("hints explain terms and never suggest a value to choose", {
  for (g in tree$glossary) {
    expect_no_match(g$hint, "\\b(small|medium|large|typical)\\b|usually choose|we recommend|should be|default", label = g$term)
  }
})

test_that("the note on other defensible analyses is off until the maintainer turns it on", {
  covered <- names(Filter(function(e) e$status %in% c("runs_validated", "runs_validation_in_progress", "coming_soon"), tree$endpoints))
  expect_setequal(names(Filter(function(e) !is.null(e$alternatives), tree$endpoints)), covered)
  expect_null(setting_by_key(tree, "other_analyses_note")$value)
  for (id in covered) expect_no_match(as.character(card_ui(tree, id)), "Other defensible analyses exist", fixed = TRUE, label = id)
  t2 <- tree
  for (i in seq_along(t2$settings)) if (t2$settings[[i]]$key == "other_analyses_note") t2$settings[[i]]$value <- "show"
  for (id in covered) {
    html <- as.character(card_ui(t2, id))
    expect_match(html, "Other defensible analyses exist for this design (e.g.", fixed = TRUE, label = id)
    expect_match(html, "Power the analysis you plan to run.", fixed = TRUE, label = id)
  }
  expect_no_match(as.character(card_ui(t2, "E65")), "Other defensible analyses exist", fixed = TRUE)
})

test_that("the safety-net card says what to write down for a statistician, using the screening answers", {
  html <- as.character(card_ui(tree, "E-unsure"))
  expect_match(html, "What to write down for a statistician", fixed = TRUE)
  for (it in tree$safety_net$prepare$items) expect_match(html, htmltools::htmlEscape(it$label), fixed = TRUE)
  expect_match(html, "not answered yet", fixed = TRUE)
  history <- list(
    list(node = "s1", answer = "A score or scale", ctx = list()),
    list(node = "s2", answer = "Independent people", ctx = list(outcome = "score")),
    list(node = "s3", answer = "Once", ctx = list(outcome = "score")),
    list(node = "q1", answer = tree$safety_net$label, ctx = list(outcome = "score", times = "once"))
  )
  html <- as.character(card_ui(tree, "E-unsure", history = history))
  for (a in c("A score or scale", "Independent people", "Once")) expect_match(html, a, fixed = TRUE)
  expect_no_match(html, "not answered yet", fixed = TRUE)
  expect_match(html, "Where nothing fitted", fixed = TRUE)
  expect_match(html, htmltools::htmlEscape(tree$nodes$q1$text), fixed = TRUE)
})

test_that("question IDs stay in the page source but are hidden from users", {
  html <- as.character(node_ui(tree, "q1", list()))
  expect_match(html, '<div class="question-id" hidden aria-hidden="true" data-question-id="Q1">Question Q1</div>', fixed = TRUE)
  html <- as.character(node_ui(tree, "s1", list()))
  expect_match(html, 'data-question-id="S1"', fixed = TRUE)
})

test_that("answer chips are at least 44 px tall and wide (touch targets)", {
  css <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  chip <- regmatches(css, regexpr("\\.chip \\{[^}]*\\}", css))
  expect_match(chip, "min-height: 44px", fixed = TRUE)
  expect_match(chip, "min-width: 44px", fixed = TRUE)
})

test_that("hints also explain terms in standard names and backend lines, once per card", {
  # The standard name is the one the card shows ("One-way between-subjects
  # ANOVA"), so its hint is ANOVA's; "omnibus", in the longer doc_name the
  # card doesn't show, isn't explained there.
  e18 <- as.character(card_ui(tree, "E18"))
  expect_match(e18, "<dfn>ANOVA</dfn>", fixed = TRUE)
  expect_no_match(e18, "<dfn>omnibus test</dfn>", fixed = TRUE)
  e5 <- as.character(card_ui(tree, "E5"))
  expect_match(e5, "<dfn>continuity correction</dfn>", fixed = TRUE)
  # A term in both the standard name and the backend line is explained once.
  e7 <- as.character(card_ui(tree, "E7"))
  expect_equal(lengths(regmatches(e7, gregexpr("<dfn>ANOVA</dfn>", e7, fixed = TRUE))), 1)
  # "Bayes factor" isn't explained as a factor in a design.
  eb <- as.character(card_ui(tree, "E-bayes"))
  expect_no_match(eb, "<dfn>factor and levels</dfn>", fixed = TRUE)
  expect_match(eb, "<dfn>Bayes factor</dfn>", fixed = TRUE)
})

# Progress and shorter cards (22 October 2026) -------------------------------

test_that("the progress steps follow the four screens, with the current one marked", {
  expect_identical(screen_step("start"), "study")
  expect_identical(screen_step("node"), "design")
  expect_identical(screen_step("card"), "design")
  expect_identical(screen_step("g_vars"), "design")
  expect_identical(screen_step("g_plan"), "numbers")
  expect_identical(screen_step("g_sim"), "numbers")
  expect_identical(screen_step("g_sim", has_result = TRUE), "result")
  expect_identical(screen_step("g_plan", has_result = TRUE), "numbers")
  expect_identical(screen_step("form"), "numbers")
  expect_identical(screen_step("form", has_result = TRUE), "result")
  html <- as.character(progress_ui("numbers"))
  expect_match(html, 'aria-label="Progress"', fixed = TRUE)
  expect_identical(lengths(regmatches(html, gregexpr('aria-current="step"', html, fixed = TRUE))), 1L)
  expect_match(html, '<li class="current" aria-current="step">', fixed = TRUE)
  expect_identical(lengths(regmatches(html, gregexpr("(done)", html, fixed = TRUE))), 2L)
  # Steps, never a percentage.
  expect_false(grepl("%", html, fixed = TRUE))
  # Drawn apart from the screen, so a result never redraws the form.
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, 'uiOutput("progress"), uiOutput("screen")', fixed = TRUE)
})

test_that("cards list what you'll need, and fold the package and the next questions into one section", {
  html <- as.character(card_ui(tree, "E2"))
  expect_match(html, '<details class="card-more">', fixed = TRUE)
  more <- sub('.*<details class="card-more">', "", html)
  for (text in c("Backend:", "be asked next")) expect_match(more, text, fixed = TRUE)
  # What you'd enter is in view, before the fold, on a card that runs.
  expect_match(sub('<details class="card-more">.*', "", html), "card-needs", fixed = TRUE)
  expect_match(as.character(card_ui(tree, "E2", compact = TRUE)), "What you would enter", fixed = TRUE)
  # The rank-test note stays in view. The effect size's source is asked on
  # the input screen only, not listed on the card first (28 October 2026).
  before <- sub('<details class="card-more">.*', "", html)
  expect_no_match(before, "Where these numbers come from", fixed = TRUE)
  expect_match(before, "rank-test-note", fixed = TRUE)
})

test_that("app.R parses (the other tests read it as text)", {
  expect_no_error(parse(file.path(routing_dir, "app.R"), encoding = "UTF-8"))
})

test_that("each tab has its own address, so a page can be shared by link", {
  expect_identical(page_from_query("?page=labs"), labs_tab_title)
  expect_identical(page_from_query("?page=About"), "About")
  expect_identical(page_from_query("?page=updates"), "About")
  # Links from when the tab was called "What's new" still open it.
  expect_identical(page_from_query("?page=whats-new"), "About")
  expect_null(page_from_query(""))
  expect_null(page_from_query("?page=nowhere"))
  # The maintainer's tab only opens in the maintainer's view.
  withr::with_envvar(c(POWERKIT_MAINTAINER_VIEW = ""), {
    expect_null(page_from_query("?page=maintainer"))
    expect_identical(page_from_query("?view=maintainer&page=maintainer"), "For the maintainer: undecided settings")
  })
  # Every tab in app.R has an address, and back again.
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  # (A tab's value is its full name; phones show a short title.)
  for (tab in setdiff(page_slugs(), labs_tab_title)) expect_true(grepl(sprintf('tabPanel("%s"', tab), code, fixed = TRUE) ||
    grepl(sprintf('value = "%s"', tab), code, fixed = TRUE), label = tab)
  for (slug in names(page_slugs())) expect_identical(page_slug(page_slugs()[[slug]]), slug)
  expect_identical(page_slug(NULL), "plan")
  expect_match(code, "selected = page_from_query(req$QUERY_STRING)", fixed = TRUE)
  expect_match(code, "page = page_slug(input$tabs)", fixed = TRUE)
  expect_match(nav_js, "searchParams.set('page'", fixed = TRUE)
})

test_that("a link can open a card, not only a tab", {
  # ?card=E8 opens that card as the list of every analysis does.
  expect_identical(card_from_query("?card=E8", tree), "E8")
  expect_identical(card_from_query("?card=e8", tree), "E8")
  expect_null(card_from_query("?card=E999", tree))
  expect_null(card_from_query("", tree))
  # A card belongs to the plan tab; a link to another tab opens that tab.
  expect_null(card_from_query("?page=labs&card=E8", tree))
  # The address names the card while its card or input screen is open.
  expect_identical(card_in_address("card", "E8", "Plan a power analysis"), "E8")
  expect_identical(card_in_address("form", "E8", "Plan a power analysis"), "E8")
  expect_identical(card_in_address("node", "E8", "Plan a power analysis"), "")
  expect_identical(card_in_address("card", "E8", "About"), "")
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "card_from_query(isolate(session$clientData$url_search), tree)", fixed = TRUE)
  expect_match(code, "card = card_in_address(", fixed = TRUE)
  expect_match(share_link_js, "params.set('card', window.pkCard)", fixed = TRUE)
})

test_that("the top bar's share button copies a working link to the page", {
  # Inside Connect Cloud's frame the address bar can't show the page, so
  # the button builds the link from the public address.
  expect_match(as.character(share_page_ui()), public_address, fixed = TRUE)
  expect_match(share_link_js, "window.pkPageLink", fixed = TRUE)
  expect_match(share_link_js, "window.pkLabsTool", fixed = TRUE)
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "share_page_ui())", fixed = TRUE)
  # Each shared page name is one the app opens.
  for (p in c("about", "updates", "labs")) expect_false(is.null(page_from_query(paste0("?page=", p))))
  expect_true("picture" %in% vapply(labs_tools, `[[`, "", "id"))
  expect_match(labs_js, "get('tool')", fixed = TRUE)
})

test_that("the browser's Back and Forward move between powerkit's screens", {
  # Each screen or tab change is a history entry; the key tells them apart.
  expect_false(identical(nav_key("card", NULL, "E2", 7, "Plan"), nav_key("form", NULL, "E2", 7, "Plan")))
  expect_false(identical(nav_key("node", "q1", NULL, 1, "Plan"), nav_key("node", "q2", NULL, 2, "Plan")))
  expect_false(identical(nav_key("form", NULL, "E2", 7, "Plan"), nav_key("form", NULL, "E2", 7, "About")))
  expect_identical(nav_key("card", NULL, "E2", 7, "Plan"), nav_key("card", NULL, "E2", 7, "Plan"))
  # What an entry restores includes where you are and what you typed, not a calculation.
  expect_true(all(c("screen", "node", "history", "endpoint", "form_values", "ctx") %in% nav_fields))
  expect_false(any(c("calc", "long_spec") %in% nav_fields))
  expect_match(nav_js, "history.pushState", fixed = TRUE)
  expect_match(nav_js, "popstate", fixed = TRUE)
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, "observeEvent(input$pk_nav_to,", fixed = TRUE)
  expect_match(code, "tags$script(HTML(nav_js))", fixed = TRUE)
})

test_that("the analysis list names each analysis without internal codes or PROCESS numbers", {
  withr::local_options(powerkit.maintainer_view = FALSE)
  html <- as.character(known_ui(tree))
  expect_no_match(html, "\\(E[0-9]+\\)")
  expect_no_match(html, "PROCESS model", fixed = TRUE)
  expect_match(html, "Simple mediation", fixed = TRUE)
  # Equivalence is named as what powerkit does, not as tests it doesn't.
  expect_no_match(html, "minimum-effect test", fixed = TRUE)
  withr::local_options(powerkit.maintainer_view = TRUE)
  expect_match(as.character(known_ui(tree)), "Simple mediation (E10)", fixed = TRUE)
})

test_that("the methods paragraph names mediation models without PROCESS numbers", {
  for (ep in c("E10", "E11", "E12", "E13", "E14", "E40")) {
    expect_no_match(forms$forms[[ep]]$methods_name, "PROCESS", fixed = TRUE, info = ep)
  }
})

test_that("turning explanations off swaps in the technical names and hides the hints, and explanations stay on by default", {
  card <- as.character(card_ui(tree, "E54"))
  expect_match(card, "<span class=\"name-plain\">", fixed = TRUE)
  expect_match(card, sprintf("<span class=\"name-tech\">%s</span>", htmltools::htmlEscape(technical_name(tree$endpoints$E54))), fixed = TRUE)
  list_html <- as.character(known_ui(tree))
  expect_match(list_html, "class=\"name-tech-alt\"", fixed = TRUE)
  expect_match(list_html, "class=\"name-plain-alt\"", fixed = TRUE)
  toggle <- as.character(terms_toggle_ui())
  expect_match(toggle, "id=\"explanations_on\"", fixed = TRUE)
  expect_match(toggle, "Show explanations", fixed = TRUE)
  expect_match(toggle, "checked", fixed = TRUE)
  # The setting is only remembered in the viewer's browser, and every
  # storage call is guarded.
  expect_equal(lengths(regmatches(terms_js, gregexpr("try \\{", terms_js))), 2)
  # Routine guidance uses native info disclosures; errors and scientific
  # warnings remain outside these containers.
  app_code <- paste(readLines(file.path(routing_dir, "app.R"), warn = FALSE), collapse = "\n")
  expect_match(app_code, ".terms-mode .hint, .terms-mode .form-terms", fixed = TRUE)
  expect_match(app_code, ".terms-mode .explanation-help > summary", fixed = TRUE)
  expect_match(terms_js, "data-guidance-describedby", fixed = TRUE)
  expect_no_match(app_code, "\\.terms-mode \\.(field-help|group-note|departure|known-difference|status)", perl = TRUE)
})

test_that("the analysis search finds tests by their other names, and short words only whole", {
  html <- as.character(known_ui(tree))
  items <- regmatches(html, gregexpr("data-search=\"[^\"]*\"[^>]*>\\s*<button[^>]*&#39;ep:[A-Za-z0-9-]+&#39;", html))[[1]]
  text <- stats::setNames(sub("^data-search=\"([^\"]*)\".*$", "\\1", items),
    sub("^.*&#39;ep:([A-Za-z0-9-]+)&#39;$", "\\1", items))
  # The same rule as known_search_js: every word must start a word, and a
  # word of one or two letters only as a whole word.
  find <- function(query) {
    words <- strsplit(trimws(gsub("[^a-z0-9]+", " ", tolower(query))), " ")[[1]]
    names(text)[vapply(text, function(t) all(vapply(words, function(w)
      grepl(if (nchar(w) <= 2) paste0(" ", w, " ") else paste0(" ", w), t, fixed = TRUE), TRUE)), TRUE)]
  }
  expect_true(all(c("E1", "E3") %in% find("Wilcoxon")))
  expect_true("E2" %in% find("Mann-Whitney"))
  expect_true("E18" %in% find("Kruskal-Wallis"))
  expect_true("E54" %in% find("Friedman"))
  expect_true("E4" %in% find("Spearman"))
  expect_true(all(c("E18", "E54") %in% find("post hoc")))
  expect_true("E34" %in% find("ICC"))
  expect_true(all(c("E33", "E34") %in% find("mixed model")))
  expect_true(all(c("E8", "E20", "E35", "E54", "E55", "E56") %in% find("repeated measures")))
  expect_setequal(find("t-test"), find("t test"))
  expect_true(all(find("t test") %in% c("E1", "E2", "E3", "E50")))
  expect_match(known_search_js, "w.length <= 2", fixed = TRUE)
  # Test versions known by their own names find the analysis they are
  # part of (17 November 2026).
  expect_true("E2" %in% find("Brunner-Munzel"))
  expect_true("E2" %in% find("U test"))
  expect_true("E59" %in% find("PERMANOVA"))
  expect_true("E29" %in% find("proportional odds"))
  expect_true("E24" %in% find("quantile regression"))
  expect_true("E28" %in% find("zero-inflated"))
  expect_true(all(c("E1", "E2", "E3", "E4", "E18", "E54") %in% find("nonparametric")))
  expect_setequal(find("non-parametric"), find("nonparametric"))
  # A word matches at the start of a word only: "sign" is not in "design".
  expect_length(find("esign"), 0)
  expect_gt(length(find("design")), 0)
  expect_match(known_search_js, "' ' + w)", fixed = TRUE)
  # A test known by the name of what it tests finds its card: RMSEA and
  # the fit tests on the SEM card, sphericity corrections on the repeated-
  # measures ANOVAs, the likelihood-ratio and Wald tests where offered.
  expect_true("E37" %in% find("RMSEA"))
  expect_true("E37" %in% find("not-close fit"))
  expect_true(all(c("E20", "E54", "E55") %in% find("Greenhouse-Geisser")))
  expect_true(all(c("E70", "E75") %in% find("likelihood ratio")))
  # With no match, the message offers a visible way back to the full list.
  expect_match(html, 'id="known_clear"', fixed = TRUE)
  expect_match(html, "clear the search and browse all analyses", fixed = TRUE)
})

test_that("a test version found by name opens its card, then its input screen with the version chosen", {
  versions <- tree$test_versions
  expect_gt(length(versions), 10)
  for (v in versions) {
    # Each names a real choice on its analysis's input screen.
    f <- Filter(function(x) identical(x$id, v$field), form_fields(form_groups(forms, v$endpoint)))
    expect_length(f, 1)
    expect_true(v$value %in% names(f[[1]]$choices), label = paste(v$endpoint, v$value))
    expect_true(nzchar(v$name))
  }
  html <- as.character(known_ui(tree))
  expect_match(html, "version:E2:brunner_munzel", fixed = TRUE)
  expect_match(html, "Test version: ", fixed = TRUE)
  # Hidden until the search matches it.
  expect_match(html, "class=\"btn btn-link known-version\" hidden", fixed = TRUE)
  # The card says it, and the input screen opens with it chosen, together
  # with any question the choice depends on.
  bm <- Filter(function(v) identical(v$value, "brunner_munzel"), versions)[[1]]
  expect_match(as.character(version_card_note(bm, "E2")), "Brunner", fixed = TRUE)
  expect_null(version_card_note(bm, "E3"))
  expect_equal(version_form_values(bm)[[bm$field]], "brunner_munzel")
  qr <- Filter(function(v) identical(v$value, "quantile_regression"), versions)[[1]]
  vals <- version_form_values(qr)
  expect_equal(vals[[qr$field]], "quantile_regression")
  for (cond in qr$requires) expect_equal(vals[[cond$field]], cond[["is"]])
  # An answer the user already gave is kept.
  if (length(qr$requires)) {
    given <- stats::setNames(list("mine"), qr$requires[[1]]$field)
    expect_equal(version_form_values(qr, given)[[qr$requires[[1]]$field]], "mine")
  }
})

test_that("a card says at a glance how it calculates, with what, and how far its checks are", {
  html <- as.character(card_ui(tree, "E2"))
  expect_match(html, "class=\"card-facts\"", fixed = TRUE)
  expect_match(html, "In a second or two", fixed = TRUE)
  expect_match(html, "Checks recorded: see \u201cMore about this analysis\u201d", fixed = TRUE)
  # Its other versions (rank test, Bayes factor) are gathered in one box.
  expect_match(html, "Other versions, chosen on the next screen", fixed = TRUE)
  expect_match(as.character(card_ui(tree, "E13")), "A preview here, then an R script", fixed = TRUE)
  # This record explicitly awaits a published example; the badge must not
  # contradict it or imply that every conditional/indirect-effect variant passed.
  record <- as.character(card_ui(tree, "E13"))
  expect_match(record, "published example is still to come", fixed = TRUE)
  expect_no_match(record, "Checked against published values", fixed = TRUE)
  expect_match(record, "other test versions, populations or decision rules may not be covered", fixed = TRUE)
  # Cards that don't calculate have no facts strip.
  expect_no_match(as.character(card_ui(tree, "E65")), "card-facts", fixed = TRUE)
  # Reached by answering questions, it says so.
  expect_match(as.character(card_ui(tree, "E2", history = list(list(node = "s1", answer = "A score", ctx = list())))),
    "The analysis that fits your answers", fixed = TRUE)
})

test_that("a question says which number it is, sets 'None of these fit' apart, and takes number keys", {
  html <- as.character(node_ui(tree, start_node(tree), list()))
  expect_match(html, "Question 1", fixed = TRUE)
  expect_match(html, "choices choices-numbered", fixed = TRUE)
  expect_match(html, "choices choices-way-out", fixed = TRUE)
  expect_match(html, tree$safety_net$label, fixed = TRUE)
  expect_match(nav_js, ".choices-numbered > .choice", fixed = TRUE)
  # Answers so far show the question each one answered.
  trail <- as.character(trail_ui(list(list(node = start_node(tree), answer = "A score or scale")), tree))
  expect_match(trail, htmltools::htmlEscape(tree$nodes[[start_node(tree)]]$text), fixed = TRUE)
})

test_that("the start screen stays short: three ways in, one tag for newcomers, and recently opened only when there are some", {
  html <- as.character(start_ui(tree))
  expect_equal(lengths(regmatches(html, gregexpr('class="route-icon"', html, fixed = TRUE))), 3L)
  expect_equal(lengths(regmatches(html, gregexpr('class="route-tag"', html, fixed = TRUE))), 1L)
  # What powerkit is comes before the question, and the question is not the page's main heading.
  expect_match(html, htmltools::htmlEscape(tree$routes$title), fixed = TRUE)
  expect_match(html, htmltools::htmlEscape(tree$routes$lead), fixed = TRUE)
  expect_lte(nchar(tree$routes$lead), 200)
  expect_match(html, '<div id="pk-recent" class="start-recent" hidden', fixed = TRUE)
  # Each route's help is one short line.
  for (r in tree$routes$options) expect_lte(nchar(r$help), 60)
  # A full card is remembered for "Recently opened"; a compact one isn't.
  expect_match(as.character(card_ui(tree, "E2")), 'data-recent-id="E2"', fixed = TRUE)
  expect_no_match(as.character(card_ui(tree, "E2", compact = TRUE)), "data-recent-id", fixed = TRUE)
  expect_match(nav_js, "powerkit-recent", fixed = TRUE)
})

test_that("the Bayes factor page lists every design with a Bayes factor version, each opening it chosen", {
  designs <- tree$bayes_designs
  expect_true(all(c("E1", "E2", "E3", "E4", "E5", "E6", "E7", "E8", "E18", "E20", "E25") %in% names(designs)))
  # Each field named really offers the Bayes factor.
  for (d in designs) {
    f <- Filter(function(x) identical(x$id, d$field), form_fields(form_groups(forms, d$id)))
    expect_length(f, 1)
    expect_true("bayes_factor" %in% names(f[[1]]$choices), label = d$id)
  }
  html <- as.character(card_ui(tree, "E-bayes"))
  expect_no_match(html, "Not in Powerkit yet.", fixed = TRUE)
  for (id in names(designs)) expect_match(html, sprintf("bayesform:%s(&#39;|')", id), label = id)
  expect_match(html, "go_labs_bayes", fixed = TRUE)
  expect_match(html, sprintf("The %d designs Powerkit plans with a Bayes factor", length(designs)), fixed = TRUE)
  # In the list of analyses: no "not in powerkit" badge, and searching
  # "Bayes" finds the designs that have it.
  known <- as.character(known_ui(tree))
  item <- regmatches(known, regexpr('<button[^>]*data-ep="E-bayes"[^>]*>.*?</button>', known))
  expect_no_match(item, "Not in Powerkit yet", fixed = TRUE)
  expect_match(known, 'data-search="[^"]* bayes [^"]*"[^>]*>\\s*<button[^>]*data-ep="E18"', perl = TRUE)
  # The app opens the screen with it chosen.
  app <- paste(readLines(test_path("..", "..", "app.R")), collapse = "\n")
  expect_match(app, 'kind == "bayesform"', fixed = TRUE)
})

test_that("a card's hints under its name explain words the card shows", {
  # E75's displayed name is "Generalised linear mixed models: repeated
  # measures"; its longer doc_name also says "ordinal", which the card's
  # name doesn't, so "ordinal outcome" isn't explained there.
  e75 <- as.character(card_ui(tree, "E75"))
  top <- sub("card-more.*", "", e75)
  expect_match(top, "<dfn>repeated measurements</dfn>", fixed = TRUE)
  expect_no_match(top, "<dfn>ordinal outcome</dfn>", fixed = TRUE)
})

test_that("no card's text names another card by its internal code", {
  for (id in names(tree$endpoints)) {
    ep <- tree$endpoints[[id]]
    for (key in setdiff(names(ep), c("template", "validation", "backend"))) {
      text <- unlist(ep[[key]])
      if (!is.character(text)) next
      expect_false(any(grepl("\\bE[0-9]{1,3}\\b", text, perl = TRUE)), label = paste(id, key))
    }
  }
})
