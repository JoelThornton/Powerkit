#' Find the sample size for a target power by simulation
#'
#' Searches for the smallest total sample size whose power reaches `power`,
#' following the build guide (section 5): a coarse pass brackets the answer
#' with the backend's exact or analytic power if it has one (Superpower's
#' `ANOVA_exact()`, InteractionPoweR's `power_interaction_r2()`), or else
#' with short simulations of 100 replications; then simulations at several
#' sample sizes around it, each with `nrep` replications, refine it. (With
#' the exact method, [search_n_exact()] is used instead.)
#'
#' The simulated power values are smoothed with a probit regression of the
#' rejection counts on sqrt(n), fitted to the points within 20% of the
#' estimate (for roughly normal test statistics, power is close to
#' pnorm(a + b * sqrt(n))). The required n is the smallest valid n whose
#' fitted power reaches the target. Its 95% interval runs from the smallest
#' n whose upper confidence limit reaches the target to the smallest n whose
#' lower limit does.
#'
#' @param spec A validated spec.
#' @param backend The backend adapter from `route_spec()`.
#' @param power Target power.
#' @param nrep Replications per simulated sample size.
#' @param seed Base seed; each simulated sample size uses a seed derived
#'   from it.
#' @param cores Cores to spread replications over.
#' @param level Confidence level for the interval around the required n.
#'
#' @return A list with `n_required` (list of `n`, `lower`, `upper`, and
#'   `power`, `power_lower` and `power_upper`: the fitted curve's power at
#'   `n` and its interval),
#'   `curve` (data frame of `n`, `power` and `mcse` at each simulated n) and
#'   `simulations` (data frame of `n`, `seed`, `rejections`, `nrep` and
#'   `fitted`: whether the final probit curve was fitted to that n).
#' @keywords internal
search_n <- function(spec, backend, power, nrep, seed, cores = 1L, level = 0.95) {
  step <- backend$n_step
  n_min <- ceiling(minimum_n(spec) / step) * step
  n_start <- ceiling(max(n_min, backend$exact_min_n) / step) * step
  fast_power <- backend$bracket_power %||% backend$exact_power
  n_guess <- if (is.null(fast_power)) {
    # Very small samples can fail to fit; start the coarse pass at 20 (the
    # grid still widens down to n_min if the answer is lower).
    coarse_start <- max(n_start, step * ceiling(20 / step))
    bracket_n(coarse_power(backend, seed, cores), power, coarse_start, step, n_max = backend$n_max %||% 1e5, rel_tol = 0.1,
      cap_message = backend$n_max_message)
  } else {
    bracket_n(fast_power, power, n_start, step, n_max = backend$n_max %||% 1e5, cap_message = backend$n_max_message)
  }

  spacing <- step * max(1, round(0.05 * n_guess / step))
  grid <- pmax(n_min, n_guess + spacing * (-3:3))
  points <- data.frame(n = numeric(), seed = numeric(), rejections = numeric(), nrep = numeric(), attempted = numeric(), valid = numeric())
  simulate_at <- function(ns) {
    ns <- setdiff(unique(ns), points$n)
    for (n in ns) {
      n_seed <- offset_seed(seed, 10007 * nrow(points))
      sim <- backend$simulate(n, nrep, n_seed, cores)
      points[nrow(points) + 1, ] <<- c(n, n_seed, sim$rejections, sim$nrep,
        sim$attempted %||% sim$nrep, sim$valid %||% sim$nrep)
    }
  }
  simulate_at(grid)

  # Widen the grid if the interval runs off either end of it, by up to half
  # its edge value each time, so a poor first guess is still recovered.
  to_step <- function(n) pmax(n_min, step * round(n / step))
  for (attempt in 1:6) {
    estimate <- n_from_curve(points, power, step, level)
    high_edge <- is.na(estimate$upper)
    low_edge <- !is.na(estimate$lower) && estimate$lower <= min(points$n) &&
      min(points$n) > n_min
    if (!low_edge && !high_edge) {
      break
    }
    if (high_edge) simulate_at(to_step(max(points$n) * c(1.1, 1.25, 1.5)))
    if (low_edge) simulate_at(to_step(min(points$n) / c(1.1, 1.25, 1.5)))
  }
  # The smooth curve is trusted only near the target: re-centre a local grid
  # on the estimate if needed, and fit to the points within 20% of it.
  estimate <- n_from_curve(points, power, step, level)
  fitted_n <- points$n
  if (!is.na(estimate$n)) {
    near <- function() points[abs(points$n / estimate$n - 1) <= 0.2, ]
    if (nrow(near()) < 5) {
      simulate_at(to_step(estimate$n * (1 + 0.05 * (-3:3))))
    }
    local <- n_from_curve(near(), power, step, level)
    # With few replications the local fit's interval can run off the top
    # of the local grid even when the fit to every point placed it (a
    # Bland-Altman study at 200 replications did): add points above the
    # estimate, within the 20% window, and fit again.
    for (attempt in 1:2) {
      if (!is.na(local$upper) || is.na(local$n)) break
      simulate_at(to_step(estimate$n * c(1.05, 1.1, 1.15, 1.2)))
      local <- n_from_curve(near(), power, step, level)
    }
    fitted_n <- near()$n
    estimate <- local
  }
  if (is.na(estimate$upper)) {
    if (power > 0.99) {
      abort_run(sprintf("A target power of %s is too close to 100%% for a simulation to pin down the sample size. Choose a target of 0.99 or lower.", format(power)))
    }
    abort_run(unsettled_search_message(points$n, points$rejections / points$nrep, power, "sample size"))
  }

  points <- points[order(points$n), ]
  p <- points$rejections / points$nrep
  list(
    n_required = at_design_minimum(estimate, n_min),
    curve = data.frame(n = points$n, power = p, mcse = sqrt(p * (1 - p) / points$nrep)),
    simulations = simulation_record(
      points$n, points$seed, points$rejections, points$nrep, points$n %in% fitted_n,
      points$attempted, points$valid
    )
  )
}

