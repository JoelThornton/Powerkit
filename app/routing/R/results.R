# Results for the end points whose calculation takes seconds (forms.yaml,
# `calculates`). The app never computes power itself: it passes the checked
# spec to the engine's run_spec() and shows what comes back, with the
# engine's own exports (export_script(), export_citations()).
#
# How results are worded, how N is rounded and whether a power curve is
# shown are undecided (settings result_wording, n_rounding and power_curve
# in tree.yaml; judgement-calls.md). The wording below is a draft.

# Whether the app calculates this card's answer itself (no preview, no R
# script): the cards listed under `calculates`, and simple mediation's
# quick estimate, a formula on cards that otherwise simulate (E10, E16).
form_calculates <- function(forms, ep_id, spec = NULL) {
  ep_id %in% unlist(forms$calculates) || mediation_estimate(spec) || quick_method(forms, ep_id, spec)
}

# End points whose calculation takes long enough to run in the background,
# with a progress bar and a Cancel button (forms.yaml, `background`: the
# usual run time in seconds for each goal).
# A spec the engine will simulate (pairwise comparisons, Friedman's and
# Kruskal-Wallis tests, unequal cells, the Hartung-Knapp meta-analysis and
# so on) also runs in the background, so a run of a minute or two neither
# leaves the screen without a progress bar nor holds up everyone else
# using the app (the online app has one R process). The basic tests'
# usual short simulations take less time than starting another process.
# Higher-accuracy basic runs use that process so they remain cancellable.
runs_in_background <- function(forms, ep_id, spec = NULL, simulates = engine_function("runs_simulation")) {
  if (ep_id %in% names(forms$background)) return(TRUE)
  if (is.null(spec) || is.null(simulates)) return(FALSE)
  if (identical(spec$design, "basic_test") && (spec$options$nrep %||% 1000L) <= 1000L) return(FALSE)
  isTRUE(tryCatch(simulates(spec), error = function(e) FALSE))
}
# A sample-size search calls the engine again and again (and the result's
# comparison line, cost_line(), searches twice more), so the ANOVAs, Welch's
# test, the trend test and others took 2 to 20 seconds in the app's own
# process, freezing the app for everyone using it (measured 7 November
# 2026). Every search therefore runs in the background, in the warm spare
# process, while there is room (background_limit()); when there isn't, it
# runs here as before rather than asking the user to wait.
search_in_background <- function(spec) identical(spec$goal$type, "sample_size")
usual_seconds <- function(forms, ep_id, goal) {
  forms$background[[ep_id]][[goal]] %||% forms$simulated_times[[ep_id]][[goal]] %||%
    forms$simulated_version_times[[ep_id]][[goal]] %||% NA_real_
}

# Run the engine on a checked spec. The input screen puts the seed in the
# spec (a fixed default the user can change; forms.yaml, default_seed); a
# spec without one gets `seed`, so the same answers always give the same
# result and the result (and its script) can be reproduced. Returns
# list(status = "ok", spec, result, notes) or list(status = "error",
# message) with a plain-English message.
# --- Reusing a result when only the words changed ---------------------------
# A reason, a research question or the effect-size reasoning is recorded
# in the spec but does not enter the calculation, so editing one must not
# run the engine again (a simulated design can take minutes). The key is
# the spec without those answers; a result found under the same key is
# shown again with the new words (11 November 2026).
words_only_field <- function(f) {
  identical(f$type, "text") && !is.null(f$path) &&
    (f$id %in% c("just_source", "just_adjustment", "just_other", "research_question") || grepl("_reason$", f$id))
}
calculation_key <- function(spec, fields, extra = NULL) {
  for (f in Filter(words_only_field, fields)) spec <- set_path(spec, split_path(f$path), NULL)
  if (length(spec$effect_justification) == 0) spec$effect_justification <- NULL
  rlang::hash(list(spec, extra))
}
# The stored result, carrying the spec as it now reads: the record of what
# was run (the spec hash) has to match the spec that is saved and exported.
reused_calculation <- function(calc, spec, hash = engine_function("spec_hash")) {
  if (is.null(spec$options$seed)) spec$options$seed <- calc$spec$options$seed
  calc$spec <- spec
  if (!is.null(hash) && !is.null(calc$result$provenance$spec_hash)) calc$result$provenance$spec_hash <- hash(spec)
  calc
}

run_calculation <- function(spec, run = engine_function("run_spec"), seed = 1L) {
  if (is.null(run)) {
    return(list(status = "error", message = "The calculation needs powerkit's engine, which isn't installed where this prototype is running."))
  }
  if (is.null(spec$options$seed)) {
    spec$options$seed <- as.integer(seed)
  }
  notes <- character()
  result <- tryCatch(
    withCallingHandlers(run(spec), warning = function(w) {
      # A package's notice about its own code (a deprecated argument inside
      # Superpower's plotting, say) says nothing about the plan, so it is
      # not a note. Written out here, not as a helper: this function is
      # sent to a separate R process, which has none of the app's others.
      housekeeping <- grepl("deprecated|lifecycle::|will be removed in|is defunct|report (the|this) issue", conditionMessage(w), ignore.case = TRUE)
      if (!housekeeping) notes <<- c(notes, conditionMessage(w))
      invokeRestart("muffleWarning")
    }),
    error = function(e) {
      message <- if (inherits(e, "powerkit_error")) sub("^This design spec has [^\n]*:\n", "", conditionMessage(e)) else "powerkit's engine stopped unexpectedly. Please report this, with the answers you copied."
      structure(list(message = message), class = "calc_error")
    }
  )
  if (inherits(result, "calc_error")) return(list(status = "error", message = result$message))
  list(status = "ok", spec = spec, result = result, notes = unique(notes))
}

# --- Running in the background ----------------------------------------------------

# The background R process's job: load the engine (the installed package, or
# the source in engine_dir, as engine_function() does) and run
# run_calculation(), passed in, so it's the same code as the in-session run.
# `cost_powers`: the powers for the result's comparison line (cost_line()),
# whose sample sizes are two more searches, so they are run here too rather
# than in the app's own process.
# A search that itself took longer than `defer_after` seconds (Superpower's
# ANOVAs, InteractionPoweR) would keep the answer waiting for two more like
# it, so the result goes back without them, marked `cost_pending`, and the
# app runs them next (`cost_only`: the comparison line's searches alone,
# their own power left NA and filled from the result in the app).
background_worker <- function(spec, seed, engine_dir, cores, run_calculation, cost_powers = NULL, curve = NULL, cost_only = FALSE,
                              defer_after = Inf) {
  options(powerkit.cores = cores)
  # A whole-study simulation (experimental) runs run_whole_study(), and its
  # rough power curve whole_study_curve().
  fun <- if (!is.null(curve)) "whole_study_curve" else if (identical(spec$kind, "whole_study")) "run_whole_study" else "run_spec"
  run <- if (requireNamespace("powerkit", quietly = TRUE)) {
    getExportedValue("powerkit", fun)
  } else {
    suppressMessages(pkgload::load_all(engine_dir, export_all = FALSE, helpers = FALSE, quiet = TRUE, attach = FALSE))
    get(fun, envir = asNamespace("powerkit"))
  }
  if (!is.null(curve)) {
    curve_fun <- run
    run <- function(spec) curve_fun(spec, multipliers = unlist(curve$multipliers), nrep = curve$nrep)
  }
  started <- Sys.time()
  calc <- if (cost_only) list(status = "ok", result = list(goal_type = "sample_size", n_required = list(n = NA_real_), provenance = list()))
    else run_calculation(spec, run, seed)
  if (length(cost_powers) && !cost_only && as.numeric(difftime(Sys.time(), started, units = "secs")) > defer_after) {
    calc$cost_pending <- identical(calc$status, "ok") && identical(calc$result$goal_type, "sample_size") &&
      !identical(calc$result$provenance$method, "simulation")
    return(calc)
  }
  if (length(cost_powers) && identical(calc$status, "ok") && identical(calc$result$goal_type, "sample_size") &&
      !identical(calc$result$provenance$method, "simulation")) {
    calc$cost_ns <- vapply(cost_powers, function(power) {
      if (isTRUE(all.equal(power, spec$goal$power))) return(as.numeric(calc$result$n_required$n))
      s <- spec
      s$goal$power <- power
      again <- run_calculation(s, run, seed)
      if (identical(again$status, "ok")) as.numeric(again$result$n_required$n) else NA_real_
    }, numeric(1))
  }
  calc
}

# Start a calculation in a separate R process, so the app stays responsive
# and the run can be cancelled. It uses the warm spare process when one is
# ready (below), and otherwise starts a new one (callr). Returns the job:
# is_alive(), kill(), wait() and get_result().
start_background_calculation <- function(spec, seed = 1L,
                                         engine_dir = file.path(routing_root(), "..", "..", "engine"),
                                         cost_powers = NULL, spare = isTRUE(getOption("powerkit.warm_spare")),
                                         curve = NULL, cost_only = FALSE, defer_after = Inf) {
  calc_fun <- run_calculation
  environment(calc_fun) <- baseenv()
  engine_dir <- normalizePath(engine_dir, mustWork = FALSE)
  args <- list(spec = spec, seed = seed, engine_dir = engine_dir,
               cores = getOption("powerkit.cores"), run_calculation = calc_fun, cost_powers = cost_powers, curve = curve, cost_only = cost_only, defer_after = defer_after)
  warm <- if (spare) take_spare()
  if (spare) keep_spare(engine_dir)
  if (!is.null(warm)) return(session_job(warm, background_worker, args))
  callr::r_bg(background_worker, args = args, supervise = TRUE)
}

# --- A warm spare process --------------------------------------------------------

# Starting R and loading the backends takes two or three seconds (Superpower
# above all), longer than many of the calculations themselves. So the app
# keeps one spare R process with the engine and the common backends already
# loaded; a calculation takes it, and a new spare starts at once for the
# next. Each process runs one calculation and is then closed, so nothing
# carries over from one visitor's run to another's. The online app turns
# this on (options(powerkit.warm_spare = TRUE) in app.R).
spare_packages <- c("pwr", "pwrss", "Superpower", "Spower")
background_spare <- new.env()

# Loading is not all of it: the first run in a process also compiles the
# spec checker (the JSON schema, in V8), which took 1.3 seconds of a
# 1.4-second t-test (measured 12 November 2026), and Superpower sets up
# its plotting on its first call. So the spare runs one small example
# first (the engine's 2 x 2 example, its power at 40 people, about half
# a second), while nobody is waiting for it.
spare_preload <- function(engine_dir, packages) {
  if (!requireNamespace("powerkit", quietly = TRUE)) {
    suppressMessages(pkgload::load_all(engine_dir, export_all = FALSE, helpers = FALSE, quiet = TRUE, attach = FALSE))
  }
  for (p in packages) requireNamespace(p, quietly = TRUE)
  try(suppressWarnings(suppressMessages({
    example <- getExportedValue("powerkit", "read_spec")(system.file("specs", "anova_2x2_between.json", package = "powerkit"))
    example$goal <- list(type = "power", n = 40L)
    getExportedValue("powerkit", "run_spec")(example)
  })), silent = TRUE)
  TRUE
}

# Start a spare if there isn't one, and look after it until it is ready.
keep_spare <- function(engine_dir) {
  if (!is.null(background_spare$session)) return(invisible(FALSE))
  background_spare$session <- callr::r_session$new(wait = FALSE, options = callr::r_session_options(supervise = TRUE))
  background_spare$stage <- "starting"
  background_spare$engine_dir <- engine_dir
  tend <- function() if (!is.null(background_spare$session) && !spare_ready()) later::later(tend, 0.5)
  later::later(tend, 0.5)
  invisible(TRUE)
}

# Move the spare on without waiting: once R has started, load the engine
# and backends; TRUE once that has finished.
spare_ready <- function() {
  rs <- background_spare$session
  if (is.null(rs)) return(FALSE)
  if (!rs$is_alive()) { background_spare$session <- NULL; return(FALSE) }
  while (!identical(background_spare$stage, "ready") && identical(rs$poll_process(0), "ready")) {
    msg <- rs$read()
    if (identical(background_spare$stage, "starting")) {
      background_spare$stage <- "loading"
      rs$call(spare_preload, list(background_spare$engine_dir, spare_packages))
    } else if (isTRUE(msg$code %in% c(200, 500))) {
      if (!is.null(msg$error)) { rs$close(); background_spare$session <- NULL; return(FALSE) }
      background_spare$stage <- "ready"
    }
  }
  identical(background_spare$stage, "ready")
}

# The spare, if it is ready (it is then no longer the spare); otherwise NULL.
take_spare <- function() {
  if (!spare_ready()) return(NULL)
  rs <- background_spare$session
  background_spare$session <- NULL
  rs
}

# A calculation in a spare process, with the same methods as callr::r_bg()'s
# process, so the rest of the app treats both alike.
session_job <- function(rs, fun, args) {
  rs$call(fun, args)
  done <- NULL
  collect <- function(timeout) {
    while (is.null(done) && rs$is_alive() && identical(rs$poll_process(timeout), "ready")) {
      msg <- rs$read()
      if (isTRUE(msg$code %in% c(200, 500))) { done <<- msg; rs$close() }
    }
  }
  list(
    is_alive = function() { collect(0); is.null(done) && rs$is_alive() },
    kill = function() if (rs$is_alive()) rs$kill(),
    wait = function(timeout = -1) collect(timeout),
    get_result = function() {
      collect(0)
      if (is.null(done)) stop("The calculation stopped before it finished.")
      if (!is.null(done$error)) stop(done$error)
      done$result
    }
  )
}

# --- Sharing the server ---------------------------------------------------------

# Everyone using the online app shares one server, and each background
# calculation is a separate R process with its own core and memory. A room
# of people starting long runs at once could use up the server's memory
# and stop the app for everyone, so at most background_limit() run at
# once, across all visitors (forms.yaml, `background_limit`, or the
# environment variable POWERKIT_BACKGROUND_LIMIT). The registry lives in
# the app's one R process, so every visitor's session sees it.
background_registry <- new.env()
background_registry$processes <- list()

background_limit <- function(forms) {
  from_env <- suppressWarnings(as.integer(Sys.getenv("POWERKIT_BACKGROUND_LIMIT")))
  if (!is.na(from_env) && from_env > 0) return(from_env)
  as.integer(forms$background_limit %||% 2L)
}

# How many background calculations are running now (finished ones are
# dropped from the registry).
background_running <- function() {
  alive <- Filter(function(p) p$is_alive(), background_registry$processes)
  background_registry$processes <- alive
  length(alive)
}

register_background <- function(process) {
  background_registry$processes <- c(background_registry$processes, list(process))
  process
}

# Shown instead of starting a run when the limit is reached.
busy_ui <- function() {
  div(class = "form-problems", role = "status", tabindex = "-1",
    h3(class = "h5", "Powerkit is busy just now"),
    p("Other people's long calculations are using the server, so this one can't start yet. ",
      "Please choose \u201cCalculate\u201d again in a minute or two. ",
      "Quick calculations, such as t-tests, correlations and ANOVA, still work as usual."))
}

# The finished process's value: run_calculation()'s list, or a plain-English
# error if the process itself failed (e.g. the engine couldn't be loaded).
collect_background_calculation <- function(job) {
  tryCatch(job$get_result(), error = function(e) {
    list(status = "error", message = "powerkit's engine stopped unexpectedly. Please report this, with the answers you copied.")
  })
}

# Estimated progress from the time so far and the usual run time: the
# backends don't report their own progress, so the bar is an estimate and
# says so. It stops at 95% until the run finishes.
progress_estimate <- function(elapsed, usual) {
  if (is.na(usual) || usual <= 0) return(NA_real_)
  min(elapsed / usual, 0.95)
}

progress_text <- function(elapsed, usual) {
  so_far <- if (elapsed < 120) {
    secs <- as.integer(round(elapsed))
    sprintf("Running for %d second%s.", secs, if (secs == 1L) "" else "s")
  } else {
    sprintf("Running for %d minutes.", as.integer(floor(elapsed / 60)))
  }
  if (is.na(usual)) return(so_far)
  usual_words <- if (usual < 120) sprintf("%s seconds", whole(usual)) else sprintf("%s minutes", whole(round(usual / 60)))
  if (elapsed > usual) {
    return(sprintf("%s This is taking longer than the usual %s; larger samples take longer.", so_far, usual_words))
  }
  sprintf("%s This usually takes about %s.", so_far, usual_words)
}

# --- Numbers in words --------------------------------------------------------------

percent <- function(p) sprintf("%.0f%%", 100 * p)
# Power for the result's main figure: a whole percentage, with as many
# decimals as it takes (up to three) not to show a power just below or
# above a usual target (80%, 90%, 95%) as that target: 79.52% and 80.15%
# both round to 80%, and one meets a requirement of 80% while the other
# doesn't.
power_figure <- function(p, targets = c(0.8, 0.9, 0.95)) {
  d <- 0L
  while (d < 3L && any(abs(p - targets) > 1e-12 & round(100 * p, d) == round(100 * targets, d))) d <- d + 1L
  sprintf("%.*f%%", d, 100 * p)
}
alpha_text <- function(a) sub("^0", "", format(a, nsmall = 2))
whole <- function(n) format(n, big.mark = ",", scientific = FALSE, trim = TRUE)

# How a total n is divided into groups or cells, from the engine's own
# allocation (powerkit's sample_structure(), the split it runs): a list
# with `groups` (the number in each), `group_labels` and `group_unit`
# ("group" or "cell"), or NULL for designs where everyone is in one group.
group_split <- function(spec, n, describe = engine_function("sample_structure")) {
  if (is.null(describe) || length(n) != 1 || !is.finite(n)) return(NULL)
  d <- tryCatch(describe(spec, n), error = function(e) NULL)
  if (is.null(d$groups) || length(d$groups) < 2) return(NULL)
  d
}

# The split in words: "30 per cell", "60 in group 1 and 30 in group 2", or
# for more unequal groups each one named ("40 in Community sample,
# Standard; ..."). NULL without groups.
group_split_text <- function(spec, n) {
  d <- group_split(spec, n)
  if (is.null(d)) return(NULL)
  g <- d$groups
  unit <- if (identical(d$group_unit, "cell")) "cell" else "group"
  if (length(unique(g)) == 1) return(sprintf("%s per %s", whole(g[1]), unit))
  if (length(g) == 2) return(sprintf("%s in %s 1 and %s in %s 2", whole(g[1]), unit, whole(g[2]), unit))
  labels <- d$group_labels %||% paste(unit, seq_along(g))
  paste(sprintf("%s in %s", whole(g), labels), collapse = "; ")
}

# What n analysed counts, in words, for the sample-size rule and the
# ethics paragraph: pairs (with the people in them), time points after an
# intervention (with those before it), items (with the participants), or
# participants with their groups or cells.
analysed_text <- function(spec, n, groups = TRUE) {
  if (is_dyadic(spec)) return(sprintf("%s pairs (%s people)", whole(n), whole(2 * n)))
  if (identical(spec$template, "its")) {
    return(sprintf("%s time points after the intervention (and %s before it)", whole(n), whole(spec$population$n_pre)))
  }
  if (identical(spec$goal$unit, "items")) return(sprintf("%s items (with %s participants)", whole(n), whole(spec$population$participants)))
  # Occasions within people: n counts observations, not participants.
  if (identical(spec$goal$unit, "observations")) return(sprintf("%s observations (%s)", whole(n), people_occasions(n, spec)))
  sprintf("%s participants%s", whole(n), if (groups) group_text(spec, n) else "")
}

group_text <- function(spec, n) {
  if (identical(spec$goal$unit, "observations")) return(sprintf(" (%s)", people_occasions(n, spec)))
  if (identical(spec$template, "cluster_randomised")) {
    m <- spec$population$cluster_size
    return(sprintf(" (%s groups of %s, %s groups in each condition)", whole(n / m), whole(m), whole(n / m / 2)))
  }
  if (identical(spec$template, "multisite")) {
    m <- spec$population$cluster_size
    return(sprintf(" (%s groups of %s, half of each group in each condition)", whole(n / m), whole(m)))
  }
  if (identical(spec$template, "group_treatment")) {
    m <- spec$population$cluster_size
    return(sprintf(" (%s in %s groups of %s, and %s taking part individually)", whole(n / 2), whole(n / m / 2), whole(m), whole(n / 2)))
  }
  split <- group_split_text(spec, n)
  if (is.null(split)) "" else sprintf(" (%s)", split)
}

test_text <- function(spec) {
  if (identical(spec$template, "efa")) {
    return(sprintf("psych's fa() (minimum residual, oblimin rotation), every factor's loadings with Tucker's congruence of at least %s", format(spec$target_test$congruence %||% 0.95)))
  }
  if (identical(spec$template, "lpa")) {
    return(sprintf("the BIC choosing among latent profile models with 1 to %d profiles (mclust)", as.integer(spec$population$profiles) + 1L))
  }
  if (is_sem_fit(spec)) {
    return(sprintf("%s at alpha = %s", sem_fit_test_name(spec$target_test$method, spec$population$rmsea_null %||% 0.05), alpha_text(spec$target_test$alpha)))
  }
  if (identical(spec$design, "sem")) {
    return(sprintf("%s at alpha = %s", sem_test_name(spec), alpha_text(spec$target_test$alpha)))
  }
  if (identical(spec$design, "reliability") && identical(spec$template, "bland_altman")) {
    agree <- spec$target_test$agree_level %||% 0.95
    intervals <- switch(spec$target_test$method %||% "mover",
      mover = "MOVER confidence intervals", bland_altman = "Bland and Altman's confidence intervals",
      lu_formula = "confidence intervals, by Lu et al.'s approximation")
    return(sprintf("the Bland-Altman %s%% limits of agreement, both within plus and minus %s at the outer ends of their two-sided %s%% %s",
      format(100 * agree), format(spec$population$margin), format(100 * (1 - (spec$target_test$alpha %||% 0.05))), intervals))
  }
  if (identical(spec$design, "reliability")) {
    side <- if (identical(spec$target_test$alternative, "greater")) "one-sided" else "two-sided"
    name <- switch(spec$template,
      icc = sprintf("the %s test that the ICC is above %s", side, format(spec$population$icc_null)),
      cronbach_alpha = sprintf("Bonett and Wright's %s test that Cronbach's alpha is above %s", side, format(spec$population$reliability_null)),
      kappa = sprintf("the two-sided test of kappa against %s", format(spec$population$kappa_null)))
    if (identical(spec$template, "kappa") || side == "two-sided") name <- sub(" is above ", " differs from ", name)
    return(sprintf("%s at alpha = %s", name, alpha_text(spec$target_test$alpha)))
  }
  if (identical(spec$design, "survival")) {
    name <- if (identical(spec$template, "log_rank")) "the two-sided log-rank test" else "the two-sided test of the hazard ratio in a Cox regression"
    return(sprintf("%s at alpha = %s", name, alpha_text(spec$target_test$alpha)))
  }
  alt <- spec$target_test$alternative %||% "two_sided"
  if (is_bayes_anova(spec) || is_bayes_table(spec) || is_bayes_regression(spec) || is_bayes_factorial(spec)) return(sprintf("%s (%s)", bayes_test_name(spec), bayes_settings_text(spec)))
  if (is_bayes_test(spec)) {
    side <- switch(alt, two_sided = "two-sided", greater = "one-sided, effect positive", less = "one-sided, effect negative")
    return(sprintf("%s (%s; %s)", bayes_test_name(spec), side, bayes_settings_text(spec)))
  }
  if (is_minimum_effect(spec)) return(minimum_effect_test_text(spec))
  side <- switch(alt, two_sided = "a two-sided test", greater = "a one-sided test (effect positive)", less = "a one-sided test (effect negative)")
  # A trend test's direction is a rise or a fall across the groups in order.
  if (is_trend_test(spec) && alt != "two_sided") side <- sprintf("a one-sided test (a %s trend)", if (alt == "greater") "rising" else "falling")
  if (is.null(spec$target_test$alternative) && !is.null(unsided <- unsided_test_name(spec))) side <- unsided
  sprintf("%s at alpha = %s", side, alpha_text(spec$target_test$alpha))
}

# F and chi-square tests have no sides (forms.yaml, sides: false), so the
# result names the test instead of calling it two-sided.
unsided_test_name <- function(spec) {
  if (spec$template %in% c("chi_square_independence", "chi_square_gof")) return("a chi-square test")
  if ((identical(spec$design, "factorial_anova") && !identical(spec$template, "oneway_contrast") &&
       !identical(spec$target_test$effect, "pairwise")) ||
      identical(spec$design, "multiple_regression") || spec$template %in% c("manova", "hotelling_one")) {
    return(if (isTRUE(spec$target_test$method %in% c("kruskal_wallis", "friedman", "jonckheere_terpstra"))) "a rank test" else "an F test")
  }
  NULL
}

simulated <- function(result) identical(result$provenance$method, "simulation")

# Generic tests (E50): which statistic, with its degrees of freedom. Only t
# and z have a direction.
generic_test_text <- function(spec) {
  pop <- spec$population
  stat <- switch(
    spec$template,
    t = sprintf("a t test with %s degrees of freedom", format(pop$df)),
    f = sprintf("an F test with %s and %s degrees of freedom", format(pop$df1), format(pop$df2)),
    chi_square = sprintf("a chi-square test with %s degrees of freedom", format(pop$df)),
    z = "a z test (standard deviation 1)"
  )
  if (spec$template %in% c("t", "z")) {
    side <- switch(spec$target_test$alternative %||% "two_sided", two_sided = "two-sided", greater = "one-sided, effect positive", less = "one-sided, effect negative")
    sprintf("%s (%s) at alpha = %s", stat, side, alpha_text(spec$target_test$alpha))
  } else {
    sprintf("%s at alpha = %s", stat, alpha_text(spec$target_test$alpha))
  }
}

# Generic tests have no sample size: the noncentrality already reflects it.
generic_sentences <- function(spec, result) {
  test <- generic_test_text(spec)
  no_n <- "There is no sample size here: the noncentrality parameter already reflects it."
  if (identical(result$goal_type, "power")) {
    power <- result$curve$power[1]
    c(
      headline = sprintf(
        "With a noncentrality parameter of %s, %s has %s power: if the true effect is the one this noncentrality stands for, about %d in 100 studies like this would get a significant result.",
        format(spec$population$ncp), test, percent(power), round(100 * power)
      ),
      detail = sprintf("%s Calculated by formula (%s).", no_n, exact_source(result))
    )
  } else {
    c(
      headline = sprintf(
        "For %s power with %s, the noncentrality parameter needs to be at least %s.",
        percent(spec$goal$power), test, format(round(result$sensitivity$effect, 3), nsmall = 2)
      ),
      detail = sprintf("%s Worked out by formula (%s), which finds the noncentrality directly.", no_n, exact_source(result))
    )
  }
}

# The random-effects meta-analysis planned with the Hartung-Knapp test
# (Departure 18): the default unless the z test or the fixed-effect model
# is chosen.
# A planned meta-analysis (E61): its n is the number of studies.
is_meta <- function(spec) identical(spec$design, "meta_analysis")
is_dyadic <- function(spec) identical(spec$design, "dyadic")

# What n counts, when it isn't participants: studies (a meta-analysis) or
# pairs (dyadic data).
n_unit <- function(spec) if (is_meta(spec)) "studies" else if (is_dyadic(spec)) "pairs" else
  if (identical(spec$template, "its")) "time points after the intervention" else
  if (identical(spec$goal$unit, "items")) "items" else
  if (identical(spec$goal$unit, "observations")) "observations" else NULL

# Occasions within people (E41: goal > unit "observations"): n counts every
# observation, so each count is followed by the people and occasions it
# stands for.
people_occasions <- function(n, spec) {
  k <- spec$population$cluster_size
  sprintf("%s people measured on %s occasions each", whole(n / k), whole(k))
}

observation_units <- function(text, spec) {
  pattern <- "([0-9][0-9,]*) (participants in total|participants|observations)( \\([^)]*\\))?"
  vapply(text, function(t) {
    m <- gregexpr(pattern, t, perl = TRUE)
    hits <- regmatches(t, m)[[1]]
    if (!length(hits)) return(t)
    regmatches(t, m) <- list(vapply(hits, function(h) {
      n <- as.numeric(gsub(",", "", sub(" .*", "", h)))
      sprintf("%s observations (%s)", whole(n), people_occasions(n, spec))
    }, character(1)))
    t
  }, character(1), USE.NAMES = FALSE)
}

# Interrupted time series: how often the test finds a change that isn't
# there in a series of the planned length (the engine's `type1`), shown
# beside the power (the maintainer's decision of 6 November 2026).
type1_sentence <- function(result) {
  t1 <- result$type1
  if (is.null(t1)) return(NULL)
  # Repeated yes/no answers (E75) are a planning warning instead
  # (repeated_yes_no_type1_note()).
  if (identical(t1$kind, "repeated_yes_no")) return(NULL)
  sprintf(paste("With no real change, this analysis would still find a significant one in %s of series this long",
    "(%s simulated, alpha %s; Monte Carlo SE %.1f percentage points). %s"),
    percent(t1$rate), whole(t1$nrep), alpha_text(t1$alpha), 100 * t1$mcse,
    if (t1$rate > t1$alpha + 2 * t1$mcse) {
      "That is more than alpha, so part of the power above comes from false positives: a longer series, especially before the intervention, brings it closer to alpha."
    } else {
      "That is close to alpha, as it should be."
    })
}

# Repeated yes/no answers (E75): the engine simulates the test with no
# difference at the planned size (repeated_glmm_type1()). When it rejects
# clearly more often than alpha, which happens when one answer is rare
# (validation-log.md, 21 November 2026), the result, the write-up and the
# planning document say so among the analysis's limitations.
repeated_yes_no_type1_note <- function(result) {
  t1 <- result$type1
  if (is.null(t1) || !identical(t1$kind, "repeated_yes_no") || t1$rate <= t1$alpha + 2 * t1$mcse) return(NULL)
  sprintf(paste("With no real difference, this test was significant in %s of studies this size",
    "(%s simulated, alpha %s; Monte Carlo SE %.1f percentage points): more than alpha, so part of the power comes from false positives.",
    "The likelihood-ratio test does this when one answer is rare (here a typical person gives about %s of the rarer answer in the rarest cell).",
    "More answers from each person in each condition bring it closer to alpha; more people help less."),
    sprintf("%.1f%%", 100 * t1$rate), whole(t1$nrep), alpha_text(t1$alpha), 100 * t1$mcse,
    formatC(t1$rarest, digits = 1, format = "f"))
}

# The number of items as the sample size (E33): the write-up counts items,
# with the participants fixed.
items_units <- function(text, spec) {
  p <- whole(spec$population$participants)
  text <- gsub(" participants are needed in total", sprintf(" items are needed (with %s participants)", p), text, fixed = TRUE)
  text <- gsub("power at this sample size is", sprintf("power with this many items (and %s participants) is", p), text, fixed = TRUE)
  text <- gsub("at a (fixed )?sample size of ([0-9,]+) participants in total", sprintf("with \\2 items and %s participants", p), text)
  text
}

# Interrupted time series: the write-up counts time points after the
# intervention, with those before it fixed.
its_units <- function(text, spec) {
  b <- whole(spec$population$n_pre)
  text <- gsub(" participants are needed in total", sprintf(" time points are needed after the intervention (with %s before it)", b), text, fixed = TRUE)
  text <- gsub("power at this sample size is", sprintf("power with this many time points after the intervention (and %s before it) is", b), text, fixed = TRUE)
  text <- gsub("at a (fixed )?sample size of ([0-9,]+) participants in total", sprintf("with \\2 time points after the intervention and %s before it", b), text)
  text
}

# Dyadic data: the write-up counts pairs.
dyad_units <- function(text) {
  text <- gsub(" participants are needed in total", " pairs are needed", text, fixed = TRUE)
  text <- gsub("power at this sample size is", "power with this many pairs is", text, fixed = TRUE)
  text <- gsub("at a (fixed )?sample size of ([0-9,]+) participants in total", "with \\2 pairs", text)
  text
}

is_hartung_knapp <- function(spec) {
  identical(spec$design, "meta_analysis") && !isTRUE(spec$template %in% c("dependent_effects", "heterogeneity")) &&
    !identical(spec$target_test$model, "fixed") && !identical(spec$target_test$test, "z")
}

# A planned meta-analysis (E61): n is the number of studies, and the
# heterogeneity matters as much as the effect (Jackson and Turner, 2017).
# The methods paragraph's name for each meta-analysis question (E61).
meta_methods_name <- function(spec) {
  test <- if (is_hartung_knapp(spec)) "the Hartung-Knapp test" else "the z test"
  switch(spec$template,
    dependent_effects = "a meta-analysis of dependent effect sizes (the correlated and hierarchical effects model, the robust variance test of the average effect)",
    meta_regression = sprintf("a random-effects meta-regression (%s of the moderator's slope)", test),
    heterogeneity = "a meta-analysis's test of heterogeneity (Cochran's Q)",
    subgroups = sprintf("a %s subgroup analysis (%s that the kinds of study differ)",
      if (identical(spec$target_test$model, "fixed")) "fixed-effect" else "random-effects", if (is_hartung_knapp(spec)) test else "the Q test"),
    sprintf("a %s meta-analysis (%s of the average effect)", if (identical(spec$target_test$model, "fixed")) "fixed-effect" else "random-effects", test))
}

meta_sentences <- function(spec, result) {
  pop <- spec$population
  template <- spec$template
  dependent <- identical(template, "dependent_effects")
  regression <- identical(template, "meta_regression")
  heterogeneity <- identical(template, "heterogeneity")
  random <- !identical(spec$target_test$model, "fixed")
  model <- if (dependent) "the correlated and hierarchical effects model" else if (regression) "a random-effects meta-regression" else
    if (heterogeneity) "Cochran's Q test" else if (random) "the random-effects model" else "the fixed-effect model"
  subgroups <- identical(template, "subgroups")
  metric <- if (identical(pop$metric, "r")) "r" else "d"
  effect <- if (subgroups) {
    sprintf("average effects of %s = %s in the kinds of study", metric, paste(format(as.numeric(unlist(pop$effects))), collapse = ", "))
  } else if (regression) {
    sprintf("a change of %s in the effect for one SD more of the moderator (%s = %s at its mean)", format(pop$slope), metric, format(pop$effect))
  } else if (heterogeneity) {
    sprintf("heterogeneity of I-squared = %s", format(pop$i2))
  } else {
    sprintf("%s = %s", metric, format(pop$effect))
  }
  aim <- if (subgroups) "detect that the kinds of study differ, with" else if (regression) "detect" else if (heterogeneity) "detect" else
    "detect an average effect of"
  test_name <- if (dependent) " and the robust (RVE) test" else if (heterogeneity) "" else
    if (is_hartung_knapp(spec)) " and the Hartung-Knapp test" else " and the z test"
  studies <- if (dependent) {
    sprintf("studies of %s participants giving %s effects each (tau = %s between studies, omega = %s within, sampling correlation %s)",
      whole(pop$study_size), whole(pop$effects_per_study), format(pop$tau), format(pop$omega), format(pop$rho))
  } else {
    sprintf("studies of %s participants and %sI-squared = %s", whole(pop$study_size), if (regression) "residual " else "", format(pop$i2))
  }
  test <- sprintf("%s%s, alpha = %s%s, %s", model, test_name, alpha_text(spec$target_test$alpha),
    if (identical(spec$target_test$alternative %||% "two_sided", "two_sided")) "" else " one-sided", studies)
  simulated <- identical(result$provenance$method, "simulation")
  source <- if (simulated) {
    sprintf("Simulated: %s meta-analyses at each number of studies (Spower with metafor), so the answer carries a little random error.",
      whole(result$provenance$nrep))
  } else {
    sprintf("Calculated by formula (%s).", exact_source(result))
  }
  caution <- if (dependent) {
    paste("Each study's effects are allowed to differ and their estimates to be correlated; POMADE's authors advise trying",
          "a few values of the correlation and the heterogeneity when they aren't known.")
  } else if (heterogeneity) {
    "Cochran's Q test has little power with few studies, so a non-significant result says little about whether the studies differ."
  } else if (random) {
    paste("The random-effects model allows for the studies' true effects differing, which costs power; Jackson and",
          "Turner (2017) found that about five or more studies are needed before a random-effects meta-analysis",
          "reasonably consistently has more power than the studies in it.")
  } else {
    "The fixed-effect model assumes every study estimates the same effect; if they differ, its test is too optimistic."
  }
  finding <- if (subgroups) "find that the kinds of study differ" else if (regression) "find the moderator's slope significant" else
    if (heterogeneity) "find significant heterogeneity" else "find it significant"
  if (identical(result$goal_type, "sensitivity")) {
    # The smallest average effect the number of studies could detect.
    sens <- result$sensitivity
    interval <- if (isTRUE(sens$simulated)) {
      sprintf(" (95%% simulation interval %s to %s)", format(signif(sens$effect_lower, 3)), format(signif(sens$effect_upper, 3)))
    } else ""
    return(c(
      headline = sprintf("With %s studies, the smallest average effect the meta-analysis could detect with %s power is %s = %s%s, with %s.",
        whole(spec$goal$n), percent(spec$goal$power), metric, format(round(sens$effect, 3), nsmall = 2), interval, test),
      detail = paste(c(
        sprintf("Smaller average effects would be found significant less often than %s of the time.", percent(spec$goal$power)),
        if (isTRUE(sens$simulated)) {
          sprintf("Power was simulated at %s values of the average effect (%s meta-analyses each, Spower with metafor) and read from a curve fitted to them, the studies' size and I-squared kept as entered.",
            nrow(result$provenance$simulations), whole(result$provenance$nrep))
        } else {
          sprintf("Found by searching the average effect with %s, the studies' size and I-squared kept as entered.", exact_source(result))
        },
        caution), collapse = " ")
    ))
  }
  if (identical(result$goal_type, "sample_size")) {
    k <- result$n_required$n
    # A simulated search lands a few studies either side of the true answer
    # (review finding M-17): say how far, as the other designs do.
    lo <- result$n_required$lower
    hi <- result$n_required$upper
    interval <- if (simulated && is.numeric(lo) && is.numeric(hi) && is.finite(lo) && is.finite(hi) && hi > lo) {
      sprintf("The 95%% interval for the required number of studies, from the simulation, is %s to %s.", whole(lo), whole(hi))
    }
    c(
      headline = sprintf("You need %s studies%s for %s power to %s %s, with %s.",
        whole(k), if (subgroups) " (split equally between the kinds)" else "", percent(spec$goal$power), aim, effect, test),
      detail = paste(c(source, interval, caution), collapse = " ")
    )
  } else {
    row <- result$curve[1, ]
    c(
      headline = if (subgroups || regression || heterogeneity) {
        sprintf("With %s studies, the meta-analysis has %s power: with %s, about %d in 100 meta-analyses like this would %s, with %s.",
          whole(row$n), power_figure(row$power), effect, round(100 * row$power), finding, test)
      } else {
        sprintf("With %s studies, the meta-analysis has %s power: if the average effect is %s, about %d in 100 meta-analyses like this would find it significant, with %s.",
          whole(row$n), power_figure(row$power), effect, round(100 * row$power), test)
      },
      detail = paste(source, caution)
    )
  }
}

