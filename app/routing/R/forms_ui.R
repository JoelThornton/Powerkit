# The input screen for an end point (R/forms.R has the logic).

field_input_id <- function(f) paste0("f_", f$id)

# Curated labels keep units and analysis meaning; never trim by punctuation.
compact_field_label <- function(f) {
  if (identical(f$id, "power") && identical(f$label, "Target power")) return("Power (1 - beta)")
  if (identical(f$id, "n") && identical(f$label, "Number of participants analysed")) return("Total analysed N")
  labels <- c(goal = "Analysis goal", power_reason = "Power rationale", alpha = "Significance level",
    alpha_reason = "Alpha rationale", alternative = "Tail(s)", alternative_reason = "One-sided test rationale",
    effect_units = "Effect-size input", d = "Standardised difference (d)", dz = "Standardised change (dz)",
    welch_sd_ratio = "SD ratio (group 2 / group 1)", just_type = "Effect-size source",
    just_source = "Effect-size rationale", just_adjustment = "Effect adjustment", just_other = "Other values' sources",
    conv_from = "Effect-size conversion")
  if (f$id %in% names(labels)) unname(labels[[f$id]]) else NULL
}

# A field's name in the "still needed" line: its short label, without the
# layout after a colon or the symbol in brackets, in lower case unless it
# starts with an abbreviation.
needed_name <- function(f) {
  name <- switch(f$id, goal = "your goal", alternative = "the test's direction", just_type = "where the effect size comes from",
    compact_field_label(f) %||% table_grid_label(f$label %||% f$id))
  name <- trimws(sub("\\s*\\(.*$", "", sub(":.*$", "", name)))
  if (!grepl("^[A-Z]{2}", name)) name <- paste0(tolower(substr(name, 1, 1)), substring(name, 2))
  name
}

# Identify the calculation's captured test, not a subsequently edited selector.
# A selector hidden by the other answers does not name the test (the
# regression card's coefficient test, when the question is an R-squared).
selected_method_label <- function(spec, fields, values = NULL) {
  for (f in fields) if (identical(f$path, "target_test.method") && (is.null(values) || field_applies(f, values)) &&
      isTRUE(spec$target_test$method %in% names(f$choices))) return(f$choices[[spec$target_test$method]])
  NULL
}

