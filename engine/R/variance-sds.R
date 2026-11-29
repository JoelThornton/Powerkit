# The variance tests from SDs (input-screen review of 28 November 2026,
# I-14). Researchers know the SDs; the tests (and the backends) take
# variances, each the SD squared. A spec may give the SDs in
# population > from_sds ({sd, sd0} for one variance, {sd1, sd2} for two or
# paired variances); validate_spec() squares them into the variance fields
# the backends read, so every tool that reads the spec agrees.

variance_sd_fields <- function(template) {
  switch(template,
    one_variance = c(sd = "var", sd0 = "var0"),
    two_variances = ,
    paired_variances = c(sd1 = "var1", sd2 = "var2"),
    NULL)
}

# In validate_spec(), before the schema: the variances from population >
# from_sds. Any variances already there are replaced, so a spec read back from
# a result gives the same effect.
apply_variance_sds <- function(spec) {
  none <- list(spec = spec, problems = character())
  sds <- spec$population$from_sds
  if (is.null(sds) || !identical(spec$design, "basic_test")) return(none)
  fields <- variance_sd_fields(spec$template %||% "")
  if (is.null(fields)) {
    return(list(spec = spec, problems = "'population > from_sds' is taken by the variance tests only (one, two or paired variances)."))
  }
  if (!is.list(sds) || !setequal(names(sds), names(fields))) {
    return(list(spec = spec, problems = sprintf("'population > from_sds' needs %s.", paste(sprintf("'%s'", names(fields)), collapse = " and "))))
  }
  bad <- names(fields)[!vapply(names(fields), function(f) {
    v <- sds[[f]]
    is.numeric(v) && length(v) == 1 && is.finite(v) && v > 0
  }, logical(1))]
  if (length(bad)) {
    return(list(spec = spec, problems = sprintf("Each SD must be a number above 0 ('population > from_sds > %s').", bad[1])))
  }
  for (f in names(fields)) spec$population[[fields[[f]]]] <- sds[[f]]^2
  none$spec <- spec
  none
}

# For the exported scripts: a comment naming the SDs a spec gave, which the
# variances below them square, or nothing.
variance_sds_comment <- function(pop) {
  if (!is.list(pop$from_sds) || !length(pop$from_sds)) return(character())
  sprintf("# The SDs entered (%s), each squared to the variance the test takes.",
    paste(sprintf("%s = %s", names(pop$from_sds), vapply(pop$from_sds, function(x) format(x), "")), collapse = ", "))
}
