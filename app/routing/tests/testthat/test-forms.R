# Input screens for the end points powerkit runs (forms.yaml, R/forms.R).
# The engine is loaded read-only for validate_spec(). Tests that need it
# are skipped where it isn't available, except on GitHub: the app-tests job
# installs the engine and sets POWERKIT_APP_TESTS_NEED_ENGINE, so there a
# missing engine fails the tests instead.

form_ids <- names(forms$forms)
validate <- engine_validator(file.path(repo_dir, "engine"))
skip_without_engine <- function() {
  if (is.null(validate) && identical(Sys.getenv("POWERKIT_APP_TESTS_NEED_ENGINE"), "true")) {
    fail("powerkit's engine couldn't be loaded, but this run needs it (POWERKIT_APP_TESTS_NEED_ENGINE).")
  }
  skip_if(is.null(validate), "powerkit's engine isn't available here")
}

values_for <- function(ep) form_examples[[ep]]
fields_for <- function(ep, k = 2) form_fields(form_groups(forms, ep, k))

test_that("every end point that runs has an input screen, and only those", {
  runs <- names(Filter(function(e) e$status %in% c("runs_validated", "runs_validation_in_progress"), tree$endpoints))
  expect_setequal(form_ids, runs)
  # Every input screen either calculates in the app or simulates (preview,
  # full run or R script), never both.
  simulated <- names(forms$simulations$endpoints)
  expect_setequal(form_ids, c(unlist(forms$calculates), simulated))
  expect_length(intersect(unlist(forms$calculates), simulated), 0)
})

test_that("each screen asks for every line of the card's 'What you would enter', in order", {
  for (ep in form_ids) {
    lines <- unlist(lapply(forms$forms[[ep]]$groups, `[[`, "input"))
    expect_identical(lines, unlist(tree$endpoints[[ep]]$inputs), label = ep)
  }
})

test_that("every field has a label tied to its input, and hints sit beside the card's lines", {
  for (ep in form_ids) {
    groups <- form_groups(forms, ep)
    html <- as.character(form_ui(tree, forms, ep, groups))
    for (f in form_fields(groups)) {
      expect_match(html, sprintf('<label class="control-label" id="f_%s-label" for="f_%s">', f$id, f$id), fixed = TRUE, label = paste(ep, f$id))
    }
    for (g in groups) for (h in if (!is.null(g$input)) glossary_for(tree, g$input) else list()) {
      expect_match(html, sprintf("<dfn>%s</dfn>", htmltools::htmlEscape(h$term)), fixed = TRUE, label = paste(ep, h$term))
    }
  }
})

test_that("effect sizes start empty and are required; nothing suggests a value", {
  for (ep in form_ids) {
    groups <- form_groups(forms, ep)
    effect <- Filter(function(f) isTRUE(f$effect), form_fields(groups))
    expect_gt(length(effect), 0, label = ep)
    for (f in effect) {
      expect_null(f[["default"]], label = paste(ep, f$id))
      html <- as.character(field_ui(f, f[["default"]]))
      expect_match(html, if (identical(f$type, "table")) '"></textarea>' else 'value=""', fixed = TRUE, label = paste(ep, f$id))
      expect_no_match(html, "(starts empty)", fixed = TRUE)
      expect_match(html, 'aria-required="true"', fixed = TRUE)
    }
    # E24's, E34's, E36's, E37's, E43's, E69's, E51's, E62's and E68's effect sizes appear once their first question is chosen.
    start <- switch(ep, E24 = list(question = "r2_increase"), E37 = list(question = "model_fit"), E43 = list(question = "log_rank"), E69 = list(question = "icc"), E51 = list(comparison = "overlapping_correlations"), E36 = list(comparison = "tost_independent"),
                    E46 = list(estimate = "proportion"), E80 = list(comparison = "one_proportion"), E77 = list(purpose = "development", outcome = "binary", bin_metric = "c_statistic"), E34 = list(outcome_type = "standardised", assignment = "cluster_randomised"), E61 = list(meta_question = "mean_effect"),
                    E62 = list(two_outcome = "continuous", in_sites = "no"), E41 = list(two_outcome = "continuous"), E68 = list(three_outcome = "continuous"), list())
    problems <- form_problems(form_fields(groups), start)
    # Fields shown only for another choice (E7's per-cell SDs) are checked
    # in their own test.
    for (f in Filter(function(f) field_applies(f, start), effect)) {
      expect_true(any(grepl(f$label, problems, fixed = TRUE)), label = paste(ep, f$id))
    }
    # Where the screen first asks how the effect will be given (28 November
    # 2026), that question is what's missing until it is answered.
    route <- Filter(function(f) f$id %in% c("effect_units", "interaction_metric", "x_effects", "r2_given", "manova_metric", "chisq_metric", "p_given", "paths_given", "lr_given") &&
      field_applies(f, start), form_fields(groups))
    missing <- if (length(route)) route[[1]]$label else "Powerkit doesn't fill in effect sizes"
    expect_true(any(grepl(missing, problems, fixed = TRUE)), label = ep)
  }
})

test_that("other settings start at the wrapped tool's default or, for alpha, its usual value one click away, and say whose it is", {
  alpha <- function(ep) Filter(function(f) f$id == "alpha", fields_for(ep))[[1]]
  # Precision planning (E46) has a confidence level, not alpha: empty like
  # alpha (22 November 2026), with the packages' own 0.95 one click away.
  level <- Filter(function(f) f$id == "conf_level", fields_for("E46"))[[1]]
  expect_null(level[["default"]])
  expect_equal(level$usual, 0.95)
  expect_match(level$default_source, "MBESS", fixed = TRUE)
  expect_match(level$default_source, "presize", fixed = TRUE)
  # Latent profiles (E58) have no significance test, so no alpha.
  expect_length(Filter(function(f) f$id == "alpha", fields_for("E58")), 0)
  expect_match(Filter(function(f) f$id == "power", fields_for("E58"))[[1]]$label, "right number of profiles", fixed = TRUE)
  # Developing a prediction model (E77) has no test: its shrinkage target
  # starts at pmsampsize's default.
  expect_length(Filter(function(f) f$id == "alpha", fields_for("E77")), 0)
  shrinkage <- Filter(function(f) f$id == "shrinkage", fields_for("E77"))[[1]]
  expect_equal(shrinkage[["default"]], 0.9)
  expect_match(shrinkage$default_source, "pmsampsize", fixed = TRUE)
  for (ep in setdiff(form_ids, c("E46", "E58", "E73", "E77", "E79"))) {
    # Empty on every card (8 November 2026), with the usual level one
    # click away and an optional reason.
    f <- alpha(ep)
    expect_null(f[["default"]], label = ep)
    expect_equal(f$usual, 0.05, label = ep)
    expect_match(f$default_source, forms$forms[[ep]]$tool, fixed = TRUE, label = ep)
    html <- as.character(field_ui(f, f[["default"]]))
    expect_match(html, 'value=""', fixed = TRUE)
    expect_match(html, 'data-value="0.05"', fixed = TRUE)
    expect_match(html, "Use 0.05, the usual level", fixed = TRUE)
    expect_true("alpha_reason" %in% vapply(fields_for(ep), function(f) f$id, ""), label = ep)
  }
  power <- function(ep) Filter(function(f) f$id == "power", fields_for(ep))[[1]]
  expect_null(power("E1")$default)
  expect_match(power("E1")$default_source, "Empty on every card", fixed = TRUE)
  # Empty on every card, including where the package starts at 0.8 (8 November 2026).
  for (ep in names(forms$forms)) {
    p <- Filter(function(f) identical(f$id, "power"), fields_for(ep))
    if (length(p)) expect_null(p[[1]]$default, label = ep)
  }
  expect_match(power("E10")$default_source, "Empty on every card", fixed = TRUE)
  direction <- Filter(function(f) f$id == "alternative", fields_for("E2"))[[1]]
  # Asked, not pre-filled, and first (docs/decisions.md, 19 October 2026).
  expect_null(direction[["default"]])
  expect_match(direction$label, "Which directions will your statistical decision test?", fixed = TRUE)
  expect_match(direction$default_source, "Not filled in for you", fixed = TRUE)
  expect_equal(form_groups(forms, "E2")[[1]]$title, "Your hypothesis")
  expect_match(form_problems(fields_for("E2"), modifyList(form_examples[["E2"]], list(alternative = ""))),
    "Which directions will your statistical decision test?", fixed = TRUE, all = FALSE)
  expect_length(Filter(function(f) f$id == "alternative", fields_for("E9")), 0)
})

test_that("the screen catches empty, non-numeric and out-of-range values, naming each field", {
  v <- values_for("E4")
  v$r <- "0,3"; v$alpha <- "0.7"; v$X_label <- ""
  problems <- form_problems(fields_for("E4"), v)
  expect_true(any(grepl("“Correlation r” should be a plain number, such as 12 or 0.3 (with a full stop", problems, fixed = TRUE)))
  # A percentage typed with its sign gets the proportion to type instead.
  v <- values_for("E4"); v$alpha <- "5%"
  expect_true(any(grepl("“Significance level” should be a proportion, without the % sign: for 5%, type 0.05.",
    form_problems(fields_for("E4"), v), fixed = TRUE)))
  expect_true(any(grepl("“Significance level” must be at most 0.5.", problems, fixed = TRUE)))
  # Names may stay empty (they only label the result).
  expect_false(any(grepl("“First variable” is empty.", problems, fixed = TRUE)))
  v <- values_for("E4"); v$r <- "1.5"
  expect_match(form_problems(fields_for("E4"), v), "“Correlation r” must be at most 1.", fixed = TRUE)
  # What the goal needs: power for a sample size, n for power.
  v <- values_for("E1"); v$power <- NULL
  expect_match(form_problems(fields_for("E1"), v), "Target power", fixed = TRUE)
  v <- values_for("E1"); v$goal <- "power"
  expect_match(form_problems(fields_for("E1"), v), "Number of participants analysed", fixed = TRUE)
  v$n <- "80.5"
  expect_match(form_problems(fields_for("E1"), v), "must be a whole number", fixed = TRUE)
  # A previous study needs its adjustment.
  # How it was adjusted is optional, as every reasoning box is (S-02).
  v <- values_for("E1"); v$just_type <- "prior_study"
  expect_length(form_problems(fields_for("E1"), v), 0)
  # The table of proportions must fit the categories.
  v <- values_for("E6"); v$probabilities <- "0.3, 0.25\n0.12, 0.08"
  expect_match(form_problems(fields_for("E6"), v), "should have 3 lines", fixed = TRUE)
})

test_that("the example values build the spec the engine expects", {
  for (ep in form_ids) {
    v <- values_for(ep)
    fields <- fields_for(ep, as.integer(v$n_mediators %||% 2))
    expect_length(form_problems(fields, v), 0)
    spec <- build_spec(forms, ep, fields, v)
    # The generic tests (E50) have no sample size to find.
    goal <- if (ep == "E50") list(type = "power") else if (ep %in% c("E46", "E79")) list(width = 0.1, type = "precision") else
      if (ep == "E77") list(shrinkage = 0.9, type = "criteria") else list(type = "sample_size", power = 0.8)
    got <- spec$goal
    # Within-person moderation (E41) counts observations.
    if (ep == "E41") {
      expect_identical(got$unit, "observations")
      got$unit <- NULL
    }
    expect_identical(got, goal, label = ep)
    expect_null(spec$goal$n)
  }
  spec <- build_spec(forms, "E7", fields_for("E7"), values_for("E7"))
  expect_identical(spec$population$means, list(list(10, 10), list(10, 13)))
  expect_identical(spec$variables$A$levels, list("None", "Praise"))
  spec <- build_spec(forms, "E6", fields_for("E6"), values_for("E6"))
  expect_identical(spec$variables$X$levels, list("Secure", "Anxious", "Avoidant"))
  expect_length(spec$population$probabilities, 3)
  spec <- build_spec(forms, "E10", fields_for("E10"), values_for("E10"))
  expect_identical(spec$population$paths, list(`X->M` = 0.3, `M->Y` = 0.3, `X->Y` = 0.1))
})

