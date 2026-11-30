#' Citations for a result
#'
#' Lists what to cite for a [run_spec()] result: the package that computed
#' it (its own `citation()`), that package's method paper, powerkit, and
#' the software used underneath (the supporting packages that do real work
#' for the backend, and R), each from its own `citation()`. Citations come
#' only from powerkit's curated reference list (`inst/citations/refs.bib`)
#' or a package's own `citation()`. A method paper or powerkit paper not in
#' refs.bib yet is shown as a placeholder, never filled in from elsewhere.
#'
#' The methods paragraph (the write-up) is written on powerkit's result
#' screen, where the user's reasoning and the departures are known; the
#' text export points there.
#'
#' @param result The `powerkit_result` returned by [run_spec()], or the
#'   result of [run_whole_study()].
#' @param format `"text"` (readable, for the results screen) or `"bibtex"`
#'   (for a reference manager).
#' @param file Path to write the citations to (UTF-8), or `NULL` to only
#'   return them.
#' @param refs Path to the curated BibTeX file. Defaults to powerkit's
#'   `refs.bib`.
#'
#' @return The citations as a single string; invisibly if `file` is given.
#' @seealso [export_script()]
#' @export
#' @examples
#' \donttest{
#' spec <- read_spec(system.file("specs", "anova_2x2_mixed.json", package = "powerkit"))
#' cat(export_citations(run_spec(spec)))
#' }
export_citations <- function(result, format = c("text", "bibtex"), file = NULL, refs = refs_path()) {
  format <- match.arg(format)
  if (!inherits(result, c("powerkit_result", "powerkit_whole_study_result"))) {
    abort_export("'result' should be the result of run_spec() (a powerkit result).")
  }
  package <- result$provenance$backend
  entries <- read_bib(refs)
  package_cit <- package_citation(package)
  formula_key <- formula_reference_key(result$provenance)
  method_ref <- entries[[formula_key %||% method_paper_key(package)]]
  items <- list(
    package = list(
      label = sprintf("%s, the package that did this calculation (from citation(\"%s\"))", package, package),
      citation = package_cit,
      key = paste0(package, "_package")
    ),
    method = list(
      label = if (!is.null(formula_key)) {
        if (!is.null(result$precision)) "The published formula powerkit computed the interval's width from" else "The published formula powerkit computed power from"
      } else if (identical(package, "stats")) "The formula's source" else sprintf("%s's method paper", package),
      ref = method_ref,
      key = formula_key %||% method_paper_key(package),
      same_as = if (!is.null(method_ref) && same_doi(method_ref, package_cit)) paste0(package, "_package")
    ),
    predictors = measured_predictors_item(result$provenance, formula_key, entries),
    diagnostic = diagnostic_source_item(result$provenance, entries),
    conversion = if (!is.null(result$hazard_ratio_conversion)) {
      key <- result$hazard_ratio_conversion$reference
      list(label = "The published relation powerkit used to turn the hazard ratio into group 2's proportion with the event", ref = entries[[key]], key = key)
    },
    powerkit = list(
      label = "powerkit, the package that set up and checked the analysis (from its DESCRIPTION)",
      citation = package_citation("powerkit"),
      key = "powerkit_package"
    ),
    powerkit_paper = list(
      label = "powerkit's paper",
      ref = entries[[powerkit_paper_key()]],
      key = powerkit_paper_key()
    )
  )
  items <- Filter(Negate(is.null), items)
  software <- lapply(
    supporting_software(package, names(result$provenance$packages), psych_roles(result)),
    function(s) {
    list(
      label = sprintf("%s, %s (from citation(\"%s\"))", s$name, s$role, s$citation),
      citation = package_citation(s$citation),
      key = paste0(s$name, "_package")
    )
  })
  text <- if (format == "text") {
    citations_text(items, software, result)
  } else {
    citations_bibtex(items, software, result)
  }
  text <- paste(c(text, ""), collapse = "\n")
  if (is.null(file)) {
    return(text)
  }
  write_utf8(text, file)
  invisible(text)
}

