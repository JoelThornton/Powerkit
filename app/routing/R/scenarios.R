# Scenario metadata is kept in a form value, so project and unfinished-draft
# round trips use the existing snapshot/staleness rules.
read_scenario_library <- function(text, fields = NULL) {
  empty <- list(version = 1L, assumptions = list(), alternatives = list())
  if (blank(text)) return(empty)
  if (nchar(text, type = "bytes") > 1e6) stop("The assumptions/scenarios record is too large.")
  x <- tryCatch(jsonlite::fromJSON(text, simplifyVector = FALSE), error = function(e) NULL)
  if (!is.list(x) || !isTRUE(x$version == 1) || !is.list(x$assumptions) || !is.list(x$alternatives) ||
      length(x$assumptions) > 100 || length(x$alternatives) > 20 ||
      !all(vapply(x$alternatives, is.list, logical(1)))) stop("The assumptions/scenarios record is not supported. Start a new record or reopen an earlier draft.")
  scalar <- function(v) is.character(v) && length(v) == 1 && !is.na(v) && nchar(v) <= 10000
  allowed <- if (is.null(fields)) NULL else vapply(fields, `[[`, "", "id")
  valid_values <- function(v) is.list(v) && (is.null(allowed) || all(names(v) %in% allowed)) && all(vapply(v, scalar, logical(1)))
  for (a in c(x$assumptions, unlist(lapply(x$alternatives, function(a) a$assumptions %||% list()), recursive = FALSE))) {
    if (!is.list(a) || !scalar(a$field) || !scalar(a$value) || !scalar(a$source) ||
        !isTRUE(a$status %in% c("reported", "derived", "assumed", "unknown")) ||
        (!is.null(allowed) && !a$field %in% allowed) || (identical(a$status, "unknown") && nzchar(a$value)) ||
        (a$status %in% c("reported", "derived") && blank(a$source)))
      stop("An assumption record has an invalid field, status, source or value.")
  }
  for (a in x$alternatives) {
    if (!is.list(a) || !scalar(a$name) || !nzchar(trimws(a$name)) || !valid_values(a$values)) stop("A named alternative has unsupported answers.")
  }
  x
}

assumption_record_lines <- function(values, fields) {
  x <- read_scenario_library(values$scenario_library, fields)
  format_assumption_records(x$assumptions, values, fields)
}

format_assumption_records <- function(records, values, fields) {
  if (!length(records)) return("No source was recorded for individual values, so they remain planning assumptions.")
  vapply(records, function(a) {
    f <- Filter(function(f) identical(f$id, a$field), fields)
    label <- if (length(f)) f[[1]]$label else a$field
    matches <- identical(trimws(a$value), trimws(as.character(values[[a$field]] %||% "")))
    status <- if (matches) a$status else "changed since the source was recorded; source needs review"
    sprintf("- %s: %s. Recorded value: %s. Source/reasoning: %s", label, status,
      if (identical(a$status, "unknown")) "unknown (no number supplied)" else a$value,
      if (blank(a$source)) "not recorded" else a$source)
  }, "")
}

named_alternative_lines <- function(values, fields) {
  x <- read_scenario_library(values$scenario_library, fields)
  if (!length(x$alternatives)) return("No alternative values were saved for comparison.")
  unlist(lapply(x$alternatives, function(a) {
    changed <- names(a$values)[vapply(names(a$values), function(id) !identical(a$values[[id]], as.character(values[[id]] %||% "")), logical(1))]
    changed <- intersect(changed, vapply(fields, `[[`, "", "id"))
    c(paste("Alternative:", a$name), vapply(changed, function(id) {
      f <- Filter(function(f) identical(f$id, id), fields)[[1]]
      paste0("- ", f$label, ": ", a$values[[id]])
    }, ""), format_assumption_records(a$assumptions %||% list(), utils::modifyList(values, a$values), fields))
  }))
}