test_that("a valid set of answers passes validate_spec() for every screen", {
  skip_without_engine()
  for (ep in form_ids) {
    v <- values_for(ep)
    fields <- fields_for(ep, as.integer(v$n_mediators %||% 2))
    check <- check_spec(build_spec(forms, ep, fields, v), fields, validate)
    expect_identical(check$status, "ok", label = paste(ep, paste(check$problems, collapse = "; ")))
  }
})

test_that("names may stay empty: each gets a neutral default, distinct within its screen", {
  for (ep in form_ids) {
    v <- values_for(ep)
    fields <- fields_for(ep, as.integer(v$n_mediators %||% 2))
    named <- Filter(function(f) !is.null(f$name_default), fields)
    for (f in named) v[[f$id]] <- ""
    expect_length(form_problems(fields, v), 0)
    spec <- build_spec(forms, ep, fields, v)
    labels <- unlist(lapply(spec$variables, `[[`, "label"))
    expect_false(anyDuplicated(labels) > 0, label = paste(ep, paste(labels, collapse = ", ")))
    for (var in spec$variables) if (!is.null(var$levels)) expect_false(anyDuplicated(unlist(var$levels)) > 0, label = ep)
    # The default shows in the empty box, and the label says optional.
    for (f in named) expect_match(as.character(field_ui(f, NULL)), sprintf('placeholder="%s"', f$name_default), fixed = TRUE)
  }
  e2 <- Filter(function(f) !is.null(f$name_default), fields_for("E2"))
  expect_identical(vapply(e2, `[[`, "", "name_default"), c("Group", "Group 1", "Group 2", "Outcome"))
  # A list of level names sets how many levels there are, so it stays needed.
  expect_true(any(vapply(fields_for("E6"), function(f) identical(f$type, "levels") && is.null(f$name_default), logical(1))))
})

test_that("with every name left empty, each screen's spec still passes validate_spec()", {
  skip_without_engine()
  for (ep in form_ids) {
    v <- values_for(ep)
    fields <- fields_for(ep, as.integer(v$n_mediators %||% 2))
    for (f in Filter(function(f) !is.null(f$name_default), fields)) v[[f$id]] <- ""
    check <- check_spec(build_spec(forms, ep, fields, v), fields, validate)
    expect_identical(check$status, "ok", label = paste(ep, paste(check$problems, collapse = "; ")))
  }
})

test_that("parallel mediation offers two mediators only (decided 22 October 2026); serial offers up to four", {
  choices <- function(ep) unname(unlist(Filter(function(f) f$id == "n_mediators", fields_for(ep, 2))[[1]]$choices))
  # With only one number of mediators to choose, parallel mediation doesn't ask.
  expect_false("n_mediators" %in% vapply(fields_for("E11", 2), `[[`, "", "id"))
  expect_identical(choices("E12"), c("2", "3", "4"))
  expect_identical(setting_by_key(tree, "parallel_mediators_max")$value, "two")
  # Three asked for (e.g. from an older project file) gives two for parallel mediation.
  ids <- vapply(fields_for("E11", 3), `[[`, "", "id")
  expect_false(any(c("M3_label", "p_X_M3") %in% ids))
  target <- Filter(function(f) f$id == "target_path", fields_for("E11", 3))[[1]]
  expect_identical(unname(unlist(target$choices)), c("X->M1->Y", "X->M2->Y"))
})

test_that("three serial mediators give the extra paths", {
  serial <- Filter(function(f) f$id == "target_path", fields_for("E12", 3))[[1]]
  expect_true("X->M1->M2->M3->Y" %in% unlist(serial$choices))
  expect_true("M3_label" %in% vapply(fields_for("E12", 3), `[[`, "", "id"))
})

test_that("the engine's messages name the screen's fields, in plain English", {
  skip_without_engine()
  spec <- build_spec(forms, "E1", fields_for("E1"), values_for("E1"))
  spec$target_test$alpha <- 0.7
  check <- check_spec(spec, fields_for("E1"), validate)
  expect_identical(check$status, "problems")
  expect_match(check$problems, "“Significance level” must be at most 0.5", fixed = TRUE, all = FALSE)
  # Advice from the checker is passed on (here: a pilot study's estimate).
  v <- values_for("E1"); v$just_type <- "pilot_study"
  check <- check_spec(build_spec(forms, "E1", fields_for("E1"), v), fields_for("E1"), validate)
  expect_identical(check$status, "ok")
  expect_match(check$advice, "Pilot estimates are very imprecise", fixed = TRUE)
})

test_that("E7 takes one SD or one per cell, as validate_spec() accepts", {
  fields <- fields_for("E7")
  ids <- vapply(fields, `[[`, "", "id")
  expect_true(all(c("sd_mode", "sd", "sd11", "sd12", "sd21", "sd22") %in% ids))
  # One SD: the per-cell fields are ignored, even if filled.
  one <- values_for("E7")
  one$sd11 <- "99"
  expect_length(form_problems(fields, one), 0)
  spec <- build_spec(forms, "E7", fields, one)
  expect_identical(spec$population$sd, 6)
  # One per cell: a 2 x 2 array (rows = levels of A); the single SD is ignored.
  per_cell <- utils::modifyList(values_for("E7"), list(sd_mode = "per_cell", sd = "", sd11 = "5", sd12 = "6", sd21 = "5.5", sd22 = "7"))
  expect_length(form_problems(fields, per_cell), 0)
  spec <- build_spec(forms, "E7", fields, per_cell)
  expect_identical(spec$population$sd, list(list(5, 6), list(5.5, 7)))
  # Missing or non-positive cell SDs are caught on the screen.
  bad <- utils::modifyList(per_cell, list(sd12 = "", sd22 = "0"))
  problems <- form_problems(fields, bad)
  expect_match(problems, "“SD: A level 1, B level 2” is empty", fixed = TRUE, all = FALSE)
  expect_match(problems, "“SD: A level 2, B level 2” must be more than 0", fixed = TRUE, all = FALSE)
  # The copied answers list only the SDs that apply.
  text <- answers_text(tree, "Help me choose", list(), "E7", fields, per_cell)
  expect_match(text, "SD: A level 2, B level 2: 7", fixed = TRUE)
  expect_no_match(text, "SD (one value for all four cells)", fixed = TRUE)
  # The screen hides the fields that don't apply, in the browser.
  html <- as.character(form_ui(tree, forms, "E7", form_groups(forms, "E7")))
  expect_match(html, "input.f_sd_mode == &#39;per_cell&#39;|input.f_sd_mode == 'per_cell'")
  expect_match(html, "input.f_sd_mode != &#39;per_cell&#39;|input.f_sd_mode != 'per_cell'")
  # And the engine accepts per-cell SDs.
  skip_without_engine()
  check <- check_spec(spec, fields, validate)
  expect_identical(check$status, "ok", label = paste(check$problems, collapse = "; "))
})

test_that("screens that don't calculate yet say so plainly", {
  html <- as.character(form_result_ui(tree$endpoints$E10, character(), list(status = "ok", problems = character(), advice = character()), list(a = 1)))
  expect_match(html, "Calculation not wired in yet", fixed = TRUE)
  expect_match(html, "isn&#39;t wired into the prototype yet|isn't wired into the prototype yet")
  html <- as.character(form_result_ui(tree$endpoints$E1, "“Cohen's d” is empty.", NULL))
  expect_match(html, 'role="alert"', fixed = TRUE)
  html <- as.character(form_result_ui(tree$endpoints$E1, character(), list(status = "unavailable")))
  expect_match(html, "couldn&#39;t be checked here|couldn't be checked here")
})

test_that("'Copy my answers' gives the route, the end point and the values as text", {
  history <- list(list(node = "s1", answer = "A score or scale"), list(node = "s2", answer = "Independent people"))
  text <- answers_text(tree, "Help me choose", history, "E2", fields_for("E2"), values_for("E2"))
  expect_match(text, "Route: Help me choose", fixed = TRUE)
  expect_match(text, paste0("- ", tree$nodes$s1$text, " A score or scale"), fixed = TRUE)
  expect_match(text, "End point: E2, ", fixed = TRUE)
  expect_match(text, "- Standardised mean difference (d): 0.4", fixed = TRUE)
  expect_match(text, "- Test version: Welch's t-test", fixed = TRUE)
  expect_no_match(text, "Number of participants", fixed = TRUE)  # not needed for a sample size
})

test_that("cards with an input screen offer it; others don't", {
  expect_match(as.character(card_nav_ui(forms, "E2")), "Enter your values", fixed = TRUE)
  expect_no_match(as.character(card_nav_ui(forms, "E65")), "Enter your values", fixed = TRUE)
})

test_that("effect sizes start empty (decided 22 October 2026), shown as a decision in the maintainer's view", {
  withr::local_options(powerkit.maintainer_view = TRUE)
  s <- setting_by_key(tree, "effect_size_inputs")
  expect_identical(s$value, "empty_required")
  expect_true("form" %in% unlist(s$shown_at))
  html <- as.character(form_ui(tree, forms, "E1", form_groups(forms, "E1")))
  expect_match(html, "Maintainer decision", fixed = TRUE)
  expect_match(html, htmltools::htmlEscape(s$options$empty_required), fixed = TRUE)
})

# Screen A (the new design, docs/decisions.md, 18 October 2026) -------------

test_that("the start screen asks only how to start; the aim follows on its own screen", {
  html <- as.character(start_ui(tree))
  expect_match(html, tree$routes$question, fixed = TRUE)
  for (r in tree$routes$options) expect_match(html, paste0("route:", r$id), fixed = TRUE, info = r$id)
  expect_no_match(html, "Your claim", fixed = TRUE)
  expect_no_match(html, "Your sample size", fixed = TRUE)
  aim <- as.character(aim_ui(tree))
  q <- Filter(function(q) identical(q$id, "aim"), tree$start_questions)[[1]]
  expect_match(aim, q$question, fixed = TRUE)
  for (k in names(q$options)) expect_match(aim, paste0("aim:", k), fixed = TRUE, info = k)
})

test_that("estimation goes to its card; equivalence sets the goal and goes on to the design finder, as does testing a prediction", {
  expect_equal(start_exit(tree, list(aim = "estimate")), "E46")
  expect_equal(start_exit(tree, list(aim = "prediction_model")), "E77")
  expect_null(start_exit(tree, list(aim = "equivalence")))
  expect_equal(aim_context(tree, list(aim = "equivalence")), list(goal = "equivalence"))
  expect_null(start_exit(tree, list(aim = "predict")))
})

test_that("a fixed sample size starts the goal at the smallest detectable effect, or at power", {
  goal <- function(ep, start) Filter(function(f) f$id == "goal", form_fields(form_groups(forms, ep, start = start)))[[1]]
  expect_null(goal("E2", list(situation = "choose"))$default)
  expect_equal(goal("E2", list(situation = "fixed"))$default, "sensitivity")
  expect_equal(goal("E9", list(situation = "fixed"))$default, "sensitivity")
  expect_equal(goal("E38", list(situation = "fixed"))$default, "power")
  for (ep in paste0("E", 1:6)) expect_true("sensitivity" %in% names(goal(ep, list())$choices), info = ep)
  # Whether the sample size is fixed is asked with the goals that take one.
  situation <- function(start) Filter(function(f) f$id == "situation", form_fields(form_groups(forms, "E2", start = start)))[[1]]
  expect_equal(situation(list())$default, "choose")
  expect_equal(situation(list(situation = "fixed"))$default, "fixed")
  expect_setequal(situation(list())$shown_for_goals, c("power", "sensitivity", "justified_alpha"))
})