# Equivalence tests (E36): the two one-sided tests, each at alpha, and the
# bounds (in the outcome's own units too, when given that way).
equivalence_bound <- function(spec, result) {
  name <- switch(spec$template, tost_paired = "d_z", tost_correlation = "r", tost_two_proportions = "p2 \u2212 p1", "d")
  u <- result$effect_from_units
  std <- sprintf("%s = \u00b1%s", name, format(round(u$bound_value %||% spec$population$bound, 3)))
  if (is.null(u$bound)) std else sprintf("\u00b1%s in your outcome's units (%s)", format(signif(u$bound, 4)), std)
}

equivalence_test_text <- function(spec, result) {
  # The smallest detectable effect finds the bounds, so none is named.
  if (identical(spec$goal$type, "sensitivity")) {
    return(sprintf("two one-sided tests (TOST), each at alpha = %s", alpha_text(spec$target_test$alpha)))
  }
  sprintf("two one-sided tests (TOST), each at alpha = %s, and equivalence bounds of %s",
    alpha_text(spec$target_test$alpha), equivalence_bound(spec, result))
}

is_noninferiority <- function(spec) startsWith(spec$template %||% "", "noninf_")

# Minimum-effect tests on the t-test cards (E1-E3): the effect shown to be
# larger than the smallest effect of interest (the margin).
is_minimum_effect <- function(spec) identical(spec$target_test$method, "minimum_effect")

minimum_effect_margin_text <- function(spec) {
  sprintf("%s = %s", if (identical(spec$template, "paired_t")) "d_z" else "d", format(signif(spec$population$margin, 3)))
}

minimum_effect_test_text <- function(spec) {
  side <- switch(spec$target_test$alternative %||% "two_sided",
    greater = "one-sided: the effect above", less = "one-sided: the effect below minus",
    "two-sided: the effect further from 0 than")
  sprintf("a minimum-effect test at alpha = %s (%s a smallest effect of interest of %s)",
    alpha_text(spec$target_test$alpha), side, minimum_effect_margin_text(spec))
}

minimum_effect_sentence <- function(spec) {
  sprintf(paste("A minimum-effect test is significant only if the effect is larger than your smallest effect of interest (%s),",
    "not merely different from 0, so it needs more people than the ordinary t-test for the same effect."), minimum_effect_margin_text(spec))
}

# Non-inferiority: one one-sided test against the margin.
noninf_test_text <- function(spec) {
  pop <- spec$population
  unit <- switch(spec$template, noninf_paired = "d_z = ", noninf_two_proportions = "", "d = ")
  sprintf("a one-sided test at alpha = %s against a non-inferiority margin of %s%s (%s values better)",
    alpha_text(spec$target_test$alpha), unit, format(pop$margin), pop$better %||% "higher")
}

noninf_sentences <- function(spec, result) {
  test <- noninf_test_text(spec)
  shown <- "show that the new condition is no worse than the comparison by more than the margin"
  closer <- "The closer the true difference is to the margin, the lower the power; a new condition expected to be a little better needs fewer people."
  source <- sprintf("calculated for the difference you entered (%s).", exact_source(result))
  if (identical(result$goal_type, "sample_size")) {
    est <- result$n_required
    c(
      headline = sprintf("You need %s participants in total%s for %s power to %s, if the true difference is the one you entered, with %s.",
        whole(est$n), group_text(spec, est$n), percent(spec$goal$power), shown, test),
      detail = paste("This N is", source, closer),
      reading = plain_reading(spec$goal$power,
        outcome = "show that the new condition is no worse than the margin allows",
        if_not = "If the true difference is closer to the margin, fewer would.",
        condition = "the true difference is the one you entered")
    )
  } else {
    row <- result$curve[1, ]
    c(
      headline = sprintf("With %s participants in total%s, the study has %s power: if the true difference is the one you entered, about %d in 100 studies like this would %s, with %s.",
        whole(row$n), group_text(spec, row$n), power_figure(row$power), round(100 * row$power), shown, test),
      detail = paste("This power is", source, closer)
    )
  }
}

equivalence_sentences <- function(spec, result) {
  if (is_noninferiority(spec)) return(noninf_sentences(spec, result))
  test <- equivalence_test_text(spec, result)
  # A correlation is tested itself, not a difference.
  what <- if (identical(spec$template, "tost_correlation")) "correlation" else "difference"
  shown <- sprintf("show that the true %s lies inside the equivalence bounds (both one-sided tests significant)", what)
  closer <- sprintf("An expected %s of 0 is the most optimistic case: the closer the true %s is to a bound, the lower the power.", what, what)
  source <- sprintf("calculated for the %s you entered (%s).", what, exact_source(result))
  if (identical(result$goal_type, "sensitivity")) {
    # The narrowest bounds the test can show (sensitivity-search.R).
    b <- format(round(result$sensitivity$effect, 3), nsmall = 2)
    return(c(
      headline = sprintf("With %s participants in total%s, the narrowest equivalence bounds you could show with %s power are -%s to +%s, if the true %s is the one you entered, with %s. The bounds are %s.",
        whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), b, b, what, test, result$sensitivity$effect_description),
      detail = paste(sprintf(
        "With bounds narrower than these, the two one-sided tests would show equivalence less often than %s of the time. If the smallest %s that matters in your field is wider than these bounds, this sample can test it; if it is narrower, it can't. Found by searching the bound with %s.",
        percent(spec$goal$power), what, exact_source(result)), closer)
    ))
  }
  if (identical(result$goal_type, "sample_size")) {
    est <- result$n_required
    c(
      headline = sprintf("You need %s participants in total%s for %s power to %s, if the true %s is the one you entered, with %s.",
        whole(est$n), group_text(spec, est$n), percent(spec$goal$power), shown, what, test),
      detail = paste("This N is", source, closer),
      reading = plain_reading(spec$goal$power,
        outcome = sprintf("show that the %s lies inside the equivalence bounds", what),
        if_not = sprintf("If the true %s is closer to a bound, fewer would.", what),
        condition = sprintf("the true %s is the one you entered", what))
    )
  } else {
    row <- result$curve[1, ]
    c(
      headline = sprintf("With %s participants in total%s, the study has %s power: if the true %s is the one you entered, about %d in 100 studies like this would %s, with %s.",
        whole(row$n), group_text(spec, row$n), power_figure(row$power), what, round(100 * row$power), shown, test),
      detail = paste("This power is", source, closer)
    )
  }
}

# How an exact result was computed, for the detail sentence.
exact_source <- function(result) {
  if (identical(result$provenance$backend, "stats")) {
    sprintf("base R's formula, %s(), no simulation", result$provenance$backend_function)
  } else if (identical(result$provenance$backend, "Superpower")) {
    "Superpower's exact dataset, no repeated simulation"
  } else {
    sprintf("%s's formula, %s(), no simulation", result$provenance$backend, result$provenance$backend_function)
  }
}

# Under a simulated result (judgement-calls.md B15).
simulation_note <- function(result) {
  sprintf(
    "Calculated by simulation with %s replications; a different seed can shift the result slightly.",
    whole(result$provenance$nrep)
  )
}

# The headline and supporting sentences for a result (draft wording; setting
# result_wording).
result_sentences <- function(spec, result) {
  if (identical(spec$template, "lpa")) return(lpa_sentences(spec, result))
  if (identical(spec$template, "efa")) return(efa_sentences(spec, result))
  if (is_precision(spec)) return(precision_sentences(spec, result))
  if (is_prediction(spec)) return(prediction_sentences(spec, result))
  if (identical(spec$design, "generic_test")) return(generic_sentences(spec, result))
  if (identical(spec$design, "meta_analysis")) return(meta_sentences(spec, result))
  if (!is.null(result$small_telescopes)) return(telescope_sentences(spec, result))
  out <- if (identical(spec$design, "equivalence_test")) equivalence_sentences(spec, result) else goal_sentences(spec, result)
  # Dyadic data: n counts pairs.
  if (is_dyadic(spec)) out[] <- gsub(" participants in total", " pairs", out, fixed = TRUE)
  if (identical(spec$goal$unit, "observations")) out[] <- observation_units(out, spec)
  # Interrupted time series: n counts the points after the intervention.
  if (identical(spec$template, "its")) {
    out[] <- gsub(" participants in total", sprintf(" time points after the intervention (and %s before)", whole(spec$population$n_pre)), out, fixed = TRUE)
    out[] <- gsub("studies like this", "series like this", out, fixed = TRUE)
  }
  # Safeguard power plans for a smaller effect than the one entered, so
  # the sentences name the effect the calculation used.
  out[] <- safeguard_wording(out, result)
  units <- units_sentence(result)
  if (!is.null(units)) out[["detail"]] <- paste(out[["detail"]], units)
  if (!is.null(found <- mcnemar_marginal_text(spec))) out[["detail"]] <- paste(out[["detail"]],
    sprintf("From each condition's share of yes and their correlation, Powerkit worked out the shares who changed, %s.", found))
  if (!is.null(found <- mediation_correlation_text(spec))) out[["detail"]] <- paste(out[["detail"]],
    sprintf("From the correlations you entered, Powerkit worked out the paths, %s.", found))
  if (!is.null(found <- variance_sds_text(spec))) out[["detail"]] <- paste(out[["detail"]],
    sprintf("The test compares variances: %s.", found))
  if (!is.null(found <- hazard_ratio_text(spec))) out[["detail"]] <- paste(out[["detail"]], paste0(found, "."))
  if (is_minimum_effect(spec)) out[["detail"]] <- paste(out[["detail"]], minimum_effect_sentence(spec))
  clusters <- cluster_sentence(result)
  if (!is.null(clusters)) out[["detail"]] <- paste(out[["detail"]], clusters)
  if (is_bayes_test(spec)) {
    out <- vapply(out, bayes_wording, character(1))
    out[["detail"]] <- paste(c(out[["detail"]], bayes_sentence(spec, result)), collapse = " ")
  }
  if (identical(spec$design, "sem") && !is_sem_fit(spec)) {
    out[["detail"]] <- paste(out[["detail"]], sem_restriction_sentence(spec))
  }
  if (!is.null(result$manova)) out[["detail"]] <- paste(out[["detail"]], manova_sentence(result, spec))
  sem <- if (is_sem_fit(spec)) sem_sentence(result)
  if (!is.null(sem)) {
    out[["detail"]] <- paste(out[["detail"]], sem)
    # Model fit: what is detected is the model's misfit, not an effect.
    out <- vapply(out, sem_wording, character(1), fit_test = result$sem$fit_test)
  }
  out
}

is_sem_fit <- function(spec) identical(spec$design, "sem") && identical(spec$template, "model_fit")

# Repeated measures: the MANOVA approach's power beside the univariate F's
# (the engine's manova_summary(), from the same Superpower run).
manova_sentence <- function(result, spec = NULL) {
  m <- result$manova
  first <- if (is.null(spec) || assumes_sphericity(spec)) {
    "This assumes sphericity (equal variances of the differences between conditions). "
  } else {
    sprintf("This F test uses the SDs and correlations you gave, which need not keep sphericity, %s. ", sphericity_correction_words(spec))
  }
  sprintf(paste0(first,
    "The MANOVA approach, which doesn't need sphericity, has %s power with %s participants; ",
    "if you plan to report it instead, plan for it."),
    percent(m$power), whole(m$n))
}

# One SD and one correlation for every pair keep sphericity; an SD per cell
# or a correlation per pair need not (E54, E55, E20).
assumes_sphericity <- function(spec) {
  length(unlist(spec$population$sd)) <= 1 && length(unlist(spec$population$r)) <= 1
}

# Sphericity can fail when the SDs or correlations were entered as
# different and a within-participants factor has three or more levels
# (with two levels there is one difference score, so nothing to violate).
sphericity_can_fail <- function(spec) {
  within_levels <- vapply(spec$variables, function(v) {
    if (identical(v$type, "within_factor")) length(unlist(v$levels)) else 0L
  }, integer(1))
  !assumes_sphericity(spec) && any(within_levels >= 3L)
}

# The uncorrected F test, chosen although the SDs or correlations differ:
# its false-positive rate is no longer alpha, so its power flatters it.
uncorrected_f_note <- function(spec) {
  if (!identical(spec$design, "factorial_anova") || !sphericity_can_fail(spec) ||
      !identical(spec$target_test$correction %||% "none", "none") ||
      !identical(spec$target_test$method %||% "anova_f", "anova_f") ||
      is_rank_test(spec) || is_bayes_test(spec) || is_pairwise(spec)) return(NULL)
  paste("You chose the uncorrected F test, but the SDs and correlations you gave need not keep sphericity.",
    "Without sphericity this test gives false positives more often than your significance level, so the power shown is higher than a valid test would have.",
    "Statistics programs report the Greenhouse-Geisser corrected test for this reason: choose it under the sphericity correction to plan for it, or plan for the MANOVA approach.")
}

sphericity_correction_words <- function(spec) {
  switch(spec$target_test$correction %||% "none",
    none = "with no correction", GG = "with the Greenhouse-Geisser correction", HF = "with the Huynh-Feldt correction")
}

# Invariance, a factor correlation, a latent slope: the test, and the
# model it is tested in.
sem_test_name <- function(spec) {
  pop <- spec$population
  switch(
    spec$template,
    invariance = {
      where <- if (identical(pop$over, "occasions")) {
        sprintf("on the %s occasions", number_word(pop$n_occasions %||% 2))
      } else {
        sprintf("in the %s groups", number_word(pop$n_groups %||% 2))
      }
      if (identical(pop$level, "metric")) {
        sprintf("the chi-square difference test of metric invariance (equal loadings %s, against the configural model)", where)
      } else {
        sprintf("the chi-square difference test of scalar invariance (equal intercepts %s, against the metric model)", where)
      }
    },
    factor_correlation = "the chi-square difference test of the correlation between the two factors against zero",
    latent_regression = sprintf("the chi-square difference test of %s against zero",
      if (length(pop$slopes) == 1) "the latent slope" else sprintf("predictor %s's latent slope", pop$tested %||% 1))
  )
}

# Small counts in words ("two groups"), larger ones as numbers.
number_word <- function(n) {
  words <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten")
  if (n >= 1 && n <= 10 && n == round(n)) words[n] else whole(n)
}

sem_model_description <- function(spec) {
  pop <- spec$population
  items <- function(k) sprintf("%s item%s", whole(k), if (k == 1) "" else "s")
  switch(
    spec$template,
    invariance = {
      over_time <- identical(pop$over, "occasions")
      n_factors <- pop$factors %||% 1
      factors <- if (n_factors == 1) {
        sprintf("one factor measured by %s", items(pop$indicators))
      } else {
        sprintf("%s factors, each measured by %s and correlating %s", number_word(n_factors), items(pop$indicators), format(pop$factor_correlation))
      }
      units <- if (over_time) pop$n_occasions %||% 2 else pop$n_groups %||% 2
      where <- if (over_time && units == 2) {
        sprintf("on two occasions (the factor correlating %s between them)", format(pop$stability))
      } else if (over_time) {
        sprintf("on %s occasions (a factor correlating %s between any two of them)", number_word(units), format(pop$stability))
      } else {
        sprintf("in %s groups%s", number_word(units), if (units > 2) " of the same size" else "")
      }
      last <- if (units == 2) "second" else "last"
      sprintf("%s (standardised loading %s) %s, with %s of %s %s %s",
        factors, format(pop$loading), where, whole(pop$noninvariant), if (n_factors == 1) "them" else "the first factor's items",
        if (identical(pop$level, "metric")) sprintf("loading %s", format(pop$loading_group2))
        else sprintf("having intercepts %s %s item SDs", if (pop$intercept_difference < 0) "lower by" else "higher by", format(abs(pop$intercept_difference))),
        sprintf(if (over_time) "on the %s occasion" else "in the %s group", last))
    },
    # The smallest detectable correlation or slope searches the value
    # tested, so the one entered isn't part of the model described.
    factor_correlation = sprintf("two factors measured by %s and %s (standardised loadings %s and %s)%s",
      items(pop$indicators[[1]]), items(pop$indicators[[2]]), format(pop$loadings[[1]]), format(pop$loadings[[2]]),
      if (identical(spec$goal$type, "sensitivity")) "" else sprintf(", correlating %s", format(pop$r))),
    latent_regression = {
      k <- length(pop$slopes)
      tested <- pop$tested %||% 1L
      slopes <- if (!identical(spec$goal$type, "sensitivity")) {
        sprintf("standardised slope%s %s", if (k == 1) "" else "s", paste(vapply(pop$slopes, format, ""), collapse = ", "))
      } else if (k == 1) {
        "the standardised slope searched"
      } else {
        sprintf("predictor %s's standardised slope searched, the others %s", tested, paste(vapply(pop$slopes[-tested], format, ""), collapse = ", "))
      }
      sprintf("a latent outcome regressed on %s latent predictor%s (%s%s), every factor measured by %s (standardised loading %s)",
        whole(k), if (k == 1) "" else "s", slopes,
        if (k > 1) sprintf("; the predictors correlating %s", format(pop$predictor_correlation %||% 0)) else "",
        items(pop$indicators), format(pop$loading))
    }
  )
}

sem_restriction_sentence <- function(spec) {
  sprintf("The model: %s. Power is that of %s, fitted to the whole model by maximum likelihood.",
    sem_model_description(spec), sem_test_name(spec))
}

sem_wording <- function(text, fit_test = NULL) {
  # Not-close fit: what is shown is close fit, at the RMSEA entered.
  if (isTRUE(fit_test %in% c("not_close", "chi_square_not_close_fit"))) {
    text <- gsub("to detect the effect you entered", "to show close fit at the RMSEA you entered", text, fixed = TRUE)
    text <- gsub("the true effect is the one you entered", "the model's RMSEA is the one you entered", text, fixed = TRUE)
    return(gsub("the effect you entered", "close fit at the RMSEA you entered", text, fixed = TRUE))
  }
  text <- gsub("the true effect is the one you entered", "the model is wrong by the amount you entered", text, fixed = TRUE)
  text <- gsub("If the true effect is smaller", "If the misfit is smaller", text, fixed = TRUE)
  gsub("the effect you entered", "the misfit you entered", text, fixed = TRUE)
}

# Structural equation model fit: what "the effect" is here (misfit, as an
# RMSEA), the model's degrees of freedom from the engine's sem_summary(),
# and that this is power to reject the model.
sem_model_text <- function(s) {
  if (is.null(s$indicators)) return(sprintf("a model with %s degrees of freedom", whole(s$df)))
  sprintf("a CFA of %s items on %s correlated factor%s (%s degrees of freedom)",
    whole(s$indicators), whole(s$factors), if (s$factors == 1) "" else "s", whole(s$df))
}

# The test of fit, by name (MacCallum, Browne and Sugawara's tests of
# close and not-close fit, or the test of exact fit).
sem_fit_test_name <- function(method, rmsea_null) {
  switch(method %||% "chi_square_exact_fit",
    chi_square_close_fit = sprintf("the test of close fit (H0: RMSEA at most %s)", format(rmsea_null)),
    chi_square_not_close_fit = sprintf("the test of not-close fit (H0: RMSEA at least %s)", format(rmsea_null)),
    "the chi-square test of exact model fit")
}

# The smallest detectable misfit: the RMSEA the search found stands for
# the one entered.
sem_fit_summary <- function(result) {
  s <- result$sem
  if (!is.null(s) && is.list(result$sensitivity) && identical(result$sensitivity$effect_name, "rmsea")) {
    s$rmsea <- signif(result$sensitivity$effect, 3)
  }
  s
}

sem_sentence <- function(result) {
  s <- sem_fit_summary(result)
  if (is.null(s)) return(NULL)
  if (identical(s$fit_test, "not_close")) {
    return(sprintf(paste0(
      "Here a significant result supports the model: power is the chance that the test of not-close fit rejects the hypothesis that the RMSEA of %s is %s or more, if its RMSEA in the population is %s. ",
      "This is MacCallum, Browne and Sugawara's (1996) test; it needs a model that fits well and enough people to show it."),
      sem_model_text(s), format(s$rmsea_null), format(s$rmsea)))
  }
  if (identical(s$fit_test, "close")) {
    return(sprintf(paste0(
      "The effect here is misfit beyond close fit: power is the chance that the test of close fit rejects the hypothesis that the RMSEA of %s is %s or less, if its RMSEA in the population is %s. ",
      "This is MacCallum, Browne and Sugawara's (1996) test; a model that is not rejected is not shown to fit closely."),
      sem_model_text(s), format(s$rmsea_null), format(s$rmsea)))
  }
  sprintf(paste0(
    "The effect here is misfit: power is the chance that the test rejects %s if the model is wrong by an RMSEA of %s in the population. ",
    "A model that is not rejected is not shown to be right; with too few people, even a poor model is rarely rejected."),
    sem_model_text(s), format(s$rmsea))
}

sem_writeup <- function(result) {
  s <- sem_fit_summary(result)
  if (is.null(s)) return(NULL)
  # The smallest detectable misfit: the RMSEA is the result, stated above.
  if (is.list(result$sensitivity) && identical(result$sensitivity$effect_name, "rmsea")) {
    return(sprintf("The model was %s%s.", sem_model_text(s),
      if (identical(s$fit_test, "exact")) "" else "; the test is MacCallum, Browne and Sugawara's (1996)"))
  }
  if (identical(s$fit_test, "not_close")) {
    return(sprintf("The model was %s; the test of not-close fit (MacCallum, Browne & Sugawara, 1996; H0: RMSEA ≥ %s) assumed a population RMSEA of %s, computed with WebPower.", sem_model_text(s), format(s$rmsea_null), format(s$rmsea)))
  }
  if (identical(s$fit_test, "close")) {
    return(sprintf("The model was %s; the test of close fit (MacCallum, Browne & Sugawara, 1996; H0: RMSEA ≤ %s) was to detect a population RMSEA of %s, computed with WebPower.", sem_model_text(s), format(s$rmsea_null), format(s$rmsea)))
  }
  sprintf("The model was %s, and the misfit to detect was a population RMSEA of %s.", sem_model_text(s), format(s$rmsea))
}

# The smallest detectable misfit, in words: for the tests of exact and
# close fit the smallest RMSEA the test would detect, for the test of
# not-close fit the largest at which it would show close fit.
sem_fit_sensitivity_sentences <- function(spec, result, test) {
  s <- result$sensitivity
  value <- format(round(s$effect, 3), nsmall = 3)
  null <- format(spec$population$rmsea_null %||% 0.05)
  people <- sprintf("With %s participants in total", whole(spec$goal$n))
  how <- sprintf("Worked out by formula (%s), searching the RMSEA with the package's own power calculation.", exact_source(result))
  switch(spec$target_test$method %||% "chi_square_exact_fit",
    chi_square_not_close_fit = c(
      headline = sprintf("%s, %s would show close fit with %s power if the model's RMSEA in the population is %s or less.",
        people, test, percent(spec$goal$power), value),
      detail = sprintf("A model whose RMSEA is between %s and %s would be shown to fit closely less often than %s of the time. %s",
        value, null, percent(spec$goal$power), how)
    ),
    chi_square_close_fit = c(
      headline = sprintf("%s, the smallest RMSEA that %s could detect with %s power is %s.",
        people, test, percent(spec$goal$power), value),
      detail = sprintf("A model whose RMSEA is between %s and %s would be rejected less often than %s of the time. %s",
        null, value, percent(spec$goal$power), how)
    ),
    c(
      headline = sprintf("%s, the smallest misfit that %s could detect with %s power is an RMSEA of %s.",
        people, test, percent(spec$goal$power), value),
      detail = sprintf("A model whose RMSEA in the population is smaller than this would be rejected less often than %s of the time. %s",
        percent(spec$goal$power), how)
    )
  )
}

# Clustered designs: what the grouping costs, from the engine's
# cluster_summary() (the design effect and the effective sample size).
cluster_sentence <- function(result) {
  s <- result$clusters
  if (is.null(s)) return(NULL)
  n <- s$clusters * s$cluster_size
  if (identical(s$assignment, "one_condition")) {
    return(sprintf(paste0(
      "Only the condition delivered in groups is clustered: people in the same group tend to be alike (intraclass correlation %s), ",
      "so each of its groups of %s counts for less than %s separate people (a design effect of %s in that condition). ",
      "Over the whole study, these %s participants carry about as much information as %s participants randomised and treated one by one would. ",
      "Adding groups usually raises power more than adding people to each group."),
      format(s$icc), whole(s$cluster_size), whole(s$cluster_size), format(round(s$grouped_design_effect, 2), nsmall = 2),
      whole(2 * n), whole(floor(s$effective_n))))
  }
  if (identical(s$outcome, "yes/no")) {
    what <- if (identical(s$assignment, "people")) "how much the effect varies between groups" else "how much the groups' proportions differ"
    return(sprintf(paste0(
      "People in the same group tend to be alike, so the grouping costs power. For a yes/no outcome, powertools allows for it through %s ",
      "(an SD of %s on the log-odds scale; the R script prints a table to check that value is plausible). ",
      "Adding groups usually raises power more than adding people to each group."),
      what, format(s$sigma_u)))
  }
  varying <- if (s$relative_efficiency < 1) " (more, because the group sizes vary)" else ""
  paste0(cluster_score_sentence(s, n, varying), cluster_baseline_sentence(s))
}

# With a baseline score: what the adjustment gains, in the design effect.
cluster_baseline_sentence <- function(s) {
  if (!isTRUE(s$baseline)) return("")
  sprintf(" The design effect includes the adjustment for the baseline score; without it, it would be %s.",
          format(round(s$design_effect_without_baseline, 2), nsmall = 2))
}

cluster_score_sentence <- function(s, n, varying) {
  if (identical(s$assignment, "people")) {
    return(sprintf(paste0(
      "Every group has people in both conditions, so differences between the groups' averages (intraclass correlation %s) cancel out of the comparison; ",
      "what costs power is the effect varying between groups (%s of the outcome's variation). ",
      "The design effect is %s%s: these %s participants carry about as much information as %s participants randomised one by one would. ",
      "Adding groups usually raises power more than adding people to each group."),
      format(s$icc), format(s$icc_effect),
      format(round(s$design_effect, 2), nsmall = 2), varying, whole(n), whole(floor(s$effective_n))))
  }
  sprintf(paste0(
    "People in the same group tend to be alike (intraclass correlation %s), so each group of %s counts for less than %s separate people. ",
    "The design effect is %s%s: these %s participants carry about as much information as %s independent participants would. ",
    "Adding groups usually raises power more than adding people to each group."),
    format(s$icc), whole(s$cluster_size), whole(s$cluster_size),
    format(round(s$design_effect, 2), nsmall = 2), varying, whole(n), whole(floor(s$effective_n)))
}

# The design effect for the write-up.
cluster_writeup <- function(result, spec = NULL) {
  s <- result$clusters
  if (is.null(s)) return(NULL)
  if (identical(s$assignment, "one_condition")) {
    return(sprintf("Participants were randomised individually and the second condition was delivered in groups of %s; with an intraclass correlation of %s in that condition, its design effect is %s (%s).",
      whole(s$cluster_size), format(s$icc), format(round(s$grouped_design_effect, 2), nsmall = 2),
      if (identical(s$outcome, "yes/no")) "a z test of the difference in proportions, powertools' irgtt.bin()" else "a t test with Welch-Satterthwaite degrees of freedom, with the variance of powertools' irgtt.cont()"))
  }
  if (identical(s$outcome, "yes/no")) {
    return(sprintf("%s; the outcome was analysed as yes/no (a z test of the log odds ratio, powertools), with %s of %s on the log-odds scale and %s participants per group.",
      if (identical(s$assignment, "people")) "Participants were randomised within each group" else "Whole groups were assigned to the conditions",
      if (identical(s$assignment, "people")) "an SD of the effect across groups" else "an SD of the groups' log odds",
      format(s$sigma_u), whole(s$cluster_size)))
  }
  baseline <- cluster_baseline_writeup(s, spec)
  if (identical(s$assignment, "people")) {
    return(paste0(sprintf("Participants were randomised within each group; with an intraclass correlation of %s, %s of the outcome's variance from the effect varying between groups and %s participants per group%s, the design effect is %s.",
      format(s$icc), format(s$icc_effect), whole(s$cluster_size), if (s$relative_efficiency < 1) " on average (group sizes varying)" else "",
      format(round(s$design_effect, 2), nsmall = 2)), baseline))
  }
  paste0(sprintf("With an intraclass correlation of %s and %s participants per group%s, the design effect is %s.",
    format(s$icc), whole(s$cluster_size), if (s$relative_efficiency < 1) " on average (group sizes varying)" else "",
    format(round(s$design_effect, 2), nsmall = 2)), baseline)
}

cluster_baseline_writeup <- function(s, spec) {
  if (!isTRUE(s$baseline) || is.null(spec)) return("")
  pop <- spec$population
  if (is.null(pop$baseline_r2_between)) {
    return(sprintf(" The analysis adjusts for a baseline score explaining %s of the outcome's variance (R-squared), which the design effect includes.",
                   format(pop$baseline_r2_within)))
  }
  sprintf(" The analysis adjusts for a baseline score explaining %s of the variance within groups and %s of the variance between the groups' averages (R-squared), which the design effect includes.",
          format(pop$baseline_r2_within), format(pop$baseline_r2_between))
}

# With the effect given in the outcome's own units: the standardised effect
# the engine worked out from them, and for the smallest detectable effect,
# that effect as a difference in the outcome's units (both from the
# engine's result).
# McNemar's test given by each condition's share of yes and their
# correlation: the discordant shares the engine works out from them
# (implied_effect_size(), as on the input screen; pwrss's
# joint.probs.2x2()), which the test is planned from.
mcnemar_marginal_text <- function(spec, implied = engine_function("implied_effect_size")) {
  if (!identical(spec$template, "mcnemar") || !is.list(spec$population$marginal) || is.null(implied)) return(NULL)
  cells <- implied(spec)
  if (!identical(cells$kind, "derived") || length(cells$items) < 2) return(NULL)
  round3 <- function(x) format(round(x, 3), nsmall = 2)
  sprintf("giving %s who say yes in the first condition only and %s in the second only (the pwrss package's joint.probs.2x2())",
    round3(cells$items[[1]]$value), round3(cells$items[[2]]$value))
}

# Mediation given by a correlation table of X, the mediators and Y: the
# standardised paths the engine works out from it (implied_effect_size(),
# as on the input screen; psych's lmCor()).
mediation_correlation_text <- function(spec, implied = engine_function("implied_effect_size")) {
  if (!identical(spec$design, "mediation") || !is.list(spec$population$correlations) || is.null(implied)) return(NULL)
  found <- implied(spec)
  if (!identical(found$kind, "derived")) return(NULL)
  paths <- Filter(function(i) startsWith(i$name, "path "), found$items)
  if (!length(paths)) return(NULL)
  sprintf("giving standardised paths %s (the psych package's lmCor())",
    paste(vapply(paths, function(i) sprintf("%s = %s", sub("^path ", "", i$name), format(round(i$value, 3), nsmall = 2)), ""), collapse = ", "))
}

# The variance tests given by SDs: the variances (each SD squared) and
# their ratio, as the engine works them out (implied_effect_size(), as on
# the input screen).
variance_sds_text <- function(spec, implied = engine_function("implied_effect_size")) {
  if (!isTRUE(spec$template %in% c("one_variance", "two_variances", "paired_variances")) ||
      !is.list(spec$population$from_sds) || is.null(implied)) return(NULL)
  found <- implied(spec)
  if (!identical(found$kind, "derived") || length(found$items) < 3) return(NULL)
  num <- function(x) format(signif(x, 4))
  sprintf("the SDs squared give a %s of %s and %s of %s, a variance ratio of %s",
    found$items[[1]]$name, num(found$items[[1]]$value), found$items[[2]]$name, num(found$items[[2]]$value), num(found$items[[3]]$value))
}

# The log-rank test given by a hazard ratio: group 2's proportion with the
# event, as the engine works it out under proportional hazards
# (implied_effect_size(), as on the input screen; Machin et al., 2009).
hazard_ratio_text <- function(spec, implied = engine_function("implied_effect_size")) {
  if (!identical(spec$template, "log_rank") || !is.list(spec$population$from_hazard_ratio) || is.null(implied)) return(NULL)
  found <- implied(spec)
  if (!identical(found$kind, "derived") || !length(found$items)) return(NULL)
  sprintf("the hazard ratio of %s gives group 2's proportion with the event by then as %s, assuming the hazard ratio stays the same over time (Machin et al., 2009)",
    format(spec$population$from_hazard_ratio$hazard_ratio), format(round(found$items[[1]]$value, 3), nsmall = 2))
}

units_sentence <- function(result) {
  u <- result$effect_from_units
  if (is.null(u)) return(NULL)
  round3 <- function(x) format(round(x, 3), nsmall = 2)
  # A point-biserial r: the d worked out from it, or the smallest r.
  if (!is.null(u$r)) {
    share <- sprintf("%s%% of the sample in group 2", format(round(100 * u$share, 1)))
    if (!is.null(u$smallest_r)) {
      return(sprintf("As a point-biserial correlation, that is r = %s (with %s).", round3(u$smallest_r), share))
    }
    return(sprintf("From the point-biserial r of %s you entered, Powerkit worked out Cohen's d = %s (with %s), which gives the same test as the point-biserial model.",
      format(u$r), round3(u$value), share))
  }
  if (!is.null(u$smallest_difference)) {
    return(sprintf(if (identical(result$sensitivity$effect_name, "bound")) "In your outcome's own units, those are bounds of \u00b1%s (%s × %s, %s)." else "In your outcome's own units, that is a difference of %s (%s × %s, %s).",
      round3(u$smallest_difference), round3(result$sensitivity$effect), format(signif(u$sd, 4)), u$sd_name))
  }
  out <- sprintf("From the means and SD you entered, Powerkit worked out %s = %s: a difference of %s divided by %s (%s).",
    u$name, round3(u$value), format(signif(u$difference, 4)), u$sd_name, format(signif(u$sd, 4)))
  # Equivalence tests: the bound, divided by the same SD.
  if (!is.null(u$bound)) out <- paste(out, sprintf("The equivalence bound of %s is %s in the same units.", format(signif(u$bound, 4)), round3(u$bound_value)))
  out
}

goal_sentences <- function(spec, result) {
  test <- test_text(spec)
  switch(
    result$goal_type,
    sample_size = {
      est <- result$n_required
      c(
        headline = sprintf(
          if (!is.null(est$verification)) "A checked sample size is %s participants in total%s for a target of %s power, with %s."
          else "You need %s participants in total%s for %s power to detect the effect you entered, with %s.",
          whole(est$n), group_text(spec, est$n), percent(spec$goal$power), test
        ),
        detail = if (!is.null(est$verification)) {
          "The search's proposed sample size was checked with fresh simulated studies and increased when needed. This is not an estimate of the smallest possible N."
        } else if (simulated(result)) {
          sprintf(
            "This N comes from simulation (%s replications per sample size); the 95%% interval for the required N is %s to %s.",
            whole(result$provenance$nrep), whole(est$lower), whole(est$upper)
          )
        } else {
          sprintf("This N is calculated for the population you entered (%s).", exact_source(result))
        },
        reading = plain_reading(spec$goal$power)
      )
    },
    power = {
      row <- result$curve[1, ]
      c(
        headline = sprintf(
          "With %s participants in total%s, the study has %s power: if the true effect is the one you entered, about %d in 100 studies like this would get a significant result with %s.",
          whole(row$n), group_text(spec, row$n), power_figure(row$power), round(100 * row$power), test
        ),
        detail = if (simulated(result)) {
          sprintf(
            "Estimated by simulation from %s replications (Monte Carlo standard error %.1f percentage points).",
            whole(result$provenance$nrep), 100 * row$mcse
          )
        } else {
          sprintf("This power is calculated for the population you entered (%s).", exact_source(result))
        }
      )
    },
    sensitivity = {
      s <- result$sensitivity
      if (isTRUE(s$simulated)) {
        # Welch's F: the pattern of means scaled by simulation.
        c(
          headline = sprintf(
            "With %s participants in total%s, the smallest effect you could detect with %s power, with %s, is %s%s (95%% interval %s to %s). The effect: %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), test,
            # A searched effect is named (a variance ratio, a difference in d').
            if (isTRUE(s$searched) && nzchar(sensitivity_effect_label(s$effect_name, ""))) paste(sensitivity_effect_label(s$effect_name, ""), "= ") else "",
            format(signif(s$effect, 3)), format(signif(s$effect_lower, 3)), format(signif(s$effect_upper, 3)), s$effect_description
          ),
          detail = if (isTRUE(s$searched)) sprintf(
            "The effect is searched with the rest of what you entered kept: power is simulated at %s values of it (%s replications each) and read from a curve fitted to them. The interval is the simulation's uncertainty about where power reaches %s.",
            nrow(result$provenance$simulations), whole(result$provenance$nrep), percent(spec$goal$power)
          ) else sprintf(
            "The pattern of means you entered keeps its shape and is scaled until the simulated power reaches the target (Spower, %s replications at each of %s sizes of the pattern). The interval is the simulation's uncertainty about where power reaches %s.",
            whole(result$provenance$nrep), nrow(result$provenance$simulations), percent(spec$goal$power)
          )
        )
      } else if (identical(spec$target_test$method, "welch_f")) {
        # Welch's F by formula: the pattern of means scaled until Levy's
        # approximation reaches the target.
        c(
          headline = sprintf(
            "With %s participants in total%s, the smallest effect you could detect with %s power, with %s, is %s. The effect: %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), test,
            format(signif(s$effect, 3)), s$effect_description
          ),
          detail = sprintf(
            "The pattern of means you entered keeps its shape and is scaled until Welch's F reaches the target power, worked out by formula (%s), with no simulation error.",
            exact_source(result)
          )
        )
      } else if (identical(s$effect_name, "rmsea")) {
        sem_fit_sensitivity_sentences(spec, result, test)
      } else if (!is.null(reliability_sensitivity(spec, result))) {
        rel <- reliability_sensitivity(spec, result)
        side <- if (rel$above) "above" else "below"
        c(
          headline = sprintf("With %s participants in total%s, %s would show the %s is %s %s with %s power if it is %s or %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), test, rel$name, side, format(rel$null), percent(spec$goal$power),
            rel$value, if (rel$above) "more" else "less"),
          detail = sprintf("If the true %s is between %s and %s, the test would show it is %s %s less often than %s of the time. Worked out by formula (%s), searching the %s with the package's own power calculation.",
            rel$name, format(rel$null), rel$value, side, format(rel$null), percent(spec$goal$power), exact_source(result), rel$name)
        )
      } else if (identical(s$effect_name, "bound")) {
        # Equivalence: the narrowest bounds the test can show.
        c(
          headline = sprintf(
            "With %s participants in total%s, the narrowest equivalence bounds you could show with %s power, with %s, are -%s to +%s. The bounds are %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), test,
            format(round(s$effect, 3), nsmall = 2), format(round(s$effect, 3), nsmall = 2), s$effect_description
          ),
          detail = sprintf(
            "With bounds narrower than these, the two one-sided tests would show equivalence less often than %s of the time. If the smallest difference that matters in your field is wider than these bounds, this sample can test it; if it is narrower, it can't. Worked out by formula (%s), searching the bound with the package's own power calculation and keeping the expected difference you entered.",
            percent(spec$goal$power), exact_source(result)
          )
        )
      } else if (is.null(s$cohen_f)) {
        # Basic tests (pwr): the effect is solved for directly.
        name <- sensitivity_effect_label(s$effect_name, "the effect")
        c(
          headline = paste0(if (isTRUE(s$approximation)) "Formula approximation: " else "", sprintf(
            "With %s participants in total%s, the smallest effect you could detect with %s power, with %s, is %s = %s. The effect: %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), test,
            name, format(round(s$effect, 3), nsmall = 2), s$effect_description
          )),
          detail = paste(c(if (isTRUE(s$approximation)) {
            sprintf(
              "This is an approximate threshold for %s power from InteractionPoweR's fixed-model formula (%s(), no simulation). It does not establish that the simulated-study analysis reaches that power. Check the proposed effect using power at your fixed sample size; formula and simulation can differ.",
              percent(spec$goal$power), result$provenance$backend_function
            )
          } else {
            sprintf(
              "Smaller true effects than this would give a significant result less often than %s of the time. Worked out by formula (%s), %s",
              percent(spec$goal$power), exact_source(result),
              if (!is.null(s$scale)) {
                "with the pattern of means you entered kept in shape and scaled until the test reaches the target power."
              } else if (isTRUE(s$searched)) {
                "searching the effect with the package's own power calculation and keeping the rest of what you entered."
              } else {
                "which finds the effect directly."
              }
            )
          }, sensitivity_critical_text(spec, result)), collapse = " ")
        )
      } else {
        c(
          headline = sprintf(
            "With %s participants in total%s, the smallest effect you could detect with %s power, with %s, is %s (Cohen's f = %.3f). The effect: %s.",
            whole(spec$goal$n), group_text(spec, spec$goal$n), percent(spec$goal$power), test,
            format(signif(s$effect, 3)), s$cohen_f, s$effect_description
          ),
          detail = "The pattern of means you entered keeps its shape and is scaled until the effect reaches the target power (exact, Superpower)."
        )
      }
    },
    justified_alpha = {
      j <- result$justified_alpha
      c(
        headline = sprintf(
          "With %s participants in total%s, the significance level that %s is alpha = %s. At that level, %s has %s power to detect the effect you entered.",
          whole(spec$goal$n), group_text(spec, spec$goal$n), justified_alpha_rule_text(j), justified_alpha_text(j$alpha),
          justified_alpha_test_text(spec), percent(j$power)
        ),
        detail = sprintf(
          "%s For comparison, at the usual alpha = %s power would be %s. Found by JustifyAlpha's optimal_alpha(), which searches over alpha with power from %s's formula (%s).",
          justified_alpha_weights_text(j), alpha_text(j$conventional_alpha), percent(j$conventional_power), result$provenance$backend %||% "pwr", exact_source(result)
        )
      )
    }
  )
}