compare_named_alternatives <- function(forms, ep_id, fields, values) {
  library <- read_scenario_library(values$scenario_library, fields)
  if (length(library$alternatives) < 2 || length(library$alternatives) > 5)
    stop("Save between two and five alternatives for a comparison.")
  validate <- engine_function("validate_spec")
  simulates <- engine_function("runs_simulation")
  prepared <- lapply(library$alternatives, function(a) {
    v <- utils::modifyList(values, a$values)
    problems <- form_problems(fields, v)
    if (length(problems)) stop(paste(a$name, paste(problems, collapse = " "), sep = ": "))
    spec <- suppressWarnings(validate(build_spec(forms, ep_id, fields, v)))
    if (!spec$goal$type %in% c("power", "sample_size")) stop("Formula comparisons currently support power at a fixed N and sample size for a target power. Load other goals and calculate them separately.")
    if (suppressWarnings(simulates(spec))) stop("At least one alternative needs simulation. Load and calculate these separately; comparison does not start long simulations automatically.")
    list(name = a$name, spec = spec)
  })
  # Prepare every spec before running any. Only existing engine formulas run.
  run <- engine_function("run_spec")
  do.call(rbind, lapply(prepared, function(a) {
    r <- suppressWarnings(run(a$spec))
    value <- if (r$goal_type %in% c("sample_size", "criteria")) r$n_required$n else if (identical(r$goal_type, "precision")) r$precision$width else r$curve$power[1]
    unit <- sample_description(a$spec)$unit
    data.frame(alternative = a$name,
      goal = if (identical(r$goal_type, "power")) sprintf("Power at N = %s %s", a$spec$goal$n, unit) else sprintf("Sample size for %s%% power", 100 * a$spec$goal$power),
      value = signif(value, 5), units = if (identical(r$goal_type, "power")) "probability (0 to 1)" else unit,
      note = "Conditional on this alternative's assumptions; sources are not certified by the app.", stringsAsFactors = FALSE)
  }))
}

# Two jobs, each in its own part with one line on what it does
# (2 December 2026): a note on where one number comes from, which goes into
# the planning document, and named sets of answers to compare. They were
# one block of fields with four similar buttons, and the "Record" button
# ran into the next field's label.
scenario_status_labels <- c(reported = "Reported in a study", derived = "Worked out from reported figures",
  assumed = "Assumed", unknown = "Not known yet")

scenario_library_ui <- function(f, value) {
  fields <- f$scenario_fields
  candidates <- Filter(function(x) x$type %in% c("number", "numbers", "table") &&
    !x$id %in% c("seed", "nrep", "guess") && !is.null(x$path), fields)
  tagList(
    div(style = "display:none", textAreaInput("f_scenario_library", "Assumptions and named alternatives", value = value)),
    div(class = "scenario-part",
      h4(class = "scenario-part-title", "Where a number comes from"),
      p(class = "scenario-part-lead", "Note the source of any number above. The notes go into the planning document; Powerkit can't check them. A number you don't know yet is left blank, not set to zero."),
      div(class = "scenario-row",
        div(tags$label(`for` = "scenario_field", "Number"),
          tags$select(id = "scenario_field", class = "form-control", lapply(candidates, function(x) tags$option(value = x$id, x$label)))),
        div(tags$label(`for` = "scenario_status", "How you know it"),
          tags$select(id = "scenario_status", class = "form-control", lapply(names(scenario_status_labels), function(x) tags$option(value = x, scenario_status_labels[[x]]))))),
      tags$label(`for` = "scenario_source", "Source or reasoning"),
      tags$textarea(id = "scenario_source", class = "form-control", rows = 2,
        placeholder = "For example: Smith et al. (2020), Table 2, the control group's SD"),
      div(class = "scenario-actions",
        tags$button(type = "button", class = "btn btn-outline-primary", onclick = "pkScenarioRecord()", "Add this note")),
      p(id = "scenario_note_message", class = "scenario-message", role = "status", `aria-live` = "polite"),
      tags$div(id = "scenario_notes", class = "scenario-list")),
    div(class = "scenario-part",
      h4(class = "scenario-part-title", "Compare other plausible values"),
      p(class = "scenario-part-lead", "Save your answers under a name, change a number (for example a smaller correlation or a larger SD), save again, then compare the sets side by side."),
      tags$label(`for` = "scenario_name", "Name for these answers"),
      div(class = "scenario-name-row",
        tags$input(id = "scenario_name", class = "form-control", maxlength = 120, placeholder = "For example: smaller correlation"),
        tags$button(type = "button", class = "btn btn-outline-primary", onclick = "pkScenarioSave()", "Save these answers")),
      tags$div(id = "scenario_list", class = "scenario-list"),
      div(class = "scenario-actions",
        actionButton("scenario_compare", "Compare the saved sets", class = "btn btn-outline-primary")),
      p(id = "scenario_message", class = "scenario-message", role = "status", `aria-live` = "polite"),
      uiOutput("scenario_comparison"),
      p(class = "small text-muted mb-0", "The saved sets are kept in this screen's draft or analysis file, so save one before you leave. Loading a set changes the answers above; calculate again afterwards. Designs that need a simulation can't be compared here: calculate each set on its own.")),
    tags$script(HTML(scenario_js)))
}