# Why a simulated search found no answer, from what it simulated: power
# below the target everywhere (it may level off below it), or power that
# crosses the target too unevenly to place the answer. `x` holds the
# sample sizes simulated, or NULL when the values (an effect's scale)
# mean nothing to the person.
unsettled_search_message <- function(x, p, power, what) {
  pct <- function(v) sprintf("%.1f%%", 100 * v)
  steady <- "More replications ('options > nrep') or another seed would steady it."
  if (is.null(x)) {
    return(sprintf("The search for the smallest %s you could detect didn't settle on an answer: across the %ss it simulated, power ran from %s to %s against a target of %s. %s",
      what, what, pct(min(p)), pct(max(p)), pct(power), steady))
  }
  n <- function(v) format(v, big.mark = ",", scientific = FALSE)
  if (all(p < power)) {
    return(sprintf(paste(
      "The target power of %s wasn't reached at any %s simulated (%s to %s): the highest was %s, at %s.",
      "Power may level off below the target here; check the power at a given %s to see where it does."),
      pct(power), what, n(min(x)), n(max(x)), pct(max(p)), n(x[which.max(p)]), what))
  }
  sprintf(paste(
    "The simulated power crosses the target of %s between %s and %s, but too unevenly to place the %s:",
    "it ran from %s to %s. %s"),
    pct(power), n(min(x)), n(max(x)), what, pct(min(p)), pct(max(p)), steady)
}