refs_path <- function() system.file("citations", "refs.bib", package = "powerkit")

# A result powerkit computed from a published formula in base R names that
# source in its function (MANOVA by Pillai's V: Faul et al., 2007; Welch's
# F by Levy's approximation: Jan and Shieh, 2014); its
# refs.bib key is cited as the method paper in place of stats_method.
formula_reference_key <- function(provenance) {
  fun <- provenance$backend_function %||% ""
  # The repeated-measures correlation: pwrss's exact r at rmcorr's
  # effective sample size (backend-rmcorr.R).
  if (identical(provenance$backend, "pwrss") && grepl("effective sample size N(k - 1) + 1", fun, fixed = TRUE)) return("Bakdash2017_rmcorr")
  # The Bland-Altman limits of agreement by Lu et al.'s approximation
  # (SimplyAgree's blandPowerCurve(), backend-agreement.R).
  if (identical(provenance$backend, "SimplyAgree") && grepl("Lu et al.", fun, fixed = TRUE)) return("Lu2016_bland_altman_n")
  if (!identical(provenance$backend, "stats")) return(NULL)
  if (grepl("measured predictors", fun, fixed = TRUE)) return("Shieh2007_random_regression")
  # The AUC's interval by Obuchowski and McClish's binormal formula
  # (backend-diagnostic-precision.R).
  if (grepl("auc_obuchowski_sd", fun, fixed = TRUE)) return("Obuchowski1997_roc")
  if (grepl("Pillai's V", fun, fixed = TRUE)) "Faul2007_gpower" else if (grepl("Levy's noncentral F", fun, fixed = TRUE)) "Jan2014_welch_anova" else if (grepl("Donner & Eliasziw", fun, fixed = TRUE)) "Donner1987_icc"
}

# The multiple regression card's Bayes factors with measured predictors
# (Departure 39) average their power over the predictors by Shieh's
# (2007) result: cited beside the package's method paper. (The F tests
# cite it as their formula, formula_reference_key().)
measured_predictors_item <- function(provenance, formula_key, entries) {
  key <- "Shieh2007_random_regression"
  if (identical(formula_key, key) || !grepl("measured predictors|predictors measured on each person", provenance$backend_function %||% "")) {
    return(NULL)
  }
  list(label = "The published result for measured predictors that the power is averaged over", ref = entries[[key]], key = key)
}

# A screening measure's precision plan (backend-diagnostic-precision.R):
# the AUC's standard error presize's prec_auc() uses (Hanley & McNeil,
# 1982), and the book the prevalence step and Obuchowski's formula come
# from (Machin et al., 2009), cited beside the package.
diagnostic_source_item <- function(provenance, entries) {
  fun <- provenance$backend_function %||% ""
  key <- if (identical(fun, "presize::prec_auc")) "Hanley1982_auc" else
    if (fun %in% c("presize::prec_sens", "presize::prec_spec") || grepl("auc_obuchowski_sd", fun, fixed = TRUE)) "Machin2009_sample_size_tables"
  if (is.null(key)) return(NULL)
  label <- if (identical(key, "Hanley1982_auc")) "The standard error of the AUC that presize's prec_auc() uses" else
    "The book the planning method was taken from"
  list(label = label, ref = entries[[key]], key = key)
}

# Keys powerkit looks up in refs.bib (listed at the top of refs.bib).
method_paper_key <- function(package) paste0(package, "_method")
powerkit_paper_key <- function() "powerkit"

