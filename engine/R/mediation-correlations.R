# Mediation from a correlation table of X, the mediators and Y
# (input-screen review of 28 November 2026, I-10). Papers usually report
# the correlations between X, M and Y, not standardised paths. The paths
# are the standardised regression coefficients of each variable on those
# before it in the model, which psych's lmCor() gives from a correlation
# matrix (its help: "the input may be a correlation matrix"); for parallel
# mediators, the correlations between their residuals are their partial
# correlations given X, from psych's partial.r(). The backends then take
# the paths as when they are given directly.
#
#   process_4 (simple and parallel): each M on X; Y on X and every M.
#   process_6 (serial):              each M on X and the mediators before
#                                    it; Y on X and every M.

mediation_correlation_templates <- c("process_4", "process_6")

# The variables of the model in order, X, the mediators, Y.
mediation_correlation_nodes <- function(spec) {
  ms <- grep("^M[0-9]*$", names(spec$variables), value = TRUE)
  c("X", ms[order(suppressWarnings(as.integer(sub("^M", "", ms))), na.last = FALSE)], "Y")
}

# The correlation matrix from population > correlations (keys 'A<->B',
# either order), or a plain-English problem (a string).
mediation_correlation_matrix <- function(correlations, nodes) {
  k <- length(nodes)
  r <- diag(k)
  dimnames(r) <- list(nodes, nodes)
  missing <- character()
  for (i in seq_len(k - 1)) for (j in (i + 1):k) {
    a <- nodes[i]; b <- nodes[j]
    v <- correlations[[paste0(a, "<->", b)]] %||% correlations[[paste0(b, "<->", a)]]
    if (!is.numeric(v) || length(v) != 1 || !is.finite(v) || abs(v) >= 1) {
      missing <- c(missing, sprintf("%s with %s", a, b))
      next
    }
    r[i, j] <- r[j, i] <- v
  }
  if (length(missing)) {
    return(paste0("Every correlation between X, the mediators and Y is needed, each between -1 and 1. Missing or out of range: ",
      paste(missing, collapse = ", "), "."))
  }
  if (min(eigen(r, symmetric = TRUE, only.values = TRUE)$values) <= 1e-8) {
    return(paste0("These correlations can't all hold at once in one set of people (the table isn't positive definite). ",
      "Check that they come from the same study, and that none has the wrong sign."))
  }
  r
}

# The standardised paths (and, for parallel mediators, the residual
# correlations) a correlation table gives: list(paths, residual_correlations),
# or a problem (a string).
mediation_paths_from_correlations <- function(correlations, nodes, serial = FALSE) {
  r <- mediation_correlation_matrix(correlations, nodes)
  if (is.character(r)) return(r)
  ms <- nodes[-c(1, length(nodes))]
  beta <- function(y, x) {
    fit <- psych::lmCor(y = y, x = x, data = r, n.obs = 1000, plot = FALSE, std = TRUE)
    stats::setNames(as.numeric(fit$coefficients[x, y]), x)
  }
  paths <- list()
  for (i in seq_along(ms)) {
    preds <- if (serial) c("X", ms[seq_len(i - 1)]) else "X"
    b <- beta(ms[i], preds)
    for (p in preds) paths[[paste0(p, "->", ms[i])]] <- unname(b[[p]])
  }
  b <- beta("Y", c("X", ms))
  for (m in ms) paths[[paste0(m, "->Y")]] <- unname(b[[m]])
  paths[["X->Y"]] <- unname(b[["X"]])
  residual <- NULL
  if (!serial && length(ms) > 1) {
    residual <- list()
    for (pair in utils::combn(ms, 2, simplify = FALSE)) {
      pr <- psych::partial.r(r, pair, "X")
      residual[[paste0(pair[1], "<->", pair[2])]] <- unname(pr[1, 2])
    }
  }
  list(paths = paths, residual_correlations = residual)
}

# In validate_spec(), before the schema: a mediation spec given by its
# correlation table (population > correlations) gets the paths the
# backends take. Any paths or residual correlations already there are
# replaced, so a spec read back from a result gives the same effect.
apply_mediation_correlations <- function(spec) {
  none <- list(spec = spec, problems = character())
  correlations <- spec$population$correlations
  if (!identical(spec$design, "mediation") || is.null(correlations)) return(none)
  if (!isTRUE(spec$template %in% mediation_correlation_templates)) {
    return(list(spec = spec, problems = "A correlation table ('population > correlations') is taken for simple, parallel and serial mediation only."))
  }
  if (!is.null(spec$population$group_d)) {
    return(list(spec = spec, problems = "Give the paths from a correlation table or as the groups' Cohen's d, not both."))
  }
  found <- mediation_paths_from_correlations(correlations, mediation_correlation_nodes(spec),
    serial = identical(spec$template, "process_6"))
  if (is.character(found)) return(list(spec = spec, problems = found))
  spec$population$paths <- found$paths
  spec$population$residual_correlations <- found$residual_correlations
  none$spec <- spec
  none
}

# For the result: the paths a correlation table gave, or NULL.
mediation_correlations_record <- function(spec) {
  if (!identical(spec$design, "mediation") || is.null(spec$population$correlations)) return(NULL)
  list(paths = spec$population$paths, residual_correlations = spec$population$residual_correlations,
    package = list(name = "psych", version = as.character(utils::packageVersion("psych"))))
}