test_that("the claim is asked in view, starts with no answer, and notes each other claim", {
  groups <- function(claim = NULL) form_groups(forms, "E2", start = list(claim = claim))
  claim_field <- function(claim = NULL) Filter(function(f) f$id == "claim", form_fields(groups(claim)))[[1]]
  # No starting answer (2 December 2026); a plan or a saved record starts
  # at the claim given then.
  expect_null(claim_field()$default)
  expect_true(claim_field()$required)
  for (claim in c("each", "related", "any", "all")) expect_equal(claim_field(claim)$default, claim, info = claim)
  expect_match(form_problems(form_fields(groups()), modifyList(form_examples[["E2"]], list(claim = ""))),
    "How many tests does your conclusion rest on?", fixed = TRUE, all = FALSE)
  expect_equal(form_section(Filter(function(g) identical(g$title, "Your claim"), groups())[[1]]), "study")
  expect_true("n_tests" %in% vapply(form_fields(groups()), `[[`, "", "id"))
  html <- as.character(form_ui(tree, forms, "E2", groups()))
  expect_match(html, "raises each test's target power", fixed = TRUE)
  expect_match(html, "error-statistical view", fixed = TRUE)
  expect_match(html, "'related', 'any', 'all'\\].indexOf\\(input.f_claim|&#39;related&#39;, &#39;any&#39;, &#39;all&#39;\\].indexOf\\(input.f_claim")
  fields <- form_fields(groups("any"))
  values <- modifyList(form_examples[["E2"]], list(claim = "any", n_tests = "4", claim_method = "holm"))
  expect_length(form_problems(fields, values), 0)
  expect_equal(build_spec(forms, "E2", fields, values)$target_test$alpha, 0.05 / 4)
  expect_match(form_problems(fields, modifyList(form_examples[["E2"]], list(claim = "any"))), "Number of tests", fixed = TRUE, all = FALSE)
  # The method is optional: left blank, Bonferroni's level, said as such.
  expect_length(form_problems(fields, modifyList(values, list(claim_method = NULL))), 0)
  expect_match(claim_result_note(modifyList(values, list(claim_method = NULL)), 0.0125), "Bonferroni's level, as no method was named", fixed = TRUE)
  expect_length(form_problems(fields, modifyList(values, list(claim = "all", claim_method = NULL, all_dependence = "unknown"))), 0)
  # Back to one test: a number typed earlier is ignored.
  expect_equal(build_spec(forms, "E2", fields, modifyList(values, list(claim = "one")))$target_test$alpha, 0.05)
  note <- claim_result_note(values, 0.0125)
  expect_match(note, "corrected with Holm's step-down method", fixed = TRUE)
  expect_match(note, "0.05 divided by 4 = 0.0125 (Bonferroni)", fixed = TRUE)
  expect_match(note, "at least what is shown", fixed = TRUE)
  expect_match(note, "compare them with 0.05, not with 0.0125", fixed = TRUE)
})

test_that("each correction method is planned at the strictest level it gives one test", {
  # Bonferroni's, Holm's, Hochberg's and the false discovery rate reject any
  # p-value at or below alpha / k; Sidak's and Holm-Sidak's at Sidak's level.
  for (m in c("bonferroni", "holm", "hochberg", "fdr")) expect_equal(claim_method_alpha(0.05, 6, m), 0.05 / 6, info = m)
  for (m in c("sidak", "holm_sidak")) expect_equal(claim_method_alpha(0.05, 6, m), 1 - 0.95^(1 / 6), info = m)
  expect_gt(claim_method_alpha(0.05, 6, "sidak"), 0.05 / 6)
  # Records without a method were planned with Bonferroni's.
  expect_equal(claim_method_alpha(0.05, 6, NULL), 0.05 / 6)
  fields <- form_fields(form_groups(forms, "E2", start = list(claim = "related")))
  values <- modifyList(form_examples[["E2"]], list(claim = "related", n_tests = "6", claim_method = "sidak"))
  spec <- build_spec(forms, "E2", fields, values)
  expect_equal(spec$target_test$alpha, 1 - 0.95^(1 / 6))
  expect_match(claim_result_note(values, spec$target_test$alpha), "1 - (1 - 0.05)^(1/6) = 0.00851", fixed = TRUE)
  expect_no_match(claim_result_note(values, spec$target_test$alpha), "at least what is shown", fixed = TRUE)
  text <- writeup_claim(values, spec)
  expect_match(text, "corrected as a group with \u0160id\u00e1k's method", fixed = TRUE)
  expect_match(writeup_claim(modifyList(values, list(claim_method = "holm")), spec), "power under the method is at least the power reported", fixed = TRUE)
  # The false discovery rate is labelled as a different error.
  expect_match(claim_method_notes$fdr, "not the chance of any false positive", fixed = TRUE)
  # Recommended by purpose: Holm's for confirmatory tests, the false
  # discovery rate for exploratory ones; adjusted p-values are the same
  # correction as a lowered level.
  expect_match(claim_method_choices$holm, "recommended for confirmatory tests", fixed = TRUE)
  expect_match(claim_method_choices$fdr, "recommended for exploratory tests", fixed = TRUE)
  method <- Filter(function(f) f$id == "claim_method", form_fields(form_groups(forms, "E2", start = list(claim = "related"))))[[1]]
  expect_match(method$help, "the same correction written two ways", fixed = TRUE)
  expect_null(method$default)
  expect_match(claim_result_note(modifyList(values, list(claim_method = "holm")), 0.05 / 6), "may be larger than the method needs when several of the effects are real", fixed = TRUE)
})

test_that("a level already divided by the number of tests is flagged, and the hints no longer suggest it", {
  expect_match(claim_double_correction(list(claim = "related", n_tests = "6", alpha = "0.0083")), "already divided by the 6 tests", fixed = TRUE)
  expect_match(claim_double_correction(list(claim = "any", n_tests = "5", alpha = "0.01")), "already divided", fixed = TRUE)
  expect_null(claim_double_correction(list(claim = "related", n_tests = "6", alpha = "0.05")))
  expect_null(claim_double_correction(list(claim = "all", n_tests = "6", alpha = "0.0083")))
  expect_null(claim_double_correction(list(claim = "one", alpha = "0.0083")))
  alpha <- Filter(function(f) f$id == "alpha", form_fields(form_groups(forms, "E2")))[[1]]
  expect_no_match(alpha$prompt, "fit a study that runs many tests", fixed = TRUE)
  expect_match(alpha$prompt, "Enter the level for the whole set", fixed = TRUE)
  expect_match(paste(plan_questions(list(claim = "related", n_tests = "6", alpha = "0.0083", alpha_reason = "x", just_source = "x"),
    list(goal_type = "power")), collapse = " "), "corrected twice", fixed = TRUE)
})

test_that("the R script says how the claim adjusted alpha or the target power", {
  file <- tempfile(fileext = ".R")
  writeLines(c("# header", "alpha <- 0.0125 # significance level", "target_power <- 0.8"), file)
  annotate_claim_script(file, list(claim = "any", n_tests = "4", alpha = "0.05", claim_method = "holm"), list(target_test = list(alpha = 0.0125), goal = list(power = 0.8)))
  lines <- readLines(file, encoding = "UTF-8")
  expect_match(lines[2], "corrected with Holm's step-down method: alpha below is 0.05 divided by 4 = 0.0125", fixed = TRUE)
  expect_equal(lines[3], "alpha <- 0.0125 # significance level")
  # One test: the script is left as it is.
  writeLines(c("alpha <- 0.05"), file)
  annotate_claim_script(file, list(claim = "one", alpha = "0.05"), list(target_test = list(alpha = 0.05)))
  expect_equal(readLines(file), "alpha <- 0.05")
})

test_that("factorial ANOVA screens explain that the ANOVA reports several F tests", {
  claim_help <- function(ep) Filter(function(f) f$id == "claim", form_fields(form_groups(forms, ep)))[[1]]$help
  for (ep in c("E7", "E21")) expect_match(claim_help(ep), "A factorial ANOVA reports several F tests", fixed = TRUE, info = ep)
  expect_no_match(claim_help("E2"), "factorial ANOVA", fixed = TRUE)
})

test_that("the t-tests and the correlation need no effect size for the smallest detectable effect", {
  fields <- form_fields(form_groups(forms, "E2"))
  values <- form_examples[["E2"]]
  values$goal <- "sensitivity"; values$n <- "128"; values$power <- "0.8"; values$d <- ""
  expect_length(form_problems(fields, values), 0)
  expect_equal(build_spec(forms, "E2", fields, values)$population$d, 0)
  values$goal <- "sample_size"
  expect_match(form_problems(fields, values), "Powerkit doesn't fill in effect sizes", fixed = TRUE, all = FALSE)
})

test_that("two proportions and chi-square need no effect size for the smallest detectable effect", {
  # Two proportions: group 2's proportion may stay empty (no difference),
  # but group 1's is still needed.
  fields <- form_fields(form_groups(forms, "E5"))
  values <- modifyList(form_examples[["E5"]], list(goal = "sensitivity", n = "200", power = "0.8", p2 = ""))
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E5", fields, values)
  expect_equal(spec$population$p2, spec$population$p1)
  values$p1 <- ""
  expect_match(form_problems(fields, values), "Proportion of 'yes' in group 1", fixed = TRUE, all = FALSE)
  expect_match(as.character(form_ui(tree, forms, "E5", form_groups(forms, "E5"))), "group 2's proportion can stay empty", fixed = TRUE)
  # Chi-square: an empty table stands for no association, sized to the
  # categories.
  fields <- form_fields(form_groups(forms, "E6"))
  values <- modifyList(form_examples[["E6"]], list(goal = "sensitivity", n = "200", power = "0.8", probabilities = ""))
  expect_length(form_problems(fields, values), 0)
  p <- build_spec(forms, "E6", fields, values)$population$probabilities
  rows <- length(parse_levels(values$X_levels)); cols <- length(parse_levels(values$Y_levels))
  expect_equal(lengths(p), rep(cols, rows))
  expect_equal(sum(unlist(p)), 1)
  values$goal <- "sample_size"
  expect_match(form_problems(fields, values), "Powerkit doesn't fill in effect sizes", fixed = TRUE, all = FALSE)
})

# Screen C: the effect-size source -------------------------------------------

test_that("'I can't justify an effect size' is offered for the basic tests, and leads to the smallest detectable effect", {
  just <- function(ep) Filter(function(f) f$id == "just_type", form_fields(form_groups(forms, ep)))[[1]]
  for (ep in paste0("E", 1:6)) expect_true("none" %in% names(just(ep)$choices), info = ep)
  for (ep in c("E7", "E9")) expect_false("none" %in% names(just(ep)$choices), info = ep)

  fields <- form_fields(form_groups(forms, "E4"))
  values <- form_examples[["E4"]]
  values$just_type <- "none"; values$just_source <- ""; values$r <- ""
  expect_match(form_problems(fields, values), "leaves no effect to plan for", fixed = TRUE, all = FALSE)
  values$goal <- "sensitivity_curve"; values$n_max <- "200"
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E4", fields, values)
  expect_equal(spec$effect_justification, list(type = "none"))
  expect_equal(spec$goal, list(type = "sensitivity", n = 200L, power = 0.8))
  expect_equal(spec$population$r, 0)
})

test_that("the reasoning is optional to calculate", {
  fields <- form_fields(form_groups(forms, "E2"))
  values <- form_examples[["E2"]]
  values$just_source <- ""
  expect_length(form_problems(fields, values), 0)
})

test_that("one-way ANOVA takes one mean per group, and the screen counts them", {
  v <- values_for("E18")
  spec <- build_spec(forms, "E18", fields_for("E18"), v)
  expect_identical(spec$template, "oneway_between")
  expect_identical(spec$variables$A$levels, list("None", "Neutral", "Praise"))
  expect_identical(spec$population$means, list(10, 11, 13))
  v$means <- "10, 13"
  expect_match(form_problems(fields_for("E18"), v), "should have 3 numbers, one for each name you gave", fixed = TRUE)
  v$means <- "10, 11, thirteen"
  expect_match(form_problems(fields_for("E18"), v), "every entry should be a number", fixed = TRUE)
})

test_that("regression: the question sets the template and the effect, and shows only its own fields", {
  zero <- c(list(Y_label = "Wellbeing score", question = "r2_zero", r2_given = "r2", r2 = "0.1", predictors = "5"), closing_ok)
  spec <- build_spec(forms, "E24", fields_for("E24"), zero)
  expect_identical(spec$template, "r2_zero")
  expect_identical(spec$target_test$effect, "r_squared")
  expect_identical(spec$population$predictors, 5L)
  expect_null(spec$population$r2_full)
  spec <- build_spec(forms, "E24", fields_for("E24"), values_for("E24"))
  expect_identical(spec$template, "r2_increase")
  expect_identical(spec$target_test$effect, "r_squared_change")
  expect_null(spec$population$r2)
  skip_without_engine()
  expect_identical(check_spec(build_spec(forms, "E24", fields_for("E24"), zero), fields_for("E24"), validate)$status, "ok")
})

