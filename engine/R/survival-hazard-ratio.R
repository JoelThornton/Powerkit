# The log-rank test from a hazard ratio (input-screen review of 28
# November 2026, I-12). Trials report a hazard ratio; the test is planned
# from each group's proportion with the event by a time point. Under
# proportional hazards, the proportion still event-free in group 2 is
# group 1's raised to the power of the hazard ratio (Machin et al., 2009,
# Equation 8.4: pi2 = exp(HR log pi1), with pi the proportion event-free
# and HR group 2's hazard over group 1's), which is also the relation
# Hmisc::cpower() assumes, an exponential time in each group with hazard
# -log(1 - p) / time. So p2 = 1 - (1 - p1)^HR.

# Group 2's proportion with the event by the time point, or a plain-English
# problem (a string).
log_rank_p2_from_hr <- function(p1, hazard_ratio) {
  ok <- function(x) is.numeric(x) && length(x) == 1 && is.finite(x)
  if (!ok(p1) || p1 <= 0 || p1 >= 1) return("Group 1's proportion with the event must be between 0 and 1.")
  if (!ok(hazard_ratio) || hazard_ratio <= 0) return("The hazard ratio must be a number above 0.")
  1 - (1 - p1)^hazard_ratio
}

# In validate_spec(), before the schema: a log-rank spec given by group
# 1's proportion with the event and the hazard ratio (population >
# from_hazard_ratio, or its p_event1 as population > p_event's first) gets the two proportions the backend takes. Any
# already there are replaced, so a spec read back from a result gives the
# same effect.
apply_log_rank_hazard_ratio <- function(spec) {
  given <- spec$population$from_hazard_ratio
  if (!identical(spec$template, "log_rank") || !is.list(given)) return(list(spec = spec, problems = character()))
  # Group 1's proportion is given here, or as population > p_event's first.
  p1 <- given$p_event1 %||% unlist(spec$population$p_event)[1]
  p2 <- log_rank_p2_from_hr(p1, given$hazard_ratio)
  if (is.character(p2)) return(list(spec = spec, problems = p2))
  spec$population$p_event <- list(p1, p2)
  list(spec = spec, problems = character())
}

# For the result: the conversion a hazard ratio gave, or NULL.
log_rank_hazard_ratio_record <- function(spec) {
  given <- spec$population$from_hazard_ratio
  if (!identical(spec$template, "log_rank") || !is.list(given)) return(NULL)
  p <- as.numeric(unlist(spec$population$p_event))
  list(p_event1 = p[1], hazard_ratio = given$hazard_ratio, p_event2 = p[2], reference = "Machin2009_tables")
}
