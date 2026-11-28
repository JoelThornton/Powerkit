# McNemar's test from each condition's share of "yes" and their
# correlation (input-screen review of 28 November 2026, I-11). Studies
# usually report the share who said yes in each condition, not the
# discordant cells the test is planned from. pwrss's joint.probs.2x2()
# gives the four cells of the paired 2 x 2 table from the two marginal
# shares and the phi coefficient between the conditions (its help: Zhang,
# Cao & Ahn, 2017): with p1 the first condition's share, p2 the second's
# and rho their correlation, the share who say yes in both is
# rho sqrt(p1 (1 - p1) p2 (1 - p2)) + p1 p2, and the discordant shares
# are p1 and p2 less it. powerkit passes the first condition as pwrss's
# prob1, so its prob10 is "yes in the first condition only" and its
# prob01 "yes in the second only". The backends then take those, as when
# they are given directly.

# The discordant shares, list(p_first_only, p_second_only, p_both), or a
# plain-English problem (a string).
mcnemar_discordant <- function(p_first, p_second, r) {
  ok <- function(x) is.numeric(x) && length(x) == 1 && is.finite(x)
  if (!ok(p_first) || !ok(p_second) || !ok(r) || p_first <= 0 || p_first >= 1 || p_second <= 0 || p_second >= 1 || abs(r) >= 1) {
    return("Each condition's share of yes must be between 0 and 1, and their correlation between -1 and 1.")
  }
  out <- tryCatch(pwrss::joint.probs.2x2(prob1 = p_first, prob2 = p_second, rho = r, verbose = 0),
    error = function(e) conditionMessage(e))
  if (is.character(out)) {
    bounds <- regmatches(out, regexpr("between [-0-9.]+ and [-0-9.]+", out))
    return(paste0("These two shares of yes can't have a correlation of ", format(r), " between the conditions",
      if (length(bounds)) paste0(": with these shares it must lie ", bounds) else "", "."))
  }
  list(p_first_only = out$prob10, p_second_only = out$prob01, p_both = out$prob11)
}

# In validate_spec(), before the schema: a McNemar spec given by each
# condition's share of yes (population > marginal) gets the discordant
# shares the backends take. Any already there are replaced, so a spec read
# back from a result gives the same effect.
apply_mcnemar_marginal <- function(spec) {
  marginal <- spec$population$marginal
  if (!identical(spec$template, "mcnemar") || !is.list(marginal)) return(list(spec = spec, problems = character()))
  cells <- mcnemar_discordant(marginal$p_first, marginal$p_second, marginal$r)
  if (is.character(cells)) return(list(spec = spec, problems = cells))
  spec$population$p_first_only <- cells$p_first_only
  spec$population$p_second_only <- cells$p_second_only
  list(spec = spec, problems = character())
}
