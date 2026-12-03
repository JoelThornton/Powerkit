#' Power under a multiple-testing correction, for several outcomes of one randomised comparison
#'
#' When a claim rests on several tests corrected as a group, powerkit's
#' cards plan each test at the strictest level its correction gives one
#' test (Bonferroni's alpha / k). That is exact for Bonferroni's method but
#' only a lower bound for the stepwise methods (Holm's, Hochberg's and
#' Benjamini and Hochberg's, 1995), which test every p-value after the
#' smallest at a less strict level, so they can need fewer people when
#' several of the effects are real. How many fewer depends on how many of
#' the tests have a real effect and how strongly the tests are correlated,
#' which no formula covers, so the tests are simulated together.
#'
#' This calculates it with PUMP (Hunter, Miratrix and Porter, 2024), which
#' simulates the correlated test statistics of several outcomes of one
#' randomised comparison and applies the correction to them, for the designs
#' [joint_power()] covers: two independent groups (PUMP's design
#' `d1.1_m1c`, Student's pooled-variance t-test; a Welch card's equal-SD
#' effect gives practically the same power), a cluster-randomised trial
#' (`d2.2_m2rc`) or a multisite trial (`d2.1_m2fr`). Each test with a real
#' effect has the card's effect; the others have none.
#'
#' The power reported depends on the claim: under `"related"` (each real
#' effect is a separate claim, corrected as a group) it is the power of one
#' test with a real effect (PUMP's `D1indiv`); under `"any"` (any one
#' significant test supports the claim) it is the chance that at least one
#' test is significant (`min1`). The same calculation is made under
#' Bonferroni's method, so the saving the method gives is shown in one
#' simulation. PUMP has no Hochberg procedure: Hochberg's method rejects
#' every hypothesis Holm's does and possibly more (Hochberg, 1988), so it is
#' calculated as Holm's and reported as a lower bound (`lower_bound`).
#'
#' For a sample size, PUMP's `pump_sample()` searches for it; powerkit then
#' checks the power at that size with `tnum` simulated test statistics and
#' steps the size up until the target is reached, so the size reported
#' reaches the target in the check run.
#'
#' @param spec A design spec for one of the outcomes (an independent t-test,
#'   a cluster-randomised trial or a multisite trial). Its goal gives the
#'   target power (`sample_size`) or the sample size (`power`).
#' @param tests The number of tests in the corrected group (at least 2).
#' @param real How many of them have a real effect (between 1 and `tests`).
#' @param rho The correlation between the tests' statistics (for outcomes
#'   measured on the same people, about the correlation between the
#'   outcomes), from 0 to below 1.
#' @param method The correction: `"holm"`, `"hochberg"`, `"fdr"`
#'   (Benjamini and Hochberg's false discovery rate) or `"bonferroni"`.
#' @param claim `"related"` or `"any"` (see Details).
#' @param alpha The significance level for the whole group of tests, before
#'   correction (by default the spec's).
#' @param seed Seed for PUMP's simulated test statistics.
#' @param tnum Number of simulated test statistics for each power.
#'
#' @return A list: `method`, `claim`, `tests`, `real`, `rho`, `alpha`,
#'   `definition` (PUMP's power definition), `goal`, `corrected` and
#'   `bonferroni` (each a list of `n`, the total sample size, and `power`),
#'   `lower_bound` (TRUE for Hochberg's method), `design` (PUMP's design
#'   code) and `provenance`.
#' @export
#' @examples
#' if (requireNamespace("PUMP", quietly = TRUE)) {
#'   spec <- read_spec(system.file("specs", "independent_t.json", package = "powerkit"))
#'   spec$goal <- list(type = "power", n = 200)
#'   corrected_power(spec, tests = 4, real = 4, rho = 0.3, method = "holm", tnum = 2000)
#' }
corrected_power <- function(spec, tests, real = tests, rho, method = "holm", claim = "related",
                            alpha = NULL, seed = 1L, tnum = 10000L) {
  need_packages("PUMP")
  spec <- withCallingHandlers(validate_spec(spec), powerkit_spec_warning = function(w) invokeRestart("muffleWarning"))
  problem <- corrected_power_problem(spec)
  if (!is.null(problem)) abort_run(problem)
  whole_number <- function(x) is.numeric(x) && length(x) == 1 && !is.na(x) && abs(x - round(x)) < 1e-8
  if (!whole_number(tests) || tests < 2 || tests > 50) {
    abort_run("The number of tests should be a whole number from 2 to 50.")
  }
  if (!whole_number(real) || real < 1 || real > tests) {
    abort_run(sprintf("The number of tests with a real effect should be a whole number from 1 to %s.", round(tests)))
  }
  if (!is.numeric(rho) || length(rho) != 1 || is.na(rho) || rho < 0 || rho >= 1) {
    abort_run("The correlation between the tests should be a number from 0 to 0.99.")
  }
  if (!method %in% names(corrected_power_mtp)) {
    abort_run("The correction should be Holm's, Hochberg's, the false discovery rate (Benjamini and Hochberg's) or Bonferroni's.")
  }
  if (!claim %in% c("related", "any")) abort_run("The claim should be \"related\" or \"any\".")
  alpha <- alpha %||% spec$target_test$alpha
  if (!is.numeric(alpha) || length(alpha) != 1 || is.na(alpha) || alpha <= 0 || alpha >= 1) {
    abort_run("The significance level should be a number between 0 and 1.")
  }
  tests <- round(tests)
  real <- round(real)
  d <- spec$population$d
  alternative <- spec$target_test$alternative %||% "two_sided"
  two_tailed <- identical(alternative, "two_sided")
  if (!two_tailed && (if (identical(alternative, "less")) -d else d) <= 0) {
    abort_run("For a one-sided test, the effect should be in the tested direction.")
  }
  definition <- if (identical(claim, "any")) "min1" else "D1indiv"
  mtp <- corrected_power_mtp[[method]]
  base <- list(
    MDES = rep(max(abs(d), 1e-8), real), M = tests, numZero = tests - real,
    alpha = alpha, two.tailed = two_tailed, numCovar.1 = 0, R2.1 = 0, rho = rho
  )
  power_at <- function(n, procedures) {
    args <- pump_design_args(spec, n, c(base, list(MTP = procedures, tnum = tnum)))
    table <- as.data.frame(with_seed(seed, suppressMessages(suppressWarnings(do.call(PUMP::pump_power, args)))))
    column <- if (identical(definition, "min1")) "min1" else "D1indiv"
    stats::setNames(vapply(procedures, function(p) as.numeric(table[[column]][table$MTP == p]), numeric(1)), procedures)
  }
  procedures <- unique(c(mtp, "BF"))
  goal <- spec$goal
  if (identical(goal$type, "power")) {
    n <- goal$n
    powers <- power_at(n, procedures)
    found <- lapply(procedures, function(p) list(n = n, power = unname(powers[[p]])))
  } else {
    found <- lapply(procedures, function(p) corrected_power_n(spec, base, p, definition, goal$power, power_at, seed, tnum))
  }
  names(found) <- procedures
  design <- pump_design_args(spec, 1, list())$d_m
  list(
    method = method,
    claim = claim,
    tests = tests,
    real = real,
    rho = rho,
    alpha = alpha,
    definition = definition,
    goal = goal,
    corrected = found[[mtp]],
    bonferroni = found[["BF"]],
    lower_bound = identical(method, "hochberg"),
    design = design,
    provenance = list(
      backend = "PUMP",
      backend_function = if (identical(goal$type, "power")) "pump_power" else "pump_sample, then pump_power",
      procedure = mtp,
      spec_hash = spec_hash(spec),
      seed = seed,
      tnum = tnum,
      r_version = R.version.string,
      packages = as.list(package_versions(c("powerkit", "PUMP")))
    )
  )
}