# Justified alpha (JustifyAlpha's optimal_alpha()): the wording of the
# rule, the weights and the level found.
justified_alpha_rule_text <- function(j) {
  if (identical(j$error_rule, "balance")) "makes the two weighted errors equal" else "makes the weighted total of the two errors as small as possible"
}

justified_alpha_text <- function(alpha) format(signif(alpha, 3))

justified_alpha_weights_text <- function(j, brief = FALSE) {
  cost <- if (isTRUE(all.equal(j$cost_ratio, 1))) "A false positive was weighted the same as a missed effect" else
    sprintf("A false positive was weighted %s times as heavily as a missed effect", format(j$cost_ratio))
  odds <- if (isTRUE(all.equal(j$prior_odds, 1))) ", and the effect taken as being as likely to be real as not" else
    sprintf(", and the effect taken as %s times as likely to be real as not", format(j$prior_odds))
  if (brief) return(paste0(cost, odds))
  rate <- if (identical(j$error_rule, "balance")) "" else sprintf("; the weighted error rate is %s", percent(j$error_rate))
  sprintf("%s%s%s. The chance of a false positive is then %s and of missing the effect %s.", cost, odds, rate,
    percent(j$alpha), percent(j$beta))
}

# The test, without the alpha (the alpha is the answer).
justified_alpha_test_text <- function(spec) sub(" at alpha = .*$", "", test_text(spec))

# The plain reading of a target power (the new design, 18 October 2026):
# it keeps the condition, and says what power is a chance of. Out of 10
# when the power is a whole number of tenths (80%, 90%), otherwise out of
# 100, so 95% reads "95 in 100", not "10 in 10".
plain_reading <- function(power, outcome = "get a significant result",
                          if_not = "If the true effect is smaller, fewer would.",
                          condition = "the true effect is the one you entered") {
  tenths <- 10 * power
  count <- if (abs(tenths - round(tenths)) < 1e-9) {
    sprintf("%d in 10", as.integer(round(tenths)))
  } else {
    sprintf("%d in 100", as.integer(min(99, max(1, round(100 * power)))))
  }
  sprintf("In plain words: if %s, about %s studies like this would %s. %s", condition, count, outcome, if_not)
}

# The plain reading as the second sentence of the headline (D-22): without
# its "In plain words:" label, starting with a capital.
reading_sentence <- function(reading) {
  x <- sub("^In plain words: ", "", reading)
  paste0(toupper(substr(x, 1, 1)), substring(x, 2))
}

# The lines that support the answer, in one smaller paragraph under it
# (D-22): the usual tool's answer, the power reached at the whole sample
# size, where the effect size comes from and how the number was found.
result_details_ui <- function(usual, actual, reasoning, detail) {
  parts <- list(
    if (!is.null(usual)) tags$span(class = "result-usual-line", usual),
    if (!is.null(actual)) tags$span(class = "result-actual-power", actual),
    if (!is.null(reasoning)) tags$span(class = "result-reasoning", reasoning),
    if (!is.null(detail) && !is.na(detail) && nzchar(detail)) tags$span(class = "result-detail", detail))
  parts <- Filter(Negate(is.null), parts)
  if (!length(parts)) return(NULL)
  p(class = "result-details", tags$strong("Details. "), lapply(parts, function(x) tagList(x, " ")))
}

# What power can't tell you, under every result.
power_limits <- "Power says how often a study like this gets a significant result. It says nothing about whether your measures are valid and reliable, whether the design tests your theory, or whether the effect matters."

# Where the effect size comes from, in the user's own words, beside the
# number.
reasoning_line <- function(values) {
  if (blank(values$just_type)) return(NULL)
  types <- list(smallest_effect_of_interest = "the smallest effect that would matter", meta_analysis = "a meta-analysis",
                prior_study = "a previous study", pilot_study = "a pilot study",
                convention = "a convention or rule of thumb, not evidence about this effect",
                own_study_result = "the finished study's own result (observed power)", none = "none (you said you can't justify an effect size)")
  label <- types[[values$just_type]] %||% values$just_type
  if (blank(values$just_source)) return(sprintf("Effect size source: %s.", label))
  reason <- trimws(values$just_source)
  # A full stop closes the reasoning, so the next sentence doesn't run on.
  if (!grepl("[.!?]$", reason)) reason <- paste0(reason, ".")
  sprintf("Effect size source: %s. Your reasoning: \u201c%s\u201d", label, reason)
}

# The effect safeguard power used, in words ("Cohen's d = 0.258, the
# safeguard value for the earlier estimate of 0.45"), or NULL without it.
safeguard_effect_text <- function(result) {
  sg <- result$safeguard
  if (is.null(sg)) return(NULL)
  sprintf("%s = %s (the safeguard value; the earlier estimate was %s)", sg$effect_name,
    format(round(sg$lower, 3), nsmall = 2), format(round(sg$estimate, 3)))
}

# "a 60% chance", "an 80% chance": the article for a percentage.
a_percent <- function(x) {
  text <- percent(x)
  paste(if (grepl("^(8|11|18)([^0-9]|$)|^8[0-9]", text)) "an" else "a", text)
}

safeguard_wording <- function(text, result) {
  effect <- safeguard_effect_text(result)
  if (is.null(effect)) return(text)
  text <- gsub("the true effect is the one you entered", paste("the true effect is", effect), text, fixed = TRUE)
  gsub("the effect you entered", paste("the effect", effect), text, fixed = TRUE)
}

# Safeguard power, in words beside the result: the earlier estimate, the
# interval and the effect size the calculation used (worked out by the
# engine, with psych).
safeguard_sentence <- function(result) {
  sg <- result$safeguard
  if (is.null(sg)) return(NULL)
  sizes <- if (!is.null(sg$df_error)) sprintf("from its F with %s and %s degrees of freedom", sg$df, sg$df_error) else
    if (!is.null(sg$n1)) sprintf("with %s and %s people in its two groups", sg$n1, sg$n2) else sprintf("with %s people", sg$n)
  sprintf(paste0("Safeguard power: the earlier study's estimate was %s = %s, %s. The calculation uses the lower end ",
    "of the %d%% confidence interval around it, %s = %s, so the study keeps its power if the true effect is that small. ",
    "Across studies like the earlier one, a bound found this way falls below the true effect %d%% of the time, if the ",
    "earlier estimate is unbiased (Perugini, Gallucci & Costantini, 2014)."),
    sg$effect_name, format(round(sg$estimate, 3)), sizes, round(100 * sg$conf_level), sg$effect_name,
    format(round(sg$lower, 3), nsmall = 2), round(100 * sg$protection))
}

# The sample sizes corrected for publication bias and uncertainty (BUCSS,
# through the engine's replication_bucss()), in words beside the result:
# at 50% and 80% assurance, or why BUCSS couldn't plan one.
bias_correction_sizes <- function(b) {
  rows <- b$sizes
  vapply(seq_len(nrow(rows)), function(i) {
    a <- sprintf("%d%% assurance", round(100 * rows$assurance[i]))
    if (!is.na(rows$n[i])) return(sprintf("%s people at %s", format(rows$n[i], big.mark = ","), a))
    if (identical(rows$reason[i], "not_significant")) sprintf("none at %s (the earlier F wasn't significant at its level, so there is no publication threshold to correct)", a)
    else sprintf("none at %s (corrected, the effect could be zero)", a)
  }, character(1))
}

bias_correction_sentence <- function(result) {
  b <- result$bias_correction
  if (is.null(b)) return(NULL)
  what <- if (isTRUE(b$inputs$publication_filter)) "publication bias and uncertainty" else "uncertainty (the study would have been published whatever it found)"
  sprintf(paste0("Corrected for %s, the earlier study's F = %s with %s people needs %s for %d%% power (BUCSS; Anderson, Kelley & Maxwell, 2017). ",
    "Assurance is the chance the study reaches that power. The sample size above uses the F as published; the corrected one ",
    "assumes the earlier study had the same design as yours."),
    what, format(signif(b$f, 4)), format(b$inputs$original_n, big.mark = ","), paste(bias_correction_sizes(b), collapse = " and "),
    round(100 * b$inputs$power))
}

# Effects that vary between studies (Kenny & Judd, 2019), worked out by
# the engine: what the variation does to power, and how often one study is
# significant with no average effect.

# What a mediation plan's indirect effect is, and what reading it as
# causal assumes: randomising X doesn't rule out a common cause of the
# mediator and the outcome, so the plan states the order of measurement and
# the common causes adjusted for. The natural indirect effect (regmedint's
# templates) is causal by definition, so its assumptions are named.
mediation_causal_sentence <- function(spec) {
  if (!isTRUE(spec$design %in% c("mediation", "moderated_mediation"))) return(NULL)
  if (isTRUE(spec$template %in% c("binary_mediator", "binary_or_count_outcome"))) {
    return(paste("The natural indirect effect is a causal quantity: the estimate is unbiased only if nothing unmeasured affects both X and Y,",
      "X and the mediator, or the mediator and Y, and no common cause of the mediator and Y is itself changed by X.",
      "Randomising X addresses only the first two, so the order in which the variables are measured and the common causes of the mediator and Y adjusted for are stated with the analysis."))
  }
  paste("The power is for the indirect effect as a statistical path. Reading it as X changing Y through the mediator also assumes the mediator is measured after X",
    "and before Y and that nothing unmeasured affects both the mediator and Y, which randomising X does not ensure; the order of measurement and the common causes adjusted for are stated with the analysis.")
}

mediation_analysis_sentence <- function(result) {
  a <- result$mediation_analysis
  if (is.null(a)) return(NULL)
  sprintf("Planned analysis: %s with a %s confidence interval (%s %s per simulated study).%s",
    a$estimator, a$interval, whole(a$draws), if (identical(a$interval, "Monte Carlo")) "draws" else "whole-observation bootstrap resamples",
    if (isTRUE(a$process_style)) " PROCESS-style: complete independent observations, continuous mediators and outcome; not PROCESS itself or all of its options." else " Use this same estimation and interval method in your analysis.")
}

heterogeneity_sentence <- function(result) {
  h <- result$heterogeneity
  if (is.null(h)) return(NULL)
  pct <- function(x) sprintf("%.0f%%", 100 * x)
  r <- identical(h$scale, "Fisher's z")
  sprintf(paste0("Variation between studies: the true %s is planned to vary from study to study with an SD of %s%s, ",
    "so the %s entered is the average across studies (%s). At %s in total, the average chance of significance is %s with this variation, ",
    "against %s if every study had the same %s. With no average %s at all, one study like this would still be ",
    "significant %s of the time rather than at the significance level, because its own true %s is rarely exactly zero. This is not power at the average effect or a guarantee for your setting. For a two-sided test, significance in either direction counts."),
    if (r) "correlation" else "effect", format(h$tau), if (r) " on Fisher's z scale" else "",
    if (r) "correlation" else "effect", if (r) "McShane & B\u00f6ckenholt, 2014" else "Kenny & Judd, 2019",
    whole(h$n), pct(h$power), pct(h$power_without), if (r) "correlation" else "effect",
    if (r) "correlation" else "effect", pct(h$effective_alpha), if (r) "correlation" else "effect")
}

# The same answer with no, small, medium and large variation (Kenny and
# Judd's 25% of a small, medium and large effect), so the starting value is
# a visible assumption, not an answer the researcher inherits.
heterogeneity_range_ui <- function(result) {
  h <- result$heterogeneity
  range <- h$range
  if (is.null(range) || !NROW(range)) return(NULL)
  r <- identical(h$scale, "Fisher's z")
  goal <- h$range_goal %||% result$goal_type
  header <- switch(goal, power = sprintf("Power at %s", whole(h$n)), sample_size = "People needed",
    sensitivity = if (r) "Smallest average correlation" else "Smallest average effect", "Answer")
  show <- function(v) {
    if (is.na(v)) return("not reached")
    switch(goal, power = percent(v), sample_size = whole(v), format(round(v, 3), nsmall = 2))
  }
  # Rows are named by their value, not as small, medium and large: the
  # three reference values are illustrations, not the plausible states.
  names <- c(none = "None (the same in every study)", small = "Example value", medium = "Example value", large = "Example value", entered = "Your value")
  rows <- lapply(seq_len(nrow(range)), function(i) {
    label <- names[[range$level[i]]]
    if (isTRUE(range$entered[i])) label <- "Your value"
    row <- tags$tr(tags$td(label), tags$td(format(range$tau[i])), tags$td(show(range$value[i])))
    if (isTRUE(range$entered[i])) row <- tagAppendAttributes(row, class = "table-active")
    row
  })
  div(class = "result-heterogeneity-range",
    p(paste0("How much the answer depends on the variation you assume. The example values are a quarter of ",
      if (r) "r = .1, .3 and .5" else "Cohen's d = 0.2, 0.5 and 0.8", " (the rule Kenny and Judd, 2019, use",
      if (r) " for d" else "", "): illustrations, not estimates for your field. ",
      "If a meta-analysis of this effect reports how much it varies (tau), that is better evidence than any of these.")),
    tags$table(class = "table table-sm result-heterogeneity-table",
      tags$thead(tags$tr(tags$th("Variation between studies"), tags$th(if (r) "SD (Fisher's z)" else "SD (d)"), tags$th(header))),
      tags$tbody(rows)))
}

# Small telescopes (Simonsohn, 2015), worked out by the engine: d33 from
# pwr, the replication's one-sided test against it from pwrss.

# "What if your assumptions change?" for small telescopes: the plan assumes a true
# effect of 0, so show the power if the effect is real but smaller than
# d33 (the engine's `if_small` table, from pwrss).
telescope_if_small_ui <- function(spec, result) {
  table <- result$small_telescopes$if_small
  if (is.null(table) || !nrow(table)) return(NULL)
  st <- result$small_telescopes
  share <- c("0 (the plan)", "a quarter of", "half of", "three quarters of")
  rows <- lapply(seq_len(nrow(table)), function(i) tags$tr(
    tags$td(if (i == 1) share[1] else sprintf("%s = %s (%s %s)", sub("33$", "", st$effect_name), format(round(table$true_effect[i], 3), nsmall = 2), share[i], st$effect_name)),
    tags$td(percent(table$power[i]))))
  div(class = "result-telescope-if-small",
    p(sprintf(paste0("The plan assumes the true effect is zero. If the effect is real but smaller than %s, the replication is less ",
      "likely to show it is below %s, and a result that is neither significant nor below %s is inconclusive:"),
      st$effect_name, st$effect_name, st$effect_name)),
    tags$table(class = "table table-sm result-telescope-table",
      tags$thead(tags$tr(tags$th("True effect"), tags$th(sprintf("Power to show it is smaller than %s", st$effect_name)))),
      tags$tbody(rows)))
}
telescope_effect_text <- function(st) {
  sprintf("%s = %s", st$effect_name, format(round(st$effect, 3), nsmall = 2))
}

telescope_original_text <- function(st) {
  if (!is.null(st$n1)) sprintf("%s and %s people in its two groups", st$n1, st$n2) else sprintf("%s people", st$n)
}

telescope_sentences <- function(spec, result) {
  st <- result$small_telescopes
  yardstick <- telescope_effect_text(st)
  what <- sprintf("the original study (%s) had a one-in-three chance to detect", telescope_original_text(st))
  headline <- switch(result$goal_type,
    sample_size = {
      n <- result$n_required$n
      sprintf(paste0("To have %s power to show that the effect is smaller than %s if the true effect is zero, the replication needs ",
        "%s participants in total%s, about %s times the original study's sample. %s is the effect %s."),
        percent(spec$goal$power), yardstick, whole(n), group_text(spec, n), format(round(n / st$original_n, 1), nsmall = 1),
        st$effect_name, what)
    },
    sprintf(paste0("With %s participants in total%s, the replication has %s power to show that the effect is smaller than %s ",
      "if the true effect is zero. %s is the effect %s."),
      whole(spec$goal$n), group_text(spec, spec$goal$n), percent(result$curve$power[1]), yardstick, st$effect_name, what)
  )
  c(
    headline = headline,
    detail = sprintf(paste0("This is the small-telescopes test (Simonsohn, 2015). If the replication finds the effect is smaller ",
      "than %s, a study the size of the original could not reliably have detected an effect that small. That doesn't show the ",
      "original result was a false positive, and it says something about the original study only as far as the replication ",
      "recreated its conditions: the same manipulation, of similar strength, measured the same way, in a comparable sample. ",
      "The original estimate (%s) only sets the direction. Worked out by formula: %s from pwr's power function at a power of one ",
      "third and the original study's significance level (%s, two-sided), and the replication's one-sided test against it from %s, ",
      "no simulation. To also have power to detect the original effect if it is real, plan that test separately; if the effect ",
      "might matter only above some size, the equivalence test asks whether it is too small to matter, which suits a very large original study."),
      st$effect_name, format(round(st$original_effect, 3)), st$effect_name, alpha_text(st$original_alpha %||% 0.05),
      sub(" \\(H0.*", "", result$provenance$backend_function))
  )
}

# An effect converted from another form, in words beside the result: what
# was published, what it became and the package function that did it
# (worked out by the engine).
conversion_sentence <- function(result) {
  conv <- result$effect_conversion
  if (is.null(conv)) return(NULL)
  # Cohen's f-squared is G*Power's own input, not only a published form.
  sprintf("Effect size converted: the %s%s of %s%s gives %s = %s, %s.",
    if (identical(conv$from, "f2")) "" else "published ", sub("^an? ", "", conv$from_name), format(conv$value), conversion_details(conv),
    conv$effect_name, format(round(conv$converted, 3), nsmall = 2), conversion_by(conv))
}

# Mediation with a two-group X given as Cohen's d (E16, E17): the path
# the engine found for each d (result > group_d), or NULL.
group_d_found_text <- function(result) {
  gd <- result$group_d
  if (!length(gd$entered)) return(NULL)
  parts <- vapply(names(gd$entered), function(outcome) {
    sprintf("the path X -> %s = %s gives a Cohen's d of %s between the groups on %s%s",
      outcome, format(round(gd$found_paths[[paste0("X->", outcome)]], 3), nsmall = 2), format(gd$entered[[outcome]]), outcome,
      if (identical(outcome, "Y")) " overall" else "")
  }, character(1))
  sprintf("%s (found from a simulated sample of 100,000 people)", paste(parts, collapse = ", and "))
}

group_d_sentence <- function(result) {
  text <- group_d_found_text(result)
  if (is.null(text)) NULL else sprintf("Paths found for the Cohen's d you gave: %s.", text)
}

# The published statistic's df and group sizes, in brackets.
conversion_details <- function(conv) {
  parts <- c(if (!is.null(conv$df_error)) sprintf("error df %s", conv$df_error),
    if (!is.null(conv$n1) && !is.null(conv$n2)) sprintf("groups of %s and %s", conv$n1, conv$n2))
  if (length(parts)) sprintf(" (%s)", paste(parts, collapse = ", ")) else ""
}

# Which function converted it: psych's t2d() for a t or F statistic into d
# or d_z, effectsize's for the rest; or, for a plan saved before powerkit
# 0.24.1 converted t and F that way, the value the plan keeps.
conversion_by <- function(conv) {
  if (isTRUE(conv$earlier)) {
    return(sprintf("as an earlier version of Powerkit converted it and the saved plan records (this version gives %s)",
      format(round(conv$now, 3), nsmall = 2)))
  }
  conversion_package_text(conv$package$name, conv$function_used)
}

conversion_package_text <- function(package, function_used) {
  fun <- sub("\\(.*", "", sub("^[A-Za-z.]+::", "", function_used))
  if (identical(package, "base")) {
    # A risk ratio into group 2's proportion: the ratio times group 1's.
    "as group 1's proportion times the risk ratio"
  } else if (identical(package, "effectsize")) {
    sprintf("with the effectsize package's %s() (Ben-Shachar, L\u00fcdecke & Makowski, 2020)", fun)
  } else if (identical(fun, "t2d")) {
    # The formulas are Lakens's (2013, equations 2 and 7; refs.bib).
    sprintf("with the psych package's %s(), by the formula in Lakens (2013)", fun)
  } else {
    sprintf("with the %s package's %s()", package, fun)
  }
}

# "Does this still apply?" (the new design, 18 October 2026): if the effect
# size changes after the reasoning was written, the reasoning is kept but
# flagged until the user confirms it or edits it. app.R keeps the effect
# values the reasoning was written for; these helpers compare and word them.
effect_snapshot <- function(fields, values) {
  ids <- vapply(Filter(function(f) (isTRUE(f$effect) || isTRUE(f$in_effect_text) || isTRUE(f$conversion)) && field_applies(f, values), fields), `[[`, "", "id")
  vapply(ids, function(id) trimws(paste(as.character(values[[id]] %||% ""), collapse = ", ")), character(1))
}

# Updates the record of which effect values the reasoning was written for,
# and says whether the reasoning is stale. `record` is NULL or
# list(endpoint, source, effect); returns list(record, stale, was).
source_check <- function(record, endpoint, fields, values) {
  src <- trimws(values$just_source %||% "")
  now <- effect_snapshot(fields, values)
  if (!nzchar(src)) return(list(record = NULL, stale = FALSE))
  fresh <- list(endpoint = endpoint, source = src, effect = now)
  if (is.null(record) || !identical(record$endpoint, endpoint) || !identical(record$source, src)) {
    return(list(record = fresh, stale = FALSE))
  }
  if (identical(record$effect, now)) return(list(record = record, stale = FALSE))
  was <- writeup_effect(fields, modifyList(values, as.list(record$effect)))
  list(record = record, stale = TRUE, was = was)
}

source_stale_ui <- function(fields, values) {
  if (!isTRUE(values$source_stale)) return(NULL)
  now <- writeup_effect(fields, values)
  div(class = "alert alert-warning source-stale", role = "alert",
    p(tags$strong("Does your reasoning still apply?"), " You changed the effect size after writing it",
      if (!blank(values$source_was) && !blank(now)) sprintf(" (it was %s; it is now %s)", values$source_was, now), ". ",
      "Your browser can still keep the form answers and your reasoning as a draft. Confirm or edit the reasoning to save the finished result or export its write-up."),
    actionButton("source_still_applies", "Yes, it still applies", class = "btn btn-outline-primary"),
    span(class = "small", " or edit your reasoning under \u201cWhere these numbers come from\u201d and press \u201cCalculate\u201d again."))
}

# The sample size at 80% and at 95% power side by side (the new design:
# no silent default for target power). Exact results only: two more engine
# calls, instant for the formula designs. With "all of several" tests
# (`values`), 80% and 95% are for all of them together.
# `ns`: the two sample sizes when a background run has found them already
# (background_worker(), cost_line_powers()).
cost_line_powers <- function(values) c(claim_power(0.8, values), claim_power(0.9, values), claim_power(0.95, values))
cost_line <- function(spec, result, run = engine_function("run_spec"), seed = 1L, values = list(), ns = NULL) {
  if (!identical(result$goal_type, "sample_size") || simulated(result)) return(NULL)
  n_at <- function(power) {
    if (isTRUE(all.equal(power, spec$goal$power))) return(result$n_required$n)
    s <- spec
    s$goal$power <- power
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) calc$result$n_required$n else NA
  }
  powers <- cost_line_powers(values)
  n <- if (length(ns) == length(powers)) unlist(ns) else vapply(powers, function(p) as.numeric(n_at(p)), numeric(1))
  if (anyNA(n)) return(NULL)
  together <- if (!identical(claim_power(0.8, values), 0.8)) " (for all the tests together)" else ""
  text <- sprintf(
    "For comparison: 80%% power%s needs %s %s%s; 90%% power needs %s%s; 95%% power needs %s%s. Which you choose, and why, belongs in your write-up.",
    together, whole(n[[1]]), n_unit(spec) %||% "participants", group_text(spec, n[[1]]),
    whole(n[[2]]), group_text(spec, n[[2]]), whole(n[[3]]), group_text(spec, n[[3]])
  )
  # The numbers, for the result's comparison table (comparison_ui()).
  structure(text, table = list(title = paste0("Target power", together), levels = c("80%", "90%", "95%"), n = n,
    groups = vapply(n, function(x) trimws(gsub("[()]", "", group_text(spec, x))), character(1)),
    current = which(vapply(c(0.8, 0.9, 0.95), function(x) isTRUE(all.equal(x, spec$goal$power)), logical(1))),
    note = "Which power you choose, and why, belongs in your write-up."))
}

# Shown where the comparison table will be while its sample sizes are
# worked out after the result (background_worker()'s cost_pending).
cost_pending_ui <- function() {
  p(class = "result-cost-pending small", role = "status",
    "Working out the sample sizes for 80%, 90% and 95% power, for comparison\u2026")
}

# A result shown before its comparison, with the comparison's sample sizes
# (`found`, from background_worker(cost_only = TRUE)) added: its own
# power's n is the result's.
calc_cost_done <- function(calc, found, seed = 1L, values = list()) {
  calc$cost_pending <- NULL
  ns <- if (identical(found$status, "ok")) found$cost_ns
  if (length(ns)) {
    ns[is.na(ns) & vapply(cost_line_powers(values), function(p) isTRUE(all.equal(p, calc$spec$goal$power)), logical(1))] <-
      as.numeric(calc$result$n_required$n)
    calc$cost_ns <- ns
    calc$cost_line <- tryCatch(cost_line(calc$spec, calc$result, seed = seed, values = values, ns = ns), error = function(e) NULL)
  }
  calc
}

# What the significance level costs: the sample size at .05, .01 and .005
# side by side, as cost_line() does for power, so alpha is as examined as
# power is. For the basic tests worked out by formula only (three more
# engine calls, each instant); with several tests sharing alpha the level
# is already adjusted, so the line is left out.
alpha_cost_line <- function(spec, result, run = engine_function("run_spec"), seed = 1L, values = list()) {
  if (!identical(result$goal_type, "sample_size") || simulated(result) || !identical(spec$design, "basic_test") ||
      !isTRUE(result$provenance$backend %in% c("pwr", "pwrss", "stats")) || !is.numeric(spec$target_test$alpha) ||
      isTRUE(values$claim %in% c("related", "any", "all"))) return(NULL)
  levels <- c(0.05, 0.01, 0.005)
  n <- vapply(levels, function(a) {
    if (isTRUE(all.equal(a, spec$target_test$alpha))) return(as.numeric(result$n_required$n))
    s <- spec
    s$target_test$alpha <- a
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) as.numeric(calc$result$n_required$n) else NA_real_
  }, numeric(1))
  if (anyNA(n)) return(NULL)
  text <- sprintf("What the significance level costs, at the same power: .05 needs %s %s; .01 needs %s; .005 needs %s. A stricter significance level (.01 or .005) means fewer false positives and more people.",
    whole(n[[1]]), n_unit(spec) %||% "participants", whole(n[[2]]), whole(n[[3]]))
  structure(text, table = list(title = "Significance level, at the same power", levels = c(".05", ".01", ".005"), n = n,
    groups = vapply(n, function(x) trimws(gsub("[()]", "", group_text(spec, x))), character(1)),
    current = which(vapply(levels, function(a) isTRUE(all.equal(a, spec$target_test$alpha)), logical(1))),
    note = "A stricter significance level (.01 or .005) means fewer false positives and more people."))
}

# The comparison under the answer (design review D-22, 12 November 2026):
# the sample size at other target powers and other significance levels, as
# one or two small tables side by side rather than sentences, with the
# level used marked. A line without its numbers (an older caller) is shown
# as the sentence it is.
comparison_ui <- function(spec, ...) {
  lines <- Filter(Negate(is.null), list(...))
  if (!length(lines)) return(NULL)
  unit <- n_unit(spec) %||% "participants"
  one <- function(line) {
    t <- attr(line, "table")
    if (is.null(t)) return(p(class = "result-cost-line", as.character(line)))
    cell <- function(i, tag) tag(class = if (i %in% t$current) "is-current",
      whole(t$n[[i]]), if (nzchar(t$groups[[i]])) tags$span(class = "result-compare-groups", t$groups[[i]]))
    tags$table(class = "result-compare-table",
      tags$caption(t$title),
      tags$thead(tags$tr(tags$th(scope = "col", class = "visually-hidden", "Level"),
        lapply(seq_along(t$levels), function(i) tags$th(scope = "col", class = if (i %in% t$current) "is-current",
          t$levels[[i]], if (i %in% t$current) tags$span(class = "visually-hidden", " (yours)"))))),
      tags$tbody(tags$tr(tags$th(scope = "row", paste0(toupper(substr(unit, 1, 1)), substring(unit, 2))), lapply(seq_along(t$n), cell, tag = tags$td))))
  }
  notes <- Filter(Negate(is.null), lapply(lines, function(l) attr(l, "table")$note))
  div(class = "result-compare",
    div(class = "result-compare-tables", lapply(lines, one)),
    if (length(notes)) p(class = "result-compare-note", paste(notes, collapse = " ")))
}

# Welch's t-test is powerkit's default for two groups; G*Power and pwr plan
# for Student's. The same plan by Student's test, in one line, so a
# researcher checking powerkit against the tool they know sees the matching
# number without changing the test (one more engine call, by formula).
usual_test_line <- function(spec, result, run = engine_function("run_spec"), seed = 1L) {
  if (!identical(spec$design, "basic_test") || !identical(spec$template, "independent_t") ||
      !identical(spec$target_test$method, "welch_t") || simulated(result) ||
      !isTRUE(result$goal_type %in% c("sample_size", "power")) ||
      (is.numeric(spec$population$tau) && isTRUE(spec$population$tau > 0))) return(NULL)
  student <- spec
  student$target_test$method <- "student_t"
  student$population$sd_ratio <- NULL
  student$options$method <- NULL
  calc <- run_calculation(student, run, seed)
  if (!identical(calc$status, "ok")) return(NULL)
  spreads <- if (isTRUE(all.equal(as.numeric(spec$population$sd_ratio %||% 1), 1))) "" else ", which assumes equal spreads,"
  if (identical(result$goal_type, "sample_size")) {
    n <- calc$result$n_required$n
    same <- isTRUE(all.equal(as.numeric(n), as.numeric(result$n_required$n)))
    return(sprintf("With Student's t-test%s (the usual test) the answer is %s%s%s.",
      spreads, whole(n), group_text(student, n), if (same) ", the same" else ""))
  }
  sprintf("With Student's t-test%s (the usual test) the power is %s.", spreads, sprintf("%.1f%%", 100 * calc$result$curve$power))
}

# The rank tests and the parametric tests they stand in for (17 November
# 2026): on a rank test's result, the same plan by the card's default test,
# by formula assuming normal scores, so the cost or gain of the rank test is
# in view; on the default test's result, one line offering the rank test,
# to be chosen before the data are seen. Each entry: the input screen's
# test field, the rank test's value and name, the default parametric test's
# name, and the parametric tests whose result offers the rank test.
rank_pairs <- list(
  E1 = list(field = "method", rank = "wilcoxon_signed_rank", rank_name = "the Wilcoxon signed-rank test", param_name = "the one-sample t-test", params = "t_test"),
  E2 = list(field = "method", rank = "mann_whitney", rank_name = "the Mann-Whitney test", param_name = "Welch's t-test", params = c("welch_t", "student_t")),
  E3 = list(field = "method", rank = "wilcoxon_signed_rank", rank_name = "the Wilcoxon signed-rank test", param_name = "the paired t-test", params = "t_test"),
  E18 = list(field = "test_version", rank = "kruskal_wallis", rank_name = "the Kruskal-Wallis test", param_name = "Welch's ANOVA", params = c("welch_f", "anova_f")),
  E54 = list(field = "test_version", rank = "friedman", rank_name = "Friedman's test", param_name = "the repeated-measures ANOVA", params = "anova_f")
)

# The test field's default (the parametric test) for a card in rank_pairs.
rank_pair_default <- function(forms, ep_id) {
  pair <- rank_pairs[[ep_id %||% ""]]
  if (is.null(pair)) return(NULL)
  f <- Filter(function(x) identical(x$id, pair$field), form_fields(form_groups(forms, ep_id)))
  if (length(f)) f[[1]]$default
}

# On a rank test's result: the same plan by the card's default test. The
# answer is by formula, which assumes normal scores, and the sentence after
# it says why the two differ, from the numbers themselves.
rank_comparison_line <- function(forms, ep_id, values, spec, result, run = engine_function("run_spec"), seed = 1L) {
  pair <- rank_pairs[[ep_id %||% ""]]
  if (is.null(pair) || !identical(spec$target_test$method, pair$rank) ||
      !isTRUE(result$goal_type %in% c("sample_size", "power"))) return(NULL)
  default <- rank_pair_default(forms, ep_id)
  if (is.null(default)) return(NULL)
  values[[pair$field]] <- default
  values$score_shape <- NULL
  fields <- form_fields(form_groups(forms, ep_id))
  # Fields the default test shows that the rank test didn't (such as the
  # repeated-measures ANOVA's method or Welch's SD ratio) start at their own
  # defaults, as on the input screen; text prompts are not defaults.
  for (f in fields) {
    starts <- !is.null(f$default) && (is.numeric(f$default) || (!is.null(f$choices) && as.character(f$default) %in% names(f$choices)))
    if (starts && field_applies(f, values) && blank(values[[f$id]])) values[[f$id]] <- as.character(f$default)
  }
  if (length(form_problems(fields, values))) return(NULL)
  param <- build_spec(forms, ep_id, fields, values)
  calc <- run_calculation(param, run, seed)
  if (!identical(calc$status, "ok")) return(NULL)
  shape <- spec$population$score_shape %||% "normal"
  shape_word <- sub(" scores.*$", "", score_shape_text(shape))
  power_goal <- identical(result$goal_type, "power")
  if (identical(result$goal_type, "sample_size")) {
    n_rank <- result$n_required$n
    n_param <- calc$result$n_required$n
    if (is.null(n_rank) || is.null(n_param)) return(NULL)
    rank_more <- n_rank > n_param
    same <- n_rank == n_param
    first <- sprintf("Planned for %s instead, by formula assuming normal scores, the answer is %s%s%s.",
      pair$param_name, whole(n_param), group_text(param, n_param), if (same) ", the same" else "")
  } else {
    p_rank <- result$curve$power
    p_param <- calc$result$curve$power
    if (is.null(p_rank) || is.null(p_param)) return(NULL)
    rank_more <- p_rank < p_param
    same <- abs(p_rank - p_param) < 0.005
    first <- sprintf("With %s instead, by formula assuming normal scores, the power is %s.", pair$param_name, sprintf("%.1f%%", 100 * p_param))
  }
  why <- if (same) NULL
    else if (identical(ep_id, "E54") && rank_more) sprintf("Friedman's test ranks each person's scores only against their own other scores, which uses less of the data than the ANOVA does, so it %s even when the scores are normal.",
      if (power_goal) "has noticeably less power" else "needs noticeably more people")
    else if (rank_more && identical(shape, "normal")) sprintf("With normal scores a rank test %s, because it uses only the order of the scores.",
      if (power_goal) "has a little less power" else "needs a few more people")
    else if (rank_more) sprintf("Even with the %s scores you assumed, %s %s here.", shape_word, pair$rank_name, if (power_goal) "has less power" else "needs more people")
    else sprintf("With the %s scores you assumed, %s %s: extreme scores move a rank much less than they pull a mean. The formula's answer assumes normal scores, so it doesn't say how %s itself would do with these scores.",
      shape_word, pair$rank_name, if (power_goal) "has more power" else "needs fewer people", pair$param_name)
  paste(c(first, why), collapse = " ")
}