test_that("two proportions: Fisher's exact test is a test version, with no formula or simulation choice", {
  fields <- fields_for("E5")
  v <- values_for("E5")
  z <- build_spec(forms, "E5", fields, c(v, list(calc_method = "exact", proportions_formula = "z_test")))
  expect_identical(z$target_test$method, "z_test")
  expect_identical(z$options$proportions_formula, "z_test")
  # The z test's formula choice needs the formula, not simulation.
  sim <- build_spec(forms, "E5", fields, c(v, list(calc_method = "simulation", proportions_formula = "z_test")))
  expect_identical(sim$options$method, "simulation")
  expect_null(sim$options$proportions_formula)
  # With Fisher's exact test both are hidden: it is pwrss's formula only.
  fisher <- build_spec(forms, "E5", fields, modifyList(v, list(method = "fisher_exact", calc_method = "simulation", proportions_formula = "arcsine")))
  expect_identical(fisher$target_test$method, "fisher_exact")
  expect_null(fisher$options$method)
  expect_null(fisher$options$proportions_formula)
  skip_without_engine()
  expect_identical(check_spec(fisher, fields, validate)$status, "ok")
})

test_that("a field can depend on several choices at once", {
  field <- list(id = "x", shown_if = list(list(field = "a", is = "1"), list(field = "b", is_not = "2")))
  expect_true(field_applies(field, list(a = "1", b = "3")))
  expect_false(field_applies(field, list(a = "1", b = "2")))
  expect_false(field_applies(field, list(a = "0", b = "3")))
  html <- as.character(field_ui(list(id = "x", label = "X", type = "text", shown_if = field$shown_if), list()))
  expect_match(html, "input.f_a == &#39;1&#39; &amp;&amp; input.f_b != &#39;2&#39;", fixed = TRUE)
})

test_that("a reason box is offered for any alpha (8 November 2026) and for a changed direction", {
  fields <- form_fields(form_groups(forms, "E2"))
  by_id <- function(id) Filter(function(f) identical(f$id, id), fields)[[1]]
  alpha_reason <- by_id("alpha_reason")
  alternative_reason <- by_id("alternative_reason")
  expect_true(field_applies(alpha_reason, list(alpha = "0.05")))
  expect_true(field_applies(alpha_reason, list(alpha = "0.01")))
  expect_false(field_applies(alpha_reason, list(method = "bayes_factor")))
  expect_false(field_applies(alternative_reason, list(alternative = "two_sided")))
  expect_true(field_applies(alternative_reason, list(alternative = "greater")))
  expect_true(isTRUE(alpha_reason$optional) && isTRUE(alternative_reason$optional))
  expect_equal(form_problems(fields, modifyList(form_examples[["E2"]], list(alpha = "0.01", alternative = "less"))), character())
})

test_that("ANCOVA takes adjusted means, one SD and the covariates' R-squared", {
  v <- values_for("E23")
  spec <- build_spec(forms, "E23", fields_for("E23"), v)
  expect_identical(spec$template, "oneway_ancova")
  expect_identical(spec$target_test$method, "ancova_f")
  expect_identical(spec$population$means, list(20, 18, 16))
  expect_identical(spec$population$r2_covariates, 0.36)
  expect_equal(spec$population$covariates, 1)
  v$r2_covariates <- "1"
  expect_match(form_problems(fields_for("E23"), v), "must be less than 1", fixed = TRUE)
  skip_without_engine()
  expect_identical(check_spec(spec, fields_for("E23"), validate)$status, "ok")
})

test_that("Welch's t-test is simulated by default, with pwrss's formula on request", {
  fields <- fields_for("E2")
  v <- values_for("E2")
  expect_identical(build_spec(forms, "E2", fields, c(v, list(welch_method = "simulation")))$options$method, "simulation")
  spec <- build_spec(forms, "E2", fields, c(v, list(welch_method = "exact")))
  expect_identical(spec$options$method, "exact")
  # With Student's test the Welch choice is hidden, and the basic choice applies.
  student <- modifyList(v, list(method = "student_t", welch_method = "simulation", calc_method = "exact"))
  expect_identical(build_spec(forms, "E2", fields, student)$options$method, "exact")
})

test_that("the generic tests ask for no sample size, and only t and z have a direction", {
  fields <- form_fields(form_groups(forms, "E50"))
  ids <- vapply(fields, `[[`, "", "id")
  expect_false(any(c("n", "n_max", "attrition") %in% ids))
  goal <- Filter(function(f) identical(f$id, "goal"), fields)[[1]]
  expect_setequal(names(goal$choices), c("power", "sensitivity"))
  shown <- function(id, test) field_applies(Filter(function(f) identical(f$id, id), fields)[[1]], list(generic_test = test, goal = "power"))
  expect_true(shown("df", "t")); expect_true(shown("df", "chi_square")); expect_false(shown("df", "f")); expect_false(shown("df", "z"))
  expect_true(shown("df1", "f")); expect_false(shown("df1", "t"))
  expect_true(shown("alternative", "z")); expect_false(shown("alternative", "chi_square"))
  # The noncentrality is needed for power, not for the noncentrality needed.
  v <- modifyList(form_examples$E50, list(ncp = ""))
  expect_match(form_problems(fields, v), "Noncentrality parameter", fixed = TRUE)
  expect_length(form_problems(fields, modifyList(v, list(goal = "sensitivity"))), 0)
  skip_without_engine()
  for (test in c("t", "f", "chi_square", "z")) {
    v <- modifyList(form_examples$E50, list(generic_test = test, df1 = "2", df2 = "40"))
    spec <- build_spec(forms, "E50", fields, v)
    expect_identical(spec$template, test)
    expect_identical(check_spec(spec, fields, validate)$status, "ok", label = test)
  }
})

test_that("'all of several' with explicit independence raises target power, not alpha", {
  fields <- form_fields(form_groups(forms, "E2", start = list(claim = "all")))
  values <- modifyList(form_examples[["E2"]], list(claim = "all", n_tests = "2", all_dependence = "independent", goal = "sample_size", power = "0.8"))
  expect_length(form_problems(fields, values), 0)
  spec <- build_spec(forms, "E2", fields, values)
  expect_equal(spec$target_test$alpha, 0.05)
  expect_equal(spec$goal$power, sqrt(0.8))
  expect_equal(spec$goal$power^2, 0.8)
  expect_match(claim_result_note(values, 0.05, "sample_size"), "0.8^(1/2) = 0.894 power", fixed = TRUE)
  expect_match(claim_result_note(values, 0.05, "sample_size"), "Francis & Thunell, 2021", fixed = TRUE)
  expect_match(writeup_claim(values, spec), "planned at power 0.8^(1/2) = 0.894", fixed = TRUE)
  # Power at a fixed sample size is left as it is, with the product as guidance.
  power_values <- modifyList(values, list(goal = "power", n = "100"))
  expect_null(build_spec(forms, "E2", fields, power_values)$goal$power)
  expect_match(claim_result_note(power_values, 0.05, "power"), "product of their powers", fixed = TRUE)
  # Other claims leave the target power alone.
  expect_equal(claim_power(0.8, list(claim = "any", n_tests = "3")), 0.8)
  expect_equal(claim_alpha(0.05, list(claim = "any", n_tests = "2")), 0.025)
})

test_that("observed power is allowed as an effect-size source, with a warning (decided 22 October 2026)", {
  expect_identical(setting_by_key(tree, "observed_power")$value, "warn")
  just <- Filter(function(f) f$id == "just_type", fields_for("E2"))[[1]]
  expect_true("own_study_result" %in% names(just$choices))
  html <- as.character(observed_power_warning_ui())
  expect_match(html, "input.f_just_type == &#39;own_study_result&#39;|input.f_just_type == 'own_study_result'")
  expect_match(html, "useless at best, misleading at worst", fixed = TRUE)
  expect_match(html, "Rubin, 2025, p. 14", fixed = TRUE)
  # The write-up, the reasoning line and the plan checker all name it.
  expect_match(writeup_source[["own_study_result"]], "observed power", fixed = TRUE)
  expect_match(reasoning_line(list(just_type = "own_study_result")), "observed power", fixed = TRUE)
  expect_true(any(grepl("observed power", plan_questions(list(just_type = "own_study_result", just_source = "x"), list()), fixed = TRUE)))
  # The engine's schema accepts it.
  schema <- readLines(file.path(repo_dir, "engine", "inst", "schema", "design.schema.json"))
  expect_true(any(grepl('"own_study_result"', schema, fixed = TRUE)))
})

# The input screen's sections (22 October 2026) ------------------------------

test_that("the input screen asks the goal first, keeps the effect size with its source, and folds the settings", {
  for (ep in form_ids) {
    groups <- form_groups(forms, ep)
    section <- vapply(groups, form_section, character(1))
    ids_in <- function(which) unlist(lapply(groups[section == which], function(g) vapply(g$fields, `[[`, "", "id")))
    expect_true("goal" %in% ids_in("goal"), label = ep)
    expect_true("just_type" %in% ids_in("effect"), label = ep)
    # Every effect size is in the effect section; nothing without a default
    # (that isn't optional) is folded away, except a field that appears only
    # when a setting is changed (the number of tests, for a claim about a set).
    effect_ids <- vapply(Filter(function(f) isTRUE(f$effect), form_fields(groups)), `[[`, "", "id")
    expect_true(all(effect_ids %in% ids_in("effect")), label = ep)
    for (f in unlist(lapply(groups[section == "settings"], `[[`, "fields"), recursive = FALSE)) {
      expect_true(!is.null(f[["default"]]) || isTRUE(f$optional) || !is.null(f$applies_if_claim), label = paste(ep, f$id))
    }
    html <- as.character(form_ui(tree, forms, ep, groups))
    headings <- regmatches(html, gregexpr("form-section-title\">[^<]+", html))[[1]]
    expect_match(headings[1], "1. Your goal", fixed = TRUE, label = ep)
    expect_match(html, "Your effect size, and where it comes from", fixed = TRUE)
    # The goal's section comes before the effect size's.
    expect_lt(regexpr("1. Your goal", html, fixed = TRUE), regexpr("Your effect size, and where it comes from", html), label = ep)
  }
})

test_that("the settings line shows each setting's value, and opens when one has been changed", {
  groups <- form_groups(forms, "E2")
  html <- as.character(form_ui(tree, forms, "E2", groups))
  expect_match(html, '<details class="form-settings">', fixed = TRUE)
  expect_match(html, 'data-setting-for="f_seed">1<', fixed = TRUE)
  expect_match(html, 'data-setting-for="f_attrition">none<', fixed = TRUE)
  expect_match(html, "Student", fixed = TRUE)
  changed <- as.character(form_ui(tree, forms, "E2", groups, values = list(seed = "42")))
  expect_match(changed, '<details class="form-settings" open>', fixed = TRUE)
  expect_match(changed, 'data-setting-for="f_seed">42<', fixed = TRUE)
})

test_that("the simulation accuracy sits in Settings and is named on its line when it applies", {
  for (ep in c("E18", "E2")) {
    html <- as.character(form_ui(tree, forms, ep, form_groups(forms, ep)))
    start <- regexpr('<details class="form-settings">', html, fixed = TRUE)
    settings <- substr(html, start, regexpr("Guess the answer first", html, fixed = TRUE))
    expect_match(settings, 'id="f_simulation_accuracy"', fixed = TRUE, label = ep)
    expect_match(settings, 'data-setting-for="f_simulation_accuracy">Standard<', fixed = TRUE, label = ep)
    # Outside Settings there is no simulation section.
    expect_equal(lengths(regmatches(html, gregexpr('id="f_simulation_accuracy"', html, fixed = TRUE))), 1, label = ep)
  }
  # On a card whose test is worked out by formula unless simulation is
  # chosen, the line names it only once simulation is chosen.
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  expect_match(html, '<span data-display-if="[^"]*welch_method[^"]*"[^>]*>\\s*\u00b7\\s*<span class="setting-item">\\s*Simulation: ', perl = TRUE)
})