# The software doing real work underneath each backend, for the "software
# used" section: packages the backend calls to simulate, fit or test (from
# the backends' sources: Spower runs its simulations with SimDesign;
# Superpower fits its ANOVAs with afex::aov_car() and generates data with
# MASS::mvrnorm(); power4mome fits with lavaan and computes indirect effects
# and their confidence intervals with manymome; semPower counts a CFA's
# degrees of freedom, and fits the models it compares, with lavaan; for the
# correlation Bayes factor, SuppDists gives the distribution of r; InteractionPoweR uses base
# R only), then R itself (except for stats, which is R). `citation` is the package whose citation() is
# used ("base" for R).
#
# `used` is the run's own package list (the provenance), so that a package
# only some of a backend's tests call is cited only when it was called.
supporting_software <- function(backend, used = character(), psych_roles = character()) {
  s <- function(name, role, citation = name) list(name = name, role = role, citation = citation)
  packages <- switch(
    backend,
    Spower = c(
      list(s("SimDesign", "which runs Spower's simulations")),
      if ("EnvStats" %in% used) {
        list(s("EnvStats", "whose varTest() is the chi-square test of one variance that Spower's p_var.test() runs"))
      },
      if ("PMCMRplus" %in% used) {
        list(s("PMCMRplus", "whose jonckheereTest() is the Jonckheere-Terpstra test powerkit's experiment runs"))
      },
      if ("brunnermunzel" %in% used) {
        list(s("brunnermunzel", "whose brunnermunzel.test() is the Brunner-Munzel test powerkit's experiment runs"))
      },
      if ("WRS2" %in% used) {
        list(s("WRS2", "whose yuen() and yuend() are Yuen's trimmed-means tests powerkit's experiment runs"))
      },
      # Mediation with X in three or more groups (backend-mediation-mcx.R).
      if ("manymome" %in% used) {
        list(s("lavaan", "which fits the mediation model to each simulated data set"),
          s("manymome", "whose Monte Carlo draws give each relative indirect effect's confidence interval"))
      },
      # Mediation with a yes/no mediator (backend-mediation-binm.R).
      if ("regmedint" %in% used) {
        list(s("regmedint", "whose regmedint() is the regression-based causal mediation analysis powerkit's experiment runs"))
      },
      if ("ARTool" %in% used) {
        c(
          list(s("ARTool", "whose art() and artlm() are the aligned rank transform powerkit's experiment runs")),
          if ("car" %in% used) list(s("car", "whose Anova() gives the aligned rank transform's Type III F test")),
          if ("pbkrtest" %in% used) list(
            s("lme4", "which fits the aligned rank transform's model with a random intercept for each person"),
            s("pbkrtest", "whose Kenward-Roger approximation gives that model's F tests")
          )
        )
      },
      # Clustered yes/no outcomes simulated with glmer() (backend-cluster-glmer.R).
      if ("lme4" %in% used && !"ARTool" %in% used) {
        list(s("lme4", "which fits the mixed-effects model in each simulated study"))
      },
      if ("MASS" %in% used) {
        list(s("MASS", "whose glm.nb() fits the negative binomial regression powerkit's experiment runs"))
      },
      if ("car" %in% used && !"ARTool" %in% used) {
        list(s("car", "whose linearHypothesis() and hccm() give the test of the coefficient with heteroscedasticity-consistent standard errors"))
      },
      if ("pscl" %in% used) {
        list(s("pscl", "whose zeroinfl() fits the zero-inflated regression powerkit's experiment runs"))
      },
      if ("vegan" %in% used) {
        list(s("vegan", "whose adonis2() is the PERMANOVA powerkit's experiment runs"))
      },
      if ("nnet" %in% used) {
        list(s("nnet", "whose multinom() fits the multinomial logistic regression powerkit's experiment runs"))
      },
      if ("quantreg" %in% used) {
        list(s("quantreg", "whose rq() and summary.rq() are the quantile regression powerkit's experiment runs"))
      }
    ),
    SimplyAgree = if ("Spower" %in% used) {
      list(
        s("Spower", "which runs the simulated studies whose limits of agreement SimplyAgree computes"),
        s("SimDesign", "which runs Spower's simulations")
      )
    },
    Superpower = list(
      s("afex", "which fits Superpower's ANOVAs (aov_car())"),
      s("MASS", "which Superpower uses to generate data (mvrnorm())")
    ),
    power4mome = list(
      s("lavaan", "which fits the model to each simulated data set"),
      s("manymome", "which computes the indirect effect or index and its confidence interval")
    ),
    BayesFactor = if ("SuppDists" %in% used) {
      list(s("SuppDists", "whose pPearson() gives the exact distribution of the sample correlation"))
    },
    semPower = if ("lavaan" %in% used) {
      list(s("lavaan", "which semPower uses to count a model's degrees of freedom or to fit the models it compares"))
    },
    list()
  )
  if ("effectsize" %in% used) {
    packages <- c(packages, list(s("effectsize", "which converted the effect size entered into the one the calculation uses")))
  }
  if ("BUCSS" %in% used) {
    packages <- c(packages, list(s("BUCSS", "which gave the sample sizes corrected for publication bias and uncertainty in the earlier study's F")))
  }
  if ("JustifyAlpha" %in% used) {
    packages <- c(packages, list(s("JustifyAlpha", "which found the justified alpha (optimal_alpha())")))
  }
  if ("psych" %in% used && length(psych_roles) > 0) {
    packages <- c(packages, list(s("psych", paste("which", paste(psych_roles, collapse = " and ")))))
  }
  # stats is part of R and citation("stats") is R's own citation, so R
  # isn't listed a second time.
  if (identical(backend, "stats")) {
    return(packages)
  }
  c(packages, list(s("R", "in which the analysis ran", "base")))
}