# On the default test's result, for a card with a rank test version: one
# line offering it, chosen before the data are seen. The sample size is
# planned for the test named on the input screen, and choosing the test
# after a preliminary normality test alters the error rates of the test
# then run (Rochon, Gondan and Kieser, 2012), although in their study the
# two steps together kept an acceptable overall error rate and power.
rank_switch_ui <- function(forms, ep_id, spec, result) {
  pair <- rank_pairs[[ep_id %||% ""]]
  if (is.null(pair) || !isTRUE(result$goal_type %in% c("sample_size", "power")) ||
      !isTRUE(spec$target_test$method %in% pair$params)) return(NULL)
  p(class = "result-rank-switch small",
    sprintf("Might you analyse with %s instead, if the scores turn out skewed? Choose it now: picking the test after a normality test alters its error rates (Rochon, Gondan and Kieser, 2012). ",
      pair$rank_name),
    actionButton("rank_switch", sprintf("Plan with %s instead", pair$rank_name), class = "btn btn-link p-0 align-baseline"))
}

# The explore panel (the new design): power by sample size for any effect
# size the user tries, kept apart from the plan. Every card whose effect is
# one number and whose power comes from a formula (instant): the t-tests
# and the correlation (since October 2026), and since 16 November 2026
# multiple, logistic and Poisson regression, an interaction given by its
# R-squared change, the ANOVAs given by partial eta-squared, one and two
# proportions and two correlations. Each entry says how a value sets the
# spec (`set`), its range, and the value that means no effect (`null`).
# The app only calls the engine.
explore_effect <- function(spec) {
  if (identical(spec$options$method, "simulation") || is_rank_test(spec) || is_rank_correlation(spec)) return(NULL)
  pop <- spec$population
  standardised <- function(field) function(s, x) {
    # The slider is in standardised units, whatever units the plan used.
    s$population$metric <- "standardised"
    s$population$raw <- NULL
    s$population[[field]] <- x
    s
  }
  # Set the value, and drop a conversion from another effect size (such as
  # Cohen's f-squared), which would otherwise replace it.
  plain <- function(field) function(s, x) {
    s$population[[field]] <- x
    s$effect_justification$conversion <- NULL
    s
  }
  one <- function(field, label, lower, upper, null = 0, set = plain(field), ratio = FALSE) {
    list(field = field, label = label, min = lower, max = upper, null = null, set = set, ratio = ratio)
  }
  # A ratio's range sits on the side of 1 the plan's effect is on.
  ratio_range <- function(field, label) {
    if (isTRUE((pop[[field]] %||% 1) < 1)) one(field, label, 0.2, 0.95, null = 1, ratio = TRUE)
    else one(field, label, 1.05, 4, null = 1, ratio = TRUE)
  }
  if (is_bayes_test(spec) && !identical(spec$design, "basic_test")) return(NULL)
  key <- paste(spec$design, spec$template, sep = "/")
  if (identical(spec$design, "factorial_anova") && identical(pop$metric, "eta_squared")) {
    return(one("eta_squared", "Partial eta-squared", 0.005, 0.3))
  }
  switch(key,
    "basic_test/one_sample_t" = one("d", "Cohen's d", 0.05, 1.5, set = standardised("d")),
    "basic_test/independent_t" = one("d", "Cohen's d", 0.05, 1.5, set = standardised("d")),
    "basic_test/paired_t" = one("dz", "d_z", 0.05, 1.5, set = standardised("dz")),
    "basic_test/correlation" = one("r", "Correlation r", 0.05, 0.9, set = standardised("r")),
    "basic_test/one_proportion" = if (!is_bayes_test(spec)) one("p", "Proportion", 0.01, 0.99, null = pop$p0),
    "basic_test/two_proportions" = if (!is_bayes_test(spec)) one("p2", "Group 2's proportion", 0.01, 0.99, null = pop$p1),
    "basic_test/two_correlations" = one("r2", "Group 2's correlation", -0.95, 0.95, null = pop$r1),
    "multiple_regression/r2_zero" = one("r2", "R-squared", 0.005, 0.5),
    "multiple_regression/single_coefficient" = if (identical(spec$target_test$method, "f_test")) one("partial_r2", "Partial R-squared", 0.005, 0.5),
    "multiple_regression/r2_increase" = {
      reduced <- pop$r2_reduced %||% 0
      one("r2_full", "R-squared with all the predictors", round(reduced + 0.005, 3), round(min(0.95, reduced + 0.5), 3), null = reduced)
    },
    "regression_interaction/two_way" = if (identical(pop$metric, "r2_change")) one("r2_change", "R-squared change", 0.002, 0.2),
    "regression_interaction/three_way" = if (identical(pop$metric, "r2_change")) one("r2_change", "R-squared change", 0.002, 0.2),
    "logistic_regression/single_predictor" = ratio_range("odds_ratio", "Odds ratio"),
    "poisson_regression/single_predictor_count" = if (identical(spec$target_test$method, "wald_z")) ratio_range("rate_ratio", "Rate ratio"),
    NULL)
}

# What "no effect" is for the effect explored, in words.
explore_null_text <- function(e) {
  if (isTRUE(e$ratio)) return("1")
  if (identical(e$null, 0)) return("zero")
  sprintf("%s, no difference", format(e$null))
}

# The plan's value of the effect explored: the safeguard value, the value
# converted from another effect size or from the measure's own units, or
# the value entered.
explore_planned <- function(spec, result, e) {
  result$safeguard$lower %||% result$effect_conversion$converted %||% result$effect_from_units$value %||% spec$population[[e$field]]
}

# The step between totals that split into whole groups: the engine's own
# (result$n_step), so unequal groups get a curve too; older saved results
# fall back to 2 for two equal groups.
curve_step <- function(spec, result = NULL) {
  result$n_step %||% if (identical(spec$template, "independent_t") && isTRUE(all.equal(spec$options$allocation_ratio %||% 1, 1))) 2 else 1
}

explore_sizes <- function(spec, result) {
  n <- if (identical(result$goal_type, "sample_size")) result$n_required$n else spec$goal$n
  step <- curve_step(spec, result)
  ns <- step * round(seq(max(8, n / 4), 2 * n, length.out = 12) / step)
  unique(pmax(ns, step * ceiling(8 / step)))
}

# A curve or scenario sets the effect itself, so no safeguard is applied
# to it.
without_safeguard <- function(spec) {
  if (!is.null(spec$effect_justification$safeguard)) {
    spec$effect_justification <- list(type = "smallest_effect_of_interest")
  }
  spec
}

explore_curve <- function(spec, result, effect, run = engine_function("run_spec"), seed = 1L) {
  e <- explore_effect(spec)
  ns <- explore_sizes(spec, result)
  power <- vapply(ns, function(n) {
    s <- without_safeguard(e$set(spec, effect))
    s$goal <- list(type = "power", n = as.integer(n))
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) calc$result$curve$power[1] else NA_real_
  }, numeric(1))
  data.frame(n = ns, power = power)
}

explore_ui <- function(spec, result = NULL) {
  e <- explore_effect(spec)
  if (is.null(e)) return(NULL)
  planned <- explore_planned(spec, result, e)
  # The t-tests and the correlation explore the size of the effect (its
  # absolute value); the others their own scale, from the plan's value.
  start <- if (is.null(planned) || isTRUE(all.equal(planned, e$null))) {
    if (isTRUE(e$ratio)) if (e$min < 1) 0.8 else 1.5 else if (identical(e$min, 0.05)) 0.3 else (e$min + e$max) / 4
  } else if (identical(e$min, 0.05)) abs(planned) else planned
  start <- min(max(start, e$min), e$max)
  step <- if (e$max <= 0.5) 0.005 else 0.01
  div(class = "explore-panel",
    h5(class = "h6", "If the effect were different"),
    p(class = "small", "Power at each sample size for the effect on the slider. The circle is your answer."),
    sliderInput("explore_effect", e$label, min = e$min, max = e$max, value = round(start, if (step < 0.01) 3 else 2), step = step, width = "100%"),
    plotOutput("explore_plot", height = "300px"),
    tags$details(tags$summary("Read the exploration values as a table"), uiOutput("explore_table"))
  )
}

# Three effects side by side: the plan's effect with a smaller
# (conservative) and a larger (optimistic) one the user gives. One number
# hides how much the answer depends on being right about the effect; three
# lines show it. powerkit suggests neither value. The same designs as the
# explore panel; the app only calls the engine.
scenario_names <- c(conservative = "Conservative", expected = "The effect you entered", optimistic = "Optimistic")

# The plan's effect, standardised (worked out by the engine where the
# effect was given in the measure's own units).
scenario_planned <- function(spec, result = NULL) {
  e <- explore_effect(spec)
  if (is.null(e)) return(NULL)
  explore_planned(spec, result, e)
}

scenario_effects <- function(spec, result = NULL, conservative = NA, optimistic = NA) {
  planned <- scenario_planned(spec, result)
  effects <- c(conservative = conservative, expected = if (is.null(planned)) NA else planned, optimistic = optimistic)
  effects[!is.na(effects)]
}

scenario_curves <- function(spec, result, conservative = NA, optimistic = NA, n = NULL, run = engine_function("run_spec"), seed = 1L) {
  e <- explore_effect(spec)
  effects <- scenario_effects(spec, result, conservative, optimistic)
  # Wide enough to show where every line reaches the target power.
  top <- max(c(explore_sizes(spec, result), 1.25 * n), na.rm = TRUE)
  step <- curve_step(spec, result)
  ns <- sort(unique(c(pmax(step * ceiling(8 / step), step * round(seq(8, top, length.out = 15) / step)), n_analysed(result))))
  do.call(rbind, lapply(names(effects), function(k) {
    power <- vapply(ns, function(at) {
      s <- without_safeguard(e$set(spec, effects[[k]]))
      s$goal <- list(type = "power", n = as.integer(at))
      calc <- run_calculation(s, run, seed)
      if (identical(calc$status, "ok")) calc$result$curve$power[1] else NA_real_
    }, numeric(1))
    data.frame(n = ns, power = power, scenario = k)
  }))
}

# The N each effect needs at the plan's target power (or 80% for a plan at
# a fixed N), from the engine; NA where the engine can't give one.
scenario_n <- function(spec, result, conservative = NA, optimistic = NA, run = engine_function("run_spec"), seed = 1L) {
  e <- explore_effect(spec)
  effects <- scenario_effects(spec, result, conservative, optimistic)
  power <- spec$goal$power %||% 0.8
  vapply(effects, function(effect) {
    s <- without_safeguard(e$set(spec, effect))
    s$goal <- list(type = "sample_size", power = power)
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) calc$result$n_required$n else NA_real_
  }, numeric(1))
}

scenario_sentence <- function(spec, n) {
  power <- spec$goal$power %||% 0.8
  parts <- vapply(names(n), function(k) {
    sprintf("%s needs %s", tolower(scenario_names[[k]]), if (is.na(n[[k]])) "a number Powerkit couldn't find" else whole(n[[k]]))
  }, character(1))
  sprintf("For %s power, %s participants in total.", percent(power), paste(parts, collapse = "; "))
}

scenarios_ui <- function(spec, result = NULL) {
  e <- explore_effect(spec)
  planned <- scenario_planned(spec, result)
  # Nothing to compare with a plan for the smallest detectable effect, or
  # with no effect.
  if (is.null(e) || identical(spec$goal$type, "sensitivity") || is.null(planned) || isTRUE(all.equal(planned, e$null))) return(NULL)
  div(class = "scenario-panel",
    h5(class = "h6", "What if the true effect is smaller?"),
    p(class = "small", sprintf(paste0(
      "You planned for %s = %s. Enter the smallest effect you'd still find plausible (closer to %s, in the same direction) and the largest, ",
      "to see power for all three. Powerkit doesn't suggest values."),
      e$label, format(round(planned, 3)), explore_null_text(e))),
    div(class = "d-flex gap-3 flex-wrap",
      numericInput("scenario_conservative", sprintf("Conservative %s", e$label), value = NA, step = 0.01, width = "14rem"),
      numericInput("scenario_optimistic", sprintf("Optimistic %s", e$label), value = NA, step = 0.01, width = "14rem")),
    conditionalPanel("input.scenario_conservative != null || input.scenario_optimistic != null",
      uiOutput("scenario_at_plan"),
      plotOutput("scenario_plot", height = "340px"),
      uiOutput("scenario_n"),
      tags$details(tags$summary("Read the scenario values as a table"), uiOutput("scenario_table"))))
}

# The very same engine-produced points as the plot, with explicit units.
# Missing/failed points stay missing instead of becoming zero power.
curve_points_ui <- function(df, spec, caption) {
  if (!is.data.frame(df) || !nrow(df)) return(p("No curve values are available."))
  scenario <- "scenario" %in% names(df)
  div(style = "max-width:100%; overflow-x:auto", tabindex = "0", role = "region", `aria-label` = caption,
    tags$table(class = "table table-sm",
      tags$caption(caption),
      tags$thead(tags$tr(if (scenario) tags$th(scope = "col", "Assumption"),
        tags$th(scope = "col", paste0("N (", sample_description(spec)$unit, ")")), tags$th(scope = "col", "Power (%)"))),
      tags$tbody(lapply(seq_len(nrow(df)), function(i) tags$tr(
        if (scenario) tags$td(unname(scenario_names[df$scenario[i]]) %||% df$scenario[i]),
        tags$td(whole(df$n[i])),
        tags$td(if (is.na(df$power[i])) "Not calculated" else sprintf("%.2f", 100 * df$power[i])))))))
}

# "The smallest effect I could detect across a range of sample sizes": the
# engine's smallest detectable effect at eight sample sizes up to the
# largest one, at 80% and 95% power. The app only calls the engine.
curve_sizes <- function(spec) {
  n_max <- spec$goal$n
  step <- if (identical(spec$template, "independent_t") && isTRUE(all.equal(spec$options$allocation_ratio %||% 1, 1))) 2 else 1
  ns <- step * round(seq(n_max / 8, n_max, length.out = 8) / step)
  unique(pmax(ns, 8))
}

run_sensitivity_curve <- function(spec, run = engine_function("run_spec"), seed = 1L) {
  main <- run_calculation(spec, run, seed)
  if (!identical(main$status, "ok")) return(main)
  ns <- curve_sizes(spec)
  at <- function(n, power) {
    s <- spec
    s$goal <- list(type = "sensitivity", n = as.integer(n), power = power)
    calc <- run_calculation(s, run, seed)
    if (identical(calc$status, "ok")) calc$result$sensitivity$effect else NA_real_
  }
  main$curve_table <- data.frame(
    n = ns,
    power_80 = vapply(ns, at, numeric(1), power = 0.8),
    power_95 = vapply(ns, at, numeric(1), power = 0.95)
  )
  main
}

# The name of the effect a smallest-detectable-effect result reports
# (run_spec()'s sensitivity$effect_name), in words.
sensitivity_effect_label <- function(effect_name, fallback = "effect") {
  switch(effect_name %||% "",
    d = "d", d_z = "d_z", r = "r", w = "w", p2 = "group 2's proportion",
    r_XW_Y = "correlation of the interaction with Y", r2 = "R-squared", partial_r2 = "partial R-squared",
    r2_change = "R-squared change", eta_squared = "partial eta-squared", V = "Pillai's V",
    odds_ratio = "odds ratio", rate_ratio = "rate ratio", p = "proportion",
    p_second_only = "proportion changing only in the second condition", r_group2 = "group 2's correlation",
    contrast = "contrast", mean_range = "difference between the largest and smallest mean",
    r_second = "second correlation", variance_ratio = "variance ratio", mahalanobis = "Mahalanobis distance",
    bound = "equivalence bound", meta_d = "average effect (Cohen's d)", meta_r = "average correlation",
    rmsea = "RMSEA", factor_r = "factor correlation", latent_slope = "standardised slope",
    p_event2 = "group 2's proportion with the event", hazard_ratio = "hazard ratio",
    slope_difference = "difference in rates of change", icc = "ICC", reliability = "Cronbach's alpha", kappa = "kappa",
    proportion_range = "difference between the highest and lowest proportions", dprime_difference = "difference in d'",
    factorial_odds_ratio = "odds ratio", ratio_of_odds_ratios = "ratio of odds ratios", ratio_of_rate_ratios = "ratio of rate ratios",
    b_XWZ = "three-way coefficient", separation = "separation between neighbouring profiles", loading = "loading", odds_ratio_xw = "interaction odds ratio", rate_ratio_xw = "interaction rate ratio",
    level_change = "change in level", slope_change = "change in trend per time point",
    r_range = "difference between the largest and smallest group's correlation",
    indirect_effect = "indirect effect", index_of_moderated_mediation = "index of moderated mediation",
    mean_difference = "difference between the means", slope = "slope", coefficient = "coefficient",
    fallback)
}

# Results that are a value to reach rather than a size.
# The RMSEA too: for the test of not-close fit it is the largest that
# could be shown to fit closely.
sensitivity_value_names <- c("p2", "p", "p_second_only", "r_group2", "r_second", "rmsea", "p_event2", "icc", "reliability", "kappa")

# Ratios, which are "the smallest" only above 1.
sensitivity_ratio_names <- c("odds_ratio", "rate_ratio", "variance_ratio", "hazard_ratio", "factorial_odds_ratio", "ratio_of_odds_ratios", "ratio_of_rate_ratios", "odds_ratio_xw", "rate_ratio_xw")

# Reliability and agreement: the value the study could show is beyond the
# one named (the ICC, Cronbach's alpha or kappa to beat).
reliability_sensitivity <- function(spec, result) {
  s <- result$sensitivity
  if (!is.list(s) || !isTRUE(s$effect_name %in% c("icc", "reliability", "kappa"))) return(NULL)
  null <- spec$population[[paste0(s$effect_name, "_null")]]
  list(name = sensitivity_effect_label(s$effect_name), null = null, above = isTRUE(s$effect > null),
    value = format(round(s$effect, 3), nsmall = 3))
}

curve_table_ui <- function(spec, result, table) {
  name <- if (identical(result$sensitivity$effect_name, "p2")) "p2" else sensitivity_effect_label(result$sensitivity$effect_name, "effect")
  # Two proportions: the column is group 2's proportion, not a size.
  value <- isTRUE(result$sensitivity$effect_name %in% sensitivity_value_names)
  heading <- function(power) {
    if (identical(name, "p2")) sprintf("Group 2's proportion, %s power", power)
    else if (value) sprintf("%s%s, %s power", toupper(substr(name, 1, 1)), substring(name, 2), power)
    else if (identical(name, "equivalence bound")) sprintf("Narrowest equivalence bound, %s power", power)
    else sprintf("Smallest %s, %s power", name, power)
  }
  tagList(
    h4(class = "h6", "The smallest effect you could detect at each sample size"),
    p(class = "small", if (identical(name, "p2")) {
      sprintf("Group 2's proportion needed (group 1's kept at %s). Larger samples can detect smaller differences; read across to see what each sample size buys.", format(result$sensitivity$p1))
    } else {
      sprintf("%s. Larger samples can detect smaller effects; read across to see what each sample size buys.", result$sensitivity$effect_description)
    }),
    tags$table(class = "table table-sm result-curve-table",
      tags$thead(tags$tr(tags$th("Participants analysed"), tags$th(heading("80%")), tags$th(heading("95%")))),
      tags$tbody(lapply(seq_len(nrow(table)), function(i) tags$tr(
        tags$td(whole(table$n[i])),
        tags$td(format(round(table$power_80[i], 3), nsmall = 3)),
        tags$td(format(round(table$power_95[i], 3), nsmall = 3))
      )))
    )
  )
}

# Guess first: the user's guess next to the answer (forms.R, closing_groups()).
# A guess for power above 1 is read as a percentage.
guess_line <- function(values, result) {
  if (blank(values$guess)) return(NULL)
  g <- parse_number(values$guess)
  if (is.nan(g) || is.na(g)) return(NULL)
  switch(
    result$goal_type,
    sample_size = {
      answer <- result$n_required$n
      sprintf("Your guess: %s participants. The answer: %s, %s.", whole(g), whole(answer), guess_gap(g, answer))
    },
    power = {
      guessed <- if (g > 1) g / 100 else g
      sprintf("Your guess: %s power. The answer: %s.", percent(guessed), percent(result$curve$power[1]))
    },
    sensitivity = sprintf("Your guess: %s. The answer: %s.", format(g), format(round(result$sensitivity$effect, 3), nsmall = 2)),
    NULL
  )
}

guess_gap <- function(guess, answer) {
  if (guess <= 0) return("so your guess was too small")
  ratio <- answer / guess
  if (abs(ratio - 1) <= 0.1) return("close to your guess")
  if (ratio >= 1.5) return(sprintf("%s times your guess", format(round(ratio, 1), nsmall = 1)))
  if (ratio > 1) return(sprintf("%d%% more than your guess", round(100 * (ratio - 1))))
  sprintf("%d%% fewer than your guess", round(100 * (1 - ratio)))
}

# A short warning for effect sizes taken from one earlier study.
source_note <- function(values) {
  if (!identical(values$just_type, "prior_study") || isTRUE(values$sg_use %in% c("yes", "telescopes", "bucss"))) return(NULL)
  "Your effect size comes from one earlier study. An estimate from one study is uncertain, and published estimates are more likely to be ones that came out large. Plan for a value you can defend: the reported estimate with your reason for trusting it, the lower end of its interval (safeguard power), or a smaller value supported by other evidence. The BUCSS R package offers a correction for publication bias."
}

# The power the reported N actually gives (judgement-calls.md G5; the
# maintainer's decision of 17 October 2026). Rounding up to whole people,
# and to equal groups, puts it at or a little above the target. Exact
# results only: the engine's curve holds the exact power at the reported
# N. A simulated N comes from a fitted curve, with no simulation at
# exactly that N, so nothing is shown for it.
actual_power_sentence <- function(spec, result) {
  if (!identical(result$goal_type, "sample_size")) return(NULL)
  n <- result$n_required$n
  # A simulated required n: the power the fitted curve gives there, with
  # its 95% interval (run_spec()'s n_required).
  fitted <- simulated(result)
  at_n <- if (fitted) result$n_required$power %||% NA_real_ else result$curve$power[result$curve$n == n]
  if (length(at_n) != 1 || is.na(at_n)) return(NULL)
  split <- group_split_text(spec, n)
  who <- if (!is.null(n_unit(spec))) {
    sprintf("With %s %s", whole(n), n_unit(spec))
  } else if (is.null(split)) {
    sprintf("With %s participants", whole(n))
  } else {
    sprintf("With %s", split)
  }
  if (!is.null(result$n_required$verification)) {
    return(sprintf("%s, fresh simulated power is about %.1f%%; the selection-adjusted one-sided lower bound is %.1f%%.",
      who, 100 * at_n, 100 * result$n_required$power_lower))
  }
  if (fitted) {
    return(sprintf(
      "%s, power is about %.1f%% (95%% interval %.1f%% to %.1f%%, from the curve fitted to the simulations).%s",
      who, 100 * at_n, 100 * result$n_required$power_lower, 100 * result$n_required$power_upper,
      design_minimum_note(spec, result)
    ))
  }
  sprintf("%s, power is %.1f%%.%s", who, 100 * at_n, design_minimum_note(spec, result))
}

# When the design's smallest sample already gives more than the target
# power (the engine's n_required$at_minimum), N is that minimum, not the
# smallest sample that reaches the target: a smaller study might too.
design_minimum_note <- function(spec, result) {
  if (!isTRUE(result$n_required$at_minimum) || is.null(spec$goal$power)) return("")
  sprintf(" That is more than the %s you aimed for: %s is the smallest sample Powerkit plans for this design, so a smaller study might also reach your target.",
    percent(spec$goal$power), whole(result$n_required$n))
}

# The critical effect size (Perugini et al., 2025): the smallest observed
# effect that would be significant at the n analysed. The engine works it out
# (critical_effect(), from Perugini et al.'s Table 1); this only words it, as
# an observed value rather than an assumed population effect.
critical_effect_value_text <- function(ce) {
  label <- switch(ce$effect_name, d = "Cohen's d", d_z = "d_z", r = "r")
  value <- formatC(ce$value, digits = 2, format = "f")
  switch(ce$alternative,
    two_sided = sprintf("%s beyond \u00b1%s", label, value),
    greater = sprintf("%s above %s", label, value),
    less = sprintf("%s below \u2212%s", label, value))
}

critical_effect_note <- function(spec, result) {
  ce <- result$critical_effect
  # The smallest-effect result says it in its own detail (S-16).
  if (is.null(ce) || identical(spec$goal$type, "sensitivity")) return(NULL)
  sides <- if (identical(ce$alternative, "two_sided")) "two-sided" else "one-sided"
  paste0(sprintf(paste(
    "Critical effect size: at N = %s%s, alpha = %s, %s, an observed %s is significant",
    "(Perugini et al., 2025). Anything smaller in your data won't be, whatever the true effect. This is about the result your data",
    "can show, not the effect assumed for power."),
    whole(ce$n), group_text(spec, ce$n), writeup_alpha(ce$alpha), sides, critical_effect_value_text(ce)),
    critical_effect_welch_text(ce))
}

# Welch's test with equal groups: the critical effect holds when the two
# groups' observed SDs are equal (critical_effect(), engine).
critical_effect_welch_text <- function(ce) {
  if (isTRUE(ce$welch)) " For Welch's test this value assumes the two groups' observed SDs are equal; with unequal SDs it differs a little." else ""
}

# The smallest-effect result (S-16): the effect found significant in most
# studies, beside the smallest observed effect that would be significant
# in any one, so "detect" isn't read as the second.
sensitivity_critical_text <- function(spec, result) {
  ce <- result$critical_effect
  if (is.null(ce)) return(NULL)
  sprintf("\u201cDetect\u201d here means found significant in %s of studies. In any one study of this size, a smaller observed effect is enough: an observed %s would be significant (the critical effect size; Perugini et al., 2025).%s",
    percent(spec$goal$power), critical_effect_value_text(ce), critical_effect_welch_text(ce))
}

critical_effect_sentence <- function(result) {
  ce <- result$critical_effect
  if (is.null(ce)) return(NULL)
  paste0(sprintf("At this sample size, the critical effect size (the smallest observed effect that would be significant; Perugini et al., 2025) is an observed %s.",
    critical_effect_value_text(ce)), critical_effect_welch_text(ce))
}

# Moderated mediation with a yes/no X (E17): in powerkit's validation the
# Monte Carlo test rejected a little more often than alpha with no
# moderated mediation (5.38% in 20,000 null studies, validation-log.md,
# 14 November 2026; upstream-questions.md, power4mome), so the result
# says so.
binary_x_modmed_note <- function(spec) {
  if (!identical(spec$design, "moderated_mediation") || !identical(spec$variables$X$type, "binary")) return(NULL)
  if (!identical(spec$target_test$method %||% "monte_carlo_ci", "monte_carlo_ci")) return(paste(
    "The existing binary-X moderated-mediation calibration warning was measured for maximum likelihood with Monte Carlo intervals.",
    "It is not a calibration estimate for the selected bootstrap analysis; changing the interval is not proof that the issue is resolved."))
  paste(
    "In powerkit's largest check of this test (PROCESS model 7, a yes/no X, 250 people, no moderated mediation), it was significant",
    "in 5.38% of 20,000 simulated studies at alpha .05: close to 5%, but probably slightly above it, so the test is slightly liberal",
    "and the power shown may be a little high. The same interval from separate regressions gave 5.17%.",
    "This is one checked scenario, not a correction for every design."
  )
}

# A yes/no predictor's correlation with Y, read as the difference between
# its groups (E15): the engine works it out (implied_group_difference(),
# psych::r2d() for equal groups); this only words it.
group_difference_note <- function(spec) {
  entries <- tryCatch(engine_function("implied_group_difference")(spec), error = function(e) NULL)
  if (!length(entries)) return(NULL)
  label <- function(role) spec$variables[[role]]$label %||% role
  number <- function(x) formatC(x, digits = 2, format = "f")
  vapply(entries, function(d) {
    split <- if (isTRUE(all.equal(d$p, 0.5))) "two equal groups" else sprintf("%s%% in %s", round(100 * d$p), d$levels[2])
    if (identical(d$kind, "correlation")) {
      sprintf(
        "A correlation of %s between %s and %s means that %s differs from %s by d = %s SDs of %s, averaged over the other predictor (%s). The interaction is what is tested.",
        number(d$r), d$label, label(d$outcome), d$levels[2], d$levels[1], number(d$d), label(d$outcome), split
      )
    } else {
      sprintf(
        "A standardised path of %s from %s to %s means that %s differs from %s by d = %s SDs of %s (%s).",
        number(d$r), d$label, label(d$outcome), d$levels[2], d$levels[1], number(d$d), label(d$outcome), split
      )
    }
  }, character(1))
}

# Technical details, for checking a result against G*Power or R: the
# test's statistic, degrees of freedom, critical value and noncentrality,
# as the package reported them at the n analysed (run_spec()'s `details`).
# powerkit never computes them; where no package reports them, the section
# says so.
technical_details_ui <- function(result) {
  d <- result$details
  # Generic tests (E50) take the statistic and df from the user.
  if (is.null(d) && identical(result$goal_type, "power") && is.na(result$curve$n[1])) return(NULL)
  number <- function(x) trimws(formatC(x, digits = 3, format = "fg", big.mark = ","))
  lines <- if (simulated(result)) {
    list("Not applicable: this result was simulated, so there is no single critical value or noncentrality parameter. The reproducibility record gives the seed and replications, and the R script reruns every simulation.")
  } else if (identical(result$goal_type, "sensitivity")) {
    list("Not given for a sensitivity analysis, where the effect size is the answer rather than an input; calculate power at that effect to see them.")
  } else if (is.null(d) && !is.null(result$bayes)) {
    list("Not applicable: a Bayes factor design decides by the Bayes factor reaching its threshold, not by a test statistic passing a critical value, so there is no critical value or noncentrality parameter to give.")
  } else if (is.null(d)) {
    list(sprintf("Not reported for this design: %s doesn't return them.", result$provenance$backend))
  } else {
    stat <- if (d$statistic == "chi-square") "Chi-square" else d$statistic
    df <- if (all(is.na(d$df))) NULL else if (length(d$df) == 2) {
      sprintf("Degrees of freedom: %s and %s.", number(d$df[1]), number(d$df[2]))
    } else {
      sprintf("Degrees of freedom: %s.", number(d$df))
    }
    critical <- if (d$statistic == "count") {
      sprintf("Critical counts: %s (as %s reports them). Because counts are whole numbers, the test's actual alpha is %.2f%%, not the alpha you set.",
        paste(number(d$critical), collapse = " and "), d$source, 100 * d$actual_alpha)
    } else if (length(d$critical) == 2 && isTRUE(all.equal(d$critical[1], -d$critical[2]))) {
      sprintf("Critical value: %s = ±%s (two-sided).", stat, number(d$critical[2]))
    } else {
      sprintf("Critical value: %s = %s.", stat, paste(number(d$critical), collapse = " and "))
    }
    ncp <- if (is.na(d$ncp)) NULL else if (d$statistic == "z") {
      sprintf("Noncentrality: the mean of z under your effect is %s.", number(d$ncp))
    } else {
      sprintf("Noncentrality parameter: %s.", number(d$ncp))
    }
    c(list(sprintf("Test statistic: %s.", stat)), list(df), list(critical), list(ncp), list(d$note),
      list(sprintf("Reported by %s at N = %s.", d$source, whole(n_analysed(result)))))
  }
  tags$details(class = "result-more result-technical",
    tags$summary("Technical details"),
    tags$ul(lapply(Filter(Negate(is.null), lines), tags$li)),
    p(class = "small", "The R script (under \u201cWrite it up\u201d) reproduces the whole calculation with the package alone."))
}

# The n the result is about: the required n, or the goal's n.


# Analysed and to recruit, when the user gave an attrition rate (the
# maintainer's decision of 17 October 2026). The engine works out the
# number to recruit (run_spec()'s `recruitment`); this only words it.
recruitment_lines <- function(result, spec = NULL) {
  sample_unit <- sample_description(spec)$unit
  r <- result$recruitment
  if (!is.list(r)) return(NULL)
  groups <- function(sizes) {
    if (length(sizes) < 2 || is.na(r$unit)) return("")
    if (length(unique(sizes)) == 1) return(sprintf(" (%s per %s)", whole(sizes[1]), r$unit))
    sprintf(" (%s)", paste(sprintf("%s in %s %d", whole(sizes), r$unit, seq_along(sizes)), collapse = " and "))
  }
  c(
    analysed = sprintf("Analysed: %s %s%s.", whole(r$n_analysed), sample_unit, groups(r$groups_analysed)),
    recruit = sprintf(
      "To recruit: %s %s%s, allowing for %s attrition (each group's analysed number divided by %s, rounded up).",
      whole(r$n_recruit), sample_unit, groups(r$groups_recruit), percent_attrition(r$attrition), format(1 - r$attrition)
    ),
    caveat = attrition_caveat
  )
}

percent_attrition <- function(a) paste0(format(100 * a), "%")

attrition_caveat <- "Dividing by (1 \u2212 attrition) is a common but crude heuristic: it ignores how missing data will be handled in the analysis (Rubin, M., 2025, International Journal of Psychology, doi:10.1002/ijop.70017)."

# Planned power, not "observed power" (setting result_wording).
not_observed_power <- "This is planned power for the effect you entered, before the study is run. \"Observed power\" worked out from a finished study adds nothing to its p-value."

# --- The result screen -------------------------------------------------------------

calculating_ui <- function() {
  div(class = "result-panel calculating", role = "status", tabindex = "-1",
    p(tags$strong("Calculating with powerkit's engine…"), " This takes a few seconds."))
}

# For a background run: an estimated progress bar, the time so far and a
# Cancel button. The bar and time are updated in place (calc_progress
# message in app.R); only the first line is announced to screen readers.
calculating_background_ui <- function(usual, title = "Calculating with powerkit's engine\u2026", keep = FALSE) {
  usual_words <- if (is.na(usual)) NULL else if (usual < 120) sprintf("%s seconds", whole(usual)) else sprintf("%s minutes", whole(round(usual / 60)))
  div(class = "result-panel calculating calc-progress", tabindex = "-1",
    p(role = "status", tags$strong(title),
      # The usual times were measured on a recent computer; the shared
      # online server is slower (11 November 2026: a 30-second estimate
      # took two minutes there), so the online copy says so.
      if (!is.null(usual_words)) sprintf(" This takes about %s on a recent computer%s.", usual_words,
        if (isTRUE(getOption("powerkit.local"))) "" else "; the online version shares a small server and can take several times longer")),
    tags$label(`for` = "calc-progress-bar", class = "small", "Progress, estimated from the usual run time"),
    tags$progress(id = "calc-progress-bar", max = "100", value = "0", style = "width: 100%; height: 1.25rem;"),
    p(id = "calc-progress-text", class = "small", progress_text(0, usual)),
    # A run that takes a while can carry on in a study plan while the
    # person does something else (16 November 2026). Shown once the run
    # has gone on for keep_offer_after seconds (calc_progress's `keep`),
    # so a quick search never shows it.
    if (isTRUE(keep)) div(id = "calc-keep", class = "calc-keep", hidden = NA,
      p(class = "small mb-1", "Taking a while? It can carry on in a study plan while you do something else in Powerkit. Keep this browser tab open: closing it stops the run."),
      actionButton("calc_keep", "Keep it running in my study plan", class = "btn btn-outline-primary me-2")),
    actionButton("calc_cancel", "Cancel", class = "btn btn-outline-danger"))
}

# How long a run goes on before it is offered a place in a study plan.
keep_offer_after <- 10

# On the input screen once a run has moved to a study plan.
kept_run_moved_ui <- function(plan_name) {
  div(class = "result-panel calc-kept", role = "status", tabindex = "-1",
    p(tags$strong(sprintf("Running in your study plan \u201c%s\u201d.", plan_name))),
    p("You can leave this screen and carry on: its progress is shown on the plan, and the result is added there when it finishes. Keep this browser tab open: closing it stops the run."),
    actionLink("plan_view", "See the study plan"))
}

cancelled_ui <- function() {
  div(class = "form-problems", role = "status", tabindex = "-1",
    h3(class = "h5", "Calculation cancelled"),
    p("Nothing was calculated. Change your answers if you like, and choose \u201cCalculate\u201d to run it again."))
}

# The values the user entered, as "label: value" lines (fields that apply
# only).
entered_lines <- function(fields, values) {
  out <- character()
  for (f in fields) {
    v <- values[[f$id]]
    if (blank(v) || !field_applies(f, values)) next
    shown <- if (!is.null(f$choices) && !is.null(f$choices[[as.character(v)]])) f$choices[[as.character(v)]] else gsub("\n", " / ", as.character(v))
    out <- c(out, sprintf("%s: %s", f$label, shown))
  }
  out
}

# Pairwise comparisons after a one-way ANOVA (E18, E54): the chosen pair's
# t-test, adjusted across all the pairwise comparisons, simulated by the
# engine with Superpower's ANOVA_power(); or its rank test (17 November
# 2026: a Mann-Whitney test of each pair or Dunn's test on E18, a
# signed-rank test of each pair or Conover's test on E54), simulated with
# Spower.
is_pairwise <- function(spec) identical(spec$target_test$effect, "pairwise")

pairwise_test_name <- function(spec) {
  k <- length(unlist(spec$variables$A$levels))
  pair <- unlist(spec$target_test$comparison)
  adjust <- switch(spec$target_test$p_adjust %||% "holm",
    holm = "Holm's adjustment", bonferroni = "Bonferroni's adjustment", none = "no adjustment")
  within <- identical(spec$template, "oneway_within")
  test <- switch(spec$target_test$method %||% "t_test",
    mann_whitney = "Mann-Whitney test",
    dunn = "Dunn's test (on the ranks of all the groups together)",
    wilcoxon_signed_rank = "Wilcoxon signed-rank test",
    conover = "Conover's test (on the ranks of each person's scores across all the conditions)",
    if (within) "paired t-test" else "t-test")
  name <- sprintf("a %s comparing %s with %s, one of the %d pairwise comparisons, with %s for their number",
    test, pair[1], pair[2], choose(k, 2), adjust)
  if (identical(spec$target_test$method %||% "t_test", "t_test")) return(name)
  shape <- score_shape_text(spec$population$score_shape)
  if (within) shape <- sub("scores", "deviations from each person's own level", shape)
  sprintf("%s, simulated assuming %s", name, shape)
}