test_that("power and N appear only for the goals that need them; optional fields say so", {
  f <- Filter(function(f) f$id == "n", form_fields(form_groups(forms, "E2")))[[1]]
  html <- as.character(field_ui(f, NULL))
  expect_match(html, "input.f_goal == &#39;power&#39; || input.f_goal == &#39;sensitivity&#39;|input.f_goal == 'power' \\|\\| input.f_goal == 'sensitivity'")
  expect_false(grepl("needed for", html, fixed = TRUE))
  att <- Filter(function(f) f$id == "attrition", form_fields(form_groups(forms, "E2")))[[1]]
  expect_match(as.character(field_ui(att, NULL)), "optional", fixed = TRUE)
  reason <- Filter(function(f) f$id == "power_reason", form_fields(form_groups(forms, "E2")))[[1]]
  expect_match(as.character(field_ui(reason, NULL)), "input.f_goal == &#39;sample_size&#39;|input.f_goal == 'sample_size'")
  goal <- Filter(function(f) f$id == "goal", form_fields(form_groups(forms, "E2")))[[1]]
  expect_false(grepl("(required)", as.character(field_ui(goal, NULL)), fixed = TRUE))
})

# Shorter labels and problems next to their fields (22 October 2026) ---------

test_that("problems are named by their field, so the screen can show them in place", {
  fields <- fields_for("E2")
  v <- values_for("E2"); v$d <- ""; v$power <- "1.5"
  problems <- form_problems(fields, v)
  expect_true(all(c("d", "power") %in% names(problems)))
  expect_match(problems[["d"]], "is empty", fixed = TRUE)
  expect_match(problems[["power"]], "must be less than 1", fixed = TRUE)
  code <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(code, 'session$sendCustomMessage("field_problems", as.list(by_field))', fixed = TRUE)
  expect_match(field_problems_js, "aria-invalid", fixed = TRUE)
  expect_match(field_problems_js, "folded.open = true", fixed = TRUE)
})

test_that("long labels are short, with the detail as help linked to the field", {
  fields <- fields_for("E2")
  just <- Filter(function(f) f$id == "just_source", fields)[[1]]
  html <- as.character(field_ui(just, NULL))
  # Optional since 11 November 2026: an empty reason no longer locks the write-up or the downloads.
  expect_match(html, "Why these numbers? (optional)", fixed = TRUE)
  expect_no_match(html, "needed to save or export", fixed = TRUE)
  expect_match(html, 'id="f_just_source_help"', fixed = TRUE)
  expect_match(html, 'aria-describedby="f_just_source_help_lead f_just_source_help"', fixed = TRUE)
  for (f in fields) expect_lt(nchar(f$label), 80, label = f$id)
  # The adjustment appears for one study's estimate, published or a
  # pilot, unless safeguard power or small telescopes is used instead; it
  # is optional, as every reasoning box is (S-02).
  adj <- Filter(function(f) f$id == "just_adjustment", fields)[[1]]
  expect_identical(adj$shown_if, list(list(field = "just_type", is_one_of = c("prior_study", "pilot_study")), list(field = "sg_use", is_not = "yes"),
    list(field = "sg_use", is_not = "telescopes")))
  expect_true(field_applies(adj, list(just_type = "pilot_study", sg_use = "no")))
  expect_false(field_applies(adj, list(just_type = "prior_study", sg_use = "telescopes")))
  expect_false(field_applies(adj, list(just_type = "meta_analysis")))
})

test_that("definitions and routine direction help use disclosures; scientific warnings stay in view", {
  groups <- form_groups(forms, "E2")
  html <- as.character(form_ui(tree, forms, "E2", groups))
  expect_match(html, 'data-label="What these terms mean: ', fixed = TRUE)
  # Each group's definitions name their terms, so no two summaries match.
  summaries <- regmatches(html, gregexpr('data-label="What these terms mean[^"]*"', html))[[1]]
  expect_false(anyDuplicated(summaries) > 0)
  expect_identical(terms_summary(c("a", "b", "c", "d")), "What these terms mean: a, b, c and more")
  expect_match(html, 'aria-label="Info: Your hypothesis"', fixed = TRUE)
  expect_match(html, direction_note, fixed = TRUE)
  # The observed-power warning is not folded.
  warning_at <- regexpr("observed-power-warning", html)
  expect_gt(warning_at, 0)
  expect_false(grepl("<details[^>]*>[^<]*<summary>[^<]*</summary>[^<]*<div[^>]*observed-power-warning", html))
})

# Help with the effect size (22 October 2026) --------------------------------

test_that("people unsure of their effect size get honest routes, never a suggested number", {
  e2 <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  # Below the "Don't know" prompt the list doesn't ask the same question again.
  expect_match(e2, "Four ways to a number you can defend", fixed = TRUE)
  expect_no_match(e2, "Not sure what number to put here?", fixed = TRUE)
  expect_match(e2, "Find the smallest effect my study could detect", fixed = TRUE)
  expect_match(e2, "the smallest effect your study could detect</a>", fixed = TRUE)
  # One line, not an info button beside a second "don't know" button.
  expect_no_match(e2, "Unknown effect size", fixed = TRUE)
  expect_match(e2, "pkEffectUnsure(true)", fixed = TRUE)
  expect_match(e2, "divide it by how much people usually vary", fixed = TRUE)
  # The smallest detectable effect is offered once, in view, not again in the list.
  expect_no_match(as.character(effect_help_ui(forms$forms$E2, form_groups(forms, "E2"))), "You don&#39;t know|You don't know")
  e3 <- as.character(form_ui(tree, forms, "E3", form_groups(forms, "E3")))
  expect_match(e3, "SD of the differences", fixed = TRUE)
  # 2 x 2 designs scale the entered pattern; the difference between conditional indirect effects can't.
  e7 <- as.character(effect_unsure_ui(forms$forms$E7))
  expect_match(e7, "pkEffectUnsure(false)", fixed = TRUE)
  expect_null(effect_unsure_ui(forms$forms$E38))
  expect_match(as.character(effect_help_ui(forms$forms$E38, form_groups(forms, "E38"))), "won&#39;t suggest one|won't suggest one")
  # The button sets two choices only: no effect-size box is filled.
  expect_match(effect_unsure_js, "set('f_goal', 'sensitivity')", fixed = TRUE)
  expect_false(grepl("f_d'|f_dz|f_r'|f_p1|f_p2", effect_unsure_js))
  # Effect sizes still start empty on every form.
  for (ep in form_ids) for (f in Filter(function(f) isTRUE(f$effect), form_fields(form_groups(forms, ep)))) expect_null(f[["default"]], label = paste(ep, f$id))
})

test_that("a choice's default note names only its source, and an empty draws setting says what it stands for", {
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  expect_no_match(html, "Starts at As Cohen", fixed = TRUE)
  fields <- form_fields(form_groups(forms, "E10"))
  draws <- Filter(function(f) identical(f$id, "ci_draws"), fields)[[1]]
  expect_equal(setting_value_text(draws, ""), "1,000 for Monte Carlo/ML bootstrap; 5,000 for OLS bootstrap")
})

test_that("example values in the help cite a source in refs.bib, by author and year", {
  bib <- paste(readLines(file.path(repo_dir, "engine", "inst", "citations", "refs.bib"), encoding = "UTF-8"), collapse = "\n")
  helps <- unlist(lapply(form_ids, function(ep) vapply(fields_for(ep), function(f) f$help %||% "", "")))
  cited <- regmatches(helps, regexpr("[A-Z][a-z]+ (&|and) [A-Z][a-z]+, [0-9]{4}", helps))
  expect_true(length(cited) > 0)
  for (c in unique(cited)) {
    first <- sub(" .*", "", c)
    year <- sub(".*, ", "", c)
    entries <- strsplit(bib, "\n@")[[1]]
    expect_true(any(grepl(paste0("author = [^\n]*", first), entries) & grepl(sprintf("year = {%s}", year), entries, fixed = TRUE)), info = c)
  }
  e33 <- vapply(fields_for("E33"), function(f) f$help %||% "", "")
  names(e33) <- vapply(fields_for("E33"), function(f) f$id, "")
  expect_true(all(grepl("Brysbaert & Stevens, 2018, Table 2", e33[c("difference", "sd_participant", "sd_item", "sd_residual")])))
})

test_that("an unexpected engine fault reaches users in plain words, not as R's own message", {
  fault <- function(...) stop("subscript out of bounds")
  checked <- check_spec(list(), list(), validate = fault)
  expect_identical(checked$status, "problems")
  expect_match(checked$problems, "something went wrong in its engine", fixed = TRUE)
  expect_no_match(checked$problems, "subscript")
  expect_match(whole_study_check(list(), validate = fault), "something went wrong in its engine", fixed = TRUE)
  out <- published_result(list(pub_design = "independent_t", pub_from = "t", pub_value = "2", pub_df = "20"), fault, fault)
  expect_match(out$problems, "something went wrong in its engine", fixed = TRUE)
  expect_no_match(out$problems, "subscript")
  # The engine's own problems still come through as written.
  own <- function(...) stop(structure(class = c("powerkit_spec_error", "powerkit_error", "error", "condition"),
    list(message = "This design spec has a problem:\n* Plain words.", call = NULL, problems = "Plain words.")))
  expect_identical(check_spec(list(), list(), validate = own)$problems, "Plain words.")
})

