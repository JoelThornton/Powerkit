# powerkit app: the design finder (docs/decision-tree.md), the input
# screens and the results.
#
# The routes and cards come from tree.yaml in this folder, the input screens
# from forms.yaml. The app never computes power itself: an input screen
# builds a design spec, checks it with the engine's validate_spec() and
# passes it to the engine's run_spec() (R/results.R, R/simulations.R).
#
# Run: source("run_routing_prototype.R") from the project folder, or open
# this file in RStudio and click "Run App". See docs/routing-prototype.md.

library(shiny)

options(shiny.sanitize.errors = TRUE)

# The app's own functions run without being compiled to byte code the first
# time each one is called. Compiling added a tenth to a fifth of a second
# to the first visit to each screen, and a new visitor often gets a fresh R
# process, so most clicks were first visits. The screens are no slower
# without it; installed packages, the engine among them, are compiled when
# installed and are not affected, and neither are calculations run in a
# separate R process.
compiler::enableJIT(0)

source(file.path("R", "tree.R"), local = TRUE)
source(file.path("R", "ui.R"), local = TRUE)
source(file.path("R", "forms.R"), local = TRUE)
source(file.path("R", "forms_ui.R"), local = TRUE)
source(file.path("R", "input-support.R"), local = TRUE)
source(file.path("R", "feedback.R"), local = TRUE)
source(file.path("R", "results.R"), local = TRUE)
source(file.path("R", "corrected-method.R"), local = TRUE)
source(file.path("R", "results-prediction.R"), local = TRUE)
source(file.path("R", "results-precision.R"), local = TRUE)
source(file.path("R", "results-screening.R"), local = TRUE)
source(file.path("R", "decision-rule.R"), local = TRUE)
source(file.path("R", "count-test-notes.R"), local = TRUE)
source(file.path("R", "planning-safeguards.R"), local = TRUE)
source(file.path("R", "sample.R"), local = TRUE)
source(file.path("R", "simulations.R"), local = TRUE)
source(file.path("R", "whole-study.R"), local = TRUE)
source(file.path("R", "project.R"), local = TRUE)
source(file.path("R", "drafts.R"), local = TRUE)
source(file.path("R", "study-plan.R"), local = TRUE)
source(file.path("R", "study-plans.R"), local = TRUE)
source(file.path("R", "plan-bundle.R"), local = TRUE)
source(file.path("R", "about.R"), local = TRUE)
source(file.path("R", "capabilities.R"), local = TRUE)
source(file.path("R", "selected-evidence.R"), local = TRUE)
source(file.path("R", "planning.R"), local = TRUE)
source(file.path("R", "scenarios.R"), local = TRUE)
source(file.path("R", "assumptions.R"), local = TRUE)
source(file.path("R", "labs.R"), local = TRUE)
source(file.path("R", "replication.R"), local = TRUE)
source(file.path("R", "study-plan-replication.R"), local = TRUE)
source(file.path("R", "bayes-mode.R"), local = TRUE)
source(file.path("R", "route-fit.R"), local = TRUE)
source(file.path("R", "table-grid.R"), local = TRUE)
source(file.path("R", "choice-buttons.R"), local = TRUE)
source(file.path("R", "study-variation.R"), local = TRUE)
source(file.path("R", "map.R"), local = TRUE)
source(file.path("R", "connection.R"), local = TRUE)
source(file.path("R", "share-link.R"), local = TRUE)
source(file.path("R", "keep-result.R"), local = TRUE)
source(file.path("R", "documents.R"), local = TRUE)

tree <- load_tree("tree.yaml")
forms <- load_forms("forms.yaml")
whats_new <- load_whats_new("whats-new.yaml")
# Cards for end points that calculate (or preview, E10-E14) don't say "No
# numbers are calculated".
tree$calculates <- c(unlist(forms$calculates), names(forms$simulations$endpoints))
tree$bayes_designs <- bayes_form_designs(tree, forms)
tree$test_versions <- test_version_fields(tree, forms)
tree$calculate_how <- about_endpoint_how(forms)
tree$evidence_defaults <- setNames(lapply(names(forms$forms), function(id) default_evidence(forms, id)), names(forms$forms))
options(powerkit.routing_dir = getwd())