# What psych did in a run, for its entry: converted a t or F statistic
# into d or d_z (t2d()), or found safeguard power's interval.
psych_roles <- function(result) {
  c(
    if (identical(result$effect_conversion$package$name, "psych")) "converted the effect size entered into the one the calculation uses",
    if (identical(result$safeguard$package$name, "psych")) "computed the confidence interval safeguard power starts from",
    if (!is.null(result$paths_from_correlations)) "worked out the paths from the correlations entered"
  )
}

# Whether a refs.bib entry has the same DOI as an entry of a citation().
same_doi <- function(ref, cit) {
  doi <- tolower(ref$fields$doi %||% "")
  nzchar(doi) && doi %in% tolower(unlist(lapply(unclass(cit), function(e) e$doi)))
}

# A package's own citation(). powerkit's comes from its DESCRIPTION when it
# isn't installed (as under devtools::load_all()).
package_citation <- function(package) {
  cit <- if (package == "powerkit") powerkit_citation() else tryCatch(suppressWarnings(utils::citation(package)), error = function(e) NULL)
  without_doi_url(cit)
}

# Drop a url that only repeats the entry's DOI (Superpower's citation()
# gives both), so the reference doesn't print the same link twice.
without_doi_url <- function(cit) {
  if (is.null(cit)) return(NULL)
  for (i in seq_along(cit)) {
    doi <- cit[[i]]$doi
    url <- cit[[i]]$url
    if (!is.null(doi) && !is.null(url) &&
      tolower(sub("/$", "", url)) %in% tolower(paste0(c("https://doi.org/", "http://doi.org/", "https://dx.doi.org/", "http://dx.doi.org/"), doi))) {
      cit[i]$url <- NULL
    }
  }
  cit
}

# powerkit's citation, from its DESCRIPTION. A package installed from its
# source folder (as powerkit is) has no Date/Publication, Date or Packaged
# field, so citation() can't find a year and prints "(????)"; the year the
# installed version was built stands in for it.
powerkit_citation <- function(meta = NULL) {
  if (is.null(meta)) {
    path <- system.file("DESCRIPTION", package = "powerkit")
    if (!nzchar(path)) return(NULL)
    meta <- as.list(read.dcf(path)[1, ])
  }
  meta <- as.list(meta)
  dated <- any(nzchar(unlist(meta[intersect(c("Date/Publication", "Date", "Packaged"), names(meta))])))
  if (!dated) {
    built <- regmatches(meta$Built %||% "", regexpr("[0-9]{4}-[0-9]{2}-[0-9]{2}", meta$Built %||% ""))
    meta$Date <- if (length(built)) built else format(Sys.Date())
  }
  class(meta) <- "packageDescription"
  tryCatch(suppressWarnings(utils::citation(auto = meta)), error = function(e) NULL)
}