test_that("E33 with the conditions between participants drops the participant slope and builds a valid spec", {
  fields <- form_fields(form_groups(forms, "E33"))
  values <- modifyList(form_examples$E33, list(crossed_participants = "between_factor", goal = "power", n = "40"))
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false(any(vapply(applies, function(f) f$id, "") %in% c("sd_participant_slope", "r_participant")))
  expect_length(form_problems(applies, values), 0)
  spec <- build_spec(forms, "E33", fields, values)
  expect_identical(spec$variables$X$type, "between_factor")
  expect_null(spec$population$sd_participant_slope)
  validate <- engine_function("validate_spec")
  skip_if(is.null(validate), "engine not available")
  expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("the participants-and-items cards take a yes/no outcome: probabilities, no residual SD, and the Wald or likelihood-ratio test", {
  validate <- engine_function("validate_spec")
  cases <- list(
    E33 = list(outcome_type = "binary", probabilities = "0.7, 0.8", binary_test = "likelihood_ratio", difference = NULL, sd_residual = NULL),
    E63 = list(outcome_type = "binary", probabilities = "0.7, 0.8, 0.75", binary_test = "wald", means = NULL, sd_residual = NULL)
  )
  for (id in names(cases)) {
    fields <- form_fields(form_groups(forms, id))
    values <- modifyList(c(form_examples[[id]], list(goal = "power", n = "30")), cases[[id]])
    applies <- Filter(function(f) field_applies(f, values), fields)
    expect_false(any(vapply(applies, function(f) f$id, "") %in% c("difference", "means", "sd_residual")), label = id)
    expect_length(form_problems(applies, values), 0)
    spec <- build_spec(forms, id, fields, values)
    expect_identical(spec$variables$Y$type, "binary", label = id)
    expect_identical(spec$population$metric, "probability", label = id)
    expect_identical(spec$target_test$method, cases[[id]]$binary_test, label = id)
    if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
  }
  # A pair keeps its effect; the test is the yes/no one.
  fields <- form_fields(form_groups(forms, "E63"))
  values <- modifyList(c(form_examples$E63, list(goal = "power", n = "30")), cases$E63)
  spec <- build_spec(forms, "E63", fields, values)
  expect_identical(spec$target_test$effect, "pairwise")
  expect_identical(spec$target_test$method, "wald")
})

test_that("the meta-analysis card takes several effects per study: POMADE's inputs, and no I-squared, model or test question", {
  fields <- form_fields(form_groups(forms, "E61"))
  values <- modifyList(form_examples$E61, list(meta_question = "dependent_effects", effects_per_study = "4", meta_tau = "0.1",
    meta_omega = "0.05", meta_rho = "0.6", goal = "power", n = "20", i2 = NULL, meta_model = NULL, meta_test = NULL))
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false(any(c("i2", "meta_model", "meta_test") %in% vapply(applies, function(f) f$id, "")))
  expect_length(form_problems(applies, values), 0)
  spec <- build_spec(forms, "E61", fields, values)
  expect_identical(spec$template, "dependent_effects")
  expect_identical(spec$target_test$method, "rve_t")
  expect_equal(spec$population$rho, 0.6)
  validate <- engine_function("validate_spec")
  skip_if(is.null(validate), "engine not available")
  expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("the meta-analysis card takes a score moderator and the test of heterogeneity", {
  validate <- engine_function("validate_spec")
  fields <- form_fields(form_groups(forms, "E61"))
  cases <- list(
    meta_regression = list(meta_question = "meta_regression", meta_effect = "0.3", meta_slope = "0.15", meta_reg_test = "hartung_knapp",
      i2 = "0.3", meta_model = NULL, meta_test = NULL),
    heterogeneity = list(meta_question = "heterogeneity", meta_effect = "0.3", i2 = "0.5", meta_model = NULL, meta_test = NULL))
  for (name in names(cases)) {
    values <- modifyList(c(form_examples$E61, list(goal = "power", n = "20")), cases[[name]])
    applies <- Filter(function(f) field_applies(f, values), fields)
    expect_false(any(c("meta_model", "meta_test") %in% vapply(applies, function(f) f$id, "")), label = name)
    expect_length(form_problems(applies, values), 0)
    spec <- build_spec(forms, "E61", fields, values)
    expect_identical(spec$template, name)
    if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
  }
})

test_that("the two-level card takes a third level: a predictor on each larger group, its interaction with X, and the larger groups' SDs", {
  validate <- engine_function("validate_spec")
  fields <- form_fields(form_groups(forms, "E62"))
  values <- modifyList(c(form_examples$E62, list(goal = "power", n = "1600")),
    list(in_sites = "yes", Z_label = "School funding", b_Z = "0.3", b_XZ = "0.1", sd_site = "0.3", sd_site_slope = "0.1",
      groups_per_site = "4", three_level_effect = "site_interaction", two_level_effect = NULL))
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false("two_level_effect" %in% vapply(applies, function(f) f$id, ""))
  expect_length(form_problems(applies, values), 0)
  spec <- build_spec(forms, "E62", fields, values)
  expect_identical(spec$target_test$effect, "site_interaction")
  expect_equal(spec$population$groups_per_site, 4)
  expect_identical(spec$variables$Z$label, "School funding")
  if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("the two- and three-level cards take a yes/no outcome: probabilities, SDs on the log-odds scale, and the Wald or likelihood-ratio test", {
  validate <- engine_function("validate_spec")
  cases <- list(
    E62 = list(values = list(two_outcome = "binary", two_probability = "0.6", two_test = "wald", b_X = "0.3", b_W = "0.3", b_XW = "0.2",
      sd_group = "0.5", sd_group_slope = "0.2", sd_residual = NULL), hidden = "sd_residual", method = "wald"),
    E68 = list(values = list(three_outcome = "binary", three_probabilities = "0.5, 0.65", three_test = "likelihood_ratio",
      sd_site = "0.4", sd_group = "0.3", d = NULL, icc_site = NULL, icc_group = NULL),
      hidden = c("d", "icc_site", "icc_group", "icc_effect_site"), method = "likelihood_ratio")
  )
  for (id in names(cases)) {
    fields <- form_fields(form_groups(forms, id))
    values <- modifyList(c(form_examples[[id]], list(goal = "power", n = if (id == "E62") "400" else "1600")), cases[[id]]$values)
    applies <- Filter(function(f) field_applies(f, values), fields)
    expect_false(any(vapply(applies, function(f) f$id, "") %in% cases[[id]]$hidden), label = id)
    expect_length(form_problems(applies, values), 0)
    spec <- build_spec(forms, id, fields, values)
    expect_identical(spec$variables$Y$type, "binary", label = id)
    expect_identical(spec$population$metric, "probability", label = id)
    expect_identical(spec$target_test$method, cases[[id]]$method, label = id)
    if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
  }
})

test_that("the meta-analysis card tests subgroups: the kinds' effects go to the engine's subgroups template", {
  fields <- form_fields(form_groups(forms, "E61"))
  values <- modifyList(form_examples$E61, list(meta_question = "subgroups", meta_effects = "0.2, 0.5", meta_effect = NULL,
    goal = "power", n = "20"))
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false("meta_effect" %in% vapply(applies, function(f) f$id, ""))
  expect_length(form_problems(applies, values), 0)
  spec <- build_spec(forms, "E61", fields, values)
  expect_identical(spec$template, "subgroups")
  expect_identical(spec$target_test$effect, "moderator")
  expect_equal(unlist(spec$population$effects), c(0.2, 0.5))
  validate <- engine_function("validate_spec")
  skip_if(is.null(validate), "engine not available")
  expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("the 'still needed' line counts the fields the check would ask for", {
  for (ep in form_ids) {
    groups <- form_groups(forms, ep)
    html <- as.character(form_ui(tree, forms, ep, groups))
    for (f in form_fields(groups)) {
      needed <- isTRUE(f$required) || isTRUE(f$effect) || !is.null(f$needed_for) || !is.null(f$needed_if_just)
      tag <- regmatches(html, regexpr(sprintf("<(input|select|textarea) [^>]*id=\"f_%s\"[^>]*>", f$id), html, perl = TRUE))
      marked <- grepl("data-needed=", tag, fixed = TRUE)
      expect_equal(marked, needed, label = paste(ep, f$id))
      # An effect size that may stay empty says for which goals.
      if (isTRUE(f$effect) && length(f$optional_for)) {
        expect_match(tag, sprintf("data-optional-for=\"%s\"", paste(f$optional_for, collapse = " ")), fixed = TRUE, label = paste(ep, f$id))
      }
    }
  }
  expect_match(as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2"))), "id=\"form_needed\"", fixed = TRUE)
  # The same exception as effect_optional(): no effect size to justify.
  expect_match(needed_js, "value('f_just_type') === 'none'", fixed = TRUE)
})

test_that("names that are all optional fold away, and open once one is filled in", {
  groups <- form_groups(forms, "E2")
  html <- as.character(form_ui(tree, forms, "E2", groups))
  expect_match(html, "<details class=\"form-names\">", fixed = TRUE)
  expect_match(html, "and the outcome (optional)", fixed = TRUE)
  name_id <- Filter(function(f) grepl("_label$", f$id), form_fields(groups))[[1]]$id
  filled <- as.character(form_ui(tree, forms, "E2", groups, values = stats::setNames(list("Condition"), name_id)))
  expect_match(filled, "<details class=\"form-names\" open>", fixed = TRUE)
  # Where a name is needed (the groups of a one-way ANOVA), the box stays open.
  expect_no_match(as.character(form_ui(tree, forms, "E18", form_groups(forms, "E18"))), "form-names", fixed = TRUE)
})

test_that("the precision card takes a raw mean difference, an odds ratio, an ICC and a regression coefficient", {
  validate <- engine_function("validate_spec")
  cases <- list(
    mean_difference = list(estimate = "mean_difference", X_label = "Group", X_level1 = "Control", X_level2 = "Treatment", Y_label = "Blood pressure",
      mean_difference = "5", mean_sd = "12"),
    odds_ratio = list(estimate = "odds_ratio", X_label = "Group", X_level1 = "Control", X_level2 = "Treatment", Y_label = "Recovered",
      or_p1 = "0.3", or_p2 = "0.45", or_method = "indip_smooth"),
    icc = list(estimate = "icc", Y_label = "Symptom rating", icc = "0.7", icc_raters = "3"),
    regression_coefficient = list(estimate = "regression_coefficient", P_label = "Sleep quality", Y_label = "Wellbeing", reg_b = "0.25",
      reg_r2 = "0.3", reg_r2_predictor = "0.2", reg_predictors = "4")
  )
  for (name in names(cases)) {
    fields <- form_fields(form_groups(forms, "E46"))
    values <- c(cases[[name]], list(goal = "precision_n", width = "0.5", conf_level = "0.95", width_target = "expected"), closing_ok)
    applies <- Filter(function(f) field_applies(f, values), fields)
    expect_length(form_problems(applies, values), 0)
    spec <- build_spec(forms, "E46", fields, values)
    expect_identical(spec$template, name)
    if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
  }
})

test_that("the precision card takes a risk difference, a mean, a paired difference and kappa, and runs each", {
  validate <- engine_function("validate_spec")
  run <- engine_function("run_spec")
  cases <- list(
    risk_difference = list(estimate = "risk_difference", X_label = "Group", X_level1 = "Control", X_level2 = "Treatment", Y_label = "Recovered",
      rd_p1 = "0.1", rd_p2 = "0.2", rd_method = "newcombe", width = "0.1"),
    mean = list(estimate = "mean", Y_label = "Reaction time", mean_value = "1.05", mean_one_sd = "0.32", width = "0.1"),
    paired_mean_difference = list(estimate = "paired_mean_difference", T_label = "Time", T_level1 = "Before", T_level2 = "After",
      Y_label = "Blood pressure", pd_difference = "6.6", pd_sd = "6", width = "5.12"),
    kappa = list(estimate = "kappa", Y_label = "Diagnosis", K_levels = "Absent, Present", k_proportions = "0.7, 0.3", k_raters = "2",
      k_kappa = "0.4", width = "0.1")
  )
  expected_n <- c(risk_difference = 776L, mean = 160L, paired_mean_difference = 24L, kappa = 1547L)
  for (name in names(cases)) {
    fields <- form_fields(form_groups(forms, "E46"))
    values <- c(cases[[name]], list(goal = "precision_n", conf_level = "0.95"), closing_ok)
    applies <- Filter(function(f) field_applies(f, values), fields)
    expect_length(form_problems(applies, values), 0)
    spec <- build_spec(forms, "E46", fields, values)
    expect_identical(spec$template, name)
    if (!is.null(validate)) {
      expect_s3_class(validate(spec), "powerkit_spec")
      result <- run(spec)
      expect_identical(result$precision$n, expected_n[[name]], label = name)
      words <- precision_sentences(spec, result)
      expect_match(words[["headline"]], "expected to be no wider than", fixed = TRUE)
    }
  }
})

test_that("the participants-and-items card can plan the number of items for a fixed number of participants", {
  validate <- engine_function("validate_spec")
  fields <- form_fields(form_groups(forms, "E33"))
  values <- modifyList(c(form_examples$E33, list(goal = "sample_size", power = "0.8")),
    list(plan_unit = "items", participants = "30", items = NULL))
  applies <- Filter(function(f) field_applies(f, values), fields)
  expect_false("items" %in% vapply(applies, function(f) f$id, ""))
  expect_length(form_problems(applies, values), 0)
  spec <- build_spec(forms, "E33", fields, values)
  expect_identical(spec$goal$unit, "items")
  expect_equal(spec$population$participants, 30)
  expect_null(spec$population$items)
  if (!is.null(validate)) expect_s3_class(validate(spec), "powerkit_spec")
})

test_that("the mixed ANOVA forms take unequal groups and then leave out the exact method", {
  v <- values_for("E8")
  v$group_sizes <- "unequal"; v$g1 <- 1; v$g2 <- 2
  spec <- build_spec(forms, "E8", fields_for("E8"), v)
  expect_equal(unlist(spec$options$group_ratio), c(1, 2))
  expect_null(spec$options$method)
  v <- values_for("E55")
  v$group_sizes <- "unequal"; v$group_ratio <- "2, 1"
  spec <- build_spec(forms, "E55", fields_for("E55"), v)
  expect_equal(unlist(spec$options$group_ratio), c(2, 1))
  expect_null(spec$options$method)
  expect_identical(build_spec(forms, "E55", fields_for("E55"), values_for("E55"))$options$method, "exact")
})

test_that("a number in place of names stands for that many groups, conditions or categories", {
  v <- values_for("E18")
  v$A_levels <- "3"
  fields <- fields_for("E18")
  expect_length(form_problems(fields, v), 0)
  spec <- build_spec(forms, "E18", fields, v)
  expect_identical(spec$variables$A$levels, list("Group 1", "Group 2", "Group 3"))
  # The count must match the means, as names do.
  v$A_levels <- "4"
  expect_match(form_problems(fields, v)[["means"]], "should have 4 numbers")
  # One is not enough; names still work as before.
  v$A_levels <- "1"
  expect_match(form_problems(fields, v)[["A_levels"]], "at least two")
  v$A_levels <- "Low, Mid, High"
  expect_identical(build_spec(forms, "E18", fields, v)$variables$A$levels, list("Low", "Mid", "High"))
  # Every levels field of a variable says so, with a word that fits it.
  for (ep in form_ids) for (f in fields_for(ep)) {
    if (level_count_field(f)) {
      expect_match(f$help, "Or just how many there are", fixed = TRUE, label = paste(ep, f$id))
      expect_true(f$level_prefix %in% c("Group", "Condition", "Category", "Time", "Level"))
    }
  }
  # A count gives a valid spec on every screen with a levels field.
  for (ep in form_ids) {
    v <- values_for(ep)
    f <- fields_for(ep, as.integer(v$n_mediators %||% 2))
    lv <- Filter(function(x) level_count_field(x) && !blank(v[[x$id]]), f)
    if (!length(lv)) next
    for (x in lv) v[[x$id]] <- as.character(length(parse_levels(v[[x$id]])))
    problems <- form_problems(f, v)
    problems <- problems[!names(problems) %in% c("comparison")]
    expect_length(problems, 0)
  }
})

test_that("means in SD units fill in an SD of 1 and hide it, and empty headings hide with their fields", {
  v <- values_for("E18")
  v$metric <- "standardised"
  v$sd <- NULL
  fields <- fields_for("E18")
  sd_field <- Filter(function(f) identical(f$id, "sd"), fields)[[1]]
  expect_false(field_applies(sd_field, v))
  expect_length(form_problems(fields, v), 0)
  spec <- build_spec(forms, "E18", fields, v)
  expect_identical(spec$population$sd, 1)
  # Every screen with the choice of units and one SD hides it the same way.
  for (ep in form_ids) {
    f <- fields_for(ep)
    ids <- vapply(f, function(x) x$id %||% "", character(1))
    if (all(c("metric", "sd") %in% ids)) {
      sd_field <- f[[which(ids == "sd")]]
      expect_false(field_applies(sd_field, list(metric = "standardised")), label = ep)
    }
  }
  # "The SD" box: all its fields depend on choices, so the box does too.
  sd_group <- Filter(function(g) identical(g$input, "The SD"), form_groups(forms, "E18"))[[1]]
  js <- group_shown_js(sd_group)
  expect_match(js, "input.f_metric != 'standardised'", fixed = TRUE)
  expect_match(js, "input.f_metric != 'eta_squared'", fixed = TRUE)
  expect_match(as.character(group_ui(tree, sd_group, list(), 1)), "data-display-if", fixed = TRUE)
  # A box with a field that is always shown is never hidden.
  names_group <- form_groups(forms, "E18")[[1]]
  expect_null(group_shown_js(list(fields = list(list(id = "x"), list(id = "y", shown_if = list(field = "a", is = "b"))))))
})

test_that("the input screens read plainly: optional names on the card, a test question, and default notes with a subject", {
  # The card says the names are optional, as the input screen does.
  expect_true("Names of the two groups and the outcome" %in% optional_input_lines(forms, "E2"))
  expect_false("The size of group 2 relative to group 1 (1 = equal)" %in% optional_input_lines(forms, "E2"))
  card <- as.character(card_ui(tree, "E2", forms = forms))
  expect_match(card, "Names of the two groups and the outcome (optional)", fixed = TRUE)
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  # The test-version box asks a question, not the card's list of tests.
  expect_match(html, "Which test you&#39;ll run|Which test you'll run")
  expect_no_match(html, "<legend class=\"h6\">Student&#39;s or Welch&#39;s", fixed = TRUE)
  # A pre-selected choice and an empty box carry no line about how they
  # start (11 November 2026): only a number filled in to start with does.
  expect_no_match(html, "Selected to start with:", fixed = TRUE)
  expect_no_match(html, "Not filled in for you.", fixed = TRUE)
  expect_no_match(html, "Empty on every card", fixed = TRUE)
  # No developer wording in a default's note.
  for (ep in names(forms$forms)) for (f in form_fields(form_groups(forms, ep))) if (!is.null(f$default_source))
    expect_no_match(short_source(f$default_source), "design spec|decided on", label = paste(ep, f$id))
  # Simulation guidance uses the same named info disclosure as other notes.
  acc <- as.character(group_ui_build(tree, simulation_accuracy_group(forms, "E2")[[1]], list(), 1))
  expect_match(acc, 'aria-label="Info: Simulation accuracy"', fixed = TRUE)
  expect_match(acc, "More simulations don't guarantee", fixed = TRUE)
})

test_that("the cross-lagged panel screen builds a valid spec with its names left empty", {
  v <- values_for("E74")
  v$X_label <- ""
  v$Y_label <- ""
  fields <- fields_for("E74")
  spec <- build_spec(forms, "E74", fields, v)
  expect_equal(c(spec$variables$X$label, spec$variables$Y$label), c("X", "Y"))
  expect_silent(powerkit::validate_spec(spec))
})

test_that("a justified significance level is not offered with a Bayes factor test, and is refused in words if chosen", {
  fields <- fields_for("E2")
  goal <- Filter(function(f) f$id == "goal", fields)[[1]]
  expect_false(is.null(goal$choices_shown_if$justified_alpha))
  html <- as.character(field_ui(goal, ""))
  expect_match(html, "bayes_factor", fixed = TRUE)
  method <- offers_bayes_factor(forms$forms$E2)
  values <- stats::setNames(list("justified_alpha", "bayes_factor"), c("goal", method))
  problems <- form_problems(list(goal), values)
  expect_match(problems[["goal"]], "isn't available with the other answers", fixed = TRUE)
  values[[method]] <- "student_t"
  expect_length(form_problems(list(goal), values), 0)
  # The planning line has a Bayes factor wording, and no engine function
  # names reach the checker's messages.
  expect_match(as.character(planning_decision_ui(forms$forms$E2)), "evidence at the threshold", fixed = TRUE)
  code <- readLines(file.path(routing_dir, "R", "forms_ui.R"))
  expect_false(any(grepl("validate_spec()", code[!grepl("^\\s*#", code)], fixed = TRUE)))
})

test_that("engine messages name the screen's settings, and drop sentences about settings it doesn't show", {
  accuracy <- list(id = "simulation_accuracy", label = "How precise should the simulation be?")
  msg <- "The sample size search could not pin down the required n: the simulated power didn't settle near the target. Try more replications ('options > nrep') or another seed."
  expect_match(plain_engine_message(msg, list(accuracy)), "“How precise should the simulation be?”", fixed = TRUE)
  big <- "This effect is so large that 4 or fewer participants reach the target power, and exact calculation can't go lower here: check that the effect size is right. To find the smallest n anyway, set 'options > method' to 'simulation'."
  plain <- plain_engine_message(big, list())
  expect_match(plain, "check that the effect size is right.", fixed = TRUE)
  expect_no_match(plain, "options >", fixed = TRUE)
  expect_identical(plain_engine_message("A target power of 0.9999 is too close to 100%.", list()), "A target power of 0.9999 is too close to 100%.")
})

test_that("which test you'll run is in view on every card that offers more than one", {
  for (ep in names(forms$forms)) {
    for (g in form_groups(forms, ep)) {
      if (length(g$fields) && identical(g$fields[[1]]$label, "Test version") && length(g$fields[[1]]$choices) > 1) {
        expect_identical(form_section(g), "study", label = ep)
      }
    }
  }
})

test_that("the Bayes factor threshold starts empty with 10 one click away, a reason for the write-up and a prompt on the prior", {
  for (ep in names(forms$forms)) {
    fields <- fields_for(ep)
    k <- Filter(function(f) identical(f$id, "evidence_threshold"), fields)
    if (!length(k)) next
    expect_null(k[[1]][["default"]], label = ep)
    expect_equal(k[[1]]$usual, 10, label = ep)
    reason <- Filter(function(f) identical(f$id, "evidence_reason"), fields)
    expect_length(reason, 1)
    expect_identical(reason[[1]]$shown_if, k[[1]]$shown_if, label = ep)
    priors <- Filter(function(f) f$id %in% prior_ids, fields)
    expect_true(length(priors) >= 1, label = ep)
    expect_match(priors[[1]]$prompt, "Does this default fit your field?", fixed = TRUE)
  }
  v <- list(evidence_threshold = "30", evidence_reason = "the claim contradicts an established finding.", method = "bayes_factor")
  fields <- fields_for("E1")
  expect_identical(writeup_choices(fields, v), "The evidence threshold, BF10 ≥ 30, was chosen because the claim contradicts an established finding.")
  # With no reason given, the paragraph states the value alone.
  expect_length(writeup_choices(fields, list(evidence_threshold = "10", method = "bayes_factor", alpha = "0.05")), 0)
})

test_that("a missing backend's install advice is replaced on the online app", {
  msg <- "This analysis needs the R package 'WRS2', which isn't installed. Install it with install.packages(\"WRS2\"), then run it again."
  online <- plain_engine_message(msg, list(), local = FALSE)
  expect_match(online, "isn't available on the online app right now", fixed = TRUE)
  expect_match(online, "'WRS2'", fixed = TRUE)
  expect_no_match(online, "install.packages", fixed = TRUE)
  expect_identical(plain_engine_message(msg, list(), local = TRUE), msg)
  two <- "This analysis needs the R packages 'a' and 'b', which aren't installed. Install them with install.packages(c(\"a\", \"b\")), then run it again."
  expect_match(online_package_message(two, local = FALSE), "packages it needs ('a' and 'b') aren't installed there", fixed = TRUE)
  expect_identical(online_package_message("Some other problem.", local = FALSE), "Some other problem.")
})

test_that("headings and labels are the same with explanations on or off, and the effect's boxes are named", {
  # With explanations off, boxes and fields were renamed, so two effect
  # boxes shared the heading "Effect size" and labels differed between
  # modes; labelling every box with an effect field "Effect size: ..."
  # was wrong for SDs and variance components (17 November 2026).
  html <- as.character(form_ui(tree, forms, "E54", form_groups(forms, "E54")))
  # (The screen's title still swaps to the analysis's standard name.)
  boxes <- c(regmatches(html, gregexpr("<legend[^>]*>.*?</legend>", html))[[1]],
             regmatches(html, gregexpr("<label[^>]*>.*?</label>", html))[[1]])
  expect_false(any(grepl("name-tech|name-plain", boxes)))
  legends <- gsub("<[^>]+>", "", regmatches(html, gregexpr("<legend[^>]*>.*?</legend>", html))[[1]])
  expect_true("The expected mean in each condition" %in% legends)
  expect_false(any(grepl("^Effect size:", legends)))
  expect_false(anyDuplicated(legends[nzchar(legends)]) > 0)
  expect_match(html, "the effect size is set by what you enter in the boxes headed \u201cThe expected mean in each condition\u201d, \u201cThe SD\u201d and \u201cThe correlation between any two conditions\u201d.", fixed = TRUE)
  # A box whose fields each depend on the test still counts when they
  # show with the default answers (the one-way ANOVA's SD).
  expect_match(as.character(form_ui(tree, forms, "E18", form_groups(forms, "E18"))),
    "boxes headed \u201cThe expected group means\u201d and \u201cThe SD\u201d.", fixed = TRUE)
  one <- as.character(form_ui(tree, forms, "E25", form_groups(forms, "E25")))
  expect_no_match(one, "the effect size goes in the box headed", fixed = TRUE)
  # Field labels are the full ones in both modes; the short ones name
  # fields only in the "still needed" line.
  e2 <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  expect_no_match(e2, "Effect-size source", fixed = TRUE)
  # The screen names the analysis by its standard name too.
  e18 <- as.character(form_ui(tree, forms, "E18", form_groups(forms, "E18")))
  expect_match(e18, "Standard name:\\s*<strong>One-way between-subjects ANOVA</strong>")
})

test_that("a field shown only for some choices clears its box's floated heading", {
  # Shiny's conditional wrapper has display: contents, so clearing the
  # wrapper alone left such a field beside the heading (17 November 2026).
  css <- paste(readLines(file.path(routing_dir, "app.R")), collapse = "\n")
  expect_match(css, "fieldset.form-group-box > legend.h6 ~ .shiny-panel-conditional > *", fixed = TRUE)
})

test_that("engine messages name fields and choices as the screen shows them", {
  # A choice named by its value, for a field the message names.
  e2 <- fields_for("E2")
  msg <- plain_engine_message("'target_test > alternative' is 'less', but the effect you specified goes the other way; use 'two_sided', or check the population values.", e2)
  expect_match(msg, "is “Negative only”", fixed = TRUE)
  expect_match(msg, "use “Either direction”", fixed = TRUE)
  expect_no_match(msg, "'", fixed = TRUE)
  # A second field named by the last part of its path.
  e26 <- fields_for("E26")
  msg <- plain_engine_message("'population > p_first_only' and 'p_second_only' add up to 1.2, but together they can't be more than 1.", e26)
  expect_no_match(msg, "p_second_only", fixed = TRUE)
  expect_match(msg, "second condition only", fixed = TRUE)
  # A pair of values entered in two fields, named by their parent.
  e38 <- fields_for("E38")
  msg <- plain_engine_message("'target_test > w_values' must be two different values of W.", e38)
  expect_match(msg, "“The lower value of W, in SDs from its mean” and “The higher value of W, in SDs from its mean”", fixed = TRUE)
  # A code-like value in double quotes, unique on the screen, is named too.
  msg <- plain_engine_message("The joint test of both parts (\"rate_and_zero\") has no direction: make it two-sided, or test one part.", fields_for("E28"))
  expect_no_match(msg, "rate_and_zero", fixed = TRUE)
  expect_match(msg, "Both parts", fixed = TRUE)
  # The moderation cards' impossible correlations name the fields.
  e9 <- fields_for("E9")
  msg <- plain_engine_message(paste("Make one or more of the correlations with Y ('population > r_X_Y', 'r_W_Y' and 'r_XW_Y') smaller,",
    "or change the correlation of X with W ('r_X_W')."), e9)
  expect_no_match(msg, "r_X_Y|r_W_Y|r_XW_Y|r_X_W")
})

test_that("the SEM card's item count stays where semPower counts degrees of freedom quickly", {
  items <- Filter(function(f) identical(f$id, "indicators"), fields_for("E37"))[[1]]
  expect_identical(items$max, 100L)
  expect_match(form_problems(fields_for("E37"), modifyList(form_examples$E37, list(indicators = "120"))), "at most 100", fixed = TRUE)
})

test_that("every info button has something to show, and the optional sections share one card", {
  for (ep in c("E1", "E2", "E18")) {
    html <- as.character(form_ui(tree, forms, ep, form_groups(forms, ep)))
    # An info button whose panel would open empty is not drawn.
    expect_no_match(html, '<div id="[^"]*_info_body" class="explanation-content">\\s*</div>', perl = TRUE, label = ep)
    # The assumptions, Settings and guess rows sit in one card, Settings
    # with its summary still showing.
    extras <- regexpr('<div class="form-extras">', html, fixed = TRUE)
    expect_gt(extras, 0, label = ep)
    expect_gt(regexpr('<details class="form-settings">', html, fixed = TRUE), extras, label = ep)
    expect_gt(regexpr('<details class="form-guess">', html, fixed = TRUE), extras, label = ep)
  }
  html <- as.character(form_ui(tree, forms, "E1", form_groups(forms, "E1")))
  expect_no_match(html, 'id="f_effect_units_info"', fixed = TRUE)
})

test_that("a field's guide doesn't repeat the field's own help as its meaning", {
  d <- Filter(function(f) identical(f$id, "d"), fields_for("E2"))[[1]]
  guide <- as.character(input_guide_ui(d))
  expect_no_match(guide, "<dt>Meaning</dt>", fixed = TRUE)
  expect_match(guide, "<dt>Example</dt>", fixed = TRUE)
})

test_that("an info button shows its explanation straight away, never another closed fold", {
  # Pressing a field's or a box's info button used to open only a second
  # closed line ("What this means and where to find it") to press again.
  skip_if_not_installed("xml2")
  for (ep in form_ids) {
    html <- as.character(form_ui(tree, forms, ep, form_groups(forms, ep)))
    doc <- xml2::read_html(html)
    nested <- xml2::xml_find_all(doc, "//details[contains(concat(' ', normalize-space(@class), ' '), ' explanation-help ')]//details")
    expect_length(nested, 0)
  }
  d <- Filter(function(f) identical(f$id, "d"), fields_for("E2"))[[1]]
  expect_no_match(as.character(input_guide_ui(d)), "<details", fixed = TRUE)
})

test_that("with explanations off, a form box's one info button opens its fields' explanations", {
  # The corner button covers field and box explanations, and the per-field
  # buttons inside such a box are hidden.
  expect_match(terms_js, "details.explanation-help.field-more, details.explanation-help.group-more", fixed = TRUE)
  css <- paste(readLines(test_path("..", "..", "app.R"), warn = FALSE), collapse = "\n")
  expect_match(css, ".terms-mode .box-has-info .explanation-help.field-more > summary", fixed = TRUE)
})

test_that("wording that only restates a heading or a title is not shown", {
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  # A one-question box's heading that restates its question is for screen
  # readers only; one that adds something stays.
  expect_match(html, '<legend class="visually-hidden">Your hypothesis</legend>', fixed = TRUE)
  expect_true(legend_repeats_question("Random seed", list(fields = list(list(label = "Random seed")))))
  expect_false(legend_repeats_question("X's groups or conditions, the first the reference group",
    list(fields = list(list(label = "X's groups or conditions")))))
  expect_false(legend_repeats_question("Which mediation analysis will you run?",
    list(fields = list(list(label = "Estimation and confidence interval")))))
  # The goal and direction buttons' lines say what each needs or means,
  # not the title again.
  notes <- goal_button_notes(forms$forms$E2, list(sample_size = "", power = "", sensitivity = ""))
  expect_identical(notes$power, "Give the sample size you have or can afford")
  expect_match(notes$sample_size, "effect you expect", fixed = TRUE)
  expect_match(html, "data-notes=", fixed = TRUE)
  # A field with help of its own doesn't repeat it as a general meaning.
  power <- Filter(function(f) identical(f$id, "power"), form_fields(closing_groups(forms, "E2")))[[1]]
  expect_no_match(as.character(input_guide_ui(power)), "<dt>Meaning</dt>", fixed = TRUE)
  # A count of people says it is counted after dropout, and no count's
  # example is about pairs unless it counts pairs.
  n <- input_guide(list(id = "n", type = "number", label = "Number of participants analysed"))
  expect_match(n$meaning, "after exclusions and dropout", fixed = TRUE)
  expect_no_match(n$example, "pairs", fixed = TRUE)
})

test_that("a box's info button sits in the box's flow and covers its choice notes", {
  # The button is placed first in the box and floated, so the question
  # beside it wraps instead of running under it, and it counts only the
  # notes the reader can see.
  expect_match(terms_js, "box.insertBefore(btn, box.firstChild)", fixed = TRUE)
  expect_match(terms_js, "d.closest(boxSel) === box && shown(d)", fixed = TRUE)
  css <- paste(readLines(test_path("..", "..", "app.R"), warn = FALSE), collapse = "\n")
  expect_match(css, ".terms-mode .box-info { display: inline-flex; float: right;", fixed = TRUE)
  expect_no_match(css, ".terms-mode .box-info { display: inline-flex; position: absolute;", fixed = TRUE)
  # A choice's note is one of its box's explanations, not a second button.
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  expect_match(html, 'class="explanation-help field-more choice-more"', fixed = TRUE)
})

test_that("the smallest-effect note shows only for that goal, and a box's terms are one of its explanations", {
  html <- as.character(form_ui(tree, forms, "E2", form_groups(forms, "E2")))
  expect_match(html, "data-display-if=\"input.f_goal == &#39;sensitivity&#39; || input.f_goal == &#39;sensitivity_curve&#39;\"", fixed = TRUE)
  expect_match(html, 'class="explanation-help field-more terms-more"', fixed = TRUE)
  expect_no_match(html, '<details class="form-terms">', fixed = TRUE)
})

test_that("ANOVA and ANCOVA screens ask first how the effect is given, and show the effect size the means and SD give", {
  for (ep in c("E7", "E8", "E18", "E21", "E22", "E23", "E54", "E55", "E56")) {
    groups <- form_groups(forms, ep)
    route <- Filter(function(g) identical(g$title, "How you'll give the effect"), groups)
    expect_length(route, 1)
    metric <- Filter(function(f) identical(f$id, "metric"), route[[1]]$fields)[[1]]
    expect_equal(metric$label, "How you'll give the effect", label = ep)
    expect_setequal(names(metric$choices), c("raw", "standardised", "eta_squared"))
    expect_null(metric[["default"]], label = ep)
    # The route's box comes before the means, and the means keep their card line.
    at <- which(vapply(groups, function(g) identical(g$title, "How you'll give the effect"), logical(1)))
    expect_false(is.null(groups[[at + 1]]$input), label = ep)
    expect_true(any(vapply(groups[[at + 1]]$fields, function(f) grepl("^population\\.means", f$path %||% ""), logical(1))), label = ep)
    html <- as.character(form_ui(tree, forms, ep, groups))
    expect_match(html, "implied_effect", fixed = TRUE)
    expect_match(html, "Source of the numbers above", fixed = TRUE)
  }
  # Screens that take an effect size directly have no such line.
  expect_no_match(as.character(form_ui(tree, forms, "E4", form_groups(forms, "E4"))), "implied_effect", fixed = TRUE)
  line <- function(implied, values) gsub("<[^>]+>", "", as.character(implied_effect_text(implied, values)))
  expect_match(line(list(name = "Cohen's f", value = 0.2079, eta_squared = 0.0414), list(metric = "raw")),
    "these means and SD give Cohen's f = 0.21 (partial eta-squared 0.041) for the effect you test.", fixed = TRUE)
  expect_match(line(list(name = "Cohen's f", value = 0.26, eta_squared = 0.0632, adjusted = TRUE), list(metric = "raw")),
    "after adjusting for the covariates", fixed = TRUE)
  expect_match(line(list(name = "Cohen's d", value = 0.5), list(effect_units = "raw")), "give Cohen's d = 0.50.", fixed = TRUE)
  expect_match(line(NULL, list(metric = "standardised")), "Once the means and SD are filled in", fixed = TRUE)
  expect_match(line(list(name = "Cohen's f", value = 0.2526, eta_squared = 0.06, given = "eta_squared"), list(metric = "eta_squared")),
    "a partial eta-squared of 0.060 is Cohen's f = 0.25.", fixed = TRUE)
  expect_null(implied_effect_text(NULL, list(effect_units = "standardised")))
  expect_null(implied_effect_text(NULL, list(metric = "eta_squared")))
})

test_that("the effect-size route is offered only where the engine takes it, and its conversion appears once", {
  # The Jonckheere-Terpstra trend test needs the means.
  metric <- Filter(function(f) identical(f$id, "metric"), form_fields(form_groups(forms, "E64")))[[1]]
  expect_false("eta_squared" %in% names(metric$choices))
  # Three factors: only when every factor is between participants.
  metric <- Filter(function(f) identical(f$id, "metric"), form_fields(form_groups(forms, "E56")))[[1]]
  expect_equal(metric$choices_shown_if$eta_squared, list(list(field = "within", is = "none")))
  # The conversion fills partial eta-squared, never the correlation between measurements.
  for (ep in c("E7", "E8", "E18", "E21", "E22", "E23", "E54", "E55", "E56")) {
    ids <- vapply(form_fields(form_groups(forms, ep)), `[[`, "", "id")
    expect_false(anyDuplicated(ids) > 0, label = ep)
  }
})

test_that("a names box puts each factor with its levels on one row", {
  html <- as.character(form_ui(tree, forms, "E8", form_groups(forms, "E8")))
  doc <- xml2::read_html(html)
  rows <- xml2::xml_find_all(doc, "//div[@class='names-row']")
  ids <- lapply(rows, function(r) xml2::xml_attr(xml2::xml_find_all(r, ".//input"), "id"))
  expect_true(list(c("f_A_label", "f_A_level1", "f_A_level2")) %in% ids)
  expect_true(list(c("f_B_label", "f_B_level1", "f_B_level2")) %in% ids)
  expect_true(list("f_Y_label") %in% ids)
  # Names without levels share one row.
  doc <- xml2::read_html(as.character(form_ui(tree, forms, "E10", form_groups(forms, "E10"))))
  expect_length(xml2::xml_find_all(doc, "//div[@class='names-row']"), 1)
})

test_that("the sources and alternatives panel has one part for each job, in plain words", {
  f <- list(scenario_fields = list(list(id = "d", type = "number", label = "Effect", path = "effect.d")))
  html <- as.character(scenario_library_ui(f, ""))
  expect_match(html, "Where a number comes from", fixed = TRUE)
  expect_match(html, "Compare other plausible values", fixed = TRUE)
  expect_match(html, ">Reported in a study</option>", fixed = TRUE)
  expect_no_match(html, "input status/source", fixed = TRUE)
})
