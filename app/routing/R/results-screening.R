# Testing a screening measure's sensitivity or specificity (E80): the
# engine's one-proportion, two-proportion and McNemar tests, run on the
# people with the condition (a sensitivity) or without it (a specificity).
# The engine's `screening` record gives the number to recruit, each
# group's number divided by its share of the recruits (Machin et al.,
# 2009, Equation 13.16). The result and the write-up say what n counts and
# how many to recruit; the app works nothing out itself.

screening_record <- function(result) if (is.list(result$screening)) result$screening

# "with" or "without": the people the test counts.
screening_counted <- function(record) if (identical(record$accuracy, "specificity")) "without" else "with"

# The sentences' n counts the people with (or without) the condition.
screening_units <- function(text, result) {
  r <- screening_record(result)
  if (is.null(r)) return(text)
  who <- sprintf("participants %s the condition", screening_counted(r))
  text <- gsub(" participants are needed in total", sprintf(" %s are needed", who), text, fixed = TRUE)
  text <- gsub(" participants in total", paste0(" ", who), text, fixed = TRUE)
  text
}

screening_groups_text <- function(r, spec) {
  if (length(r$groups_recruit) < 2) return("")
  levels <- unlist(spec$variables$X$levels)
  if (length(levels) != length(r$groups_recruit)) levels <- paste("measure", seq_along(r$groups_recruit))
  sprintf(" (%s)", paste(sprintf("%s for %s", whole(r$groups_recruit), levels), collapse = " and "))
}

# How many to recruit, in one sentence.
screening_recruit_sentence <- function(result, spec) {
  r <- screening_record(result)
  if (is.null(r)) return(NULL)
  sprintf("To have them, recruit about %s people in total%s, if %s of those recruited have the condition.",
    whole(r$n_recruit), screening_groups_text(r, spec), percent(r$prevalence))
}

# The chance that the number counted falls short, as the number with the
# condition varies from study to study.
screening_chance_sentence <- function(result) {
  r <- screening_record(result)
  if (is.null(r)) return(NULL)
  chance <- max(r$chance_short)
  sprintf(paste("How many recruits have the condition varies from study to study: with this many recruited, there is %s chance",
    "that fewer than planned turn out %s, and the power would then be a little lower. Recruiting more lowers that chance."),
    a_percent(chance), screening_have(r))
}

# "to have the condition", or "not to have it".
screening_have <- function(r) if (identical(screening_counted(r), "with")) "to have the condition" else "not to have it"

# The ethics version: what is recruited, and why.
screening_ethics_sentence <- function(result) {
  r <- screening_record(result)
  if (is.null(r)) return(NULL)
  sprintf("We will recruit about %s people so that about %s of them %s, since we expect %s of those recruited to have the condition.",
    whole(r$n_recruit), whole(r$n_counted), if (identical(screening_counted(r), "with")) "have the condition" else "do not have it", percent(r$prevalence))
}

# Two measures given to the same people: the McNemar detail names the
# measures, not conditions.
screening_mcnemar_words <- function(text) {
  text <- gsub("From each condition's share of yes and their correlation, Powerkit worked out the shares who changed",
    "From each measure's share flagged and the correlation between their results, Powerkit worked out the shares flagged by one measure only", text, fixed = TRUE)
  text <- gsub("who say yes in the first condition only and ([0-9.]+) in the second only", "flagged by the first measure only and \\1 by the second only", text)
  text
}

# The result screen's recruitment box (recruitment_lines()).
screening_recruitment_lines <- function(result, spec) {
  r <- screening_record(result)
  counted <- screening_counted(r)
  groups <- if (length(r$groups_counted) > 1) sprintf(" (%s per measure)", whole(r$groups_counted[1])) else ""
  if (length(unique(r$groups_counted)) > 1) groups <- sprintf(" (%s)", paste(whole(r$groups_counted), collapse = " and "))
  c(
    analysed = sprintf("Tested: %s participants %s the condition%s.", whole(r$n_counted), counted, groups),
    recruit = sprintf("To recruit: %s people%s, if %s have the condition (each number divided by %s, rounded up).",
      whole(r$n_recruit), screening_groups_text(r, spec), percent(r$prevalence), format(r$share)),
    caveat = screening_chance_sentence(result)
  )
}

# The planning document's lines (planning_recruitment_lines()).
screening_planning_lines <- function(result) {
  r <- screening_record(result)
  c(sprintf("Tested: %s participants %s the condition. Recruitment target: %s participants, at an expected prevalence of %s.",
      r$n_counted, screening_counted(r), r$n_recruit, format(r$prevalence)),
    if (length(r$groups_recruit) > 1) paste("Recruitment counts in allocation order:", paste(r$groups_recruit, collapse = ", ")),
    sprintf("Chance of fewer counted than planned at this recruitment target: %s.", percent(max(r$chance_short))))
}

# What was tested, in the write-up's words.
screening_test_text <- function(r, spec) {
  pop <- spec$population
  levels <- unlist(spec$variables$X$levels)
  switch(spec$template,
    one_proportion = sprintf("The %s of %s was tested against a benchmark of %s, among participants %s the condition.",
      r$accuracy, spec$variables$Y$label, format(pop$p0), screening_counted(r)),
    two_proportions = sprintf("The %ss of %s and %s were compared, each measure given to different participants %s the condition.",
      r$accuracy, levels[1], levels[2], screening_counted(r)),
    mcnemar = sprintf("The %ss of %s and %s were compared in the same participants %s the condition%s.",
      r$accuracy, levels[1], levels[2], screening_counted(r),
      if (!is.null(pop$marginal)) sprintf(", assuming a correlation (phi) of %s between their results", format(pop$marginal$r)) else ""),
    "")
}

# The write-up's sentence on recruitment, with its source.
screening_writeup <- function(result, spec) {
  r <- screening_record(result)
  if (is.null(r)) return(NULL)
  what <- screening_test_text(r, spec)
  sprintf(paste(what, "Because the %s is tested only among participants %s the condition, the number to recruit is %s%s, dividing by the expected",
    "share of recruits %s it (%s) and rounding up (Machin, Campbell, Tan & Tan, 2009).", "%s"),
    r$accuracy, screening_counted(r), whole(r$n_recruit), screening_groups_text(r, spec), screening_counted(r), format(r$share),
    sprintf("With this many recruited, the chance that fewer than planned turn out %s is %s.", screening_have(r), percent(max(r$chance_short))))
}