scenario_js <- "
(function(){
 var get=function(id){return document.getElementById(id);};
 var message=function(t){get('scenario_message').textContent=t;};
 var noteMessage=function(t){get('scenario_note_message').textContent=t;};
 var read=function(){var t=get('f_scenario_library').value;var x=t?JSON.parse(t):{version:1,assumptions:[],alternatives:[]};if(x.version!==1||!Array.isArray(x.assumptions)||!Array.isArray(x.alternatives))throw Error('Unsupported scenario record');return x;};
 var write=function(x){get('f_scenario_library').value=JSON.stringify(x);get('f_scenario_library').dispatchEvent(new Event('change',{bubbles:true}));};
 var answers=function(){var v={};document.querySelectorAll('#screen .form-field input[id^=f_],#screen .form-field select[id^=f_],#screen .form-field textarea[id^=f_]').forEach(function(el){if(el.id!=='f_scenario_library')v[el.id.slice(2)]=el.value;});return v;};
 window.pkScenarioRecord=function(){try{var x=read(),id=get('scenario_field').value,el=get('f_'+id),status=get('scenario_status').value,source=get('scenario_source').value;if(!el)throw Error('Choose an input available on this screen.');if((status==='reported'||status==='derived')&&!source.trim())throw Error('Say where the number was reported or how you worked it out.');if(status==='unknown'){el.value='';el.dispatchEvent(new Event('change',{bubbles:true}));}x.assumptions=x.assumptions.filter(function(a){return a.field!==id;});x.assumptions.push({field:id,status:status,value:el.value,source:source});if(x.assumptions.length>100)throw Error('Keep at most 100 notes.');write(x);get('scenario_source').value='';window.pkScenarioShow();noteMessage('Note added. Save a draft or analysis file to keep it.');}catch(e){noteMessage(e.message);}};
 window.pkScenarioSave=function(){try{var x=read(),name=get('scenario_name').value.trim();if(!name)throw Error('Give these answers a name first.');if(x.alternatives.some(function(a){return a.name===name;}))throw Error('That name is already used; choose another, or delete the saved set.');if(x.alternatives.length>=20)throw Error('Keep at most 20 saved sets.');x.alternatives.push({name:name,values:answers(),assumptions:JSON.parse(JSON.stringify(x.assumptions))});write(x);window.pkScenarioShow();get('scenario_name').value='';message('Saved as \u201c'+name+'\u201d.');}catch(e){message(e.message);}};
 var statusText={reported:'reported in a study',derived:'worked out from reported figures',assumed:'assumed',unknown:'not known yet'};
 window.pkScenarioShow=function(){try{var x=read(),notes=get('scenario_notes'),out=get('scenario_list');if(!notes||!out)return;notes.replaceChildren();out.replaceChildren();
  x.assumptions.forEach(function(a){var p=document.createElement('p'),opt=Array.from(get('scenario_field').options).find(function(o){return o.value===a.field;}),el=get('f_'+a.field),changed=el&&el.value.trim()!==a.value.trim();var name=document.createElement('strong');name.textContent=(opt?opt.textContent:a.field)+': ';p.appendChild(name);p.appendChild(document.createTextNode((a.status==='unknown'||!a.value.trim()?'no number yet':a.value)+', '+(statusText[a.status]||a.status)+(a.source?'. '+a.source:'')+(changed?' (the number has changed since: check this note)':'')));notes.appendChild(p);});
  x.alternatives.forEach(function(a,i){var row=document.createElement('p'),name=document.createElement('strong');name.textContent=a.name+' ';row.appendChild(name);var load=document.createElement('button');load.type='button';load.className='btn btn-sm btn-outline-primary';load.textContent='Load';load.onclick=function(){var ids=Object.keys(a.values);if(ids.some(function(id){return !get('f_'+id);})){message('This set has answers for questions not on the screen now (for example a different number of mediators). Change those choices back first. No answers were changed.');return;}ids.forEach(function(id){var el=get('f_'+id);el.value=a.values[id];el.dispatchEvent(new Event('change',{bubbles:true}));});var latest=read();latest.assumptions=a.assumptions||[];write(latest);window.pkScenarioShow();message('Answers loaded. Calculate again: the result shown before is for the old answers.');};row.appendChild(load);var del=document.createElement('button');del.type='button';del.className='btn btn-sm btn-outline-secondary';del.textContent='Delete';del.onclick=function(){var latest=read();latest.alternatives.splice(i,1);write(latest);window.pkScenarioShow();};row.appendChild(del);out.appendChild(row);});
 }catch(e){message('The saved notes and sets could not be read: '+e.message);}};
 setTimeout(function(){window.pkScenarioShow();},0);
})();
"