# The rank tests (Wilcoxon signed-rank, Mann-Whitney, Brunner-Munzel,
# Kruskal-Wallis, Friedman): a test version on E1, E2, E3, E18 and E54,
# simulated by the engine with Spower. Yuen's trimmed-means tests (E2, E3)
# aren't rank tests but take the same route: simulated, with a score
# shape, and no formula to compare with.
is_rank_test <- function(spec) {
  isTRUE(spec$target_test$method %in% c("wilcoxon_signed_rank", "mann_whitney", "brunner_munzel", "yuen", "kruskal_wallis", "friedman", "aligned_rank_transform",
    "dunn", "conover"))
}

# The trend tests across groups in order: Jonckheere-Terpstra (E64) and
# Cochran-Armitage (E66).
is_trend_test <- function(spec) {
  identical(spec$target_test$method, "jonckheere_terpstra") || identical(spec$template, "proportion_trend")
}

# Spearman's rho and Kendall's tau: a test version on E4, simulated by the
# engine with Spower on scores of the chosen shape.
is_rank_correlation <- function(spec) isTRUE(spec$target_test$method %in% c("spearman", "kendall"))

rank_correlation_name <- function(spec) {
  sprintf("a test of %s, simulated assuming %s with Pearson's correlation as entered",
    if (identical(spec$target_test$method, "spearman")) "Spearman's rho" else "Kendall's tau",
    score_shape_text(spec$population$score_shape))
}

score_shape_text <- function(shape) {
  switch(shape %||% "normal",
    normal = "normally distributed scores",
    skewed = "skewed scores (a standardised chi-square distribution with 10 df)",
    heavy_tailed = "heavy-tailed scores (a t distribution with 3 df)")
}

rank_test_name <- function(spec) {
  test <- switch(spec$template,
    one_sample_t = "a one-sample Wilcoxon signed-rank test",
    paired_t = "a Wilcoxon signed-rank test of paired measurements",
    independent_t = "a Mann-Whitney (Wilcoxon rank-sum) test",
    oneway_between = "a Kruskal-Wallis test",
    oneway_within = "Friedman's test")
  shape <- score_shape_text(spec$population$score_shape)
  if (identical(spec$template, "paired_t")) shape <- sub("scores", "differences", shape)
  if (identical(spec$template, "oneway_within")) shape <- sub("scores", "deviations from each person's own level", shape)
  if (identical(spec$target_test$method, "aligned_rank_transform")) {
    a <- spec$variables$A$label %||% "the first factor"
    b <- spec$variables$B$label %||% "the second factor"
    effect <- switch(spec$target_test$effect, main_effect_A = sprintf("the main effect of %s", a), main_effect_B = sprintf("the main effect of %s", b),
      interaction = sprintf("the %s by %s interaction", a, b))
    design <- switch(spec$template,
      "2x2_mixed" = , mixed = sprintf("%s between participants, %s within", a, b),
      factorial_within = "two within-participants factors",
      "two between-participants factors")
    within <- isTRUE(spec$template %in% c("2x2_mixed", "mixed", "factorial_within"))
    return(sprintf("an aligned rank transform ANOVA of %s (%s), simulated assuming %s%s", effect, design,
      if (within) sub("scores", "deviations from each person's own level", shape) else shape,
      if (within) sprintf(" and a correlation of %s between a person's scores", paste(format(unique(unlist(spec$population$r))), collapse = " and ")) else ""))
  }
  if (identical(spec$target_test$method, "yuen")) {
    trim <- sprintf("%g%%", 100 * (spec$target_test$trim %||% 0.2))
    shape <- score_shape_text(spec$population$score_shape)
    if (identical(spec$template, "paired_t")) {
      return(sprintf("Yuen's paired test of %s trimmed means, simulated assuming %s and a correlation of %s between the two measurements",
        trim, shape, format(spec$population$r)))
    }
    return(sprintf("Yuen's test of %s trimmed means, simulated assuming %s, with group 2's SD %s times group 1's",
      trim, shape, format(spec$population$sd_ratio %||% 1)))
  }
  if (identical(spec$target_test$method, "brunner_munzel")) {
    ratio <- spec$population$sd_ratio %||% 1
    return(sprintf("a Brunner-Munzel test, simulated assuming %s, with group 2's SD %s times group 1's", shape, format(ratio)))
  }
  sprintf("%s, simulated assuming %s", test, shape)
}

# Bayes factor t-tests: a test version on E1, E2 and E3, calculated by
# the engine with bfpwr. There is no alpha: "power" is the chance that
# BF10 reaches the threshold.
is_bayes_test <- function(spec) identical(spec$target_test$method, "bayes_factor")

bayes_settings_text <- function(spec) {
  tt <- spec$target_test
  if (is_bayes_binomial(spec)) {
    return(sprintf("evidence threshold: BF10 of at least %s; Beta(%s, %s) prior%s",
      format(tt$evidence_threshold %||% 10), format(tt$prior_a %||% 1), format(tt$prior_b %||% 1),
      if (identical(tt$alternative %||% "two_sided", "two_sided")) "" else if (identical(tt$one_sided_null, "directional"))
        "; at or below the fixed value against above it" else "; the fixed value against one side"))
  }
  if (is_bayes_correlation(spec)) {
    return(sprintf("evidence threshold: BF10 of at least %s; stretched beta prior of width %s%s",
      format(tt$evidence_threshold %||% 10), format(signif(tt$prior_width %||% 1, 3)),
      if (isTRUE(all.equal(tt$prior_width %||% 1, 1))) " (every correlation equally likely beforehand)" else ""))
  }
  if (is_bayes_proportions(spec)) {
    return(sprintf("evidence threshold: BF10 of at least %s; contingency table Bayes factor, group sizes fixed, prior concentration %s%s",
      format(tt$evidence_threshold %||% 10), format(signif(tt$prior_concentration %||% 1, 3)),
      ""))
  }
  if (is_bayes_table(spec)) {
    plan <- tt$sampling_plan %||% "rows_fixed"
    return(sprintf("evidence threshold: BF10 of at least %s; contingency table Bayes factor, %s, prior concentration %s%s",
      format(tt$evidence_threshold %||% 10), bayes_plan_words[[plan]], format(signif(tt$prior_concentration %||% 1, 3)),
      ""))
  }
  if (is_bayes_anova(spec)) {
    return(sprintf("evidence threshold: BF10 of at least %s; Cauchy prior on the group effects, r scale %s%s",
      format(tt$evidence_threshold %||% 10), format(signif(tt$prior_scale %||% 0.5, 3)),
      ""))
  }
  if (is_bayes_factorial(spec)) {
    return(sprintf("evidence threshold: an inclusion Bayes factor of at least %s, %s; Cauchy prior on the effects, r scale %s%s%s",
      format(tt$evidence_threshold %||% 10),
      if (identical(tt$inclusion, "matched_models")) "across matched models" else "across all models",
      format(signif(tt$prior_scale %||% 0.5, 3)),
      if (is_bayes_ancova(spec)) sprintf(", and on the covariates' slopes, r scale %s", format(signif(tt$prior_scale_covariates %||% 0.354, 3))) else "",
      ""))
  }
  if (is_bayes_regression(spec)) {
    return(sprintf("evidence threshold: BF10 of at least %s; Cauchy prior on the standardised coefficients, r scale %s%s",
      format(tt$evidence_threshold %||% 10), format(signif(tt$prior_scale %||% 0.354, 3)),
      ""))
  }
  sprintf("evidence threshold: BF10 of at least %s; %s",
    format(tt$evidence_threshold %||% 10), bayes_t_prior_words(tt, short = TRUE))
}

# The analysis prior of a Bayes factor t-test in words: the JZS Cauchy prior
# centred on 0, or an informed t prior with its location and degrees of
# freedom.
bayes_t_prior_words <- function(tt, short = FALSE) {
  scale <- format(signif(tt$prior_scale %||% (1 / sqrt(2)), 3))
  location <- tt$prior_location %||% 0
  df <- tt$prior_df %||% 1
  if (location == 0 && df == 1) {
    return(if (short) sprintf("Cauchy prior scale %s", scale) else sprintf("a JZS Bayes factor with a Cauchy analysis prior of scale %s on the effect size", scale))
  }
  shape <- if (df == 1) "Cauchy" else sprintf("t (%s degrees of freedom)", format(signif(df, 3)))
  if (short) {
    return(sprintf("informed %s prior, location %s, scale %s", shape, format(signif(location, 3)), scale))
  }
  sprintf("an informed Bayes factor with a %s analysis prior of location %s and scale %s on the effect size", shape, format(signif(location, 3)), scale)
}

# The inclusion Bayes factor of an effect in a factorial or repeated-measures
# ANOVA (BayesFactor's anovaBF()) or an ANCOVA (generalTestBF()), simulated:
# no direction, BayesFactor's (and JASP's) r scales by default.
is_bayes_factorial <- function(spec) {
  is_bayes_test(spec) && isTRUE(spec$template %in% c("2x2_between", "factorial_between", "oneway_within", "factorial_within",
    "2x2_mixed", "mixed", "oneway_ancova", "factorial_ancova", "factorial_three"))
}
is_bayes_ancova <- function(spec) is_bayes_test(spec) && isTRUE(spec$template %in% c("oneway_ancova", "factorial_ancova"))

# The Bayes factor one-way ANOVA (BayesFactor's oneWayAOV.Fstat()): no
# direction, and BayesFactor's (and JASP's) r scale of 0.5 by default.
is_bayes_anova <- function(spec) is_bayes_test(spec) && identical(spec$template, "oneway_between")

# The Bayes factor for R-squared, an R-squared increase or one coefficient
# (BayesFactor's linearReg.R2stat()): no direction, and its (and JASP's) r scale of
# 0.354 by default.
is_bayes_regression <- function(spec) is_bayes_test(spec) && isTRUE(spec$template %in% c("r2_zero", "r2_increase", "single_coefficient"))

# The Bayes factor test of a table (BayesFactor's contingencyTableBF(),
# simulated): no direction, JASP's sampling plan by default.
is_bayes_table <- function(spec) is_bayes_test(spec) && identical(spec$template, "chi_square_independence")

bayes_plan_words <- list(
  rows_fixed = "the first variable's totals fixed",
  columns_fixed = "the second variable's totals fixed",
  joint_multinomial = "only the total fixed (joint multinomial)",
  poisson = "no total fixed (Poisson)"
)

is_bayes_binomial <- function(spec) is_bayes_test(spec) && identical(spec$template, "one_proportion")
is_bayes_correlation <- function(spec) is_bayes_test(spec) && identical(spec$template, "correlation")
is_bayes_proportions <- function(spec) is_bayes_test(spec) && identical(spec$template, "two_proportions")

# The design prior SD of a Bayes factor test, whichever name it has.
bayes_design_sd <- function(spec) spec$population$effect_sd %||% spec$population$p_sd %||% spec$population$r_sd %||% 0

bayes_test_name <- function(spec) {
  switch(spec$template,
    one_proportion = "a Bayes factor test of one proportion",
    correlation = "a Bayes factor test of Pearson's correlation",
    two_proportions = "a Bayes factor test of two proportions",
    one_sample_t = "a one-sample Bayes factor t-test",
    paired_t = "a paired-samples Bayes factor t-test",
    independent_t = "an independent-samples Bayes factor t-test",
    oneway_between = "a Bayes factor one-way ANOVA",
    r2_zero = "a Bayes factor test of R-squared in a linear regression",
    r2_increase = "a Bayes factor test of an R-squared increase in a linear regression",
    single_coefficient = "a Bayes factor test of one coefficient in a linear regression",
    oneway_ancova = ,
    factorial_ancova = "a Bayes factor ANCOVA",
    "2x2_between" = ,
    factorial_between = "a Bayes factor between-participants ANOVA",
    oneway_within = ,
    factorial_within = "a Bayes factor repeated-measures ANOVA",
    factorial_three = "a Bayes factor three-factor ANOVA",
    "2x2_mixed" = ,
    mixed = "a Bayes factor mixed ANOVA",
    chi_square_independence = "a Bayes factor test of association")
}

# Results in Bayes factor terms: what the chance is a chance of, and what
# the same sample would show if there were no effect (from the engine's
# bayes summary).
bayes_wording <- function(text) {
  text <- gsub("would get a significant result with", "would find evidence at the threshold for the effect with", text, fixed = TRUE)
  text <- gsub("would get a significant result", "would find evidence at the threshold for the effect", text, fixed = TRUE)
  text <- gsub("([0-9]+%) power to detect the effect you entered", "a \\1 chance of evidence at the threshold for the effect you entered (its power)", text)
  text <- gsub("the study has ([0-9]+%) power", "the study has a \\1 chance of evidence at the threshold (its power)", text)
  # "an 80%", "an 11%", "an 18%".
  gsub("\\ba ((8[0-9]?|11|18)%)", "an \\1", text, perl = TRUE)
}

bayes_sentence <- function(spec, result) {
  b <- result$bayes
  if (is.null(b)) return(NULL)
  k <- format(b$evidence_threshold)
  c(
    if (b$effect_sd > 0) sprintf(paste(
      if (is_bayes_binomial(spec) || is_bayes_proportions(spec)) "This averages over true proportions spread around yours with an SD of %s (a beta design prior), so it is the average power over your uncertainty:" else
      if (is_bayes_correlation(spec)) "This averages over true correlations spread around yours with an SD of %s (a stretched beta design prior), so it is the average power over your uncertainty:" else
      "This averages over true effects spread around yours with an SD of %s (the design prior), so it is the average power over your uncertainty:",
      "the chance of evidence at the threshold given what you believe now, rather than if one guessed effect were exactly right",
      "(O'Hagan, Stevens and Campbell, 2005, call this assurance)."), format(b$effect_sd)),
    if (simulated_zero(b)) sprintf(
      "If there were no %s, none of %s simulated studies of %s gave evidence at the threshold that there is none (BF01 of at least %s), so the chance is below about %s (a one-sided 95%% upper bound), not zero; misleading evidence at the threshold for %s came %s of the time.",
      bayes_null_what(spec), whole(b$null_nrep), whole(b$n), k, simulated_zero_bound(b$null_nrep), bayes_null_article(spec), percent(b$misleading_evidence)
    ) else if (!is.null(b$null_nrep)) sprintf(
      "If there were no %s, a study of %s would give evidence at the threshold that there is none (BF01 of at least %s) %s of the time, and misleading evidence at the threshold for %s %s of the time (from %s simulated studies with no %s).",
      bayes_null_what(spec), whole(b$n), k, percent(b$evidence_for_null), bayes_null_article(spec), percent(b$misleading_evidence), whole(b$null_nrep), bayes_null_what(spec)
    ) else if (b$evidence_for_null > 0) sprintf(
      "If there were no effect, a study of %s would give evidence at the threshold that there is none (BF01 of at least %s) %s of the time, and misleading evidence at the threshold for an effect %s of the time.",
      whole(b$n), k, percent(b$evidence_for_null), percent(b$misleading_evidence)
    ) else sprintf(
      "If there were no effect, a study of %s couldn't give evidence at the threshold that there is none (BF01 of at least %s): it is too small for that, however the data fall. It would give misleading evidence at the threshold for an effect %s of the time.",
      whole(b$n), k, percent(b$misleading_evidence)
    )
  )
}

# The methods paragraph's Bayesian sentences (Schonbrodt & Wagenmakers,
# 2018): the design prior, as distinct from the analysis prior, and what a
# study of this size would show if there were no effect. Third person, for
# a paper; bayes_sentence() above words the same numbers for the results
# screen.
bayes_design_prior_sentence <- function(spec, result) {
  b <- result$bayes
  if (is.null(b)) return(NULL)
  if (b$effect_sd > 0) {
    kind <- if (is_bayes_binomial(spec) || is_bayes_proportions(spec)) "a beta design prior on the proportions" else
      if (is_bayes_correlation(spec)) "a stretched beta design prior on the correlation" else "a normal design prior on the effect size"
    sprintf(paste("The uncertainty about the true effect was expressed as %s with an SD of %s around that value, so the probabilities",
      "reported are averaged over it (assurance; O'Hagan, Stevens & Campbell, 2005), not conditional on one assumed effect."), kind, format(b$effect_sd))
  } else {
    "The design prior is a point at that value, so the probabilities reported assume the true effect is exactly that size."
  }
}

# What "no effect" is for the no-effect side: an association for a table,
# an effect otherwise.
bayes_null_what <- function(spec) if (is_bayes_table(spec)) "association" else "effect"
bayes_null_article <- function(spec) paste("an", bayes_null_what(spec))

# A simulated probability of 0: none of nrep studies, with the exact
# one-sided 95% upper bound (1 - 0.05^(1/nrep)), since a simulation can't
# show the event is impossible.
simulated_zero_bound <- function(nrep) sprintf("%.2g%%", 100 * (1 - 0.05^(1 / nrep)))
simulated_zero <- function(b) !is.null(b$null_nrep) && isTRUE(b$evidence_for_null == 0)

bayes_null_writeup <- function(spec, result) {
  b <- result$bayes
  if (is.null(b)) return(NULL)
  k <- format(b$evidence_threshold)
  what <- bayes_null_what(spec)
  if (simulated_zero(b)) {
    return(sprintf(paste("If there were no %s, none of %s simulated studies of %s reached evidence at the threshold for its absence (BF01 of at least %s;",
      "a one-sided 95%% upper bound of %s for its probability), and the probability of misleading evidence at the threshold for an %s (BF10 of at least %s) would be %s."),
      what, whole(b$null_nrep), whole(b$n), k, simulated_zero_bound(b$null_nrep), what, k, percent(b$misleading_evidence)))
  }
  if (b$evidence_for_null > 0) {
    sprintf(paste("If there were no %s, the probability of evidence at the threshold for its absence (BF01 of at least %s) would be %s,",
      "and of misleading evidence at the threshold for an %s (BF10 of at least %s) %s%s."),
      what, k, percent(b$evidence_for_null), what, k, percent(b$misleading_evidence),
      if (!is.null(b$null_nrep)) sprintf(" (from %s simulated studies with no %s)", whole(b$null_nrep), what) else "")
  } else {
    sprintf(paste("If there were no %s, a study of %s could not reach evidence at the threshold for its absence (BF01 of at least %s) whatever the data,",
      "and the probability of misleading evidence at the threshold for an %s (BF10 of at least %s) would be %s."),
      what, whole(b$n), k, what, k, percent(b$misleading_evidence))
  }
}

departures_for <- function(forms, ep_id, spec) {
  keys <- unlist(forms$forms[[ep_id]]$departures)
  if (is_corrected_count_test(spec)) keys <- setdiff(keys, c("5", "9", "10", "11"))
  if (identical(spec$template, "chi_square_independence") &&
      (length(spec$variables$X$levels) != 2L || length(spec$variables$Y$levels) != 2L)) keys <- setdiff(keys, "5")
  if (identical(spec$target_test$method, "ols_percentile_bootstrap")) keys <- setdiff(keys, c("6", "7"))
  # The quick estimate fits no lavaan model and draws no interval.
  if (identical(spec$target_test$method, "joint_significance")) keys <- setdiff(keys, c("6", "8"))
  if (!spec$template %in% c("process_58", "process_59")) keys <- setdiff(keys, "19")
  # Departure 20 (both of each DIF item's parameters tested) applies unless
  # the user keeps irtpwr's own choice.
  if (!identical(spec$template, "dif") || identical(spec$target_test$free_parameters, "differing")) keys <- setdiff(keys, "20")
  # Departure 1 is about the interaction's required N only.
  if (!identical(spec$target_test$effect, "interaction") || is_rank_test(spec)) keys <- setdiff(keys, "1")
  # Departures 9, 10 and 11 (a formula for basic tests; Fisher's z for a
  # correlation; the z test for two proportions) apply only when the formula was used, not to simulation
  # or Welch's t-test (whose formula, pwrss's, is chosen by the user).
  if (identical(spec$options$method, "simulation") || identical(spec$target_test$method, "welch_t") || is_rank_test(spec) || is_rank_correlation(spec) || is_bayes_test(spec)) keys <- setdiff(keys, c("9", "10", "11"))
  # Key 10 is the note on Fisher's z, shown when the user chooses it over
  # the exact method (the departure itself was retired on 12 November 2026).
  if (!identical(spec$options$correlation_formula, "fisher_z") || isTRUE(spec$population$tau > 0)) keys <- setdiff(keys, "10")
  # Departure 21 (Welch's t-test by default) applies when Welch's test is
  # the one planned for.
  if (!identical(spec$target_test$method, "welch_t")) keys <- setdiff(keys, "21")
  # Departure 25 (assurance by default in precision planning) applies when
  # the plan has an assurance.
  if (!(identical(spec$design, "precision") && !is.null(spec$goal$assurance))) keys <- setdiff(keys, "25")
  # Departure 22 (Welch's F by default) applies when Welch's F is planned
  # for.
  if (!identical(spec$target_test$method, "welch_f")) keys <- setdiff(keys, "22")
  # Departure 33 (pwrss's power for TOSTER's z tests) applies to a
  # correlation and two proportions.
  if (!spec$template %in% c("tost_correlation", "tost_two_proportions")) keys <- setdiff(keys, "33")
  # Departure 34 (both tails for Cronbach's alpha) applies to a two-sided
  # test of alpha.
  if (!identical(spec$template, "cronbach_alpha") || isTRUE(spec$target_test$alternative %in% c("greater", "less"))) keys <- setdiff(keys, "34")
  # Departure 35 (both tails for a measured score's Cox test) applies to
  # that template.
  if (!identical(spec$template, "cox_predictor")) keys <- setdiff(keys, "35")
  # Departure 36 (the one-proportion z test summed over its counts)
  # applies when the z test is chosen.
  if (!identical(spec$template, "one_proportion") || !isTRUE(spec$target_test$method %in% c("z_test", "z_test_corrected"))) keys <- setdiff(keys, "36")
  # Departure 32 (the Brown-Forsythe test by default for two variances)
  # applies when it is the test planned for.
  if (!identical(spec$target_test$method, "brown_forsythe")) keys <- setdiff(keys, "32")
  # Departures 23 and 24 (variation between studies, 0.05 or 0.025 to start with) apply
  # when the plan allows for it.
  if (!(is.numeric(spec$population$tau) && isTRUE(spec$population$tau > 0) && identical(spec$design, "basic_test"))) keys <- setdiff(keys, c("23", "24"))
  # Departure 37 (informed priors worked out exactly) applies to a Bayes
  # factor t-test whose prior isn't the default JZS prior.
  if (!(is_bayes_test(spec) && spec$template %in% c("one_sample_t", "paired_t", "independent_t") &&
        !((spec$target_test$prior_location %||% 0) == 0 && (spec$target_test$prior_df %||% 1) == 1))) keys <- setdiff(keys, "37")
  # Departure 15 is about the Bayes factor tests' design prior, when the
  # user keeps powerkit's default (no uncertainty about the effect).
  if (!is_bayes_test(spec) || !isTRUE(bayes_design_sd(spec) == 0)) keys <- setdiff(keys, "15")
  # Departure 3 is about Superpower's exact dataset, which the
  # Kruskal-Wallis test and Welch's F (a formula, or Spower) don't use.
  # Nor does a simulated ANOVA (Superpower's ANOVA_power()).
  if (is_rank_test(spec) || identical(spec$target_test$method, "welch_f") || is_pairwise(spec) ||
      identical(spec$options$method, "simulation")) keys <- setdiff(keys, "3")
  # Departure 16 (Satterthwaite's tests) is for a score on each trial; a
  # yes/no outcome is tested by glmer's Wald or likelihood-ratio test.
  if (identical(spec$variables$Y$type, "binary") && identical(spec$design, "mixed_model")) keys <- setdiff(keys, "16")
  # Departure 18 is about the Hartung-Knapp test, when it is used.
  if (!is_hartung_knapp(spec)) keys <- setdiff(keys, "18")
  # Departure 26 (Greenhouse-Geisser by default) applies when the SDs or
  # correlations differ and the F test is corrected.
  if (!sphericity_can_fail(spec) || !isTRUE(spec$target_test$correction %in% c("GG", "HF")) ||
      is_rank_test(spec) || is_bayes_test(spec) || is_pairwise(spec)) keys <- setdiff(keys, "26")
  # Departure 27 (the Bland-Altman analysis simulated, not Lu et al.'s
  # formula) applies when the limits of agreement are simulated.
  if (!identical(spec$template, "bland_altman") || identical(spec$target_test$method, "lu_formula")) keys <- setdiff(keys, "27")
  # Departure 29 (the ICC's exact F power, not ICC.Sample.Size's
  # approximation) applies when the exact power is used.
  if (!identical(spec$template, "icc") || !identical(spec$design, "reliability") || identical(spec$target_test$method, "icc_walter")) keys <- setdiff(keys, "29")
  # Departure 28 (such a corrected test simulated by default) applies when
  # it is simulated; the exact data set, chosen or used for the smallest
  # detectable effect, carries a warning above the answer instead.
  if (!corrected_nonspherical_test(spec) || gg_exact_route(spec)) keys <- setdiff(keys, "28")
  # Departure 17 is about adjusting pairwise comparisons, when they are
  # adjusted.
  if (!is_pairwise(spec) || identical(spec$target_test$p_adjust %||% "holm", "none")) keys <- setdiff(keys, "17")
  # Fisher's exact test and the Bayes factor test (E5's options) are exact:
  # none of the z test's departures, nor the continuity correction, apply.
  if (identical(spec$target_test$method, "fisher_exact") || is_bayes_test(spec)) keys <- setdiff(keys, c("5", "9", "10", "11"))
  # Departure 14 is about the smallest detectable d of a group treatment
  # trial with a score outcome only.
  if (!(identical(spec$template, "group_treatment") && identical(spec$population$metric, "standardised") &&
        identical(spec$goal$type, "sensitivity"))) keys <- setdiff(keys, "14")
  # Departure 39 (measured predictors) applies to multiple regression's F
  # tests and Bayes factors unless the predictors are set by the design.
  if (!(identical(spec$design, "multiple_regression") && isTRUE(spec$target_test$method %in% c("f_test", "bayes_factor")) &&
        !identical(spec$target_test$predictor_model, "fixed"))) keys <- setdiff(keys, "39")
  # Departure 38 (Satterthwaite's df) is for a group treatment trial with
  # a score; a yes/no outcome runs on irgtt.bin()'s z test.
  if (!(identical(spec$template, "group_treatment") && identical(spec$population$metric, "standardised"))) keys <- setdiff(keys, "38")
  vapply(keys, function(k) forms$departures[[k]], character(1))
}

# The departures in the write-up's words: each stated by its method, with no
# other program named (forms.yaml's departures_methods; 28 November 2026).
departures_methods_for <- function(forms, departures) {
  if (!length(departures)) return(departures)
  out <- vapply(names(departures), function(k) forms$departures_methods[[k]] %||% departures[[k]], character(1))
  stats::setNames(out, names(departures))
}

# An ANCOVA planned with fixed covariates: chosen, or implied by an effect
# given as partial eta-squared (pwrss's power.f.ancova(), as G*Power).
is_fixed_ancova <- function(spec) {
  isTRUE(spec$template %in% c("oneway_ancova", "factorial_ancova")) &&
    identical(spec$target_test$method %||% "ancova_f", "ancova_f") &&
    (identical(spec$target_test$covariate_model, "fixed") || identical(spec$population$metric, "eta_squared"))
}

# `known_differences_if_method` limits a known difference to one test
# version (E5: Known difference 2 applies only to Fisher's exact test).
known_difference_keys <- function(forms, ep_id, spec = NULL) {
  form <- forms$forms[[ep_id]]
  keys <- unlist(form$known_differences)
  # Known difference 15 is Shieh's method against G*Power's fixed
  # covariates; with fixed covariates there is no difference.
  if (!is.null(spec) && is_fixed_ancova(spec)) keys <- setdiff(keys, "15")
  # Known difference 9 is about metapower, which the Hartung-Knapp test
  # doesn't use.
  # Known difference 9 is mpower()'s rounding of Fisher's z; mod_power()
  # doesn't round, and the Hartung-Knapp test is powerkit's simulation.
  if (!is.null(spec) && (isTRUE(is_hartung_knapp(spec)) || isTRUE(spec$template %in% c("subgroups", "dependent_effects", "meta_regression", "heterogeneity")))) keys <- setdiff(keys, "9")
  only <- form$known_differences_if_method
  keys <- Filter(function(k) is.null(only[[k]]) || isTRUE(spec$target_test$method %in% unlist(only[[k]])), keys)
  # Some apply to one goal (Known difference 11, a justified alpha).
  by_goal <- form$known_differences_if_goal
  keys <- Filter(function(k) is.null(by_goal[[k]]) || identical(spec$goal$type, by_goal[[k]]), keys)
  # Some apply to one way of giving the effect (E9: Known difference 1 to
  # the correlations, which are simulated; 7 to the R-squared change).
  by_metric <- form$known_differences_if_metric
  keys <- Filter(function(k) is.null(by_metric[[k]]) || identical(spec$population$metric %||% "correlation", by_metric[[k]]), keys)
  # Some apply only to some templates (E34's Known difference 16, to the
  # yes/no formulas of cluster-randomised and multisite trials).
  by_template <- form$known_differences_if_template
  keys <- Filter(function(k) is.null(by_template[[k]]) || isTRUE(spec$template %in% unlist(by_template[[k]])), keys)
  # Some apply only when a population value is above 0 (E27's Known
  # difference 3, logistic regression with other predictors).
  above <- form$known_differences_if_above_zero
  keys <- Filter(function(k) is.null(above[[k]]) || isTRUE((spec$population[[above[[k]]]] %||% 0) > 0), keys)
  # Some apply only above a number of groups (E59's Known difference 8 to
  # MANOVA with three or more groups; two groups are calculated exactly).
  groups <- form$known_differences_if_groups_above
  keys <- Filter(function(k) is.null(groups[[k]]) || length(spec$variables$A$levels) > groups[[k]] || !is.null(spec$variables$B), keys)
  # PERMANOVA (E59's test version) has no G*Power counterpart to differ from.
  if (identical(spec$target_test$method, "permanova")) keys <- setdiff(keys, "8")
  # A known difference may have its own wording for the smallest detectable
  # effect (key "1 sensitivity": E9's comes from the fixed-model formula).
  if (identical(spec$goal$type, "sensitivity")) {
    keys <- vapply(keys, function(k) if (is.null(forms$known_differences[[paste(k, "sensitivity")]])) k else paste(k, "sensitivity"), character(1), USE.NAMES = FALSE)
  }
  keys
}

known_differences_for <- function(forms, ep_id, spec = NULL) {
  keys <- known_difference_keys(forms, ep_id, spec)
  vapply(keys, function(k) forms$known_differences[[k]], character(1))
}

validation_ui <- function(ep, result = NULL) {
  tagList(evidence_ui(result$provenance$evidence),
    tags$details(class = "result-validation small", tags$summary("Checks for this analysis in general"), p(ep$validation$note %||% "No design-level note is recorded.", " ", validation_scope_note)))
}

provenance_lines <- function(result) {
  p <- result$provenance
  c(
    sprintf("Backend: %s %s, %s", p$backend, p$packages[[p$backend]], p$backend_function),
    sprintf("Method: %s", if (p$method == "simulation") sprintf("simulation, %s replications", whole(p$nrep)) else "exact"),
    sprintf("Seed: %s", p$seed),
    sprintf("Spec hash: %s", p$spec_hash),
    sprintf("R: %s", p$r_version),
    sprintf("Packages: %s", paste(sprintf("%s %s", names(p$packages), p$packages), collapse = ", ")),
    sprintf("Check run (does the package reproduce your population?): %s", if (all(result$check_run$ok)) "passed" else "failed"),
    sprintf("Run time: %.1f seconds", p$run_time_seconds),
    simulation_outcome_text(result)
  )
}

# Factorial and one-way designs with equal groups (M-10): the total is
# rounded up to whole groups, where G*Power reports the total its formula
# gives, so the two can differ by a few people.
whole_groups_note <- function(spec, result) {
  step <- result$n_step %||% 1
  if (!identical(spec$design, "factorial_anova") || !identical(result$goal_type, "sample_size") || step <= 2 ||
      !is.null(result$allocation) || !is.list(result$n_required)) return(NULL)
  n <- result$n_required$n
  if (!is.numeric(n) || n %% step != 0) return(NULL)
  sprintf("The total was rounded up to a whole number of people in each of the %s groups (%s each), the smallest such total that reaches the target power; the formula's unrounded total can be a few people lower.",
    whole(step), whole(n / step))
}

# Two groups in a ratio other than 1 are rounded to whole people at the
# total (the engine's planned_allocation()): the result says which groups,
# and their ratio, when it is not the one entered.
allocation_note <- function(result) {
  a <- result$allocation
  if (is.null(a) || isTRUE(a$exact)) return(NULL)
  sprintf("Power is worked out for groups of %s and %s (group 1 and group 2): the total split as nearly as whole people allow in the ratio you entered, 1 : %s. Their ratio is 1 : %s.",
    format(a$group1), format(a$group2), format(a$entered), format(round(a$ratio, 3)))
}

# Two proportions by the z test: the normal approximation is unreliable
# when a group is expected to hold fewer than about five people with (or
# without) the outcome; its real false-positive rate and power then differ
# from the formula's (Cochran's rule of thumb for expected counts). The
# card offers Fisher's exact test, whose power is computed exactly.
small_count_note <- function(spec, result) {
  if (!identical(spec$template, "two_proportions") || !isTRUE((spec$target_test$method %||% "z_test") %in% c("z_test", "z_test_corrected"))) return(NULL)
  n <- switch(result$goal_type %||% "", sample_size = result$n_required$n, power = result$curve$n[1], spec$goal$n)
  p <- c(spec$population$p1, spec$population$p2)
  if (is.null(n) || length(n) != 1 || is.na(n) || length(p) != 2 || any(!is.finite(as.numeric(p)))) return(NULL)
  ratio <- result$allocation$ratio %||% spec$options$allocation_ratio %||% 1
  groups <- n * c(1, ratio) / (1 + ratio)
  smallest <- min(groups * as.numeric(p), groups * (1 - as.numeric(p)))
  if (smallest >= 5) return(NULL)
  sprintf(paste0("With these proportions and this sample size, one group is expected to hold only about %s people with (or without) the outcome. ",
    "The z test's formula is unreliable when an expected count is below about 5: the real power and false-positive rate can both differ from the figures here. ",
    "Choose Fisher's exact test under \u201cTest version\u201d, whose power is worked out exactly."), format(round(smallest, 1)))
}

# The equal-SD form of the Welch note: an assumption that changes nothing
# when the SDs are equal, so the short version leaves it out. With a
# different SD ratio the note states the ratio and stays everywhere.
welch_equal_sd_note <- function(spec) {
  ratio <- spec$population$sd_ratio %||% 1
  if (!isTRUE(all.equal(as.numeric(ratio), 1))) return(NULL)
  welch_population_note(spec)
}

welch_population_note <- function(spec) {
  if (!identical(spec$template, "independent_t") || !identical(spec$target_test$method, "welch_t")) return(NULL)
  # Small telescopes plans Student's test against d33 (small-telescopes.R).
  if (!is.null(spec$effect_justification$small_telescopes)) return(NULL)
  ratio <- spec$population$sd_ratio %||% 1
  if (isTRUE(all.equal(as.numeric(ratio), 1))) {
    return("The plan assumes normal scores with equal population SDs in the two groups; Welch's test itself does not rely on equal SDs when the data are analysed.")
  }
  sprintf("The plan assumes normal scores, with group 2's population SD %s times group 1's. The standardised mean difference uses sqrt((SD1 squared + SD2 squared) / 2), independent of allocation.%s", format(ratio),
    if (identical(spec$options$method, "simulation")) " The simulation uses these same SDs." else "")
}

simulation_outcome_text <- function(result) {
  s <- result$provenance$simulations
  if (!is.data.frame(s) || !all(c("attempted", "valid", "failed", "successful", "conditional_power", "successful_study_probability", "denominator") %in% names(s))) return(character())
  vapply(seq_len(nrow(s)), function(i) sprintf(
    "At N = %s: %s studies were simulated, %s could be analysed, %s could not, and %s met the success rule. Among the studies that could be analysed that is %s; among all simulated studies it is %s. The power reported counts %s.",
    whole(s$n[i]), whole(s$attempted[i]), whole(s$valid[i]), whole(s$failed[i]), whole(s$successful[i]),
    if (is.na(s$conditional_power[i])) "not estimable" else percent(s$conditional_power[i]),
    percent(s$successful_study_probability[i]),
    switch(s$denominator[i], valid = "only the studies that could be analysed", attempted = "all simulated studies, with the failed ones counted as misses", "all simulated studies (none failed)")), character(1))
}

simulation_failures_ui <- function(result) {
  s <- result$provenance$simulations
  if (!is.data.frame(s) || !"failed" %in% names(s) || !any(s$failed > 0)) return(NULL)
  div(class = "alert alert-warning", role = "status",
    tags$strong("Some simulated studies could not be analysed. "),
    "The power reported either counts only the studies that could be analysed, or counts the failed ones as misses, which gives a lower figure: both are listed below. Simulating more studies narrows the random error but does not remove the failures.",
    tags$ul(lapply(simulation_outcome_text(result)[s$failed > 0], tags$li)))
}