# One row per simulated n: its seed, rejections and analysable
# replications, and whether the probit curve for the required n was fitted
# to it (NA unless the goal is a sample size). Kept in the provenance so
# that every simulated value can be reproduced (export_script()).
simulation_record <- function(n, seed, rejections, nrep, fitted = NA, attempted = nrep, valid = nrep) {
  data.frame(
    n = n, seed = as.integer(seed), rejections = rejections, nrep = nrep,
    fitted = fitted, attempted = attempted, valid = valid,
    failed = attempted - valid, successful = rejections,
    conditional_power = ifelse(valid > 0, rejections / valid, NA_real_),
    successful_study_probability = rejections / attempted,
    denominator = ifelse(valid == attempted, "all_valid", ifelse(nrep == valid, "valid", "attempted")),
    row.names = NULL
  )
}

# Power at n from a short simulation, for bracketing the required n when a
# backend has no fast exact or analytic power. Each n gets its own seed
# derived from the run's seed, so the bracket is reproducible. The result
# only places the simulation grid; the grid is widened if it is off.
coarse_power <- function(backend, seed, cores, nrep = coarse_nrep()) {
  function(n) {
    sim <- backend$simulate(n, nrep, offset_seed(seed, 7919 + n), cores)
    sim$rejections / sim$nrep
  }
}

coarse_nrep <- function() 100L

# Smallest valid n (a multiple of `step`, at least `n_min`) whose power
# reaches the target: doubling, then bisection. With `rel_tol`, bisection
# stops once the bracket is within that proportion of its upper end (for
# noisy, simulated power, where finer bisection would be wasted).
bracket_n <- function(power_at, target, n_min, step, n_max = 1e5, rel_tol = 0, cap_message = NULL) {
  # Search whole allocations only, including the last valid allocation
  # below the limit when doubling would otherwise jump past it.
  cap <- step * floor(n_max / step)
  n_min <- step * ceiling(n_min / step)
  if (n_min > cap) {
    abort_run(sprintf("This design's smallest valid sample size (%s) exceeds the search limit of %s. Use a simpler allocation or check power at a specified sample size.",
      format(n_min, big.mark = ","), format(n_max, big.mark = ",")))
  }
  if (power_at(n_min) >= target) {
    return(n_min)
  }
  low <- n_min
  high <- n_min
  repeat {
    if (high == cap) {
      if (!is.null(cap_message)) abort_run(sprintf(cap_message, target, format(cap, big.mark = ",")))
      # Power that has not risen from the smallest sample to the largest
      # will not reach the target at any size: a one-sided test pointed
      # away from the effect, or no effect at all.
      if (power_at(cap) <= power_at(n_min)) {
        abort_run(paste0(
          "No sample size reaches the target power: power does not rise as the sample grows. ",
          "This happens when a one-sided test points away from the effect you specified, or when the effect is zero. ",
          "Check the direction of the test and the population values."
        ))
      }
      abort_run(sprintf(
        "The target power of %s was not reached by the search limit (%s, the largest valid sample size checked). A larger sample may still reach it. Check your assumptions or assess power at a specified sample size.",
        target, format(cap, big.mark = ",")
      ))
    }
    low <- high
    high <- min(high * 2, cap)
    if (power_at(high) >= target) break
  }
  while (high - low > max(step, rel_tol * high)) {
    mid <- low + step * floor((high - low) / step / 2)
    if (power_at(mid) >= target) high <- mid else low <- mid
  }
  high
}

n_from_curve <- function(points, target, step, level) {
  fit <- suppressWarnings(stats::glm(
    cbind(rejections, nrep - rejections) ~ sqrt(n),
    family = stats::binomial(link = "probit"),
    data = points
  ))
  candidates <- data.frame(n = seq(min(points$n), max(points$n), by = step))
  link <- stats::predict(fit, candidates, se.fit = TRUE)
  z <- stats::qnorm(1 - (1 - level) / 2)
  first_reaching <- function(p) {
    hit <- which(p >= target)
    if (length(hit) == 0) NA_real_ else candidates$n[hit[1]]
  }
  n <- first_reaching(stats::pnorm(link$fit))
  # The power the fitted curve gives at that n, with its interval: the
  # power reached, which is a little above the target.
  at <- if (is.na(n)) NULL else lapply(stats::predict(fit, data.frame(n = n), se.fit = TRUE), unname)
  list(
    n = n,
    lower = first_reaching(stats::pnorm(link$fit + z * link$se.fit)),
    upper = first_reaching(stats::pnorm(link$fit - z * link$se.fit)),
    power = if (is.null(at)) NA_real_ else stats::pnorm(at$fit),
    power_lower = if (is.null(at)) NA_real_ else stats::pnorm(at$fit - z * at$se.fit),
    power_upper = if (is.null(at)) NA_real_ else stats::pnorm(at$fit + z * at$se.fit)
  )
}