# What the export says where powerkit's reference list (refs.bib) has no
# entry for a key yet: a plain line for the researcher, not a note to the
# maintainer. The key stays in the BibTeX comment, so the gap can be found.
placeholder_text <- function(key) {
  if (identical(key, powerkit_paper_key())) {
    return("powerkit has no paper yet: cite the package above.")
  }
  if (identical(key, method_paper_key("stats"))) {
    return("powerkit computed this from a published formula, using R for the distributions; the R script names the formula's source.")
  }
  "None is listed in powerkit's reference list yet: cite the package above, whose documentation may name a paper for the method."
}

methods_placeholder <- function() {
  "The write-up (a short methods paragraph and a full version) is on powerkit's result screen."
}

citations_text <- function(items, software, result) {
  p <- result$provenance
  entry_text <- function(item) {
    if (!is.null(item$citation)) {
      return(format(item$citation, style = "text"))
    }
    if (is.null(item$ref)) {
      return(placeholder_text(item$key))
    }
    text <- bib_entry_text(item$ref)
    if (is.null(item$same_as)) text else c(text, "(The same as the package citation above.)")
  }
  section <- function(items) {
    unlist(lapply(items, function(item) {
      c(paste0(item$label, ":"), paste0("  ", gsub("\n", "\n  ", entry_text(item))), "")
    }), use.names = FALSE)
  }
  c(
    "Citations for this power analysis",
    sprintf("(powerkit %s; %s %s; spec hash %s)", p$packages[["powerkit"]], p$backend, p$packages[[p$backend]], p$spec_hash),
    "",
    section(items),
    if (length(software)) {
      c("Software used (doing work underneath; each from its own citation()):", "", section(software))
    },
    "Methods paragraph:",
    paste0("  ", methods_placeholder())
  )
}

citations_bibtex <- function(items, software, result) {
  p <- result$provenance
  section <- function(items) {
    unlist(lapply(items, function(item) {
      if (!is.null(item$citation)) {
        return(c(sprintf("%% %s", item$label), bibentry_bibtex(item$citation, item$key), ""))
      }
      if (is.null(item$ref)) {
        return(c(sprintf("%% %s", item$label), paste("%", placeholder_text(item$key)), sprintf("%% (refs.bib has no entry '%s' yet.)", item$key), ""))
      }
      if (!is.null(item$same_as)) {
        return(c(sprintf("%% %s: the same as %s above.", item$label, item$same_as), ""))
      }
      c(sprintf("%% %s (from powerkit's refs.bib)", item$label), bib_entry_bibtex(item$ref), "")
    }), use.names = FALSE)
  }
  c(
    sprintf(
      "%% Citations for this power analysis (powerkit %s; %s %s; spec hash %s)",
      p$packages[["powerkit"]], p$backend, p$packages[[p$backend]], p$spec_hash
    ),
    "",
    section(items),
    if (length(software)) {
      c("% Software used (doing work underneath; each from its own citation())", "", section(software))
    }
  )
}

# BibTeX for a citation() object, with keys key, key_2, ...
bibentry_bibtex <- function(cit, key) {
  keys <- if (length(cit) == 1) key else paste0(key, c("", paste0("_", seq_len(length(cit) - 1) + 1)))
  unlist(lapply(seq_along(cit), function(i) {
    entry <- cit[i]
    entry$key <- keys[i]
    c(as.character(utils::toBibtex(entry)), "")
  }), use.names = FALSE)
}

# A refs.bib entry's BibTeX as written, without a verification note
# ("Verified ...", see refs.bib): the note is provenance, not part of the
# reference. The note line is removed whole (a note = {...} or note = "..."
# field on its own line, as refs.bib writes it).
bib_entry_bibtex <- function(entry) {
  if (!grepl("^Verified\\b", entry$fields$note %||% "")) {
    return(entry$raw)
  }
  lines <- strsplit(entry$raw, "\n", fixed = TRUE)[[1]]
  verified_note <- grepl("^\\s*note\\s*=\\s*[{\"]Verified\\b", lines, ignore.case = TRUE)
  paste(lines[!verified_note], collapse = "\n")
}