# The whole result panel. `calc` is run_calculation()'s value.
# The answer as one figure (1 November 2026): the number a researcher came
# for, in large type, with what it is and what it assumes beside it. Only
# words the engine's result; NULL where a design has no single figure, and
# the sentence underneath says it all.
result_figure <- function(spec, result) {
  unit <- n_unit(spec) %||% "participants"
  fig <- tryCatch(switch(
    result$goal_type %||% "",
    sample_size = {
      n <- result$n_required$n
      if (is.null(n) || is.na(n)) NULL else list(value = whole(n), label = paste(unit, "in total"),
        sub = trimws(gsub("^ *\\(|\\) *$", "", group_text(spec, n))))
    },
    power = {
      row <- result$curve[1, ]
      if (is.null(row$power) || is.na(row$power)) NULL else list(value = power_figure(row$power), label = "power",
        # The generic tests have no sample size: the noncentrality carries it.
        sub = if (is.null(row$n) || is.na(row$n)) "for the noncentrality you entered" else sprintf("with %s %s%s", whole(row$n), unit, group_text(spec, row$n)))
    },
    sensitivity = {
      s <- result$sensitivity
      if (is.null(s$effect) || is.na(s$effect)) NULL else {
        name <- if (!is.null(s$cohen_f)) "Cohen's f" else sensitivity_effect_label(s$effect_name, "effect")
        value <- if (!is.null(s$cohen_f)) sprintf("%.3f", s$cohen_f) else format(round(s$effect, 3), nsmall = 2)
        # A value rather than a size (a proportion or correlation to reach,
        # or a ratio below 1) isn't "the smallest".
        not_size <- isTRUE(s$effect_name %in% sensitivity_value_names) ||
          (isTRUE(s$effect_name %in% sensitivity_ratio_names) && isTRUE(s$effect < 1))
        # An equivalence test's answer is the narrowest bounds it can show.
        rel <- reliability_sensitivity(spec, result)
        if (!is.null(rel)) {
          return(list(value = rel$value,
            label = sprintf(if (rel$above) "the smallest %s you could show is above %s" else "the largest %s you could show is below %s", rel$name, format(rel$null)),
            sub = sprintf("with %s %s, at %s power", whole(spec$goal$n), unit, percent(spec$goal$power))))
        }
        # The test of not-close fit shows close fit up to the RMSEA found.
        if (identical(s$effect_name, "rmsea")) {
          not_close <- identical(spec$target_test$method, "chi_square_not_close_fit")
          return(list(value = value, label = if (not_close) "the largest RMSEA you could show to fit closely" else "the smallest RMSEA you could detect",
            sub = sprintf("with %s %s, at %s power", whole(spec$goal$n), unit, percent(spec$goal$power))))
        }
        if (identical(s$effect_name, "bound")) {
          return(list(value = paste0("\u00b1", value), label = "the narrowest equivalence bounds you could show",
            sub = sprintf("with %s %s, at %s power", whole(spec$goal$n), unit, percent(spec$goal$power))))
        }
        list(value = value, label = if (not_size) paste(if (startsWith(name, "group")) name else paste("the", name), "you could detect") else paste("the smallest", name, "you could detect"),
          sub = sprintf("with %s %s, at %s power", whole(spec$goal$n), unit, percent(spec$goal$power)))
      }
    },
    justified_alpha = {
      j <- result$justified_alpha
      if (is.null(j$alpha)) NULL else list(value = justified_alpha_text(j$alpha), label = "the justified alpha",
        sub = sprintf("with %s %s; power at that level %s", whole(spec$goal$n), unit, percent(j$power)))
    },
    NULL), error = function(e) NULL)
  if (is.null(fig)) return(NULL)
  if (is_dyadic(spec)) fig <- lapply(fig, function(x) gsub("participants", "pairs", x, fixed = TRUE))
  if (is_bayes_test(spec)) fig <- lapply(fig, bayes_wording)
  if (is_sem_fit(spec)) fig <- lapply(fig, sem_wording, fit_test = spec$target_test$method)
  if (!nzchar(fig$sub %||% "")) fig$sub <- NULL
  fig
}

# What the figure assumes, as short tags beside it: the effect, the test
# and the target power (or the sample size it was given).
result_assumptions <- function(spec, result, fields, values) {
  test <- test_text(spec)
  out <- c(
    effect = writeup_effect(fields, values) %||% NA_character_,
    test = paste0(toupper(substr(test, 1, 1)), substr(test, 2, nchar(test))),
    target = if (!is.null(spec$goal$power) && !identical(result$goal_type, "power")) sprintf("Target power %s", percent(spec$goal$power)) else NA_character_
  )
  # With safeguard power, the effect the calculation used, with the one
  # entered in brackets.
  if (!is.null(sg <- result$safeguard) && !is.na(out[["effect"]])) {
    out[["effect"]] <- sprintf("%s = %s, the safeguard value (%s)", sg$effect_name, format(round(sg$lower, 3), nsmall = 2), out[["effect"]])
  }
  # Small telescopes: planned for a true effect of 0, tested one-sided
  # against the original's d33.
  if (!is.null(st <- result$small_telescopes)) {
    out[["effect"]] <- "A true effect of 0 (the original estimate sets the direction)"
    out[["test"]] <- sprintf("A one-sided test of %s at alpha = %s", telescope_effect_text(st), alpha_text(spec$target_test$alpha))
  }
  out <- out[!is.na(out) & nzchar(out)]
  if (is_bayes_test(spec)) out[] <- vapply(out, bayes_wording, character(1))
  out
}

result_hero_ui <- function(spec, result, fields, values) {
  fig <- result_figure(spec, result)
  if (is.null(fig)) return(NULL)
  assumes <- result_assumptions(spec, result, fields, values)
  div(class = "result-hero",
    div(class = "result-figure",
      tags$span(class = "result-figure-value", fig$value),
      tags$span(class = "result-figure-label", fig$label),
      if (!is.null(fig$sub)) tags$span(class = "result-figure-sub", fig$sub)),
    if (length(assumes)) div(class = "result-assumes",
      tags$span(class = "result-assumes-title", "Assuming"),
      tags$ul(lapply(unname(assumes), tags$li))))
}

# The sections of a result, as links along its top.
result_sections_ui <- function(items) {
  tags$nav(class = "result-sections", `aria-label` = "Parts of this result",
    lapply(names(items), function(id) tags$a(href = paste0("#", id), onclick = sprintf(
      "var e = document.getElementById('%s'); if (e) { e.scrollIntoView({behavior: 'smooth', block: 'start'}); } return false;", id), items[[id]])))
}

# powerkit's chart style, shared by the result page and Labs: the app's
# colours and font, light horizontal gridlines, axis numbers upright, and
# the key in its own strip below the chart, so that it never covers a line.
chart_colours <- list(navy = "#14284B", blue = "#0A5A8C", red = "#b2182b", amber = "#b45309",
  grey = "#6b7280", pale = "#bbc3cc", grid = "#e3e7ef", ink = "#4a5568", target = "#d08a1c")

# Rows the key needs: two entries a row on a wide chart, one on a narrow
# one (a phone).
chart_key_wide <- function() grDevices::dev.size("in")[1] >= 6
chart_key_rows <- function(entries) if (chart_key_wide()) ceiling(entries / 2) else entries

# Starts a chart: the style, and room below it for `key_rows` rows of key.
# `top` is the top margin in lines (more for a title or a note).
chart_start <- function(key_rows = 0, top = 1.2, bottom = 4.4, left = 4.6) {
  if (key_rows > 0) graphics::layout(matrix(1:2), heights = c(1, graphics::lcm(0.3 + 0.62 * key_rows)))
  graphics::par(mar = c(bottom, left, top, 1.2), mgp = c(2.8, 0.7, 0), family = "sans",
    col.axis = chart_colours$ink, col.lab = chart_colours$ink, col.main = chart_colours$navy,
    cex.lab = 1.05, cex.axis = 0.95, las = 1, bty = "n")
}

# The axes: gridlines at the y axis's numbers (none for a density, whose
# height means little to a reader) and a light x axis.
chart_axes <- function(y = TRUE, yat = NULL, ylabels = TRUE) {
  if (y) {
    at <- yat %||% graphics::axTicks(2)
    graphics::abline(h = at, col = chart_colours$grid, lwd = 1)
    graphics::axis(2, at = at, labels = ylabels, col = NA, col.ticks = NA)
  }
  graphics::axis(1, col = chart_colours$grid, col.ticks = chart_colours$grid, tcl = -0.3)
}

# A chart's title, in the app's heading colour, at the top left.
chart_title <- function(text) graphics::mtext(text, side = 3, line = 0.6, adj = 0, font = 2, cex = 1.05, col = chart_colours$navy)

# The key, in the strip chart_start() kept below the chart; takes
# legend()'s arguments.
chart_key <- function(...) {
  args <- list(...)
  graphics::par(mar = c(0, 0, 0, 0))
  graphics::plot.new()
  do.call(graphics::legend, c(list("top", bty = "n", cex = 0.95, text.col = chart_colours$ink,
    ncol = if (chart_key_wide()) min(2, length(args$legend)) else 1, seg.len = 2.2), args))
}

# A power curve drawn in powerkit's style: power by N, the target power,
# and the plan's N marked. `df` has n and power; more lines (scenarios)
# come as a list of data frames with their colours and labels, and `key`
# (legend()'s arguments) adds a key below the chart.
power_curve_plot <- function(lines, target = NULL, planned_n = NULL, xlab = "Participants analysed", key = NULL) {
  navy <- chart_colours$navy
  ns <- unlist(lapply(lines, function(l) l$df$n))
  op <- graphics::par(no.readonly = TRUE)
  on.exit(graphics::par(op))
  chart_start(if (is.null(key)) 0 else chart_key_rows(length(key$legend)))
  plot(NA, xlim = range(c(ns, planned_n), na.rm = TRUE), ylim = c(0, 1), axes = FALSE, xlab = xlab, ylab = "Power")
  chart_axes(yat = seq(0, 1, 0.2), ylabels = paste0(seq(0, 100, 20), "%"))
  if (!is.null(target)) {
    abline(h = target, col = chart_colours$target, lty = 2, lwd = 1.5)
    text(par("usr")[2], target, sprintf("Target %s", percent(target)), adj = c(1, -0.5), col = "#a0660a", cex = 0.85)
  }
  for (l in lines) {
    d <- l$df[order(l$df$n), ]
    d <- d[!is.na(d$power), ]
    if (isTRUE(l$fill) && nrow(d) > 1) polygon(c(d$n, rev(d$n)), c(d$power, rep(0, nrow(d))), col = grDevices::adjustcolor(l$col, 0.08), border = NA)
    lines(d$n, d$power, col = l$col, lwd = 3, lty = l$lty %||% 1)
  }
  if (!is.null(planned_n) && !is.na(planned_n) && length(lines)) {
    d <- lines[[1]]$df
    d <- d[order(d$n) & !is.na(d$power), ]
    if (nrow(d) > 1 && planned_n >= min(d$n) && planned_n <= max(d$n)) {
      y <- stats::approx(d$n, d$power, xout = planned_n)$y
      segments(planned_n, 0, planned_n, y, col = navy, lty = 3, lwd = 1.5)
      points(planned_n, y, pch = 21, bg = "#ffffff", col = navy, cex = 1.8, lwd = 2.5)
      # The label goes on the side of the point that has room for it: on a
      # phone's narrow chart it ran off the right-hand edge.
      label <- sprintf("This analysis: %s", whole(planned_n))
      room <- graphics::strwidth(label, cex = 0.9, font = 2) + graphics::strwidth("M", cex = 0.9)
      usr <- graphics::par("usr")
      side <- if (planned_n + room <= usr[2]) 4 else if (planned_n - room >= usr[1]) 2 else NA
      if (is.na(side)) { label <- whole(planned_n); side <- if (planned_n - usr[1] > usr[2] - planned_n) 2 else 4 }
      text(planned_n, y - 0.1, label, pos = side, offset = 0.6, col = navy, font = 2, cex = 0.9)
    }
  }
  if (!is.null(key)) do.call(chart_key, key)
  invisible()
}

# Labs' teaching tools, opened from a result at its own settings: the
# power visualiser for the tests it draws, and "1,000 studies" for two
# groups. NULL when the result has no picture (a design the visualiser
# doesn't draw, a rank or Bayes factor test, a simulation-only setting or
# an effect not given as a standardised size).
labs_picture_settings <- function(spec, result) {
  if (!identical(spec$design, "basic_test") || is_rank_test(spec) || is_rank_correlation(spec) ||
      identical(spec$target_test$method, "bayes_factor")) return(NULL)
  pop <- spec$population
  sens <- if (identical(result$goal_type, "sensitivity")) result$sensitivity$effect
  effect <- function(name) {
    v <- sens %||% pop[[name]]
    if (is.numeric(v) && length(v) == 1 && is.finite(v)) abs(v)
  }
  n <- n_analysed(result)
  if (is.null(n) || is.na(n)) return(NULL)
  even <- function(x) 2 * ceiling(x / 2)
  sides <- if (identical(spec$target_test$alternative %||% "two_sided", "two_sided")) "two_sided" else "greater"
  out <- switch(spec$template,
    independent_t = if (!is.null(d <- effect("d"))) list(design = "t", sliders = list(picture_n = even(n), picture_d = d), sides = sides),
    paired_t = if (!is.null(d <- effect("dz"))) list(design = "paired", sliders = list(picture_n_paired = n, picture_dz = d), sides = sides),
    one_sample_t = if (!is.null(d <- effect("d"))) list(design = "paired", sliders = list(picture_n_paired = n, picture_dz = d), sides = sides),
    correlation = if (!is.null(r <- effect("r"))) list(design = "r", sliders = list(picture_n_r = n, picture_r = r)),
    two_proportions = if (is.null(sens) && is.numeric(pop$p1) && is.numeric(pop$p2)) {
      list(design = "two_proportions", sliders = list(picture_n_2p = even(n), picture_p1 = pop$p1, picture_p2 = pop$p2))
    },
    NULL)
  if (is.null(out)) return(NULL)
  alpha <- format(spec$target_test$alpha %||% 0.05)
  out$alpha <- if (alpha %in% c("0.1", "0.10")) "0.10" else alpha
  out
}

labs_variation_settings <- function(spec, result) {
  pic <- labs_picture_settings(spec, result)
  if (is.null(pic) || !identical(spec$template, "independent_t")) return(NULL)
  n <- pic$sliders$picture_n
  if (n > 1000) return(NULL)
  list(n = max(6, n), d = pic$sliders$picture_d * sign(spec$population$d %||% 1),
    alpha = if (pic$alpha %in% c("0.005", "0.01", "0.05", "0.10")) pic$alpha)
}

# The links themselves, under "What if your assumptions change?".
labs_learn_ui <- function(spec, result) {
  # The learning aids draw the usual test of the effect entered, not a
  # small-telescopes test against d33.
  if (!is.null(result$small_telescopes)) return(NULL)
  picture <- labs_picture_settings(spec, result)
  variation <- labs_variation_settings(spec, result)
  if (is.null(picture)) return(NULL)
  # One sentence, written out so that no space falls before its
  # punctuation.
  link <- function(id, words) as.character(actionLink(id, words))
  div(class = "result-learn small", HTML(paste0(
    "<strong>Learning aids under Tools:</strong> ",
    link("learn_picture", "what this power means"),
    if (!is.null(variation)) paste0("; ", link("learn_variation", "why significant results overestimate effects"),
      " (this study repeated 1,000 times)"),
    ". Both use the textbook version of the test.")))
}

result_panel_ui <- function(tree, forms, ep_id, fields, values, calc, check_advice = character()) {
  # Dyadic data: every count of the sample on the screen counts pairs.
  if (identical(calc$status, "ok") && is_dyadic(calc$spec)) {
    panel <- result_panel_core(tree, forms, ep_id, fields, values, calc, check_advice)
    return(HTML(gsub("([0-9][0-9,]*) participants", "\\1 pairs", as.character(panel))))
  }
  result_panel_core(tree, forms, ep_id, fields, values, calc, check_advice)
}

result_panel_core <- function(tree, forms, ep_id, fields, values, calc, check_advice = character()) {
  if (!identical(calc$status, "ok")) {
    return(div(class = "form-problems", role = "alert", tabindex = "-1",
      h3(class = "h5", "The calculation didn't finish"), p(plain_engine_message(calc$message %||% "", fields))))
  }
  if (is_precision(calc$spec)) return(precision_panel_ui(tree, forms, ep_id, fields, values, calc))
  if (is_prediction(calc$spec)) return(prediction_panel_ui(tree, forms, ep_id, fields, values, calc))
  ep <- tree$endpoints[[ep_id]]
  spec <- calc$spec
  result <- calc$result
  words <- result_sentences(spec, result)
  p_ <- result$provenance
  departures <- departures_for(forms, ep_id, spec)
  known <- known_differences_for(forms, ep_id, spec)
  folded <- names(departures) %in% unlist(forms$departures_folded)
  departures_in_view <- departures[!folded]
  notes <- unique(c(claim_result_note(values, spec$target_test$alpha, values$goal), welch_population_note(spec), allocation_note(result), whole_groups_note(spec, result), small_count_note(spec, result), source_note(values), group_difference_note(spec), critical_effect_note(spec, result), check_advice, calc$notes))
  # A missing reason no longer locks the downloads; the write-up says none was recorded.
  can_export <- !isTRUE(values$source_stale)
  # In cards: the answer first, with notes on reading it; then exploring
  # it; then saving and the write-up; then how it was calculated, where
  # powerkit differs from the usual tools, and the technical records. The
  # details a reader rarely needs (the values used, the seed, what power
  # can't tell you) are folded under "More about this result".
  hero <- result_hero_ui(spec, result, fields, values)
  # Small telescopes is its own test against d33, planned for an effect of
  # 0: the effect slider, the scenarios and the Bayes factor companion
  # would describe a two-sided test of the original effect instead.
  telescopes <- !is.null(result$small_telescopes)
  telescope_sure <- if (telescopes) telescope_if_small_ui(spec, result)
  explore <- if (!telescopes) explore_ui(spec, result)
  scen <- if (!telescopes) scenarios_ui(spec, result)
  assume <- if (!telescopes) assumptions_ui(spec, result, assumption_candidates(forms, fields, values))
  bayes_card <- if (!telescopes) bayes_companion_card_ui(tree, ep_id, spec, result)
  sequential_card <- bayes_sequential_card_ui(spec, result)
  sections <- c(`result-answer` = "The answer",
    `result-sure` = if (!is.null(telescope_sure) || !is.null(explore) || !is.null(scen) || !is.null(assume) || !is.null(calc$curve_table) || !is.null(calc$robustness) || !is.null(bayes_uncertain_ui(spec, result))) "What if your assumptions change?",
    `result-bayes` = if (!is.null(bayes_card)) "If it isn't significant",
    `result-sequential` = if (!is.null(sequential_card)) "Check as you go?",
    `result-take` = "Write it up", `result-how-card` = "How it was calculated")
  div(
    class = "result-panel", role = "status", tabindex = "-1",
    result_sections_ui(as.list(sections[!is.na(sections)])),
    div(class = paste("result-card result-main", if (!is.null(hero)) "has-hero"), id = "result-answer",
    h3(class = "h4", id = "result-heading", tabindex = "-1", `data-result-focus` = "true", "Your result"),
    mediation_estimate_ui(spec),
    planning_warnings_ui(spec, result),
    simulation_failures_ui(result),
    if (!is.null(label <- selected_method_label(spec, fields, values))) p(class = "result-analysis", tags$strong(label)),
    hero,
    if (!is.null(corrected_count_verification_values(calc, values))) actionButton("verify_corrected_count", "Check power at this sample size", class = "btn btn-outline-primary"),
    if (!is.null(corrected_anova_verification_values(calc, values))) actionButton("verify_corrected_anova", "Check this sample size by simulation", class = "btn btn-outline-primary"),
    if (!is.null(interaction_verification_values(calc, values))) tagList(
      actionButton("verify_interaction", "Check this effect by simulation", class = "btn btn-outline-primary"),
      p(class = "small", "Keeps this sample size and the other assumptions, puts the proposed effect into a power calculation, and lets you check it before running.")),
    # The answer once (design review D-22): the headline with its plain
    # reading, the comparison as a small table, and the supporting lines
    # together in one smaller "Details" paragraph below.
    p(class = "result-headline lead", words[["headline"]],
      if (!is.na(words["reading"])) tagList(" ", tags$span(class = "result-reading", reading_sentence(words[["reading"]])))),
    if (!is.null(guess <- guess_line(values, result))) p(class = "result-guess", tags$strong(guess)),
    # After a long search the comparison's sample sizes follow the result
    # (cost_pending): the app fills this in when they are found.
    if (isTRUE(calc$cost_pending)) uiOutput("result_cost") else comparison_ui(spec, calc$cost_line, calc$alpha_line),
    if (!is.null(cv <- conversion_sentence(result))) p(class = "result-conversion", cv),
    if (!is.null(gd <- group_d_sentence(result))) p(class = "result-conversion", gd),
    if (!is.null(sg <- safeguard_sentence(result))) p(class = "result-safeguard", sg),
    if (!is.null(bc <- bias_correction_sentence(result))) p(class = "result-safeguard", bc),
    if (!is.null(ma <- mediation_analysis_sentence(result))) p(class = "result-mediation-analysis", ma),
    if (!is.null(ct <- count_test_sentence(spec))) p(class = "result-count-analysis", ct),
    if (!is.null(het <- heterogeneity_sentence(result))) p(class = "result-heterogeneity", het),
    heterogeneity_range_ui(result),
    if (!is.null(t1 <- type1_sentence(result))) p(class = "result-type1", t1),
    source_stale_ui(fields, values),
    if (!is.null(recruit <- recruitment_lines(result, spec))) div(class = "result-recruitment",
      p(tags$strong(recruit[["analysed"]])), p(tags$strong(recruit[["recruit"]])),
      p(class = "small", recruit[["caveat"]])),
    result_details_ui(calc$usual_line %||% calc$rank_line, actual_power_sentence(spec, result), reasoning_line(values), words[["detail"]]),
    rank_switch_ui(forms, ep_id, spec, result),
    if (length(notes)) tagList(h4(class = "h6", "Notes"), tags$ul(class = "result-notes", lapply(notes, tags$li))),
    # Not when the only difference is Welch's test and Student's answer,
    # shown just above, is the same: then the usual tools agree.
    if ((length(known) || length(departures_in_view)) &&
        !(isTRUE(grepl(", the same.", calc$usual_line %||% "", fixed = TRUE)) && !length(known) && identical(names(departures_in_view), "21")))
      p(class = "result-differs-pointer small",
      "Other tools can give a slightly different answer for this design (see \u201cHow it was calculated\u201d)."),
    keep_result_ui(can_export, kept = isTRUE(calc$saved) && !isTRUE(calc$from_browser))),
    if (!is.null(telescope_sure) || !is.null(calc$curve_table) || !is.null(explore) || !is.null(scen) || !is.null(assume) || !is.null(calc$robustness) || !is.null(bayes_uncertain_ui(spec, result))) div(class = "result-card result-sure", id = "result-sure",
      h4(class = "h5", "What if your assumptions change?"),
      if (is.null(telescope_sure)) p(class = "small", "Your answer assumes the effect you entered. Try other values here; your answer stays as it is."),
      telescope_sure,
      if (!is.null(calc$curve_table)) curve_table_ui(spec, result, calc$curve_table),
      bayes_robustness_ui(spec, calc$robustness),
      bayes_uncertain_ui(spec, result),
      explore,
      # The two tools that ask for values of your own fold under their
      # questions, so the card opens on the answer's curve (22 November
      # 2026); the slider above stays in view.
      if (!is.null(scen)) tags$details(class = "result-more sure-fold", tags$summary("What if the true effect is smaller?"), scen),
      if (!is.null(assume)) tags$details(class = "result-more sure-fold", tags$summary("Which assumption matters most?"), assume)),
    labs_learn_ui(spec, result),
    bayes_card,
    sequential_card,
    div(class = "result-card result-save", id = "result-take",
    h4(class = "h5", "Write it up"),
    writeup_ui(writeup_text(forms$forms[[ep_id]], spec, result, fields, values, departures_methods_for(forms, departures),
      vapply(known_difference_keys(forms, ep_id, spec), function(k) forms$known_differences_methods[[k]], character(1)), known)),
    if (blank(values$just_source)) p(class = "export-needs-reasoning",
      tags$strong("No reason for the effect size is recorded yet. "),
      "The write-up marks the place for it in square brackets. To fill it in, write it under \u201cWhere these numbers come from\u201d and press \u201cCalculate\u201d again."),
    # The documents made from the result; keeping the result itself is
    # under the answer (keep_result_ui(), R/keep-result.R).
    documents_ui(can_export, p_$backend, document_menu("planning_document", "download_planning_docx", "download_planning_document",
      "Print or save PDF", "the report")),
    simulated_data_ui(spec, result)),
    div(class = "result-card result-how", id = "result-how-card",
    h4(class = "h5", "How it was calculated"),
    if (simulated(result)) p(class = "result-simulation", simulation_note(result)),
    p(class = "result-credit",
      "Calculated by the R package ", tags$strong(p_$backend), sprintf(" (version %s), with %s. ", p_$packages[[p_$backend]], p_$backend_function),
      if (p_$backend %in% c("pwr", "stats", "pwrss", "powertools")) "Powerkit checked the effect size it passes to the package. " else
        "Powerkit checked that the call reproduces the population you entered. ",
      "Cite the package: see Citations above."),
    validation_ui(ep, result),
    if (length(departures_in_view)) tagList(
      h4(class = "h6", "Where Powerkit differs from other tools' defaults"),
      tags$ul(class = "result-departures", lapply(unname(departures_in_view), tags$li))
    ),
    if (any(folded)) tags$details(class = "result-more result-departures-minor",
      tags$summary("Small differences from the tools' defaults"),
      p(class = "small text-muted", "These don't change the answer in practice."),
      tags$ul(class = "result-departures", lapply(unname(departures[folded]), tags$li))),
    if (length(known)) tagList(
      h4(class = "h6", "Where other established tools give a different answer"),
      tags$ul(class = "result-known-differences", lapply(unname(known), tags$li))
    ),
    placeholders_at(tree, "result"),
    # The records a reader rarely needs, under one fold with plain titles
    # (design review D-23, 12 November 2026); the differences from the
    # usual tools stay visible above.
    tags$details(class = "result-more result-records",
      tags$summary("Technical records: values used, seed, versions and the spec file"),
      div(class = "result-records-body",
        tags$details(class = "result-more",
          tags$summary("Values and seed used, and what power can't tell you"),
          tags$ul(class = "result-inputs", lapply(entered_lines(fields, values), tags$li)),
          p(class = "result-seed small",
            sprintf("Seed: %s. ", p_$seed),
            if (simulated(result)) "You can change it under \u201cRandom seed\u201d above and calculate again." else
              "Nothing was simulated, so the seed doesn't change this result in practice."),
          p(class = "result-observed small", not_observed_power),
          p(class = "result-limits small", if (is_bayes_test(spec)) bayes_wording(power_limits) else power_limits)),
        technical_details_ui(result),
        tags$details(class = "result-more", tags$summary("Versions and spec hash (reproducibility record)"), tags$ul(lapply(provenance_lines(result), tags$li))),
        tags$details(class = "result-more", tags$summary("Spec file: the design that was run (JSON)"), tags$pre(class = "spec-json", spec_json(spec))))))
  )
}

# --- The write-up (methods paragraph) -----------------------------------------
# What it states was decided on 18 October 2026 (docs/decisions.md, "What
# the methods paragraph reports"): the test and its sides; alpha; the
# target power and the user's reason; the effect size with the user's
# reasoning, word for word; N in total and per group, with the power
# reached; the package, its version and function; the seed and the number
# of simulations; and the departures. No noncentrality parameter or
# critical value. A short version for the paper and a full one for the
# supplement or preregistration. It only words the engine's result.

writeup_source <- c(
  smallest_effect_of_interest = "the smallest effect that would matter",
  meta_analysis = "an estimate from a meta-analysis",
  prior_study = "an estimate from a previous study",
  pilot_study = "an estimate from a pilot study",
  convention = "a conventional benchmark rather than evidence about this effect",
  own_study_result = "the effect observed in the finished study itself (observed power)"
)

# "Cohen's d = 0.4", from the fields marked as the effect. `roles` picks
# the effect itself ("tested"), the other values the calculation assumes
# ("assumed": SDs, correlations, baseline rates) and the design's counts
# ("design": items, raters); see effect_role() in forms.R.
writeup_effect <- function(fields, values, roles = c("tested", "assumed", "design")) {
  out <- character()
  for (f in fields) {
    if (!(isTRUE(f$effect) || isTRUE(f$in_effect_text)) || blank(values[[f$id]]) || !field_applies(f, values)) next
    if (!effect_role(f) %in% roles) next
    value <- trimws(as.character(values[[f$id]]))
    # A table (one line per row) reads as bracketed rows on one line.
    if (identical(f$type, "table")) {
      rows <- trimws(strsplit(value, "\n", fixed = TRUE)[[1]])
      value <- paste0("(", rows[nzchar(rows)], ")", collapse = ", ")
    }
    label <- writeup_field_label(f)
    if (length(f$label_names)) label <- named_label(label, f$label_names, values)
    if (identical(f$id, "d") && identical(values$method, "welch_t") &&
        !blank(values$welch_sd_ratio) && isTRUE(parse_number(values$welch_sd_ratio) != 1)) {
      label <- "standardised mean difference (RMS SD)"
    }
    out <- c(out, sprintf("%s = %s", label, value))
  }
  if (length(out)) paste(out, collapse = "; ") else NULL
}

# A field's name as it reads inside a sentence: its writeup_label, else its
# screen label without the screen's hints (ranges such as "(0 to 1)",
# notes in brackets, explanations after a colon), starting lower case
# unless it starts with a name or an abbreviation (Cohen's d, SD).
writeup_field_label <- function(f) {
  if (!is.null(f$writeup_label)) return(f$writeup_label)
  label <- f$label %||% f$id
  label <- sub("\\s*\\((0 to 1|for a |for an |0 when |per SD|one value )[^)]*\\)\\s*$", "", label)
  label <- sub(":\\s*(how |one |\\().*$", "", label)
  if (grepl("^(Correlation|Mean|Path|Proportions?|Residual|Standardised|Odds|Difference|Expected|Number)\\b", label)) {
    label <- paste0(tolower(substr(label, 1, 1)), substring(label, 2))
  }
  label
}

writeup_sides <- function(spec) {
  alt <- spec$target_test$alternative %||% "two_sided"
  if (is_trend_test(spec) && alt != "two_sided") return(sprintf("one-sided, a %s trend", if (alt == "greater") "rising" else "falling"))
  switch(alt, two_sided = "two-sided", greater = "one-sided, effect positive", less = "one-sided, effect negative")
}

# The reasons given for the significance level, the Bayes factor threshold
# or a one-sided test, as sentences: only when a reason was given, so the
# paragraph otherwise states the value alone (8 November 2026).
writeup_choices <- function(fields, values) {
  given <- function(id) {
    f <- Filter(function(f) identical(f$id, id), fields)
    length(f) == 1 && !blank(values[[id]]) && field_applies(f[[1]], values)
  }
  because <- function(x) sub("[.]\\s*$", "", trimws(gsub("\\s+", " ", as.character(x))))
  c(
    if (given("alpha_reason")) sprintf("The significance level of %s was chosen because %s.",
      writeup_alpha(as.numeric(values$alpha)), because(values$alpha_reason)),
    if (given("evidence_reason")) sprintf("The evidence threshold, BF10 \u2265 %s, was chosen because %s.",
      format(as.numeric(values$evidence_threshold)), because(values$evidence_reason)),
    if (given("alternative_reason")) sprintf("A one-sided test was used because %s.", because(values$alternative_reason))
  )
}

# Lakens (2022, Table 4) asks for the significance level and the target
# power to be justified. With no reason entered, the full version leaves
# a prompt for each (22 November 2026, replacing the 8 November rule that
# it state the value alone); the short version still states the value.
reason_prompts <- function(fields, values) {
  missing_reason <- function(id) {
    f <- Filter(function(f) identical(f$id, id), fields)
    length(f) == 1 && field_applies(f[[1]], values) && blank(values[[id]])
  }
  c(if (missing_reason("alpha_reason") && !blank(values$alpha)) "[Say why this significance level was chosen.]",
    if (missing_reason("power_reason") && !blank(values$power)) "[Say why this target power was chosen.]")
}

writeup_alpha <- function(a) sub("^0\\.", ".", format(signif(a, 3)))

writeup_quote <- function(x) sprintf("“%s”", trimws(gsub("\\s+", " ", as.character(x))))

# The other values the calculation assumed, as their own sentence, with
# where they came from when the researcher said (I-32).
writeup_assumed <- function(assumed, values) {
  if (is.null(assumed)) return("")
  sprintf(" The calculation also assumed %s%s.", assumed,
    if (blank(values$just_other)) "" else sprintf(", from %s", writeup_quote(values$just_other)))
}

# powerkit as named in exported text. Until version 1.0 every export says
# that powerkit is a prototype, since text copied out of the app loses the
# app's own banner (decided 7 November 2026).
powerkit_cited <- function(version) {
  version <- as.character(version %||% "unknown")
  major <- suppressWarnings(as.integer(sub("\\..*$", "", version)))
  if (!is.na(major) && major >= 1) return(sprintf("Powerkit (version %s)", version))
  sprintf("Powerkit (version %s, a prototype in development whose results are not yet fully validated)", version)
}

writeup_software <- function(result, full = FALSE, bayes = FALSE) {
  p <- result$provenance
  how <- if (simulated(result)) {
    sprintf("by simulation with %s replications%s (seed %s)", whole(p$nrep),
      if (identical(result$goal_type, "sample_size")) " per sample size" else "", p$seed)
  } else {
    "by formula (no simulation)"
  }
  fun <- if (grepl("(", p$backend_function, fixed = TRUE)) p$backend_function else paste0(p$backend_function, "()")
  # The short version gives R's version; the build date is for the full one.
  r_version <- if (full) p$r_version else sub(" \\([0-9]{4}-[0-9]{2}-[0-9]{2}\\)$", "", p$r_version)
  s <- sprintf("%s calculated %s, with the R package %s (version %s; %s), set up by %s in %s.",
    if (bayes) "The probabilities of evidence at the threshold were" else "Power was", how, p$backend, p$packages[[p$backend]], fun, powerkit_cited(p$packages[["powerkit"]]), r_version)
  if (full) {
    s <- paste(s, sprintf("%sThe Powerkit specification's hash is %s. A check that %s reproduces the specified population %s.",
      if (simulated(result)) "" else sprintf("Random seed: %s (not used by the formula). ", p$seed),
      p$spec_hash, p$backend, if (all(result$check_run$ok)) "passed" else "failed"))
  }
  s
}

writeup_claim <- function(values, spec) {
  switch(values$claim %||% "one",
    one = NULL,
    each = "Each hypothesis was treated as a separate claim, so no correction for multiple tests was applied. This calculation plans one test; it does not control the chance of a false positive across the collection.",
    related = if (!is.null(spec$target_test$alpha)) sprintf("Each of %s related tests supports its own claim, and the tests were corrected as a group: alpha was divided by %s (Bonferroni), giving α = %s for this test.",
      values$n_tests, values$n_tests, writeup_alpha(spec$target_test$alpha)),
    any = if (!is.null(spec$target_test$alpha)) sprintf("The claim is supported if any one of %s tests is significant, so alpha was divided by %s (Bonferroni), giving α = %s for this test. The reported power is for this test at its adjusted alpha, not the probability that any test in the set succeeds.",
      values$n_tests, values$n_tests, writeup_alpha(spec$target_test$alpha)),
    all = {
      k <- claim_tests(values)
      if (!is.na(k) && isTRUE(values$goal %in% c("sample_size", "sensitivity"))) {
        if (identical(values$all_dependence, "unknown")) return(sprintf(
          "The claim requires all %s tests. Alpha was unchanged. The union bound gives the sufficient per-test power target 1 - (1 - %s)/%s = %s (Blitzstein & Hwang, 2019), without assuming independence. All tests must reach at least this power under the same stipulated population; the bound can be conservative and does not estimate the actual joint power. Conditional power among valid fits alone does not establish it when fits fail.",
          whole(k), format(parse_number(values$power)), whole(k), format(signif(spec$goal$power, 4))))
        sprintf("The claim requires all %s tests to be significant, so no correction to alpha was applied, and this test was planned at power %s^(1/%s) = %s. If every required test reaches at least that power under the same population assumptions and their significance decisions are independent, the chance that all succeed is at least %s. This calculation does not verify those conditions for the other tests.",
          whole(k), format(parse_number(values$power)), whole(k), format(signif(spec$goal$power, 3)), format(parse_number(values$power)))
      } else {
        "The claim requires every one of several tests to be significant; the joint chance cannot exceed the least powerful individual test."
      }
    })
}

# A meta-analysis's effect for the write-up: the average effect, with what
# it is measured in, the study size and the heterogeneity.
meta_effect_text <- function(spec) {
  pop <- spec$population
  if (identical(spec$template, "subgroups")) {
    return(sprintf("average effects of %s = %s in %d kinds of study (the studies split equally between them), in studies of %s participants each with I-squared = %s",
      if (identical(pop$metric, "r")) "r" else "Cohen's d", paste(format(as.numeric(unlist(pop$effects))), collapse = ", "),
      length(unlist(pop$effects)), whole(pop$study_size), format(pop$i2)))
  }
  sprintf("an average effect of %s = %s, in studies of %s participants each with I-squared = %s",
    if (identical(pop$metric, "r")) "r" else "Cohen's d", format(pop$effect), whole(pop$study_size), format(pop$i2))
}

# The write-up's sample-size sentences, for a number of studies.
meta_units <- function(text) {
  text <- gsub(" participants are needed in total", " studies are needed", text, fixed = TRUE)
  text <- gsub("power at this sample size is", "power with this many studies is", text, fixed = TRUE)
  text <- gsub("for an effect of an average effect", "for an average effect", text, fixed = TRUE)
  text <- gsub("at a (fixed )?sample size of ([0-9,]+) participants in total", "with \\2 studies", text)
  text <- gsub("For a sample size of ([0-9,]+) participants in total", "With \\1 studies", text)
  text <- gsub("fixed by resource constraints at ([0-9,]+) participants in total", "fixed by resource constraints at \\1 studies", text)
  text
}

# Returns c(short = ..., full = ...), or NULL when there is no reasoning
# (the write-up, like saving, needs it).
# A write-up with no reason recorded for the effect size leaves a
# bracketed prompt where the reason would be (decided 11 November 2026
# that the paragraph, the R script and the saved project don't wait for
# one; a sentence saying no reason was recorded doesn't belong in a
# methods section, so the researcher is asked to add it, as the full
# version's other prompts do).
no_reason_token <- "[[no reason recorded]]"
no_reason_sentence <- "[Say why this effect size was chosen.]"
without_reason <- function(text, prompt = no_reason_sentence) {
  if (is.null(text)) return(NULL)
  no_reason_sentence <- prompt
  quoted <- writeup_quote(no_reason_token)
  out <- gsub(paste0("Our reasoning about the size of the effect: ", quoted, "."), no_reason_sentence, text, fixed = TRUE)
  out <- gsub(paste0("The reasoning about the effect size: ", quoted, "."), no_reason_sentence, out, fixed = TRUE)
  out <- gsub(paste0("; the reasoning: ", quoted, "."), ". [Give the reasoning behind this choice.]", out, fixed = TRUE)
  out <- gsub(paste0("; the reasoning given: ", quoted, "."), ". [Give the reasoning behind these values.]", out, fixed = TRUE)
  out <- gsub(paste0(": ", quoted, "."), paste0(". ", no_reason_sentence), out, fixed = TRUE)
  out <- gsub(quoted, "[add the reasoning here]", out, fixed = TRUE)
  gsub(no_reason_token, "[add the reasoning here]", out, fixed = TRUE)
}