#' Find the sample size for a target power exactly
#'
#' The smallest valid total sample size whose exact power reaches `power`.
#' For exact tests of counts, whose power goes up and down with n (the
#' backend's `sawtooth` is `TRUE`), every n below the bisection's answer is
#' checked, so the result is still the smallest.
#' There is no Monte Carlo uncertainty, so the interval is the single value.
#'
#' @inheritParams search_n
#' @return As for [search_n()]; `curve` holds exact power (MCSE 0) at the
#'   required n and three valid sizes either side, and `simulations` is
#'   `NA`.
#' @keywords internal
search_n_exact <- function(spec, backend, power) {
  step <- backend$n_step
  n_min <- ceiling(minimum_n(spec) / step) * step
  n_start <- ceiling(max(n_min, backend$exact_min_n) / step) * step
  n <- bracket_n(backend$exact_power, power, n_start, step)
  if (n == n_start && n_start > n_min) {
    abort_run(sprintf(
      "This effect is so large that %d or fewer participants reach the target power, and exact calculation can't go lower here: check that the effect size is right. To find the smallest n anyway, set 'options > method' to 'simulation'.",
      n_start
    ))
  }
  if (isTRUE(backend$sawtooth)) {
    # Exact tests of counts (one proportion, McNemar): power goes up and
    # down with n, so bisection can stop above the smallest n that reaches
    # the target. Check every smaller valid n and take the smallest. (Not
    # settled: some tools report a larger n beyond which power stays above
    # the target; see docs/coverage-roadmap.md, wave 2.)
    if (is.numeric(backend$sawtooth_window)) {
      # A slow exact power (the corrected 2 x 2 test with a fixed total):
      # walk down from the bisection's answer until power is more than the
      # window below the target, far larger than the dips measured for it
      # (backend-corrected-exact.R), keeping the smallest n that reaches it.
      m <- n - step
      while (m >= n_start) {
        # An upper bound first, where the backend has one: the exact power
        # is needed only where the bound could reach the target.
        at <- if (is.function(backend$power_upper)) backend$power_upper(m) else Inf
        if (at >= power) at <- backend$exact_power(m)
        if (at >= power) n <- m
        if (at < power - backend$sawtooth_window) break
        m <- m - step
      }
    } else {
      below <- seq(n_start, n, by = step)
      reaches <- vapply(below, backend$exact_power, numeric(1)) >= power
      n <- below[which(reaches)[1]]
    }
  }
  ns <- n + step * (-3:3)
  ns <- ns[ns >= n_start]
  list(
    n_required = at_design_minimum(list(n = n, lower = n, upper = n), n_min),
    curve = data.frame(n = ns, power = vapply(ns, backend$exact_power, numeric(1)), mcse = 0),
    simulations = NA
  )
}

# The design's smallest sample (minimum_n()) can already give more than the
# target power, for example a reliability design whose minimum is 10 when a
# test of a large ICC difference needs 3. n is then that minimum, not the
# smallest n that reaches the target, and `at_minimum` says so, so that
# the result doesn't call it the smallest sample giving the target power.
at_design_minimum <- function(n_required, n_min) {
  if (isTRUE(n_required$n <= n_min)) n_required$at_minimum <- TRUE
  n_required
}