app_css <- "
  html { overflow-y: scroll; }
  summary { min-height: 24px; padding-block: .2rem; }
  body { background: #f7f8fa; }
  .app-main { max-width: 980px; margin: 0 auto 3rem auto; }
  .choices { display: flex; flex-direction: column; gap: 0.6rem; margin: 1rem 0 1.5rem 0; }
  .choice { text-align: left; padding: 0.75rem 1rem; white-space: normal; }
  .choice .choice-label { display: block; font-weight: 600; }
  .choice .choice-help { display: block; font-size: 0.85rem; margin-top: 0.15rem; color: #3d4852; }
  .choice:hover .choice-help, .choice:focus .choice-help, .choice:active .choice-help { color: #fff; }
  .trail { margin-bottom: 1rem; }
  .trail-list { display: flex; flex-wrap: wrap; gap: 0.4rem; }
  .trail .chip { margin: 0; min-height: 44px; min-width: 44px; display: inline-flex; align-items: center; text-align: left; border-radius: 999px; padding: 0.25rem 0.8rem; line-height: 1.25; }
  .chip-a { font-weight: 600; font-size: 0.85rem; }
  .trail .chip:hover, .trail .chip:focus { border-color: var(--pk-blue); }
  .question-step { color: var(--pk-blue); font-weight: 600; font-size: 0.85rem; letter-spacing: 0.02em; text-transform: uppercase; margin: 0.25rem 0 0.15rem; }
  .choices-numbered { counter-reset: choice; }
  .choices-numbered > .choice { counter-increment: choice; position: relative; padding-left: 3rem; }
  .choices-numbered > .choice::before { content: counter(choice); position: absolute; left: 0.9rem; top: 0.8rem; width: 1.5rem; height: 1.5rem; border-radius: 6px;
    border: 1px solid var(--pk-line); color: #5d6875; font-size: 0.8rem; font-weight: 600; display: flex; align-items: center; justify-content: center; background: #fff; }
  .choices-numbered > .choice:hover::before, .choices-numbered > .choice:focus::before { border-color: #fff; color: var(--pk-blue); }
  .choices-way-out { margin-top: 0.6rem; grid-template-columns: 1fr !important; }
  .choices-way-out .choice-safety { background: transparent; border-style: dashed; }
  .choices-keys { color: #586270; font-size: 0.82rem; margin-top: 0.75rem; }
  @media (hover: none) { .choices-keys { display: none; } }
  .card-eyebrow { color: var(--pk-blue); font-weight: 600; font-size: 0.85rem; letter-spacing: 0.02em; text-transform: uppercase; margin-bottom: 0.2rem; }
  .card-facts { display: grid; grid-template-columns: repeat(3, 1fr); gap: 0.6rem; margin: 1rem 0; }
  .card-fact { background: #f7f8fa; border: 1px solid var(--pk-line); border-left: 4px solid #1f8a5b; border-radius: 10px; padding: 0.55rem 0.75rem; display: flex; flex-direction: column; gap: 0.1rem; }
  .card-fact.how-background { border-left-color: var(--pk-blue); } .card-fact.how-full { border-left-color: #7b4fb3; } .card-fact.how-script { border-left-color: var(--pk-amber); }
  .card-fact.is-progress { border-left-color: var(--pk-amber); } .card-fact:not([class*='how-']):not(.is-validated):not(.is-progress) { border-left-color: #9aa5b1; }
  .card-fact-label { font-size: 0.75rem; color: #586372; text-transform: uppercase; letter-spacing: 0.03em; font-weight: 600; }
  .card-fact-value { font-size: 0.92rem; color: var(--pk-navy); font-weight: 500; }
  .card-section-title { font-size: 1rem; font-weight: 600; color: var(--pk-navy); margin: 1.1rem 0 0.4rem; }
  .bayes-guide-list { padding-left: 0; list-style: none; margin: 0.5rem 0 1rem; }
  .bayes-guide-item { display: flex; align-items: center; justify-content: space-between; gap: 0.75rem; padding: 0.45rem 0; border-bottom: 1px solid #eef1f5; }
  .bayes-guide-item:last-child { border-bottom: 0; }
  .bayes-guide-item .btn { flex-shrink: 0; }
  .card-needs ul { padding-left: 0; list-style: none; margin-bottom: 0.5rem; }
  .card-needs li { position: relative; padding: 0.3rem 0 0.3rem 1.6rem; border-bottom: 1px solid #eef1f5; }
  .card-needs li:last-child { border-bottom: 0; }
  .card-needs li::before { content: ''; position: absolute; left: 0.35rem; top: 0.85rem; width: 0.45rem; height: 0.45rem; background: var(--pk-blue); border-radius: 50%; }
  .card-needs-note { color: #5d6875; font-size: 0.88rem; margin: 0; }
  .card-versions { background: #f4f8fc; border: 1px solid #d6e5f2; border-radius: 10px; padding: 0.2rem 1rem 0.4rem; margin: 1rem 0; }
  .card-versions .card-section-title { margin: 0.5rem 0; cursor: pointer; } .card-versions:not([open]) { padding-bottom: 0.2rem; }
  .card-versions ul { padding-left: 1.1rem; margin-bottom: 0.3rem; } .card-versions li p { margin-bottom: 0.4rem; }
  @media (max-width: 767px) { .card-facts { grid-template-columns: 1fr; gap: 0; border: 1px solid var(--pk-line); border-radius: 10px; overflow: hidden; }
    .card-fact { flex-direction: row; justify-content: space-between; gap: 0.75rem; border-top: 0; border-right: 0; border-radius: 0; border-bottom: 1px solid var(--pk-line); padding: 0.4rem 0.7rem; }
    .card-fact:last-child { border-bottom: 0; } .card-fact-value { text-align: right; font-size: 0.88rem; } }
  .trail-title { display: block; font-size: 0.85rem; color: #555; margin-bottom: 0.35rem; }
  .chip { border: 1px solid #b8c2d3; background: #e8f0fb; color: #14284b; border-radius: 1.4rem;
          padding: 0.45rem 0.9rem; margin: 0 0.35rem 0.5rem 0; font-size: 0.85rem;
          min-height: 44px; min-width: 44px; } /* touch target at least 44 x 44 px (WCAG 2.5.5) */
  .question-id, .card-eid { font-size: 0.8rem; color: #545b62; text-transform: uppercase; letter-spacing: 0.04em; }
  .nav-buttons { display: flex; flex-wrap: wrap; gap: 0.75rem; margin-top: 1rem; }
  .placeholders { margin-top: 1rem; }
  .placeholder { border: 2px dashed #9a9a9a; background: #f2f2f2; color: #333; border-radius: 0.5rem; padding: 0.75rem 1rem; margin-bottom: 0.75rem;
                 opacity: 1; cursor: auto; display: block; min-height: 0; vertical-align: baseline; } /* overrides Bootstrap's loading-placeholder style */
  .placeholder .text-muted, .placeholder .ref { color: #4d4d4d !important; }
  .no-numbers { color: #545b62 !important; }
  [tabindex='-1']:focus { outline: none; }
  .placeholder-label { font-weight: 700; text-transform: uppercase; font-size: 0.8rem; letter-spacing: 0.04em; margin-bottom: 0.35rem; }
  .placeholder .ref, .decided .ref { font-weight: 400; text-transform: none; margin-left: 0.5rem; color: #555; }
  .decided { border-left: 4px solid #2e7d4f; background: #ddf2e3; padding: 0.5rem 0.75rem; margin-bottom: 0.75rem; }
  .endpoint-card { margin: 1rem 0; border-radius: 0.6rem; }
  .endpoint-card.compact { margin: 0.5rem 0 0 0; }
  .standard-name { color: #444; }
  .status { border-radius: 0.4rem; padding: 0.6rem 0.9rem; margin: 0.5rem 0 1rem 0; }
  .status-runs { background: #ddf2e3; border: 1px solid #2e7d4f; }
  .status-in-progress { background: #fbf8f1; border: 1px solid var(--pk-line); border-left: 4px solid var(--pk-amber); font-size: 0.92rem; }
  .badge-progress { display: inline-block; background: #fdf1d8; color: #6b4500; border: 1px solid #e3c27a; border-radius: 1rem; padding: 0.05rem 0.6rem;
                    font-size: 0.75rem; font-weight: 600; margin-right: 0.5rem; vertical-align: 1px; }
  .status-soon { background: #fff0d1; border: 1px solid #b97a00; }
  .badge-soon { display: inline-block; background: #7a4f00; color: #fff; border-radius: 1rem; padding: 0.05rem 0.6rem;
                font-size: 0.75rem; font-weight: 600; margin-right: 0.5rem; vertical-align: 1px; }
  .status-not { background: #f2f2f2; border: 1px dashed #9a9a9a; }
  .no-numbers { font-size: 0.8rem; margin: 0.75rem 0 0 0; }
  .placeholder-inline { display: inline-block; border: 1.5px dashed #9a9a9a; background: #f2f2f2; color: #333; border-radius: 0.35rem;
                        padding: 0.1rem 0.5rem; margin: 0.25rem 0 0.35rem 0; font-size: 0.82rem; }
  .decided-inline { display: inline-block; border-left: 3px solid #2e7d4f; background: #ddf2e3; padding: 0.1rem 0.5rem; margin: 0.25rem 0; font-size: 0.82rem; }
  .engine-placeholder { border: 2px dashed #3b6fb6; background: #fff; color: #14284b; border-radius: 0.5rem; padding: 0.75rem 1rem; margin: 0.5rem 0 1rem 0; font-style: italic; }
  .analysis-row { background: #fff; border: 1px solid #dde2ea; border-radius: 0.5rem; padding: 0.75rem 1rem 0.25rem 1rem; margin-bottom: 0.75rem; }
  .choice-safety { border-style: dashed; }
  .hint { font-size: 0.85rem; color: #4a4a4a; margin: 0.1rem 0 0.25rem 0; }
  .hint dfn { font-style: normal; font-weight: 600; }
  /* The card's points use the same bullets as What you'll need, without its dividers. */
  .card-points { margin-bottom: 1rem; padding-left: 0; list-style: none; }
  .card-points > li { position: relative; padding: 0.15rem 0 0.15rem 1.6rem; }
  .card-points > li::before { content: ''; position: absolute; left: 0.35rem; top: 0.7rem; width: 0.45rem; height: 0.45rem; background: #8a97a8; border-radius: 50%; }
  .form-group-box { background: #fff; border: 1px solid #dde2ea; border-radius: 0.6rem; padding: 0.75rem 1rem 0.25rem 1rem; margin-bottom: 1rem; }
  .progress-steps ol { display: flex; flex-wrap: wrap; gap: 0.25rem 1.25rem; list-style: none; padding: 0; margin: 0 0 1rem 0; font-size: 0.9rem; }
  .progress-steps li { display: flex; align-items: center; gap: 0.4rem; color: #545b62; }
  .progress-steps .step-num { display: inline-flex; align-items: center; justify-content: center; width: 1.6rem; height: 1.6rem; border-radius: 50%;
                              border: 1.5px solid #8a929a; font-weight: 600; font-size: 0.8rem; background: #fff; }
  .progress-steps .done .step-num { background: #ddf2e3; border-color: #2e7d4f; color: #1d5434; }
  .progress-steps .current { color: #14284b; font-weight: 600; }
  .progress-steps .current .step-num { background: #0a5a8c; border-color: #0a5a8c; color: #fff; }
  /* The replication plan's sections as numbered steps (queue item 28):
     still radio buttons, so the keyboard and screen readers work as before. */
  .replication-steps .shiny-options-group { display: flex; flex-wrap: wrap; gap: 0.5rem 1.25rem; counter-reset: rep-step; margin-bottom: 1rem; }
  .replication-steps .shiny-options-group label { counter-increment: rep-step; margin: 0; padding: 0; }
  .replication-steps .shiny-input-container > .control-label:empty { display: none; }
  .replication-steps input[type=radio] { position: absolute; opacity: 0; width: 1px; height: 1px; }
  .replication-steps .shiny-options-group label { display: inline-flex; align-items: center; gap: 0.4rem; cursor: pointer; color: #545b62; min-height: 44px; }
  .replication-steps .shiny-options-group label::before { content: counter(rep-step); display: inline-flex; align-items: center; justify-content: center; width: 1.6rem; height: 1.6rem;
                                     border-radius: 50%; border: 1.5px solid #8a929a; font-weight: 600; font-size: 0.8rem; background: #fff; color: #333; }
  .replication-steps .shiny-options-group label:has(input:checked) { color: #14284b; font-weight: 600; }
  .replication-steps .shiny-options-group label:has(input:checked)::before { background: #0a5a8c; border-color: #0a5a8c; color: #fff; }
  .replication-steps .shiny-options-group label:has(input:focus-visible) { outline: 2px solid #0a5a8c; outline-offset: 2px; border-radius: 0.3rem; }
  .card-more { margin-top: 0.75rem; }
  .card-more > summary { cursor: pointer; color: #0a5a8c; min-height: 44px; display: flex; align-items: center; }
  .field-help { font-size: 0.85rem; color: #4a4a4a; margin-top: 0.2rem; }
  .explanation-help { margin: 0.2rem 0 0.5rem; }
  .explanation-help > summary { display: none; }
  .terms-mode .explanation-help > summary { display: inline-flex; align-items: center; justify-content: center; min-width: 44px; min-height: 44px; cursor: pointer; color: #0a5a8c; border: 1px solid #aab8c8; border-radius: 0.4rem; background: #fff; list-style: none; }
  .explanation-help > summary::-webkit-details-marker { display: none; }
  .explanation-help > summary > span { border: 1px solid currentColor; border-radius: 50%; width: 1.2rem; height: 1.2rem; line-height: 1.1rem; text-align: center; font-weight: bold; }
  .explanation-help > summary:focus-visible { outline: 3px solid #0a5a8c; outline-offset: 2px; }
  .terms-mode .explanation-help:not([data-explanation-ready]) > .explanation-content { display: none; }
  .terms-mode .explanation-help[open] > .explanation-content { margin-top: 0.4rem; }
  .usual-values { display: flex; flex-wrap: wrap; gap: 0.4rem; }
  .terms-mode .form-field { position: relative; margin-bottom: 0.4rem; }
  .terms-mode .form-field > .explanation-help { margin: 0; }
  .terms-mode .form-field > .explanation-help > summary { position: absolute; right: 0; top: 0; }
  /* No bare info button on a line of its own (12 November 2026): one not
     beside a field's label is a small text link naming what it explains.
     (Placed at the top right of its box, a group's button crowded the
     first field's.) */
  .terms-mode :not(.form-field) > .explanation-help > summary { min-width: 0; min-height: 32px; border: 0; background: none; padding: 0; gap: 0.4rem; font-size: 0.88rem; }
  .terms-mode :not(.form-field) > .explanation-help > summary::after { content: attr(data-label); text-decoration: underline; }
  /* A box's terms (22 November 2026): with explanations on, a small link
     naming them, closed until asked for; with them off, behind the box's
     corner button like its other notes. */
  html:not(.terms-mode) .explanation-help.terms-more > summary { display: inline-flex; align-items: center; gap: 0.4rem; min-height: 32px; cursor: pointer; color: #0a5a8c; font-size: 0.88rem; margin-bottom: 0.25rem; }
  html:not(.terms-mode) .explanation-help.terms-more > summary::after { content: attr(data-label); }
  html:not(.terms-mode) .explanation-help.terms-more > summary:hover::after { text-decoration: underline; }
  /* A field's help (design review D-11, 12 November 2026): one line in
     view, the rest behind the info button beside the label, closed to
     start with in both modes. With explanations off the line folds too. */
  .has-field-more label.control-label { display: inline; margin-right: 0.35rem; }
  .form-field .explanation-help.field-more { display: inline; margin: 0; }
  .form-field .explanation-help.field-more > summary { display: inline-flex; align-items: center; justify-content: center; vertical-align: middle;
    min-width: 32px; min-height: 32px; cursor: pointer; color: #0a5a8c; border: 0; background: none; list-style: none; position: static; }
  .form-field .explanation-help.field-more > summary:hover { background: #eef4fb; border-radius: 50%; }
  .form-field .explanation-help.field-more > .explanation-content { display: block; }
  .form-field .explanation-help.field-more:not([open]) > .explanation-content { display: none; }
  .form-field .explanation-help.field-more[open] > .explanation-content { margin: 0.3rem 0 0.5rem; padding: 0.6rem 0.8rem; background: #f6f8fb; border-radius: 0.5rem; }
  .has-field-more > .form-group > .field-more + * , .has-field-more > .form-group > .field-more ~ input,
  .has-field-more > .form-group > .field-more ~ select, .has-field-more > .form-group > .field-more ~ textarea { margin-top: 0.4rem; }
  .terms-mode .form-field.has-field-more label.control-label { display: inline; min-height: 0; padding-right: 0; }
  .terms-mode .form-field .explanation-help.field-more > summary { min-width: 32px; min-height: 32px; border: 0; background: none; padding: 0; font-size: 1rem; }
  .form-field .explanation-help.field-more > summary::after { content: none; }
  /* Info buttons look the same everywhere (14 November 2026): a round i
     beside the label, heading or badge it explains. A group's sits beside
     its heading (the legend floats so the button can follow it). */
  fieldset.form-group-box > legend.h6 { float: left; width: auto; margin: 0 0.35rem 0.5rem 0; padding: 0; line-height: 32px; }
  fieldset.form-group-box > legend.h6 ~ * { clear: left; }
  /* A field shown only for some choices sits in Shiny's conditional
     wrapper, which has no box of its own (display: contents), so clearing
     the wrapper does nothing and the field rose beside the floated
     heading (17 November 2026). Its contents clear instead. */
  fieldset.form-group-box > legend.h6 ~ .shiny-panel-conditional > *,
  fieldset.form-group-box .shiny-panel-conditional .shiny-panel-conditional > * { clear: left; }
  fieldset.form-group-box > legend.h6 ~ .group-more { clear: none; }
  .explanation-help.group-more, .explanation-help.inline-more { display: block; margin: 0 0 0.5rem; }
  .explanation-help.group-more > .explanation-content, .explanation-help.inline-more > .explanation-content { clear: left; }
  .explanation-help.group-more > summary, .explanation-help.inline-more > summary { display: none; }
  .terms-mode .explanation-help.group-more > summary, .terms-mode .explanation-help.inline-more > summary,
  .terms-mode .explanation-help.group-more > summary, .terms-mode .explanation-help.inline-more > summary {
    display: inline-flex; min-width: 32px; min-height: 32px; border: 0; background: none; padding: 0; font-size: 1rem; vertical-align: middle; }
  .terms-mode .explanation-help.group-more > summary::after, .terms-mode .explanation-help.inline-more > summary::after { content: none; }
  .terms-mode .explanation-help.group-more > summary:hover, .terms-mode .explanation-help.inline-more > summary:hover { background: #eef4fb; border-radius: 50%; }
  .terms-mode .explanation-help.group-more[open] > .explanation-content, .terms-mode .explanation-help.inline-more[open] > .explanation-content {
    margin: 0.3rem 0 0.5rem; padding: 0.6rem 0.8rem; background: #f6f8fb; border-radius: 0.5rem; }
  /* Replication guidance (rep_note()): one sentence in view, the rest
     under a small More control, closed to start with. */
  .rep-note { margin: 0 0 0.5rem; }
  .rep-more > summary { display: inline; cursor: pointer; color: #0a5a8c; font-size: 0.85rem; }
  .rep-more[open] > p { margin-top: 0.25rem; }
  .rep-also-fold { margin-bottom: 0.75rem; }
  .rep-also-fold > summary { cursor: pointer; font-weight: 500; }
  .rep-also-fold[open] > summary { margin-bottom: 0.5rem; }
  /* The replication planner in the input screens' style (18 November
     2026): its choices as the same tiles (still radio buttons, so the
     keyboard and screen readers work as before), number boxes their
     size, steps ticked when done, and the answer in its own card. */
  .replication-workspace .rep-section-title { font-size: 1.15rem; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(13rem, 100%), 1fr)); gap: 0.5rem; margin: 0.25rem 0 0.5rem; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .radio,
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .radio-inline { margin: 0; padding: 0; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label { display: flex; gap: 0.5rem; align-items: flex-start; height: 100%; margin: 0;
    background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 0.6rem 0.85rem; min-height: 44px; cursor: pointer; color: var(--pk-navy); font-weight: 500; line-height: 1.35; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label:hover { border-color: var(--pk-blue); }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label:has(input:checked) { border: 2px solid var(--pk-blue); background: #eef4fa; padding: calc(0.6rem - 1px) calc(0.85rem - 1px); }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label:has(input:focus-visible) { outline: 2px solid var(--pk-blue); outline-offset: 2px; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group input[type=radio] { position: static; margin: 0.2em 0 0; flex: none; }
  .replication-workspace #rep_threshold.shiny-input-radiogroup .shiny-options-group { grid-template-columns: repeat(4, minmax(0, 1fr)); }
  @media (max-width: 600px) {
    .replication-workspace #rep_threshold.shiny-input-radiogroup .shiny-options-group { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  }
  .replication-workspace .rep-note { margin-bottom: 0.75rem; }
  /* rep_note(): the text in full with explanations on and no button; with
     them off, an info button, beside the box's heading when the note opens
     the box, otherwise a small link naming it (19 November 2026). */
  .explanation-help.rep-note { display: block; }
  .explanation-help.rep-note > summary { display: none; }
  .explanation-help.rep-note > .explanation-content { clear: left; }
  .terms-mode .explanation-help.rep-note > summary { display: inline-flex; }
  fieldset.form-group-box > legend.h6 + .explanation-help.rep-note { clear: none; }
  .terms-mode fieldset.form-group-box > legend.h6 + .explanation-help.rep-note { margin: 0; }
  .terms-mode fieldset.form-group-box > legend.h6 + .explanation-help.rep-note > summary { min-width: 32px; min-height: 32px; justify-content: center; font-size: 1rem; }
  .terms-mode fieldset.form-group-box > legend.h6 + .explanation-help.rep-note > summary::after { content: none; }
  .terms-mode .explanation-help.rep-note[open] > .explanation-content { margin: 0.3rem 0 0.5rem; padding: 0.6rem 0.8rem; background: #f6f8fb; border-radius: 0.5rem; }
  /* rep_field(): its help below the box with explanations on; with them
     off, behind an info button beside the label. */
  .rep-field-more { display: none; }
  .terms-mode .rep-field-more { display: inline; margin: 0; }
  .terms-mode .form-field.has-rep-field-more label.control-label { display: inline; min-height: 0; padding-right: 0; margin-right: 0.35rem; }
  .terms-mode .form-field .rep-field-more > summary { display: inline-flex; position: static; min-width: 32px; min-height: 32px; border: 0; background: none; padding: 0; font-size: 1rem; vertical-align: middle; }
  .terms-mode .form-field .rep-field-more > summary::after { content: none; }
  .terms-mode .rep-field-more[open] > .explanation-content { display: block; margin: 0.3rem 0 0.5rem; padding: 0.6rem 0.8rem; background: #f6f8fb; border-radius: 0.5rem; }
  .terms-mode .has-rep-field-more input, .terms-mode .has-rep-field-more select { margin-top: 0.4rem; }
  .terms-mode .rep-field-help { display: none; }
  .replication-workspace .rep-more > summary { color: var(--pk-blue); cursor: pointer; }
  .replication-workspace .rep-note-context { display: none; }
  .terms-mode .replication-workspace .rep-note-lead { display: none; }
  .terms-mode .replication-workspace .rep-note-context { display: block; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label strong { display: block; }
  @media (min-width: 768px) { .replication-workspace .form-field input.rep-num { max-width: 16rem; } }
  .replication-steps .shiny-options-group label.rep-step-done::before { content: '\\2713'; background: #ddf2e3; border-color: #2e7d4f; color: #1d5434; }
  .replication-steps .shiny-options-group label.rep-step-done:has(input:checked)::before { background: #0a5a8c; border-color: #0a5a8c; color: #fff; }
  .rep-run-bar { flex-wrap: wrap; margin-top: 0.5rem; }
  .rep-preview > summary { cursor: pointer; font-weight: 600; color: var(--pk-navy); min-height: 44px; display: flex; align-items: center; }
  .rep-preview-doc { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow);
    padding: 1.5rem 2rem; max-height: 70vh; overflow-y: auto; font: 1rem/1.55 Georgia, 'Times New Roman', serif; color: #1b1b1b; }
  .rep-preview-doc h1 { font: 600 1.4rem/1.25 system-ui, sans-serif; margin: 0 0 1rem; }
  .rep-preview-doc h2 { font: 600 1.1rem/1.3 system-ui, sans-serif; margin: 1.4rem 0 0.5rem; }
  .rep-preview-doc h3 { font: 600 1rem/1.3 system-ui, sans-serif; margin: 1.1rem 0 0.4rem; }
  .rep-preview-doc table { border-collapse: collapse; margin: 0.75rem 0; font-size: 0.92em; display: block; overflow-x: auto; }
  .rep-preview-doc th, .rep-preview-doc td { border: 1px solid #c8c8c8; padding: 0.3rem 0.5rem; text-align: left; vertical-align: top; }
  @media (max-width: 600px) { .rep-preview-doc { padding: 1rem; } }
  .plan-rename, .plan-description-fold { display: inline-block; margin: 0 1.25rem 0.5rem 0; vertical-align: top; }
  .plan-rename[open], .plan-description-fold[open] { display: block; }
  .plan-rename > summary, .plan-description-fold > summary { cursor: pointer; color: var(--pk-blue); min-height: 32px; }
  .rep-card-status > h5.h6, .rep-route > h5.h6 { font-size: 1rem; font-weight: 650; color: var(--pk-navy); margin: 0 0 0.6rem 0; }
  /* Where the answer comes from, set apart from the questions (19
     November 2026): a tinted panel with its own heading and two routes. */
  .rep-routes { background: #eef4fa; border: 1px solid #c9d9ea; border-left: 4px solid var(--pk-blue); border-radius: var(--pk-radius); padding: 1rem 1.25rem; margin: 1.25rem 0 0.9rem; }
  .rep-routes-title { font-size: 1.1rem; font-weight: 700; color: var(--pk-navy); margin: 0 0 0.4rem; }
  .rep-routes-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(18rem, 100%), 1fr)); gap: 0.75rem; margin-top: 0.5rem; }
  .rep-route { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 0.85rem 1rem; }
  .rep-route .nav-buttons { flex-wrap: wrap; }
  .rep-route .btn { margin-bottom: 0.4rem; }
  .rep-suggested { background: #f3f7fb; border-radius: 0.4rem; padding: 0.55rem 0.8rem; font-size: 0.95rem; margin: 0.25rem 0 0.8rem; }
  /* A replication plan's summary card (19 November 2026). */
  .rep-overview { background: #fff; border: 1px solid var(--pk-line); border-left: 4px solid var(--pk-navy); border-radius: var(--pk-radius); padding: 0.85rem 1.1rem; margin: 0 0 1.25rem; }
  .rep-overview-title { font-size: 1rem; font-weight: 650; color: var(--pk-navy); margin: 0 0 0.5rem; }
  .rep-overview-list { display: grid; grid-template-columns: max-content 1fr; gap: 0.3rem 1rem; margin: 0; font-size: 0.95rem; }
  .rep-overview-list dt { font-weight: 600; color: #4a5868; }
  .rep-overview-list dd { margin: 0; }
  @media (max-width: 575px) { .rep-overview-list { grid-template-columns: 1fr; } .rep-overview-list dd { margin-bottom: 0.4rem; } }
  /* One info button in each box's corner with explanations off (19 November 2026). */
  .box-has-info { position: relative; }
  .box-info { display: none; }
  .terms-mode .box-info { display: inline-flex; float: right; position: relative; z-index: 1; margin: -0.3rem -0.4rem -0.5rem 0.75rem; align-items: center; justify-content: center; min-width: 32px; min-height: 32px; padding: 0; color: #0a5a8c; border: 1px solid #aab8c8; border-radius: 0.4rem; background: #fff; cursor: pointer; }
  .terms-mode .box-info > span { border: 1px solid currentColor; border-radius: 50%; width: 1.2rem; height: 1.2rem; line-height: 1.1rem; text-align: center; font-weight: bold; }
  .terms-mode .box-info[aria-expanded='true'] { background: #e8f1f8; border-color: #0a5a8c; }
  .terms-mode .box-info:focus-visible { outline: 3px solid #0a5a8c; outline-offset: 2px; }
  .terms-mode .box-has-info .explanation-help.rep-note > summary { display: none !important; }
  .terms-mode .box-has-info .explanation-help.field-more > summary, .terms-mode .box-has-info .explanation-help.group-more > summary { display: none !important; }
  /* With the fields' own buttons hidden, their labels drop the room kept
     for them, and a box without a visible heading starts with its
     question level with the corner button (22 November 2026). */
  .terms-mode .box-has-info .form-field label.control-label { min-height: 0; padding-right: 0; }
  .terms-mode .box-has-info > .group-more:not([open]) { margin: 0; }
  /* Opened explanations in a form box read as one set: the same size and
     colour, no trailing gap (22 November 2026). */
  .terms-mode .form-group-box .explanation-help[open] > .explanation-content { font-size: 0.9rem; color: #3d4652; }
  .terms-mode .form-group-box .explanation-content .field-help, .terms-mode .form-group-box .explanation-content .input-guide { font-size: inherit; color: inherit; }
  .terms-mode .form-group-box .explanation-content > :last-child, .terms-mode .form-group-box .explanation-content p:last-child { margin-bottom: 0; }
  /* The test box's heading asks the question, so the Test version label
     under it is for screen readers only (22 November 2026). */
  .form-group-test > .form-field:first-of-type > .form-group > label.control-label { position: absolute !important; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap; }
  /* A folded what-if tool shows its question once, as the fold's title. */
  .sure-fold > div > h5:first-child { display: none; }
  .sure-fold { margin-top: 0.5rem; }
  /* A field guide's labels sit beside their text, not above it (22 November 2026). */
  .input-guide dl { display: grid; grid-template-columns: max-content 1fr; gap: 0.25rem 0.9rem; margin: 0.25rem 0 0; }
  .input-guide dt { font-weight: 600; }
  .input-guide dd { margin: 0; }
  @media (max-width: 575.98px) { .input-guide dl { display: block; } .input-guide dd { margin-bottom: 0.35rem; } }
  .terms-mode .box-has-info > legend, .terms-mode .form-group-box.box-has-info > legend, .terms-mode .box-has-info > h3, .terms-mode .box-has-info > h4 { max-width: calc(100% - 3.25rem); }
  /* A study plan's buttons in two groups, adding and keeping (19 November 2026). */
  .plan-actions { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(22rem, 100%), 1fr)); align-items: start; gap: 0.75rem; margin: 1.25rem 0 0.75rem; }
  .plan-note + .plan-note { margin-top: 0.75rem; }
  .plan-action-group { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 0.85rem 1rem; }
  .plan-action-title { font-size: 1rem; font-weight: 650; color: var(--pk-navy); margin: 0 0 0.6rem; }
  .plan-action-group .nav-buttons { margin-top: 0; gap: 0.5rem; }
  .plan-action-group .rep-note { margin-top: 0.5rem; }
  .plan-header { display: flex; align-items: flex-start; justify-content: space-between; gap: 1rem; flex-wrap: wrap; }
  .plan-header .plan-title { margin-bottom: 0.25rem; }
  .plan-delete-btn { margin-top: 0.35rem; white-space: nowrap; }
  .plan-note .rep-note-kept p, .plan-note .rep-note p { font-size: inherit; }
  .plan-note .rep-note-kept > p:last-child, .plan-note .explanation-content > p:last-child { margin-bottom: 0; }
  /* A tile's own explanation reads as text, not as part of its name. */
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label:has(strong) { font-weight: 400; color: #2b3644; }
  .replication-workspace .shiny-input-radiogroup:not(#rep_section) .shiny-options-group label strong { font-weight: 650; color: var(--pk-navy); }
  .rep-answer:has(.result-panel, table, .alert) { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 1rem 1.25rem; margin-top: 1rem; box-shadow: var(--pk-shadow); }
  @media (max-width: 600px) { .replication-workspace table.result-table { width: 100%; font-size: 0.9rem; } .replication-workspace table.result-table th, .replication-workspace table.result-table td { padding: 0.3rem 0.35rem; vertical-align: top; } }
  .validation-line { display: flex; flex-wrap: wrap; align-items: center; column-gap: 0.25rem; margin: 0.25rem 0 0.75rem; }
  .validation-line .badge-progress { margin-right: 0; }
  .validation-line > .inline-more { margin: 0; flex: 1 1 auto; }
  .validation-line > .inline-more > .explanation-content { flex-basis: 100%; font-size: 0.9rem; color: #3d4652; margin-top: 0.25rem; }
  .terms-mode .validation-line > .inline-more:not([open]) { flex: 0 0 auto; }
  .field-lead-copy { display: none; }
  .terms-mode .field-lead { display: none; }
  .terms-mode .field-lead-copy { display: block; }
  .terms-mode .form-field label.control-label { min-height: 44px; padding-right: 3.25rem; display: flex; align-items: center; }
  .field-problem { font-size: 0.9rem; color: #8a1f1f; border-left: 3px solid #a12a2a; background: #fbeaea; padding: 0.2rem 0.5rem; margin-top: 0.3rem; }
  [aria-invalid='true'] { border-color: #a12a2a !important; }
  .form-terms { margin: 0 0 0.5rem 0; font-size: 0.9rem; }
  .form-terms > summary { cursor: pointer; color: #0a5a8c; min-height: 32px; }
  .effect-unsure { background: #eef3fa; border-radius: 0.5rem; padding: 0.6rem 0.9rem; margin-bottom: 0.75rem; }
  .implied-effect p { background: #eef7f1; border-left: 3px solid #2e7d4f; border-radius: 0.35rem; padding: 0.55rem 0.9rem; margin: 0 0 1rem; }
  .implied-effect p.implied-effect-waiting { background: transparent; border-left-color: #c9d3df; color: #5a6675; }
  .effect-help { background: #fff; border: 1px solid #dde2ea; border-radius: 0.6rem; padding: 0.5rem 1rem; margin-bottom: 0.75rem; }
  .effect-help > summary { cursor: pointer; color: #0a5a8c; font-weight: 600; min-height: 44px; display: flex; align-items: center; }
  .effect-help dt { margin-top: 0.5rem; }
  .form-section { margin-bottom: 0.5rem; }
  /* A names box: one row per factor with its levels, one for the other
     names, in three even columns (2 December 2026). */
  .names-row { display: grid; grid-template-columns: 1fr; column-gap: 1rem; align-items: start; }
  @media (min-width: 768px) { .names-row { grid-template-columns: repeat(3, minmax(0, 1fr)); } }
  /* Every box in a row starts at the same height, with or without an
     info button beside its label. */
  .names-row .form-group > input { margin-top: 0.4rem; }
  /* The sources and alternatives panel: two parts, one job each. */
  .scenario-part { border: 1px solid var(--pk-line, #dde2ea); border-radius: 0.6rem; padding: 0.9rem 1rem; margin: 0.75rem 0; background: #fff; }
  .scenario-part-title { font-size: 1rem; font-weight: 650; margin: 0 0 0.25rem; }
  .scenario-part-lead { font-size: 0.9rem; color: #4a4a4a; margin-bottom: 0.6rem; }
  .scenario-part label { display: block; font-weight: 600; margin: 0.5rem 0 0.2rem; }
  .scenario-row { display: grid; grid-template-columns: 1fr; column-gap: 1rem; }
  @media (min-width: 768px) { .scenario-row { grid-template-columns: 1fr 1fr; } }
  .scenario-actions { margin-top: 0.6rem; }
  .scenario-name-row { display: flex; flex-wrap: wrap; gap: 0.5rem; }
  .scenario-name-row > input { flex: 1 1 16rem; width: auto; }
  .scenario-list:empty { display: none; }
  .scenario-list { margin-top: 0.6rem; font-size: 0.9rem; }
  .scenario-list p { margin: 0 0 0.35rem; }
  .scenario-list .btn { margin-left: 0.4rem; }
  .scenario-message:empty { display: none; }
  .scenario-message { margin: 0.5rem 0 0; font-size: 0.9rem; }
  .form-section-title { margin: 1.25rem 0 0.6rem 0; }
  .form-section-effect > .form-group-box { border-color: #0a5a8c; border-width: 2px; }
  .form-settings, .form-guess { background: #fff; border: 1px solid #dde2ea; border-radius: 0.6rem; padding: 0.6rem 1rem; margin: 1rem 0; }
  .form-settings > summary, .form-guess > summary { cursor: pointer; min-height: 44px; padding: 0.3rem 0; }
  .form-settings-title { font-weight: 600; color: var(--pk-navy, #0b2a4a); }
  .form-settings[open] > summary { margin-bottom: 0.5rem; }
  .setting-item { white-space: normal; }
  .form-group-box legend { float: none; width: auto; padding: 0 0.25rem; margin-bottom: 0.25rem; font-weight: 600; }
  .form-field { margin-bottom: 0.75rem; }
  .form-field .form-control, .form-field .form-select { min-height: 44px; }
  .field-fold { margin: 0.5rem 0 0.75rem; }
  .field-fold > summary { cursor: pointer; color: var(--pk-blue, #0a5a8c); font-weight: 500; }
  .field-fold[open] > summary { margin-bottom: 0.5rem; }
  .default-source { font-size: 0.85rem; color: #4a4a4a; margin-top: -0.35rem; }
  .doc-menu .dropdown-toggle-split { min-width: 44px; min-height: 44px; } /* the format menu beside a document's PDF button */
  .doc-menu .dropdown-item { min-height: 44px; display: flex; align-items: center; }
  .usual-value { min-height: 44px; min-width: 44px; margin: 0.25rem 0 0.5rem; } /* one click for the usual value; touch target at least 44 x 44 px */
  .field-prompt { font-size: 0.85rem; color: #4a4a4a; margin-top: 0.2rem; }
  .form-problems { border-left: 4px solid #a12a2a; background: #fbeaea; padding: 0.75rem 1rem; margin: 1rem 0; }
  .not-wired { margin-top: 1rem; }
  .spec-json { white-space: pre-wrap; font-size: 0.8rem; background: #f4f6f9; padding: 0.5rem; border-radius: 0.4rem; }
  #copy-status { margin-top: 0.5rem; font-size: 0.9rem; }
  .mismatch { margin-top: 1.25rem; border-top: 1px solid #dde2ea; padding-top: 0.75rem; }
  .mismatch summary { color: #0a5a8c; cursor: pointer; min-height: 44px; display: flex; align-items: center; }
  .mismatch-text { font-size: 0.85rem; font-family: monospace; }
  .copy-status { margin-top: 0.5rem; font-size: 0.9rem; }
  .copy-status.fb-sent { background: #e8f5ee; border: 1px solid #1f8a5b; border-left-width: 4px; border-radius: var(--pk-radius); padding: 0.75rem 1rem; color: #14502f; font-size: 1rem; }
  .about { max-width: 46rem; }
  /* Every tab uses the same column as the tab bar; long text keeps a readable line length. */
  .about-page, .whats-new-page { max-width: none; }
  .about-section > p, .whats-new-page > p, .about-card p { max-width: 46rem; }
  .about-hero { padding: 0 0 1rem; }
  .about-lead { font-size: 1.12rem; color: #2b3644; max-width: 44rem; }
  .about-status { display: flex; gap: 0.75rem; align-items: flex-start; background: #fff6e5; border: 1px solid #f0d9a8; border-radius: var(--pk-radius);
    padding: 0.7rem 1rem; color: #5b4300; font-size: 0.95rem; max-width: 44rem; }
  .about-status-pill { flex: none; background: var(--pk-amber); color: #fff; border-radius: 999px; padding: 0.1rem 0.6rem; font-size: 0.8rem; font-weight: 600; white-space: nowrap; margin-top: 0.1rem; }
  .about-toc { display: flex; flex-wrap: wrap; gap: 0.4rem; margin-top: 1rem; }
  .about-toc a { border: 1px solid var(--pk-line); background: #fff; border-radius: 999px; padding: 0.3rem 0.8rem; color: var(--pk-navy); text-decoration: none; font-size: 0.92rem; }
  .about-toc a:hover, .about-toc a:focus { border-color: var(--pk-blue); color: var(--pk-blue); }
  .about-section { padding: 1.5rem 0 0.5rem; border-top: 1px solid var(--pk-line); margin-top: 1rem; scroll-margin-top: 1rem; }
  .about-h { font-size: 1.35rem; color: var(--pk-navy); margin-bottom: 0.9rem; }
  .about-section h4 { font-size: 1rem; font-weight: 600; color: var(--pk-navy); margin-bottom: 0.4rem; }
  .about-subh { margin-top: 1.25rem; }
  .about-steps { list-style: none; padding: 0; margin: 0 0 1rem; display: grid; grid-template-columns: repeat(3, 1fr); gap: 0.75rem; counter-reset: step; }
  .about-steps li { counter-increment: step; background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 1rem; box-shadow: var(--pk-shadow); display: flex; flex-direction: column; gap: 0.3rem; }
  .about-steps li::before { content: counter(step); width: 1.8rem; height: 1.8rem; border-radius: 50%; background: var(--pk-blue); color: #fff; font-weight: 700;
    display: flex; align-items: center; justify-content: center; margin-bottom: 0.3rem; }
  .about-steps li span { color: #44505e; font-size: 0.95rem; }
  .about-note, .about-small { color: #44505e; font-size: 0.92rem; }
  .about-start { min-height: 44px; }
  .about-key { display: flex; flex-wrap: wrap; gap: 0.4rem 1rem; margin: 0.5rem 0 1rem; font-size: 0.88rem; color: #44505e; }
  .about-key-item::before { content: ''; display: inline-block; width: 0.7rem; height: 0.7rem; border-radius: 50%; margin-right: 0.35rem; vertical-align: -1px; }
  .how-now.about-key-item::before { background: #1f8a5b; } .how-background.about-key-item::before { background: var(--pk-blue); }
  .how-full.about-key-item::before { background: #7b4fb3; } .how-script.about-key-item::before { background: var(--pk-amber); }
  .about-families { columns: 3 17rem; column-gap: 0.75rem; }
  .about-family { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 0.8rem 0.9rem; break-inside: avoid; display: inline-block; width: 100%; margin-bottom: 0.75rem; }
  .about-family-head { display: flex; justify-content: space-between; align-items: baseline; gap: 0.5rem; margin-bottom: 0.5rem; }
  .about-family-head h4 { margin: 0; font-size: 0.95rem; }
  .about-family-count { color: #6b7684; font-size: 0.8rem; white-space: nowrap; }
  .about-ep-list { display: flex; flex-direction: column; gap: 0.3rem; }
  .about-ep { text-align: left; background: var(--pk-bg); border: 1px solid transparent; border-left: 4px solid #1f8a5b; border-radius: 8px; padding: 0.3rem 0.55rem;
    display: flex; flex-wrap: wrap; align-items: baseline; gap: 0 0.4rem; color: var(--pk-navy); font-size: 0.88rem; min-height: 40px; line-height: 1.3; }
  .about-ep:hover, .about-ep:focus { border-color: var(--pk-blue); background: #fff; }
  .about-ep.how-background { border-left-color: var(--pk-blue); } .about-ep.how-full { border-left-color: #7b4fb3; } .about-ep.how-script { border-left-color: var(--pk-amber); }
  .about-ep-name { font-weight: 600; flex: 1 1 100%; }
  .about-ep-doc { color: #5d6875; font-size: 0.82rem; }
  .about-ep-tag { font-size: 0.75rem; color: #44505e; background: #fff; border: 1px solid var(--pk-line); border-radius: 999px; padding: 0 0.45rem; }
  .about-plans-fold > summary { color: var(--pk-blue); font-weight: 600; cursor: pointer; margin: 0.25rem 0 0.75rem; }
  .about-family-head { margin-bottom: 0.5rem; }
  @media (max-width: 767px) { .about-families { columns: 1; } }
  .about-cards { display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem; }
  .about-card { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 1rem 1.1rem; box-shadow: var(--pk-shadow); }
  .about-card p:last-child, .about-card ul:last-child { margin-bottom: 0; }
  .about-card-wide { grid-column: 1 / -1; }
  .about-card ul { padding-left: 1.1rem; } .about-card li { margin-bottom: 0.35rem; }
  .about-feedback .btn { min-height: 44px; }
  .about-credits { display: grid; grid-template-columns: repeat(auto-fill, minmax(17rem, 1fr)); gap: 0.6rem; }
  .about-credit { background: #fff; border: 1px solid var(--pk-line); border-radius: 10px; padding: 0.6rem 0.8rem; font-size: 0.92rem; }
  .about-credit strong { color: var(--pk-navy); display: block; }
  .about-credit-role { color: #44505e; }
  .about-credits-small { grid-template-columns: repeat(auto-fill, minmax(13rem, 1fr)); } .about-credits-small .about-credit { font-size: 0.84rem; padding: 0.5rem 0.7rem; }
  .about-cite { margin-top: 0.3rem; }
  .about-cite > summary { cursor: pointer; color: var(--pk-blue); font-size: 0.85rem; }
  .about-citation { color: #3d4852; margin: 0.3rem 0 0; padding-left: 1rem; }
  .wn-since { background: #e8f3fa; border: 1px solid #b9d9ec; color: var(--pk-navy); border-radius: var(--pk-radius); padding: 0.6rem 1rem; margin-bottom: 0.75rem; font-weight: 500; }
  .wn-tools { display: flex; align-items: center; flex-wrap: wrap; gap: 0.75rem; margin: 0.5rem 0 1.25rem; position: sticky; top: 0; background: #f7f8fa; padding: 0.5rem 0; z-index: 2; }
  .wn-tools input { max-width: 26rem; min-height: 44px; }
  .wn-count { color: #5d6875; font-size: 0.9rem; white-space: nowrap; }
  .wn-timeline { position: relative; padding-left: 1.5rem; }
  .wn-timeline::before { content: ''; position: absolute; left: 0.45rem; top: 0.4rem; bottom: 0; width: 2px; background: var(--pk-line); }
  .wn-day { position: relative; margin-bottom: 1.25rem; }
  .wn-day-head { font-size: 1rem; font-weight: 600; color: var(--pk-navy); margin: 0 0 0.5rem; display: flex; align-items: baseline; gap: 0.6rem; }
  .wn-day-head::before { content: ''; position: absolute; left: -1.38rem; top: 0.3rem; width: 0.75rem; height: 0.75rem; border-radius: 50%; background: var(--pk-blue); border: 2px solid #f7f8fa; }
  .wn-day-count { color: #6b7684; font-size: 0.82rem; font-weight: 400; }
  .wn-entries { display: flex; flex-direction: column; gap: 0.5rem; }
  .wn-entry { background: #fff; border: 1px solid var(--pk-line); border-radius: 12px; padding: 0.75rem 0.9rem; }
  .wn-entry.is-new { border-color: var(--pk-blue); box-shadow: 0 0 0 1px var(--pk-blue) inset; }
  .wn-title { font-size: 0.98rem; font-weight: 600; color: var(--pk-navy); margin: 0 0 0.3rem; }
  .wn-text { font-size: 0.9rem; color: #3d4852; margin: 0; }
  .wn-new { display: none; background: var(--pk-blue); color: #fff; font-size: 0.7rem; border-radius: 999px; padding: 0.05rem 0.45rem; margin-right: 0.4rem; vertical-align: 2px; }
  .wn-entry.is-new .wn-new { display: inline-block; }
  .wn-month { position: relative; margin-bottom: 0.9rem; }
  .wn-month > summary { cursor: pointer; font-weight: 600; color: var(--pk-blue); min-height: 44px; display: flex; align-items: center; gap: 0.6rem; }
  .wn-month > summary::before { content: ''; position: absolute; left: -1.33rem; top: 0.95rem; width: 0.65rem; height: 0.65rem; border-radius: 50%; background: #fff; border: 2px solid var(--pk-blue); }
  .wn-month[open] > summary { margin-bottom: 0.5rem; }
  .wn-none { color: #5d6875; }
  .wn-view { margin-left: auto; }
  .wn-toggle { all: unset; cursor: text; }
  .wn-simple .wn-entries { gap: 0; }
  .wn-simple .wn-entry { background: transparent; border: 0; border-radius: 0; padding: 0.15rem 0; box-shadow: none; }
  .wn-simple .wn-entry.is-new { box-shadow: none; }
  .wn-simple .wn-title { font-weight: 500; font-size: 0.95rem; margin: 0; }
  .wn-simple .wn-toggle { cursor: pointer; display: inline-flex; align-items: baseline; gap: 0.1rem; min-height: 30px; padding: 0.1rem 0; }
  .wn-simple .wn-toggle::after { content: '\\203A'; color: #8a94a1; margin-left: 0.45rem; transition: transform .15s; display: inline-block; }
  .wn-simple .wn-entry.is-open .wn-toggle::after { transform: rotate(90deg); }
  .wn-simple .wn-toggle:hover, .wn-simple .wn-toggle:focus-visible { color: var(--pk-blue); text-decoration: underline; }
  .wn-simple .wn-text { display: none; }
  .wn-simple .wn-entry.is-open .wn-text { display: block; padding: 0.2rem 0 0.6rem; max-width: 46rem; }
  .wn-simple .wn-day { margin-bottom: 1rem; }
  .wn-dot { display: inline-block; width: 0.5rem; height: 0.5rem; border-radius: 50%; background: #d0342c; margin-left: 0.35rem; vertical-align: 2px; }
  @media (max-width: 767px) { .about-steps, .about-cards { grid-template-columns: 1fr; } .about-status { flex-direction: column; gap: 0.4rem; }
    .wn-tools { flex-direction: column; align-items: stretch; gap: 0.25rem; } }
  .plan-result { margin: 0.5rem 0; }
  .whole-study-lead { background: #fff; border: 2px solid #0A5A8C; border-radius: 0.6rem; padding: 1rem 1.25rem; margin-bottom: 1.25rem; }
  .plan-separate > summary { cursor: pointer; margin: 1rem 0; font-size: 1.1rem; font-weight: 600; }
  .plan-more > summary { cursor: pointer; color: #0A5A8C; margin: 0.5rem 0; }
  .plan-design { margin: 0.25rem 0 0.5rem; }
  .plan-item { background: #fff; border: 1px solid #dde2ea; border-radius: 0.6rem; padding: 0.75rem 1rem; margin-bottom: 1rem; }
  .labs-notice { border-left: 4px solid #b26b00; background: #fff6e5; padding: 0.6rem 0.9rem; margin-bottom: 1rem; }
  .labs-sde { margin-top: 0.75rem; }
  .labs-sde summary { font-weight: 600; color: #0a5a8c; cursor: pointer; }
  .observed-power-warning { font-size: 0.9rem; border-left: 4px solid #a12a2a; background: #fbeaea; border-radius: 0.4rem; padding: 0.4rem 0.75rem; margin: -0.25rem 0 0.75rem 0; }
  .labs-tool-card { background: #fff; border: 1px solid #dde2ea; border-radius: 0.6rem; padding: 0.9rem 1rem; margin-bottom: 0.75rem; }
  .labs-back, .plans-back { padding-left: 0; margin-bottom: 0.5rem; text-decoration: none; }
  .labs-return { font-size: 0.9rem; background: #eef3fa; border-left: 4px solid #0a5a8c; border-radius: 0.4rem; padding: 0.5rem 0.75rem; margin-bottom: 1rem; }
  .labs-signpost { font-size: 0.9rem; background: #eef3fa; border-radius: 0.4rem; padding: 0.4rem 0.75rem; margin: -0.25rem 0 0.75rem 0; }
  .labs-hint-hidden .labs-signpost { display: none; }

  /* A cleaner, card-based look (26 October 2026). */
  :root { --pk-navy: #14284b; --pk-blue: #0a5a8c; --pk-amber: #b97a00; --pk-line: #e3e7ee; --pk-bg: #f5f7fa;
          --pk-radius: 14px; --pk-shadow: 0 1px 2px rgba(20,40,75,.06), 0 4px 16px rgba(20,40,75,.06); }
  body { background: var(--pk-bg); color: #1d2733; font-family: system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif; }
  h2 { font-weight: 650; color: var(--pk-navy); letter-spacing: -0.01em; font-size: 1.75rem; }
  /* One heading style everywhere: Labs, About and dialogs used
     Bootstrap's lighter default. */
  .labs h2, .labs h3, .labs h4, .about h3, .modal-title { font-weight: 650; color: var(--pk-navy); }
  .lead { font-size: 1.05rem; color: #44505e; }
  /* Edge to edge: the page's side padding is half Bootstrap's gutter, which grows with the root font size. */
  .topbar { background: var(--pk-navy); color: #fff; margin: 0 calc(var(--bs-gutter-x, 1.5rem) * -0.5);
    padding: 0.6rem calc(var(--bs-gutter-x, 1.5rem) * 0.5) 0.5rem; }
  .topbar-inner { max-width: 70rem; margin: 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 0.75rem; flex-wrap: wrap; }
  .share-page { display: flex; align-items: center; gap: 0.5rem; }
  .route-marker { font-size: 0.9rem; color: #5d6875; margin: 0 0 0.25rem 0; }
  .route-marker-link { padding: 0; font-size: inherit; vertical-align: baseline; }
  /* Explanations off (terms_js): technical names first, and the
     plain-English hints of terms hidden; the help under each field,
     notes, assumptions, departures and known differences stay. */
  .topbar-tools { display: flex; align-items: center; flex-wrap: wrap; gap: 0.5rem; }
  .terms-toggle { display: flex; align-items: center; gap: 0.35rem; color: #fff; font-size: 0.9rem; margin: 0 0.75rem 0 0; cursor: pointer; }
  .name-tech, .name-plain-alt { display: none; }
  .terms-mode .name-tech { display: inline; }
  .terms-mode .known-choice .choice-help { display: none; }
  .terms-mode .name-plain, .terms-mode .name-tech-alt { display: none; }
  /* Text that only explains, left out with explanations off, as field help is (19 November 2026). */
  .terms-mode .plain-only { display: none; }
  html:not(.terms-mode) .terms-only { display: none; }
  .terms-mode .hint, .terms-mode .form-terms, .terms-mode .also-called,
  .terms-mode .standard-name { display: none; }
  .terms-mode .form-terms-list .hint { display: block; }
  .share-page-btn { color: #fff; border: 1px solid rgba(255,255,255,.55); background: transparent; }
  .share-page-btn:hover, .share-page-btn:focus { color: var(--pk-navy); background: #fff; }
  /* A visible focus ring on the top bar's buttons (design review D-29). */
  .share-page-btn:focus-visible { outline: 3px solid #fff; outline-offset: 2px; box-shadow: 0 0 0 5px var(--pk-blue); }
  .brand { font-size: 1.35rem; font-weight: 700; letter-spacing: -0.02em; margin: 0; color: #fff; display: flex; align-items: center; gap: 0.6rem; }
  .brand .badge-proto { text-transform: none; letter-spacing: 0; font-size: 0.75rem; }
  .prototype-banner { font-size: 0.95rem; color: #44505e; background: #fff6e5; border-left: 4px solid var(--pk-amber); border-radius: 8px; padding: 0.6rem 0.9rem; margin: 0 0 1rem 0; }
  .badge-proto { display: inline-block; background: #f2b84b; color: #2b1d00; border-radius: 1rem; padding: 0.02rem 0.55rem;
                 font-size: 0.72rem; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; }
  .app-main { max-width: 70rem; margin: 0 auto 6rem auto; overflow-wrap: break-word; }
  /* Larger text on large screens, so the page doesn't look zoomed out there.
     Sizes are in rem, so the whole layout scales with it, and zooming in
     reflows the page instead of making it scroll sideways. */
  @media (min-width: 1400px) { html { font-size: 106.25%; } }
  @media (min-width: 1700px) { html { font-size: 112.5%; } }
  @media (min-width: 2100px) { html { font-size: 118.75%; } }
  /* Long unbroken text (the spec hash, web addresses) wraps instead of
     widening the page. */
  .result-panel li, .result-panel p, .about li, .about p { overflow-wrap: anywhere; }
  .app-main > .tabbable > .nav-tabs { border-bottom: 1px solid var(--pk-line); margin-top: 0.5rem; gap: 0.25rem; }
  .app-main > .tabbable > .nav-tabs .nav-link { border: 0; border-bottom: 3px solid transparent; border-radius: 0; color: #44505e; font-weight: 500; padding: 0.7rem 0.9rem; }
  .app-main > .tabbable > .nav-tabs .nav-link.active { background: transparent; color: var(--pk-blue); border-bottom-color: var(--pk-blue); }
  /* On a phone the tabs stay on one row and scroll sideways, so every page starts at the same height. */
  /* On a phone the tabs take short names so all five fit on one row
     (tab_title(), R/ui.R), and every page starts at the same height. */
  .tab-short { display: none; }
  .draft-offer { background: #e8f3fa; border: 1px solid #b9d9ec; border-radius: var(--pk-radius); padding: 0.9rem 1.1rem; margin: 0 0 1rem 0; }
  .draft-offer h3 { color: var(--pk-navy); font-weight: 650; margin-bottom: 0.3rem; }
  .draft-offer-actions { display: flex; flex-wrap: wrap; gap: 0.5rem; }
  /* Slider tick labels at the app's small text size (ionRangeSlider's
     default is 9px); on phones every other label, so they don't crowd. */
  .irs-grid-text { font-size: 0.78rem; color: #44505e; bottom: -0.4rem; }
  .irs--shiny .irs-min, .irs--shiny .irs-max { font-size: 0.78rem; }
  .irs--shiny .irs-single { font-size: 0.85rem; }
  .irs--shiny { margin-bottom: 0.4rem; }
  @media (max-width: 767px) { .irs-grid-text.js-grid-text-1, .irs-grid-text.js-grid-text-3, .irs-grid-text.js-grid-text-5,
    .irs-grid-text.js-grid-text-7, .irs-grid-text.js-grid-text-9 { display: none; } }
  .capabilities-fold > summary { font-weight: 600; color: var(--pk-blue); cursor: pointer; min-height: 44px; display: flex; align-items: center; }
  @media (max-width: 767px) { .app-main > .tabbable > .nav-tabs { flex-wrap: nowrap; overflow-x: auto; scrollbar-width: none; gap: 0; justify-content: space-between; }
    .app-main > .tabbable > .nav-tabs .nav-link { white-space: nowrap; padding: 0.7rem 0.55rem; }
    .tab-long { display: none; } .tab-short { display: inline; } }
  @media (max-width: 360px) { .app-main > .tabbable > .nav-tabs .nav-link { padding: 0.7rem 0.3rem; font-size: 0.9rem; } }
  .progress-steps ol { margin: 0.25rem 0 1rem 0; }
  .screen-nav { display: flex; justify-content: space-between; align-items: center; margin: -0.25rem 0 0.5rem 0; }
  .screen-nav .btn-link { padding: 0.35rem 0; text-decoration: none; font-weight: 500; min-height: 44px; }
  .screen-nav .back-link { color: var(--pk-blue); }
  .screen-nav .restart-link { color: #5a6573; margin-left: auto; }
  .screen-nav .btn-link:hover { text-decoration: underline; }
  .choices { display: grid; grid-template-columns: 1fr; gap: 0.75rem; }
  @media (min-width: 768px) { .choices:not(.list) { grid-template-columns: 1fr 1fr; } .route-choices { grid-template-columns: repeat(3, 1fr) !important; } }
  .choice { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow);
            padding: 1rem 1.15rem; color: var(--pk-navy); transition: transform .08s ease, box-shadow .12s ease, border-color .12s ease; }
  .choice .choice-label { font-size: 1.02rem; }
  .choice:hover, .choice:focus { background: #fff; color: var(--pk-navy); border-color: var(--pk-blue); transform: translateY(-1px);
                                  box-shadow: 0 2px 4px rgba(20,40,75,.08), 0 8px 24px rgba(20,40,75,.10); }
  .choice:hover .choice-help, .choice:focus .choice-help, .choice:active .choice-help { color: #3d4852; }
  .choice:active { background: #eef4fa; color: var(--pk-navy); }
  .choice-safety { background: transparent; box-shadow: none; border: 1.5px dashed #a9b3c1; }
  /* Each card's words start at its top, so a short answer doesn't float
     in a tall card beside a long one (12 November 2026). */
  .choices > .choice { display: flex; flex-direction: column; justify-content: flex-start; align-items: flex-start; text-align: left; }
  .choices-group { grid-column: 1 / -1; margin: 0.4rem 0 -0.2rem 0; font-size: 0.78rem; font-weight: 600; letter-spacing: 0.05em; text-transform: uppercase; color: #5a6b85; }
  .choices-group:first-child { margin-top: 0; }
  /* A new screen's card that happens to sit under the pointer doesn't
     light up until the pointer moves, so it doesn't look already chosen. */
  .pk-fresh .choice:hover:not(:focus) { border-color: var(--pk-line); transform: none; box-shadow: var(--pk-shadow); }
  .pk-fresh .choices-numbered > .choice:hover:not(:focus)::before { border-color: var(--pk-line); color: #5d6875; }
  .aim-main { margin-bottom: 0.75rem; }
  .aim-first { min-height: 6rem; padding: 1.25rem 1.4rem; }
  .aim-first .choice-label { font-size: 1.2rem; color: var(--pk-blue); }
  .aim-others-label { margin: 1.25rem 0 0.5rem; color: #3d4852; font-weight: 500; }
  .aim-others .choice { padding: 0.8rem 1rem; }
  .aim-others .choice-label { font-size: 0.98rem; }
  .aim-others .choice-help { font-size: 0.85rem; }
  .route-choices .choice { padding: 1.25rem; min-height: 7.5rem; }
  .route-choices .choice-label { font-size: 1.15rem; color: var(--pk-blue); margin-bottom: 0.25rem; }
  .route-choices .choice { display: flex; flex-direction: column; justify-content: flex-start; align-items: flex-start; }
  .route-icon { color: var(--pk-blue); margin-bottom: 0.6rem; }
  .route-choices .choice:hover .route-icon, .route-choices .choice:focus .route-icon { color: var(--pk-navy); }
  .route-tag { margin-top: auto; padding-top: 0.6rem; font-size: 0.72rem; font-weight: 600; letter-spacing: 0.05em; text-transform: uppercase; color: #5a6b85; }
  .start-recent { display: flex; flex-wrap: wrap; align-items: center; gap: 0.4rem; margin-top: 1.1rem; }
  .start-recent[hidden] { display: none; }
  .start-recent-title { font-size: 0.85rem; color: #5a6b85; margin-right: 0.25rem; }
  .start-recent-chip { min-height: 44px; text-align: left; }
  .feedback-lead { max-width: 46rem; }
  .feedback-kinds .shiny-options-group { display: flex; flex-wrap: wrap; gap: 0.45rem; }
  .feedback-kinds .radio { margin: 0; }
  .feedback-kinds .radio label { position: relative; display: inline-flex; align-items: center; min-height: 44px; padding: 0.35rem 0.95rem; border: 1px solid var(--pk-line);
    border-radius: 999px; background: #fff; cursor: pointer; font-size: 0.92rem; }
  .feedback-kinds .radio input { position: absolute; opacity: 0; width: 1px; height: 1px; }
  .feedback-kinds .radio label:has(input:checked) { background: var(--pk-blue); border-color: var(--pk-blue); color: #fff; }
  .feedback-kinds .radio label:has(input:focus-visible) { outline: 3px solid #f2b84b; outline-offset: 2px; }
  .feedback-send { margin-top: 1rem; }
  .labs-menu { display: grid; grid-template-columns: 1fr; gap: 0.9rem; margin-bottom: 0.75rem; }
  @media (min-width: 768px) { .labs-menu { grid-template-columns: repeat(2, 1fr); } }
  .labs-menu .labs-tool-card { display: flex; flex-direction: column; align-items: flex-start; margin: 0; padding: 1.1rem 1.25rem; }
  .labs-menu .labs-tool-card h3 { font-weight: 650; color: var(--pk-navy); margin-bottom: 0.35rem; }
  .labs-menu .labs-tool-card p { color: #3d4852; font-size: 0.93rem; }
  .labs-menu .labs-tool-card .btn { margin-top: auto; }
  @media (max-width: 767px) { .route-choices .choice { display: grid; grid-template-columns: auto 1fr; column-gap: 0.85rem; min-height: 0; padding: 1rem; }
    .route-choices .route-icon { grid-row: 1 / span 3; margin: 0.1rem 0 0 0; } .route-tag { padding-top: 0.35rem; } }
  .start-grid { display: grid; grid-template-columns: 1fr; gap: 1rem; }
  @media (min-width: 992px) { .start-grid { grid-template-columns: repeat(3, 1fr); } }
  .start-question { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); padding: 1rem 1.15rem 0.25rem 1.15rem; }
  .start-question .control-label .h5 { font-weight: 650; color: var(--pk-navy); }
  .start-question .radio { margin-bottom: 0.4rem; }
  .start-question .option-help { display: block; margin-top: 0.15rem; }
  /* Each option's help shows under the chosen option only; the others keep it for screen readers. */
  .start-question .radio label:not(:has(input:checked)) .option-help { position: absolute; width: 1px; height: 1px; overflow: hidden; clip: rect(0 0 0 0); white-space: nowrap; }
  /* The start screen (11 November 2026): what powerkit is, the three ways
     in with room around them, then one quiet row for everything else. */
  h2.start-title { font-size: 2.1rem; margin: 1.5rem 0 0.6rem; }
  .start-tester { font-size: 0.9rem; color: #4a5563; max-width: 47rem; margin: 1.5rem 0 0; padding: 0.85rem 1.1rem; background: #eef3f8; border-left: 4px solid var(--pk-blue); border-radius: 10px; }
  .start-lead { font-size: 1.1rem; line-height: 1.55; color: #44505e; max-width: 47rem; margin: 0 0 2.25rem; }
  h3.start-how { font-size: 1.25rem; font-weight: 650; color: var(--pk-navy); margin: 0 0 1rem; }
  .route-choices { gap: 1.25rem; margin: 0; }
  .route-choices .choice { position: relative; }
  @media (min-width: 768px) { .route-choices .choice { padding: 1.6rem 1.6rem 1.5rem; min-height: 11rem; }
    .route-choices .choice-label { font-size: 1.3rem; margin-bottom: 0.4rem; }
    .route-choices .choice-help { font-size: 0.98rem; line-height: 1.45; }
    .route-icon { box-sizing: content-box; padding: 0.65rem; border-radius: 12px; background: #e8f1f8; margin-bottom: 1.1rem; }
    .route-tag { position: absolute; top: 1.6rem; right: 1.4rem; margin: 0; } }
  .route-tag { padding: 0.25rem 0.7rem; border-radius: 999px; background: #e8f1f8; color: var(--pk-blue); font-size: 0.78rem; font-weight: 600; letter-spacing: 0; text-transform: none; }
  .start-recent { margin-top: 1rem; }
  .pk-footer a { color: inherit; text-decoration: none; border-bottom: 1px solid #c3ccd6; } .pk-footer a:hover, .pk-footer a:focus { color: var(--pk-blue); border-bottom-color: var(--pk-blue); }
  .start-more { display: flex; flex-wrap: wrap; align-items: flex-start; gap: 0.5rem 2.25rem; margin-top: 2.25rem; padding-top: 1.25rem; border-top: 1px solid var(--pk-line); }
  .start-more > * { min-height: 44px; }
  .start-more-link { display: inline-flex; align-items: center; gap: 0.5rem; font-weight: 500; font-size: 0.95rem; padding: 0.5rem 1rem; border-radius: 10px; text-decoration: none; background: #fff; }
  .start-more-icon { flex: none; color: var(--pk-blue); }
  .bayes-mode-toggle { display: flex; flex-wrap: wrap; align-items: center; gap: 0 0.9rem; max-width: 30rem; }
  .bayes-mode-toggle .form-switch { margin: 0; min-height: 44px; display: flex; align-items: center; gap: 0.5rem; padding-left: 0; }
  .bayes-mode-toggle .form-switch .form-check-input { margin: 0; float: none; flex: none; }
  .bayes-mode-what > summary { display: inline-flex; align-items: center; min-height: 44px; color: var(--pk-blue); cursor: pointer; list-style: none; font-size: 0.95rem; }
  .bayes-mode-what > summary::-webkit-details-marker { display: none; }
  .bayes-mode-what[open] { flex-basis: 100%; }
  .bayes-mode-what > p { max-width: 36rem; color: #4a5563; padding-bottom: 0.5rem; }
  .local-download { margin-left: auto; display: inline-flex; align-items: center; gap: 0.5rem; font-size: 0.95rem; color: #4a5563; }
  @media (max-width: 767px) { .local-download { margin-left: 0; } .route-choices .route-tag { justify-self: start; } h2.start-title { font-size: 1.6rem; margin-top: 0.5rem; } .start-lead { font-size: 1rem; margin-bottom: 1.5rem; } }
  .saved-projects { margin-top: 1.25rem; background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); padding: 1rem 1.25rem 0.5rem; }
  .saved-projects[hidden] { display: none; }
  .saved-projects .shiny-input-container { width: 100%; max-width: 30rem; }
  .saved-projects-grid { display: grid; grid-template-columns: 1fr; gap: 1rem; padding-bottom: 0.5rem; }
  @media (min-width: 768px) { .saved-projects-grid { grid-template-columns: 1fr 1fr; } .saved-projects-grid .mt-4 { margin-top: 0.5rem !important; } }
  .endpoint-card { border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); }
  .endpoint-card > .card-body { padding: 1.5rem 1.75rem; }
  .endpoint-card .card-title { color: var(--pk-navy); font-weight: 650; }
  .status { border-radius: 10px; font-size: 0.92rem; }
  .card-effect { background: var(--pk-bg); border-radius: 10px; padding: 0.75rem 1rem 0.25rem 1rem; margin-bottom: 0.75rem; font-size: 0.95rem; }
  .card-effect h3, .card-effect h4 { font-weight: 650; color: var(--pk-navy); }
  .card-effect ul { margin-bottom: 0.5rem; }
  .form-group-box, .form-settings, .form-guess, .effect-help, .analysis-row, .plan-item, .labs-tool-card { border-radius: var(--pk-radius); border-color: var(--pk-line); box-shadow: var(--pk-shadow); }
  .form-section-effect > .form-group-box { border-color: var(--pk-blue); }
  .form-section-title { color: var(--pk-navy); font-weight: 650; }
  .trail-title { font-size: 0.8rem; }
  .chip { background: #fff; border-color: var(--pk-line); }
  .result-panel { margin-top: 1.5rem; }
  #form_result [tabindex] { scroll-margin-top: 1rem; }
  .result-card { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); padding: 1.25rem 1.5rem; margin-bottom: 1rem; }
  .result-card h3, .result-card h4 { color: var(--pk-navy); font-weight: 650; }
  .result-main { border-top: 5px solid var(--pk-blue); }
  .result-main .result-headline { font-size: 1.4rem; font-weight: 600; color: var(--pk-navy); line-height: 1.35; }
  /* The result (1 November 2026): the answer as one figure, then how sure
     it is, then the write-up and downloads, then how it was calculated. */
  .result-sections { display: flex; flex-wrap: wrap; gap: 0.4rem; margin: 0 0 0.75rem 0; }
  .result-sections a { font-size: 0.85rem; padding: 0.3rem 0.8rem; border-radius: 999px; border: 1px solid var(--pk-line); background: #fff;
                       color: var(--pk-navy); text-decoration: none; min-height: 34px; display: inline-flex; align-items: center; }
  .result-sections a:hover, .result-sections a:focus { border-color: var(--pk-blue); color: var(--pk-blue); }
  .result-card[id] { scroll-margin-top: 1rem; }
  .result-hero { display: flex; flex-wrap: wrap; gap: 1rem 2rem; align-items: center; margin: 0.5rem 0 1rem 0; padding: 1rem 1.25rem;
                 border-radius: var(--pk-radius); background: linear-gradient(135deg, #eef4fb 0%, #f7f9fc 100%); border: 1px solid #dbe6f3; }
  .result-figure { display: flex; flex-direction: column; min-width: 12rem; }
  .result-figure-value { font-size: 3.4rem; line-height: 1; font-weight: 750; color: var(--pk-navy); letter-spacing: -0.02em; font-variant-numeric: tabular-nums; }
  .result-figure-label { font-size: 1.05rem; font-weight: 600; color: var(--pk-navy); margin-top: 0.3rem; }
  .result-figure-sub { font-size: 0.9rem; color: #4a5568; }
  .result-assumes { flex: 1 1 18rem; }
  .result-assumes-title { display: block; font-size: 0.72rem; text-transform: uppercase; letter-spacing: 0.08em; color: #5a6b85; margin-bottom: 0.35rem; }
  .result-assumes ul { list-style: none; padding: 0; margin: 0; display: flex; flex-wrap: wrap; gap: 0.35rem; }
  .result-assumes li { background: #fff; border: 1px solid #d5dfec; border-radius: 999px; padding: 0.2rem 0.75rem; font-size: 0.85rem; color: #1f2d45; }
  .result-main.has-hero .result-headline { font-size: 1.05rem; font-weight: 500; color: #2d3b52; }
  .result-main.has-hero > p:not(.result-headline):not(.result-reading):not(.result-guess) { font-size: 0.92rem; color: #4a5568; margin-bottom: 0.45rem; }
  .result-main.has-hero .result-reading { font-size: 1rem; }
  .result-save .nav-buttons { display: flex; flex-wrap: wrap; gap: 0.5rem; }
  /* The answer said once (design review D-22, 12 November 2026). */
  #result-heading:focus { outline: none; }
  #result-heading:focus-visible { outline: 3px solid var(--pk-blue); outline-offset: 3px; border-radius: 4px; }
  .result-main.has-hero .result-headline .result-reading { font-size: inherit; }
  .result-compare { margin: 0.75rem 0 1rem; }
  .result-compare-tables { display: flex; flex-wrap: wrap; gap: 0.75rem 2rem; }
  .result-compare-table { border-collapse: collapse; font-size: 0.9rem; font-variant-numeric: tabular-nums; }
  .replication-workspace .result-table caption { caption-side: top; font-weight: 600; color: #2b3a52; }
  .labs-more-question { margin: 0 0 0.75rem 0; }
  .plans-row-delete { margin-left: auto; }
  .result-compare-table caption { caption-side: top; padding: 0 0 0.25rem; font-size: 0.78rem; text-transform: uppercase; letter-spacing: 0.06em; color: #5a6b85; }
  .result-compare-table th, .result-compare-table td { padding: 0.3rem 0.85rem 0.3rem 0; text-align: left; vertical-align: top; border-bottom: 1px solid var(--pk-line); }
  .result-compare-table thead th { font-weight: 600; color: #4a5568; }
  .result-compare-table tbody th { font-weight: 500; color: #4a5568; padding-right: 1.25rem; }
  .result-compare-table td { color: #1f2d45; }
  .result-compare-table .is-current { font-weight: 700; color: var(--pk-navy); }
  .result-compare-groups { display: block; font-size: 0.78rem; font-weight: 400; color: #5a6b85; }
  .result-compare-note { font-size: 0.85rem; color: #4a5568; margin: 0.4rem 0 0; }
  .result-main .result-details { font-size: 0.88rem; color: #4a5568; margin: 0.75rem 0 0.5rem; }
  .result-main .result-details > strong { color: #2d3b52; }
  /* Downloads (D-24) and the technical records (D-23). */
  .result-downloads-notes { list-style: none; padding: 0; margin: 0.6rem 0 0.25rem; color: #4a5568; }
  .result-downloads-notes li { margin: 0.1rem 0; }
  .simulated-data { margin-top: 1rem; padding-top: 0.75rem; border-top: 1px solid var(--pk-line); }
  .simulated-data-note { margin: 0.4rem 0 0; }
  .result-how details.result-validation, .result-how details.result-more { margin: 0.25rem 0 0; }
  .result-how details.result-validation > summary, .result-how details.result-more > summary,
  .simulated-data-more > summary { cursor: pointer; color: var(--pk-blue); font-size: 0.95rem; min-height: 36px; display: flex; align-items: center; }
  .result-how h4.h6 { margin-top: 1rem; }
  .result-records-body { border-left: 3px solid var(--pk-line); padding: 0.25rem 0 0.25rem 1rem; margin: 0.25rem 0 0.5rem; }
  .result-sure .explore-panel, .result-sure .scenario-panel, .result-sure .assumption-panel { margin-top: 1rem; padding-top: 1rem; border-top: 1px solid var(--pk-line); }
  .assumption-panel td .form-group { max-width: 8rem; min-width: 4rem; margin-bottom: 0; }
  .assumption-panel td:first-child { overflow-wrap: anywhere; }
  .result-learn { margin: 0.75rem 0 1rem; color: #3d4852; }
  .writeup-head { display: flex; align-items: center; justify-content: space-between; gap: 0.5rem; flex-wrap: wrap; margin: 0.5rem 0 0.3rem 0; }
  .writeup-head label { margin: 0; font-weight: 600; }
  .writeup-copied { color: #1e6b3a; }
  @media (max-width: 600px) { .result-figure-value { font-size: 2.6rem; } .result-hero { padding: 0.9rem; } }
  .study-plan-list { list-style: none; padding: 0; margin: 0 0 1rem 0; counter-reset: plan; display: flex; flex-direction: column; gap: 0.6rem; }
  .study-plan-list .plan-item { counter-increment: plan; position: relative; display: flex; align-items: center; gap: 1rem; background: #fff; border: 1px solid var(--pk-line);
    border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); padding: 0.85rem 1rem 0.85rem 3.4rem; }
  .study-plan-list .plan-item::before { content: counter(plan); position: absolute; left: 1rem; top: 50%; transform: translateY(-50%); width: 1.7rem; height: 1.7rem; border-radius: 50%;
    background: #eef3f9; color: var(--pk-navy); font-weight: 700; font-size: 0.85rem; display: flex; align-items: center; justify-content: center; }
  .plan-item-sets { border-color: var(--pk-blue); }
  .plan-item-sets::before { background: var(--pk-blue); color: #fff; }
  .plan-item-body { flex: 1 1 auto; min-width: 0; }
  .plan-item-body p { margin: 0.2rem 0 0; color: #4a5568; }
  .plan-item-name { color: var(--pk-navy); }
  .plan-item-tag { display: inline-block; margin-left: 0.5rem; font-size: 0.72rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em;
    color: var(--pk-blue); background: #e8f1f8; border-radius: 999px; padding: 0.1rem 0.55rem; vertical-align: 0.1em; }
  .plan-item-n { display: flex; flex-direction: column; align-items: flex-end; min-width: 5rem; }
  /* Feedback: a page of its own, opened from the top bar's Feedback button
     (the layout review of 16 November 2026), not from the tab row. */
  .nav-tabs .nav-link[data-value='Feedback'] { display: none; }
  .plan-unsaved-dot { display: inline-block; width: 0.5rem; height: 0.5rem; border-radius: 50%; background: var(--pk-amber); margin-left: 0.35rem; vertical-align: middle; }
  .plan-status-unsaved { color: #7a4b00; font-weight: 600; }
  .plan-status-saved { color: #2f5a35; }
  .plans-list { list-style: none; padding: 0; }
  .plans-row { background: #fff; border: 1px solid var(--pk-line); border-radius: 10px; padding: 0.6rem 1rem; margin-bottom: 0.6rem; display: flex; flex-wrap: wrap; gap: 0.25rem 1rem; align-items: baseline; }
  .plans-row-current { border-left: 4px solid var(--pk-navy); }
  .plans-row-name { font-weight: 700; font-size: 1.05rem; padding: 0; text-align: left; min-height: 44px; }
  .plans-row-facts { color: #3d4852; }
  .plans-keep-note { color: #4a3b16; }
  .plan-title { margin-bottom: 0.25rem; overflow-wrap: anywhere; }
  .plan-item-controls { display: flex; flex-wrap: wrap; gap: 0.5rem; align-items: center; margin-top: 0.4rem; }
  .plan-item-controls .plan-role { width: auto; }
  .plan-note-edit textarea { min-width: 16rem; }
  .plan-target { display: inline-flex; gap: 0.4rem; align-items: center; }
  .plan-target select { width: auto; max-width: 18rem; }
  .plan-item-n-value { font-size: 1.6rem; font-weight: 700; line-height: 1; color: var(--pk-navy); font-variant-numeric: tabular-nums; }
  .plan-item-n-unit { font-size: 0.75rem; color: #5a6b85; }
  .plan-remove { color: #5d6875; min-height: 44px; }
  .plan-remove:hover, .plan-remove:focus { color: #b42318; }
  .plan-hero .plan-hero-text { flex: 1 1 18rem; margin: 0; }
  .plan-empty ol { margin-bottom: 0; }
  .plan-running { margin-bottom: 1rem; }
  .plan-running-list { list-style: none; padding: 0; margin: 0; display: flex; flex-direction: column; gap: 0.75rem; }
  .plan-running-item .kept-bar { display: block; margin: 0.35rem 0 0.25rem; }
  .calc-keep { margin: 0.5rem 0 0.75rem; }
  .plan-note { background: #fff8eb; border: 1px solid #f1d9a6; border-left: 4px solid var(--pk-amber); border-radius: 10px; padding: 0.75rem 1rem; color: #4a3b16; }
  .ws-quick-note { background: #eef5fb; border: 1px solid #cfe0ef; border-left: 4px solid var(--pk-blue); border-radius: 10px; padding: 0.7rem 1rem; font-size: 0.92rem; }
  .ws-table td { vertical-align: middle; }
  .ws-bar-col { min-width: 11rem; }
  .ws-bar { position: relative; height: 0.7rem; background: #edf1f6; border-radius: 999px; overflow: hidden; margin: 0.2rem 0 0.25rem; }
  .ws-bar-ci { position: absolute; top: 0; bottom: 0; background: rgba(20, 40, 75, 0.22); border-left: 2px solid var(--pk-navy); border-right: 2px solid var(--pk-navy); z-index: 2; }
  .ws-bar-fill { position: absolute; left: 0; top: 0; bottom: 0; background: #7fb0d6; z-index: 1; }
  .ws-bar-text { font-size: 0.8rem; color: #4a5568; }
  .ws-implied-block + .ws-implied-block { margin-top: 0.75rem; }
  .ws-implied-title { margin-bottom: 0.25rem; }
  @media (max-width: 600px) { .study-plan-list .plan-item { flex-wrap: wrap; padding-left: 3rem; } .study-plan-list .plan-item::before { top: 1.1rem; transform: none; left: 0.8rem; }
    .plan-item-n { flex-direction: row; align-items: baseline; gap: 0.35rem; } .plan-item-n-value { font-size: 1.3rem; } }
  .result-more { margin: 0.75rem 0 0 0; }
  .result-more > summary { cursor: pointer; color: var(--pk-blue); min-height: 44px; display: flex; align-items: center; }
  /* The screen's next step, pinned to the bottom of the window. */
  .action-bar { position: sticky; bottom: 0; z-index: 10; justify-content: flex-end; background: rgba(255,255,255,.96);
                backdrop-filter: blur(6px); border-top: 1px solid var(--pk-line); margin: 1.5rem 0 0 0; padding: 0.75rem 1rem;
                box-shadow: 0 -4px 16px rgba(20,40,75,.06); border-radius: var(--pk-radius) var(--pk-radius) 0 0; }
  .action-bar .btn { min-height: 44px; padding-left: 1.25rem; padding-right: 1.25rem; border-radius: 10px; font-weight: 600; }
  .btn-primary { background: var(--pk-blue); border-color: var(--pk-blue); }
  /* The analysis list for 'I know my analysis' (1 November 2026): a large search box with a live
     count, common starting points, and each group as a card whose
     analyses sit in an even grid, with their status as a small label. */
  .known-search { margin: 0.5rem 0 0.75rem 0; }
  .known-search .form-label { font-weight: 600; color: var(--pk-navy); }
  .known-search-box { position: relative; }
  .known-search-icon { position: absolute; left: 0.9rem; top: 50%; transform: translateY(-50%); color: #5a6573; pointer-events: none; }
  .known-search-box .form-control { min-height: 52px; padding-left: 2.6rem; font-size: 1.05rem; border-radius: 12px;
                                    border: 1.5px solid #c6cfdb; box-shadow: var(--pk-shadow); }
  .known-search-box .form-control:focus { border-color: var(--pk-blue); box-shadow: 0 0 0 0.2rem rgba(10,90,140,.18); }
  .known-count-line { font-size: 0.88rem; color: #5a6573; margin: 0.4rem 0 0 0; }
  .known-none { background: #fff; border: 1.5px dashed #a9b3c1; border-radius: var(--pk-radius); padding: 0.75rem 1rem; }
  .known-inline-link { padding: 0; vertical-align: baseline; border: 0; }
  .known-section-title { font-size: 1rem; font-weight: 650; color: var(--pk-navy); text-transform: none; margin: 0; }
  .known-shortcuts { margin: 1.25rem 0 1.5rem 0; }
  .known-shortcut-list { display: flex; flex-wrap: wrap; gap: 0.5rem; margin-top: 0.6rem; }
  .known-shortcut { background: #fff; border: 1px solid var(--pk-line); border-radius: 999px; color: var(--pk-navy); font-size: 0.92rem;
                    font-weight: 500; padding: 0.5rem 0.95rem; min-height: 44px; box-shadow: 0 1px 2px rgba(20,40,75,.06); text-align: left; }
  .known-shortcut:hover, .known-shortcut:focus { border-color: var(--pk-blue); color: var(--pk-blue); }
  .known-groups-head { display: flex; align-items: center; justify-content: space-between; gap: 0.5rem; margin: 0.5rem 0 0.6rem 0; }
  .known-open-all { font-size: 0.9rem; min-height: 44px; padding: 0 0.25rem; }
  .known-family { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); margin-bottom: 0.6rem; }
  .known-family > summary { list-style: none; cursor: pointer; display: flex; align-items: center; gap: 0.75rem; min-height: 56px;
                            padding: 0.7rem 1.1rem; font-size: 1.05rem; font-weight: 600; color: var(--pk-navy); border-radius: var(--pk-radius); }
  .known-family > summary::-webkit-details-marker { display: none; }
  .known-family > summary::after { content: ''; width: 0.55rem; height: 0.55rem; border-right: 2px solid #5a6573; border-bottom: 2px solid #5a6573;
                                   transform: rotate(45deg); margin: -0.2rem 0.2rem 0 0; transition: transform .12s ease; flex: none; }
  .known-family[open] > summary::after { transform: rotate(225deg); margin-top: 0.2rem; }
  .known-family > summary:hover { background: #f8fafc; }
  .known-family > summary:hover .known-family-label { color: var(--pk-blue); }
  .known-family-label { flex: 1 1 auto; }
  .known-family-count { flex: none; background: #eef3fa; color: var(--pk-blue); border-radius: 999px; font-size: 0.8rem; font-weight: 600;
                        padding: 0.1rem 0.6rem; white-space: nowrap; }
  .known-family[open] > summary { border-bottom: 1px solid var(--pk-line); border-radius: var(--pk-radius) var(--pk-radius) 0 0; }
  .known-family-items { display: grid; grid-template-columns: 1fr; gap: 0.6rem; padding: 0.9rem 1rem 1rem 1rem; }
  @media (min-width: 768px) { .known-family-items { grid-template-columns: 1fr 1fr; } }
  /* The groups in two columns on a wide screen (12 November 2026): one
     column of fourteen full-width bars was a long grey ladder. */
  @media (min-width: 992px) {
    .known-groups { display: grid; grid-template-columns: 1fr 1fr; column-gap: 0.75rem; align-items: start; }
    .known-groups-column { min-width: 0; }
    .known-groups .known-family-items { grid-template-columns: 1fr; }
  }
  .known-way-out { margin-top: 1.25rem; color: #3d4852; }
  .known-item { display: flex; }
  .known-item[hidden] { display: none; }
  /* A test version found by its own name, under its analysis. */
  .known-item { flex-direction: column; }
  .known-versions { display: flex; flex-direction: column; align-items: flex-start; padding-left: 1rem; }
  .known-version { padding: 0.2rem 0; text-align: left; font-size: 0.92rem; }
  .known-version[hidden] { display: none; }
  .known-version-kind { color: #4d5964; }
  .known-choice { width: 100%; box-shadow: none; border: 1px solid var(--pk-line); padding: 0.8rem 1rem;
                  display: flex; flex-direction: column; align-items: flex-start; justify-content: flex-start; }
  .known-choice .choice-label { font-size: 0.98rem; }
  .known-choice-not { background: #f7f8fa; }
  .known-choice-not .choice-label { color: #3d4852; }
  .known-badge { display: inline-block; margin-top: 0.45rem; border-radius: 999px; padding: 0.05rem 0.55rem; font-size: 0.74rem; font-weight: 600; }
  .known-badge-progress { background: #fdf1d8; color: #6b4500; }
  .known-badge-soon { background: #fff0d1; color: #7a4f00; }
  .known-badge-not { background: #e9ecef; color: #3d4852; }
  /* The input screen (1 November 2026): each group's title sits inside its
     box instead of on its border; sections are spaced and marked; numbers
     get a box their size; the two kinds of effect-size help look alike. */
  .form-section { margin: 0 0 1.75rem 0; }
  .form-section-title { display: flex; align-items: center; gap: 0.6rem; font-size: 1.15rem; margin: 1.75rem 0 0.75rem 0;
                        padding-bottom: 0.45rem; border-bottom: 1px solid var(--pk-line); }
  .form-section:first-of-type .form-section-title { margin-top: 1rem; }
  .form-group-box { padding: 1rem 1.25rem 0.5rem 1.25rem; margin-bottom: 0.9rem; }
  /* A box's heading takes only its own width, so its info button sits
     beside it (19 November 2026: at full width the button dropped to a
     line of its own); what follows the button clears the heading. */
  .form-group-box > legend, .form-group-box legend.h6 { float: left; width: auto; max-width: calc(100% - 2.5rem); padding: 0; margin: 0 0.35rem 0.6rem 0;
                                                     font-size: 1rem; font-weight: 650; color: var(--pk-navy); line-height: 1.35; }
  .form-group-box > legend + *:not(.group-more):not(.rep-note) { clear: left; }
  .form-section-effect > .form-group-box { border-width: 2px; }
  .form-section-effect > .form-group-box > legend { color: var(--pk-blue); }
  .form-field label, .form-field .control-label { font-weight: 550; color: #1d2733; margin-bottom: 0.3rem; }
  .form-field .form-control, .form-field .form-select { border-radius: 10px; border-color: #c6cfdb; }
  .form-field .form-control:focus, .form-field .form-select:focus { border-color: var(--pk-blue); box-shadow: 0 0 0 0.2rem rgba(10,90,140,.18); }
  @media (min-width: 768px) {
    .form-field input[inputmode='decimal'] { max-width: 16rem; }
    /* Labs' number boxes are sized like the input screen's. */
    .labs input[type='number'], #labs_n, #labs_p1, #labs_rows, #labs_cols, #labs_power, #labs_alpha,
    #pub_value, #pub_df, #pub_df1, #pub_n, #pub_n1, #pub_n2 { max-width: 16rem; }
    .form-field .form-select, .form-field select.form-control { max-width: 42rem; }
  }
  .field-help, .default-source { color: #5a6573; }
  .form-terms > summary, .effect-help > summary { list-style: none; }
  .form-terms > summary::-webkit-details-marker, .effect-help > summary::-webkit-details-marker { display: none; }
  /* These folds use the app's one chevron (22 November 2026); the circled '?' turned with it. */
  .effect-unsure, .effect-help { background: #eef3fa; border: 0; box-shadow: none; border-radius: var(--pk-radius); padding: 0.75rem 1.1rem; margin-bottom: 0.75rem; }
  .effect-help > summary { min-height: 32px; }
  .effect-unsure .btn { border-radius: 8px; }
  /* One card style in the effect section (12 November 2026): the effect
     and its source are white cards like every other group (blue borders
     are kept for focus and the chosen answer), and the two helpers above
     them are quiet lines rather than two more coloured panels. */
  .form-section-effect > .form-group-box { border: 1px solid var(--pk-line); }
  .form-section-effect > .form-group-box > legend { color: var(--pk-navy); }
  .effect-unsure, .effect-help { background: transparent; padding: 0.15rem 0; margin-bottom: 0.4rem; }
  .effect-unsure .btn { border: 0; padding: 0; margin: 0 0 0 0.25rem !important; color: var(--pk-blue); text-decoration: underline; background: none; vertical-align: baseline; min-height: 0; }
  .effect-unsure > div:last-child { display: inline; }
  .effect-unsure .explanation, .effect-unsure > div:first-child { display: inline; }
  .form-settings, .form-guess { padding: 0.6rem 1.25rem; }
  .form-settings-change { color: var(--pk-blue); }
  .form-settings > summary:hover .form-settings-change { text-decoration: underline; }
  .form-settings[open] .form-settings-change { display: none; }
  .form-names { background: #fff; border: 1px solid var(--pk-line); border-radius: var(--pk-radius); box-shadow: var(--pk-shadow); margin-bottom: 0.9rem; }
  .form-names > summary { cursor: pointer; min-height: 52px; padding: 0.7rem 1.25rem; display: flex; flex-wrap: wrap; align-items: baseline; gap: 0.15rem 0.6rem; }
  .form-names-title { font-weight: 650; color: var(--pk-navy); }
  .form-names-note { font-size: 0.85rem; color: #5a6573; }
  .form-names > summary { list-style: none; }
  .form-names > summary::-webkit-details-marker { display: none; }
  .form-names > summary::after { content: ''; margin-left: auto; align-self: center; width: 0.55rem; height: 0.55rem; border-right: 2px solid #5a6573;
                                 border-bottom: 2px solid #5a6573; transform: rotate(45deg); transition: transform .12s ease; }
  .form-names[open] > summary::after { transform: rotate(225deg); }
  .form-names > .form-group-box { border: 0; box-shadow: none; margin: 0; padding-top: 0.25rem; }
  .usual-value { min-height: 44px; min-width: 44px; max-width: 100%; white-space: normal; margin-top: 0.35rem; }
  .action-bar .form-needed { text-decoration: none; margin-right: auto; padding-left: 0.25rem; padding-right: 0.25rem; font-weight: 600; color: #8a4b00; text-align: left; }
  .action-bar .form-needed::before { content: ''; display: inline-block; width: 0.55rem; height: 0.55rem; border-radius: 50%; background: currentColor; margin-right: 0.45rem; vertical-align: 1px; }
  .action-bar .form-needed:not(:disabled):hover { text-decoration: underline; }
  .action-bar .form-needed.form-needed-done, .action-bar .form-needed:disabled { color: #1d5434; opacity: 1; text-decoration: none; }
  /* Questions still needed, once Still needed is clicked (23 November
     2026): a soft amber edge and tag, which clear as each is answered. */
  .needs-answer { position: relative; background: #fffaf0; border: 1px solid #f1d9a6; border-left: 4px solid var(--pk-amber); border-radius: 0.5rem; padding: 0.5rem 0.75rem; margin-left: calc(-0.75rem - 4px); margin-right: -0.75rem; animation: pk-needs 0.9s ease-out 1; }
  .needs-answer::after { content: 'Needed'; position: absolute; top: 0.45rem; right: 0.6rem; font-size: 0.75rem; font-weight: 600; color: #8a4b00; background: #fff3dc; border: 1px solid #f1d9a6; border-radius: 999px; padding: 0 0.5rem; }
  @keyframes pk-needs { from { background: #ffe9bf; } to { background: #fffaf0; } }
  @media (prefers-reduced-motion: reduce) { .needs-answer { animation: none; } }
  /* A field reached with Tab, or scrolled to by a step or a 'needed' link, stops above the
     sticky action bar instead of under it (WCAG 2.4.11, focus not obscured). */
  @media (min-width: 576px) { html:has(.action-bar) { scroll-padding-bottom: 6.5rem; } }
  /* On phones actions follow the fields so a sticky bar cannot obscure touch targets. */
  @media (max-width: 575px) {
    .action-bar { position: static; flex-wrap: wrap; gap: 0.4rem 0.5rem; padding: 0.5rem 0.75rem; }
    .action-bar .form-needed { flex: 1 0 100%; min-height: 32px; font-size: 0.88rem; padding-top: 0; padding-bottom: 0; }
    .action-bar .btn:not(.form-needed) { flex: 1 1 0; padding-left: 0.5rem; padding-right: 0.5rem; font-size: 0.92rem; }
  }
  @media print { .topbar, .screen-nav, .action-bar, .saved-projects { display: none !important; } }
  @media print { header, .nav-tabs, .nav-buttons, .labs-sde summary + p, .labs-notice { display: none !important; } }
  /* One look for the same control on every screen (design review, 16
     November 2026). Buttons, text boxes, menus and file pickers outside
     the input form kept Bootstrap's square corners and dark grey borders
     beside the form's rounded ones; the Labs sliders kept the default
     light blue; and a fold whose summary is laid out with flex lost its
     arrow, so it read as a line of blue text rather than something that
     opens. */
  .btn { --bs-btn-border-radius: 10px; }
  .btn-sm, .btn-group-sm > .btn { --bs-btn-border-radius: 8px; }
  .btn-outline-secondary { --bs-btn-color: var(--pk-navy); --bs-btn-border-color: #8794a6; --bs-btn-hover-bg: var(--pk-navy); --bs-btn-hover-border-color: var(--pk-navy);
    --bs-btn-active-bg: var(--pk-navy); --bs-btn-active-border-color: var(--pk-navy); background: #fff; }
  .btn-outline-secondary:hover, .btn-outline-secondary:active { background: var(--pk-navy); }
  /* A text box's edge has 3:1 contrast against the white behind it
     (WCAG 1.4.11): #8794a6 is 3.1:1, where the form's earlier #c6cfdb
     was 1.6:1. */
  .app-main .form-control, .app-main .form-select, .app-main .form-field .form-control, .app-main .form-field .form-select { border-radius: 10px; border-color: #8794a6; }
  .app-main .form-control:focus, .app-main .form-select:focus { border-color: var(--pk-blue); box-shadow: 0 0 0 0.2rem rgba(10,90,140,.18); }
  .app-main .input-group > .form-control:not(:first-child) { border-top-left-radius: 0; border-bottom-left-radius: 0; }
  .app-main .input-group .btn-file, .app-main .input-group > .input-group-btn > .btn, .app-main .input-group > .input-group-prepend > .btn, .app-main .input-group > label.btn {
    border-radius: 10px 0 0 10px; border-color: #8794a6; background: #fff; color: var(--pk-navy); }
  .app-main .input-group .btn-file:hover { background: #eef4fb; color: var(--pk-navy); }
  .app-main [aria-invalid='true'] { border-color: #a12a2a !important; }
  .irs--shiny .irs-bar { background: var(--pk-blue); border-top-color: var(--pk-blue); border-bottom-color: var(--pk-blue); }
  .irs--shiny .irs-single, .irs--shiny .irs-from, .irs--shiny .irs-to { background: var(--pk-blue); }
  .irs--shiny .irs-handle { background: var(--pk-blue); border-color: var(--pk-blue); box-shadow: 0 1px 3px rgba(20,40,75,.3); }
  .irs--shiny .irs-handle:hover, .irs--shiny .irs-handle.state_hover, .irs--shiny .irs-handle:active { background: #084a73; }
  .irs--shiny .irs-min, .irs--shiny .irs-max { background: #e9eef4; color: #44505e; }
  /* One fold style across the app (22 November 2026): a small chevron that
     turns when the section opens, in place of the browser's triangle, and no
     underline, which is kept for links to other pages. :where() keeps this
     weaker than a fold's own marker (the help '?', the timeline dot). */
  :where(details) > summary { list-style: none; }
  :where(details) > summary::-webkit-details-marker { display: none; }
  :where(details) > summary::before {
    content: ''; flex: none; display: inline-block; width: 0.45rem; height: 0.45rem; margin: 0 0.6rem 0 0.15rem; border-right: 2px solid currentColor; border-bottom: 2px solid currentColor;
    transform: rotate(-45deg); transition: transform .15s ease; vertical-align: 0.15em; }
  :where(details[open]) > summary::before { transform: rotate(45deg); vertical-align: 0.3em; }
  .explanation-help > summary::before, .known-family > summary::before, .form-names > summary::before { content: none; }
  @media (prefers-reduced-motion: reduce) { :where(details) > summary::before { transition: none; } }
  /* The optional sections at the foot of a form share one card, a row each,
     instead of a bare line and two separate cards (22 November 2026). */
  .form-extras { background: #fff; border: 1px solid var(--pk-line, #dde2ea); border-radius: var(--pk-radius, 0.6rem); box-shadow: var(--pk-shadow, none); padding: 0 1.25rem; margin: 1rem 0; }
  .form-extras > details { border: 0; box-shadow: none; border-radius: 0; margin: 0; padding: 0.15rem 0; background: none; }
  .form-extras > details + details { border-top: 1px solid var(--pk-line, #dde2ea); }
  .form-extras > details > summary { cursor: pointer; min-height: 44px; padding: 0.6rem 0; }
  .form-extras > details[open] { padding-bottom: 0.75rem; }
  .card-more > summary:hover, .rep-more > summary:hover, .mismatch summary:hover, .bayes-mode-what > summary:hover { text-decoration: underline; }
  /* Text links that are buttons start at the column's edge, like the text around them. */
  .known-open-all { padding-left: 0; padding-right: 0; }
  /* The unknown-effect line's action is a link in the sentence. */
  .effect-unsure .effect-unsure-go { color: var(--pk-blue); font-weight: 600; text-decoration: underline; }
  .effect-unsure .terms-only .effect-unsure-go { margin-left: 0.25rem; }
  /* The action bar is a whole rounded bar, pinned a little above the
     window's edge: with only its top corners rounded it looked cut off
     when it came to rest at the foot of the page. */
  .action-bar { border: 1px solid var(--pk-line); border-radius: var(--pk-radius); bottom: 0.6rem; box-shadow: 0 4px 18px rgba(20,40,75,.12); }
  /* A fold's one line sits in the middle of its box. */
  .form-settings > summary, .form-guess > summary { padding: 0.6rem 0; min-height: 44px; }
  .form-settings, .form-guess { padding-top: 0.15rem; padding-bottom: 0.15rem; }
  .form-settings[open], .form-guess[open] { padding-bottom: 0.75rem; }
  .form-draft-save { display: flex; flex-wrap: wrap; align-items: center; gap: 0.5rem; }
  .form-draft-save[hidden] { display: none; }
  .form-draft-save > p, .form-draft-save > .small, .form-draft-save > div:not(.share-link) { flex: 1 0 100%; margin: 0; }
  .result-card p + h4.h6, .result-card ul + h4.h6 { margin-top: 1rem; }
  @media (max-width: 575px) { .keep-result-actions > *, .keep-result-actions .btn { width: 100%; }
    .keep-result-actions .study-plan-bar { display: block; } }
"

# After each screen change, move keyboard and screen-reader focus to the new
# screen's main heading, so users don't have to tab back down from the top.
copy_js <- "
  // Copy text in the browser (nothing is sent to the server or anywhere else).
  window.pkCopyText = function(text, status, failMsg) {
    var done = function(msg) { if (status) { status.textContent = msg; status.classList.remove('visually-hidden'); } };
    var ok = 'Copied. Paste it anywhere: an email, a document or a message to a colleague.';
    var fail = failMsg || 'Couldn\\'t copy automatically. Select the text in the box below and copy it.';
    // Older browsers and some settings block the clipboard API: copy from a
    // hidden text box instead.
    var fallback = function() {
      var box = document.createElement('textarea');
      box.value = text; box.setAttribute('readonly', ''); box.style.position = 'fixed'; box.style.opacity = '0';
      document.body.appendChild(box); box.select();
      var copied = false; try { copied = document.execCommand('copy'); } catch (e) {}
      document.body.removeChild(box);
      done(copied ? ok : fail);
    };
    if (navigator.clipboard && window.isSecureContext) {
      navigator.clipboard.writeText(text).then(function() { done(ok); }, fallback);
    } else {
      fallback();
    }
  };
  window.pkCopy = function(id) {
    var el = document.getElementById(id);
    if (el) pkCopyText(el.value, document.getElementById(id + '-status'));
  };
  Shiny.addCustomMessageHandler('copy_answers', function(text) {
    pkCopyText(text, document.getElementById('copy-status'));
  });
  Shiny.addCustomMessageHandler('copy_labs', function(text) {
    pkCopyText(text, document.getElementById('labs-copy-status'));
  });
  // Bring the check's result to the top of the window and move focus to it,
  // so everyone sees it and keyboard and screen-reader users hear it. The
  // message can arrive before or after the new result is drawn, so this
  // waits briefly for the output's content to change, and shows it then.
  // A finished result moves focus to its \u201cYour result\u201d heading, so a
  // screen reader starts at the answer rather than the section links
  // (design review D-31); the window still shows the whole panel.
  window.pkShowResult = function(id) {
    var el = document.querySelector('#' + id + ' [tabindex]') || document.getElementById(id);
    if (!el) return;
    el.scrollIntoView({ block: 'start' });
    var h = document.querySelector('#' + id + ' [data-result-focus]');
    if (h) { h.focus({ preventScroll: true }); return; }
    if (el.hasAttribute('tabindex')) el.focus({ preventScroll: true });
  };
  window.pkResultWatch = {};
  Shiny.addCustomMessageHandler('focus_result', function(id) {
    var w = pkResultWatch[id];
    if (!w) {
      var box = document.getElementById(id);
      if (!box) return;
      w = pkResultWatch[id] = { until: 0, timer: null };
      new MutationObserver(function() {
        if (Date.now() > w.until) return;
        clearTimeout(w.timer); w.timer = setTimeout(function() { pkShowResult(id); }, 60);
      }).observe(box, { childList: true });
    }
    w.until = Date.now() + 1500;
    clearTimeout(w.timer); w.timer = setTimeout(function() { pkShowResult(id); }, 400);
  });
  // A background calculation's estimated progress, updated in place.
  Shiny.addCustomMessageHandler('calc_progress', function(m) {
    var bar = document.getElementById('calc-progress-bar');
    var text = document.getElementById('calc-progress-text');
    if (bar) { if (m.value === null) { bar.removeAttribute('value'); } else { bar.value = m.value; } }
    if (text) text.textContent = m.text;
    var keep = document.getElementById('calc-keep');
    if (keep && m.keep) keep.hidden = false;
  });
  // A run kept in a study plan: its bar on the plan's page, if shown.
  Shiny.addCustomMessageHandler('kept_progress', function(m) {
    var bar = document.getElementById('kept-bar-' + m.id);
    var text = document.getElementById('kept-text-' + m.id);
    if (bar) { if (m.value === null) { bar.removeAttribute('value'); } else { bar.value = m.value; } }
    if (text) text.textContent = m.text;
  });
"
focus_js <- "
  // A field reached with Tab that ends up under the sticky action bar is
  // scrolled clear of it (WCAG 2.4.11): browsers don't always honour the
  // scroll padding for focus, and a choice tile is taller than its input.
  document.addEventListener('focusin', function(e) {
    var t = e.target;
    if (!t || !t.getBoundingClientRect || t === document.body) return;
    var bars = document.querySelectorAll('.action-bar');
    for (var i = 0; i < bars.length; i++) {
      var bar = bars[i];
      if (!bar.offsetParent || bar.contains(t) || getComputedStyle(bar).position !== 'sticky') continue;
      var box = (t.closest && t.closest('.radio, .checkbox, .form-check, .form-group, .shiny-input-container')) || t;
      var r = box.getBoundingClientRect(), b = bar.getBoundingClientRect();
      if (r.height > window.innerHeight / 2) r = t.getBoundingClientRect();
      if (r.bottom > b.top - 8 && r.top < b.bottom) window.scrollBy(0, r.bottom - b.top + 16);
      return;
    }
  });
  $(document).on('shiny:value', function(e) {
    if (e.name !== 'screen') return;
    var screen = document.getElementById('screen');
    if (screen) {
      screen.classList.add('pk-fresh');
      document.addEventListener('mousemove', function() { screen.classList.remove('pk-fresh'); }, { once: true });
    }
    setTimeout(function() {
      var h = document.querySelector('#screen h2');
      if (h && document.activeElement && document.activeElement !== document.body && !document.getElementById('screen').contains(document.activeElement)) return;
      if (h) { h.setAttribute('tabindex', '-1'); h.focus({ preventScroll: false }); }
    }, 0);
  });
"

# The tabs that are the same for everyone, built once when the app starts
# (About reads every package's citation(), so building it per visitor is
# slow when many people open the app at once).
# The About page is kept as finished HTML (about 1.6 MB), written to a file
# the browser fetches in the background once the first screen is up, so the
# tab is ready before anyone opens it (about_prefetch_js, R/connection.R;
# 5 November 2026). It is built in a separate R process started with the
# app (about_build_worker(), R/about.R): built in the app's own process, it
# froze the first visitor's first click for about 7 seconds after every
# restart (8 November 2026). If that process fails, the page is built here
# when first opened, as before.
about_tab_cache <- new.env(parent = emptyenv())
about_cache_dir <- file.path(tempdir(), "powerkit-about")
dir.create(about_cache_dir, showWarnings = FALSE)
shiny::addResourcePath("about-cache", about_cache_dir)
about_file <- file.path(about_cache_dir, "about.html")
about_tab_cache$process <- callr::r_bg(about_build_worker,
  args = list(routing_dir = getwd(), out_dir = about_cache_dir), supervise = TRUE)
# The finished page, or NULL while the separate process is still building it.
about_tab_html <- function() {
  if (is.null(about_tab_cache$html) && file.exists(about_file)) {
    about_tab_cache$html <- HTML(paste(readLines(about_file, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
  }
  if (is.null(about_tab_cache$html) && !about_tab_cache$process$is_alive() && !file.exists(about_file)) {
    html <- as.character(about_ui(tree, forms))
    part <- file.path(about_cache_dir, "about.part")
    writeLines(html, part, useBytes = TRUE)
    file.rename(part, about_file)
    about_tab_cache$html <- HTML(html)
  }
  about_tab_cache$html
}

# Labs, Updates and Feedback are turned into HTML once here rather than for
# every visit: rendering them took about 0.6 seconds of the app's one process
# per visitor (531 KB of page), so twenty people arriving together waited 13
# to 16 seconds for the first screen (measured 7 November 2026). They are
# rendered with the app's theme, so their sliders and menus get the same
# styles as the rest of the page.
app_theme <- if (requireNamespace("bslib", quietly = TRUE)) bslib::bs_theme(version = 5, primary = "#0a5a8c")
prerender <- function(x) {
  old <- shiny::getShinyOption("bootstrapTheme")
  shiny::shinyOptions(bootstrapTheme = app_theme)
  on.exit(shiny::shinyOptions(bootstrapTheme = old))
  r <- htmltools::renderTags(x)
  htmltools::attachDependencies(HTML(r$html), r$dependencies)
}
whats_new_tab <- prerender(whats_new_ui(whats_new))
labs_tab <- prerender(labs_ui(tree))
feedback_tab <- prerender(feedback_tab_ui(tree))
maintainer_tab <- settings_table_ui(tree)

# Sample-size searches run in a spare R process kept ready with the engine
# and backends loaded (keep_spare(), R/results.R).
options(powerkit.warm_spare = TRUE)
keep_spare(normalizePath(file.path(getwd(), "..", "..", "engine"), mustWork = FALSE))

# A function of the request, so the maintainer's tab is only there when
# asked for (maintainer_view_requested(), R/ui.R).
ui <- function(req) fluidPage(
  lang = "en",
  # A darker primary blue than the default, for 4.5:1 contrast on the page
  # background (links, choice buttons, tabs).
  theme = app_theme,
  tags$head(tags$title("Powerkit: power analysis and sample size planning (prototype)"),
    tags$meta(name = "description", content = "Plan sample size, statistical power and precision for your study. Powerkit explains the inputs, supports common research designs and saves reproducible plans. Development prototype: validation is ongoing."),
    tags$link(rel = "canonical", href = paste0(public_address, "/")),
    tags$style(HTML(app_css)), tags$style(HTML(connection_css)), tags$script(HTML(connection_js)), tags$style(HTML(share_link_css)), tags$script(HTML(share_link_js)), tags$style(HTML(keep_result_css)), tags$script(HTML(keep_result_js)), tags$script(HTML(documents_js)), tags$style(HTML(map_css)), tags$script(HTML(focus_js)), tags$script(HTML(copy_js)), tags$script(HTML(labs_js)), tags$script(HTML(map_js)), tags$script(HTML(feedback_js)), tags$script(HTML(settings_js)), tags$script(HTML(needed_js)), tags$script(HTML(named_labels_js)), tags$script(HTML(field_problems_js)), tags$script(HTML(effect_unsure_js)), tags$script(HTML(nav_js)), tags$script(HTML(terms_js)), tags$script(HTML(bayes_mode_js)), tags$style(HTML(table_grid_css)), tags$script(HTML(table_grid_js)), tags$style(HTML(choice_buttons_css)), tags$script(HTML(choice_buttons_js))),
  # The name, and that it is a prototype with its version; what the
  # prototype can do is on the About tab (prototype_banner()).
  connection_ui(),
  tags$header(class = "topbar",
    div(class = "topbar-inner",
      h1(class = "brand", "powerkit",
        tags$span(class = "badge-proto", paste(c("Prototype", if (!is.null(v <- powerkit_version())) paste0("v", v)), collapse = " \u00b7 "))),
      div(class = "topbar-tools",
        # The study plan, reachable from every screen once it holds an
        # analysis (11 November 2026): it was offered only under a fresh
        # result, so moving on looked like losing it.
        terms_toggle_ui(),
        # On every screen: the Feedback tab adds the screen and answers the visitor is on.
        tags$button(type = "button", class = "btn btn-sm share-page-btn feedback-here-btn",
          title = "Feedback on the screen you are on: opens the form with this screen attached",
          onclick = "Shiny.setInputValue('go_feedback', 'confusing', {priority: 'event'})", "Feedback"),
        share_page_ui()))
  ),
  tags$main(
    class = "app-main",
    tabsetPanel(
      id = "tabs",
      # The page the address asks for (?page=labs and so on; page_from_query(), R/ui.R).
      selected = page_from_query(req$QUERY_STRING),
      tabPanel(tab_title("Power and sample size", "Calculate"), value = "Plan a power analysis", div(class = "pt-3", uiOutput("draft_offer"), uiOutput("progress"), uiOutput("screen"))),
      # Study plans: a place to go, so a tab (the layout review of 16
      # November 2026), with how many there are and a marker when any has
      # changes not saved to a file (study_plans_tab_label_ui()).
      tabPanel(uiOutput("study_plans_tab_label", inline = TRUE, container = tags$span), value = "Study plans", div(class = "pt-3 plans-page", uiOutput("plans_page"),
        # A replication plan's workspace (R/study-plan-replication.R): drawn once
        # and shown for a replication plan, so typing never redraws it.
        conditionalPanel("output.plan_is_replication", replication_workspace_ui(tree)))),
      tabPanel(tab_title(labs_tab_title, "Tools"), value = labs_tab_title, div(class = "pt-3", labs_tab)),
      # About ends with the Updates (they were a tab of their own until
      # 16 November 2026; ?page=updates opens them here).
      tabPanel(tab_title("About", "About"), value = "About", div(class = "pt-3",
        tags$p(class = "about-loading", tags$span(class = "pk-spinner pk-spinner-small", `aria-hidden` = "true"), "Loading the About page…"),
        div(id = "about_static"),
        uiOutput("about_page"),
        div(id = "about-updates", class = "about-updates", whats_new_tab))),
      tabPanel(tab_title("Feedback", "Feedback"), value = "Feedback", div(class = "pt-3", feedback_tab)),
      if (maintainer_view_requested(req$QUERY_STRING)) tabPanel("For the maintainer: undecided settings", div(class = "pt-3", maintainer_tab))
    ),
    tags$footer(class = "small text-muted mt-5 pk-footer", "Powerkit helps plan research studies. ",
      # What it can't do is on About (the layout review of 16 November
      # 2026); the longer guide is on the public site.
      tags$a(href = "#", onclick = "var t=document.querySelector('#tabs a[data-value=\"About\"]'); if(t) t.click(); setTimeout(function(){var e=document.getElementById('about-limits'); if(e) e.scrollIntoView();}, 400); return false;",
        "What it can and can't do"), " \u00b7 ",
      tags$a(href = paste0(site_address, "/guide.html"), "The guide", .noWS = "after"), ".")
  )
)

server <- function(input, output, session) {
  # If the connection drops while this session's process is still running,
  # Shiny reconnects to it and nothing is lost (R/connection.R).
  session$allowReconnect(TRUE)
  # The About page, sent when the tab is opened (about_tab_html()), once the
  # separate process has built it. If the browser has fetched it already
  # (input$about_prefetched), nothing is sent.
  about_opened <- reactiveVal(FALSE)
  observeEvent(input$tabs, if (identical(input$tabs, "About")) about_opened(TRUE))
  output$about_page <- renderUI({
    req(about_opened(), !isTRUE(isolate(input$about_prefetched)))
    html <- about_tab_html()
    if (is.null(html)) invalidateLater(1000)
    req(html, cancelOutput = TRUE)
    html
  })
  # Placeholders for undecided settings show only in the maintainer's view.
  session$userData$maintainer_view <- maintainer_view_requested(isolate(session$clientData$url_search))
  state <- reactiveValues(
    screen = "start",        # start | aim | known | node | card | form | g_vars | g_analyses | g_plan
    from_labs = FALSE,       # planning a replication from the pre-replication notes (Labs)
    labs_seed = NULL,        # the notes' words for "Why these numbers?" (labs_seed_reasoning())
    start = list(),          # the aim (and, from a plan or an older project, the claim and situation)
    route = "choose",        # the route chosen on the start screen
    node = NULL,             # current question id (screening or "Help me choose")
    ctx = list(),            # screening answers later questions depend on
    skip_screening = FALSE,  # "I know my analysis": the list is unfiltered
    history = list(),        # list(node, answer, ctx) for each answer given
    endpoint = NULL,         # end point shown on the card screen
    came_from = NULL,        # "known", "node" or "plan", for the back buttons
    form_values = list(),    # input screen: values typed so far (kept when it's redrawn)
    bayes_mode = FALSE,      # Bayes mode (bayes_mode_toggle_ui()): cards open on their Bayes factor version
    form_k = 2L,             # input screen: number of mediators (parallel and serial mediation)
    calc = NULL,             # input screen: the last calculation (run_calculation()), for the downloads
    long_route = NULL,       # checked app route for reopening a local-script result
    long_spec = NULL,        # E10-E14: the checked spec, with its seed, for the full run or the R script
    answers = list(),        # guided route: variable answers
    ticked = character(), primary = character(), asks = list(), rule = NULL,
    plan_id = NULL,          # guided route: the analysis whose input screen is open
    plan_results = list(),   # guided route: the last calculation for each analysis, by analysis id
    plan_values = list(),    # guided route: the values last entered for each analysis, by analysis id
    plan_shared = list(),    # guided route: values entered once for several analyses (shared_values)
    plan_filled = character(), # guided route: shared values filled in on the open input screen
    finder_filled = list(), # the finder's answers set on the open input screen (route-fit.R)
    ws_values = list(),      # whole-study simulation: the values typed on its screen
    plan_opened = NULL,      # guided route: the saved plan just reopened, for its notice
    ws_calc = NULL,          # whole-study simulation: the last run (run_whole_study())
    ws_spec = NULL,          # whole-study simulation: the spec of the last run, for its download
    plans = list(),          # the study plans, by id (R/study-plans.R)
    current_plan = NULL,     # the plan results are added to
    plans_view = NULL,       # the plan open on the Study plans page (NULL: the list)
    plan_origin = NULL,      # the plan analysis the open result was opened from
    plan_just_added = NULL,  # the result just added or updated, for the bar's message
    guided_plan = NULL,      # the study plan the guided route ("Plan a whole study") fills
    plan_more_target = NULL, # the plan whose "Add an analysis" was pressed last
    rep_plan = NULL,         # the replication plan the replicate aim's card fills (R/study-plan-replication.R)
    rep_extension_plan = NULL, # the replication plan an extension analysis is being chosen for
    ws_result = NULL         # whole-study simulation: the last finished run, summarised for its study plan
  )
  # A link to a card (?card=E8; card_from_query(), R/ui.R) opens it as the
  # list of every analysis does, so Back goes to that list.
  linked_card <- card_from_query(isolate(session$clientData$url_search), tree)
  if (!is.null(linked_card)) {
    state$route <- "known"; state$skip_screening <- TRUE
    state$endpoint <- linked_card; state$came_from <- "known"; state$screen <- "card"
  }

  # Keep the guided route's inputs in state as they change.
  save_guided_variables <- function() {
    for (v in tree$guided$variables) {
      value <- input[[paste0("g_", v$id)]]
      if (!is.null(value)) state$answers[[v$id]] <- value
    }
  }
  # The guided rules also use some screening answers (e.g. measured twice).
  routed_answers <- function() guided_answers(tree, state$answers, state$ctx)
  save_guided_analyses <- function() {
    apps <- applicable_analyses(tree, routed_answers())
    ids <- vapply(apps, function(a) a$id, character(1))
    roles <- vapply(ids, function(id) input[[paste0("role_", id)]] %||% "none", character(1))
    state$ticked <- ids[roles %in% c("main", "extra")]
    state$primary <- ids[roles == "main"]
    for (id in ids) {
      a <- input[[paste0("ask_", id)]]
      if (!is.null(a)) state$asks[[id]] <- a
    }
    if (!is.null(input$g_rule)) state$rule <- input$g_rule
  }

  # Go to where an answer leads: a card, a question, or the route's screen
  # after the screening ("list" or "guided").
  go_to <- function(target) {
    if (is_endpoint_id(target)) {
      state$endpoint <- target; state$came_from <- "node"; state$screen <- "card"
    } else if (identical(target, "list")) {
      state$screen <- "known"
    } else if (identical(target, "guided")) {
      state$screen <- "g_vars"
    } else {
      state$node <- target; state$screen <- "node"
    }
  }
  # Return to the question answered last, with the context as it was then.
  step_back <- function() {
    if (length(state$history) == 0) {
      # Before the first screening question is the aim; before the aim,
      # the start screen.
      state$screen <- if (identical(state$screen, "aim") || is.null(state$start$aim)) "start" else "aim"
      return(invisible())
    }
    last <- state$history[[length(state$history)]]
    state$history <- state$history[-length(state$history)]
    state$node <- last$node; state$ctx <- last$ctx; state$screen <- "node"
  }

  # The input screen's fields and the values typed into them.
  # Screen A's answers for the input screen; opened from the plan, a main
  # analysis takes the plan's claim instead (plan_form_start()).
  form_start <- function() {
    if (identical(state$came_from, "plan")) plan_form_start(state$start, state$plan_id, state$primary, state$rule) else state$start
  }
  current_form_groups <- function() bayes_mode_groups(form_groups(forms, state$endpoint, state$form_k, form_start()), state$bayes_mode)
  current_form_fields <- function() form_fields(current_form_groups())
  current_form_values <- function() {
    fields <- current_form_fields()
    values <- lapply(fields, function(f) input[[field_input_id(f)]])
    names(values) <- vapply(fields, `[[`, "", "id")
    values[!vapply(values, is.null, logical(1))]
  }
  # What the finder set on this screen, redrawn as fields change, so a
  # field changed afterwards is named beside the others (route-fit.R).
  output$finder_filled_note <- renderUI({
    req(length(state$finder_filled))
    finder_filled_note_ui(forms, state$endpoint, state$finder_filled,
      utils::modifyList(isolate(state$form_values) %||% list(), current_form_values()))
  })
  # Metadata only: this validates inputs and looks up recorded evidence; it
  # never runs a power calculation when a field changes.
  output$selected_evidence <- renderUI({
    req(identical(state$screen, "form"), state$endpoint)
    selected_evidence_ui(forms, state$endpoint, current_form_fields(), current_form_values())
  })
  # The effect size the means and SD give, as they are typed (28 November
  # 2026): the engine's implied_effect_size() works it out; nothing is
  # calculated here, and no power is run.
  implied_values <- debounce(reactive({
    req(identical(state$screen, "form"), state$endpoint)
    current_form_values()
  }), 400)
  output$implied_effect <- renderUI({
    values <- implied_values()
    fields <- current_form_fields()
    spec <- tryCatch(build_spec(forms, state$endpoint, fields, values), error = function(e) NULL)
    implied_fn <- engine_function("implied_effect_size")
    implied <- if (!is.null(spec) && !is.null(implied_fn)) tryCatch(implied_fn(spec), error = function(e) NULL)
    implied_effect_text(implied, values)
  })
  observeEvent(input$verify_corrected_count, {
    req(calculation_matches_values(state$calc, current_form_values()))
    values <- corrected_count_verification_values(state$calc, current_form_values())
    req(values)
    updateSelectInput(session, "f_goal", selected = "power")
    updateTextInput(session, "f_n", value = values$n)
    output$form_result <- renderUI(div(class = "alert alert-info", role = "status",
      "The proposed sample size is ready for a fixed-N check. Choose the simulation accuracy you need and press Calculate. This check estimates power; it does not guarantee the target."))
  })
  # A stepwise correction's own sample size (R/corrected-method.R), by
  # PUMP through the engine's corrected_power().
  observeEvent(input$cm_calculate, {
    calc <- state$calc
    values <- current_form_values()
    req(calculation_matches_values(calc, values), identical(calc$status, "ok"))
    out <- if (!corrected_method_offered(calc$spec, values)) {
      "This calculation isn't available for this result."
    } else if (is.null(fn <- engine_function("corrected_power"))) {
      "This needs powerkit's engine, which isn't installed where this app is running."
    } else {
      inputs <- corrected_method_inputs(values, input$cm_real, input$cm_rho)
      if (is.character(inputs)) inputs else withProgress(message = "Simulating the tests together", value = 0.5, tryCatch(
        corrected_method_run(fn, calc$spec, values, inputs),
        error = function(e) if (inherits(e, "powerkit_error")) conditionMessage(e) else "The correction's own sample size couldn't be calculated."))
    }
    output$cm_result <- renderUI(if (is.character(out)) div(class = "form-problems", role = "alert", out) else {
      words <- corrected_method_sentences(out, values)
      div(class = "result-panel mt-2", role = "status",
        p(tags$strong(words[["headline"]])), p(class = "small", words[["detail"]]),
        p(class = "small", tags$strong("For your write-up, if you plan with this number: "), words[["writeup"]]))
    })
  })
  observeEvent(input$verify_corrected_anova, {
    req(calculation_matches_values(state$calc, current_form_values()))
    values <- corrected_anova_verification_values(state$calc, current_form_values())
    req(values)
    updateSelectInput(session, "f_goal", selected = "power")
    updateTextInput(session, "f_n", value = values$n)
    updateSelectInput(session, "f_method", selected = "simulation")
    updateSelectInput(session, "f_gg_method", selected = "simulation")
    output$form_result <- renderUI(div(class = "alert alert-info", role = "status",
      "The proposed sample size and corrected analysis are ready for simulation. Press Calculate to run it. The earlier exact-data result is an approximation until simulation confirms it."))
  })
  observeEvent(input$verify_interaction, {
    req(calculation_matches_values(state$calc, current_form_values()))
    values <- interaction_verification_values(state$calc, current_form_values())
    req(values)
    updateSelectInput(session, "f_goal", selected = values$goal)
    updateTextInput(session, "f_n", value = values$n)
    updateTextInput(session, "f_r_XW_Y", value = values$r_XW_Y)
    output$form_result <- renderUI(div(class = "alert alert-info", role = "status",
      "The proposed effect and sample size are ready. Press Calculate to simulate power with these assumptions. The formula result has not been confirmed by simulation yet."))
  })
  # Answers on an input screen, saved in this browser a moment after each
  # change (R/connection.R), in the draft format "Save a draft" uses.
  autosave_route <- debounce(reactive({
    if (!identical(state$screen, "form") || is.null(state$endpoint)) return(NULL)
    project_route(reactiveValuesToList(state), current_form_values())
  }), 1500)
  observe({
    route <- autosave_route()
    req(route)
    session$sendCustomMessage("pk_autosave", as.character(jsonlite::toJSON(autosave_record(route), auto_unbox = TRUE, null = "null")))
  })
  # The last current result, kept in this browser too, so that a closed
  # tab or a dropped connection doesn't lose it (R/keep-result.R).
  observeEvent(state$calc, {
    calc <- state$calc
    if (is.null(calc) || !identical(calc$status, "ok") || isTRUE(calc$saved) || !identical(state$screen, "form")) return()
    if (!calculation_matches_values(calc, current_form_values())) return()
    session$sendCustomMessage("pk_last_result", last_result_for_browser(calc))
  }, ignoreInit = TRUE)
  saved_result_text <- reactiveVal(NULL)
  observeEvent(input$pk_saved_result, saved_result_text(input$pk_saved_result), once = TRUE)
  # A new session that finds saved answers in the browser offers to bring
  # them back, on the plan tab's first screen, while the visitor hasn't
  # started anything yet (draft_offer_ui()).
  saved_draft <- reactiveVal(NULL)
  observeEvent(input$pk_saved_draft, {
    record <- autosave_from_browser(input$pk_saved_draft)
    if (is.null(record) || !identical(state$screen, "start") || length(state$history)) return()
    restored <- restore_draft(record, tree, forms)
    if (is.character(restored)) {
      session$sendCustomMessage("pk_autosave", "")
      return()
    }
    saved_draft(list(record = record, restored = restored))
  }, once = TRUE)
  output$draft_offer <- renderUI({
    saved <- saved_draft()
    if (is.null(saved) || !identical(state$screen, "start") || length(state$history)) return(NULL)
    record <- saved$record
    draft_offer_ui(tree$endpoints[[record$route$endpoint]]$plain_name %||% record$route$endpoint, record$saved_at,
      with_result = last_result_matches_draft(saved_result_text(), record))
  })
  observeEvent(input$pk_restore_yes, {
    saved <- saved_draft()
    req(saved)
    saved_draft(NULL)
    # The result kept for these same answers comes back with them.
    text <- saved_result_text()
    if (last_result_matches_draft(text, saved$record)) {
      path <- shared_link_file(text)
      on.exit(unlink(path))
      opened <- TRUE
      open_saved_file(path, function(problem) if (!is.null(problem)) opened <<- FALSE, from_browser = TRUE)
      if (opened) return()
    }
    for (name in names(saved$restored)) state[[name]] <- saved$restored[[name]]
    output$form_result <- renderUI(draft_opened_ui(saved$record$saved_at))
  })
  # Not now: hidden for this visit; the draft stays in the browser.
  observeEvent(input$pk_restore_later, saved_draft(NULL))
  observeEvent(input$pk_restore_no, {
    saved_draft(NULL)
    session$sendCustomMessage("pk_autosave", "")
    session$sendCustomMessage("pk_last_result", "")
  })
  observeEvent(input$pick, {
    pick <- input$pick
    kind <- sub(":.*$", "", pick)
    value <- sub("^[^:]*:", "", pick)
    if (pick == "check_open" && !is.null(state$checked_project)) {
      project <- state$checked_project
      open_in_app(project, restore_from_project(project$route, tree, forms))
      return()
    }
    if (pick == "home" || kind == "route" || kind == "aim") state$rep_extension_plan <- NULL
    # Starting again leaves the study plan whose "Add an analysis" led here.
    if (pick == "home") state$plan_more_target <- NULL
    if (pick == "home") {
      state$screen <- "start"; state$history <- list(); state$node <- NULL; state$ctx <- list(); state$start <- list()
      state$skip_screening <- FALSE
      state$from_labs <- FALSE; state$labs_seed <- NULL
    } else if (kind == "route") {
      state$start <- list()
      state$route <- value; state$history <- list(); state$ctx <- list()
      # A new start: a guided route from here fills a plan of its own.
      state$guided_plan <- NULL
      state$skip_screening <- FALSE
      if (identical(value, "known")) {
        # "I know my analysis" goes straight to the grouped, searchable
        # list (31 October 2026): no aim and no screening questions.
        state$skip_screening <- TRUE
        state$node <- NULL
        state$screen <- "known"
      } else {
        # The aim comes next, on its own screen.
        state$screen <- "aim"
      }
    } else if (kind == "aim" && identical(value, "replicate")) {
      # Replicating a published finding starts a replication plan, open at
      # "The original study", which finds the original's analysis and keeps
      # it in the plan (layout review, 16 November 2026): both ways in end
      # in the same place.
      plan <- new_replication()
      state$rep_plan <- plan$id; state$current_plan <- plan$id
      state$screen <- "start"; state$start <- list(); state$history <- list(); state$ctx <- list()
      open_plans_page(plan$id)
      session$onFlushed(function() updateRadioButtons(session, "rep_section", selected = "original"), once = TRUE)
    } else if (kind == "aim") {
      # Estimation and equivalence go to their cards.
      state$start <- list(aim = value)
      # A replication started from the finder gets a plan of its own.
      state$rep_plan <- NULL
      # The aim's goal (equivalence) is carried into the screening, which
      # then doesn't ask it again.
      state$history <- list(); state$ctx <- aim_context(tree, state$start)
      exit <- start_exit(tree, state$start)
      # Replicating a published finding asks the original's design like
      # any other aim; its card then says how to plan the replication
      # (replication_card_note(), R/replication.R).
      if (!is.null(exit) && is_endpoint_id(exit)) {
        state$endpoint <- exit; state$came_from <- "node"; state$screen <- "card"
      } else if (!is.null(exit)) {
        # An aim can lead to its own question (a screening measure's
        # accuracy, estimated or tested) before the card.
        go_to(resolve_target(tree, exit, state$ctx, state$route))
      } else {
        # Every route starts with the screening questions.
        go_to(resolve_target(tree, start_node(tree), state$ctx, state$route))
      }
    } else if (pick == "skip_screening") {
      # The whole list, with no screening answers to filter it by. The
      # answers given so far are dropped, so the trail doesn't show
      # answers that aren't being applied.
      state$skip_screening <- TRUE
      state$history <- list(); state$ctx <- list(); state$node <- NULL
      state$screen <- "known"
    } else if (pick == "screen_me") {
      # From the unfiltered list back to the screening questions.
      state$skip_screening <- FALSE
      state$history <- list(); state$ctx <- aim_context(tree, state$start)
      go_to(resolve_target(tree, start_node(tree), state$ctx, "known"))
    } else if (kind == "opt") {
      option <- visible_options(tree, tree$nodes[[state$node]], state$ctx)[[as.integer(value)]]
      state$history <- c(state$history, list(list(node = state$node, answer = option$label, ctx = state$ctx)))
      state$ctx <- apply_sets(state$ctx, option)
      go_to(resolve_target(tree, option$`next`, state$ctx, state$route))
    } else if (kind == "continue") {
      # From the guided route to "Help me choose", keeping the screening answers.
      state$route <- value
      go_to(resolve_target(tree, "continue", state$ctx, value))
    } else if (pick == "back") {
      if (state$screen == "g_vars") save_guided_variables()
      if (state$screen == "card" && identical(state$came_from, "known")) {
        state$screen <- "known"
      } else {
        step_back()
      }
    } else if (kind == "trail") {
      i <- as.integer(value)
      state$node <- state$history[[i]]$node
      state$ctx <- state$history[[i]]$ctx
      state$history <- state$history[seq_len(i - 1)]
      state$screen <- "node"
    } else if (pick == "form") {
      # From the pre-replication notes: the user's own words as the reasoning.
      state$form_values <- if (isTRUE(state$from_labs) && !is.null(state$labs_seed)) list(just_source = state$labs_seed) else list()
      # The finder's answers (outcome, who is in which condition) set the
      # fields they settle (route-fit.R); what follows may override them.
      state$finder_filled <- finder_form_values(forms, state$endpoint, state$ctx)
      state$form_values <- utils::modifyList(state$finder_filled, state$form_values)
      state$form_values <- bayes_mode_form_values(tree, state$endpoint, state$form_values, state$bayes_mode)
      if (identical(state$preset_version$endpoint, state$endpoint)) {
        state$form_values <- version_form_values(state$preset_version, state$form_values)
      }
      if (replicating(state$start)) {
        # The replication plan's settings, entered once: its significance
        # level, chance of success and the original's effect.
        rep <- plan_get(state$rep_plan)
        state$form_values <- replication_form_values(state$form_values, state$endpoint,
          if (plan_is_replication(rep)) replication_values(rep$replication))
        # The replication plan's notes, in the user's own words, as the reasoning.
        seed <- if (plan_is_replication(rep)) labs_seed_reasoning(replication_values(rep$replication))
        if (!is.null(seed) && is.null(state$form_values$just_source)) state$form_values$just_source <- seed
      } else if (!is.null(target <- plan_get(state$plan_more_target))) {
        # A study plan's settings for every analysis, entered once.
        state$form_values <- plan_settings_form_values(state$form_values, target$settings)
      }
      state$form_k <- 2L; state$calc <- NULL
      state$screen <- "form"
    } else if (pick == "form_back") {
      state$form_values <- current_form_values()
      if (identical(state$came_from, "plan")) keep_plan_values(state$form_values)
      state$screen <- if (identical(state$came_from, "plan")) "g_plan" else "card"
    } else if (kind == "gform") {
      # An analysis's input screen, opened from the plan.
      a <- analysis_by_id(tree, value)
      res <- resolve_analysis(tree, a, routed_answers(), state$asks[[value]])
      if (!is.null(res$endpoint) && has_form(forms, res$endpoint)) {
        state$endpoint <- res$endpoint; state$came_from <- "plan"; state$plan_id <- value
        start <- plan_form_values(tree, res$endpoint, state$plan_values[[value]], state$plan_shared)
        n <- plan_form_start(state$start, value, state$primary, state$rule)$n_tests
        if (!is.null(n)) start$values$n_tests <- as.character(n)
        state$form_values <- start$values
        state$plan_filled <- start$filled
        state$form_k <- 2L; state$calc <- NULL
        state$screen <- "form"
      }
    } else if (kind == "recent") {
      # A card from the start screen's "Recently opened" (nav_js): opened
      # as from the list of every analysis, so Back goes to that list.
      if (value %in% names(tree$endpoints)) {
        state$preset_version <- NULL
        state$start <- list(); state$route <- "known"; state$history <- list(); state$ctx <- list()
        state$skip_screening <- TRUE; state$node <- NULL
        state$endpoint <- value; state$came_from <- "known"; state$screen <- "card"
      }
    } else if (kind == "bayesform") {
      # From the Bayes factor page: the design's input screen with its
      # Bayes factor test version chosen.
      d <- tree$bayes_designs[[value]]
      if (!is.null(d)) {
        state$endpoint <- value; state$came_from <- "known"
        state$form_values <- stats::setNames(list("bayes_factor"), d$field)
        state$form_k <- 2L; state$calc <- NULL
        state$screen <- "form"
      }
    } else if (kind == "version") {
      # A test version found by name in the list of every analysis: its
      # card, then its input screen with that version chosen.
      ep_id <- sub(":.*$", "", value); v_value <- sub("^[^:]*:", "", value)
      v <- Filter(function(x) identical(x$endpoint, ep_id) && identical(x$value, v_value), tree$test_versions)
      if (length(v) > 0 && ep_id %in% names(tree$endpoints)) {
        state$preset_version <- v[[1]]
        state$endpoint <- ep_id; state$came_from <- "known"; state$screen <- "card"
      }
    } else if (kind == "ep") {
      state$preset_version <- NULL
      state$endpoint <- value; state$came_from <- "known"; state$screen <- "card"
    } else if (kind == "guided") {
      if (state$screen == "g_vars") {
        save_guided_variables()
        # Every variable answered before the analyses (the screen hides
        # the button until then).
        answered <- vapply(tree$guided$variables, function(v) !is.null(input[[paste0("g_", v$id)]]), logical(1))
        if (!identical(value, "variables") && !all(answered)) return()
      }
      if (state$screen == "g_analyses") {
        save_guided_analyses()
        # Two or more main analyses need the claim's rule before the plan
        # (the screen hides the button until it is chosen).
        if (identical(value, "plan") && length(state$primary) >= 2 && is.null(state$rule)) return()
      }
      if (state$screen == "g_sim") save_whole_study_values()
      if (identical(value, "simulate")) state$ws_calc <- NULL
      state$plan_opened <- NULL
      state$screen <- switch(value, variables = "g_vars", analyses = "g_analyses", plan = "g_plan", simulate = "g_sim")
    }
  })

  # A test version chosen from the list of every analysis holds until the
  # user leaves for another way in (the start, the list or the finder).
  observeEvent(state$screen, {
    if (state$screen %in% c("start", "aim", "known", "node", "g_vars")) state$preset_version <- NULL
  })

  # Values entered on an input screen opened from the plan: kept for that
  # analysis, and the shared ones for the plan's other analyses.
  keep_plan_values <- function(values) {
    if (is.null(state$plan_id)) return(invisible())
    state$plan_values[[state$plan_id]] <- values
    state$plan_shared <- harvest_shared(tree, state$endpoint, values, state$plan_id, state$plan_shared)
  }
  # A calculation made from the plan is kept for the plan's combined
  # sample size (combined_n_ui()).
  observeEvent(state$calc, {
    calc <- state$calc
    if (identical(state$came_from, "plan") && !is.null(state$plan_id) && identical(calc$status, "ok")) {
      goal <- calc$result$goal_type
      state$plan_results[[state$plan_id]] <- list(endpoint = state$endpoint, goal = goal,
        n = if (identical(goal, "sample_size")) calc$result$n_required$n)
      keep_plan_values(calc$route$form_values %||% isolate(current_form_values()))
      # The same result joins the study plan, in place of this analysis's
      # earlier one, so the two plans are one.
      # The route records which guided analysis it is, so the plan file
      # remembers it and calculating it again updates it.
      plan <- plan_get(state$guided_plan) %||% plan_for_adding()
      route <- utils::modifyList(calc$route %||% list(), list(guided_analysis = state$plan_id))
      plans_put(plan_upsert(plan, c(plan_entry(tree, state$endpoint, calc, route), list(plan_id = state$plan_id))))
      state$current_plan <- plan$id
    }
  }, ignoreNULL = TRUE)

  # Re-render the analyses screen when a follow-up question appears or is
  # answered (ticking doesn't need a re-render).
  observeEvent(input$g_rule, state$rule <- input$g_rule, ignoreInit = TRUE)

  # Partial eta-squared or Cohen's f plans the classical ANOVA only: choosing
  # it switches a screen whose default is Welch's ANOVA (E7) to the
  # classical F test, which the effect field's help says, rather than
  # refusing it at Calculate (W-03, 15 November 2026).
  observeEvent(input$f_metric, {
    if (!identical(input$f_metric, "eta_squared")) return()
    version <- Filter(function(f) identical(f$id, "test_version"), current_form_fields())
    if (length(version) != 1 || !"anova_f" %in% names(version[[1]]$choices)) return()
    if (!identical(input$f_test_version, "anova_f")) updateSelectInput(session, "f_test_version", selected = "anova_f")
  }, ignoreInit = TRUE)

  # Input screen: redraw for a new number of mediators, keeping the values.
  observeEvent(input$f_n_mediators, {
    k <- as.integer(input$f_n_mediators)
    if (!is.na(k) && k != state$form_k) {
      state$form_values <- current_form_values()
      state$form_k <- k
    }
  }, ignoreInit = TRUE)
  # The effect values the reasoning was written for ("does this still
  # apply?"; source_check() in results.R).
  source_record <- reactiveVal(NULL)
  observeEvent(input$source_still_applies, {
    rec <- source_record()
    if (!is.null(rec)) {
      rec$effect <- effect_snapshot(current_form_fields(), current_form_values())
      source_record(rec)
    }
    check_form()
  })
  observeEvent(input$form_check, check_form())
  check_form <- function() {
    fields <- current_form_fields()
    values <- current_form_values()
    calc_route <- project_route(reactiveValuesToList(state), values)
    state$long_route <- calc_route
    start <- form_start()
    # The claim and whether the sample size is fixed are fields on the
    # input screen (from a plan or an older project, they start at what
    # was given then: form_groups()).
    values$claim <- values$claim %||% start$claim %||% "one" # for the result's note
    values$situation <- if (identical(values$situation, "fixed") && isTRUE(values$goal %in% c("power", "sensitivity", "sensitivity_curve"))) "fixed" else "choose" # for the write-up
    src <- source_check(source_record(), state$endpoint, fields, values)
    source_record(src$record)
    values$source_stale <- src$stale
    values$source_was <- src$was
    problems <- form_problems(fields, values)
    # Next to each field too (first problem per field).
    by_field <- problems[nzchar(names(problems) %||% rep("", length(problems)))]
    by_field <- by_field[!duplicated(names(by_field))]
    session$sendCustomMessage("field_problems", as.list(by_field))
    spec <- if (length(problems) == 0) build_spec(forms, state$endpoint, fields, values)
    # The engine's messages name a field by its path; only the fields shown
    # are offered, as two fields can share a path (E54's r and rs).
    check <- if (length(problems) == 0) check_spec(spec, Filter(function(f) field_applies(f, values), fields))
    state$calc <- NULL
    state$long_spec <- NULL
    cancel_job()
    # The same numbers as a result already worked out in this session: show
    # it again with the words as they now read, without running anything.
    key <- if (identical(check$status, "ok")) calculation_key(spec, fields, c(list(state$endpoint), values[c("goal", "claim", "n_tests", "all_dependence", "claim_method", "situation")]))
    kept <- if (!is.null(key)) calc_cache[[key]]
    if (!is.null(kept)) {
      calc <- reused_calculation(kept, spec)
      calc$route <- calc_route
      state$calc <- calc
      output$form_result <- renderUI(result_panel_ui(tree, forms, state$endpoint, fields, values, calc, check$advice))
      session$sendCustomMessage("focus_result", "form_result")
      return(invisible())
    }
    if (identical(check$status, "ok") && runs_long(forms, state$endpoint, spec) &&
        !has_preview(forms, state$endpoint, spec$goal$type, spec)) {
      # E10-E14, required N: no preview; the R script straight away.
      if (is.null(spec$options$seed)) spec$options$seed <- as.integer(forms$default_seed)
      state$long_spec <- spec
      output$form_result <- renderUI(no_preview_ui(forms, state$endpoint, spec))
      session$sendCustomMessage("focus_result", "form_result")
    } else if (identical(check$status, "ok") && runs_long(forms, state$endpoint, spec)) {
      # E10-E14, power: a rough preview first, in a separate R process. The
      # full run or the R script is offered once the preview is shown.
      if (is.null(spec$options$seed)) spec$options$seed <- as.integer(forms$default_seed)
      state$long_spec <- spec
      usual <- preview_seconds(forms, state$endpoint, spec$goal$type)
      output$form_result <- renderUI(calculating_background_ui(usual,
        sprintf("Running a rough preview (%s simulations)\u2026", whole(preview_nrep(forms)))))
      start_job("preview", preview_spec(spec, preview_nrep(forms)), usual,
        list(ep_id = state$endpoint, fields = fields, values = values, advice = check$advice, route = calc_route))
    } else if (identical(check$status, "ok") && form_calculates(forms, state$endpoint, spec) && !identical(values$goal, "sensitivity_curve") &&
               (runs_in_background(forms, state$endpoint, spec) ||
                (search_in_background(spec) && background_running() < background_limit(forms)))) {
      # Long runs (E9) and sample-size searches: a separate R process, polled
      # below, with a progress bar and a Cancel button, so nobody else's
      # screen waits for them (search_in_background(), R/results.R).
      if (is.null(spec$options$seed)) spec$options$seed <- as.integer(forms$default_seed)
      # A simulated card's usual time applies only when this version simulates.
      usual <- if (state$endpoint %in% names(forms$background) || runs_in_background(forms, state$endpoint, spec))
        usual_seconds(forms, state$endpoint, spec$goal$type) else NA_real_
      output$form_result <- renderUI(calculating_background_ui(usual, keep = TRUE))
      # The comparison line's two searches run there too (cost_line()),
      # straight after a quick search; after a search of more than a
      # second, the result is shown first and they follow (cost_pending).
      cost_powers <- if (!state$endpoint %in% names(forms$background)) cost_line_powers(values)
      start_job("calc", spec, usual, list(ep_id = state$endpoint, fields = fields, values = values, advice = check$advice, route = calc_route,
        finish = !is.null(cost_powers), key = key, cost_powers = cost_powers), cost_powers = cost_powers, defer_after = 1)
    } else if (identical(check$status, "ok") && form_calculates(forms, state$endpoint, spec)) {
      # Show "Calculating" first; the engine runs once that has reached the
      # browser (well under a second for these: a power or precision goal on
      # a design with a formula).
      output$form_result <- renderUI(calculating_ui())
      ep_id <- state$endpoint
      session$onFlushed(function() {
        calc <- if (identical(values$goal, "sensitivity_curve")) run_sensitivity_curve(spec, seed = forms$default_seed) else run_calculation(spec, seed = forms$default_seed)
        calc <- with_rank_line(finish_calc(calc, calc_route, values), ep_id, values)
        keep_calculation(key, calc)
        isolate(state$calc <- calc)
        output$form_result <- renderUI(result_panel_ui(tree, forms, ep_id, fields, values, calc, check$advice))
        session$sendCustomMessage("focus_result", "form_result")
      }, once = TRUE)
    } else {
      output$form_result <- renderUI(form_result_ui(tree$endpoints[[state$endpoint]], problems, check, spec))
    }
    session$sendCustomMessage("focus_result", "form_result")
  }
  # What a Bayes factor would add (bayes_companion_card_ui()): computed
  # by the engine when asked for, for the last calculation.
  observeEvent(input$bayes_companion_show, {
    calc <- state$calc
    req(calc, identical(calc$status, "ok"))
    n <- bayes_companion_n(calc$spec, calc$result)
    target <- if (identical(calc$result$goal_type, "sample_size")) calc$spec$goal$power
    comp <- tryCatch(engine_function("bayes_companion")(calc$spec, n, target = target),
      error = function(e) list(available = FALSE, reason = "Powerkit couldn't work out the Bayes factor side of this plan."))
    # The write-up for both, from the card's own answers when they allow one.
    writeup <- tryCatch(bayes_companion_writeup(forms$forms[[state$endpoint]], calc$spec, calc$result,
      current_form_fields(), current_form_values(), comp), error = function(e) NULL)
    output$bayes_companion <- renderUI(bayes_companion_ui(calc$spec, calc$result, comp, writeup))
  })
  observeEvent(state$calc, {
    output$bayes_companion <- renderUI(NULL)
    output$seq_result <- renderUI(NULL)
  }, ignoreNULL = FALSE)
  # Check as you go? (bayes_sequential_card_ui()): the engine's
  # bayes_sequential() for the last calculation's Bayes factor t-test.
  observeEvent(input$seq_run, {
    calc <- state$calc
    req(calc, identical(calc$status, "ok"))
    num <- function(x) { v <- suppressWarnings(as.numeric(x)); if (length(v) != 1) NA_real_ else v }
    spec <- calc$spec
    if (is.null(spec$population$d) && is.null(spec$population$dz)) {
      output$seq_result <- renderUI(div(class = "form-problems mt-2", role = "alert",
        p("The sequential design needs the effect as a standardised effect (d): enter it that way above and check your answers again.")))
      return()
    }
    args <- bayes_sequential_args(spec, bayes_companion_n(spec, calc$result), num(input$seq_n_min), num(input$seq_step), num(input$seq_threshold_null))
    plan <- tryCatch(do.call(engine_function("bayes_sequential"), args), error = function(e) list(problem = bayes_problem(e)))
    output$seq_result <- renderUI(if (!is.null(plan$problem)) div(class = "form-problems mt-2", role = "alert", p(plan$problem))
      else div(class = "mt-2", role = "status", bayes_sequential_numbers(plan)))
  })
  # Not sure of the effect? (bayes_uncertain_ui()): the last calculation's
  # Bayes factor t-test with a design prior SD, by the engine's run_spec().
  observeEvent(state$calc, output$bayes_uncertain_result <- renderUI(NULL), ignoreNULL = FALSE)
  observeEvent(input$bayes_uncertain_run, {
    calc <- state$calc
    req(calc, identical(calc$status, "ok"))
    sd <- suppressWarnings(as.numeric(input$bayes_uncertain_sd))
    if (length(sd) != 1 || is.na(sd) || sd <= 0 || sd > 5) {
      output$bayes_uncertain_result <- renderUI(div(class = "form-problems mt-2", role = "alert",
        p("Enter how unsure you are as an SD above 0 and at most 5 (for a standardised effect, for example a few tenths).")))
      return()
    }
    run <- engine_function("run_spec")
    spec <- calc$spec
    spec$population$effect_sd <- sd
    at_n <- spec
    at_n$goal <- list(type = "power", n = n_analysed(calc$result))
    needed <- if (!is.null(spec$goal$power)) utils::modifyList(spec, list(goal = list(type = "sample_size", power = spec$goal$power)))
    out <- tryCatch(list(at_n = run(at_n), needed = if (!is.null(needed)) run(needed)), error = function(e) list(problem = e))
    output$bayes_uncertain_result <- renderUI(if (!is.null(out$problem)) {
      div(class = "form-problems mt-2", role = "alert", p(if (inherits(out$problem, "powerkit_error"))
        plain_engine_message(conditionMessage(out$problem), list()) else "Powerkit couldn't work this out. Please report it, with the values you entered."))
    } else div(class = "mt-2", role = "status", lapply(bayes_uncertain_words(spec, sd, out$at_n, out$needed), p)))
  })
  # Switch the plan's test to its rank test version (rank_switch_ui()).
  observeEvent(input$rank_switch, {
    pair <- rank_pairs[[state$endpoint %||% ""]]
    req(pair)
    updateSelectInput(session, field_input_id(list(id = pair$field)), selected = pair$rank)
    session$sendCustomMessage("focus_result", field_input_id(list(id = pair$field)))
  })
  # Switch the plan's test version to its Bayes factor test.
  observeEvent(input$bayes_companion_switch, {
    d <- tree$bayes_designs[[state$endpoint]]
    req(d)
    updateSelectInput(session, field_input_id(list(id = d$field)), selected = "bayes_factor")
    session$sendCustomMessage("focus_result", field_input_id(list(id = d$field)))
  })
  # The explore panel: power by N for the effect on the slider. It reads the
  # last calculation and never changes the plan.
  explore_data <- reactive({
    calc <- state$calc
    req(calc, identical(calc$status, "ok"), input$explore_effect, !is.null(explore_effect(calc$spec)))
    list(calc = calc, df = explore_curve(calc$spec, calc$result, input$explore_effect, seed = forms$default_seed))
  })
  output$explore_plot <- renderPlot({
    x <- explore_data()
    power_curve_plot(list(list(df = x$df, col = "#0A5A8C", fill = TRUE)),
      target = x$calc$spec$goal$power %||% 0.8, planned_n = n_analysed(x$calc$result))
  }, res = 96, alt = "Power against sample size for the selected effect. The same values are available in the exploration table below.")
  output$explore_table <- renderUI({
    x <- explore_data()
    curve_points_ui(x$df, x$calc$spec, "Exploration: power by sample size")
  })

  # Three effects (conservative, the plan's, optimistic): power by N for
  # each, and the N each needs. Reads the last calculation; never changes
  # the plan.
  scenario_inputs <- reactive({
    calc <- state$calc
    req(calc, identical(calc$status, "ok"), !is.null(explore_effect(calc$spec)))
    vals <- c(conservative = input$scenario_conservative %||% NA, optimistic = input$scenario_optimistic %||% NA)
    req(any(!is.na(vals)))
    list(calc = calc, vals = vals)
  }) |> debounce(600)
  scenario_results <- reactive({
    x <- scenario_inputs()
    n <- scenario_n(x$calc$spec, x$calc$result, x$vals[["conservative"]], x$vals[["optimistic"]], seed = forms$default_seed)
    list(spec = x$calc$spec, n = n, planned_n = n_analysed(x$calc$result),
      curves = scenario_curves(x$calc$spec, x$calc$result, x$vals[["conservative"]], x$vals[["optimistic"]], n = n, seed = forms$default_seed))
  })
  output$scenario_plot <- renderPlot({
    df <- scenario_results()$curves
    keys <- intersect(c("expected", "conservative", "optimistic"), unique(df$scenario))
    style <- list(conservative = list(col = "#b45309", lty = 2), expected = list(col = "#14284B", lty = 1), optimistic = list(col = "#0A5A8C", lty = 3))
    calc <- state$calc
    power_curve_plot(lapply(keys, function(k) list(df = df[df$scenario == k, ], col = style[[k]]$col, lty = style[[k]]$lty)),
      target = calc$spec$goal$power %||% 0.8, planned_n = n_analysed(calc$result),
      key = list(legend = unname(scenario_names[keys]), col = vapply(keys, function(k) style[[k]]$col, ""),
        lty = vapply(keys, function(k) style[[k]]$lty, 0), lwd = 3))
  }, res = 96, alt = "Power by sample size for the expected, conservative and optimistic effects. The same values are available in the scenario table below.")
  output$scenario_at_plan <- renderUI({
    x <- scenario_results()
    at <- x$planned_n
    curve_points_ui(x$curves[x$curves$n == at, ], x$spec,
      sprintf("Power at this analysis's N = %s (%s), under each effect assumption", whole(at), sample_description(x$spec)$unit))
  })
  output$scenario_table <- renderUI({
    x <- scenario_results()
    curve_points_ui(x$curves, x$spec, "Scenarios: power by sample size and assumption")
  })
  output$scenario_n <- renderUI({
    x <- scenario_results()
    p(class = "small", scenario_sentence(x$spec, x$n))
  })

  # Which assumption matters most: each uncertain input at the low and high
  # values the researcher gives, one at a time, by formula. Reads the last
  # calculation's answers; never changes the plan.
  assumption_results <- eventReactive(input$assumptions_run, {
    calc <- state$calc
    req(calc, identical(calc$status, "ok"), !is.null(calc$route$form_values))
    values <- calc$route$form_values
    fields <- current_form_fields()
    candidates <- assumption_candidates(forms, fields, values)
    ranges <- assumption_ranges_from_input(input, candidates)
    table <- if (length(ranges)) run_assumption_ranges(forms, state$endpoint, fields, values, ranges, seed = forms$default_seed) else
      data.frame(id = character(), label = character(), stringsAsFactors = FALSE)
    other <- input$assumptions_grid %||% ""
    effect <- Filter(function(f) isTRUE(f$effect), candidates)
    grid <- if (nzchar(other) && length(effect)) list(run_assumption_grid(forms, state$endpoint, fields, values,
      effect[[1]]$id, other, ranges, seed = forms$default_seed))
    list(table = table, calc = calc, grid = grid)
  })
  output$assumptions_result <- renderUI({
    x <- assumption_results()
    tagList(assumptions_result_ui(x$table, x$calc$result, x$calc$spec),
      if (!is.null(x$grid)) assumptions_grid_ui(x$grid[[1]], x$calc$result, x$calc$spec))
  })
  output$assumptions_grid_plot <- renderPlot({
    x <- assumption_results()
    req(!is.null(x$grid), !is.null(x$grid[[1]]))
    assumptions_grid_plot(x$grid[[1]], x$calc$result, x$calc$spec)
  }, res = 96, alt = "Grid of answers for the effect and one other assumption changed together, darker where more people are needed or power is lower. The same values are in the table below.")
  output$assumptions_plot <- renderPlot({
    x <- assumption_results()
    req(nrow(x$table) > 0)
    assumptions_plot(x$table, x$calc$result, x$calc$spec)
  }, res = 96, alt = "Tornado chart: the answer at each assumption's lowest and highest plausible value, the assumption that moves it most at the top. The same values are in the table below.")

  # What the result screen adds to a calculation: the route, the
  # comparison line (its sample sizes found already when the run was in
  # the background, calc$cost_ns) and, for a Bayes factor t-test, how the
  # answer depends on the prior.
  # Results worked out in this session, by calculation_key(): the last
  # twenty, so a result is not worked out twice for the same numbers.
  calc_cache <- new.env(parent = emptyenv())
  keep_calculation <- function(key, calc) {
    if (is.null(key) || !identical(calc$status, "ok")) return(invisible())
    old <- setdiff(ls(calc_cache), key)
    if (length(old) >= 20) rm(list = old[seq_len(length(old) - 19)], envir = calc_cache)
    calc_cache[[key]] <- calc
  }
  # A rank test's comparison with the card's default test (one formula
  # call), for results from the session and from a background run alike.
  with_rank_line <- function(calc, ep_id, values) {
    if (identical(calc$status, "ok") && is.null(calc$rank_line)) {
      calc$rank_line <- tryCatch(rank_comparison_line(forms, ep_id, values, calc$spec, calc$result, seed = forms$default_seed), error = function(e) NULL)
    }
    calc
  }
  finish_calc <- function(calc, route, values) {
    calc$route <- route
    if (!identical(calc$status, "ok")) return(calc)
    if (!isTRUE(calc$cost_pending)) calc$cost_line <- cost_line(calc$spec, calc$result, seed = forms$default_seed, values = values, ns = calc$cost_ns)
    calc$alpha_line <- tryCatch(alpha_cost_line(calc$spec, calc$result, seed = forms$default_seed, values = values), error = function(e) NULL)
    calc$usual_line <- tryCatch(usual_test_line(calc$spec, calc$result, seed = forms$default_seed), error = function(e) NULL)
    if (is_bayes_test(calc$spec) && calc$spec$template %in% c("one_sample_t", "paired_t", "independent_t")) {
      calc$robustness <- tryCatch(engine_function("bayes_robustness")(calc$spec, bayes_companion_n(calc$spec, calc$result)), error = function(e) NULL)
    }
    calc
  }

  # A background calculation: one at a time per session.
  job <- new.env()
  job_running <- reactiveVal(FALSE)
  cancel_job <- function() {
    if (!is.null(job$process) && job$process$is_alive()) job$process$kill()
    job$process <- NULL
    job_running(FALSE)
  }
  # kind: "calc" (E9, or E10-E12's full run) shows the result; "preview"
  # shows the preview panel.
  # Nothing starts while the server is at its limit (background_limit()).
  # `target`: the output the run's result is shown in (the input screen's,
  # or the whole-study simulation's).
  start_job <- function(kind, spec, usual, shown, target = "form_result", cost_powers = NULL, curve = NULL, cost_only = FALSE, defer_after = Inf) {
    if (background_running() >= background_limit(forms)) {
      if (identical(kind, "cost")) return(invisible(FALSE))
      output[[target]] <- renderUI(busy_ui())
      session$sendCustomMessage("focus_result", target)
      return(invisible(FALSE))
    }
    # A run kept in a study plan no longer owns the input screen's result.
    if (identical(target, "form_result")) kept_form_run(NULL)
    job$kind <- kind
    job$target <- target
    job$screen <- isolate(state$screen)
    job$process <- register_background(start_background_calculation(spec, seed = forms$default_seed, cost_powers = cost_powers, curve = curve,
      cost_only = cost_only, defer_after = defer_after))
    job$started <- Sys.time()
    job$usual <- usual
    job$shown <- shown
    job_running(TRUE)
    invisible(TRUE)
  }
  session$onSessionEnded(cancel_job)
  observe({
    req(job_running())
    elapsed <- as.numeric(difftime(Sys.time(), job$started, units = "secs"))
    # Often in the first seconds, when most searches finish.
    invalidateLater(if (elapsed < 3) 100 else 500)
    if (job$process$is_alive()) {
      # The comparison's searches after a result has no progress bar.
      if (identical(job$kind, "cost")) return()
      value <- progress_estimate(elapsed, job$usual)
      session$sendCustomMessage("calc_progress", list(
        value = if (is.na(value)) NULL else round(100 * value),
        text = progress_text(elapsed, job$usual),
        keep = identical(job$kind, "calc") && identical(job$target, "form_result") && elapsed >= keep_offer_after))
      return()
    }
    calc <- collect_background_calculation(job$process)
    job$process <- NULL
    job_running(FALSE)
    shown <- job$shown
    if (identical(job$kind, "preview")) {
      # Not a result: nothing to download from it.
      range <- if (identical(calc$status, "ok")) preview_range(calc$result)
      output$form_result <- renderUI(preview_panel_ui(forms, shown$ep_id, calc, state$long_spec, range))
    } else if (identical(job$kind, "whole_study")) {
      state$ws_calc <- calc
      if (identical(calc$status, "ok")) {
        state$ws_result <- whole_study_summary(calc)
        held <- plan_get(state$guided_plan)
        if (!is.null(held)) showNotification(sprintf("The result is kept in your study plan “%s”. It is only in this browser until you save the plan.", held$name), duration = 8)
      }
      script <- if (identical(calc$status, "ok")) {
        spec <- state$ws_spec
        whole_study_script_ui(forms, isolate(whole_study_screen())$plan, spec$goal$n, spec$claim,
          sum(vapply(spec$analyses, function(a) identical(a$role, "main"), logical(1))))
      }
      output$ws_result <- renderUI(whole_study_result_ui(calc, state$plan_values, departure = forms$departures[["13"]], script = script,
        curve = if (identical(calc$status, "ok") && whole_study_curve_offered(state$ws_spec))
          whole_study_curve_offer_ui(forms, isolate(whole_study_screen())$plan)))
      session$sendCustomMessage("focus_result", "ws_result")
      return()
    } else if (identical(job$kind, "ws_curve")) {
      output$ws_curve <- renderUI(whole_study_curve_ui(calc))
      session$sendCustomMessage("focus_result", "ws_curve")
      return()
    } else if (identical(job$kind, "cost")) {
      # The comparison's sample sizes, for a result already on screen: the
      # table takes the place of its "working out" line, and the stored
      # result gets it too (calc_cost_done(), R/results.R).
      done <- calc_cost_done(shown$calc, calc, seed = forms$default_seed, values = shown$values)
      keep_calculation(shown$key, done)
      output$result_cost <- renderUI(comparison_ui(done$spec, done$cost_line, done$alpha_line))
      return()
    } else {
      # A search gets what the in-process route adds (finish_calc()); the
      # long runs (forms.yaml, `background`) are shown as they come.
      calc <- if (isTRUE(shown$finish)) finish_calc(calc, shown$route, shown$values) else { calc$route <- shown$route; calc }
      calc <- with_rank_line(calc, shown$ep_id, shown$values)
      if (!isTRUE(calc$cost_pending)) keep_calculation(shown$key, calc)
      state$calc <- calc
      output$form_result <- renderUI(result_panel_ui(tree, forms, shown$ep_id, shown$fields, shown$values, calc, shown$advice))
      if (isTRUE(calc$cost_pending)) {
        output$result_cost <- renderUI(cost_pending_ui())
        started <- start_job("cost", calc$spec, NA_real_, c(shown, list(calc = calc)), cost_powers = shown$cost_powers, cost_only = TRUE)
        # No room on the server for now: the result stands without its comparison.
        if (isFALSE(started)) output$result_cost <- renderUI(NULL)
      }
    }
    session$sendCustomMessage("focus_result", "form_result")
  })
  # E10-E12, power: the full run at the app's defaults, after the preview.
  observeEvent(input$full_run, {
    req(state$long_spec)
    spec <- state$long_spec
    req(full_run_in_app(forms, state$endpoint, spec$goal$type, spec))
    usual <- full_seconds(forms, state$endpoint, spec$goal$type)
    output$form_result <- renderUI(calculating_background_ui(usual,
      sprintf("Running the full analysis (%s simulations)\u2026", whole(spec$options$nrep %||% 1000L)), keep = TRUE))
    start_job("calc", spec, usual, job$shown)
    session$sendCustomMessage("focus_result", "form_result")
  })
  observeEvent(input$calc_cancel, {
    target <- job$target %||% "form_result"
    cancel_job()
    output[[target]] <- renderUI(cancelled_ui())
    session$sendCustomMessage("focus_result", target)
  })
  # Runs kept in a study plan (16 November 2026): "Keep it running in my
  # study plan" moves the input screen's run here, so it carries on while
  # the person goes elsewhere in the app; its progress is shown on the
  # plan's page and the result is added to the plan when it finishes.
  # They end with the session, like every run (nothing is kept on the
  # server), so the screens say to keep the tab open.
  kept <- new.env()
  kept$runs <- list()
  kept_runs <- reactiveVal(list())
  kept_form_run <- reactiveVal(NULL)
  kept_info <- function() lapply(kept$runs, function(r) list(id = r$id, plan = r$plan, label = r$label, usual = r$usual))
  kept_changed <- function() kept_runs(kept_info())
  kept_stop <- function(id) {
    r <- kept$runs[[id]]
    if (is.null(r)) return()
    if (r$process$is_alive()) r$process$kill()
    kept$runs[[id]] <- NULL
    kept_changed()
  }
  observeEvent(input$calc_keep, {
    req(identical(job$kind, "calc"), identical(job$target, "form_result"), !is.null(job$process), job$process$is_alive())
    plan <- plan_for_adding(isolate(input$plan_target))
    plans_put(plan)
    state$current_plan <- plan$id
    id <- plan_new_key()
    kept$runs[[id]] <- list(id = id, plan = plan$id, process = job$process, started = job$started, usual = job$usual,
      shown = job$shown, label = plan_label(tree, job$shown$ep_id))
    # The input screen's slot is free again; the run itself goes on.
    job$process <- NULL
    job_running(FALSE)
    kept_form_run(id)
    kept_changed()
    output$form_result <- renderUI(kept_run_moved_ui(plan$name))
  })
  observeEvent(input$kept_stop, kept_stop(input$kept_stop))
  observeEvent(input$kept_open_plan, open_plans_page(input$kept_open_plan))
  session$onSessionEnded(function() for (id in names(kept$runs)) kept_stop(id))
  observe({
    req(length(kept_runs()) > 0)
    invalidateLater(1000)
    for (id in names(kept$runs)) {
      r <- kept$runs[[id]]
      elapsed <- as.numeric(difftime(Sys.time(), r$started, units = "secs"))
      if (r$process$is_alive()) {
        value <- progress_estimate(elapsed, r$usual)
        # The page stays connected while these arrive (R/connection.R).
        session$sendCustomMessage("kept_progress", list(id = id, value = if (is.na(value)) NULL else round(100 * value),
          text = progress_text(elapsed, r$usual)))
        next
      }
      calc <- collect_background_calculation(r$process)
      kept$runs[[id]] <- NULL
      shown <- r$shown
      plan <- plan_get(r$plan)
      if (identical(calc$status, "ok")) {
        # The comparison line's searches are left out here: the result is
        # complete without them, and opening it from the plan shows it.
        calc <- if (isTRUE(shown$finish)) finish_calc(calc, shown$route, shown$values) else { calc$route <- shown$route; calc }
        calc <- with_rank_line(calc, shown$ep_id, shown$values)
        calc$cost_pending <- NULL
        keep_calculation(shown$key, calc)
        if (is.null(plan)) plan <- new_plan()
        plan <- plan_add_entry(plan, plan_entry(tree, shown$ep_id, calc, calc$route))
        plans_put(plan)
        showNotification(tags$span(sprintf("Finished: %s, added to your study plan \u201c%s\u201d. ", r$label, plan$name),
          tags$a(href = "#", onclick = sprintf("Shiny.setInputValue('kept_open_plan', %s, {priority: 'event'}); return false;", js_string(plan$id)),
            "See the plan")), duration = NULL, type = "message")
        # Still on the screen it was started from, with the same answers:
        # the result is shown there too.
        if (identical(isolate(kept_form_run()), id) && identical(isolate(state$screen), "form") &&
            identical(isolate(state$endpoint), shown$ep_id)) {
          state$calc <- calc
          output$form_result <- renderUI(result_panel_ui(tree, forms, shown$ep_id, shown$fields, shown$values, calc, shown$advice))
        }
      } else {
        showNotification(sprintf("%s, kept in your study plan, stopped without a result: %s", r$label,
          calc$message %||% "Powerkit couldn't calculate it."), duration = NULL, type = "warning")
        if (identical(isolate(kept_form_run()), id) && identical(isolate(state$screen), "form")) {
          output$form_result <- renderUI(result_panel_ui(tree, forms, shown$ep_id, shown$fields, shown$values, calc, shown$advice))
        }
      }
      if (identical(isolate(kept_form_run()), id)) kept_form_run(NULL)
      kept_changed()
    }
  })
  # Leaving the screen a run was started from stops it.
  observeEvent(state$screen, {
    if (!identical(state$screen, job$screen %||% "form")) cancel_job()
    kept_form_run(NULL)
  }, ignoreInit = TRUE)

  # Whole-study simulation (experimental; R/whole-study.R). The plan, the
  # values the engine says the population needs, and the run.
  whole_study_screen <- reactive({
    answers <- routed_answers()
    plan <- whole_study_plan(tree, answers, state$ticked, state$primary, state$asks, state$ws_values$n_covariates %||% 1L)
    if (!isTRUE(plan$ok)) return(list(plan = plan))
    labels <- whole_study_labels(plan$roles, state$plan_values, state$ws_names %||% list())
    # An experiment (a factorial ANOVA) needs no path model.
    if (isTRUE(plan$experiment)) return(list(plan = plan, labels = labels, params = list(experiment = TRUE)))
    skeleton <- whole_study_skeleton(plan, labels)
    parameters <- engine_function("whole_study_parameters")
    params <- if (is.null(parameters)) NULL else tryCatch(parameters(skeleton), error = function(e) NULL)
    list(plan = plan, labels = labels, skeleton = skeleton, params = params)
  })
  save_whole_study_values <- function() {
    ws <- whole_study_screen()
    if (isTRUE(ws$plan$experiment)) state$ws_values <- whole_study_experiment_values(input, ws$plan)
    else if (!is.null(ws$params)) state$ws_values <- whole_study_values(input, ws$params)
  }
  # The number of covariates changes the model: keep what was typed, then
  # redraw the screen with the covariates' paths and correlations.
  observeEvent(input$ws_n_covariates, {
    if (identical(input$ws_n_covariates, isolate(state$ws_values$n_covariates) %||% "1")) return()
    state$ws_names <- whole_study_names_from_input(input, isolate(whole_study_screen())$plan$roles)
    save_whole_study_values()
  }, ignoreInit = TRUE)
  # An experiment's grid of cell means follows the levels typed, keeping
  # the means already entered.
  output$ws_means_grid <- renderUI({
    ws <- whole_study_screen()
    req(isTRUE(ws$plan$experiment))
    values <- list(x_levels = input$ws_x_levels %||% isolate(state$ws_values$x_levels),
      w_levels = input$ws_w_levels %||% isolate(state$ws_values$w_levels))
    values$means <- isolate(c(whole_study_experiment_values(input, ws$plan)$means, state$ws_values$means))
    values$means <- values$means[!duplicated(names(values$means)) & nzchar(unlist(values$means))]
    whole_study_means_grid_ui(ws$plan, ws$labels, values)
  })
  observeEvent(input$ws_run, {
    ws <- whole_study_screen()
    req(ws$params)
    # The names typed on this screen, then the screen's model with them.
    state$ws_names <- whole_study_names_from_input(input, ws$plan$roles)
    ws <- whole_study_screen()
    if (isTRUE(ws$plan$experiment)) {
      values <- whole_study_experiment_values(input, ws$plan)
      state$ws_values <- values
      built <- whole_study_experiment_spec(ws$plan, ws$labels, values, state$rule %||% "each", nrep = forms$whole_study$quick_nrep)
    } else {
      values <- whole_study_values(input, ws$params)
      state$ws_values <- values
      built <- whole_study_spec(ws$skeleton, ws$params, values, state$rule %||% "each", nrep = forms$whole_study$quick_nrep)
    }
    problems <- built$problems %||% whole_study_check(built$spec)
    if (length(problems)) {
      output$ws_result <- renderUI(div(class = "form-problems", role = "alert", tabindex = "-1",
        h3(class = "h5", "Please check"), tags$ul(lapply(problems, tags$li))))
      session$sendCustomMessage("focus_result", "ws_result")
      return()
    }
    cancel_job()
    state$ws_calc <- NULL
    state$ws_spec <- built$spec
    usual <- whole_study_seconds(forms, ws$plan, built$spec$options$nrep)
    output$ws_result <- renderUI(calculating_background_ui(usual,
      sprintf("Simulating the whole study (%s simulated studies)\u2026", whole(built$spec$options$nrep))))
    start_job("whole_study", built$spec, usual, list(), target = "ws_result")
    session$sendCustomMessage("focus_result", "ws_result")
  })
  # A rough power curve over a few sample sizes, around the quick look's N.
  observeEvent(input$ws_curve_run, {
    spec <- state$ws_spec
    if (is.null(spec) || !whole_study_curve_offered(spec) || job_running()) return()
    plan <- whole_study_screen()$plan
    usual <- whole_study_curve_seconds(forms, plan)
    output$ws_curve <- renderUI(calculating_background_ui(usual, "Simulating the study at a few sample sizes\u2026"))
    start_job("ws_curve", spec, usual, list(), target = "ws_curve",
      curve = list(multipliers = forms$whole_study$curve_multipliers, nrep = forms$whole_study$curve_nrep))
  })
  # The R script for the full run, or the sample size search, on the
  # user's computer (export_whole_study_script()).
  output$ws_download_script <- downloadHandler(
    filename = function() if (identical(input$ws_script_goal, "power")) "powerkit-whole-study-full-run.R" else "powerkit-whole-study-sample-size.R",
    content = function(file) {
      export <- engine_function("export_whole_study_script")
      goal <- input$ws_script_goal %||% "sample_size"
      # The button shows only once a target power is chosen for a search.
      req(!identical(goal, "sample_size") || nzchar(input$ws_target %||% ""))
      spec <- whole_study_script_spec(state$ws_spec, forms, goal, input$ws_target)
      export(spec, file = file, run_time = whole_study_script_time(forms, whole_study_screen()$plan, goal))
    }
  )
  # The planning document for the whole-study result: the same Markdown
  # as PDF (printed by the browser), Word or Markdown.
  ws_planning_lines <- function() {
    req(identical(state$ws_calc$status, "ok"), !is.null(state$ws_spec))
    script <- engine_function("export_whole_study_script")(state$ws_spec)
    whole_study_planning_document(state$ws_calc, script, departure = forms$departures[["13"]])
  }
  observeEvent(input$ws_planning_document, send_document(session, function() printable_document(ws_planning_lines(), powerkit_version())))
  output$ws_download_planning_docx <- downloadHandler(
    filename = function() "powerkit-whole-study-planning.docx",
    content = function(file) docx_document(ws_planning_lines(), file, powerkit_version()))
  output$ws_download_planning_md <- downloadHandler(
    filename = function() "powerkit-whole-study-planning.md",
    content = function(file) writeLines(ws_planning_lines(), file, useBytes = TRUE))
  output$ws_download_spec <- downloadHandler(
    filename = function() "powerkit-whole-study-spec.json",
    content = function(file) {
      jsonlite::write_json(state$ws_spec, file, auto_unbox = TRUE, pretty = TRUE, digits = NA)
    }
  )

  # The engine's own exports, for the last result.
  output$download_script <- downloadHandler(
    filename = function() sprintf("powerkit-%s-script.R", state$endpoint),
    content = function(file) {
      export <- engine_function("export_script")
      export(state$calc$spec, state$calc$result, file = file)
      annotate_claim_script(file, state$calc$route$form_values, state$calc$spec)
    }
  )
  output$download_capabilities <- downloadHandler(
    filename = function() "powerkit-capabilities.csv",
    content = function(file) capability_table_csv(tree, forms, file))

  output$download_citations <- downloadHandler(
    filename = function() sprintf("powerkit-%s-citations.txt", state$endpoint),
    content = function(file) {
      export <- engine_function("export_citations")
      export(state$calc$result, format = "text", file = file)
    }
  )
  output$download_simulated_data <- downloadHandler(
    filename = function() sprintf("SIMULATED-not-real-data-%s.csv", state$endpoint),
    content = function(file) {
      simulate <- engine_function("simulated_data")
      n <- simulated_data_n_for(state$calc$spec, state$calc$result)
      simulate(state$calc$spec, n, seed = state$calc$result$provenance$seed %||% 1, file = file)
    }
  )
  # E10-E14: the R script that runs the full analysis on the user's computer.
  output$download_run_script <- downloadHandler(
    filename = function() sprintf("powerkit-%s-run-full-analysis.R", state$endpoint),
    content = function(file) {
      export <- engine_function("export_run_script")
      export(state$long_spec, file = file, run_time = script_run_time(forms, state$endpoint, state$long_spec$goal$type, state$long_spec), route = state$long_route)
    }
  )
  # The study plan any card can join (R/study-plan.R).
  observe({
    calc <- state$calc
    if (!identical(state$screen, "form")) return()
    # With no result yet the draft row stays; with a current result it
    # gives way to the result's own Save project and Copy a link.
    current <- !is.null(calc) && calculation_matches_values(calc, current_form_values())
    session$onFlushed(function() session$sendCustomMessage("calculation_current", current), once = TRUE)
  })
  # Study plans (R/study-plans.R for the plans, R/study-plan.R for one
  # plan's page and the bar under a result). state$plans holds every plan
  # by id; state$current_plan is the one results are added to;
  # state$plans_view is the plan open on the Study plans page (NULL: the
  # list of plans).
  plans_put <- function(plan) {
    plans <- isolate(state$plans)
    plans[[plan$id]] <- plan
    state$plans <- plans
  }
  plan_get <- function(id) if (is.character(id) && length(id) == 1L) isolate(state$plans)[[id]]
  # The plans page is a tab of its own, so a calculation running on the
  # plan tab carries on while it is open.
  open_plans_page <- function(view = NULL) {
    state$plans_view <- view
    updateTabsetPanel(session, "tabs", selected = "Study plans")
  }
  # The plan a result is added to: the current plan, or a new one.
  plan_for_adding <- function(target = NULL) {
    if (identical(target, "new")) return(new_plan())
    plan_get(target) %||% plan_get(isolate(state$current_plan)) %||% new_plan()
  }
  output$study_plan_bar <- renderUI({
    calc <- state$calc
    if (is.null(calc) || !identical(calc$status, "ok")) return(NULL)
    if (!calculation_matches_values(calc, current_form_values())) return(calculation_stale_ui())
    hash <- calc$result$provenance$spec_hash
    origin <- state$plan_origin
    from_plan <- !is.null(origin) && identical(origin$endpoint, state$endpoint) && !is.null(state$plans[[origin$plan]])
    study_plan_bar_ui(state$plans, state$current_plan, hash,
      origin = if (from_plan) origin, from_guided = identical(state$came_from, "plan") && !is.null(state$plan_id),
      just_added = state$plan_just_added)
  })
  # Another card: a result opened from a plan is now an ordinary one.
  observeEvent(state$endpoint, {
    origin <- state$plan_origin
    if (!is.null(origin) && !identical(origin$endpoint, state$endpoint)) state$plan_origin <- NULL
    state$plan_just_added <- NULL
  }, ignoreNULL = FALSE)
  observeEvent(input$plan_add, {
    calc <- state$calc
    if (is.null(calc) || !identical(calc$status, "ok")) return()
    if (!calculation_matches_values(calc, current_form_values())) return()
    plan <- plan_for_adding(input$plan_target)
    hash <- calc$result$provenance$spec_hash
    if (plan_has_result(plan, hash)) return()
    entry <- plan_entry(tree, state$endpoint, calc, calc$route)
    # An extension chosen for a replication plan is kept as one, so it is
    # never reported as the original's analysis (queue item 28).
    if (identical(plan$id, state$rep_extension_plan)) entry$extension <- TRUE
    plan <- plan_add_entry(plan, entry)
    plans_put(plan)
    state$current_plan <- plan$id
    state$plan_just_added <- list(plan = plan$id, hash = hash)
    session$sendCustomMessage("pk_result_added_to_plan", list())
  })
  # A result changed after opening it from a plan: replace the plan's
  # analysis, or add it beside the old one.
  observeEvent(input$plan_entry_update, {
    calc <- state$calc; origin <- state$plan_origin
    if (is.null(calc) || is.null(origin) || !calculation_matches_values(calc, current_form_values())) return()
    plan <- plan_get(origin$plan)
    if (is.null(plan)) return()
    plans_put(plan_update_entry(plan, origin$key, plan_entry(tree, state$endpoint, calc, calc$route)))
    hash <- calc$result$provenance$spec_hash
    state$plan_origin$hash <- hash
    state$plan_just_added <- list(plan = plan$id, hash = hash, updated = TRUE)
    session$sendCustomMessage("pk_result_added_to_plan", list())
  })
  observeEvent(input$plan_entry_add_new, {
    calc <- state$calc; origin <- state$plan_origin
    if (is.null(calc) || is.null(origin) || !calculation_matches_values(calc, current_form_values())) return()
    plan <- plan_get(origin$plan)
    if (is.null(plan)) return()
    plan <- plan_add_entry(plan, plan_entry(tree, state$endpoint, calc, calc$route))
    plans_put(plan)
    hash <- calc$result$provenance$spec_hash
    state$plan_origin <- NULL
    state$plan_just_added <- list(plan = plan$id, hash = hash)
    session$sendCustomMessage("pk_result_added_to_plan", list())
  })
  # The top bar, and every "See the study plan" link.
  observeEvent(input$plans_open_page, open_plans_page(NULL))
  observeEvent(input$plan_view, {
    on_guided <- isolate(state$screen) %in% c("g_plan", "g_sim") && !is.null(plan_get(isolate(state$guided_plan)))
    open_plans_page(if (on_guided) isolate(state$guided_plan) else isolate(state$current_plan))
  })
  # "Plan my whole study" joins a study plan (docs/saving-projects.md):
  # the plan "Add an analysis" was pressed on, unless it already holds a
  # guided plan, or a new whole-study plan. Made when the guided route
  # first reaches its list of analyses, so starting it and turning back
  # leaves no empty plan behind.
  observeEvent(state$screen, {
    if (!state$screen %in% c("g_analyses", "g_plan", "g_sim") || !is.null(plan_get(state$guided_plan))) return()
    target <- if (identical(state$plan_more_target, state$current_plan)) plan_get(state$plan_more_target)
    plan <- if (!is.null(target) && !is.list(target$guided)) target else new_plan(plan_default_name(Sys.Date(), "Study plan"))
    plan$guided <- guided_normalise(guided_plan_record(reactiveValuesToList(state)))
    plans_put(plan)
    state$guided_plan <- plan$id
    state$current_plan <- plan$id
    state$plan_more_target <- NULL
  })
  # The guided plan as it stands, in its study plan.
  guided_plan_now <- function() {
    held <- plan_get(isolate(state$guided_plan))
    if (is.null(held)) return(NULL)
    values <- isolate(reactiveValuesToList(state))
    plan_set_guided(held, guided_plan_record(values), values$primary)
  }
  # Kept up to date as the guided plan changes; the record's own save time
  # alone doesn't count as a change.
  observe({
    req(state$guided_plan)
    for (f in c(guided_plan_fields, "history")) state[[f]]
    held <- isolate(plan_get(state$guided_plan))
    if (is.null(held)) return()
    updated <- isolate(guided_plan_now())
    if (!identical(plan_content(updated), plan_content(held))) plans_put(updated)
  })
  # "Open the guided plan" on a plan's page: back to the guided screens,
  # as opening its file does.
  observeEvent(input$plan_open_guided, {
    plan <- plan_get(isolate(state$plans_view))
    if (is.null(plan) || !is.list(plan$guided)) return()
    record_opened <- plan$guided
    restored <- restore_guided_plan(plan$guided, tree)
    if (is.character(restored)) {
      showNotification(restored, type = "error")
      return()
    }
    cancel_job()
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    state$from_labs <- FALSE; state$labs_seed <- NULL
    for (name in names(restored)) state[[name]] <- restored[[name]]
    # The record as the screens now hold it, without counting as a change.
    plan$guided <- guided_normalise(guided_plan_record(isolate(reactiveValuesToList(state))))
    plans_put(plan)
    state$guided_plan <- plan$id
    state$current_plan <- plan$id
    state$plan_opened <- record_opened
  })
  observeEvent(input$plans_view_plan, {
    id <- input$plans_view_plan
    if (!is.null(plan_get(id))) {
      state$current_plan <- id
      open_plans_page(id)
    }
  })
  observeEvent(input$plans_back, state$plans_view <- NULL)
  # A link to a plan was made (R/share-link.R): the link holds the plan
  # itself, so it counts as kept.
  observeEvent(input$share_link_made, {
    if (!identical(input$share_link_made$kind, "study_plan")) return()
    plan <- plan_get(isolate(state$plans_view))
    if (!is.null(plan)) plans_put(plan_mark_saved(plan, "link"))
  })
  output$study_plans_tab_label <- renderUI(study_plans_tab_label_ui(length(state$plans),
    any(vapply(state$plans, function(p) length(p$entries) > 0 && plan_unsaved(p), logical(1)))))
  outputOptions(output, "study_plans_tab_label", suspendWhenHidden = FALSE)
  # The page is drawn again only when what it shows changes, not when a
  # plan is saved or copied as a link (that would replace the share button
  # while it is making the link): the save status has its own output.
  plans_page_shown <- reactiveVal(NULL)
  observe({
    # A replication plan's fields are typed in its workspace, which is not
    # part of this page: changing them doesn't redraw it.
    # Nor does the description, kept as its box is left: the box already
    # shows it (`changed` drives only the status line, which has its own
    # output).
    strip <- function(p) { p$saved_at <- NULL; p$saved_how <- NULL; p$too_large <- NULL; p$description <- NULL; p$changed <- NULL
      if (plan_is_replication(p)) { p$replication$fields <- NULL; p$changed <- NULL }; p }
    view <- state$plans_view %||% ""
    running <- kept_runs()
    shown <- if (!is.null(state$plans[[view]])) list(view = view, plan = strip(state$plans[[view]]), n = length(state$plans),
        running = Filter(function(r) identical(r$plan, view), running))
      else list(view = "", plans = state$plans, current = state$current_plan,
        running = vapply(running, function(r) r$plan, ""))
    if (!identical(shown, isolate(plans_page_shown()))) plans_page_shown(shown)
  })
  output$plans_page <- renderUI({
    shown <- plans_page_shown()
    req(shown)
    plan <- isolate(state$plans[[shown$view]])
    if (is.null(plan)) return(plans_list_ui(shown$plans, shown$current, shown$running))
    # The shared N, checked by rerunning each analysis at it (formula
    # results only; plan_shared_n()).
    shared <- tryCatch(plan_shared_n(plan$entries, engine_function("run_spec")), error = function(e) NULL)
    plan_page_ui(plan, shown$n, shown$running, shared = shared)
  })
  output$plan_status <- renderUI({
    plan <- state$plans[[state$plans_view %||% ""]]
    if (!is.null(plan)) plan_status_ui(plan)
  })
  observeEvent(input$plans_new, {
    plan <- new_plan()
    plans_put(plan)
    state$current_plan <- plan$id
    state$plans_view <- plan$id
  })
  edit_viewed <- function(f) {
    plan <- plan_get(isolate(state$plans_view))
    if (!is.null(plan)) plans_put(f(plan))
  }
  observeEvent(input$plan_name_save, edit_viewed(function(p) plan_edit(p, name = input$plan_name)))
  observeEvent(input$plan_description_edit, {
    edit <- input$plan_description_edit
    plan <- if (is.character(edit$id) && length(edit$id) == 1L) plan_get(edit$id)
    if (is.null(plan)) return()
    text <- plan_clean_text(edit$text %||% "", plan_description_max)
    if (!identical(text, plan$description %||% "")) plans_put(plan_edit(plan, description = text))
  })
  # The plan's settings for every analysis (queue item 29).
  observeEvent(input$plan_settings_edit, {
    edit <- input$plan_settings_edit
    plan <- if (is.character(edit$id) && length(edit$id) == 1L) plan_get(edit$id)
    if (is.null(plan) || !isTRUE(edit$field %in% c("alpha", "power"))) return()
    plans_put(plan_edit_settings(plan, edit$field, as.character(edit$value %||% "")))
  })
  observeEvent(input$plan_entry_role, edit_viewed(function(p) plan_edit_entry(p, input$plan_entry_role$key, role = input$plan_entry_role$role)))
  observeEvent(input$plan_entry_note, edit_viewed(function(p) plan_edit_entry(p, input$plan_entry_note$key, note = input$plan_entry_note$note)))
  observeEvent(input$plan_remove, edit_viewed(function(p) plan_remove_entry(p, input$plan_remove)))
  # Deleting one plan, from its page or from its row on the list.
  delete_plan <- function(id) {
    plans <- isolate(state$plans)
    if (!is.character(id) || length(id) != 1L || is.null(plans[[id]])) return()
    plans[[id]] <- NULL
    state$plans <- plans
    if (identical(isolate(state$current_plan), id)) state$current_plan <- NULL
    if (identical(isolate(state$plans_view), id)) state$plans_view <- NULL
  }
  observeEvent(input$plan_delete, delete_plan(input$plan_delete))
  observeEvent(input$plans_delete_plan, delete_plan(input$plans_delete_plan))
  observeEvent(input$plans_forget_all, {
    session$sendCustomMessage("pk_plans_forget_all", list())
    plans_sent$stamp <- list()
    state$plans <- list(); state$current_plan <- NULL; state$plans_view <- NULL; state$plan_origin <- NULL
  })
  # Opening an analysis again: its card, its saved answers and its saved
  # result, as a project file opens; nothing is recalculated.
  observeEvent(input$plan_entry_open, {
    plan <- plan_get(isolate(state$plans_view))
    i <- if (!is.null(plan)) plan_entry_index(plan, input$plan_entry_open) else NA
    if (is.na(i)) return()
    entry <- plan$entries[[i]]
    project <- tryCatch(plan_entry_project(entry), error = function(e) NULL)
    restored <- if (is.null(project)) "This analysis couldn't be opened." else restore_from_project(project$route, tree, forms)
    if (is.character(restored)) {
      showNotification(restored, duration = NULL, type = "warning")
      return()
    }
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    open_in_app(project, restored)
    state$current_plan <- plan$id
    state$plan_origin <- list(plan = plan$id, key = entry$key, endpoint = state$endpoint,
      hash = project$result$provenance$spec_hash, name = plan$name)
    state$plan_just_added <- NULL
  })
  # Kept in this browser (localStorage, never sent anywhere else): one key
  # per plan and an index (R/connection.R), so a reload, a dropped
  # connection or a closed tab does not lose them. Each plan is written
  # again only when it has changed.
  plans_sent <- new.env()
  plans_sent$stamp <- list()
  plans_sent$migrated <- NULL
  observeEvent(list(state$plans, state$current_plan), {
    plans <- state$plans
    for (id in setdiff(names(plans_sent$stamp), names(plans))) {
      session$sendCustomMessage("pk_plan_forget", list(id = id))
      plans_sent$stamp[[id]] <- NULL
    }
    for (id in names(plans)) {
      p <- plans[[id]]
      stamp <- list(p$changed, p$saved_at, p$saved_how, p$name, p$description)
      if (identical(plans_sent$stamp[[id]], stamp)) next
      plans_sent$stamp[[id]] <- stamp
      record <- plan_browser_record(p)
      if (!nzchar(record)) next
      session$sendCustomMessage("pk_plan_store", list(id = id, record = record,
        drop_legacy = identical(plans_sent$migrated, id)))
    }
    session$sendCustomMessage("pk_plans_index", list(current = state$current_plan, ids = as.list(names(plans))))
  }, ignoreInit = TRUE)
  observeEvent(input$pk_plan_stored, {
    plan <- plan_get(input$pk_plan_stored$id)
    if (is.null(plan)) return()
    too_large <- !isTRUE(input$pk_plan_stored$ok)
    if (!identical(plan$too_large, too_large)) {
      plan$too_large <- too_large
      plans_put(plan)
    }
  })
  observeEvent(input$pk_saved_plans, {
    out <- plans_from_browser(tree, input$pk_saved_plans)
    if (is.character(input$pk_saved_plans$legacy) && nzchar(input$pk_saved_plans$legacy) && is.null(out$migrated) &&
        !is.null(plan_from_text(tree, input$pk_saved_plans$legacy))) {
      # Its analyses are already in a plan: the old copy can go.
      session$sendCustomMessage("pk_plans_drop_legacy", list())
    }
    if (!length(out$plans)) return()
    plans_sent$migrated <- out$migrated
    for (id in names(out$plans)) {
      # Kept as the browser had them, so they aren't written again...
      p <- out$plans[[id]]
      plans_sent$stamp[[id]] <- if (!identical(id, out$migrated)) list(p$changed, p$saved_at, p$saved_how, p$name, p$description)
    }
    # ...and a plan made in this session before they arrived is kept too.
    mine <- isolate(state$plans)
    state$plans <- c(out$plans[setdiff(names(out$plans), names(mine))], mine)
    if (is.null(isolate(state$current_plan))) state$current_plan <- out$current
    k <- length(out$plans)
    showNotification(sprintf("Your study plans from your last visit are back (%d %s). Open them with “Study plans” at the top of the page.",
      k, if (k == 1) "plan" else "plans"), duration = 12, type = "message")
  }, once = TRUE)
  joint_kept <- reactiveValues()
  observeEvent(input$plan_joint, {
    plan <- plan_get(isolate(state$plans_view))
    entries <- plan$entries %||% list()
    joint <- engine_function("joint_power")
    rho <- suppressWarnings(as.numeric(input$plan_rho))
    out <- if (is.null(joint)) {
      "Joint power needs powerkit's engine, which isn't installed where this prototype is running."
    } else if (is.na(rho)) {
      "Enter the correlation between the outcomes first."
    } else {
      tryCatch(joint(plan_specs(entries), rho = rho, n = plan_largest_n(entries)), error = function(e) {
        if (inherits(e, "powerkit_error")) conditionMessage(e) else "Joint power couldn't be calculated for this plan."
      })
    }
    # Kept for this plan's "Download everything" while its analyses stay
    # the same.
    # A failed calculation (a blank correlation, say) drops the earlier one,
    # so the downloads match what the screen shows.
    if (!is.null(plan)) joint_kept[[plan$id]] <- if (!is.character(out)) list(analyses = plan_analysis_hashes(plan), calc = out)
    output$plan_joint_result <- renderUI(if (is.character(out)) div(class = "form-problems", role = "alert", out) else {
      words <- joint_power_sentence(out, entries)
      div(class = "result-panel mt-2", role = "status", p(tags$strong(words[["headline"]])), p(class = "small", words[["detail"]]))
    })
  })
  # A correlation edited after the calculation: the result shown is said
  # to be out of date (and the downloads leave it out, joint_power_current()).
  output$plan_joint_stale <- renderUI({
    rho <- input$plan_rho
    plan <- plan_get(state$plans_view)
    text <- if (!is.null(plan)) joint_power_stale_text(joint_kept[[plan$id]], plan, rho)
    if (!is.null(text)) p(class = "small plan-note", role = "status", text)
  })
  # The next analysis, chosen from the searchable list of every analysis
  # (queue item 29), added to this plan.
  observeEvent(input$plan_more_known, {
    if (!is.null(plan_get(isolate(state$plans_view)))) {
      state$current_plan <- isolate(state$plans_view)
      state$plan_more_target <- isolate(state$plans_view)
    }
    cancel_job()
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    state$start <- list(); state$rep_plan <- NULL; state$rep_extension_plan <- NULL
    state$history <- list(); state$node <- NULL; state$calc <- NULL; state$ctx <- list()
    state$route <- "known"; state$skip_screening <- TRUE; state$screen <- "known"
  })
  observeEvent(input$plan_more, {
    # The next analysis, found by "Help me choose" from the start, added
    # to this plan.
    if (!is.null(plan_get(isolate(state$plans_view)))) {
      state$current_plan <- isolate(state$plans_view)
      state$plan_more_target <- isolate(state$plans_view)
    }
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    state$start <- list(); state$route <- "choose"; state$history <- list(); state$ctx <- list()
    state$skip_screening <- FALSE; state$calc <- NULL
    state$screen <- "aim"
  })
  output$download_study_plan <- downloadHandler(
    filename = function() plan_file_name(plan_get(isolate(state$plans_view))),
    content = function(file) {
      plan <- plan_get(isolate(state$plans_view))
      text <- if (!is.null(plan)) plan_to_text(plan) else ""
      if (!nzchar(text)) stop("The plan couldn't be saved.")
      writeLines(text, file, useBytes = TRUE)
      plans_put(plan_mark_saved(plan, "file"))
    },
    contentType = "application/json"
  )
  # "Download everything" for the plan: the plan file, the study-wide
  # document, the references and each analysis's own files. It holds the
  # plan file, so it counts as saving the plan to a file.
  output$download_plan_bundle <- downloadHandler(
    filename = function() plan_bundle_file_name(plan_get(isolate(state$plans_view))),
    content = function(file) {
      plan <- plan_get(isolate(state$plans_view))
      if (is.null(plan) || (!length(plan$entries) && !plan_is_replication(plan))) stop("The plan has no analyses to download.")
      joint <- joint_power_current(isolate(joint_kept[[plan$id]]), plan, isolate(input$plan_rho))
      write_plan_bundle(plan, file, tree, forms, joint = joint)
      plans_put(plan_mark_saved(plan, "file"))
    },
    contentType = "application/zip"
  )
  # The plan's planning report on its own, to print, or as Word or
  # Markdown: the document "Download everything" holds.
  plan_report_lines <- function() {
    plan <- plan_get(isolate(state$plans_view))
    if (is.null(plan) || !length(plan$entries)) stop("The plan has no analyses.")
    joint <- joint_power_current(isolate(joint_kept[[plan$id]]), plan, isolate(input$plan_rho))
    plan_planning_document(plan, tree, forms, joint = joint)
  }
  plan_report_name <- function(ext) sub("\\.powerkit\\.json$", paste0("-planning.", ext), plan_file_name(plan_get(isolate(state$plans_view))))
  observeEvent(input$plan_document, send_document(session, function() printable_document(plan_report_lines(), powerkit_version())))
  output$plan_download_docx <- downloadHandler(
    filename = function() plan_report_name("docx"),
    content = function(file) docx_document(plan_report_lines(), file, powerkit_version()))
  output$plan_download_md <- downloadHandler(
    filename = function() plan_report_name("md"),
    content = function(file) writeLines(plan_report_lines(), file, useBytes = TRUE))
  # Project files: the engine writes and reads them (write_project(),
  # read_project()); the app passes the route and puts the screen back.
  observeEvent(input$scenario_compare, {
    values <- isolate(current_form_values())
    fields <- isolate(current_form_fields())
    compared <- tryCatch(compare_named_alternatives(forms, state$endpoint, fields, values), error = function(e) conditionMessage(e))
    output$scenario_comparison <- renderUI(if (is.character(compared)) p(role = "alert", compared) else tagList(
      p("Formula comparison of saved assumptions; these are separate plans. Recalculate the chosen alternative before exporting its result."),
      tags$table(class = "table", tags$thead(tags$tr(lapply(names(compared), function(x) tags$th(scope = "col", x)))),
        tags$tbody(lapply(seq_len(nrow(compared)), function(i) tags$tr(lapply(compared[i, ], tags$td)))))))
  })

  observeEvent(input$planning_document, send_document(session, function() {
    stopifnot(calculation_matches_values(state$calc, current_form_values()))
    stopifnot(!isTRUE(state$calc$route$form_values$source_stale))
    printable_document(planning_document(tree, forms, state$calc), powerkit_version())
  }))
  output$download_planning_docx <- downloadHandler(
    filename = function() "powerkit-study-planning.docx",
    content = function(file) {
      req(calculation_matches_values(state$calc, current_form_values()))
      req(!isTRUE(state$calc$route$form_values$source_stale))
      docx_document(planning_document(tree, forms, state$calc), file, powerkit_version())
    })
  output$download_planning_document <- downloadHandler(
    filename = function() "powerkit-study-planning.md",
    content = function(file) {
      req(calculation_matches_values(state$calc, current_form_values()))
      req(!isTRUE(state$calc$route$form_values$source_stale))
      writeLines(planning_document(tree, forms, state$calc), file, useBytes = TRUE)
    })
  output$download_project <- downloadHandler(
    filename = function() project_file_name(state$endpoint),
    content = function(file) {
      req(calculation_matches_values(state$calc, current_form_values()))
      write <- engine_function("write_project")
      write(state$calc$spec, state$calc$result,
        route = state$calc$route, file = file)
    }
  )
  # "Download everything": the project file and every document made from
  # the result, with a note on each (R/keep-result.R).
  output$download_bundle <- downloadHandler(
    filename = function() sprintf("powerkit-%s-everything.zip", state$endpoint),
    content = function(file) {
      req(calculation_matches_values(state$calc, current_form_values()))
      write_bundle(state$calc, state$endpoint, file, tree, forms)
    },
    contentType = "application/zip")
  output$download_draft <- downloadHandler(
    filename = function() sprintf("powerkit-%s-draft.powerkit.json", state$endpoint),
    content = function(file) {
      write_draft(project_route(reactiveValuesToList(state), isolate(current_form_values())), file)
    }
  )
  # "Save this plan": the guided plan and the whole-study inputs, as a file.
  # It saves the whole study plan holding the guided plan.
  output$download_guided_plan <- downloadHandler(
    filename = function() {
      held <- plan_get(isolate(state$guided_plan))
      if (!is.null(held)) plan_file_name(held) else sprintf("powerkit-plan-%s.powerkit.json", format(Sys.Date()))
    },
    content = function(file) {
      if (identical(state$screen, "g_sim")) save_whole_study_values()
      held <- guided_plan_now()
      if (is.null(held)) return(write_guided_plan(reactiveValuesToList(state), file))
      text <- plan_to_text(held)
      if (!nzchar(text)) stop("The plan couldn't be saved.")
      writeLines(text, file, useBytes = TRUE)
      plans_put(plan_mark_saved(held, "file"))
    },
    contentType = "application/json")

  # Opening a saved file, or a link that carries one (R/share-link.R): the
  # same reader and checks either way. `report` shows a problem in plain
  # words, or clears an earlier one (NULL).
  open_saved_file <- function(path, report, from_browser = FALSE) {
    # "Download everything" saves a zip: open the project file inside it.
    inside <- zip_project_file(path)
    if (inherits(inside, "zip_problem")) return(report(as.character(inside)))
    if (!is.null(inside)) path <- inside
    plan_record <- read_guided_plan_record(path)
    if (!is.null(plan_record)) {
      restored <- restore_guided_plan(plan_record, tree)
      if (is.character(restored)) {
        report(restored)
        return()
      }
      cancel_job()
      updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
      state$from_labs <- FALSE; state$labs_seed <- NULL
      for (name in names(restored)) state[[name]] <- restored[[name]]
      state$plan_opened <- plan_record
      # It is also a study plan: the one it was saved from, or, for a file
      # saved before study plans held guided plans, a new whole-study plan.
      text <- paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n")
      held <- plan_from_text(tree, text)
      if (!is.null(held)) {
        # The record as the screens now hold it, so the plan isn't marked
        # changed only because it was opened.
        held$guided <- guided_normalise(guided_plan_record(isolate(reactiveValuesToList(state))))
        out <- plans_open(isolate(state$plans), held)
        state$plans <- out$plans
        state$guided_plan <- out$id
        state$current_plan <- out$id
        if (!is.null(out$message)) showNotification(out$message, duration = 15, type = "message")
      }
      report(NULL)
      return()
    }
    draft <- read_draft_record(path)
    if (!is.null(draft)) {
      restored <- restore_draft(draft, tree, forms)
      if (is.character(restored)) {
        report(restored)
        return()
      }
      cancel_job()
      updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
      state$calc <- NULL; state$long_spec <- NULL
      state$from_labs <- FALSE; state$labs_seed <- NULL
      for (name in names(restored)) state[[name]] <- restored[[name]]
      report(NULL)
      output$form_result <- renderUI(draft_opened_ui(draft$saved_at))
      return()
    }
    if (whole_study_spec_file(path)) {
      report(whole_study_spec_message)
      return()
    }
    # A study plan file opens as the plan; anything else as a project.
    text <- if (file.exists(path) && file.size(path) <= 5e6) paste(readLines(path, encoding = "UTF-8", warn = FALSE), collapse = "\n") else ""
    # So does a replication planner file (a replication plan with no
    # analysis yet, or one saved by the Labs planner).
    plan <- if (grepl("powerkit-study-plan|powerkit-replication-planner", text)) plan_from_text(tree, text)
    if (!is.null(plan)) {
      # Added beside the plans already here; never in place of one.
      out <- plans_open(isolate(state$plans), plan)
      state$plans <- out$plans
      state$current_plan <- out$id
      report(NULL)
      if (!is.null(out$message)) showNotification(out$message, duration = 15, type = "message")
      open_plans_page(out$id)
      return()
    }
    read <- engine_function("read_project")
    project <- if (is.null(read)) {
      "Opening a project needs powerkit's engine, which isn't installed where this prototype is running."
    } else {
      tryCatch(read(path), error = function(e) {
        if (inherits(e, "powerkit_error")) conditionMessage(e) else "This file couldn't be opened as a Powerkit project."
      })
    }
    restored <- if (is.character(project)) project else restore_from_project(project$route, tree, forms)
    if (is.character(restored)) {
      report(restored)
      return()
    }
    open_in_app(project, restored, from_browser)
  }
  observeEvent(input$open_project, {
    open_saved_file(input$open_project$datapath, function(problem) {
      output$open_project_message <- renderUI(if (!is.null(problem)) div(class = "alert alert-warning", role = "alert", problem))
    })
  })
  observeEvent(input$plans_open_file, {
    # A plan opens on this page; a project or draft on the plan tab. A
    # problem is shown here, where the file was chosen.
    open_saved_file(input$plans_open_file$datapath, function(problem) {
      output$plans_open_message <- renderUI(if (!is.null(problem)) div(class = "alert alert-warning", role = "alert", problem))
    })
  })
  observeEvent(input$pk_shared_link, {
    path <- shared_link_file(input$pk_shared_link$text)
    warn <- function(problem) if (!is.null(problem)) showNotification(problem, duration = NULL, type = "warning")
    if (is.null(path)) return(warn(shared_link_problem))
    on.exit(unlink(path))
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    open_saved_file(path, warn)
  })
  # "Copy a link": the text the matching save button downloads.
  observeEvent(input$share_link_request, {
    kind <- input$share_link_request$kind %||% ""
    out <- switch(kind,
      project = if (!calculation_matches_values(state$calc, current_form_values())) {
        list(problem = "Press \u201cCalculate\u201d again first: the answers have changed since this result.")
      } else tryCatch(list(text = engine_function("write_project")(state$calc$spec, state$calc$result, route = state$calc$route)),
        error = function(e) list(problem = "The link couldn't be made. Save the file instead.")),
      study_plan = {
        plan <- plan_get(isolate(state$plans_view))
        text <- if (!is.null(plan)) plan_to_text(plan) else ""
        if (nzchar(text) && nchar(text) <= 4e6) list(text = text) else if (nzchar(text)) list(problem = "This plan is too large for a link. Save it to your computer instead.")
        else list(problem = "Add an analysis to the plan first.")
      },
      guided_plan = {
        if (identical(state$screen, "g_sim")) save_whole_study_values()
        held <- guided_plan_now()
        if (is.null(held)) share_text_from_file(function(file) write_guided_plan(reactiveValuesToList(state), file)) else {
          text <- plan_to_text(held)
          if (nzchar(text) && nchar(text) <= 4e6) list(text = text) else if (nzchar(text)) list(problem = "This plan is too large for a link. Save it to your computer instead.")
          else list(problem = "The link couldn't be made. Save the file instead.")
        }
      },
      draft = share_text_from_file(function(file) write_draft(project_route(reactiveValuesToList(state), isolate(current_form_values())), file)),
      list(problem = "The link couldn't be made. Save the file instead."))
    session$sendCustomMessage("pk_share_link", out)
  })
  open_in_app <- function(project, restored, from_browser = FALSE) {
    cancel_job()
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
    state$from_labs <- FALSE; state$labs_seed <- NULL
    state$calc <- NULL
    state$long_spec <- NULL
    for (name in names(restored)) state[[name]] <- restored[[name]]
    # A file with the whole result shows it straight away, without running
    # it again (decided 31 October 2026); older files are run as before.
    calc <- saved_calc(project)
    if (is.null(calc)) {
      output$form_result <- renderUI(project_opened_ui(project))
      return()
    }
    calc$form_consistent <- project_form_matches_spec(project, forms)
    calc$from_browser <- from_browser
    state$calc <- calc
    ep_id <- state$endpoint
    output$form_result <- renderUI(tagList(
      project_opened_ui(project, shown = TRUE, from_browser = from_browser),
      result_panel_ui(tree, forms, ep_id, current_form_fields(), current_form_values(), calc)
    ))
  }
  observeEvent(input$rerun_saved, check_form())
  # The plan checker: the same file, read for a reviewer (nothing is run).
  read_project_file <- function(path) {
    if (!is.null(read_draft_record(path))) return("This is an unfinished draft, with no validated calculation to check. Open it as a draft to continue entering answers.")
    read <- engine_function("read_project")
    if (is.null(read)) return("Opening a project needs powerkit's engine, which isn't installed where this prototype is running.")
    tryCatch(read(path), error = function(e) {
      if (inherits(e, "powerkit_error")) conditionMessage(e) else "This file couldn't be opened as a Powerkit project."
    })
  }
  observeEvent(input$check_project, {
    project <- read_project_file(input$check_project$datapath)
    problem <- if (is.character(project)) project else restore_from_project(project$route, tree, forms)
    if (is.character(problem)) {
      output$check_project_message <- renderUI(div(class = "alert alert-warning", role = "alert", problem))
      return()
    }
    state$checked_project <- project
    state$screen <- "check"
  })
  observeEvent(input$form_copy, {
    text <- answers_text(tree, route_by_id(tree, state$route)$label, state$history, state$endpoint, current_form_fields(), current_form_values())
    output$form_copy_text <- renderUI(div(class = "form-field mt-2",
      textAreaInput("copy_text_box", "Your answers as text (select and copy if the button didn't)", value = text, rows = 8, width = "100%")))
    session$sendCustomMessage("copy_answers", text)
  })
  # Labs (experimental): pre-replication notes (R/labs.R). The notes live in
  # the browser tab; the server only reads them to build the download.
  labs_answers <- function() stats::setNames(lapply(labs_fields, function(f) input[[f$id]] %||% ""),
    vapply(labs_fields, `[[`, character(1), "id"))
  labs_sde_calc <- reactiveVal(NULL)
  labs_telescope_calc <- reactiveVal(NULL)
  observeEvent(input$labs_sde_run, {
    labs_sde_calc(NULL)
    labs_telescope_calc(NULL)
    if (!nzchar(input$labs_test %||% "")) {
      output$labs_sde_result <- renderUI(div(class = "form-problems", role = "alert", "Choose the original study's test first."))
      return()
    }
    calc <- labs_sde(forms, input$labs_test, input$labs_n, input$labs_power, input$labs_alpha,
      p1 = input$labs_p1, rows = input$labs_rows, cols = input$labs_cols)
    if (identical(calc$status, "problems") || identical(calc$status, "error")) {
      output$labs_sde_result <- renderUI(div(class = "form-problems", role = "alert",
        tags$ul(lapply(calc$problems %||% calc$message, tags$li))))
      return()
    }
    labs_sde_calc(calc)
    labs_telescope_calc(labs_telescopes(forms, input$labs_test, input$labs_n, input$labs_alpha))
    smallest <- trimws(input$labs_smallest %||% "")
    output$labs_sde_result <- renderUI(div(class = "result-panel mt-2", role = "status",
      p(tags$strong(labs_sde_sentence(tree, calc, input$labs_power))),
      if (!is.null(telescope <- labs_telescope_sentence(labs_telescope_calc()))) p(telescope),
      p(if (nzchar(smallest)) paste0("The smallest effect that matters, from step 2: \u201c", smallest, "\u201d")
        else "Step 2 has no smallest effect that matters yet; writing one there gives this number something to be compared with."),
      p(class = "small", labs_provenance(calc))))
  })

  # Labs: plan from a published result (R/labs.R). The engine converts and
  # gives the safeguard value; the app only shows them.
  published_server(input, output)
  study_variation_server(input, output, session)
  # Labs: the picture of power, from the engine's power_picture() and its
  # siblings for the other tests.
  picture <- reactive({
    alpha <- as.numeric(input$picture_alpha %||% "0.05")
    tryCatch(picture_for(function(id) input[[id]], alpha), error = function(e) NULL)
  })
  output$picture_plot <- renderPlot({
    req(picture())
    picture_plot(picture())
  }, res = 96, alt = reactive(picture_alt(picture())))
  output$picture_numbers <- renderUI(if (is.null(picture())) {
    p("The picture needs powerkit's engine.")
  } else tagList(if (!is.null(note <- picture_note(picture()))) p(class = "small picture-note", note), picture_numbers(picture())))
  # Labs: Bayesian planning, from the engine's bayes_planning().
  bayes_plan <- eventReactive(input$bayes_run, {
    num <- function(x, default) { v <- suppressWarnings(as.numeric(x)); if (length(v) != 1 || is.na(v)) default else v }
    # Nothing is filled in for the researcher (22 November 2026): say what
    # is still to choose, in the fields' words.
    sequential <- identical(input$bayes_design, "sequential")
    missing <- c(
      if (is.na(num(input$bayes_n, NA))) "the sample size",
      if (is.na(num(input$bayes_effect, NA))) "the effect you expect",
      if (is.na(num(input$bayes_effect_sd, NA))) "how unsure you are about it (0 if not at all)",
      if (is.na(num(input$bayes_threshold, NA))) "the evidence threshold",
      if (!sequential && is.na(num(input$bayes_target, NA))) "the chance of reaching it",
      if (sequential && is.na(num(input$bayes_threshold_null, NA))) "the threshold for stopping for no effect")
    if (length(missing)) return(list(problem = paste0("Still needed: ", paste(missing, collapse = ", "), ".")))
    if (sequential) {
      return(tryCatch(engine_function("bayes_sequential")(
        n_min = num(input$bayes_n_min, NA), n_max = num(input$bayes_n, NA), step = num(input$bayes_step, NA),
        type = input$bayes_type %||% "two.sample",
        effect = num(input$bayes_effect, NA), effect_sd = num(input$bayes_effect_sd, NA),
        prior_scale = num(input$bayes_scale, NA), threshold = num(input$bayes_threshold, 10),
        threshold_null = num(input$bayes_threshold_null, 10),
        alternative = input$bayes_alternative %||% "two.sided", nsim = 2000, seed = 1
      ), error = function(e) list(problem = bayes_problem(e))))
    }
    tryCatch(engine_function("bayes_planning")(
      n = num(input$bayes_n, NA), type = input$bayes_type %||% "two.sample",
      effect = num(input$bayes_effect, NA), effect_sd = num(input$bayes_effect_sd, NA),
      prior_scale = num(input$bayes_scale, NA), threshold = num(input$bayes_threshold, 10),
      alternative = input$bayes_alternative %||% "two.sided", target = num(input$bayes_target, NA)
    ), error = function(e) list(problem = bayes_problem(e)))
  })
  output$bayes_result <- renderUI({
    plan <- bayes_plan()
    if (!is.null(plan$problem)) return(div(class = "form-problems mt-2", role = "alert", p(plan$problem)))
    if (!is.null(plan$stops)) {
      return(div(class = "result-panel mt-2", role = "status",
        bayes_sequential_numbers(plan),
        h4(class = "h5", "When the studies stop"),
        plotOutput("bayes_stops_plot", height = "320px"),
        h4(class = "h5", "The two priors"),
        plotOutput("bayes_priors_plot", height = "300px")))
    }
    div(class = "result-panel mt-2", role = "status",
      bayes_numbers(plan),
      h4(class = "h5", "The two priors"),
      plotOutput("bayes_priors_plot", height = "300px"),
      h4(class = "h5", "As the sample size grows"),
      plotOutput("bayes_curves_plot", height = "320px"))
  })
  output$bayes_stops_plot <- renderPlot({
    req(is.null(bayes_plan()$problem), !is.null(bayes_plan()$stops))
    bayes_stops_plot(bayes_plan())
  }, res = 96, alt = "The share of simulated studies that have stopped by each sample size, if the belief is right and if there is no effect.")
  output$bayes_priors_plot <- renderPlot({
    req(is.null(bayes_plan()$problem))
    bayes_priors_plot(bayes_plan())
  }, res = 96, alt = "The analysis prior and the design prior, drawn over the true standardised effect.")
  output$bayes_curves_plot <- renderPlot({
    req(is.null(bayes_plan()$problem))
    bayes_curves_plot(bayes_plan())
  }, res = 96, alt = "The chance of evidence at the threshold for an effect, and for no effect, against the sample size.")
  # Labs map: the page of the analysis clicked on the map.
  output$map_page <- renderUI(map_page_ui(tree, input$map_endpoint))
  # "Plan this study" on the map opens that analysis's card on "Plan a
  # power analysis", as "I know my analysis" does.
  map_start_plan <- function(id) {
    cancel_job()
    state$history <- list(); state$node <- NULL; state$ctx <- list(); state$calc <- NULL
    state$endpoint <- id; state$came_from <- "known"; state$screen <- "card"
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
  }
  observeEvent(input$map_plan, {
    id <- input$map_plan
    req(is.character(id), length(id) == 1, !is.null(tree$endpoints[[id]]))
    if (plan_in_progress()) showModal(map_replace_modal()) else map_start_plan(id)
  })
  observeEvent(input$map_plan_confirm, { removeModal(); map_start_plan(input$map_plan) })
  output$labs_next <- renderUI(labs_next_ui(input$labs_outcome))
  plan_in_progress <- function() !identical(state$screen, "start") || length(state$history) > 0
  # From a result to Labs' teaching tools, set to the result's sample size,
  # effect and alpha (labs_learn_ui()). A slider is widened when the result
  # lies beyond it.
  picture_slider_max <- c(picture_n = 400, picture_d = 1.5, picture_n_paired = 200, picture_dz = 1.5,
    picture_n_r = 400, picture_r = 0.8, picture_n_2p = 600, picture_p1 = 0.95, picture_p2 = 0.95)
  observeEvent(input$learn_picture, {
    calc <- state$calc
    req(identical(calc$status, "ok"))
    pic <- labs_picture_settings(calc$spec, calc$result)
    req(pic)
    updateSelectInput(session, "picture_design", selected = pic$design)
    for (id in names(pic$sliders)) {
      value <- pic$sliders[[id]]
      updateSliderInput(session, id, value = value, max = max(picture_slider_max[[id]], if (value > 1) ceiling(value) else min(1, value)))
    }
    if (!is.null(pic$sides)) updateRadioButtons(session, "picture_sides", selected = pic$sides)
    if (pic$alpha %in% picture_alphas) updateRadioButtons(session, "picture_alpha", selected = pic$alpha)
    session$sendCustomMessage("labs_open", "picture")
    updateTabsetPanel(session, "tabs", selected = labs_tab_title)
  })
  observeEvent(input$learn_variation, {
    calc <- state$calc
    req(identical(calc$status, "ok"))
    v <- labs_variation_settings(calc$spec, calc$result)
    req(v)
    updateSliderInput(session, "variation_n", value = v$n)
    updateSliderInput(session, "variation_d", value = v$d, min = min(-1, floor(v$d)), max = max(1, ceiling(v$d)))
    if (!is.null(v$alpha)) updateSelectInput(session, "variation_alpha", selected = v$alpha)
    session$sendCustomMessage("labs_open", "variation")
    updateTabsetPanel(session, "tabs", selected = labs_tab_title)
  })
  # Bayes mode, from the start screen's switch (R/bayes-mode.R).
  observeEvent(input$bayes_mode, state$bayes_mode <- isTRUE(input$bayes_mode))
  # From the Bayes factor page (bayes_guide_ui()).
  observeEvent(input$go_labs_bayes, {
    session$sendCustomMessage("labs_open", "bayes")
    updateTabsetPanel(session, "tabs", selected = labs_tab_title)
  })
  # The safety net's way on (route_fit.R): the methods map in Labs.
  observeEvent(input$safety_open_map, {
    session$sendCustomMessage("labs_open", "map")
    updateTabsetPanel(session, "tabs", selected = labs_tab_title)
  })
  # Replication plans (R/study-plan-replication.R; queue item 23). A study plan
  # that holds the pre-replication notes and the planner's fields; its
  # workspace is drawn once on the Study plans page and filled from the
  # plan that is open.
  viewed_plan <- function() state$plans[[state$plans_view %||% ""]]
  output$plan_is_replication <- reactive(plan_is_replication(viewed_plan()))
  outputOptions(output, "plan_is_replication", suspendWhenHidden = FALSE)
  rep_server <- replication_server(input, output, session, notes = function() labs_answers(), notes_outcome = function() input$labs_outcome,
    analyses = function() { plan <- isolate(viewed_plan()); if (plan_is_replication(plan)) replication_analysis_lines(plan, tree, forms) },
    title = function() isolate(viewed_plan())$name)
  # Filling the fields from a plan; until they hold its values, nothing is
  # written back (so one plan's fields never go into another).
  rep_loaded <- reactiveVal(NULL)
  rep_conceptual_note <- reactiveVal(NULL)
  rep_fill <- function(plan) {
    rep_conceptual_note(NULL)
    values <- replication_values(plan$replication)
    for (id in names(values)) {
      v <- values[[id]]
      if (id %in% c("rep_design", "rep_tau", "rep_tau_r", "rep_scale", "labs_test", "rep_goal", "rep_anova_effect")) updateSelectInput(session, id, selected = v)
      else if (id %in% c("rep_threshold", "rep_se_from", "rep_analysis", "rep_original_prior", "rep_post_from", "rep_effect_type",
        "rep_published", "rep_purpose", "rep_prior", "rep_sided", "rep_anova_kind", "rep_f_from", "rep_assurance")) updateRadioButtons(session, id, selected = v)
      else if (identical(id, "rep_also")) updateCheckboxGroupInput(session, id, selected = replication_also_selected(v))
      else if (id %in% c("labs_outcome", "rep_keeps")) updateRadioButtons(session, id, selected = if (nzchar(v)) v else character(0))
      else updateTextInput(session, id, value = v)
    }
    rep_loaded(list(id = plan$id, values = values, synced = FALSE))
    rep_server$reset()
  }
  observeEvent(state$plans_view, {
    plan <- plan_get(state$plans_view)
    if (plan_is_replication(plan) && !identical(isolate(rep_loaded())$id, plan$id)) rep_fill(plan)
  }, ignoreNULL = FALSE)
  rep_inputs <- debounce(reactive(stats::setNames(lapply(replication_plan_field_ids, function(id) {
    v <- input[[id]]
    # No "Also report" ticked is a choice the plan keeps ("none"); a blank
    # would restore the starting tick.
    if (identical(id, "rep_also")) return(replication_also_value(v))
    if (is.null(v) || !length(v)) "" else paste(as.character(v), collapse = "\n")
  }), replication_plan_field_ids)), 600)
  observe({
    values <- rep_inputs()
    id <- isolate(state$plans_view) %||% ""
    plan <- plan_get(id)
    # Also run when a plan is filled in: a new plan's values may already be
    # on screen, so no field changes to say so.
    loaded <- rep_loaded()
    if (!plan_is_replication(plan) || is.null(loaded) || !identical(loaded$id, id)) return()
    if (!isTRUE(loaded$synced)) {
      same <- setdiff(names(values), "labs_outcome")
      if (!identical(values[same], loaded$values[same])) return()
      loaded$synced <- TRUE
      rep_loaded(loaded)
      # The choices the screen can't set before they are drawn keep the plan's.
      values["labs_outcome"] <- loaded$values["labs_outcome"]
    }
    updated <- plan_set_replication(plan, fields = values)
    if (!identical(updated$changed, plan$changed)) plans_put(updated)
  })
  output$rep_overview <- renderUI({
    plan <- viewed_plan()
    if (plan_is_replication(plan)) replication_overview_ui(replication_values(plan$replication), rep_server$answer())
  })
  output$rep_card_status <- renderUI({
    plan <- viewed_plan()
    if (plan_is_replication(plan)) replication_card_status_ui(tree, plan, forms)
  })
  new_replication <- function(endpoint = NULL) {
    plan <- new_replication_plan()
    if (!is.null(endpoint)) plan <- plan_set_replication(plan, fields = replication_fields_for_card(plan$replication$fields, forms, endpoint),
      endpoint = endpoint)
    plans_put(plan)
    plan
  }
  observeEvent(input$plans_new_replication, open_plans_page(new_replication()$id))
  observeEvent(input$rep_plan_new_labs, open_plans_page(new_replication()$id))
  # From the input screen's signpost: a replication plan for this card.
  observeEvent(input$rep_plan_new_signpost, {
    plan <- new_replication(if (!is.null(tree$endpoints[[state$endpoint %||% ""]])) state$endpoint)
    state$rep_plan <- plan$id
    open_plans_page(plan$id)
  })
  # From the workspace to the main route: the finder's replicate aim, or
  # the original's card, filling this plan.
  # The original's analysis is usually named in its paper, so the
  # searchable list of every analysis comes first and the design finder's
  # questions second (queue item 28); either keeps the replicate aim, so
  # the card chosen is kept in this plan.
  start_replication_route <- function(id, endpoint = NULL, via = "list") {
    plan <- plan_get(id)
    req(plan_is_replication(plan))
    cancel_job()
    state$rep_extension_plan <- NULL
    state$start <- list(aim = "replicate")
    state$rep_plan <- id; state$current_plan <- id
    state$history <- list(); state$node <- NULL; state$calc <- NULL
    state$ctx <- aim_context(tree, state$start)
    if (!is.null(endpoint)) {
      state$route <- "known"; state$skip_screening <- TRUE
      state$endpoint <- endpoint; state$came_from <- "known"; state$screen <- "card"
    } else if (identical(via, "list")) {
      state$route <- "known"; state$skip_screening <- TRUE
      state$screen <- "known"
    } else {
      state$route <- "choose"; state$skip_screening <- FALSE
      go_to(resolve_target(tree, start_node(tree), state$ctx, state$route))
    }
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
  }
  observeEvent(input$rep_pick_design, start_replication_route(isolate(state$plans_view)))
  observeEvent(input$rep_find_design, start_replication_route(isolate(state$plans_view), via = "finder"))
  observeEvent(input$rep_open_card, {
    plan <- plan_get(isolate(state$plans_view))
    req(plan_is_replication(plan), plan$replication$endpoint)
    start_replication_route(plan$id, plan$replication$endpoint)
  })
  observeEvent(input$rep_view_plan, open_plans_page(isolate(state$rep_plan)))
  # What the replication keeps (queue item 28). An extension: the list of
  # every analysis, as an ordinary analysis (not the original's), whose
  # "Add to plan" keeps it in this plan under its own heading.
  observeEvent(input$rep_add_extension, {
    plan <- plan_get(isolate(state$plans_view))
    req(plan_is_replication(plan))
    cancel_job()
    state$start <- list(); state$rep_plan <- NULL
    state$rep_extension_plan <- plan$id; state$current_plan <- plan$id
    state$history <- list(); state$node <- NULL; state$calc <- NULL; state$ctx <- list()
    state$route <- "known"; state$skip_screening <- TRUE; state$screen <- "known"
    updateTabsetPanel(session, "tabs", selected = "Plan a power analysis")
  })
  # A conceptual replication: the shrunk belief and more variation between
  # studies, set when the researcher asks (never on loading a plan).
  observeEvent(input$rep_use_conceptual, {
    req(identical(input$rep_keeps, "conceptual"))
    # Every field, not only the variation boxes: whether an ANOVA effect
    # has one degree of freedom depends on its levels and effect.
    before <- stats::setNames(lapply(replication_field_ids, function(id) input[[id]]), replication_field_ids)
    settings <- replication_conceptual_settings(before)
    if (!length(settings)) {
      rep_conceptual_note(list(settings = list(rep_design = before$rep_design),
        message = "Nothing was changed: this original is planned with BUCSS, which has no setting for a changed procedure. Choose the assurance under Goals, or plan from the smallest effect that would matter."))
      return()
    }
    if (!is.null(settings$rep_prior)) updateRadioButtons(session, "rep_prior", selected = settings$rep_prior)
    if (!is.null(settings$rep_tau)) updateSelectInput(session, "rep_tau", selected = settings$rep_tau)
    if (!is.null(settings$rep_tau_r)) updateSelectInput(session, "rep_tau_r", selected = settings$rep_tau_r)
    rep_conceptual_note(list(settings = c(list(rep_design = before$rep_design), settings),
      message = replication_conceptual_summary(before, settings)))
  })
  output$rep_conceptual_done <- renderUI({
    applied <- rep_conceptual_note()
    req(applied, identical(input$rep_keeps, "conceptual"))
    req(all(vapply(names(applied$settings), function(id) identical(input[[id]], applied$settings[[id]]), logical(1))))
    p(class = "small text-success", role = "status", applied$message)
  })
  # A new study: an ordinary study plan instead.
  observeEvent(input$rep_start_study_plan, {
    plan <- new_plan()
    plans_put(plan)
    state$current_plan <- plan$id
    open_plans_page(plan$id)
  })
  # The replicate aim's card is kept in a replication plan: the one it was
  # started from, or a new one.
  observeEvent(list(state$screen, state$endpoint), {
    if (!replicating(state$start) || !identical(state$screen, "card")) return()
    ep <- state$endpoint
    # Only a card that plans (one with an input screen) is the original's.
    req(!is.null(tree$endpoints[[ep %||% ""]]), !is.null(forms$forms[[ep]]))
    plan <- plan_get(isolate(state$rep_plan))
    if (!plan_is_replication(plan)) plan <- new_replication_plan()
    # The planner starts on the card's design and effect (forms.yaml's
    # replication_effects), until an original effect is entered.
    fields <- if (!identical(plan$replication$endpoint, ep)) replication_fields_for_card(plan$replication$fields, forms, ep)
    updated <- plan_set_replication(plan, fields = fields, endpoint = ep)
    if (!identical(updated, isolate(state$plans)[[updated$id]])) {
      plans_put(updated)
      if (identical(isolate(rep_loaded())$id, updated$id)) rep_fill(updated)
    }
    state$rep_plan <- updated$id; state$current_plan <- updated$id
  }, ignoreInit = TRUE)
  # The Feedback tab: from the header link, or from "Something doesn't fit?"
  # (which picks "confusing").
  observeEvent(input$go_feedback, {
    if (input$go_feedback %in% names(feedback_kinds)) updateRadioButtons(session, "fb_kind", selected = input$go_feedback)
    updateTabsetPanel(session, "tabs", selected = "Feedback")
  })
  # The Feedback tab's message: where the user is (if they agree), and the
  # values on the input screen.
  feedback_context_now <- reactive({
    if (!isTRUE(input$fb_include_path %||% TRUE)) return(character())
    on_screen <- state$screen %in% c("card", "form")
    feedback_context(tree, feedback_screen_label(state$screen),
      route_label = if (state$screen != "start") route_by_id(tree, state$route)$label,
      history = state$history, endpoint = if (on_screen) state$endpoint,
      values = if (state$screen == "form") tryCatch(current_form_values(), error = function(e) list()) else list(),
      updated = if (length(whats_new)) whats_new[[1]]$date)
  })
  output$fb_preview <- renderUI({
    kind <- input$fb_kind %||% "bug"
    message <- input$fb_message %||% ""
    feedback_preview_ui(feedback_subject(kind, message), feedback_text(kind, message, feedback_context_now()))
  })
  # Send: stored in the feedback database (send_feedback()), at most ten
  # messages per visit.
  feedback_sent <- 0L
  observeEvent(input$fb_send, {
    message <- trimws(input$fb_message %||% "")
    result <- if (nchar(message) < 3) {
      "empty"
    } else if (feedback_sent >= 10L) {
      "limit"
    } else {
      send_feedback(feedback_config(tree), input$fb_kind %||% "other", message,
        context = feedback_context_now(), contact = trimws(input$fb_contact %||% ""),
        meta = list(app_updated = if (length(whats_new)) whats_new[[1]]$date,
          browser = substr(session$request$HTTP_USER_AGENT %||% "", 1, 200)))
    }
    if (identical(result, "ok")) {
      feedback_sent <<- feedback_sent + 1L
      updateTextAreaInput(session, "fb_message", value = "")
      # A clear confirmation: the button says Sent until the message is
      # changed, and a panel says it arrived (the small line was missed).
      session$sendCustomMessage("fb_sent", feedback_result_message(result))
    } else {
      session$sendCustomMessage("fb_status", feedback_result_message(result))
    }
  })
  # The four steps, apart from the screen itself, so that showing a result
  # never redraws the form.
  output$progress <- renderUI({
    has_result <- if (identical(state$screen, "g_sim")) {
      !is.null(state$ws_calc) && identical(state$ws_calc$status, "ok")
    } else !is.null(state$calc) && identical(state$calc$status, "ok")
    # The start screen introduces powerkit instead: the steps begin with
    # the first choice.
    if (identical(state$screen, "start")) return(NULL)
    progress_ui(screen_step(state$screen, has_result))
  })
  # Browser history (nav_js, R/ui.R): an entry for each screen or tab change,
  # and Back or Forward restores the app as it was at that entry.
  nav <- new.env()
  nav$snaps <- list(); nav$pos <- 0L
  nav_restore <- reactiveVal(NULL)
  nav_snapshot <- function() {
    snap <- lapply(nav_fields, function(f) state[[f]])
    names(snap) <- nav_fields
    snap$tab <- input$tabs
    snap$labs_tool <- input$labs_tool %||% ""
    snap
  }
  observe({
    req(input$tabs)
    key <- nav_key(state$screen, state$node, state$endpoint, length(state$history), input$tabs, input$labs_tool, state$plans_view)
    restoring <- nav_restore()
    if (!is.null(restoring)) {
      # Tab and tool updates travel back from the browser asynchronously.
      # Do not record their intermediate states as new history entries.
      if (identical(input$tabs, restoring$tab) &&
          (!identical(input$tabs, labs_tab_title) || identical(input$labs_tool %||% "", restoring$tool))) {
        nav_restore(NULL)
      }
      return()
    }
    isolate({
      if (nav$pos > 0 && identical(nav$snaps[[nav$pos]]$key, key)) return()
      # Leaving an input screen: keep what was typed with its entry.
      if (nav$pos > 0 && identical(nav$snaps[[nav$pos]]$screen, "form")) {
        typed <- tryCatch(current_form_values(), error = function(e) NULL)
        if (length(typed)) nav$snaps[[nav$pos]]$form_values <- typed
      }
      # A new step after going back drops the steps that were ahead.
      if (nav$pos < length(nav$snaps)) nav$snaps <- nav$snaps[seq_len(nav$pos)]
      snap <- nav_snapshot(); snap$key <- key
      push <- function(snap, tool) {
        nav$snaps[[nav$pos + 1L]] <- snap
        nav$pos <- nav$pos + 1L
        session$sendCustomMessage("pk_nav", list(pos = nav$pos, replace = nav$pos == 1L,
          page = page_slug(input$tabs), tool = tool, card = card_in_address(snap$screen, snap$endpoint, snap$tab)))
      }
      tool <- if (identical(input$tabs, labs_tab_title)) input$labs_tool %||% "" else ""
      # A tool opened straight after the Labs tab (both changes arriving
      # together) still gets the Labs menu as its own entry, so Back
      # returns to the menu rather than leaving Labs.
      if (nzchar(tool) && nav$pos > 0 && !identical(nav$snaps[[nav$pos]]$tab, labs_tab_title)) {
        menu <- snap; menu$labs_tool <- ""
        menu$key <- nav_key(state$screen, state$node, state$endpoint, length(state$history), input$tabs, "")
        push(menu, "")
      }
      push(snap, tool)
    })
  })
  observeEvent(input$pk_nav_to, {
    to <- as.integer(input$pk_nav_to)
    if (is.na(to) || to < 1L || to > length(nav$snaps) || to == nav$pos) return()
    # Keep what was typed on an input screen, for coming forward again.
    if (identical(state$screen, "form")) nav$snaps[[nav$pos]]$form_values <- current_form_values()
    cancel_job()
    snap <- nav$snaps[[to]]
    nav$pos <- to
    nav_restore(list(tab = snap$tab, tool = snap$labs_tool %||% ""))
    for (f in nav_fields) state[[f]] <- snap[[f]]
    state$calc <- NULL; state$long_spec <- NULL
    session$sendCustomMessage("labs_open", snap$labs_tool %||% "")
    if (!identical(input$tabs, snap$tab) && !is.null(snap$tab)) updateTabsetPanel(session, "tabs", selected = snap$tab)
  })
  output$screen <- renderUI({
    tagList(route_marker_ui(state$route, state$screen), switch(
      state$screen,
      aim = aim_ui(tree),
      start = start_ui(tree, isolate(state$start),
        saved_projects = div(class = "saved-projects-grid", open_project_ui(), check_project_ui())),
      check = plan_check_ui(tree, forms, state$checked_project),
      known = known_ui(tree, state$history, if (isTRUE(state$skip_screening)) NULL else state$ctx, state$bayes_mode,
        note = if (replicating(state$start)) replication_known_note(plan_get(state$rep_plan))
          else if (!is.null(state$rep_extension_plan)) replication_extension_note(plan_get(state$rep_extension_plan))),
      node = node_ui(tree, state$node, state$history, state$ctx, state$route, isolate(state$bayes_mode)),
      card = tagList(
        screen_nav_ui(),
        if (isTRUE(state$from_labs)) labs_return_ui(),
        trail_ui(state$history, tree),
        if (identical(state$route, "guided") && !is.null(single <- guided_single_note(tree, state$ctx, state$start)))
          div(class = "status status-soon guided-single-note", single),
        route_fit_ui(tree, state$endpoint, state$ctx),
        bayes_mode_card_note(tree, state$endpoint, state$bayes_mode),
        version_card_note(state$preset_version, state$endpoint),
        if (replicating(state$start)) replication_card_note(forms, state$endpoint, plan_get(state$rep_plan))
        else if (!is.null(state$rep_extension_plan)) replication_extension_note(plan_get(state$rep_extension_plan), card = TRUE),
        card_ui(tree, state$endpoint, history = state$history,
          fits = !length(route_fit_messages(tree, state$endpoint, state$ctx))),
        card_nav_ui(forms, state$endpoint),
        mismatch_ui("mismatch-path", path_text(tree, route_by_id(tree, state$route)$label, state$history, state$endpoint))
      ),
      form = tagList(
        if (isTRUE(state$from_labs)) labs_return_ui(on_form = TRUE, carried = !is.null(state$labs_seed)),
        # Already in a replication plan: the signpost offering one is hidden.
        if (replicating(state$start)) tags$style(".labs-signpost { display: none; }"),
        if (!replicating(state$start) && !is.null(target <- plan_get(state$plan_more_target))) plan_settings_note(target),
        form_ui(tree, forms, state$endpoint, if (replicating(state$start)) replication_effect_labels(current_form_groups()) else current_form_groups(),
          isolate(state$form_values), state$history,
          from_plan = identical(state$came_from, "plan"),
          carried = if (identical(state$came_from, "plan")) carried_note_ui(tree, state$plan_filled)
            else if (length(state$finder_filled)) uiOutput("finder_filled_note"))),
      g_vars = guided_variables_ui(tree, state$answers, state$ctx, state$history),
      g_analyses = guided_analyses_ui(tree, routed_answers(), state$ticked, state$primary, state$asks, isolate(state$rule)),
      g_plan = tagList(
        whole_study_bayes_note(state$bayes_mode),
        if (!is.null(state$plan_opened)) guided_plan_opened_ui(state$plan_opened),
        guided_plan_ui(tree, routed_answers(), state$ticked, state$primary, state$asks, state$rule,
          history = state$history, route_label = route_by_id(tree, state$route)$label, raw_answers = state$answers, forms = forms,
          results = state$plan_results, shared = state$plan_shared),
        {
          held <- state$plans[[state$guided_plan %||% ""]]
          guided_plan_save_ui(length(held$entries), held$name)
        }),
      g_sim = tagList(whole_study_bayes_note(isolate(state$bayes_mode)), {
        ws <- whole_study_screen()
        if (!isTRUE(ws$plan$ok) || is.null(ws$params)) {
          tagList(screen_nav_ui("guided:plan", "Back to your plan"), h2("Simulate the whole study"),
            if (!isTRUE(ws$plan$ok)) whole_study_entry_ui(ws$plan)
            else p("The simulation needs powerkit's engine, which isn't installed where this prototype is running."))
        } else if (isTRUE(ws$plan$experiment)) {
          isolate(whole_study_experiment_ui(forms, ws$plan, ws$labels,
            whole_study_start_n(state$plan_results, state$primary), state$rule %||% "each",
            values = whole_study_with_plan_method(state$ws_values, state$plan_values),
            alpha = whole_study_plan_alpha(state$plan_values)))
        } else {
          isolate(whole_study_ui(forms, ws$plan, ws$params, ws$labels, whole_study_prefill(state$plan_shared, ws$plan, state$plan_values),
            whole_study_start_n(state$plan_results, state$primary), state$rule %||% "each",
            values = whole_study_with_plan_method(state$ws_values, state$plan_values), path = state$ws_values$path))
        }
      })
    ))
  })
  # The Word and Markdown downloads sit in a closed format menu
  # (document_menu()). Shiny leaves a hidden output's link empty until it
  # sees it shown, and opening a menu isn't such a moment, so these links
  # are kept ready while hidden.
  for (id in document_menu_downloads) outputOptions(output, id, suspendWhenHidden = FALSE)
}

shinyApp(ui, server)