# Readable text for a refs.bib entry, or its BibTeX if R can't format it
# (for example, a required field is missing). A `note` recording where and
# when the entry was verified ("Verified ...", see refs.bib) is provenance,
# not part of the reference, so it isn't shown.
bib_entry_text <- function(entry) {
  fields <- lapply(entry$fields, function(x) gsub("[{}]", "", x))
  if (grepl("^Verified\\b", fields$note %||% "")) {
    fields$note <- NULL
  }
  formatted <- tryCatch(
    format(do.call(utils::bibentry, c(list(bibtype = entry$type, key = entry$key), fields)), style = "text"),
    error = function(e) NULL
  )
  formatted %||% entry$raw
}

# A small reader for the curated refs.bib: a named list (by key) of
# entries, each list(type, key, fields, raw). Lines starting with % are
# comments; @comment, @preamble and @string blocks are ignored.
read_bib <- function(path) {
  if (!nzchar(path) || !file.exists(path)) {
    return(list())
  }
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  lines <- lines[!grepl("^\\s*%", lines)]
  chars <- strsplit(paste(lines, collapse = "\n"), "")[[1]]
  entries <- list()
  i <- 1
  while (i <= length(chars)) {
    if (chars[i] != "@") {
      i <- i + 1
      next
    }
    open <- i + 1
    while (open <= length(chars) && !chars[open] %in% c("{", "(")) open <- open + 1
    close <- matching_brace(chars, open)
    type <- trimws(paste(chars[(i + 1):(open - 1)], collapse = ""))
    if (!tolower(type) %in% c("comment", "preamble", "string")) {
      entry <- parse_bib_body(type, paste(chars[(open + 1):(close - 1)], collapse = ""))
      entry$raw <- paste(chars[i:close], collapse = "")
      entries[[entry$key]] <- entry
    }
    i <- close + 1
  }
  entries
}

# Position of the brace (or parenthesis) closing the one at `open`.
matching_brace <- function(chars, open) {
  closer <- if (chars[open] == "(") ")" else "}"
  depth <- 0
  for (k in open:length(chars)) {
    if (chars[k] == chars[open]) depth <- depth + 1
    if (chars[k] == closer) depth <- depth - 1
    if (depth == 0) {
      return(k)
    }
  }
  abort_export("powerkit's reference list (refs.bib) has an entry with unbalanced braces.")
}

parse_bib_body <- function(type, body) {
  chars <- strsplit(body, "")[[1]]
  comma <- match(",", chars)
  key <- trimws(paste(chars[seq_len((comma %|NA|% (length(chars) + 1)) - 1)], collapse = ""))
  fields <- list()
  i <- (comma %|NA|% length(chars)) + 1
  while (i <= length(chars)) {
    while (i <= length(chars) && grepl("[[:space:],]", chars[i])) i <- i + 1
    if (i > length(chars)) break
    eq <- i
    while (eq <= length(chars) && chars[eq] != "=") eq <- eq + 1
    if (eq > length(chars)) break
    name <- tolower(trimws(paste(chars[i:(eq - 1)], collapse = "")))
    j <- eq + 1
    while (j <= length(chars) && grepl("[[:space:]]", chars[j])) j <- j + 1
    if (chars[j] == "{") {
      end <- matching_brace(chars, j)
      value <- paste(chars[seq_len(end - j - 1) + j], collapse = "")
    } else if (chars[j] == "\"") {
      end <- j + 1
      while (end <= length(chars) && chars[end] != "\"") end <- end + 1
      value <- paste(chars[seq_len(end - j - 1) + j], collapse = "")
    } else {
      end <- j
      while (end <= length(chars) && chars[end] != ",") end <- end + 1
      value <- trimws(paste(chars[j:(end - 1)], collapse = ""))
      end <- end - 1
    }
    fields[[name]] <- gsub("\\s+", " ", trimws(value))
    i <- end + 1
  }
  list(type = type, key = key, fields = fields)
}

`%|NA|%` <- function(x, y) if (is.na(x)) y else x