# The researcher's own words in a write-up (the reason for the effect size,
# its adjustment and the reasons given for alpha, power, the threshold and
# a one-sided test) are held as placeholders while the paragraph is built
# and its units are reworded, then put back as written: a pattern that
# rewrites "140 participants" as observations or pairs must never reach a
# quotation (audit of the exports, 21 November 2026).
held_text_ids <- c("just_source", "just_adjustment", "just_other", "alpha_reason", "evidence_reason", "alternative_reason", "power_reason", "assurance_reason")

hold_user_text <- function(values) {
  held <- character()
  for (id in held_text_ids) {
    x <- values[[id]]
    if (blank(x) || identical(x, no_reason_token)) next
    token <- sprintf("\u27e6heldtext%d\u27e7", length(held) + 1L)
    held[[token]] <- as.character(x)
    values[[id]] <- token
  }
  attr(values, "held_text") <- held
  values
}

# The placeholders back, each as the sentence around it shows it: one line,
# and a reason without its final full stop, as the paragraph adds one.
restore_user_text <- function(text, held) {
  if (!length(held)) return(text)
  for (token in names(held)) {
    words <- trimws(gsub("\\s+", " ", held[[token]]))
    reason <- sub("[.]\\s*$", "", words)
    for (i in seq_along(text)) {
      if (is.na(text[[i]])) next
      t <- text[[i]]
      # "because <reason>." and ", chosen because <reason>" drop the reason's
      # own full stop; a quotation keeps it.
      t <- gsub(paste0("because ", token), paste0("because ", reason), t, fixed = TRUE)
      text[[i]] <- gsub(token, words, t, fixed = TRUE)
    }
  }
  # A quotation that ends its own sentence takes no second full stop.
  text[] <- gsub("([.!?])\u201d\\.", "\\1\u201d", text)
  text
}