# PUMP's multiple-testing procedures for powerkit's corrections. Hochberg's
# has none of its own and is calculated as Holm's (a lower bound).
corrected_power_mtp <- c(holm = "HO", hochberg = "HO", fdr = "BH", bonferroni = "BF")

# NULL when corrected_power() can calculate for this spec, otherwise why not.
corrected_power_problem <- function(spec) {
  key <- paste(spec$design, spec$template, sep = "/")
  if (!key %in% c("basic_test/independent_t", "cluster_trial/cluster_randomised", "cluster_trial/multisite")) {
    return("The correction's own power is calculated for several outcomes of one randomised comparison: two independent groups, a cluster-randomised trial or a multisite trial.")
  }
  if (identical(spec$template, "independent_t") &&
      !(spec$target_test$method %||% "student_t") %in% c("student_t", "welch_t")) {
    return("The correction's own power is calculated for a t-test of the two groups' means only, not for rank, Bayes factor or minimum-effect tests.")
  }
  if (!isTRUE(spec$population$metric %in% c("standardised", "raw"))) {
    return("The correction's own power needs the effect as a difference between the groups' means.")
  }
  if (identical(spec$design, "cluster_trial")) {
    if ((spec$population$cluster_size_sd %||% 0) > 0) return("The correction's own power is calculated for groups of equal size only.")
    if (identical(spec$template, "cluster_randomised") && has_baseline(spec)) {
      return("The correction's own power for a cluster-randomised trial is calculated without a baseline score for now.")
    }
  }
  NULL
}

# The total sample size at which `procedure` reaches `target` power: PUMP's
# pump_sample() search, then the power checked at that size with `tnum`
# simulated statistics and the size stepped up (by about 1%, or one group)
# until it reaches the target.
corrected_power_n <- function(spec, base, procedure, definition, target, power_at, seed, tnum) {
  cluster <- !identical(spec$template, "independent_t")
  size <- if (cluster) spec$population$cluster_size else 1
  args <- pump_design_args(spec, NULL, c(base, list(MTP = procedure)))
  args$nbar <- if (cluster) args$nbar
  args$J <- if (!cluster) 1
  args <- c(args, list(typesample = if (cluster) "J" else "nbar", target.power = target,
    power.definition = definition, tnum = min(tnum, 2000L)))
  found <- tryCatch(
    as.data.frame(with_seed(seed, suppressMessages(suppressWarnings(do.call(PUMP::pump_sample, args))))),
    error = function(e) NULL
  )
  units <- if (!is.null(found)) suppressWarnings(as.numeric(found$Sample.size[[1]])) else NA_real_
  if (is.na(units)) {
    abort_run("PUMP couldn't find a sample size for this correction. Try a larger effect or a lower target power.")
  }
  units <- max(ceiling(units), if (cluster) 4 else 4)
  if (!cluster && isTRUE(all.equal(allocation_ratio(spec), 1)) && units %% 2 == 1) units <- units + 1
  step <- function(u) if (cluster) 1 else max(if (isTRUE(all.equal(allocation_ratio(spec), 1))) 2 else 1, 2 * ceiling(0.005 * u))
  power <- power_at(units * size, procedure)[[procedure]]
  tries <- 0
  while (power < target && tries < 40) {
    units <- units + step(units)
    power <- power_at(units * size, procedure)[[procedure]]
    tries <- tries + 1
  }
  if (power < target) abort_run("PUMP couldn't find a sample size for this correction. Try a larger effect or a lower target power.")
  list(n = units * size, power = unname(power))
}