# One field: its label, the input, and where its default comes from. A
# default's source and the group's hints are linked to the input with
# aria-describedby while their guidance is open; error links stay active.
field_ui <- function(f, value, described_by = character()) {
  id <- field_input_id(f)
  # One convention (22 October 2026): everything is needed unless marked
  # optional. Effect sizes start empty; the box itself shows that.
  label <- if (field_is_optional(f) || !is.null(f$name_default)) paste0(f$label, " (optional)") else f$label
  # The label is the same with explanations on or off (17 November 2026);
  # compact_field_label() names the field only in the "still needed" line.
  # A table's label names what goes in it; the line-by-line layout it
  # also describes is shown only when typing it as text (R/table-grid.R).
  if (identical(f$type, "table")) label <- table_grid_label(label)
  # Cell boxes named by the levels typed above (named_labels_js).
  if (length(f$label_names)) {
    names_to <- lapply(f$label_names, function(x) paste0("f_", x))
    label <- tags$span(class = "named-label", `data-template` = label,
      `data-names` = as.character(jsonlite::toJSON(names_to, auto_unbox = TRUE)), label)
  }
  source_id <- paste0(id, "_default")
  help_id <- paste0(id, "_help")
  if (!is.null(f$help)) described_by <- c(if (is.null(f$prompt) && !is.null(help_lead(f$help))) paste0(help_id, "_lead"), help_id, described_by)
  if (!is.null(f$default_source) && !is.null(f[["default"]]) && !identical(f$type, "select")) described_by <- c(described_by, source_id)
  current <- if (is.null(value) || length(value) == 0) "" else as.character(value)
  input <- switch(
    f$type,
    scenario_library = scenario_library_ui(f, current),
    select = {
      sel <- selectInput(id, label, choices = c("Choose one" = "", stats::setNames(names(f$choices), unlist(f$choices))),
                         selected = current, selectize = FALSE, width = "100%")
      # A row of buttons in place of the menu (R/choice-buttons.R).
      if (isTRUE(f$buttons)) htmltools::tagInsertChildren(sel, choice_buttons_ui(f), after = 1) else sel
    },
    # The labelled grid (R/table-grid.R) sits between the label and the
    # text box it fills in.
    table = htmltools::tagInsertChildren(textAreaInput(id, label, value = current, rows = 4, width = "100%"), table_grid_ui(f), after = 1),
    textInput(id, label, value = current, width = "100%", placeholder = f$name_default)
  )
  # Attributes on the input element itself.
  attrs <- list(`aria-describedby` = if (length(described_by)) paste(described_by, collapse = " "))
  if (length(described_by)) attrs[["data-guidance-describedby"]] <- paste(described_by, collapse = " ")
  if (isTRUE(f$required) || isTRUE(f$effect)) attrs$`aria-required` <- "true"
  # Counted by the "still needed" line in the action bar (needed_js), by
  # the same rule as form_problems(): an effect size may stay empty for the
  # goals in its `optional_for`, or with no effect size to justify
  # (effect_optional()).
  if (isTRUE(f$effect)) {
    attrs$`data-needed` <- "effect"
    if (length(f$optional_for)) attrs$`data-optional-for` <- paste(f$optional_for, collapse = " ")
  } else if (isTRUE(f$required) || !is.null(f$needed_for) || !is.null(f$needed_if_just)) {
    attrs$`data-needed` <- "yes"
  }
  # The name the "still needed" line gives it (C-02, 12 November 2026).
  if (!is.null(attrs$`data-needed`)) attrs$`data-needed-name` <- needed_name(f)
  if (identical(f$type, "number")) attrs$inputmode <- "decimal"
  attrs <- attrs[!vapply(attrs, is.null, logical(1))]
  tag_name <- switch(f$type, select = "select", table = "textarea", "input")
  input <- add_attrs_to_first(input, tag_name, attrs)
  # A conventional value that starts empty (8 November 2026): one click
  # fills it in, so choosing it stays the user's act (`usual`).
  shortcuts <- f$shortcuts %||% f$usual
  usual <- if (length(shortcuts)) div(class = "usual-values", lapply(seq_along(shortcuts), function(i) {
    value <- shortcuts[[i]]
    tags$button(type = "button", class = "btn btn-sm btn-outline-secondary usual-value",
    id = paste0(id, "_usual", if (i > 1) paste0("_", i)), `data-target` = id, `data-value` = as.character(value),
    onclick = "var e = document.getElementById(this.getAttribute('data-target')); e.value = this.getAttribute('data-value'); e.dispatchEvent(new Event('input', {bubbles: true})); e.dispatchEvent(new Event('change', {bubbles: true})); e.focus();",
    if (!is.null(f$shortcut_labels)) f$shortcut_labels[[i]] else if (!is.null(f$shortcuts)) sprintf("%s%%", format(100 * value)) else f$usual_label %||% sprintf("Use %s", value))
  }))
  # One line of help in view, the rest behind the field's info button
  # (design review D-11, 12 November 2026): the field's prompt if it has
  # one, otherwise the first sentence of its help. The fold is closed in
  # both explanation modes; with explanations off the line folds too.
  lead <- if (is.null(f$prompt)) help_lead(f$help)
  rest <- if (!is.null(lead)) help_rest(f$help) else f$help
  # A select's starting value shows as selected, so its source adds no
  # line; a field with nothing else to say gets no info button (an empty
  # one opened onto a blank box, 22 November 2026).
  source_line <- !is.null(f$default_source) && !is.null(f[["default"]]) && !identical(f$type, "select")
  more <- if (!is.null(f$help) || source_line || !is.null(input_guide(f))) explanation_ui(
      paste0(id, "_info"), f$label, class = "field-more",
      if (!is.null(lead)) div(class = "field-help field-lead-copy", lead),
      if (!is.null(f$help)) div(id = help_id, class = "field-help", rest %||% ""),
      input_guide_ui(f),
    # Shown only where a number is filled in to start with: a line about an
    # empty box or a pre-selected choice describes the app, not the study
    # (11 November 2026).
    if (source_line) div(id = source_id, class = "default-source", title = f$default_source,
      # A choice's default is already shown selected, so only its source is
      # added (naming it again garbled the sentence).
      if (!is.null(f[["default"]]) && !identical(f$type, "select")) sprintf("Starts at %s: %s.", f$choices[[as.character(f[["default"]])]] %||% f[["default"]], short_source(f$default_source)) else if (identical(f$type, "select") && !is.null(f[["default"]])) paste0("Selected to start with: ", short_source(f$default_source), ".")
      else paste0(short_source(f$default_source), ".")
    ))
  # The info button sits just after the label, and opens below it.
  beside_label <- !is.null(more) && inherits(input, "shiny.tag") && length(input$children) &&
    inherits(input$children[[1]], "shiny.tag") && identical(input$children[[1]]$name, "label")
  if (beside_label) input <- htmltools::tagInsertChildren(input, more, after = 1)
  field <- div(
    class = paste("form-field", if (isTRUE(f$effect)) "effect-field", if (beside_label) "has-field-more"),
    input,
    usual,
    if (!is.null(f$prompt)) div(id = paste0(id, "_prompt"), class = "field-prompt small", f$prompt),
    if (!is.null(lead)) div(id = paste0(help_id, "_lead"), class = "field-help field-lead", lead),
    if (!beside_label) more
  )
  # The uncertainty about an effect, read as a range (5 November 2026): an
  # SD around the effect entered is about 95% sure to hold the effect
  # within 1.96 SDs of it (a normal design prior).
  if (!is.null(f$range_reading)) field <- tagList(field, p(class = "field-reading small", id = paste0(id, "_reading"), `aria-live` = "polite"),
    tags$script(HTML(sprintf("(function() {
  var means = %s, sd = '%s', out = '%s_reading';
  function update() {
    var el = document.getElementById(out); if (!el) return;
    var s = parseFloat((document.getElementById(sd) || {}).value), m = NaN;
    means.forEach(function(id) { var e = document.getElementById(id); if (e && e.offsetParent !== null && !isNaN(parseFloat(e.value))) m = parseFloat(e.value); });
    if (isNaN(s) || isNaN(m)) { el.textContent = ''; return; }
    if (s === 0) { el.textContent = 'You are planning for exactly ' + m + '.'; return; }
    var lo = (m - 1.96 * s).toFixed(2), hi = (m + 1.96 * s).toFixed(2);
    el.textContent = 'In words: you are about 95%% sure the true effect is between ' + lo + ' and ' + hi + '.';
  }
  document.addEventListener('input', update); document.addEventListener('change', update);
  setTimeout(update, 0);
})();", jsonlite::toJSON(paste0("f_", unlist(f$range_reading))), id, id))))
  # Choices offered only with some other answers (`choices_shown_if`):
  # hidden in the browser as the other answers change, and refused by
  # form_problems() if chosen anyway.
  if (!is.null(f$choices_shown_if)) field <- tagList(field, tags$script(HTML(sprintf("(function() {
  var id = '%s', rules = %s;
  function update() {
    var el = document.getElementById(id); if (!el || !window.Shiny || !Shiny.shinyapp) return;
    var input = Shiny.shinyapp.$inputValues;
    Array.prototype.forEach.call(el.options, function(o) {
      if (!(o.value in rules)) return;
      var ok = true; try { ok = (new Function('input', 'return ' + rules[o.value]))(input); } catch (e) {}
      o.hidden = !ok; o.disabled = !ok;
      if (!ok && el.value === o.value) { el.value = ''; el.dispatchEvent(new Event('change', {bubbles: true})); }
    });
  }
  document.addEventListener('change', function() { setTimeout(update, 0); });
  document.addEventListener('shiny:connected', update);
  setTimeout(update, 0);
})();", id, jsonlite::toJSON(lapply(f$choices_shown_if, function(cond) shown_if_js(list(shown_if = cond))), auto_unbox = TRUE)))))
  # A note for each choice that needs one, shown when it is chosen (the
  # claim's choices).
  if (!is.null(f$choice_notes)) field <- tagList(field, lapply(names(f$choice_notes), function(k) {
    conditionalPanel(sprintf("input.%s == '%s'", id, k),
      explanation_ui(paste0(id, "_choice_", k), "About this choice", p(class = "group-note choice-note", f$choice_notes[[k]]), class = "field-more choice-more"))
  }))
  # Labs' one way in: a line under the effect size's source, for people
  # basing it on a previous study (R/labs.R).
  if (identical(f$id, "just_type")) field <- tagList(field, observed_power_warning_ui(), labs_signpost_ui())
  # A reported t or F can be pasted as the paper prints it, once t or F is
  # chosen (23 November 2026; it was at the top of the screen).
  if (identical(f$id, "conv_from")) field <- tagList(field, conditionalPanel(sprintf("input.%s == 't' || input.%s == 'F'", id, id), class = "reported-import", published_import_ui()))
  # Fields needed only for some goals (power, N) appear when that goal is
  # chosen, instead of saying which goals need them.
  # (`shown_for_goals`: the same for an optional field, such as the reason
  # for the target power.)
  # A field most people leave as it starts sits under one closed line
  # (`fold`), open when it holds something other than its starting value.
  # A reason for a value, for the write-up, is one line until opened (D-11).
  if (is.null(f$fold) && grepl("_reason$", f$id) && !identical(f$type, "select")) f$fold <- "Add a reason for the write-up (optional)"
  if (!is.null(f$fold)) {
    changed <- !blank(value) && !identical(as.character(value), as.character(f[["default"]] %||% ""))
    field <- tags$details(class = "field-fold", open = if (changed) NA, tags$summary(f$fold), field)
  }
  goals <- f$needed_for %||% f$shown_for_goals
  if (!is.null(goals)) {
    field <- conditionalPanel(paste(sprintf("input.f_goal == '%s'", goals), collapse = " || "), field)
  }
  if (is.null(f$shown_if)) return(field)
  # Shown or hidden in the browser as the other choices change; the server
  # ignores a hidden field's value (field_applies()).
  conditionalPanel(shown_if_js(f), field)
}

# A field's help in two parts (D-11): the first sentence, shown under the
# field, and the rest, behind its info button. Help of one sentence is all
# lead.
help_lead <- function(help) {
  if (is.null(help) || !nzchar(trimws(help))) return(NULL)
  parts <- help_sentences(help)
  parts[[1]]
}
help_rest <- function(help) {
  parts <- help_sentences(help)
  if (length(parts) < 2) return(NULL)
  paste(parts[-1], collapse = " ")
}
# Splits after a full stop, question or exclamation mark followed by a space
# and a capital letter or opening quote, so "e.g. 0.8" and "(0.8 means
# 80%)." don't split a sentence.
help_sentences <- function(help) {
  x <- trimws(help)
  parts <- strsplit(x, "(?<=[.!?])\\s+(?=[A-Z\u201c\"])", perl = TRUE)[[1]]
  parts[nzchar(parts)]
}

# Adds `attrs` to the first element named `tag_name` inside `tag`, e.g.
# the <input> in a textInput(). Walks the tags directly: htmltools'
# tagQuery() did the same but took a fifth of the time to build a screen.
add_attrs_to_first <- function(tag, tag_name, attrs) {
  found <- FALSE
  walk <- function(x) {
    if (found || !inherits(x, "shiny.tag")) return(x)
    if (identical(x$name, tag_name)) {
      found <<- TRUE
      return(do.call(htmltools::tagAppendAttributes, c(list(x), attrs)))
    }
    for (i in seq_along(x$children)) x$children[[i]] <- walk(x$children[[i]])
    x
  }
  walk(tag)
}

# A field's or a group's `shown_if` as a condition for the browser.
shown_if_js <- function(item) {
  condition <- vapply(shown_if_conditions(item), function(cond) {
    if (!is.null(cond$any)) return(paste0("(", paste(vapply(cond$any,
      function(x) shown_if_js(list(shown_if = x)), character(1)), collapse = " || "), ")"))
    other <- sprintf("input.%s", field_input_id(list(id = cond$field)))
    if (!is.null(cond[["is_one_of"]])) return(sprintf("[%s].indexOf(%s || '') >= 0", paste0("'", cond[["is_one_of"]], "'", collapse = ", "), other))
    if (!is.null(cond[["is_not_one_of"]])) return(sprintf("[%s].indexOf(%s || '') < 0", paste0("'", cond[["is_not_one_of"]], "'", collapse = ", "), other))
    if (!is.null(cond[["is"]])) sprintf("%s == '%s'", other, cond[["is"]]) else sprintf("%s != '%s'", other, cond[["is_not"]])
  }, character(1))
  paste(condition, collapse = " && ")
}

# Where a default comes from, without the function calls and version
# numbers in brackets: "pwr's default (pwr.t.test(sig.level = 0.05), pwr
# 1.3-0)" reads "pwr's default". The full text is the line's tooltip, and
# the R script, write-up and project file keep it.
short_source <- function(text) {
  repeat {
    shorter <- gsub("\\s*\\([^()]*\\)", "", text)
    if (identical(shorter, text)) break
    text <- shorter
  }
  trimws(text)
}

# A group of fields: a fieldset whose legend is the card's "What you would
# enter" line (or the group's title), with that line's plain-English hints.
group_ui <- function(tree, g, values, index) {
  # Kept as HTML (cached_html(), R/ui.R): the same group with the same
  # values gives the same HTML.
  own_values <- lapply(g$fields, function(f) values[[f$id]])
  cached_html(list("form_group", g, own_values, index, tree$glossary), function() group_ui_build(tree, g, values, index))
}
# A box with one question whose heading only restates it ("Your
# hypothesis" over "Which directions will your statistical decision
# test?", "Random seed" over "Random seed") keeps the heading for screen
# readers only (22 November 2026). It counts as a restatement when the
# question asks it as a question, or when most of the heading's words are
# in the question; a heading that adds something (which group is the
# reference) stays.
legend_repeats_question <- function(legend, g) {
  if (identical(legend, "What you want to find out")) return(TRUE)
  always <- Filter(function(f) is.null(f$shown_if), g$fields)
  if (length(always) != 1 || is.null(always[[1]]$label) || grepl("reference", legend, fixed = TRUE)) return(FALSE)
  label <- always[[1]]$label
  if (grepl("\\?$", label)) return(TRUE)
  stop <- c("the", "a", "an", "of", "in", "each", "your", "you", "to", "and", "or", "s", "will", "be", "for", "is", "are",
    "how", "what", "which", "many", "name", "names", "number", "do", "does", "have", "i", "it", "its", "this", "with",
    "per", "by", "as", "optional", "same", "one", "on", "there")
  words <- function(x) {
    w <- setdiff(unique(strsplit(gsub("[^a-z ]", " ", tolower(x)), " +")[[1]]), c(stop, ""))
    sub("s$", "", w)
  }
  head <- words(legend)
  !length(head) || mean(head %in% words(label)) >= 0.6
}

effect_box_legend <- function(legend, g) {
  labels <- vapply(g$fields, function(f) f$label %||% "", character(1))
  if (is.null(legend) || !any(grepl("^How you\u2019?'?ll give", labels))) return(legend)
  if (grepl(":", legend, fixed = TRUE)) return(sub(":.*$", "", legend))
  if (grepl(", or ", legend, fixed = TRUE)) return("The effect")
  legend
}

# A box note that only some goals need (`note_goals`) appears only when
# one of them is chosen (22 November 2026).
note_for_goals <- function(goals, ui) {
  if (is.null(goals)) return(ui)
  conditionalPanel(paste(sprintf("input.f_goal == '%s'", goals), collapse = " || "), ui)
}

group_ui_build <- function(tree, g, values, index) {
  legend <- g$input %||% g$title
  # The card lists every test version in one line ("Student's or Welch's
  # t-test, the Mann-Whitney ... or a minimum-effect test"); as the box's
  # heading that reads as a list, not a question, so the box led by the
  # test-version choice is headed plainly. Its terms stay explained.
  if (length(g$fields) && identical(g$fields[[1]]$label, "Test version")) legend <- "Which test you'll run"
  # A box whose first question is how you'll give the effect lists the
  # same forms that choice offers, so its heading names only what it is
  # ("The effect", or the part before a colon) (22 November 2026).
  legend <- effect_box_legend(legend, g)
  hint_id <- sprintf("group-%d-hints", index)
  hints <- if (!is.null(g$input)) glossary_for(tree, g$input) else list()
  # In the order the heading names them, so the test box's notes read in
  # the order of its choices (23 November 2026).
  if (length(hints) > 1) hints <- hints[order(vapply(hints, function(h) regexpr(h$pattern, g$input, ignore.case = TRUE, perl = TRUE)[[1]], numeric(1)))]
  is_test_box <- identical(legend, "Which test you'll run")
  # Short name fields sit two to a row on wider screens; a legend that
  # repeats its section's title is kept for screen readers only.
  names_only <- length(g$fields) > 1 && all(vapply(g$fields, function(f) identical(f$type, "text") && grepl("_(label|level[0-9]*|levels)$", f$id), logical(1)))
  # A group that only some choices need (`shown_if`, as on a field; its
  # fields carry the same condition, so the server ignores them too).
  box <- tags$fieldset(
    class = paste("form-group-box", if (names_only) "form-group-names", if (is_test_box) "form-group-test"),
    tags$legend(class = if (legend_repeats_question(legend, g)) "visually-hidden" else "h6",
      legend),
    # The group's info button sits beside its heading, as a field's does
    # beside its label, rather than repeating the heading as a link.
    if (!is.null(g$note) || !is.null(g$note_more)) note_for_goals(g$note_goals, explanation_ui(sprintf("group-%d-info", index), legend, class = "group-more",
      if (!is.null(g$note)) p(class = "group-note", g$note),
      if (!is.null(g$note_more)) p(class = "group-note", g$note_more))),
    # Routine notes follow explanation mode; required-input prompts and
    # scientific warnings are rendered separately and remain visible.
    # The summary names its terms, so that two of these on one screen
    # don't read as the same link twice (16 November 2026).
    # The box's terms are one of its explanations (22 November 2026): an
    # info button in view, and behind the box's corner button with
    # explanations off, rather than a fold of their own.
    # The test box's terms are its choices, so its link says what they
    # explain (23 November 2026).
    if (length(hints)) explanation_ui(sprintf("group-%d-terms", index), if (is_test_box) "How these tests differ" else terms_summary(vapply(hints, `[[`, "", "term")),
      class = "field-more terms-more",
      div(id = hint_id, class = "form-terms-list", lapply(hints, function(h) div(class = "hint", tags$dfn(h$term, .noWS = "after"), ": ", h$hint)))),
    if (names_only) names_rows_ui(g$fields, function(f) field_ui(f, values[[f$id]] %||% f[["default"]], if (length(hints)) hint_id else character()))
    else lapply(g$fields, function(f) field_ui(f, values[[f$id]] %||% f[["default"]], if (length(hints)) hint_id else character()))
  )
  # Names that are all optional fold away (1 November 2026): they only
  # label the result and the write-up. Open when one is filled in.
  if (names_only && all(vapply(g$fields, function(f) field_is_optional(f) || !is.null(f$name_default), logical(1)))) {
    filled <- any(vapply(g$fields, function(f) { v <- values[[f$id]]; !is.null(v) && length(v) > 0 && nzchar(as.character(v)) }, logical(1)))
    box$children[[1]] <- htmltools::tagAppendAttributes(box$children[[1]], class = "visually-hidden")
    box <- tags$details(class = "form-names", open = if (filled) NA,
      tags$summary(tags$span(class = "form-names-title", paste0(legend, " (optional)")),
        tags$span(class = "form-names-note", "Used to label the result and the write-up.")),
      box)
  }
  if (!is.null(g$shown_if)) return(conditionalPanel(shown_if_js(g), box))
  # A group whose fields are all shown only for some choices is hidden
  # with them, so no empty heading is left (5 November 2026).
  shown <- group_shown_js(g)
  if (is.null(shown)) box else conditionalPanel(shown, box)
}

# A names box's fields in rows (2 December 2026): a factor with its levels
# on one row, and the names of single variables (outcome, mediator,
# moderator) together on another. Filled two to a row in turn, a factor's
# name and its levels zig-zagged between the columns.
names_rows_ui <- function(fields, render) {
  variable <- sub("_(label|level[0-9]*|levels)$", "", vapply(fields, `[[`, "", "id"))
  has_levels <- variable %in% variable[grepl("_(level[0-9]*|levels)$", vapply(fields, `[[`, "", "id"))]
  # Consecutive variables without levels share a row.
  row_key <- ifelse(has_levels, variable, "")
  run <- cumsum(c(TRUE, utils::tail(row_key, -1) != utils::head(row_key, -1)))
  lapply(split(seq_along(fields), run), function(i) div(class = "names-row", lapply(fields[i], render)))
}

# Which boxes take the effect size, in one line under the effect
# section's title (17 November 2026): a box with an effect field, named by its heading in quotes, so the line stays true
# whatever the heading says. Labelling each such box "Effect size: ..."
# was wrong for boxes of SDs, correlations between conditions or variance
# components, which feed the calculation but aren't the effect.
effect_boxes_ui <- function(groups) {
  # A box counts when an effect field in it shows with the screen's
  # default answers (the one-way ANOVA's SD box shows for every test,
  # through fields that each depend on the test chosen).
  defaults <- list()
  for (f in form_fields(groups)) if (!is.null(f[["default"]])) defaults[[f$id]] <- f[["default"]]
  boxes <- Filter(function(g) identical(form_section(g), "effect") && is.null(g$shown_if) &&
    !any(vapply(g$fields, function(f) isTRUE(f$route_question), logical(1))) &&
    any(vapply(g$fields, function(f) isTRUE(f$effect) && field_applies(f, defaults), logical(1))), groups)
  names <- unique(vapply(boxes, function(g) g$input %||% g$title %||% "", character(1)))
  names <- names[nzchar(names)]
  if (length(names) < 2) return(NULL)
  quoted <- paste0("\u201c", names, "\u201d")
  list_text <- paste(paste(quoted[-length(quoted)], collapse = ", "), "and", quoted[length(quoted)])
  line <- p(class = "effect-boxes", sprintf("For this analysis, the effect size is set by what you enter in the boxes headed %s.", list_text))
  # Given as an effect size from earlier work, those boxes are hidden.
  route <- Filter(function(f) isTRUE(f$route_question), form_fields(groups))
  if (length(route)) return(conditionalPanel(sprintf("input.%s != 'eta_squared'", field_input_id(route[[1]])), line))
  line
}

# Screens where the effect can be given as means and an SD: the ANOVAs and
# ANCOVAs ("How you'll give the effect", with_eta_squared()) and the
# t-tests in the measure's own units.
implied_effect_shown <- function(fields, base = list()) {
  # Designs whose other numbers give a quantity worth seeing (I-17 to
  # I-23): mediation's indirect effects, two proportions' odds ratio, a
  # table's Cohen's w, a MANOVA's Pillai's V, a cluster trial's design
  # effect, a 2 x 2 logistic table's interaction odds ratio, the variance
  # tests' variances from the SDs entered.
  if (isTRUE(base$design %in% c("mediation", "cluster_trial", "survival")) ||
      isTRUE(base$template %in% c("two_proportions", "chi_square_independence", "chi_square_gof", "manova", "mcnemar",
        "one_variance", "two_variances", "paired_variances")) ||
      (identical(base$design, "logistic_regression") && identical(base$template, "factorial"))) return(TRUE)
  any(vapply(fields, function(f) isTRUE(f$route_question) ||
    (identical(f$id, "effect_units") && "raw" %in% names(f$choices) && grepl("^population\\.metric$", f$path %||% "")), logical(1)))
}

implied_effect_ui <- function() div(class = "implied-effect", role = "status", `aria-live` = "polite", uiOutput("implied_effect"))

# The line itself, from the engine's implied_effect_size(); `values` are the
# screen's answers. Empty when the effect is entered as an effect size
# directly, and a prompt while the means and SD are incomplete.
implied_effect_text <- function(implied, values) {
  route <- values$metric %||% values$effect_units %||% ""
  by_means <- route %in% c("raw", "standardised") && (!is.null(values$metric) || identical(route, "raw"))
  if (is.null(implied)) {
    if (!by_means) return(NULL)
    return(p(class = "implied-effect-waiting", "Once the means and SD are filled in, the effect size they give appears here."))
  }
  number <- function(x, digits) formatC(x, format = "f", digits = digits)
  # Other quantities the numbers give (mediation, proportions, tables,
  # MANOVA, cluster trials): shown whatever the route.
  if (identical(implied$kind, "derived")) {
    parts <- vapply(implied$items, function(i) sprintf("%s = %s", i$name, number(i$value, if (abs(i$value) < 0.1) 3 else 2)), "")
    return(p(tags$strong("From these numbers: "), paste0(paste(parts, collapse = "; "), ".")))
  }
  if (identical(implied$given, "eta_squared")) {
    if (!identical(route, "eta_squared")) return(NULL)
    return(p(tags$strong("Your effect size: "), sprintf("a partial eta-squared of %s is Cohen's f = %s.",
      number(implied$eta_squared, 3), number(implied$value, 2))))
  }
  if (!by_means) return(NULL)
  if (is.null(implied$eta_squared)) {
    return(p(tags$strong("Your effect size: "), sprintf("these means and SD give %s = %s.", implied$name, number(implied$value, 2))))
  }
  p(tags$strong("Your effect size: "), sprintf("these means and SD give Cohen's f = %s (partial eta-squared %s) for the effect you test%s%s.",
    number(implied$value, 2), number(implied$eta_squared, 3),
    if (isTRUE(implied$adjusted)) ", after adjusting for the covariates" else "",
    if (isTRUE(implied$equal_groups)) ", with equal groups" else ""))
}

# The browser condition under which at least one of a group's fields is
# shown; NULL when some field is always shown.
group_shown_js <- function(g) {
  parts <- vapply(g$fields, function(f) {
    goals <- f$needed_for %||% f$shown_for_goals
    if (is.null(goals) && is.null(f$shown_if)) return(NA_character_)
    conds <- c(if (!is.null(goals)) paste0("(", paste(sprintf("input.f_goal == '%s'", goals), collapse = " || "), ")"),
      if (!is.null(f$shown_if)) paste0("(", shown_if_js(f), ")"))
    paste(conds, collapse = " && ")
  }, character(1))
  if (!length(parts) || anyNA(parts)) return(NULL)
  paste0("(", paste(unique(parts), collapse = ") || ("), ")")
}

# The whole screen. `values` keeps what the user typed when the screen is
# redrawn (e.g. after changing the number of mediators).
form_ui <- function(tree, forms, ep_id, groups, values = list(), history = list(), from_plan = FALSE, carried = NULL) {
  ep <- tree$endpoints[[ep_id]]
  tagList(
    screen_nav_ui("form_back", if (from_plan) "Back to my plan" else "Back to the card"),
    trail_ui(history, tree),
    div(class = "card-eid", hidden = NA, `aria-hidden` = "true", ep_id),
    h2(name_swap(paste0("Your values: ", ep$plain_name), technical_name(ep))),
    # The analysis's standard name, as on its card, so that with
    # explanations on the screen still says which analysis it plans
    # (17 November 2026); with them off the heading is that name.
    if (!identical(ep$plain_name, technical_name(ep))) p(class = "standard-name", "Standard name: ", tags$strong(technical_name(ep))),
    # The label alone: how far the checks have got is on the card and
    # under the result's "Checks for this analysis in general" (15
    # November 2026), not between the person and the form.
    if (identical(ep$status, "runs_validation_in_progress")) div(class = "validation-line",
      tags$span(class = "badge-progress", "Validation in progress")),
    carried,
    uiOutput("selected_evidence"),
    if (!is.null(forms$forms[[ep_id]]$scope_note)) p(class = "analysis-scope-note", forms$forms[[ep_id]]$scope_note),
    placeholders_at(tree, "form"),
    form_sections_ui(tree, groups, values, forms$forms[[ep_id]]),
    action_bar(
      tags$button(type = "button", id = "form_needed", class = "btn btn-link form-needed", hidden = NA,
        `aria-live` = "polite", onclick = "pkGoToNeeded()"),
      actionButton("form_copy", "Copy answers as text", class = "btn btn-outline-primary"),
      actionButton("form_check", "Calculate", class = "btn btn-primary")
    ),
    # Saving a draft is a secondary action, so it sits after the fields
    # rather than above them.
    div(class = "form-draft-save mt-3", download_button("download_draft", "Save answers so far", class = "btn btn-outline-secondary"),
      share_link_ui("draft"),
      p(class = "hint", "Saves your answers so far to a file you can reopen from the start screen. Share, at the top, puts them in a link instead.")),
    div(id = "copy-status", class = "visually-hidden", `aria-live` = "polite"),
    uiOutput("form_copy_text"),
    uiOutput("form_result")
  )
}

# What the check found: the problems to fix, or the checked spec with a
# "calculation not wired in yet" panel.
form_result_ui <- function(ep, local_problems, check, spec = NULL) {
  if (length(local_problems)) {
    return(div(class = "form-problems", role = "alert", tabindex = "-1",
      h3(class = "h5", sprintf("%d thing%s to fix", length(local_problems), if (length(local_problems) == 1) "" else "s")),
      tags$ul(lapply(local_problems, tags$li))))
  }
  if (identical(check$status, "unavailable")) {
    return(div(class = "form-problems", role = "status", tabindex = "-1",
      h3(class = "h5", "The spec is complete, but it couldn't be checked here"),
      p("Checking and calculating need powerkit's engine, which isn't installed where this prototype is running. ",
        "To install it with everything it needs, start Powerkit with run_powerkit.R instead ",
        "(the steps are in docs/run-it-yourself.md), or use the online app.")))
  }
  if (identical(check$status, "problems")) {
    return(div(class = "form-problems", role = "alert", tabindex = "-1",
      h3(class = "h5", "powerkit's checker found a problem"),
      tags$ul(lapply(check$problems, tags$li)),
      p(class = "small", "These messages come from powerkit's engine, which checks every design before calculating it.")))
  }
  div(class = "engine-placeholder not-wired", role = "status", tabindex = "-1",
    h3(class = "h5", "Calculation not wired in yet"),
    p("Your answers make a valid design spec: powerkit's checker accepted it. The calculation for this design isn't wired into the prototype yet; in the full app this spec would go to powerkit's engine."),
    if (length(check$advice)) tagList(p(tags$strong("Notes from the checker:")), tags$ul(lapply(check$advice, tags$li))),
    tags$details(tags$summary("The checked design spec (JSON)"), tags$pre(class = "spec-json", spec_json(spec)))
  )
}

# The card's next step, pinned to the bottom of the window: "Enter your
# values" where the end point has an input screen (Back and Start again are
# at the top of the screen, screen_nav_ui()).
card_nav_ui <- function(forms, ep_id) {
  if (!has_form(forms, ep_id)) return(NULL)
  action_bar(pick_button("Enter your values \u2192", "form", class = "btn btn-primary btn-lg"))
}

# Observed power (judgement call 3.1, decided 22 October 2026: warn and
# allow). Shown as soon as the source is chosen; the engine's checker gives
# the same warning with the result.
observed_power_warning_ui <- function() {
  conditionalPanel("input.f_just_type == 'own_study_result'",
    div(class = "observed-power-warning", role = "note",
      tags$strong("Observed power is widely discouraged. "),
      "Power calculated from a finished study's own effect is a post hoc power analysis, and ",
      "\u201cpost hoc power analyses are useless at best, misleading at worst\u201d ",
      "(Rubin, 2025, p. 14, citing Dziak et al., 2020). Use it only if you have to, for example if a reviewer asks, ",
      "and say how it was calculated. To plan a new study, choose where your expected effect comes from."))
}

# Sections of the input screen (22 October 2026) ---------------------------

# The same groups as form_groups(), in four parts: what you want to find
# out (asked first, as it decides which other fields are needed), your
# study and hypothesis, your effect size and where it comes from (kept
# together: powerkit's main question), and the settings that start at a
# tool's default, folded into one line that shows their values. The spec,
# project files and write-up don't depend on this order.
form_section <- function(g) {
  ids <- vapply(g$fields, `[[`, "", "id")
  # The claim is in view (12 November 2026): it can change the
  # significance level or the power each test needs.
  if (identical(g$title, "Your claim")) return("study")
  if ("goal" %in% ids) return("goal")
  if (identical(g$title, "Simulation accuracy")) return("accuracy")
  if (identical(g$title, "Assumptions and named alternatives")) return("scenarios")
  # Choosing the estimate changes the scientific question, even when it
  # starts at a default. Keep it visible before its conditional inputs.
  # The scientific question only labels the planning document, so it folds
  # away below the study's section (8 November 2026).
  if ("research_question" %in% ids) return("question")
  if ("estimate" %in% ids || identical(g$title, "Which mediation analysis will you run?")) return("study")
  if ("guess" %in% ids) return("guess")
  # Which test you'll run is in view on every card that offers more than
  # one (8 November 2026), never folded into Settings.
  if (length(g$fields) && identical(g$fields[[1]]$label, "Test version") && length(g$fields[[1]]$choices) > 1) return("study")
  if ("just_type" %in% ids || any(vapply(g$fields, function(f) isTRUE(f$effect), logical(1)))) return("effect")
  starts_set <- vapply(g$fields, function(f) !is.null(f[["default"]]) || isTRUE(f$optional), logical(1))
  if (length(ids) && all(starts_set) && !"n_mediators" %in% ids) return("settings")
  "study"
}

# The card's "What you'll need" lines whose fields are all optional on the
# input screen (names that only label the result), so the card can say so.
optional_input_lines <- function(forms, ep_id) {
  if (is.null(forms) || is.null(forms$forms[[ep_id]])) return(character())
  groups <- Filter(function(g) !is.null(g$input) && length(g$fields) &&
    all(vapply(g$fields, function(f) field_is_optional(f) || !is.null(f$name_default), logical(1))), form_groups(forms, ep_id))
  vapply(groups, function(g) g$input, character(1))
}

field_is_optional <- function(f) {
  isTRUE(f$optional) && !grepl("optional|needed", f$label, ignore.case = TRUE)
}

# A choice's or value's short form for the settings line: up to the first
# colon or bracket ("Formula (pwr; ...): assumes ..." becomes "Formula").
setting_value_text <- function(f, value) {
  value <- if (is.null(value) || length(value) == 0 || identical(as.character(value), "")) NULL else as.character(value)
  # An empty optional value means "none", unless the field says what empty
  # stands for (an empty number of Monte Carlo draws is power4mome's 1,000).
  if (is.null(value)) return(f$empty_text %||% if (isTRUE(f$optional)) "none" else "not set")
  text <- if (identical(f$type, "select")) f$choices[[value]] %||% value else value
  trimws(sub("[:(].*$", "", text))
}

settings_summary_ui <- function(groups, values) {
  # Fields that depend on another choice (e.g. Welch's method) are left out
  # of the line; they show inside when that choice is made. The simulation
  # accuracy is the exception: it is named on the line whenever the
  # analysis is simulated, since it changes the result's precision.
  fields <- Filter(function(f) is.null(f$shown_if) || identical(f$id, "simulation_accuracy"),
    unlist(lapply(groups, `[[`, "fields"), recursive = FALSE))
  items <- lapply(fields, function(f) {
    # Short names for the common settings (12 November 2026), so the line
    # reads at a glance.
    name <- switch(f$id, allocation_ratio = "Group 2 / group 1", attrition = "Dropout", seed = "Seed",
      ci_draws = "Resamples", simulation_accuracy = "Simulation", trimws(sub("[:(;].*$", "", f$label)))
    item <- tags$span(class = "setting-item", paste0(name, ": "),
      tags$strong(`data-setting-for` = field_input_id(f), setting_value_text(f, values[[f$id]] %||% f[["default"]])))
    if (is.null(f$shown_if)) list(item) else list(tags$span(`data-display-if` = shown_if_js(f), `data-ns-prefix` = "", " \u00b7 ", item))
  })
  plain <- Filter(function(x) identical(x[[1]]$attribs$class, "setting-item"), items)
  conditional <- Filter(function(x) !identical(x[[1]]$attribs$class, "setting-item"), items)
  tagList(Reduce(function(a, b) tagList(a, " \u00b7 ", b), lapply(plain, `[[`, 1)), lapply(conditional, `[[`, 1))
}

form_sections_ui <- function(tree, groups, values, form = list()) {
  section <- vapply(groups, form_section, character(1))
  index <- seq_along(groups)
  part <- function(which) lapply(index[section == which], function(i) group_ui(tree, groups[[i]], values, i))
  # The effect size the means and SD give, shown as they are typed, just
  # before the question of where the numbers come from (28 November 2026).
  effect_part <- function() {
    source_at <- which(vapply(groups, function(g) any(vapply(g$fields, function(f) identical(f$id, "just_type"), logical(1))), logical(1)))
    shows <- implied_effect_shown(form_fields(groups), form$base)
    lapply(index[section == "effect"], function(i) tagList(
      if (shows && i %in% source_at) implied_effect_ui(),
      group_ui(tree, groups[[i]], values, i)))
  }
  # The simulation accuracy sits in Settings (22 November 2026): it is
  # used only when the analysis is simulated, and its choice is named on
  # the Settings line whenever it applies.
  settings <- groups[section %in% c("settings", "accuracy")]
  # Open when a setting has been changed from its default (e.g. a reopened
  # project), so a changed value is never hidden.
  changed <- any(vapply(unlist(lapply(settings, `[[`, "fields"), recursive = FALSE), function(f) {
    v <- values[[f$id]]
    !is.null(v) && length(v) && nzchar(as.character(v)) && !identical(as.character(v), as.character(f[["default"]] %||% ""))
  }, logical(1)))
  tagList(
    div(class = "form-section", h3(class = "h5 form-section-title", "1. Your goal"), part("goal")),
    planning_decision_ui(form),
    if (any(section == "study")) div(class = "form-section", h3(class = "h5 form-section-title", "2. Your study and hypothesis"), part("study")),
    if (any(section == "question")) tags$details(class = "form-question", open = if (nzchar(values$research_question %||% "")) NA,
      tags$summary("Your scientific question, for the report (optional)"), part("question")),
    div(class = "form-section form-section-effect", h3(class = "h5 form-section-title", sprintf("%d. Your effect size, and where it comes from", if (any(section == "study")) 3 else 2)),
      effect_unsure_ui(form),
      effect_waits_ui(form, groups),
      effect_help_ui(form, groups),
      effect_boxes_ui(groups),
      effect_part(),
      input_support_ui(form, form_fields(groups))),
    # The optional sections share one card, a row each (22 November 2026);
    # the Settings row keeps its summary of the choices that change the result.
    if (any(section %in% c("scenarios", "guess")) || length(settings)) div(class = "form-extras",
    if (any(section == "scenarios")) tags$details(class = "form-scenarios", tags$summary("Where your numbers come from, and other values to compare (optional)"), part("scenarios")),
    if (length(settings)) tags$details(class = "form-settings", open = if (changed) NA,
      tags$summary(tags$span(class = "form-settings-title", "Settings", .noWS = "after"), ": ",
        settings_summary_ui(settings, values), " \u00b7 ", tags$span(class = "form-settings-change", "Change")),
      part("settings"), part("accuracy")),
    if (any(section == "guess")) tags$details(class = "form-guess", tags$summary("Guess the answer first (optional)"), part("guess")))
  )
}

# How many needed answers are still empty, in the action bar, updated as
# the user types; clicking it moves to the first one. Only fields in view
# count (a field another choice hides isn't needed; one folded away in
# Settings is, and clicking opens it), by the same rule as
# form_problems(). The check still decides; this is a guide.
needed_js <- "
  window.pkNeededEmpty = function() {
    var value = function(id) { var el = document.getElementById(id); return el ? el.value : ''; };
    return Array.prototype.filter.call(document.querySelectorAll('#screen [data-needed]'), function(el) {
      // Hidden by another choice (a conditional panel); a field folded
      // away in Settings still counts.
      for (var a = el.parentElement; a; a = a.parentElement) {
        if (a.classList.contains('shiny-panel-conditional') && getComputedStyle(a).display === 'none') return false;
      }
      if (el.id === 'f_just_type' && /^sensitivity/.test(value('f_goal')) && el.querySelector('option[value=none]')) return false;
      var optionalFor = el.getAttribute('data-optional-for');
      if (optionalFor && (optionalFor.split(' ').indexOf(value('f_goal')) >= 0 || value('f_just_type') === 'none')) return false;
      return !el.value || !String(el.value).trim();
    });
  };
  window.pkUpdateNeeded = function() {
    var line = document.getElementById('form_needed');
    if (!line) return;
    var empty = pkNeededEmpty();
    line.hidden = false;
    // Names the first answers still needed (C-02), not only how many.
    var names = [];
    empty.forEach(function(el) { var n = el.getAttribute('data-needed-name'); if (n && names.indexOf(n) < 0) names.push(n); });
    var named = names.length === 0 ? '' : names.length <= 3 ? names.join(', ') :
      names.slice(0, 2).join(', ') + ' and ' + (names.length - 2) + ' more';
    line.textContent = empty.length === 0 ? 'Every needed answer is filled in' :
      (named ? 'Still needed: ' + named : (empty.length === 1 ? '1 answer still needed' : empty.length + ' answers still needed'));
    line.classList.toggle('form-needed-done', empty.length === 0);
    line.disabled = empty.length === 0;
    // Once asked for, the marks stay on the questions still empty and
    // clear as each is answered (or hidden by another choice).
    document.querySelectorAll('#screen .needs-answer').forEach(function(box) {
      var el = document.getElementById(box.getAttribute('data-needs-for'));
      if (!el || empty.indexOf(el) < 0) { box.classList.remove('needs-answer'); box.removeAttribute('data-needs-for'); }
    });
  };
  // The box each needed answer sits in (its field, or its row of buttons).
  var pkNeededBox = function(el) { return el.closest('.form-field') || el.closest('.form-group') || el.parentElement; };
  window.pkGoToNeeded = function() {
    var empty = pkNeededEmpty();
    if (!empty.length) return;
    // Mark every question still needed, as well as moving to the first
    // (23 November 2026): a soft amber edge and a 'Needed' tag on each.
    empty.forEach(function(el) {
      var box = pkNeededBox(el);
      if (!box) return;
      box.classList.remove('needs-answer'); void box.offsetWidth;
      box.classList.add('needs-answer'); box.setAttribute('data-needs-for', el.id);
    });
    var folded = empty[0].closest('details');
    if (folded) folded.open = true;
    // A choice shown as buttons (R/choice-buttons.R) is reached by its first button.
    var target = (document.getElementById(empty[0].id + '_buttons') || {}).firstElementChild || empty[0];
    target.scrollIntoView({ block: 'center' }); target.focus({ preventScroll: true });
  };
  $(document).on('input change', '#screen input, #screen select, #screen textarea', function() { setTimeout(pkUpdateNeeded, 60); });
  $(document).on('shiny:value', function(e) { if (e.name === 'screen') setTimeout(pkUpdateNeeded, 120); });
"

# Keeps the settings line in step with the fields inside it.
settings_js <- "
  $(document).on('change input', '.form-settings input, .form-settings select', function() {
    var out = document.querySelector('[data-setting-for=\"' + this.id + '\"]');
    if (!out) return;
    var text = this.tagName === 'SELECT' ? (this.selectedIndex >= 0 ? this.options[this.selectedIndex].text : '') : this.value;
    text = (text || '').split(/[:(]/)[0].trim();
    out.textContent = text || (this.tagName === 'SELECT' ? 'not set' : 'none');
  });
"

# Problems next to their fields (22 October 2026), as well as in the list
# under the buttons: form_problems() names each problem by its field.
field_problems_js <- "
  Shiny.addCustomMessageHandler('field_problems', function(problems) {
    document.querySelectorAll('.field-problem').forEach(function(el) {
      var input = document.getElementById(el.getAttribute('data-for'));
      if (input) {
        input.removeAttribute('aria-invalid');
        var ids = (input.getAttribute('aria-describedby') || '').split(' ').filter(function(x) { return x && x !== el.id; });
        if (ids.length) input.setAttribute('aria-describedby', ids.join(' ')); else input.removeAttribute('aria-describedby');
      }
      el.remove();
    });
    Object.keys(problems || {}).forEach(function(field) {
      var input = document.getElementById('f_' + field);
      if (!input) return;
      var note = document.createElement('div');
      note.className = 'field-problem'; note.id = 'f_' + field + '_problem'; note.setAttribute('data-for', input.id);
      note.textContent = problems[field];
      var box = input.closest('.form-field') || input.parentNode;
      box.appendChild(note);
      input.setAttribute('aria-invalid', 'true');
      input.setAttribute('aria-describedby', ((input.getAttribute('aria-describedby') || '') + ' ' + note.id).trim());
      var folded = input.closest('details');
      if (folded) folded.open = true;
    });
  });
"

# Help with the effect size (22 October 2026) -------------------------------

# For people new to power analysis: ways to a number they can defend, in
# plain words, never a suggested value (no defaults or small/medium/large;
# decided 18 October 2026). `form`: the end point's entry in forms.yaml.

# "Don't know what effect to expect?", in view, with a button where the
# design can find the smallest detectable effect instead. The button only
# sets the two choices (what to find out, and the source); it fills in no
# number.
effect_unsure_ui <- function(form) {
  # One sentence whose own words are the link (22 November 2026): an info
  # button beside a separate "I don't know" button read as two choices.
  # With explanations off, the sentence shortens to the question and the
  # link.
  # A link, not a button, so the phrase wraps with the sentence around it.
  go <- function(label, no_effect) tags$a(href = "#", role = "button", class = "effect-unsure-go",
    onclick = sprintf("pkEffectUnsure(%s); return false;", if (no_effect) "true" else "false"), label, .noWS = c("before", "after"))
  line <- function(question, before, link, after, short, no_effect) {
    p(class = "effect-unsure", tags$strong(question), " ",
      tags$span(class = "plain-only", before, go(link, no_effect), after),
      tags$span(class = "terms-only", go(short, no_effect)))
  }
  if (isTRUE(form$sensitivity_without_effect)) {
    return(line("Don't know what effect to expect?",
      "That's common. Give the number of people you can get, and Powerkit finds ",
      "the smallest effect your study could detect", "; you then judge whether that is small enough.",
      "Find the smallest effect my study could detect", TRUE))
  }
  if (isTRUE(form$sensitivity)) {
    return(line("Don't know how big the effect is?",
      "If you know its pattern, enter that, and Powerkit scales it to ",
      "the smallest size your sample could detect", ".",
      "Find the smallest effect my study could detect", FALSE))
  }
  NULL
}

# A form whose effect boxes depend on an earlier choice (`effect_waits_for`,
# E24's "What you want to test") says so while that choice is unmade, so
# the effect section never looks empty or broken (6 November 2026).
effect_waits_ui <- function(form, groups) {
  id <- form$effect_waits_for
  if (is.null(id)) return(NULL)
  f <- Filter(function(f) identical(f$id, id), form_fields(groups))
  if (!length(f)) return(NULL)
  conditionalPanel(sprintf("!input.%s", field_input_id(f[[1]])),
    p(class = "effect-waits", sprintf("Choose \u201c%s\u201d above first: the boxes for its effect size appear here.", f[[1]]$label)))
}

# The disclosure's summary for a group's definitions: "What these terms
# mean" followed by the terms, at most three of them.
terms_summary <- function(terms) {
  terms <- unique(terms)
  shown <- paste(utils::head(terms, 3), collapse = ", ")
  if (length(terms) > 3) shown <- paste0(shown, " and more")
  sprintf("What these terms mean: %s", shown)
}

# "Not sure what number to put here?": the four honest routes. Where the
# "Don't know what effect to expect?" prompt sits just above, the summary
# says what the list adds, rather than asking the same question twice
# (16 November 2026).
effect_help_ui <- function(form, groups) {
  ids <- unlist(lapply(groups, function(g) vapply(g$fields, `[[`, "", "id")))
  convert <- if ("d" %in% ids) {
    "To turn it into Cohen's d, divide it by how much people usually vary on the measure (its SD): 3 points where the SD is 10 gives d = 0.3."
  } else if ("dz" %in% ids) {
    "To turn it into d_z, divide it by how much people's changes usually vary (the SD of the differences, second minus first)."
  }
  # The t-tests can take the means and SD and let powerkit's engine work
  # out the standardised effect.
  if ("effect_units" %in% ids) {
    convert <- paste(convert, "Or choose \u201cIn my measure's own units\u201d and enter the means and SD: Powerkit works it out for you and shows the result.")
  }
  # Where the prompt above already offers the smallest detectable effect,
  # it isn't repeated here.
  unsure <- if (!isTRUE(form$sensitivity_without_effect) && !isTRUE(form$sensitivity)) {
    list(tags$dt("You don't know"),
      tags$dd("This design can't yet work out the smallest effect your sample could detect. Talk to a colleague or a statistician about a value you can defend; Powerkit won't suggest one."))
  }
  tags$details(class = "effect-help",
    tags$summary(if (is.null(unsure)) "Have an effect in mind? Four ways to a number you can defend" else "Not sure what number to put here?"),
    p("Powerkit won't suggest a number. These are the ways to one you can defend."),
    tags$dl(
      tags$dt("The smallest effect that would matter"),
      tags$dd("Start in your measure's own units: the smallest difference that would matter for your theory or in practice (for example, 3 points on a questionnaire). ", convert,
        " Choose \u201cThe smallest effect that would matter\u201d as the source and say why that difference matters."),
      tags$dt("A meta-analysis"),
      tags$dd("If someone has pooled studies like yours, use the meta-analysis's estimate and say which one you took. Publication bias can inflate pooled estimates, and no single correction works in all conditions (Carter, Sch\u00f6nbrodt, Gervais & Hilgard, 2019). If the meta-analysis reports bias-adjusted estimates, look at the range they span and plan for a value within it that you can defend. Choose \u201cA meta-analysis\u201d as the source."),
      tags$dt("One previous study"),
      tags$dd("An estimate from one study is uncertain, and published estimates are more likely to be ones that came out large. Plan for a value you can defend: the reported estimate with your reason for trusting it, the lower end of its interval (safeguard power), or a smaller value supported by other evidence. Choose \u201cA previous study\u201d as the source."),
      tags$dt("A pilot study"),
      tags$dd("A pilot is for checking that the study can be run, not for finding the effect: its estimate is very uncertain, and planning only after a promising pilot makes the plan too small on average (Albers & Lakens, 2018). If you use it anyway, plan for a smaller effect (the safeguard value, where this screen offers it) and say how. Choose \u201cA pilot study\u201d as the source."),
      unsure))
}

# The button above: sets what to find out (and, where the design allows,
# the source to "I can't justify an effect size"), then moves to the
# number of participants.
effect_unsure_js <- "
  window.pkEffectUnsure = function(noEffect) {
    var set = function(id, value) {
      var el = document.getElementById(id);
      if (!el || !Array.prototype.some.call(el.options, function(o) { return o.value === value; })) return false;
      el.value = value; $(el).trigger('change'); return true;
    };
    set('f_goal', 'sensitivity');
    if (noEffect) set('f_just_type', 'none');
    setTimeout(function() { var n = document.getElementById('f_n'); if (n) { n.scrollIntoView({ block: 'center' }); n.focus(); } }, 150);
  };
"


# Puts the level names typed so far into the cell boxes' labels (I-04);
# a level not yet named keeps its generic phrase ("A level 1").
named_labels_js <- "
(function() {
  function update() {
    document.querySelectorAll('.named-label').forEach(function(el) {
      var text = el.getAttribute('data-template'), names = JSON.parse(el.getAttribute('data-names') || '{}');
      Object.keys(names).forEach(function(k) {
        var box = document.getElementById(names[k]), v = box && box.value ? box.value.trim() : '';
        if (v) text = text.split(k).join(v);
      });
      el.textContent = text;
    });
  }
  $(document).on('input change', 'input[type=text]', update);
  $(document).on('shiny:value', function() { setTimeout(update, 0); });
})();
"