writeup_text <- function(form, spec, result, fields, values, departures = character(), known_methods = character(), known = character()) {
  if (isTRUE(values$source_stale)) return(NULL)
  if (blank(values$just_source)) {
    values$just_source <- no_reason_token
    return(without_reason(writeup_text(form, spec, result, fields, values, departures, known_methods, known)))
  }
  if (is.null(attr(values, "held_text"))) {
    values <- hold_user_text(values)
    out <- writeup_text(form, spec, result, fields, values, departures, known_methods, known)
    return(restore_user_text(out, attr(values, "held_text")))
  }
  name <- methods_test_name(form, spec, result)
  telescopes <- result$small_telescopes
  equivalence <- identical(spec$design, "equivalence_test")
  # F and chi-square tests have no sides (forms.yaml, sides: false).
  sides <- if (isFALSE(form$sides)) NULL else writeup_sides(spec)
  generic <- identical(spec$design, "generic_test")
  if (generic) {
    # The statistic and its degrees of freedom; only t and z have sides.
    name <- paste("a generic", sub("^an? ", "", sub(" \\(two-sided.*| \\(one-sided.*| at alpha.*", "", generic_test_text(spec))))
    sides <- if (spec$template %in% c("t", "z")) writeup_sides(spec)
  }
  # One set of brackets: "a test of two proportions (z test; two-sided,
  # α = .05)", not "(z test) (two-sided, α = .05)".
  test <- if (!is.null(spec$target_test$alpha)) {
    settings <- paste(c(sides, paste("α =", writeup_alpha(spec$target_test$alpha))), collapse = ", ")
    if (grepl("\\)$", name)) sub("\\)$", paste0("; ", settings, ")"), name) else sprintf("%s (%s)", name, settings)
  }
  if (is_bayes_binomial(spec)) {
    tt <- spec$target_test
    test <- sprintf("%s (%s; a binomial Bayes factor with a Beta(%s, %s) analysis prior on the proportion, testing %s, computed with bfpwr; the evidence threshold set at BF10 ≥ %s)",
      name, sides, format(tt$prior_a %||% 1), format(tt$prior_b %||% 1), result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_correlation(spec)) {
    tt <- spec$target_test
    test <- sprintf("%s (%s; a Bayes factor with a stretched beta prior of width %s on the correlation as the analysis prior, testing %s, computed with BayesFactor; the evidence threshold set at BF10 ≥ %s)",
      name, sides, format(signif(tt$prior_width %||% 1, 3)), result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_proportions(spec)) {
    tt <- spec$target_test
    test <- sprintf("%s (%s; a contingency table Bayes factor for independent multinomial sampling with the group sizes fixed and an analysis prior of concentration %s, testing %s, computed with BayesFactor; the evidence threshold set at BF10 ≥ %s)",
      name, sides, format(signif(tt$prior_concentration %||% 1, 3)), result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_table(spec)) {
    tt <- spec$target_test
    test <- sprintf("a Bayes factor test of association (a contingency table Bayes factor with %s and an analysis prior of concentration %s, testing %s, computed with BayesFactor and simulated with Spower; the evidence threshold set at BF10 ≥ %s)",
      bayes_plan_words[[tt$sampling_plan %||% "rows_fixed"]], format(signif(tt$prior_concentration %||% 1, 3)),
      result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_anova(spec)) {
    tt <- spec$target_test
    test <- sprintf("a Bayes factor one-way ANOVA (a default Bayes factor with a Cauchy analysis prior of r scale %s on the group effects%s, testing %s, computed with BayesFactor; the evidence threshold set at BF10 ≥ %s)",
      format(signif(tt$prior_scale %||% 0.5, 3)), "",
      result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_factorial(spec)) {
    tt <- spec$target_test
    test <- sprintf("%s (default Bayes factors with a Cauchy analysis prior of r scale %s on the effects%s%s, testing %s, computed with BayesFactor and simulated with Spower; evidence at the threshold defined as an inclusion Bayes factor of at least %s)",
      name, format(signif(tt$prior_scale %||% 0.5, 3)),
      if (is_bayes_ancova(spec)) sprintf(" and %s on the covariates' standardised slopes", format(signif(tt$prior_scale_covariates %||% 0.354, 3))) else "",
      "", result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
  } else if (is_bayes_regression(spec)) {
    tt <- spec$target_test
    test <- if (identical(spec$template, "r2_zero")) {
      sprintf("a Bayes factor test of R-squared in a linear regression (the JZS Bayes factor of the model with all the predictors against the intercept-only model, with a Cauchy analysis prior of r scale %s on the standardised coefficients%s, testing %s, computed with BayesFactor; the evidence threshold set at BF10 ≥ %s)",
        format(signif(tt$prior_scale %||% 0.354, 3)), "",
        result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
    } else {
      sprintf("%s (the ratio of the JZS Bayes factors of the model with all the predictors and the model without the tested %s, as BayesFactor's regressionBF() reports it, with a Cauchy analysis prior of r scale %s on the standardised coefficients%s, testing %s; simulated from the two models' R-squared values; the evidence threshold set at BF10 ≥ %s)",
        bayes_test_name(spec), if (identical(spec$template, "single_coefficient") || identical(spec$population$predictors_tested, 1L) || identical(spec$population$predictors_tested, 1)) "predictor" else "predictors",
        format(signif(tt$prior_scale %||% 0.354, 3)), "",
        result$bayes$hypotheses %||% "", format(tt$evidence_threshold %||% 10))
    }
  } else if (is_bayes_test(spec)) {
    tt <- spec$target_test
    test <- sprintf("%s (%s; %s, %s; the evidence threshold set at BF10 ≥ %s)",
      name, sides, bayes_t_prior_words(tt),
      if ((tt$prior_location %||% 0) == 0 && (tt$prior_df %||% 1) == 1) "computed with bfpwr" else
        "the chance of evidence worked out exactly from bfpwr's Bayes factor, tbf01(), and the noncentral t distribution of the t statistic",
      format(tt$evidence_threshold %||% 10))
  }
  if (!is.null(telescopes)) test <- sprintf("%s (one-sided, α = %s)", name, writeup_alpha(spec$target_test$alpha))
  if (equivalence) test <- if (is_noninferiority(spec)) {
    sprintf("%s (α = %s, one-sided; margin %s, %s values better)", name, writeup_alpha(spec$target_test$alpha), format(spec$population$margin), spec$population$better %||% "higher")
  } else sprintf("%s (each one-sided test at α = %s)", name, writeup_alpha(spec$target_test$alpha))
  power_line <- if (equivalence && is_noninferiority(spec)) {
    "Power to show non-inferiority (the new condition no worse than the margin allows), if the true difference is as expected, is %.1f%%."
  } else if (equivalence) {
    what <- if (identical(spec$template, "tost_correlation")) "correlation" else "difference"
    sprintf("Power to show equivalence (the %s lying inside the bounds), if the true %s is as expected, is %%.1f%%%%.", what, what)
  } else if (is_minimum_effect(spec)) {
    "Power to show the effect is larger than the smallest effect of interest, if it is as expected, is %.1f%%."
  } else if (!is.null(telescopes)) {
    sprintf("Power to show the effect is smaller than %s, if the true effect is zero, is %%.1f%%%%.", telescopes$effect_name)
  } else "Power to detect this effect is %.1f%%."
  # The effect tested, and apart from it the other values assumed, each
  # with its own source when one was given (I-02, I-32; 28 November 2026).
  # Counts that describe the design (items, raters) are in the design's
  # own sentence, not here.
  effect <- if (is_meta(spec)) meta_effect_text(spec) else writeup_effect(fields, values, "tested")
  assumed <- if (is_meta(spec)) NULL else writeup_effect(fields, values, "assumed")
  # Nothing entered for the effect (the smallest detectable effect): what
  # was entered is all assumed values, said as before.
  if (is.null(effect) && is.null(result$effect_conversion)) { effect <- assumed; assumed <- NULL }
  # A converted effect: the published value, what it became and how,
  # after any other values the reader needs (two proportions: group 1's).
  if (!is.null(conv <- result$effect_conversion)) {
    converted <- sprintf("%s = %s, converted from the %s%s of %s%s %s",
      conv$effect_name, format(round(conv$converted, 3), nsmall = 2), if (identical(conv$from, "f2")) "" else "published ",
      sub("^an? ", "", conv$from_name), format(conv$value),
      conversion_details(conv), conversion_by(conv))
    effect <- if (is.null(effect)) converted else paste0(effect, "; ", converted)
  }
  # Paths given as the groups' Cohen's d: the paths found for them.
  if (!is.null(found <- group_d_found_text(result))) effect <- paste0(effect %||% "", if (!is.null(effect)) "; ", found)
  # McNemar's test given by each condition's share of yes: the discordant
  # shares the engine worked out from them.
  if (!is.null(found <- mcnemar_marginal_text(spec))) effect <- paste0(effect %||% "", if (!is.null(effect)) "; ", found)
  # Mediation from a correlation table: the paths worked out from it.
  if (!is.null(found <- mediation_correlation_text(spec))) effect <- paste0(effect %||% "", if (!is.null(effect)) "; ", found)
  # The variance tests given by SDs: the variances they square to.
  if (!is.null(found <- variance_sds_text(spec))) effect <- paste0(effect %||% "", if (!is.null(effect)) "; ", found)
  # The log-rank test given by a hazard ratio: group 2's proportion.
  if (!is.null(found <- hazard_ratio_text(spec))) effect <- paste0(effect %||% "", if (!is.null(effect)) "; ", found)
  # Means and SD: the standardised effect the engine worked out from them.
  u <- result$effect_from_units
  if (!is.null(effect) && !is.null(u) && !identical(result$goal_type, "sensitivity")) {
    effect <- sprintf("%s (%s = %s)", effect, u$name, format(round(u$value, 3), nsmall = 2))
  }
  reasoning <- writeup_quote(values$just_source)
  none <- identical(values$just_type, "none")
  basis <- if (none) {
    sprintf("No effect size was chosen in advance (no formal justification of an effect size); the reasoning: %s.", reasoning)
  } else if (!is.null(effect)) {
    adj <- if (!blank(values$just_adjustment) && is.null(result$safeguard)) sprintf(" It was adjusted as follows: %s.", writeup_quote(values$just_adjustment)) else
      if (isTRUE(values$just_type %in% c("prior_study", "pilot_study")) && is.null(result$safeguard) && is.null(result$bias_correction)) " [Say whether and how this estimate was adjusted for publication bias and the uncertainty of a single study.]" else ""
    if (!is.null(sg <- result$safeguard)) {
      adj <- sprintf(paste0(" Following the safeguard power approach (Perugini, Gallucci & Costantini, 2014), the calculation used ",
        "the lower bound of the %d%% confidence interval around that estimate (%s, computed with the %s package's %s), %s = %s, ",
        "giving %d%% protection against the estimate being too large."),
        round(100 * sg$conf_level),
        if (!is.null(sg$df_error)) sprintf("F(%s, %s)", sg$df, sg$df_error) else if (!is.null(sg$n1)) sprintf("n = %s and %s", sg$n1, sg$n2) else sprintf("n = %s", sg$n),
        sg$package$name, sub("\\(.*", "()", sub("^[A-Za-z]+::", "", sg$function_used)), sg$effect_name, format(round(sg$lower, 3), nsmall = 2), round(100 * sg$protection))
    }
    if (!is.null(b <- result$bias_correction)) {
      adj <- paste0(adj, sprintf(paste0(" Correcting the earlier study's F (%s, N = %s) for %s with BUCSS (Anderson, Kelley & Maxwell, 2017; ",
        "%s(), assuming the same design) gives %s for the same power."),
        format(signif(b$f, 4)), b$inputs$original_n,
        if (isTRUE(b$inputs$publication_filter)) sprintf("publication bias at a significance level of %s and for uncertainty", format(b$inputs$original_alpha)) else "uncertainty",
        sub("\\(.*", "", sub("^BUCSS::", "", b$function_used)), paste(bias_correction_sizes(b), collapse = " and ")))
    }
    if (!is.null(h <- result$heterogeneity)) {
      adj <- paste0(adj, if (identical(h$scale, "Fisher's z")) {
        sprintf(paste0(" The true correlation was allowed to vary between studies with a standard deviation of %s on Fisher's z scale, ",
          "following McShane and B\u00f6ckenholt (2014): the correlation is the average across studies, and power was computed with pwr's ",
          "Fisher z approximation using the effective significance level (%s) and correlation that give their normal model's power."),
          format(h$tau), format(signif(h$effective_alpha, 3)))
      } else {
        sprintf(paste0(" The true effect was allowed to vary between studies with a standard deviation of %s, ",
          "following Kenny and Judd (2019): the effect size is the average across studies, and power was computed with pwr ",
          "using their effective significance level (%s) and adjusted noncentrality."), format(h$tau), format(signif(h$effective_alpha, 3)))
      })
      adj <- paste0(adj, " This is the average chance of significance across differing study effects, not power at the average effect or a guarantee for every setting.")
    }
    if (!is.null(telescopes)) {
      sprintf("The original study's effect size, %s, set the test's direction (%s); its size does not enter the plan.", effect, reasoning)
    } else if (identical(spec$goal$type, "sensitivity")) {
      # The effect itself is what the analysis finds: what was entered is
      # the rest of the population it keeps.
      sprintf("The analysis keeps the other values entered (%s); the reasoning given: %s.%s", paste(c(effect, assumed), collapse = "; "), reasoning, adj)
    } else {
      paste0(sprintf("The effect tested (%s) was based on %s: %s.%s", effect, writeup_source[[values$just_type %||% "smallest_effect_of_interest"]], reasoning, adj),
        writeup_assumed(assumed, values))
    }
  } else {
    sprintf("The reasoning about the effect size: %s.", reasoning)
  }
  # A Bayes factor design analysis plans with a design prior: the effect
  # entered is its centre (Schonbrodt & Wagenmakers, 2018).
  if (is_bayes_test(spec) && !is.null(result$bayes)) {
    basis <- sub("^The effect tested \\((.*?)\\) was based on ", "The design prior is centred on the planned effect (\\1), based on ", basis)
    basis <- paste(basis, bayes_design_prior_sentence(spec, result))
  }
  reason <- if (!blank(values$power_reason)) sprintf(", chosen because %s", sub("[.]\\s*$", "", trimws(values$power_reason))) else ""
  fixed <- identical(values$situation, "fixed")
  no_n <- "from a noncentrality parameter, which already reflects the sample size"
  main <- if (generic && identical(result$goal_type, "power")) {
    c(sprintf("A power analysis was conducted for %s, %s.", test, no_n), basis,
      sprintf("Power to detect this effect is %.1f%%.", 100 * result$curve$power[1]))
  } else if (generic) {
    c(sprintf("A sensitivity power analysis was conducted for %s, %s.", test, no_n),
      sprintf("The smallest noncentrality parameter giving %s power%s is %s.", percent(spec$goal$power), reason, format(round(result$sensitivity$effect, 3), nsmall = 2)),
      basis)
  } else switch(result$goal_type,
    sample_size = {
      n <- result$n_required$n
      at_n <- result$curve$power[result$curve$n == n]
      reached <- if (length(at_n) == 1 && !simulated(result)) sprintf("; power at this sample size is %.1f%%", 100 * at_n) else ""
      c(sprintf("An a priori power analysis was conducted for %s.", test), basis,
        if (isTRUE(result$n_required$at_minimum)) {
          sprintf("For a target power of %s%s, the smallest sample size Powerkit plans for this design, %s participants in total%s, is enough%s.",
            percent(spec$goal$power), reason, whole(n), group_text(spec, n), reached)
        } else sprintf(if (!is.null(result$n_required$verification)) "For a target power of %s%s, the checked sample size is %s participants in total%s%s."
          else "For a target power of %s%s, %s participants are needed in total%s%s.",
          percent(spec$goal$power), reason, whole(n), group_text(spec, n), reached))
    },
    power = {
      row <- result$curve[1, ]
      c(sprintf("A power analysis was conducted for %s at a %ssample size of %s participants in total%s.",
          test, if (fixed) "fixed " else "", whole(row$n), group_text(spec, row$n)),
        basis, sprintf(power_line, 100 * row$power))
    },
    sensitivity = {
      s <- result$sensitivity
      size <- if (isTRUE(s$simulated)) {
        sprintf("%s (95%% simulation interval %s to %s; %s)", format(signif(s$effect, 3)),
          format(signif(s$effect_lower, 3)), format(signif(s$effect_upper, 3)), s$effect_description)
      } else if (identical(s$effect_name, "bound")) {
        sprintf("\u00b1%s (%s)", format(round(s$effect, 3), nsmall = 2), s$effect_description)
      } else if (is.null(s$cohen_f)) {
        sprintf("%s = %s (%s)", sensitivity_effect_label(s$effect_name, "effect"), format(round(s$effect, 3), nsmall = 2), s$effect_description)
      } else {
        sprintf("Cohen's f = %.3f (%s)", s$cohen_f, s$effect_description)
      }
      c(sprintf("A sensitivity power analysis was conducted for %s.", test),
        sprintf("%s %s participants in total%s.", if (fixed) "The sample size was fixed by resource constraints at" else "For a sample size of",
          whole(spec$goal$n), group_text(spec, spec$goal$n)),
        if (identical(s$effect_name, "bound")) {
          sprintf("The narrowest equivalence bounds that could be shown with %s power%s are %s.", percent(spec$goal$power), reason, size)
        } else if (identical(s$effect_name, "rmsea") && identical(spec$target_test$method, "chi_square_not_close_fit")) {
          sprintf("The largest population RMSEA at which the test would show close fit with %s power%s is %s.", percent(spec$goal$power), reason, format(round(s$effect, 3), nsmall = 3))
        } else if (identical(s$effect_name, "rmsea")) {
          sprintf("The smallest misfit detectable with %s power%s is a population RMSEA of %s.", percent(spec$goal$power), reason, format(round(s$effect, 3), nsmall = 3))
        } else {
          sprintf("The smallest effect detectable with %s power%s is %s.", percent(spec$goal$power), reason, size)
        },
        basis)
    },
    justified_alpha = {
      j <- result$justified_alpha
      c(sprintf("The significance level for %s was chosen by weighing the two errors (the R package JustifyAlpha, version %s, optimal_alpha()).",
          if (is.null(sides)) name else sprintf("%s (%s)", name, sides), result$provenance$packages[["JustifyAlpha"]] %||% "unknown"),
        sprintf("The sample size was %s %s participants in total%s.", if (fixed) "fixed by resource constraints at" else "set at",
          whole(spec$goal$n), group_text(spec, spec$goal$n)),
        basis,
        sprintf("%s, so alpha was set to %s the weighted errors: alpha = %s, giving %.1f%% power (at alpha = %s, power would be %.1f%%).",
          justified_alpha_weights_text(j, brief = TRUE),
          if (identical(j$error_rule, "balance")) "balance" else "minimise the total of",
          justified_alpha_text(j$alpha), 100 * j$power, writeup_alpha(j$conventional_alpha), 100 * j$conventional_power))
    }
  )
  if (is_bayes_test(spec)) {
    k <- format(spec$target_test$evidence_threshold %||% 10)
    main <- gsub("Power to detect this effect is", sprintf("The probability of evidence at the threshold for the effect (BF10 of at least %s) is", k), main, fixed = TRUE)
    main <- gsub("For a target power of", sprintf("For a target probability of evidence at the threshold for the effect (BF10 of at least %s) of", k), main, fixed = TRUE)
    main <- gsub("; power at this sample size is", "; the probability at this sample size is", main, fixed = TRUE)
    main <- gsub("An a priori power analysis was conducted", "An a priori Bayes factor design analysis (Sch\u00f6nbrodt & Wagenmakers, 2018) was conducted", main, fixed = TRUE)
    main <- gsub("A power analysis was conducted", "A Bayes factor design analysis (Sch\u00f6nbrodt & Wagenmakers, 2018) was conducted", main, fixed = TRUE)
    main <- c(main, bayes_null_writeup(spec, result))
  }
  # Observed power: the finished study's own result, so the calculation is
  # retrospective, not a plan made in advance.
  if (identical(values$just_type, "own_study_result")) {
    main <- sub("^An a priori power analysis was conducted for", "A retrospective power analysis, using the finished study's own result, was conducted for", main)
    main <- sub("^A power analysis was conducted for", "A retrospective power analysis, using the finished study's own result, was conducted for", main)
  }
  main <- c(main, critical_effect_sentence(result))
  if (is_meta(spec)) main <- meta_units(main)
  if (is_dyadic(spec)) main <- dyad_units(main)
  if (identical(spec$template, "its")) main <- its_units(main, spec)
  if (identical(spec$goal$unit, "items")) main <- items_units(main, spec)
  if (identical(spec$goal$unit, "observations")) main <- observation_units(main, spec)
  main <- append(main, writeup_choices(fields, values), after = 1)
  main <- c(main, welch_population_note(spec), allocation_note(result), whole_groups_note(spec, result), mediation_analysis_sentence(result), mediation_causal_sentence(spec), count_test_sentence(spec),
    if (identical(spec$template, "paired_t")) "The paired analysis models within-person differences without period, sequence or carry-over terms.")
  main <- c(main, cluster_writeup(result, spec), if (is_sem_fit(spec)) sem_writeup(result),
            if (!is.null(result$manova)) {
              if (assumes_sphericity(spec)) sprintf("Assuming sphericity; the MANOVA approach (Pillai's trace), which does not, has %.1f%% power at this sample size.", 100 * result$manova$power)
              else sprintf("The F test used the SDs and correlations given, without assuming sphericity; the MANOVA approach (Pillai's trace) has %.1f%% power at this sample size.", 100 * result$manova$power)
            },
            if (identical(spec$design, "sem") && !is_sem_fit(spec)) sprintf("The model was %s.", sem_model_description(spec)))
  recruit <- result$recruitment
  recruit_line <- if (is.list(recruit)) sprintf("Allowing for %s attrition, %s participants will be recruited.",
    percent_attrition(recruit$attrition), whole(recruit$n_recruit))
  claim <- writeup_claim(values, spec)
  failures <- result$provenance$simulations
  if (is.data.frame(failures) && "failed" %in% names(failures) && any(failures$failed > 0)) {
    main <- c(main, simulation_outcome_text(result)[failures$failed > 0])
  }
  # The short version names only the differences that change the answer
  # (known_methods); departures from a tool's defaults are listed in the
  # full version, to keep the paper's paragraph short.
  # Welch caveats that don't change the answer (equal-SD planning, the
  # critical effect's equal-SD condition) stay in the full version only.
  short_main <- setdiff(main, welch_equal_sd_note(spec))
  # The critical effect size sentence (Perugini et al., 2025, who name no
  # section for it) stays in the short paragraph only when the goal is the
  # smallest detectable effect, where it keeps "detect" from being misread;
  # the results note and the full version carry it for the other goals.
  if (!identical(spec$goal$type, "sensitivity")) short_main <- setdiff(short_main, critical_effect_sentence(result))
  short <- paste(c(short_main, recruit_line, claim, planning_warning_notes(spec, result), writeup_software(result, bayes = is_bayes_test(spec)), unname(known_methods)), collapse = " ")
  interval <- if (simulated(result) && identical(result$goal_type, "sample_size") && is.null(result$n_required$verification)) {
    sprintf("The 95%% interval for the required sample size, from the simulation, is %s to %s.", whole(result$n_required$lower), whole(result$n_required$upper))
  }
  # Departure 3 (Superpower's exact dataset built under the run's seed, a
  # difference of about 1e-15) stays on the result screen but not in the
  # paper's paragraph (decided 7 November 2026; docs/conventions.md).
  departures <- departures[setdiff(names(departures), "3")]
  # Lakens (2022, refs.bib Lakens2022_justification) asks a sample size
  # set by resources to say what the data will be used for (a decision
  # made whatever the result, a later meta-analysis; Table 3), and every
  # power analysis to be reproducible from shared code or a report (Table
  # 4). Both are the author's to state, so the full version leaves a
  # bracketed prompt, as the sample size rule does.
  resources_prompt <- if (identical(values$situation, "fixed") && spec$goal$type %in% c("power", "sensitivity"))
    "[Say what the data will be used for at this sample size: for example a decision that will be made whatever the result, or pooling in a later meta-analysis.]"
  full <- paste(c(
    paste(c(main, interval, recruit_line, claim, planning_warning_notes(spec, result), sample_rule_text(spec, result),
      reason_prompts(fields, values), resources_prompt), collapse = " "),
    paste(writeup_software(result, full = TRUE, bayes = is_bayes_test(spec)),
      "[Say where the R script or saved plan that reproduces this calculation is shared, for example with the preregistration.]"),
    # Stated by method, never by naming another program (28 November 2026):
    # the departures' methods wording, and the known differences' methods
    # sentences, which the short version carries too.
    if (length(departures)) paste("Where these methods differ from common defaults:", paste(unname(departures), collapse = " ")),
    if (length(known_methods)) paste("Where other methods give a different answer:", paste(unname(known_methods), collapse = " "))
  ), collapse = "\n\n")
  tidy <- function(x) gsub("([.!?])\u201d\\.", "\\1\u201d", x)
  c(short = tidy(short), full = tidy(full), ethics = tidy(ethics_text(spec, result, fields, values)))
}

# The sample-size rule a preregistration asks for (AsPredicted's question is
# "how many observations will be collected, and the stopping rule"). Only
# what the calculation assumes is stated: the number analysed, in one
# analysis at that size. The recruitment buffer for attrition (the line
# beside it) answers a different question from a stopping rule: a capped
# budget and replacement until every group is full can enter the same
# numbers, so the cap, replacement and when collection stops are left for
# the author to state.
# Full version only.
sample_rule_text <- function(spec, result) {
  if (identical(spec$design, "generic_test") || is_meta(spec)) return(NULL)
  n <- switch(result$goal_type, sample_size = result$n_required$n, power = result$curve$n[1], spec$goal$n)
  if (is.null(n) || length(n) != 1 || !is.finite(n)) return(NULL)
  sprintf(paste("Sample size rule: the power calculation is for %s in the analysis, analysed once at that sample size with no interim looks.",
    "[State the most that will be recruited, whether people who drop out or are excluded will be replaced, and when data collection stops.]"),
    analysed_text(spec, n))
}

# The ethics-board version (optional feature, 19 October 2026): the same
# result in plain words for a lay ethics panel, saying why this many
# participants. It only words the engine's result, like the write-up, and
# passes no verdict on whether the study is ethical.
# What counts as success for a design with no significance test, in
# words, or NULL: every factor's loadings recovered (E73), or the BIC
# choosing the expected number of profiles (E58).
no_test_success <- function(spec) {
  if (identical(spec$template, "efa")) {
    return(sprintf("recovers every factor's loadings (Tucker's congruence of at least %s for each factor)",
      format(spec$target_test$congruence %||% 0.95)))
  }
  if (identical(spec$template, "lpa")) {
    k <- as.integer(spec$population$profiles)
    return(sprintf("finds the %d profiles we expect (the BIC choosing %d among models with 1 to %d profiles)", k, k, k + 1L))
  }
  NULL
}

ethics_text <- function(spec, result, fields, values) {
  if (is.null(attr(values, "held_text"))) {
    values <- hold_user_text(values)
    return(restore_user_text(ethics_text(spec, result, fields, values), attr(values, "held_text")))
  }
  # Generic tests (E50) have no participants to describe.
  if (identical(spec$design, "generic_test")) return(NA_character_)
  # Observed power describes a finished study after the fact: it is no
  # reason to recruit anyone (audit of the exports, 21 November 2026).
  if (identical(values$just_type, "own_study_result")) {
    p <- result$provenance
    return(paste(
      "This calculation used the finished study's own result (observed power), so it describes that study after the fact; it is not a justification for recruiting participants.",
      "[For a new study, give the earlier study as the source of the effect size and say how its estimate was used.]",
      sprintf("The calculation was made with %s and the R package %s (version %s).", powerkit_cited(p$packages[["powerkit"]]), p$backend, p$packages[[p$backend]])))
  }
  alpha <- if (is.null(spec$target_test$alpha)) NA_character_ else paste0(format(100 * spec$target_test$alpha), "%")
  fixed <- identical(values$situation, "fixed")
  effect <- if (is_meta(spec)) meta_effect_text(spec) else writeup_effect(fields, values, "tested")
  assumed <- if (is_meta(spec)) NULL else writeup_effect(fields, values, "assumed")
  if (is.null(effect)) { effect <- assumed; assumed <- NULL }
  reasoning <- writeup_quote(values$just_source)
  basis <- if (identical(values$just_type, "none") || is.null(effect)) {
    sprintf("Our reasoning about the size of the effect: %s.", reasoning)
  } else {
    paste0(sprintf("We are planning for an effect of %s, based on %s: %s.", effect,
      writeup_source[[values$just_type %||% "smallest_effect_of_interest"]], reasoning),
      if (is.null(assumed)) "" else sprintf(" We also assume %s%s.", assumed,
        if (blank(values$just_other)) "" else sprintf(", from %s", writeup_quote(values$just_other))))
  }
  n <- switch(result$goal_type, sample_size = result$n_required$n, power = result$curve$n[1], spec$goal$n)
  # The chance this study succeeds is the power at the N found, where the
  # calculation gives it exactly; the target is said beside it (audit of the
  # exports, 21 November 2026: N = 12 reaches 88.9% for an 80% target).
  pf <- percent
  at_n <- if (identical(result$goal_type, "sample_size") && is.data.frame(result$curve)) result$curve$power[result$curve$n == n]
  achieved <- if (length(at_n) == 1 && is.finite(at_n) && !simulated(result) && !is.null(spec$goal$power)) at_n
  target_line <- if (!is.null(achieved) && isTRUE(result$n_required$at_minimum)) {
    sprintf("It is the smallest sample size Powerkit plans for this design, and more than the %s power we aimed for needs: at this number the power is %.1f%%.", percent(spec$goal$power), 100 * achieved)
  } else if (!is.null(achieved) && abs(achieved - spec$goal$power) >= 0.0005) {
    sprintf("It is the smallest number giving at least the %s power we aimed for; at this number the power is %.1f%%.", percent(spec$goal$power), 100 * achieved)
  }
  chance <- function(p) sprintf(
    "If that effect is real, the chance that a study of this size finds it (a statistically significant result, using a %s threshold) is %s, and the chance that it misses it is %s. If the real effect is smaller, the chance of missing it is higher.",
    alpha, pf(p), pf(1 - p))
  # Equivalence tests: the aim is to show the difference is too small to
  # matter.
  if (identical(spec$design, "equivalence_test") && is_noninferiority(spec)) chance <- function(p) sprintf(
    "If the real difference is the one we expect, the chance that a study of this size shows the new approach is no worse than the margin we set (one test, using a %s threshold) is %s, and the chance that it fails to show this is %s. If the real difference is closer to the margin, the chance of failing is higher.",
    alpha, pf(p), pf(1 - p))
  else if (identical(spec$design, "equivalence_test")) chance <- function(p) sprintf(
    "If the real difference is the one we expect, the chance that a study of this size shows it is too small to matter (inside the bounds we set, with two tests each using a %s threshold) is %s, and the chance that it fails to show this is %s. If the real difference is closer to a bound, the chance of failing is higher.",
    alpha, pf(p), pf(1 - p))
  # A minimum-effect test: the chance of showing the effect is larger than
  # the smallest effect that matters, not of finding an effect at all
  # (decision-rule.R).
  if (is_minimum_effect(spec)) chance <- function(p) sprintf(
    "If the real effect is %s, the chance that a study of this size shows it is %s %s, the smallest effect that would matter (a statistically significant minimum-effect test, using a %s threshold), is %s, and the chance that it fails to show this is %s. If the real effect is closer to %s, the chance of failing is higher.",
    effect %||% "the one we expect", switch(spec$target_test$alternative %||% "two_sided", less = "below minus", greater = "larger than", "further from zero than"),
    minimum_effect_margin_text(spec), alpha, pf(p), pf(1 - p), minimum_effect_margin_text(spec))
  # Bayes factor tests: strong evidence, not a significant result, and
  # with a design prior, averaged over the effects thought plausible.
  if (is_bayes_test(spec)) {
    b <- result$bayes
    spread <- !is.null(b) && isTRUE(b$effect_sd > 0)
    if (spread && !is.null(effect) && !identical(values$just_type, "none")) {
      basis <- sprintf("We expect an effect of about %s, based on %s: %s. We are not sure of its exact size, so the plan allows for it to be larger or smaller (an SD of %s).",
        effect, writeup_source[[values$just_type %||% "smallest_effect_of_interest"]], reasoning, format(b$effect_sd))
    }
    k <- format(spec$target_test$evidence_threshold %||% 10)
    null_line <- if (!is.null(b)) {
      if (simulated_zero(b)) sprintf("If there is no effect, none of %s simulated studies found evidence at the threshold that there is none, so the chance is small (below about %s) but not zero; the chance that the study wrongly finds evidence at the threshold for an effect is %s.",
        whole(b$null_nrep), simulated_zero_bound(b$null_nrep), percent(b$misleading_evidence))
      else if (b$evidence_for_null > 0) sprintf("If there is no effect, the chance that the study finds evidence at the threshold that there is none is %s, and the chance that it wrongly finds evidence at the threshold for an effect is %s.",
        percent(b$evidence_for_null), percent(b$misleading_evidence))
      else sprintf("A study of this size could not find evidence at the threshold that there is no effect, however the data fall; the chance that it wrongly finds evidence at the threshold for an effect is %s.", percent(b$misleading_evidence))
    }
    chance <- function(p) paste(sprintf(
      if (spread) "Averaged over the effect sizes we think plausible, the chance that a study of this size finds evidence at the threshold for an effect (a Bayes factor of at least %s in its favour) is %s, and the chance that it doesn't is %s."
      else "If that effect is real, the chance that a study of this size finds evidence at the threshold for it (a Bayes factor of at least %s in its favour) is %s, and the chance that it doesn't is %s. If the real effect is smaller, that chance is lower.",
      k, pf(p), pf(1 - p)), null_line)
  }
  # Model fit: the aim is to find out whether the model is wrong.
  if (is_sem_fit(spec)) chance <- function(p) sprintf(
    "If our model is wrong by the amount we set, the chance that a study of this size detects it (a statistically significant test of the model's fit, using a %s threshold) is %s, and the chance that it misses it is %s. Smaller errors in the model are more likely to be missed.",
    alpha, pf(p), pf(1 - p))
  # The test of not-close fit: a significant result shows the model fits
  # closely (MacCallum, Browne and Sugawara, 1996), the reverse of the
  # other fit tests.
  if (is_sem_fit(spec) && identical(spec$target_test$method, "chi_square_not_close_fit")) chance <- function(p) sprintf(
    "If the model's RMSEA in the population is %s, the chance that a study of this size shows it fits closely (that its RMSEA is below %s: a statistically significant test of not-close fit, using a %s threshold) is %s, and the chance that it fails to show this is %s. If the model fits less well, that chance is lower.",
    format(spec$population$rmsea), format(spec$population$rmsea_null %||% 0.05), alpha, pf(p), pf(1 - p))
  # Factor recovery (E73) and the number of profiles (E58) have no
  # significance test: success is what the simulation counts.
  if (!is.null(success <- no_test_success(spec))) chance <- function(p) sprintf(
    "If the population is as we expect, the chance that a study of this size %s is %s, and the chance that it doesn't is %s.",
    success, pf(p), pf(1 - p))
  # Small telescopes: the replication is planned for an effect of 0, to
  # show the effect is smaller than the original study could detect.
  if (!is.null(st <- result$small_telescopes)) {
    basis <- sprintf(paste0("This is a replication. We are planning for the possibility that the effect is zero, and asking whether ",
      "it is smaller than the original study (%s) could have detected (Simonsohn, 2015). The original study's effect, %s, sets ",
      "the direction of the test: %s."), telescope_original_text(st), effect %||% "as reported", reasoning)
    chance <- function(p) sprintf(
      "If there is no effect, the chance that a study of this size shows the effect is too small for the original study to have detected (a one-sided test using a %s threshold) is %s, and the chance that it fails to show this is %s.",
      alpha, pf(p), pf(1 - p))
  }
  include <- sprintf("We plan to include %s in the analysis%s.", analysed_text(spec, n, groups = FALSE),
    if (grepl(" participants$", analysed_text(spec, n, groups = FALSE))) group_text(spec, n) else "")
  if (is_meta(spec)) {
    include <- sprintf("We plan to include %s studies in the meta-analysis.", whole(n))
    # What the meta-analysis tests: the average effect, a difference between
    # kinds of study or a slope across them, or heterogeneity.
    event <- switch(spec$template,
      subgroups = c("the kinds of study really differ by that much", "finds the difference", "the difference is smaller"),
      meta_regression = c("the moderator's slope is really that large", "finds it", "the slope is smaller"),
      heterogeneity = c("the studies' true effects really vary that much", "finds that they vary", "they vary less"),
      c("that average effect is real", "finds it", "the real effect is smaller"))
    chance <- function(p) sprintf(
      "If %s, the chance that a meta-analysis of this many studies %s (a statistically significant result, using a %s threshold) is %s, and the chance that it misses it is %s. If %s, the chance of missing it is higher.",
      event[[1]], event[[2]], alpha, pf(p), pf(1 - p), event[[3]])
  }
  recruit <- result$recruitment
  recruit_line <- if (is.list(recruit)) sprintf(
    "To allow for about %s who may drop out or be excluded, we will recruit %s.",
    percent_attrition(recruit$attrition), whole(recruit$n_recruit))
  set_by <- if (fixed) "This number is set by the resources available, not chosen by a power analysis."
  # A claim resting on several tests: the chance above is for this test.
  k_tests <- claim_tests(values)
  claim_line <- switch(values$claim %||% "one",
    all = if (!is.na(k_tests) && !is.null(values$power) && !blank(values$power)) sprintf(
      "That chance is for this one test. Our claim needs all %s of its tests to succeed, and the plan aims for at least %s chance that they all do.",
      whole(k_tests), with_article(percent(parse_number(values$power)))) else "That chance is for this one test; our claim needs every one of several tests to succeed.",
    any = , related = "That chance is for this one test, at its corrected threshold.",
    each = "That chance is for this one test; each of our tests supports its own claim.",
    NULL)
  body <- switch(result$goal_type,
    sample_size = c(include, recruit_line, if (is_bayes_test(spec)) "This number comes from a Bayes factor design analysis." else "This number comes from a power analysis.", target_line, basis, if (is.null(achieved)) chance(spec$goal$power) else { pf <- function(p) sprintf("%.1f%%", 100 * p); chance(achieved) }, claim_line,
      "With fewer participants the study would be more likely to miss an effect of this size, and its estimate would be less precise. More participants would add precision at the cost of more people's time. [Say how you weighed this balance.] The number depends on the effect size assumed above."),
    power = c(include, recruit_line, set_by, basis, chance(result$curve$power[1]), claim_line),
    sensitivity = {
      s <- result$sensitivity
      size <- if (is.null(s$cohen_f)) {
        sprintf("%s, measured as %s", format(round(s$effect, 3), nsmall = 2), s$effect_description)
      } else {
        sprintf("%s (Cohen's f = %.3f), measured as %s", format(signif(s$effect, 3)), s$cohen_f, s$effect_description)
      }
      c(include, recruit_line, set_by,
        if (identical(s$effect_name, "rmsea") && identical(spec$target_test$method, "chi_square_not_close_fit")) {
          sprintf("A power analysis shows a study of this size would show the model fits closely %s of the time (using a %s threshold for statistical significance) if its RMSEA in the population is %s or less. A model that fits less well would more often fail to be shown to fit closely.",
            percent(spec$goal$power), alpha, format(round(s$effect, 3), nsmall = 3))
        } else if (identical(s$effect_name, "rmsea")) {
          sprintf("A power analysis shows the smallest misfit a study of this size would detect %s of the time (using a %s threshold for statistical significance) is a population RMSEA of %s. Smaller misfit would more often be missed.",
            percent(spec$goal$power), alpha, format(round(s$effect, 3), nsmall = 3))
        } else if (!is.null(success <- no_test_success(spec))) {
          sprintf("A power analysis shows the smallest effect for which a study of this size %s %s of the time is %s.",
            success, percent(spec$goal$power), size)
        } else if (identical(s$effect_name, "bound")) {
          sprintf("A power analysis shows the narrowest equivalence bounds a study of this size could show %s of the time (each one-sided test using a %s threshold) are \u00b1%s, %s. Narrower bounds would more often fail to show equivalence.",
            percent(spec$goal$power), alpha, format(round(s$effect, 3), nsmall = 2), s$effect_description)
        } else {
          sprintf("A power analysis shows the smallest effect a study of this size would find %s of the time (using a %s threshold for statistical significance) is %s. Smaller effects would more often be missed.",
            percent(spec$goal$power), alpha, size)
        },
        sprintf("Our reasoning about the size of the effect: %s.", reasoning))
    },
    justified_alpha = {
      j <- result$justified_alpha
      c(include, recruit_line, set_by, basis,
        sprintf("Rather than use the usual %s threshold for statistical significance, we chose one by weighing the two mistakes a study can make: finding an effect that isn't there, and missing one that is. %s. That gives a threshold of %s%%, with %s chance of finding the effect if it is real.",
          alpha, justified_alpha_weights_text(j, brief = TRUE), format(signif(100 * j$alpha, 3)), a_percent(j$power)))
    })
  if (is_bayes_test(spec)) body <- gsub("not chosen by a power analysis", "not chosen by a Bayes factor design analysis", body, fixed = TRUE)
  if (is_meta(spec)) body <- meta_units(body)
  if (is_dyadic(spec)) body <- dyad_units(body)
  if (identical(spec$template, "its")) body <- its_units(body, spec)
  if (identical(spec$goal$unit, "items")) body <- items_units(body, spec)
  if (identical(spec$goal$unit, "observations")) body <- observation_units(body, spec)
  p <- result$provenance
  paste(c(body, planning_warning_notes(spec, result), sprintf("The calculation was made with %s and the R package %s (version %s) and can be reproduced from the saved plan.", powerkit_cited(p$packages[["powerkit"]]),
    p$backend, p$packages[[p$backend]])), collapse = " ")
}

# The simulated data set: a CSV of one sample of the planned size, drawn
# from the population entered, for writing the analysis code (the engine's
# simulated_data()). The note says what it is for, and what it is not.
simulated_data_ui <- function(spec, result) {
  n <- simulated_data_n_for(spec, result)
  available <- !is.na(n) && isTRUE(tryCatch(engine_function("simulated_data_available")(spec), error = function(e) FALSE))
  if (!available) {
    return(p(class = "small simulated-data-unavailable", "A simulated data set isn't available for this design yet."))
  }
  # One line visible, the rest a click away (design review D-24).
  div(class = "simulated-data",
    download_button("download_simulated_data", sprintf("Simulated data set (CSV, n = %s)", format(n)), class = "btn btn-outline-secondary"),
    p(class = "small simulated-data-note", tags$strong("Simulated, not real data. "),
      "A made-up data set of the planned size, for writing your analysis code before the real data arrive."),
    tags$details(class = "result-more simulated-data-more small",
      tags$summary("More about the simulated data"),
      p("Drawn from the population you entered, so it tells you nothing about your effect. Use it in R, SPSS, JASP, jamovi or Python. Every row says SIMULATED_NOT_REAL_DATA in its first column, and the R script builds the same data set.",
        # A choice the data set makes that the plan leaves open (the engine's
        # simulated_data_note()).
        tryCatch(engine_function("simulated_data_note")(spec), error = function(e) NULL))))
}

# The n the simulated data set uses: the required n for a sample-size
# goal, the n of a precision plan, otherwise the n entered.
simulated_data_n_for <- function(spec, result) {
  n <- if (identical(result$goal_type, "sample_size")) {
    result$n_required$n
  } else if (identical(result$goal_type, "precision")) {
    result$precision$n
  } else {
    spec$goal$n
  }
  if (is.numeric(n) && length(n) == 1 && !is.na(n)) n else NA_real_
}

writeup_ui <- function(text) {
  if (is.null(text)) return(NULL)
  # The short version is open; the longer ones are a click away, so the
  # card stays short.
  copy <- function(id) tagList(
    tags$button(type = "button", class = "btn btn-sm btn-outline-primary writeup-copy",
      onclick = sprintf("pkCopyText(document.getElementById('%s').value, this.parentNode.querySelector('.writeup-copied'))", id), "Copy"),
    tags$span(class = "writeup-copied small visually-hidden", role = "status"))
  div(class = "result-writeup",
    p(class = "small", "A methods paragraph from your answers, to edit and copy."),
    div(class = "writeup-head", tags$label(`for` = "writeup_short", "Short version (for the paper)"), copy("writeup_short")),
    tags$textarea(id = "writeup_short", class = "form-control writeup", rows = 6, text[["short"]]),
    tags$details(class = "result-more",
      tags$summary("Full version (for a supplement or preregistration)"),
      div(class = "writeup-head", tags$label(`for` = "writeup_full", class = "visually-hidden", "Full version (for a supplement or preregistration)"), copy("writeup_full")),
      tags$textarea(id = "writeup_full", class = "form-control writeup", rows = 10, text[["full"]])),
    if (!is.na(text["ethics"])) tags$details(class = "result-more",
      tags$summary("Plain-words version (for an ethics application)"),
      p(class = "small", "Why this many participants, for a panel that may not know statistics. It describes the plan, not whether the study is ethical."),
      div(class = "writeup-head", tags$label(`for` = "writeup_ethics", class = "visually-hidden", "Plain-words version (for an ethics application)"), copy("writeup_ethics")),
      tags$textarea(id = "writeup_ethics", class = "form-control writeup", rows = 7, text[["ethics"]])))
}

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
    kappa = sprintf("kappa (the raters' agreement on %s)", v$Y$label))
}

precision_interval_name <- function(spec) {
  level <- sprintf("%s%%", format(100 * (1 - spec$target_test$alpha)))
  kind <- switch(spec$template,
    proportion = switch(spec$target_test$method, wilson = "Wilson", agresti_coull = "Agresti-Coull", exact = "exact (Clopper-Pearson)", wald = "Wald"),
    correlation = if (identical(spec$target_test$method, "pearson")) "Fisher's z" else NULL,
    odds_ratio = switch(spec$target_test$method, indip_smooth = "independence-smoothed logit", gart = "Gart's logit", woolf = "Woolf's logit"),
    risk_difference = switch(spec$target_test$method, newcombe = "Newcombe hybrid score", mn = "Miettinen-Nurminen", ac = "Agresti-Caffo", wald = "Wald"),
    mean_difference = "t", regression_coefficient = "t", mean = "t", paired_mean_difference = "t", icc = NULL, kappa = NULL,
    "noncentral t")
  if (is.null(kind)) sprintf("%s confidence interval", level) else sprintf("%s %s confidence interval", level, kind)
}

precision_number <- function(x) format(round(x, 3), nsmall = 2)

precision_people <- function(spec, n) {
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
      pr$effect_name, format(pr$effect), interval, precision_number(pr$lower), precision_number(pr$upper), precision_number(pr$width))
  }
  how <- sprintf("Calculated by formula with %s (%s()), which Powerkit called with your answers.", result$provenance$backend, pr$function_used)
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
  c(headline = headline, reading = reading, detail = paste(expected, how))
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
  basis <- sprintf("The expected value (%s = %s) was based on %s: %s.", pr$effect_name, format(pr$effect),
    writeup_source[[values$just_type %||% "smallest_effect_of_interest"]] %||% "our reasoning", writeup_quote(values$just_source))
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
  software <- sprintf("The calculation used the R package %s (version %s; %s()), set up by %s in %s.",
    p$backend, p$packages[[p$backend]], pr$function_used, powerkit_cited(p$packages[["powerkit"]]), p$r_version)
  short <- paste(c(aim, basis, recruit_line, software), collapse = " ")
  full <- paste(c(short,
    if (length(departures)) paste("Where these methods differ from common defaults:", paste(unname(departures), collapse = " ")),
    sprintf("The Powerkit specification's hash is %s.", p$spec_hash)), collapse = "\n\n")
  ethics <- paste(c(
    sprintf("We plan to include %s.", precision_people(spec, pr$n)), recruit_line,
    "This number comes from planning how precisely the study can estimate the result, not from a power analysis.",
    sprintf("With this many, the range of plausible values the study reports (its %s) is expected to be about %s wide, which we judged narrow enough to be informative. Fewer people would give a wider, less informative range.",
      interval, precision_number(pr$width)),
    basis,
    sprintf("The calculation was made with %s and the R package %s (version %s) and can be reproduced from the saved plan.", powerkit_cited(p$packages[["powerkit"]]), p$backend, p$packages[[p$backend]])
  ), collapse = " ")
  c(short = short, full = full, ethics = ethics)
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
    sprintf("Expected %s = %s", pr$effect_name, format(pr$effect)),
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
  departures <- departures_for(forms, ep_id, spec)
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
      p(class = "result-credit",
        "Calculated by the R package ", tags$strong(p_$backend), sprintf(" (version %s), with %s(). ", p_$packages[[p_$backend]], p_$backend_function),
        "Powerkit checked the values it passes to the package. Cite the package: see Citations above."),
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

# What a Bayes factor would add (5 November 2026) ---------------------------

# The card offering it: on a p-value plan of a design whose Bayes factor
# version is calculated exactly. The numbers come from the engine
# (bayes_companion()) when asked for, as they take a few seconds.
bayes_companion_templates <- c("one_sample_t", "paired_t", "independent_t", "correlation", "one_proportion", "two_proportions", "oneway_between")

bayes_companion_applies <- function(tree, ep_id, spec, result) {
  ep_id %in% names(tree$bayes_designs) && spec$template %in% bayes_companion_templates && !is_bayes_test(spec) &&
    result$goal_type %in% c("sample_size", "power") && is.null(spec$effect_justification$safeguard) &&
    (spec$target_test$method %in% c("t_test", "student_t", "welch_t", "pearson", "exact_binomial", "binom_test", "z_test", "fisher_exact", "anova_f") ||
      identical(spec$template, "one_proportion") && identical(spec$target_test$method, "z_test_corrected"))
}

bayes_companion_card_ui <- function(tree, ep_id, spec, result) {
  if (!bayes_companion_applies(tree, ep_id, spec, result)) return(NULL)
  div(class = "result-card result-bayes", id = "result-bayes",
    h4(class = "h5", "Planning to interpret a non-significant result?"),
    p("A non-significant result doesn't show there is no effect. An equivalence test (its own analysis in Powerkit) or a Bayes factor can answer that question, and either can need more people than this plan."),
    actionButton("bayes_companion_show", "See what a Bayes factor would add to this plan", class = "btn btn-outline-primary",
      onclick = "this.hidden = true;"),
    uiOutput("bayes_companion"))
}

bayes_companion_n <- function(spec, result) {
  if (identical(result$goal_type, "sample_size")) result$n_required$n else spec$goal$n
}

bayes_companion_test_words <- function(spec, comp) {
  switch(spec$template,
    one_sample_t = , paired_t = , independent_t = sprintf("the Bayes factor t-test (a Cauchy prior with scale %s on the effect size)", format(signif(comp$priors$prior_scale, 3))),
    correlation = "the Bayes factor test of the correlation (a stretched beta prior of width 1, every correlation equally likely beforehand)",
    oneway_between = sprintf("the Bayes factor ANOVA (a Cauchy prior with r scale %s on the group effects)", format(comp$priors$prior_scale %||% 0.5)),
    one_proportion = "the Bayes factor binomial test (a uniform Beta(1, 1) prior)",
    two_proportions = "the contingency table Bayes factor (prior concentration 1, every proportion equally likely beforehand)",
    "the Bayes factor test (its default prior)")
}

bayes_companion_ui <- function(spec, result, comp, writeup = NULL) {
  if (is.null(comp)) return(NULL)
  if (!isTRUE(comp$available)) return(p(class = "result-bayes-unavailable mt-3", comp$reason))
  units <- n_unit(spec) %||% "participants"
  o <- comp$outcomes
  cell <- function(k, col) percent(o[[col]][o$threshold == k])
  ks <- o$threshold
  table <- tags$table(class = "table table-sm result-bayes-table",
    tags$thead(tags$tr(tags$th(scope = "col", "If you analysed it with a Bayes factor"),
      lapply(ks, function(k) tags$th(scope = "col", sprintf("Bayes factor of at least %s", format(k)))))),
    tags$tbody(
      tags$tr(tags$th(scope = "row", "Evidence for the effect, if it is as you planned"), lapply(ks, function(k) tags$td(cell(k, "for_effect")))),
      tags$tr(tags$th(scope = "row", "Evidence that there is no effect, if there is none"), lapply(ks, function(k) tags$td(cell(k, "for_null")))),
      tags$tr(tags$th(scope = "row", "Misleading evidence for an effect, if there is none"), lapply(ks, function(k) tags$td(cell(k, "misleading"))))))
  target <- spec$goal$power
  both <- comp$n_for_both
  both_line <- if (!is.null(both) && all(!is.na(both$n_bayes))) {
    parts <- vapply(seq_len(nrow(both)), function(i) sprintf("%s %s for a Bayes factor of %s", whole(both$n_bayes[i]), units, format(both$threshold[i])), "")
    p(class = "result-bayes-both", tags$strong("Planning for both: "),
      sprintf("for the Bayes factor to have the same %s chance of evidence for the effect, the study needs %s. ", percent(target), paste(parts, collapse = ", or ")),
      if (all(both$n_both == comp$n)) sprintf("Your %s %s already gives both.", whole(comp$n), units)
      else sprintf("Planning for the p-value and a Bayes factor of %s together needs %s %s (%s for a Bayes factor of %s).",
        format(both$threshold[1]), whole(both$n_both[1]), units, whole(both$n_both[nrow(both)]), format(both$threshold[nrow(both)])))
  }
  agree <- comp$agreement
  agree_line <- if (!is.null(agree)) {
    k <- agree$threshold[1]
    a <- agree[agree$threshold == k, ]
    pr <- function(truth, sig, bayes) percent(sum(a$probability[a$truth == truth & a$p_significant %in% sig & a$bayes %in% bayes]))
    tagList(
      h5(class = "h6 mt-3", sprintf("How often the two would agree (Bayes factor of %s)", format(k))),
      tags$ul(class = "result-bayes-agree",
        tags$li(sprintf("If the effect is as you planned: both find it %s of the time; only the p-value %s; only the Bayes factor %s; neither %s.",
          pr("effect", TRUE, "effect"), pr("effect", TRUE, c("neither", "null")), pr("effect", FALSE, "effect"), pr("effect", FALSE, c("neither", "null")))),
        tags$li(sprintf("If there is no effect: the p-value is significant %s of the time, as its alpha allows; the Bayes factor favours no effect by at least %s to 1 %s of the time, and favours an effect by that much (misleading evidence) %s.",
          pr("none", TRUE, c("effect", "neither", "null")), format(k), pr("none", c(TRUE, FALSE), "null"), pr("none", c(TRUE, FALSE), "effect")))))
  }
  div(class = "result-bayes-body mt-3",
    p(sprintf("With %s %s, analysing the same data with %s would give:", whole(comp$n), units, bayes_companion_test_words(spec, comp))),
    table,
    if (any(o$for_null == 0)) p(class = "small", sprintf("A study of %s %s can't reach a Bayes factor of %s for no effect, however the data fall: it needs more people for that.",
      whole(comp$n), units, format(max(o$threshold[o$for_null == 0])))),
    both_line,
    agree_line,
    p(class = "result-bayes-advice", tags$strong("Reporting both: "),
      "say before collecting data which test is your main one, and what you will conclude if they disagree. Choosing afterwards the one that reads better is a form of p-hacking."),
    bayes_companion_wording_ui(spec, comp, writeup),
    actionButton("bayes_companion_switch", "Plan with the Bayes factor test instead", class = "btn btn-link"))
}

# Wording for a plan that reports both, with the p-value test named as the
# main one (the usual order when the sample size was planned for it).
bayes_companion_wording_ui <- function(spec, comp, writeup = NULL) {
  both <- comp$n_for_both
  k <- comp$thresholds[1]
  n <- if (!is.null(both) && !is.na(both$n_both[1])) both$n_both[1] else comp$n
  units <- n_unit(spec) %||% "participants"
  target <- spec$goal$power
  chance <- if (!is.null(both) && !is.na(both$n_both[1])) sprintf(
    "With %s %s, the %s has at least %s power and the Bayes factor at least %s chance of reaching %s, if the effect is as planned.",
    whole(n), units, companion_freq_name(spec), percent(target), with_article(percent(target)), format(k)) else sprintf(
    "With %s %s, the Bayes factor has %s chance of reaching %s if the effect is as planned.",
    whole(n), units, with_article(percent(comp$outcomes$for_effect[comp$outcomes$threshold == k])), format(k))
  text <- paste(
    sprintf("The main analysis is %s %s at alpha = %s.", companion_side(spec), companion_freq_name(spec), alpha_text(spec$target_test$alpha %||% 0.05)),
    sprintf("As a secondary analysis we will report the Bayes factor (BF10) from %s, treating a BF10 of at least %s as evidence for the effect and of at most 1/%s as evidence that there is none.",
      bayes_companion_test_words(spec, comp), format(k), format(k)),
    "If the two disagree, we will report both and base our conclusion on the main analysis.",
    chance)
  if (!is.null(writeup)) return(bayes_companion_writeup_ui(writeup))
  tagList(
    h5(class = "h6 mt-3", "Wording for your plan"),
    tags$p(class = "result-bayes-wording", text))
}

# The write-up for a plan that reports both (the p-value test as the main
# analysis, the Bayes factor as the secondary one): the card's own methods
# paragraph, then the Bayes factor's, in the same style
# (Schonbrodt & Wagenmakers, 2018, for the design analysis).
bayes_companion_writeup <- function(form, spec, result, fields, values, comp) {
  if (is.null(comp) || !isTRUE(comp$available)) return(NULL)
  base <- writeup_text(form, spec, result, fields, values)
  if (is.null(base)) return(NULL)
  units <- n_unit(spec) %||% "participants"
  k <- comp$thresholds[1]
  o <- comp$outcomes[comp$outcomes$threshold == k, ]
  freq <- companion_freq_name(spec)
  both <- comp$n_for_both
  both_n <- if (!is.null(both) && !is.na(both$n_both[1])) both$n_both[1]
  target <- spec$goal$power
  agree <- comp$agreement
  agree_line <- if (!is.null(agree)) {
    a <- agree[agree$threshold == k & agree$truth == "effect", ]
    sprintf("If the effect is as planned, both analyses find it %s of the time.", percent(sum(a$probability[a$p_significant & a$bayes == "effect"])))
  }
  bayes <- c(
    sprintf(paste("As a secondary analysis, the Bayes factor (BF10) will be computed with %s, treating a BF10 of at least %s as",
      "evidence for the effect and a BF10 of at most 1/%s as evidence for its absence."), bayes_companion_test_words(spec, comp), format(k), format(k)),
    sprintf("The main analysis is %s %s: if the two disagree, both will be reported and the conclusion will rest on the main analysis, as set out before data collection.",
      companion_side(spec), freq),
    sprintf(paste("A Bayes factor design analysis (Sch\u00f6nbrodt & Wagenmakers, 2018) at %s %s, with the planned effect as a point design prior, gives a",
      "probability of %s of evidence for the effect (BF10 of at least %s); if there were no effect, the probability of evidence for its absence",
      "(BF10 of at most 1/%s) is %s, and of misleading evidence for an effect %s."), whole(comp$n), units, percent(o$for_effect), format(k), format(k), percent(o$for_null), percent(o$misleading)),
    agree_line,
    if (!is.null(both_n) && !is.null(target)) {
      if (both_n == comp$n) sprintf("This sample size also gives the Bayes factor at least %s probability of evidence for the effect.", with_article(percent(target)))
      else sprintf("For the Bayes factor to have the same %s probability of evidence for the effect as well, the study needs %s %s in total.",
        percent(target), whole(both_n), units)
    },
    sprintf("The Bayes factor probabilities were calculated with the R package %s (version %s), through powerkit's bayes_companion().",
      comp$package$name, comp$package$version))
  ethics <- c(
    sprintf(paste("We will also analyse the data with a Bayes factor, which can show evidence that there is no effect as well as evidence for one.",
      "With %s %s, if the effect is as we expect, the chance of evidence for it (a Bayes factor of at least %s) is %s; if there is no effect,",
      "the chance of evidence that there is none is %s. If the two analyses disagree, we will report both and our conclusion will rest on the main one."),
      whole(comp$n), units, format(k), percent(o$for_effect), percent(o$for_null)),
    if (!is.null(both_n) && both_n > comp$n && !is.null(target)) sprintf("For the Bayes factor to have the same %s chance, the study would need %s %s.", percent(target), whole(both_n), units))
  out <- c(short = paste(c(base[["short"]], bayes), collapse = " "),
    full = paste(c(base[["full"]], paste(bayes, collapse = " ")), collapse = "\n\n"),
    ethics = if (is.na(base[["ethics"]])) NA_character_ else paste(c(base[["ethics"]], ethics), collapse = " "))
  out
}

bayes_companion_writeup_ui <- function(text) {
  copy <- function(id) tagList(
    tags$button(type = "button", class = "btn btn-sm btn-outline-primary writeup-copy",
      onclick = sprintf("pkCopyText(document.getElementById('%s').value, this.parentNode.querySelector('.writeup-copied'))", id), "Copy"),
    tags$span(class = "writeup-copied small visually-hidden", role = "status"))
  div(class = "result-writeup result-bayes-writeup mt-3",
    h5(class = "h6", "Write-up for both"),
    p(class = "small", "The methods paragraph with the Bayes factor added as a secondary analysis. Use it instead of the one under \u201cWrite it up\u201d if you will report both."),
    div(class = "writeup-head", tags$label(`for` = "writeup_both_short", "Short version (for the paper)"), copy("writeup_both_short")),
    tags$textarea(id = "writeup_both_short", class = "form-control writeup", rows = 8, text[["short"]]),
    tags$details(class = "result-more",
      tags$summary("Full version (for a supplement or preregistration)"),
      div(class = "writeup-head", tags$label(`for` = "writeup_both_full", class = "visually-hidden", "Full version"), copy("writeup_both_full")),
      tags$textarea(id = "writeup_both_full", class = "form-control writeup", rows = 12, text[["full"]])),
    if (!is.na(text["ethics"])) tags$details(class = "result-more",
      tags$summary("Plain-words version (for an ethics application)"),
      div(class = "writeup-head", tags$label(`for` = "writeup_both_ethics", class = "visually-hidden", "Plain-words version"), copy("writeup_both_ethics")),
      tags$textarea(id = "writeup_both_ethics", class = "form-control writeup", rows = 8, text[["ethics"]])))
}

# The p-value test's name and sides, for the plan's wording.
companion_freq_name <- function(spec) {
  m <- spec$target_test$method
  switch(spec$template,
    one_sample_t = "one-sample t-test", paired_t = "paired t-test",
    independent_t = if (identical(m, "welch_t")) "Welch's t-test" else "Student's t-test",
    correlation = "test of Pearson's correlation", one_proportion = if (isTRUE(m %in% c("z_test", "z_test_corrected"))) "z test of one proportion" else "exact binomial test",
    two_proportions = if (identical(m, "fisher_exact")) "Fisher's exact test" else "z test of the two proportions",
    oneway_between = "one-way ANOVA (F test)", "test")
}

companion_side <- function(spec) {
  if (identical(spec$template, "oneway_between")) return("a")
  switch(spec$target_test$alternative %||% "two_sided", two_sided = "a two-sided", greater = "a one-sided (effect positive)", less = "a one-sided (effect negative)")
}

# "an 80%", "a 75%": the article a percentage takes when read aloud.
with_article <- function(pct) paste(if (grepl("^(8[0-9]?|11|18)%", pct)) "an" else "a", pct)

# Does the prior matter? The plan's chances under its own analysis prior
# and BayesFactor's three named widths of the default prior (bayes_robustness()),
# at the same sample size.
bayes_robustness_ui <- function(spec, rob) {
  if (is.null(rob) || !nrow(rob)) return(NULL)
  k <- format(spec$target_test$evidence_threshold %||% 10)
  tagList(
    h5(class = "h6", "Does the prior matter?"),
    p(class = "small", sprintf("The same study analysed with other widths of the analysis prior%s. A wider prior expects larger effects: it finds small ones less often, and shows that there is no effect more easily. If the plan only works for one prior, say why that prior is right in your plan.",
      if (isTRUE((spec$target_test$prior_location %||% 0) != 0 || (spec$target_test$prior_df %||% 1) != 1)) " (the other rows are the default prior, centred on 0)" else "")),
    tags$table(class = "table table-sm result-robustness",
      tags$thead(tags$tr(tags$th(scope = "col", "Analysis prior"), tags$th(scope = "col", "Scale"),
        tags$th(scope = "col", sprintf("BF10 of at least %s, if the effect is as planned", k)),
        tags$th(scope = "col", sprintf("BF01 of at least %s, if there is no effect", k)))),
      tags$tbody(lapply(seq_len(nrow(rob)), function(i) tags$tr(
        tags$th(scope = "row", rob$prior[i]), tags$td(format(signif(rob$scale[i], 3))),
        tags$td(percent(rob$for_effect[i])), tags$td(percent(rob$for_null[i])))))))
}

# Not sure of the effect? (the project review of 7 November 2026): for a
# Bayes factor t-test planned for exactly one effect, the same study
# averaged over true effects spread around it (a normal design prior with
# the SD the user gives), as Labs' Bayesian planning shows. The numbers are
# the engine's run_spec() with population.effect_sd set, worked out on
# request; the plan itself doesn't change.
bayes_uncertain_ui <- function(spec, result) {
  if (!is_bayes_test(spec) || !spec$template %in% c("one_sample_t", "paired_t", "independent_t") ||
      !result$goal_type %in% c("sample_size", "power") || bayes_design_sd(spec) > 0) return(NULL)
  effect <- if (identical(spec$template, "paired_t")) spec$population$dz else spec$population$d
  if (is.null(effect)) return(NULL)
  tagList(
    h5(class = "h6", "Not sure of the effect?"),
    p(class = "small", sprintf(paste(
      "This plan assumes the effect is exactly %s. If you are unsure, say how unsure as an SD, and Powerkit averages over",
      "true effects spread around it (a normal design prior): the chance of evidence at the threshold given what you believe now",
      "(O'Hagan, Stevens and Campbell, 2005, call it assurance). Choose an SD you could defend; Powerkit won't suggest one.",
      "Nothing here changes the plan: to plan with it, enter the SD under Settings and check your answers again."), format(effect))),
    div(class = "d-flex flex-wrap align-items-end gap-2",
      numericInput("bayes_uncertain_sd", "How unsure you are about the effect, as an SD", value = NA, min = 0, max = 5, step = 0.05, width = "16rem"),
      actionButton("bayes_uncertain_run", "Show the average chance", class = "btn btn-outline-primary mb-3")),
    uiOutput("bayes_uncertain_result"))
}

# The answer, in words: the chance at the plan's n, and the n for the
# plan's target, both averaged over the design prior.
bayes_uncertain_words <- function(spec, sd, at_n, needed) {
  unit <- if (identical(spec$template, "independent_t")) "people in total" else if (identical(spec$template, "paired_t")) "pairs" else "people"
  effect <- if (identical(spec$template, "paired_t")) spec$population$dz else spec$population$d
  c(sprintf("If the true effect is about %s give or take %s, a study of %s %s has %s chance of evidence at the threshold for it (BF10 of at least %s), averaged over that uncertainty.",
      format(effect), format(sd), whole(n_analysed(at_n)), unit, a_percent(at_n$curve$power[1]), format(spec$target_test$evidence_threshold %||% 10)),
    if (!is.null(needed)) {
      n <- needed$n_required$n
      if (is.null(n) || is.na(n)) sprintf("No sample size up to powerkit's limit reaches %s on average: with this much uncertainty, part of the plausible effects are too small to give evidence at the threshold.", percent(spec$goal$power))
      else sprintf("For %s on average, you would need %s %s.", percent(spec$goal$power), whole(n), unit)
    })
}

# Check as you go? (5 November 2026): the same Bayes factor t-test plan as
# a sequential design, with the planned sample size as the largest
# (Schonbrodt and Wagenmakers's design with a maximum N). The numbers are
# the engine's bayes_sequential(), the Labs tool's, worked out on request.
bayes_sequential_card_ui <- function(spec, result) {
  if (!is_bayes_test(spec) || !spec$template %in% c("one_sample_t", "paired_t", "independent_t") ||
      !result$goal_type %in% c("sample_size", "power")) return(NULL)
  # bayes_sequential() takes the default prior only (a Cauchy centred on 0).
  if (!isTRUE((spec$target_test$prior_location %||% 0) == 0 && (spec$target_test$prior_df %||% 1) == 1)) return(NULL)
  n <- bayes_companion_n(spec, result)
  per <- bayes_sequential_unit_n(spec, n)
  k <- spec$target_test$evidence_threshold %||% 10
  unit <- if (identical(spec$template, "independent_t")) " in each group" else ""
  div(class = "result-card result-sequential", id = "result-sequential",
    h4(class = "h5", "Check as you go?"),
    p(sprintf("A Bayes factor can be checked as the data come in: stop as soon as the evidence is strong either way, or at %s%s at most, the sample size of this plan. If the effect is as you planned, most studies then stop well before the maximum; with no effect, many run longer. Decide every setting below before collecting data, and report them.", whole(per), unit)),
    div(class = "row g-2",
      div(class = "col-sm-4", numericInput("seq_n_min", sprintf("First look, after this many%s", unit), value = min(20, max(3, floor(per / 4))), min = 3, max = per, step = 1, width = "100%")),
      div(class = "col-sm-4", numericInput("seq_step", sprintf("Then look again after every%s", if (nzchar(unit)) " (in each group)" else ""), value = 1, min = 1, max = per, step = 1, width = "100%")),
      div(class = "col-sm-4", selectInput("seq_threshold_null", "Stop for no effect at a BF01 of at least",
        choices = unique(as.character(c(3, 6, 10, 30, k))), selected = as.character(k), selectize = FALSE, width = "100%"))),
    actionButton("seq_run", "Work out the sequential design", class = "btn btn-outline-primary"),
    uiOutput("seq_result"))
}

# The sample size bayes_sequential() counts in: each group for two groups.
bayes_sequential_unit_n <- function(spec, n) if (identical(spec$template, "independent_t")) n %/% 2 else n

bayes_sequential_args <- function(spec, n, n_min, step, threshold_null) {
  list(
    n_min = n_min, n_max = bayes_sequential_unit_n(spec, n), step = step,
    type = switch(spec$template, one_sample_t = "one.sample", paired_t = "paired", independent_t = "two.sample"),
    effect = if (identical(spec$template, "paired_t")) spec$population$dz else spec$population$d,
    effect_sd = spec$population$effect_sd %||% 0,
    prior_scale = spec$target_test$prior_scale %||% (1 / sqrt(2)),
    threshold = spec$target_test$evidence_threshold %||% 10, threshold_null = threshold_null,
    alternative = switch(spec$target_test$alternative %||% "two_sided", two_sided = "two.sided", greater = "greater", less = "less"),
    nsim = 2000, seed = spec$options$seed %||% 1L)
}

# Latent profiles: the chance of finding the right number, in words
# (no significance test, so no power to detect an effect).
lpa_sentences <- function(spec, result) {
  k <- as.integer(spec$population$profiles)
  found <- sprintf("the BIC chooses the right number of profiles (%d, among models with 1 to %d)", k, k + 1L)
  outcome <- sprintf("find the %d profiles", k)
  if (identical(result$goal_type, "sample_size")) {
    est <- result$n_required
    c(headline = sprintf("You need %s people for %s chance that %s.", whole(est$n), a_percent(spec$goal$power), found),
      detail = sprintf("This N comes from simulation (%s replications per sample size); the 95%% interval for the required N is %s to %s.",
        whole(result$provenance$nrep), whole(est$lower), whole(est$upper)),
      reading = plain_reading(spec$goal$power, outcome = outcome,
        if_not = "If the profiles are closer together or one of them is small, fewer would.",
        condition = "the profiles are as you entered"))
  } else {
    row <- result$curve[1, ]
    c(headline = sprintf("With %s people, there is %s chance that %s.", whole(row$n), a_percent(row$power), found),
      detail = sprintf("Estimated by simulation from %s replications (Monte Carlo standard error %.1f percentage points).",
        whole(result$provenance$nrep), 100 * row$mcse),
      reading = plain_reading(row$power, outcome = outcome,
        if_not = "If the profiles are closer together or one of them is small, fewer would.",
        condition = "the profiles are as you entered"))
  }
}

# Exploratory factor analysis: the chance of recovering every factor's
# loadings, in words.
efa_sentences <- function(spec, result) {
  k <- as.integer(spec$population$factors)
  found <- sprintf("%s loadings are recovered (Tucker's congruence of at least %s with the true ones)",
    if (k == 1) "the factor's" else sprintf("all %d factors'", k), format(spec$target_test$congruence %||% 0.95))
  outcome <- if (k == 1) "recover the factor" else sprintf("recover all %d factors", k)
  if_not <- "If the loadings are weaker or the factors have fewer items, fewer would."
  condition <- "the factors are as you entered"
  if (identical(result$goal_type, "sample_size")) {
    est <- result$n_required
    c(headline = sprintf("You need %s people for %s chance that %s.", whole(est$n), a_percent(spec$goal$power), found),
      detail = sprintf("This N comes from simulation (%s replications per sample size); the 95%% interval for the required N is %s to %s.",
        whole(result$provenance$nrep), whole(est$lower), whole(est$upper)),
      reading = plain_reading(spec$goal$power, outcome = outcome, if_not = if_not, condition = condition))
  } else {
    row <- result$curve[1, ]
    c(headline = sprintf("With %s people, there is %s chance that %s.", whole(row$n), a_percent(row$power), found),
      detail = sprintf("Estimated by simulation from %s replications (Monte Carlo standard error %.1f percentage points).",
        whole(result$provenance$nrep), 100 * row$mcse),
      reading = plain_reading(row$power, outcome = outcome, if_not = if_not, condition = condition))
  }
}

# A factorial ANOVA's target effect in words, with the factors' own names
# where the researcher gave them ("the three-way interaction of Vignettes,
# Role and Message"), for the methods paragraph.
anova_effect_words <- function(spec) {
  e <- as.character(spec$target_test$effect %||% "")
  lab <- function(k) {
    l <- spec$variables[[k]]$label
    if (is.character(l) && length(l) == 1 && nzchar(trimws(l))) trimws(l)
    else c(A = "the first factor", B = "the second factor", C = "the third factor")[[k]]
  }
  and_list <- function(x) if (length(x) <= 2) paste(x, collapse = " and ") else paste0(paste(x[-length(x)], collapse = ", "), " and ", x[length(x)])
  if (identical(e, "interaction")) return(sprintf("the interaction of %s", and_list(c(lab("A"), lab("B")))))
  if (grepl("^main_effect_[ABC]$", e)) return(sprintf("the main effect of %s", lab(sub("^main_effect_", "", e))))
  if (grepl("^interaction_[ABC]{2,3}$", e)) {
    k <- strsplit(sub("^interaction_", "", e), "")[[1]]
    return(sprintf("the %sinteraction of %s", if (length(k) == 3) "three-way " else "", and_list(vapply(k, lab, ""))))
  }
  gsub("_", " ", e)
}
