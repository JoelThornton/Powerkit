# powerkit 0.84.0

* Whole-study simulation takes a fourth claim, `"related"`: every main
  result a separate claim, with the main analyses corrected as a group
  (each main test at alpha divided by the number of main analyses, as
  under `"any"`). The sample size search aims at the weakest main
  analysis's power, as under `"each"`. `whole-study.schema.json` accepts
  it.
* App: the input screen's claim question has no starting answer, so the
  researcher says whether the conclusion rests on one test or several.
  Saved records without a claim open as one test (`legacy_claim_values()`).
* App: a corrected claim ("related" or "any") can name its correction
  method: Holm (marked recommended for confirmatory tests), Bonferroni,
  Holm-Šidák, Šidák, Hochberg or Benjamini and Hochberg's false discovery
  rate (marked recommended for exploratory tests); left blank, it is
  planned at Bonferroni's level and the write-up says so. Each test is planned at the strictest
  level the method gives one test (alpha / k, or Šidák's
  1 - (1 - alpha)^(1/k) for the two Šidák methods), so the power shown is a
  lower bound under the stepwise methods; the result note, the write-up
  and a comment in the exported R script say so. Records without a method
  were planned with Bonferroni's.
* App: the significance level's prompt and the study plan's settings no
  longer suggest entering a level already divided by the number of tests;
  a result note and the plan checker flag a level that looks already
  divided, and the result explains that adjusted p-values (as from R's
  `p.adjust()`) are compared with the unadjusted level.
* App: factorial ANOVA screens explain that the ANOVA reports several F
  tests; pairwise comparison screens say their adjustment already covers
  the pairs.
* New `corrected_power()`: the power or sample size of a group of
  corrected tests under the correction's own procedure (Holm's, Hochberg's
  as a bound from Holm's, Benjamini and Hochberg's, or Bonferroni's), for
  several outcomes of one randomised comparison (independent t-test,
  cluster-randomised or multisite trial), with PUMP's `pump_power()` and
  `pump_sample()`; it takes the number of tests with a real effect and
  the correlation between the tests, and reports Bonferroni's number from
  the same simulation. `pump_design_args()` is shared with `joint_power()`.
  Checked against an independent simulation with `p.adjust()`.
* Whole-study simulation takes `claim_method` under the claims
  `"related"` and `"any"`: Holm's, Hochberg's and the false discovery rate
  are applied by `p.adjust()` to the main analyses' p-values in each
  simulated study when every main analysis has one (regressions,
  moderation and F tests); with an indirect effect among them each is
  tested at alpha / k (a lower bound). Results carry `correction`.
* App: under a card's result, a corrected claim with a stepwise method on
  a two-group, cluster-randomised or multisite card offers the method's
  own sample size (`R/corrected-method.R`); the whole-study screen asks
  for the method under a corrected claim and says how the main analyses
  were corrected.
* refs.bib: Benjamini and Hochberg (1995), for what the false discovery
  rate controls; Hochberg (1988), for the step-up procedure rejecting
  whatever Holm's does.

# powerkit 0.83.3

* App: a field's input guide (example, where to look, if unknown) is now a
  plain block inside the field's info panel, not a second closed
  `<details>` fold within it; with explanations on, the info button had
  opened only that closed fold. `test-forms.R` checks that no input
  screen's info panel holds a fold.
* App: a names box lays out one row per factor with its levels, and one
  row for the names of single variables (`names_rows_ui()`), in place of
  a two-column grid that the fields filled in turn.
* App: the input screen's sources and alternatives panel
  (`scenario_library_ui()`) is split into "Where a number comes from" and
  "Compare other plausible values", with plain labels for how a value is
  known, notes and saved sets listed as they are added, and plainer
  messages. The stored record is unchanged.

# powerkit 0.83.2

* The multiple regression card's method description for measured
  predictors reads as a phrase ("the F test with measured predictors, its
  fixed-predictor power averaged over normally distributed predictors as
  in Shieh, 2007"), so the write-up can quote it whole.

# powerkit 0.83.1

* `export_citations()` no longer shows a "[Placeholder: ...]" note to the
  maintainer where refs.bib has no method paper or powerkit paper: the
  text export tells the researcher to cite the package (or, for a formula
  powerkit computes with base R, that the R script names its source), and
  the BibTeX export keeps the missing key in a comment.
* Exported scripts for formulas powerkit computes with base R's
  distributions credit the formula's source beside R, rather than saying
  base R did the calculation.

* Exported scripts for analyses computed with base R's stats package now
  say `citation("stats")`, a call that runs, instead of quoting the
  package's description as its name.

# powerkit 0.83.0

* Precision planning for a screening or diagnostic measure (new card E79,
  reached from the aim question): two templates of the precision design.
  `sensitivity_specificity` plans the confidence intervals for a
  sensitivity and a specificity with presize's `prec_sens()` and
  `prec_spec()` (Wilson's interval by default; Agresti-Coull, exact or
  Wald), dividing each group's number by the prevalence (or one minus it),
  as Machin, Campbell, Tan and Tan (2009, Equation 13.16) do;
  `target_test > estimate` plans for both (the larger total), or one. The
  result reports both intervals at the total and, for a width goal, the
  binomial chance that fewer people than needed turn out to be in each
  group (about half, at the expected-count total). `auc` plans the AUC's
  interval with presize's `prec_auc()` (Hanley and McNeil, 1982) or, as an
  option, Obuchowski and McClish's (1997) binormal standard error as Machin
  et al. give it (Equations 13.19 and 13.20), written in the engine and
  checked against pROC's internal `var_theta_obuchowski()`; the book's
  Example 13.5 gives 410, as its software SSS does. The AUC can be given
  directly or as a sensitivity and specificity at one cut-off (the
  binormal curve with equal SDs through that point). Both methods' sizes
  differ (conventions.md, Known difference 18). New
  `backend-diagnostic-precision.R`, example specs
  `precision_sensitivity_specificity.json` and `precision_auc.json`, tests
  in `test-backend-diagnostic-precision.R` and the validation file
  `test-validation-diagnostic-precision.R` (in the precision chunk). Three
  references added to refs.bib (Machin et al., 2009; Obuchowski and
  McClish, 1997; Hanley and McNeil, 1982, whose volume presize's help
  prints as 148 rather than 143).
* The app's precision result screen moved from `results.R` to
  `results-precision.R`, and shows known differences beside departures.
* Testing a screening measure's sensitivity or specificity (new card
  E80): `target_test > accuracy` ("sensitivity" or "specificity") and
  `population > prevalence` on the basic_test templates `one_proportion`,
  `two_proportions` and `mcnemar`. The test is the template's own, on the
  people with (or without) the condition; the result's new `screening`
  record gives the number to recruit (each group's number divided by its
  share of recruits, rounded up: Machin et al., 2009, Equation 13.16) and
  each group's binomial chance of falling short. `sample_structure()`
  counts "participants with the condition" (or without), exported scripts
  reproduce the number to recruit, and saved results keep the record. New
  `R/screening.R`, tests in `test-screening.R` and the validation file
  `test-validation-screening-tests.R` (in the basic chunk). Attrition with
  a prevalence, and either field without the other, are refused in plain
  words.

# powerkit 0.82.3

* Engine: the log-rank test (`survival`, `log_rank`) can be given by group
  1's proportion with the event and the hazard ratio of group 2 against
  group 1 (`population > from_hazard_ratio`), as trials report it.
  `validate_spec()` works out group 2's proportion under proportional
  hazards, 1 - (1 - p1)^HR (Machin, Campbell, Tan and Tan, 2009, Equation
  8.4, added to refs.bib; the relation Hmisc's `cpower()` itself assumes),
  checked against their Example 8.2. The result's new
  `hazard_ratio_conversion` records it, the citations cite the book, the
  exported script says how group 2's proportion was found, and
  `implied_effect_size()` returns it (`survival-hazard-ratio.R`,
  `test-log-rank-hazard-ratio.R`).
* App: the two-group survival screen asks how the difference between the
  groups is given, with nothing chosen: each group's proportion with the
  event, or group 1's proportion and the hazard ratio (not for the
  smallest detectable effect). The result and the write-up show group 2's
  proportion. An analysis saved earlier opens on the two proportions
  (`test-survival-hazard-ratio.R`).

# powerkit 0.82.2

* Engine: the variance tests (`one_variance`, `two_variances`,
  `paired_variances`) take the SDs as researchers know them
  (`population > from_sds`: `sd` and `sd0`, or `sd1` and `sd2`).
  `validate_spec()` squares them into the variance fields the backends
  read, so every tool that reads the spec agrees; `implied_effect_size()`
  returns the variances and their ratio, and the exported scripts name the
  SDs they square (`variance-sds.R`, `test-variance-sds.R`).
* App: the one-variance, two-variance and paired-variance screens ask for
  SDs instead of variances, and the result and write-up show the
  variances they give. An analysis saved earlier opens with its variances
  as SDs (`test-variance-sds.R`).

# powerkit 0.82.1

* Engine: moderation with a yes/no X or W (`regression_interaction`,
  `two_way`) can be given by the interaction's R-squared change
  (`population > metric = "r2_change"`), which was refused before. The
  fixed-model F test of the product term (pwrss's `power.f.regression()`,
  Known difference 7) treats the predictors as given, so its power
  depends on the R-squared values and N only: a yes/no X gives the same
  power as a score for the same R-squared change. Reliabilities still need
  the correlations (`test-interaction-r2-binary.R`).
* App: the moderation screen with a yes/no variable asks how the
  interaction's size is given, with nothing chosen: the R-squared it adds
  (with the main effects' R-squared), or the correlations. An analysis
  saved earlier opens on the correlations (`test-moderation-r2-binary.R`).

* Engine: a three-way regression interaction (`regression_interaction`,
  `three_way`) can be given by the R-squared the product XWZ adds
  (`population > metric = "r2_change"`, with `r2_change` and `r2_main`),
  as regression output reports it. Power then comes from pwrss's
  `power.f.regression()`, the F test of the product in a model with seven
  terms, as the two-way route takes it; it gives slightly more power than
  InteractionPoweR's formula for the same R-squared values (Known
  difference 7: 91.2% against 90.6% at N = 853 in the recorded example).
  Reliabilities still need the correlations. Sensitivity searches the
  R-squared change, and the exported script makes the same call
  (`test-interaction-r2-three-way.R`).
* App: the three-way interaction screen asks how the interaction's size
  is given, with nothing chosen: the R-squared it adds (with the
  R-squared without it), or the correlations and the three-way
  coefficient. Known difference 17's wording now fits both formulas. An
  analysis saved earlier opens on the correlations (`test-three-way-r2.R`).

# powerkit 0.82.0

* Engine: four more estimates for precision planning (design
  `precision`). `risk_difference`: the difference between two groups'
  proportions, presize's `prec_riskdiff()` (Newcombe's hybrid score
  interval by default, presize's own default; Miettinen-Nurminen,
  Agresti-Caffo and Wald on request), two equal groups. `mean` and
  `paired_mean_difference`: a mean, or the mean of paired differences, in
  the outcome's own units, presize's `prec_mean()` (the t interval).
  `kappa`: kappaSize's `CIBinary()`, `CI3Cats()`, `CI4Cats()` and
  `CI5Cats()` for an interval from kappa - width / 2 to kappa + width / 2
  (two to five categories, two to six raters); at a given n, the
  narrowest such width for which kappaSize needs no more than n
  (`precision_kappa_width()`). Not presize's `prec_kappa()`, which passes
  kappaSize twice the alpha asked for (docs/upstream-questions.md).
  Example specs, unit tests, exported scripts and simulation checks in
  `test-validation-precision.R` (Newcombe's interval, the t interval and
  the spread of simulated Fleiss kappas), with published-example
  placeholders. Machin, Campbell, Tan and Tan (2009), Examples 10.5, 10.9,
  10.10 and 14.4, give 388 per group, 158 (their software; 160 here, by
  the t interval), 24 and 1,516 (1,547 here, kappaSize's
  goodness-of-fit approach).
* App: the confidence interval card (E46) offers the four estimates, with
  their inputs, interval choice and wording on the result.

# powerkit 0.81.51

* Engine: when a design's smallest sample size (`minimum_n()`: for
  example 10 for the reliability tests and survival, 20 for dyadic and
  IRT designs) already gives at least the target power, the required n is
  that minimum, not the smallest n that reaches the target. `run_spec()`
  now says so with `n_required$at_minimum = TRUE` (`at_design_minimum()`
  in `search_n.R`, for the exact and the simulated searches). Found by
  comparing the ICC test with Machin, Campbell, Tan and Tan (2009),
  Table 14.6, where 42 cells need 3 to 9 subjects and powerkit gave 10.
* App: the result's power sentence, the methods paragraph and the ethics
  and funding text no longer call such an N "the smallest number giving at
  least the target power"; they say it is the smallest sample powerkit
  plans for the design, and that a smaller study might also reach the
  target (`design_minimum_note()`).

* Engine: simple, parallel and serial mediation (`process_4`, `process_6`)
  can take a correlation table of X, the mediators and Y
  (`population > correlations`, keyed 'A<->B') in place of standardised
  paths, as papers report them. `validate_spec()` works out the paths, each
  variable's standardised regression coefficients on those before it in
  the model, with psych's `lmCor()`, and for parallel mediators the
  residual correlations, their partial correlations given X, with
  `partial.r()`. A table that is incomplete or can't hold in one set of
  people is refused in plain words. The result's new
  `paths_from_correlations` records the paths, psych is cited for them,
  and `implied_effect_size()` returns them with the indirect effects
  (`mediation-correlations.R`, `test-mediation-correlations.R`).
* App: the simple, parallel and serial mediation screens ask how the
  effects are given, with nothing chosen: standardised paths, or a table
  of correlations between X, the mediators and Y (not for the smallest
  detectable effect). The input screen, the result and the write-up show
  the paths worked out. An analysis saved earlier opens on the paths
  (`test-mediation-table.R`).

# powerkit 0.81.50

* Engine: a McNemar spec can give the effect as each condition's share of
  yes and the correlation (phi) between the two conditions' answers
  (`population > marginal`, with `p_first`, `p_second` and `r`), as
  studies usually report it. `validate_spec()` works out the discordant
  shares from these with pwrss's `joint.probs.2x2()` (Zhang, Cao & Ahn,
  2017, in its help), and a correlation the two shares can't have is
  refused in plain words. `implied_effect_size()` returns the discordant
  shares for the input screen, and the exported script shows the call
  (`mcnemar-marginal.R`, `test-mcnemar-marginal.R`).
* App: McNemar's screen asks how the proportions are given, with nothing
  chosen: the shares who say yes in one condition only, or each
  condition's share of yes and how related the answers are (not for the
  smallest detectable effect). The result and the write-up give the
  discordant shares worked out. An analysis saved earlier opens on the
  discordant shares (`test-mcnemar-shares.R`).

# powerkit 0.81.49

* App: an unfinished draft of a mediation screen that offers only two
  mediators, saved before the screen stopped asking for the number of
  mediators, opened with "This draft cannot be reopened". `restore_draft()`
  now drops an answer to a question listed in `retired_draft_fields` that
  the screen no longer asks; any other unknown answer still refuses the
  draft (`drafts.R`, `test-drafts.R`).

# powerkit 0.81.48

* Engine: a design spec for an ANOVA without covariates whose effect is
  one earlier study's F (`effect_justification > conversion` from "F",
  with both dfs) can ask for `effect_justification > bias_correction`
  (the earlier study's total `n`, and whether it was `published` because
  it was significant). With the goal `sample_size`, the result's new
  `bias_correction` is BUCSS's sample sizes at 50% and 80% assurance,
  corrected for publication bias and uncertainty (Anderson, Kelley &
  Maxwell, 2017), through `replication_bucss()`; the plan's own result
  still uses the F as published. Refused in plain words for an ANCOVA or
  an F whose df doesn't match the design (`bias-correction.R`,
  test-bias-correction.R).
* Engine: safeguard power now also covers an ANOVA or ANCOVA given by one
  earlier study's F: the plan uses the lower end of the two-sided
  interval around its partial eta-squared, from effectsize's
  `F_to_eta2()` (new `safeguard_eta_squared()`; test-safeguard-anova.R).
* App: on the ANOVA and ANCOVA screens, an effect from one earlier
  study's F asks how to plan from it, with nothing chosen: BUCSS's
  correction (first, for a sample size, not on the ANCOVAs), safeguard
  power, or the F as published; the result and the write-up say which
  (`bias_correction_fields()`, `bias_correction_sentence()`;
  test-bias-correction-screen.R).

# powerkit 0.81.47

* App: the questions that choose how the effect is given
  (`effect_units`, `chisq_metric`, `interaction_metric`, `x_effects`,
  `r2_given`, `manova_metric`) have no default and are required, as the
  ANOVAs' route question already was; the boxes for each way in appear
  once it is chosen (`is:` the choice rather than `is_not:` the other).
  The browser tests and test examples choose the way in they were written
  for. test-route-start.R.

# powerkit 0.81.46

* `convert_effect()` takes one regression coefficient's t statistic
  (with its error df) or partial r into its partial R-squared
  (`single_coefficient`, effectsize's `t_to_r()`), and group 2's
  proportion, with group 1's, into a yes/no predictor's odds ratio in
  logistic regression (`single_predictor`, `from = "p2"`). The schema's
  conversion `from` takes `"p2"`.
* App: E24's one-coefficient question offers the t with its df and the
  partial correlation; E27 offers the two groups' proportions for a
  yes/no predictor; E63's and E67's SD boxes give the worked example E33
  gives; E19 and E20 say why they need the means. test-other-ways-in.R.

# powerkit 0.81.45

* `implied_effect_size()` also gives the quantities other screens' numbers
  imply, as `kind = "derived"` items: mediation's indirect effects (the
  product of the standardised paths on each route, and their total), two
  proportions' odds ratio, difference and Cohen's h, a table's Cohen's w,
  a one-factor MANOVA's Pillai's V, a cluster trial's design effect and a
  2 x 2 logistic table's interaction odds ratio, each from the function
  the engine already uses for it. test-implied-effect.R checks each
  against its definition.
* App: those screens show them as the numbers are typed ("From these
  numbers: ..."). test-implied-derived.R.

# powerkit 0.81.44

* App: the 2 x 2 screens' cell boxes take the level names typed above
  (`with_level_names()`, `named_label()`, `named_labels_js`), on screen
  and in the write-up; the three-way interaction's Z is labelled the
  second moderator; the Bayes ANOVAs' averaging help explains the
  averaging on every screen; two help lines describe the number their box
  asks for; the ANCOVA card describes its covariate box; a mediator count
  with one choice isn't asked; and menus name a package, not its
  functions, unless the function is the analysis setting to match.
  test-input-wording.R.

# powerkit 0.81.43

* The spec's `effect_justification` takes `other_sources`: where the
  values other than the effect (SDs, correlations, baseline rates) come
  from, when that differs from the effect's source.
* App: the justification box reads "Where these numbers come from" and
  "Why these numbers?" on every screen, with an optional "Where the other
  numbers come from" on screens that take such values. The write-up's
  effect sentence names the effect tested and, in a sentence of its own,
  the other values assumed and their source; counts that describe the
  design (items, raters) are left out (`effect_role()` in R/forms.R,
  `writeup_effect(roles = )`). The conversion help mentions safeguard
  power only where the screen offers it. test-effect-sentence.R.

# powerkit 0.81.42

* Plain-language descriptions and the exported R script no longer name
  another power-analysis program: the variance tests' and the MANOVA's
  descriptions, two spec-check messages about partial eta-squared, and
  the script's argument comments ("as in G*Power" and the like). A
  formula's published source (a manual's section) is still cited.
* App: another program is named only where it helps a researcher find a
  number in their own output or match a setting in their analysis
  software (docs/decisions.md, 28 November 2026). Write-ups state each
  departure and known difference by its method (forms.yaml
  `departures_methods`, `departures_methods_for()`; reworded
  `known_differences_methods`); the results screen's departures and known
  differences, the input screens and the cards no longer name another
  power-analysis program. test-writeup-software.R guards all of these.

# powerkit 0.81.41

* New `implied_effect_size()`: the standardised effect that an input
  screen's means and SD give, without running power. Cohen's d or d_z for
  the t-tests in the measure's own units (the engine's own conversion);
  Cohen's f and partial eta-squared of the tested effect for the ANOVAs
  (Superpower's `ANOVA_exact()` on its exact data set at 1,000 per group,
  within 0.1% of the population values; checked against pwrss's
  `means.to.etasq()` and the definition of f) and the ANCOVAs (Shieh's
  adjusted effect, as for fixed covariates); and Cohen's f for an ANOVA
  given by partial eta-squared (effectsize's `eta2_to_f()`). It returns
  `NULL` for incomplete inputs rather than an error.
* App: on the ANOVA and ANCOVA screens, "How you'll give the effect"
  (the `metric` field, once "Units of the means") opens the effect section
  in a box of its own, offering expected means with an SD or an effect
  size from earlier work, with nothing preselected (`split_route_question()`
  in R/forms.R). The screens that take means and an SD, the t-tests'
  own-units route included, show the effect size those numbers give as
  they are typed (`output$implied_effect`, `implied_effect_text()`), and
  the source question reads "Source of the numbers above". The choices and
  help on this route no longer name another program.

# powerkit 0.81.40

* App: the test-version box's terms link reads "How these tests differ",
  and twenty new glossary terms (tree.yaml, docs/glossary.md, sourced in
  docs/card-sources.md from each package's help) define the tests the
  boxes offer; a box's terms follow the order its heading names them.
* App: the planning-goal note ("What each goal gives you") lists the goals
  the screen offers (`goal_meanings_ui()`) and opens from one control,
  with no fold inside it.
* App: "Still needed" marks every empty needed answer (`needs-answer`),
  and each mark clears when that answer is given.
* App: the direction question lists two-sided first, marked as the usual
  one, still with nothing chosen.
* App: the published-or-missing-numbers help moves from the top of the
  input screen to the end of the effect section, and the reported t or F
  paste box sits under the conversion question once t or F is chosen.

# powerkit 0.81.39

* The PROCESS-style OLS percentile bootstrap for mediation has a power
  check independent of power4mome: simple mediation simulated in base R
  and analysed by OLS with a casewise percentile bootstrap written out
  (`independent_mediation_bootstrap_power()`, chunk `process_bootstrap`).
  The validation log's table of independent checks now covers every card
  that runs, which finishes the audit in docs/next.md item 24.

# powerkit 0.81.38

* The factorial ANOVA cards beyond 2 x 2 (two factors between or within
  participants, and three factors) have validation checks independent of
  Superpower: studies drawn from the cell means, SD and correlation and
  analysed by `aov()`, with an Error() stratum per participant for within
  factors (`independent_factorial_power()` in
  helper-independent-simulation.R; chunk `anova`). Every effect agrees.
  The validation log now records the independent checks the survival,
  meta-analysis, reliability, trend and MANOVA cards already had.

# powerkit 0.81.37

* Multiple regression's Bayes factors (`multiple_regression`, method
  `bayes_factor`) take `target_test > predictor_model` too, measured
  ("random") by default (Departure 39). R-squared against 0 stays exact:
  the chance of an F past the one where BF10 reaches the threshold,
  averaged over the chi-square distribution of its noncentrality
  (`regression_measured_tail()`). The R-squared increase and one
  coefficient draw each simulated study's two noncentralities before its
  sums of squares (`regression_measured_draw()`), checked against `lm()`
  on new normal predictors. The exported scripts follow the setting,
  Shieh (2007) is cited beside BayesFactor's method paper, and the
  validation chunks `bayes` and `bayes_r2change` add `lmBF()` on data sets
  with new normal predictors in each; their earlier cases now set
  `predictor_model = "fixed"`.

# powerkit 0.81.36

* Multiple regression's F tests (`multiple_regression`, templates
  `r2_zero`, `r2_increase` and `single_coefficient`, method `f_test`) take
  the predictors as measured by default (`target_test > predictor_model`
  "random", Departure 39): power is the fixed-predictor power averaged over
  multivariate normal predictors, the noncentral F's tail integrated over
  the chi-square distribution of its noncentrality (Shieh, 2007;
  `R/regression-measured.R`), computed in base R (backend "stats").
  `predictor_model = "fixed"` keeps pwrss's `power.f.regression()`, G*Power's
  fixed model. The exported script computes the same integral. The
  validation chunk `formula` checks both against `lm()` on simulated
  studies, with new predictors in each study and with the same ones.
  Shieh (2007) and Gatsonis and Sampson (1989) are added to refs.bib.

# powerkit 0.81.35

* Input-screen questions that describe the study start unselected (51
  fields on 27 cards: which effect is tested on E59, E41, E62 and E44;
  outcome type, assignment and crossing on the mixed-model cards, E75,
  E67 and E68; X, W and the moderated model on the mediation cards; the
  question asked on E23, E59, E61, E32, E34, E37, E46, E50 and E77).
  Criteria that work like alpha start empty with the usual value one click
  away: the confidence level (E46), Tucker's congruence (E73), and the
  correlation between factors (E73) or predictors (E37 latent regression),
  where 0 is the most hopeful case. The random-effects default on E61 now
  says when a fixed-effect model fits.
* Planning a whole study: the variables start unanswered, the
  significance level comes from the plan's analyses when they agree and is
  otherwise empty with one-click levels, and the script's target power is
  chosen before it downloads.
* Replication planner: the direction, the Bayes factor threshold, the
  between-study variation and the BUCSS assurance start unselected and are
  listed as still needed; the quick answer fills in the usual ones
  visibly. Tools: the Bayes factor planner's sample size, effect,
  uncertainty, thresholds and target, and the smallest-detectable-effect
  tool's power, start empty.

# powerkit 0.81.34

* Validation: the formula cards now have checks that don't call pwrss
  (docs/validation-log.md, "Independent checks by card"). A new chunk,
  `formula` (`test-validation-formula-tests.R`), checks one proportion and
  McNemar's exact test against `binom.test()`'s power summed over every
  outcome, goodness of fit against `chisq.test()` on simulated counts, and
  the regression F tests (R-squared against 0, an R-squared increase, one
  coefficient) against `lm()` with the predictors set by the design. The
  `two_correlations` chunk gains Fisher's z on simulated studies, and the
  `ancova` chunk `lm()` with the covariates drawn afresh in each study
  (Shieh's model), one and two factors. Simulators are in
  `helper-independent-simulation.R`. With predictors measured afresh in
  each study, simulated regression power is about 1 to 2 points below the
  fixed-model F test's.

# powerkit 0.81.33

* Input screens no longer preselect a test where the alternatives test the
  same hypothesis and none is clearly better: the yes/no-outcome test on
  E33, E67, E68, E41 and E62 (Wald, marked as the usual one, or
  likelihood-ratio), the count test on E75, the degrees of freedom on the
  six mixed-model cards (Satterthwaite's marked as the usual one), the test
  on E70 and E32's outcome in categories, and E71's test statistic. E63
  keeps the likelihood-ratio test selected and now says why on the screen
  (the Wald test ran at 6.2% at alpha .05). Pairwise adjustments on E18,
  E54 and E63 start unselected, with Holm's method recommended among the
  adjustments (Departure 17 updated). The whole-study finder's rule for two
  or more main analyses starts unselected and must be answered before the
  plan; a guided plan saved without a rule reopens without one.
* The mediation analysis menu (E10-E14, E16, E17, E38, E40) starts
  unselected: PROCESS-style ordinary regression with a percentile
  bootstrap is marked as the usual one, and simple mediation (E10, E16)
  no longer opens on the joint-significance quick estimate, which stays
  as an option described as a rough first look.

# powerkit 0.81.32

* App: the effect box's note that the effect can stay empty is shown only
  for the smallest-detectable-effect goals (`note_goals`, wrapped by
  `note_for_goals()`). A box's term definitions are an explanation
  (`explanation-help field-more terms-more`) in place of their own
  `form-terms` fold, so with explanations off they open from the box's
  info button.

# powerkit 0.81.31

* The factorial logistic regression (`logistic_regression/factorial`,
  E47) offers Firth's penalised likelihood-ratio test (`target_test >
  method` "firth_likelihood_ratio"). `p_logistic_factorial_firth()` draws
  each study with Spower's `p_glm()`, fits it with logistf's `logistf()`
  and tests the effect's coefficients with `logistftest()`. With few events
  it keeps false positives near alpha (2 x 2, a 5% base rate, 20 per cell:
  2.9%, where the likelihood-ratio test ran at 6.5% and the Wald test at
  0.6%) without losing power. logistf joins Suggests and renv.lock. The
  app's form no longer preselects a test: the three test the same effect,
  so the researcher chooses the one they will run.

# powerkit 0.81.30

* App: the unknown-effect sentence's own phrase is its link (an `<a
  role="button">`, so it wraps with the sentence); with explanations
  off the line is the question and a short link. The effect help and
  the terms folds use the app's one chevron in place of a circled "?",
  which the shared fold style rotated.

* The factorial logistic regression (`logistic_regression/factorial`,
  E47) offers the likelihood-ratio test (`target_test > method`
  "likelihood_ratio") beside the Wald test. `p_logistic_factorial_lr()`
  draws and fits each study with Spower's `p_glm()` and refits the model
  without the effect's columns of the sum-to-zero design matrix: the type
  III test `car::Anova(type = 3, test.statistic = "LR")` reports, which a
  unit test checks study by study. The app's form preselects it; the
  Wald test stays an option, and the engine's default when a spec names
  no test is unchanged. With
  sparse cells the Wald test loses power the likelihood-ratio test keeps
  (2 x 2, proportions 0.05, 0.1, 0.1, 0.7, 20 per cell: 17% against 30%).
  The exported script, check run, sensitivity search and the validation
  file (an independent `car::Anova()` simulation and a Type I error check)
  cover it.

# powerkit 0.81.29

* The planned contrast (`factorial_anova/oneway_contrast`, E19) now uses
  the alpha the spec sets and offers a one-sided test. pwrss 1.3.3's
  `power.t.contrasts()` calls `power.t.test()` without its alpha when there
  are no covariates, so it gave the power at 0.05 whatever alpha it was
  passed (four groups of 5, means 1.5, 2, 3, 4, SD 2, a linear trend: 0.51
  at alpha 0.01, where the noncentral t gives 0.25). The engine passes the
  same noncentrality, the contrast over SD x sqrt(sum(weight^2 / group
  size)), and df, n - groups, to pwrss's `power.t.test()` with the alpha and
  sidedness asked for. At alpha 0.05, two-sided, results are unchanged. A
  one-sided test runs in the direction of the contrast; one pointing the
  other way is refused. The exported script, sensitivity search and check
  run follow (docs/upstream-questions.md, pwrss).

# powerkit 0.81.28

* App: with explanations off, a box's info button is the box's first
  child and floats right, in place of absolute positioning, so the
  question beside it wraps rather than running under it (it overlapped
  the claim question on phones and sat close to neighbouring boxes). The
  note on the chosen test ("About this choice") is now one of the box's
  explanations, opened by its info button. The button counts only notes
  in view, so a box whose notes sit in a hidden choice or a closed fold
  shows none, and it updates as choices and folds change.
* App: the unknown-effect help above the effect size is one line, a
  question and a link ("Find the smallest effect my study could
  detect"), in place of an info button beside a separate "I don't know
  my effect size" button. Its explaining sentence follows the
  explanations switch.
* App: an effect box whose first question is "How you'll give the
  effect" no longer heads itself with the list of forms that question
  offers (`effect_box_legend()`): the heading is "The effect", or the
  part before a colon (the equivalence card's bound and difference).

# powerkit 0.81.27

* App: the results screen is shorter, with nothing that changes or
  qualifies the answer hidden. The two what-if tools that ask for the
  user's own values ("What if the true effect is smaller?", "Which
  assumption matters most?") fold under their questions, with the power
  curve still in view; their instructions, the rank-test offer and the
  non-significant-result card are shorter; and the notes on each
  download and on saving the analysis follow the explanations switch
  (`plain-only`). On the two-group t-test the text shown before anything
  is opened falls from about 1,040 words to about 830.

# powerkit 0.81.26

* Docs: `docs/conventions.md` has a new section, "Choices each card
  makes for the researcher", listing for every card the method choices
  built in and those the form offers, with an assessment of each (item
  24, part 2). Two are to change: a one-sided test for the planned
  contrast and the likelihood-ratio test for the factorial logistic
  regression.

# powerkit 0.81.25

* Validation: the group treatment trial with a yes/no outcome is now
  checked against trials simulated separately from powertools
  (beta-binomial groups, the z test of the groups' mean proportion
  against the individuals'), in the `cluster` chunk.

* App: wording that only restated a title is gone from the input forms.
  A one-question box whose heading restates its question
  (`legend_repeats_question()`) keeps the heading for screen readers
  only; the test box hides its "Test version" label under "Which test
  you'll run". Choice buttons take `button_notes`, so the goal and
  direction buttons say what each needs or means
  (`goal_button_notes()`) instead of repeating the title. A field with
  help of its own no longer shows the general "Meaning" of its family,
  and the count guide says people are counted after dropout, without the
  example about pairs and term indices on every count.

# powerkit 0.81.24

* App: on input forms, `pkSyncExplanations()` gives each
  `.form-group-box` with a field or box explanation the corner
  `.box-info` button the replication planner uses, and hides the
  per-field and per-box summaries inside it; the button opens every
  explanation in the box, each under its field. Field guides lay their
  labels beside the text, and the default "If unknown" line is shorter.

* App: one fold style (a turning chevron, `:where(details) > summary` in
  app.R) replaces the browser's triangle and the underlined fold titles;
  underlines are kept for links. The optional rows at the foot of an
  input form (`form-scenarios`, `form-settings`, `form-guess`) sit in one
  `form-extras` card. A field with nothing to explain gets no info button
  (a select whose only content was its default's source opened an empty
  box), and a field guide no longer repeats the field's help as its
  "Meaning".

* Group treatment trials with a score (template `group_treatment`) now
  test the difference with the Welch-Satterthwaite degrees of freedom,
  keeping `irgtt.cont()`'s variance (Departure 38). `irgtt.cont()`'s own
  df are about half as many and gave too little power with few groups
  (51.2% against 54.8% at 10 groups of 8; up to about 12 points with 4
  to 6 groups). The backend recorded is `stats`, and the exported script
  computes the power in base R. Yes/no outcomes still use `irgtt.bin()`.
* Validation: the cluster-randomised, multisite and group treatment
  trials with a score are now checked against trials simulated
  separately from powertools (`cluster` and `multisite` chunks).

# powerkit 0.81.23

* Validation: PROCESS model 14 (with X and W correlated) and moderated
  mediation through two parallel mediators (with correlated mediator
  residuals) are now checked against studies simulated separately from
  power4mome, both regressions fitted by `lm()` with a Monte Carlo
  interval for the index (`process_14` and `modmed_parallel` chunks).
  The MW -> Y field on the moderated mediation forms now says what the
  path is, as the XW -> M field does.

# powerkit 0.81.22

* Validation: PROCESS model 7 is now checked against studies simulated
  separately from power4mome (the product of X and W entering M, both
  regressions fitted by `lm()`, and a Monte Carlo interval for the index
  of moderated mediation), with correlated X and W. The SEM model-fit
  tests (exact, close and not-close fit) are checked against MacCallum,
  Browne and Sugawara's (1996) noncentral chi-square written out
  separately from semPower. Both run in their designs' validation chunks
  (`process_7`, `sem_fit`); `docs/validation-log.md` records them.
* The moderated mediation forms' XW -> M field now says what the path
  is (the coefficient of the product of standardised X and W, the
  product not standardised again), which the PROCESS model 7 check
  confirmed with correlated X and W.

# powerkit 0.81.21

* App: the full methods paragraph (`planning_writeup()`) leaves bracketed
  prompts for what only the author can state, following Lakens (2022,
  refs.bib Lakens2022_justification, Tables 3 and 4): why the
  significance level and target power were chosen when no reason was
  entered (`reason_prompts()`), where the reproducing script or saved
  plan is shared, and, for a power or smallest-effect goal whose sample
  size is fixed by resources, what the data will be used for at that
  size. The short paragraph is unchanged.

# powerkit 0.81.20

* App: the simulation accuracy group renders inside the folded Settings
  section (`form_sections_ui()`), and `settings_summary_ui()` names it on
  the Settings line, shown only when its condition holds where it has
  one. The input screen's "Fields marked optional can be left empty" line
  is removed (queue item 26).

# powerkit 0.81.19

* Three-way interaction (E31): the three-way effect is labelled as what
  InteractionPoweR's `b.x1x2x3` is, the coefficient of the product of the
  standardised X, W and Z (Y standardised too), not the product's fully
  standardised coefficient, in the input screen, schema, sensitivity
  wording and R script. A population built separately on that meaning
  reproduces InteractionPoweR's R-squared with and without XWZ
  (`test-validation-three-way.R`). Known difference 17 is re-measured on
  that meaning: the formula's 853 for 80% gives about 78% in simulated
  studies (not 76%), and about 900 people are needed (not 940).

# powerkit 0.81.18

* Exports: the R script's evidence comments (`evidence_record_text()`) use
  the planning document's plain labels and states, omit the registry's
  repeated note for a category with no linked record, give the scope in
  words, and replace the registry's developer-facing limits with two
  sentences on what the checks cover; the registry's identifiers come
  last. The simulated data set's script comment and help say plainly that
  the data are made from the values entered. In the app, the planning
  document, study plan report and whole-study report reword their opening
  disclaimer, assumption, attrition and closing notes, and the full
  methods paragraph names the package whose population check ran (queue
  item 26, exports).
* App: the simulation accuracy group's second note moved into the
  `simulation_accuracy` field's help (form help, queue item 26).
* Docs: `adding-a-test.md` gives a style rule for Updates entries
  (title of 70 characters or fewer, at most 100 words, what a researcher
  sees, no internal names), and `test-whats-new.R` checks the length and
  internal names in entries still waiting in `whats-new.d/`.

# powerkit 0.81.17

* App: card points and finder help in `tree.yaml` reworded to the
  plain-wording rule (queue item 26): the mediation cards' causal caveat
  and the natural-indirect-effect caveat are shorter with the same
  conditions and advice; the crossover notes on E3 and E8, the
  validation-status points on E5, the three-way formula's scope on E31
  and several "Powerkit calculates this for" openings say what the card
  plans. E32 and E39 have plain names that say what they plan, and E32's
  pointer to E39 follows the new name.

# powerkit 0.81.16

* Validation: simulations written separately from each card's package for
  the equivalence tests (two one-sided `t.test()`s, two groups, pairs and
  one sample), the Mann-Whitney and signed-rank tests (one-sided
  `wilcox.test()` on skewed and heavy-tailed scores, unequal groups) and
  the logistic factorial (`glm()` with sum-to-zero contrasts, each
  effect's Wald chi-square), in `helper-independent-simulation.R`.

# powerkit 0.81.15

* `search_n()`: when the probit fit to the points within 20% of the
  estimate has no upper limit inside that grid (its points are noisy at
  few replications), points above the estimate are simulated and the
  fit is repeated, up to twice. A Bland-Altman sample size at 200
  replications stopped with "could not pin down the required n" for two
  of four seeds; all four now return 32 to 34. Searches that succeeded
  before are unchanged, as the extra points are added only when the
  local interval was missing.
* Messages: the impossible-correlations check of moderation names the
  correlations by their spec paths, which the app turns into its field
  labels, and the unequal-cells ANOVA's sensitivity message asks for the
  power or the sample size in words rather than goal types.
* App: `plain_engine_message()` also replaces a field named by the last
  part of its path, a list entered in several fields (named by its
  parent path) and a choice named by its value (for a field the message
  names) with what the screen shows.
* App: the SEM card's number of items for a CFA's fit is capped at 100:
  `semPower.getDf()` takes 3 s at 100 items, 12 s at 150 and minutes
  beyond, and the check runs as fields change. More items go through
  the card's degrees-of-freedom route.
* A simulated search that still finds no answer says what it simulated
  (`unsettled_search_message()`): the highest power and where, when the
  target was never reached (power can level off below it, as in an
  interrupted time series with few points before the change), or the
  range it crossed the target in. The smallest-detectable-effect search
  says the same. The app's interrupted-time-series example (helper
  values) now uses a drop of 5, which reaches 80%; a drop of 3 levels off
  below it.

# powerkit 0.81.14

* Continuous integration: the engine's tests run in five parts and the
  app's tests in two, each part running four test files at a time in
  separate R processes (`.github/ci/run-test-part.R`). Files are dealt to
  the lanes by their recorded times (`.github/ci/engine-test-times.csv`,
  `.github/ci/app-test-times.csv`). The slowest test files are split into
  smaller files so that no single file sets the length of a run. Every
  test still runs on every pull request.

# powerkit 0.81.13

* App: the input screen's "Set from your answers" note
  (`finder_filled_note_ui()`) is rendered by `output$finder_filled_note`
  from the current field values, so a field changed after the design
  finder set it is listed with the screen's value and the finder's,
  in a warning. Before, a changed field silently left the list.

# powerkit 0.81.12

* The online app's keep-open message stops after 10 minutes without use
  instead of 20, and sessions no longer publish the app by hand after a
  merge, to use fewer of the hosting plan's credits
  (docs/hosting-options.md, "The plan's limit").

# powerkit 0.81.11

* App: a study plan's page and planning document check the shared
  sample size (`plan_shared_n()`). Each analysis the engine calculates
  in closed form is rerun at the largest separate requirement; when any
  falls short of its target, N is stepped up until every target is met,
  and each analysis's power is shown at both numbers. Power is not
  monotone in N for exact tests, so the largest separate answer can fall
  short: two one-proportion outcomes (.80 against .50 and .70 against
  .40, two-sided `binom.test()`) need 20 and 21 separately, reach 76.9%
  and 85.2% at 21, and first both reach 80% at 24. A simulated analysis
  leaves the N an unchecked candidate. The text says these are each
  test's own power, not the chance that all succeed in one study.
* App: a replication plan's agreement criterion reads as three outcomes
  (inside the bound, entirely beyond it, or crossing it: inconclusive),
  citing Lakens (2017), now in refs.bib as `TOSTER_method` in place of
  its placeholder.

# powerkit 0.81.10

* Validation: simulations written separately from each card's package
  (`helper-independent-simulation.R`) for moderation in regression
  (`lm()`, with and without measurement error), the ordinal outcome in two
  groups (`MASS::polr()`, both directions of the shift, uneven shares,
  unequal groups), one-way repeated measures and the mixed ANOVA
  (`aov()` with an Error stratum). The record of which cards have a check
  independent of their backend is in docs/validation-log.md.

# powerkit 0.81.9

* Design finder (app), people measured once: two groups of different
  people now asks what the comparison uses (new question F1b): one score
  as it is (E2), one score adjusted for a covariate measured beforehand
  (E23), several scores tested together (E59) or several scores each a
  claim of its own (E2, with a note pointing to the input screen's claim
  question). A relationship between two scores offers a curved
  relationship such as an inverted U, which goes to multiple regression
  (E24) set to the R-squared a squared term adds, since a correlation can
  miss a strong curve. The exploratory factor analysis choice says it
  plans recovery of the expected loadings, not how many factors to retain.

* Design finder (app), repeated measurements: "how people change" now
  asks whether two groups change at different rates (E35, a difference in
  slopes) or one group's scores change over time (new question T2). One
  group goes to the within-person card (E41) with its within-person
  effect preselected and a note on entering time as X, per SD of the
  occasions. The many-times screen offers two scores measured together on
  each occasion (E76); the diary walkthrough now reaches it rather than
  E35. Mediation with the same people measured more than once still
  reaches E41, which now says it doesn't calculate an indirect effect and
  names the missing paths and timing, in place of the note about
  baseline-adjusted regression.

# powerkit 0.81.8

* Design finder (app): the answers given in the finder now set the input
  screen they settle (`finder_form_values()`, `R/route-fit.R`): the
  outcome type on the trial cards, the mixed-model cards and the cluster
  trial, ordered categories on the repeated counts and ratings card, and
  whether each person is in one condition or all of them. A note on the
  input screen lists what was set. Before, the screen opened on each
  card's defaults, so a yes/no outcome with each person in one condition
  opened as a score with both conditions.
* The finder asks how many categories a yes/no-or-categories answer has
  before a card is offered: on trials (new question S2c), in groups (C0)
  and answered twice by the same people (Q3c). Three or more go to the
  safety net with a note on what is missing (`finder_gaps` in tree.yaml):
  for paired answers, marginal homogeneity (Stuart-Maxwell) and symmetry
  (Bowker) are different questions. People in groups with a count,
  ordered or yes/no outcome are asked what the hypothesis involves (C1),
  as with a score; the grouped cards (E34, E62, E68) then say they take a
  score or a yes/no outcome rather than appearing to fit a count.

# powerkit 0.81.7

* App: the write-ups hold the researcher's own words (the effect size's
  source and adjustment, and the reasons for alpha, power, the evidence
  threshold and a one-sided test) as placeholders while a paragraph is
  built and its units reworded, and put them back as written
  (`hold_user_text()`, `restore_user_text()`): a quoted "140 participants"
  is no longer rewritten as observations. `analysed_text()` counts
  occasions within people as observations, so the full sample-size rule
  no longer calls 1,120 person-occasions participants. The ethics
  paragraph gives the power reached at the N found beside the target
  (88.9% at N = 12 for an 80% target), says a several-tests claim's
  chance is for one test and names the study-level goal, names a
  meta-analysis's subgroup difference, moderator slope or heterogeneity
  rather than an average effect, and asks the investigators to say how
  they weighed burden against precision instead of asserting it.
  Observed power is written up as a retrospective analysis, and its
  ethics paragraph no longer justifies recruitment.

# powerkit 0.81.6

* Whole-study simulation: a new analysis `w_y`, the regression of Y on
  the moderator W alone (its own effect, adjusted for the baseline and
  covariates as `x_y` is), tested with `test_parameters(pars = "Y~W")`.

# powerkit 0.81.5

* App: the decision an analysis commits the researcher to (its test name
  with version and correction, direction, bounds, what counts as success
  and how to read each outcome) is built once, in `decision-rule.R`, and
  used by the planning document, a study plan's target column and its
  Registered Report table. Before, the table called a non-inferiority test
  TOST, a validation plan's target said developing with shrinkage 0.9, the
  one-proportion z test was named as the exact binomial test, the test of
  not-close fit was called a test of exact fit, and factor recovery and
  profile selection read "a significance test at alpha = ,". A one-way
  ANOVA's F test is no longer called two-sided. The ethics paragraph of a
  minimum-effect test gives the chance of showing the effect is larger
  than the smallest effect of interest. `methods_test_name()` moves the
  methods paragraph's test naming out of `writeup_text()`.

# powerkit 0.81.4

* Whole-study simulation: tests that fully within-people experiments
  (`oneway_within` with three conditions, `factorial_within`) give each
  F test's exact power; the app's study plan now offers them.

# powerkit 0.81.3

* No engine change. The app's results screen was reworded (queue item 27):
  shorter sentences that say what each part does, the evidence panel included, with the same numbers,
  method names and warnings.

* Whole-study simulation (experimental): up to three covariates, C1 to
  C3, scores measured on each person. Each predicts every mediator and
  the outcome in the population, with its correlations with X, W, the
  baseline and the other covariates (`population > correlations`, e.g.
  `X<->C1`, `C1<->C2`), and every analysis adjusts each of its equations
  for them, as PROCESS does. A two-group X may differ on them (each is
  regressed on the exogenous variables before it). Validation in
  `test-validation-whole-study-covariates.R` (chunk `whole_study`).

# powerkit 0.81.2

* The repeated-measures card for a count, a yes/no answer or ordered
  categories (`mixed_model` / `repeated_glmm`, E75) and Cochran's Q (E78)
  find the smallest detectable effect by the simulated search
  (`repeated_glmm_search()`, `simulated_effect_sensitivity()`). The
  conditions' differences on the model's scale (log rates, log odds or log
  odds ratios of a higher category) are multiplied by the scale, the first
  condition kept; with groups, only the group-by-condition interaction
  coefficients (treatment coding) are, so the groups' and conditions' own
  differences are kept. The result is the rate or odds ratio between the
  conditions furthest apart, or the largest ratio of ratios between two
  groups and two conditions (`ratio_of_rate_ratios`,
  `ratio_of_odds_ratios`). The person SD, category shares and
  overdispersion are kept, and the search stops where two cells would be
  1,000 times apart. The exported scripts' `set_effect()` repeats the
  change, recomputing simr's fixed effects with groups.

# powerkit 0.81.1

* App: the walkthrough examples were re-recorded against today's cards
  (`scenarios.json`): MANOVA reaches E59, exploratory factor analysis E73,
  goodness of fit E48, and the rank-test examples the cards that offer each
  test; the whole-study route sends several outcomes or latent variables
  to the safety net. E1, E3 and E4 find their rank tests by name. The
  result's evidence panel is headed "Evidence for this analysis method",
  as its records match the method and options, not the values entered.

# powerkit 0.81.0

* Bayes factor t-tests (one sample, paired, two groups) take an informed
  t analysis prior: `target_test > prior_location` and `prior_df` join
  `prior_scale`. With a prior other than the default JZS one, the chance
  of evidence is worked out exactly from `bfpwr::tbf01()` by
  root-finding its threshold crossings and summing noncentral t
  probabilities over the normal design prior (new `bayes-informed-t.R`),
  because `bfpwr::powertbf01()` is wrong for informed priors at small
  samples (Departure 37). The check run, the exported R script and the
  methods paragraph follow; validation in
  `test-validation-bayes-informed.R` (chunk `bayes`).
* `bayes_robustness()` compares an informed prior with the default
  prior's three named widths, centred on 0; the sequential design card
  (`bayes_sequential()`, Cauchy prior only) isn't offered for an
  informed prior.

# powerkit 0.80.30

* One proportion (E25): the z test of one proportion, R's `prop.test()`
  without (`method = "z_test"`) or with (`"z_test_corrected"`) the
  continuity correction, beside the exact binomial tests. Power is summed
  over every count of `prop.test()`'s decisions (`prop_test_p()`, checked
  against `prop.test()` on every count), not pwrss's normal approximation
  (Departure 36: 78 against 86 people for 20% against 10% at 80% power).
  The R script reproduces each goal with base R. The continuity-correction
  helpers for two proportions and 2 by 2 tables now name their templates,
  so they don't apply to the one-proportion test.

# powerkit 0.80.29

* E75 (repeated yes/no answers): every run also simulates the
  likelihood-ratio test with no difference at the planned sample size,
  `repeated_glmm_type1()` (the tested coefficients set to 0, the run's
  seed and number of studies), and records it in `result$type1` with
  `kind = "repeated_yes_no"` and the expected number of the rarer answer
  in the rarest cell (`repeated_glmm_rarest()`). A 19-setting grid
  (validation-log.md, 21 November 2026) found 6.3% to 8.9% at alpha .05
  with two or fewer of the rarer answer in the rarest cell, and 7.3% with
  a 2% chance of yes even at 100 people a group, so no input rule marks
  where the excess starts. The app lists the rate among the analysis's
  limitations (result, write-up, planning document) when it is more than
  2 Monte Carlo SEs above alpha (`repeated_yes_no_type1_note()`).

# powerkit 0.80.28

* The smallest detectable effect for the mixed models simr fits, by the
  simulated search (`mixed_model_search()` in `sensitivity-simulated.R`;
  `simr_backend()` gains `simulated_sensitivity`): participants and items
  in two conditions (the difference between them, E33), in three or more
  (the pattern of means scaled about its average, reported as the range or
  the pair compared, E63), with an item predictor (its slope, E67), a
  three-level design (d, E68) and a two- or three-level model with one
  coefficient tested (that coefficient, E41, E62). For a yes/no outcome the
  slope and coefficients are on the log odds, and the conditions' chances
  are scaled about their average on the log-odds scale, reported as an odds
  ratio. Several two-level coefficients tested together are not searched.
  Tests (`test-sensitivity-mixed-model.R`): each plan changes only the
  effect tested and the exported script's `set_effect()` sets the same
  value; a fresh simulation at the effect found and the script's
  reproduction run with the full validation.

# powerkit 0.80.27

* Engine: E69's kappa check run simulates raters from the model kappaSize
  plans for (a mixture for two categories, a Dirichlet-multinomial for
  three to five), so it checks the population kappaSize assumes, not only
  its pairwise kappa (`reliability_kappa_ratings()`;
  upstream-questions.md, kappaSize question 1).
* Release sweep: the every-card browser run fails a result missing an
  expected download or the print button, and rejects a download with no
  file name, an unexpected type, a cut-off ZIP or Word file, or a
  Markdown, CSV or text file that isn't one (from the 19 November audit).

# powerkit 0.80.26

* App: below 600 px wide the replication planner's result tables wrap
  their cells instead of becoming a nowrap, horizontally scrolling block
  (the caption and later columns were out of sight).
* App: the replication write-up's several-tests sentence is first person
  and drops the on-screen advice (replication_claim_sentence()).

# powerkit 0.80.25

* Engine: Spower designs report the studies Spower redrew because their
  analysis failed (an NA p-value or an error, counted in Spower's ERRORS)
  as failed studies, so the result says how many could be analysed: the
  random-intercept cross-lagged panel model (E74) among them. The power
  is still over the studies analysed (`spower_counts()`).
* Engine: E25's evidence for no effect counts a BF01 equal to the
  threshold, as the results' "at least" says; bfpwr's `pbinbf01()` upper
  tail is strict (differs only at an exact tie).
* App: wording the 19 November 2026 audit found wrong: E51's correlations
  named as the value under no difference and the value expected (the
  order matters in the unpooled method); E2's converter asks for a
  Student's (pooled) t; E61's moderator slope is on Fisher's z scale for
  a correlation; E77's calibration slope doesn't change pmvalsampsize's
  sample size (upstream-questions.md, pmvalsampsize question 2); E69's
  agreement note tests each limit at half the level; E74's help says
  measurement error can bias a cross-lagged path either way; precision
  results from presize say the width holds at the values assumed, not
  on average (queue item 29).

# powerkit 0.80.24

* App: the replication planner states beside an ANOVA original's total
  sample size that its groups are treated as equal in size.

# powerkit 0.80.23

* App: the replication planner takes an optional number of tests that must
  all succeed, with a dependence choice, and plans the test at
  all_tests_target() of the chosen chance (product rule when independent,
  union bound when unknown, as on the cards). The result and write-up state
  the claim and the assumption that the other tests reach the same chance.

# powerkit 0.80.22

* Engine: `replication_planning()` searches each BayesRepDesign goal over
  whole totals with the pors*() chance functions (every total up to 1,000,
  a 400-point grid beyond with each change pinned by bisection) instead of
  the ssd*() searches. The planned size is the smallest total from which
  every larger one meets the goal; smaller totals that also meet it are
  reported in the new `goals$also` column, and a goal met only by smaller
  replications has reason `"within_range"`. This fixes a pooled goal
  reported as out of reach where ssdMeta() fails (a strong original), a
  pooled goal missed at moderate sizes, and unequal groups whose search
  started above the smallest replication. porsMeta() is called one standard
  error at a time for an estimate below zero (upstream-questions.md,
  BayesRepDesign questions 2 and 3). The exported scripts search the same
  way and give the same numbers (queue item 29).

# powerkit 0.80.21

* App: run_calculation() drops the engine's "This design spec has N
  problems:" heading from error messages, and the result's folded JSON is
  headed "The settings that were run" (queue item 12).

* App: the failed-simulation warning, its per-sample-size lines and the
  whole-study version no longer use "valid decisions", "conditional power"
  or "successful-study probability"; the Bayes factor sequential card's
  claim that most studies stop early is conditional on the effect being as
  planned (queue item 12).

# powerkit 0.80.20

* The contingency table Bayes factor (E6) now simulates the totals its sampling plan fixes: with the rows or columns fixed, each simulated study sets them at the table's shares of n (`bftable_margin_totals()`, largest remainder) and draws each row or column from its conditional probabilities (`bftable_draw()`); it had drawn every table with only the total fixed, which understated power (36.0% instead of 43.2% with 15 a group, rates .70 and .30, BF10 of at least 10). The exported script and the validation's exact sums follow the plan too.

# powerkit 0.80.19

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.18

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.17

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.16

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.15

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.14

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.13

* No developer-facing changes; see the Updates entries.

# powerkit 0.80.12

* `sample_structure()` takes an optional total `n` and then returns `groups`, the number analysed in each group or cell as the engine runs them, with `group_labels` and `group_unit`, so the app's write-ups describe the split the calculation used (unequal cells of a 2 by 2 ANOVA, group ratios on one-way and mixed designs) rather than an equal split of its own.

# powerkit 0.80.11

* Docs: the wording review's checklist and queue item 12 record which result
  notes were checked against the code and what remains.

# powerkit 0.80.10

* E75: a yes/no outcome is tested by the likelihood ratio only; a spec asking for the Wald test is refused with a plain message (it ran about 6.2% at alpha .05 with no difference when people differ a lot; `validation-log.md`, 20 November 2026). Counts and ordered categories keep both tests. Adaptive quadrature was tested and not adopted (decisions.md, 20 November 2026).

# powerkit 0.80.9

* App: the study plan's Registered Report design table capitalises the
  test name opening each "Analysis plan" cell, and the replication plan's
  header says "Powerkit's replication plan" (queue item 29).

* App: 18 tree.yaml names and choices over 75 characters shortened (queue
  items 29 and 12); the study plan page's "Planning report" button is
  "Study plan report", as in the document and the zip's README.

# powerkit 0.80.8

* App: the study planning document's "Effect/source reasoning" and
  "Allocation weights/ratio" lines are now "Why this effect size" and
  "Group size ratio", and the "N counts ..." line no longer has a stray
  space before its full stop (queue item 29).

# powerkit 0.80.7

* App: the short methods paragraph keeps the critical effect size sentence
  only for the smallest-effect goal; the results note and full version carry
  it for the others. The full version adds a sample size rule line for
  preregistration. Both follow the decisions recorded on queue item 29.

* App: 153 input labels in forms.yaml lost a trailing bracket holding an
  example, a range, a count or an optional-field default; the text moved
  into the field's help (queue item 29).

# powerkit 0.80.6

* E75, one yes/no answer per condition: still refused, now with the reason the simulations give. In 4,000 simulated studies a cell with no difference, the logistic random-intercept model's tests rejected too often for a rare answer (the likelihood-ratio test 7.6% for the group-by-condition interaction and 8.5% for the conditions alone, at alpha .05), and the Wald test up to 6.4% when people differ a lot (`validation-log.md`, 20 November 2026; script in `docs/validation/`). The earlier message said the person SD could not be estimated, which is not so.
* `test-validation-glmm.R` gains yes/no Type I checks by the likelihood-ratio test, for one factor and for the group-by-condition interaction, with two answers per condition; the simulations found that test within error of 5% there, and the Wald test about 6.2% when people differ a lot, which the card's help for the test now says.

# powerkit 0.80.5

* App: labels on study plans, the whole-study screen and the variation tool,
  and the shared "Significance level" label, no longer contain bracketed
  explanations or "(alpha)" / "(N)"; the explanations moved to notes, help
  or placeholders. Four labels in `forms.R` (interval width, mean-outcome
  precision, net-benefit interval width, between-study variation) moved
  their instructions into `help`; the input guide for number fields now also
  reads each field's write-up label, so fields with shortened labels keep their
  guide (queue item 29).

* App: the short methods paragraph leaves out the equal-SD Welch notes and
  R's build date; the full version keeps them. A Welch plan with unequal SDs
  still states its ratio in the short version (queue item 29).

# powerkit 0.80.4

* `docs/upstream-questions.md` records powerSurvEpi 0.1.5's one-tailed two-sided power in `powerEpiCont.default()` (Departure 35), with a register row and the question for its maintainer.

# powerkit 0.80.3

* E4's exported script passes the smallest positive number for a correlation of exactly 0, as the app does: pwrss's `power.exact.onecor()` stops one-sided at 0 ("object 'pwr' not found"), so the script failed where the app gave alpha (from the 19 November 2026 calculation audit).
* E63 with a yes/no outcome and one pair tested by the likelihood ratio: the method label and the exported script now use the likelihood ratio the engine runs (the model against one with the pair's conditions merged, by `anova()`), where both named and scripted car's Wald test.
* E76's critical t is signed as the test's rejection region: negative for a lower-tail test, both signs two-sided (shown as ±).
* E29's check run rebuilds group 2's shares at full precision with `Hmisc::pomodm()`, the call powertools makes, and checks them against powertools' output rounded to 3 decimals; reading the rounded shares failed valid designs (shares 0.005, 0.20, 0.795 with an odds ratio of 2).

* E36, equivalence of a correlation or two proportions: planned with pwrss (`power.z.test()` on Fisher's z, `power.z.twoprops()` with the unpooled SE, both `alternative = "two.one.sided"`), the power of the tests TOSTER runs (`z_cor_test()`, `twoprop_test()`). TOSTER 0.8.6's `power_z_cor()` ignores the expected correlation and `power_twoprop()` applies the nearer bound's distance to both sides (Departure 33; for r = 0.1, bounds 0.2, 500 people, 73.8% where TOSTER gave 99.6%).
* E69, Cronbach's alpha: a two-sided test's power counts both tails of Bonett and Wright's z test, so the null value gives alpha, not alpha / 2 (Departure 34). Sample sizes are unchanged in every case tested.
* E77, prediction model development: pmsampsize 1.1.3 does not enforce the precision of the mean outcome (its criterion 4 search uses a negative t quantile and stops one person after criterion 3) or of a time-to-event outcome's risk. powerkit checks both at the package's n (`prediction_precision()`) and the result and methods text say when one is not met, with the n that meets the continuous criterion (7,206 where pmsampsize gives 243 in the 8-parameter example).
* E43, a measured predictor of survival (Cox model): a two-sided test's power counts both tails. `powerSurvEpi::powerEpiCont.default()` returns one tail of the two-sided z test; the other, Φ(−D − z), is now added (Departure 35; at a hazard ratio of 1.05, 100 people and 30% events, 5.8% where the package gives 4.5%, and alpha at a hazard ratio of 1).
* E36, equivalence of two proportions: the smallest study is now 10 people per group (20 in all), because TOSTER's `twoprop_test()`, the test powerkit plans, refuses fewer.
* Validation expectations: the Cronbach's alpha null check now expects alpha (0.05), as Departure 34 gives, and the minimum-effect simulation now analyses each study with `t.test(mu = margin)`, the test planned since 12 November 2026 (it simulated the earlier test, and passed only because the difference was inside its tolerance).
* CLAUDE.md and the validation files' headers now say which validation expectations are the maintainer's (values transcribed from a published source or G*Power) and which were written with the code and may change with an approved method change (`decisions.md`, 20 November 2026).

# powerkit 0.80.2

* App: 28 design-finder choices and questions in `tree.yaml` longer than 75
  characters were shortened, with their detail moved to the choice's help;
  the routing tests and the walkthrough scenarios follow the new labels
  (queue item 29).

* App: 181 input-screen labels in `forms.yaml` longer than 75 characters were
  shortened to the quantity's name; the format instructions moved into each
  field's `help` (queue item 29, decisions.md, 19 November 2026).

# powerkit 0.80.1

* `joint_power()` keeps each outcome's effect sign: PUMP takes positive effects only, so each outcome's test is turned to face its effect and its correlations with the others take the matching signs (a two-sided test of -d rejects exactly when the reversed outcome's test of +d does). Effects of 0 are passed as 1e-8 so PUMP keeps them and reports complete power; a one-sided test faces the tested direction and an effect against it is refused in plain words. Before, +0.3 and -0.3 correlated 0.8 got the joint power of +0.3 and +0.3 (item 30a of `docs/next.md`, from the 19 November 2026 calculation audit).
* E46: the Clopper-Pearson limits for a proportion are presize's with one line corrected (presize 0.3.11 sets the upper limit to 1 when n p is 1, not n), giving `binom.test()`'s interval at a whole count; width plans walk to the smallest whole n. A Wald width plan starts where its own check of 5 expected in each outcome passes. The exported script does the same (30b, 30e).
* E49 and E5's unequal-group z test: pwrss multiplies `n.ratio` back by `n2` and rounds up, and a ratio of whole group sizes can land a hair above the whole number, scoring 27 + 21 as 28 + 21. The z test passes `ceil.n = FALSE`; Fisher's z, whose rounding ignores `ceil.n`, gets a ratio a hair below `n1 / n2`. Equal proportions with unequal groups, which pwrss refuses, are passed 2e-6 apart (power within 1e-5 of alpha). Scripts match (30c, 30h).
* E5's Bayes factor for two proportions sets `sawtooth`, so the search checks every smaller n (it returned 34 where 30 reaches 80%); its script uses the sawtooth goal section (30d).
* simr: designs with conditions between participants (E33, E63) search in `valid_n_step()`, the totals the fixed-n check accepts; E63's and E33's scripts use the backend's step, and E68's script searches in pairs of sites when sites are assigned, as the app does (30g).

# powerkit 0.80.0

* App: the start screen's two actions are outlined buttons with icons
  (`start_more_icon()`), the tester note is a callout and the footer links
  are muted. Site: `site/index.html`'s "Learn more" list is four cards.

* `replication_bucss()` plans a three-factor ANOVA original (between,
  within or mixed) through BUCSS's general functions
  (`ss_buc_factorial_anova_general`, `ss_buc_rm_anova_general`,
  `ss_buc_mixed_anova_general`). New arguments `levels_c` and
  `between_factors` (a mixed design's between-subjects factors, 1 or 2);
  effects `factor_a`, `factor_b`, `factor_c`, `a_by_b`, `a_by_c`, `b_by_c`
  and `a_by_b_by_c`. An effect's degrees of freedom and a mixed design's
  between/within split follow from the factors it involves. The smallest-
  effect route does not cover three factors (no ANOVA card plans one from
  a partial eta-squared).
* App: the replication planner takes a third factor's levels, how many
  factors are between-subjects (mixed designs), and the five new effects.

# powerkit 0.79.6

* Queued the findings of the 19 November 2026 calculation audit, each reproduced on 0.79.2, as `docs/next.md` items 30 to 35: wrong numbers (joint power with effects of opposite sign, presize's Clopper-Pearson limit at one expected success, pwrss re-rounding unequal groups on E49 and E5, the Bayes factor search on E5, E46's Wald planner, replication-plan searches, simulated mixed-model steps), TOSTER and pmsampsize faults passed through (E36, E77), and export, label and wording errors.

# powerkit 0.79.5

* App: replication plans are named from `rep_study` and `rep_keeps`
  (`replication_auto_name()`) while the name is the default or was set
  this way. `plan_edit()` with a name stops the automatic naming. A
  summary card (`replication_overview_ui()`) shows what has been entered
  and the current sample size, from the planner server's new `answer`
  reactive. `replication_criteria_settings()` returns the criterion the
  purpose gives (`for_purpose`) and any `chosen` instead, which the Goals
  card states.
* App: with explanations off, each box with notes (`.form-group-box`,
  `.rep-routes`, `.rep-answer`, `.plan-action-group` and `.plan-note`)
  gets one corner info button that opens its notes, replacing the
  per-note "More context" links.
* App: the plan's Delete button moves beside the title. Step 1 no longer
  shows a second "Next" button once a decision is chosen. BUCSS's empty
  cells now read "None: once corrected, no effect is left to plan for".
* App: a focused field that would sit under a sticky `.action-bar` is
  scrolled clear of it (`focus_js`, with `scroll-padding-bottom` on pages
  that have one), meeting WCAG 2.4.11. `replication_assurances_ui` lists
  50% first, in the order of the comparison tables; 80% stays selected.
* App: the replication planner's labels and choices are concise and the
  same in both modes (decisions.d/concise-labels.md); what they explained
  is in field help or textarea placeholders, and explanatory paragraphs
  take the class `plain-only`, hidden with explanations off. A test caps
  labels and choices at 75 characters. Four criterion labels are shorter
  (`replication_goal_labels`); `replication_goal_written()` adds the
  threshold to the replication and sceptical Bayes factors by criterion.

# powerkit 0.79.4

* App: the study plan page follows the replication planner's layout. The
  settings card is a titled `form-group-box` with help behind info
  buttons when explanations are off. The incomparable-N and joint-power
  notes keep their first sentence in view. `plan_incomparable_text()`
  replaces the fixed note with the reason that applies (no sample size,
  different units, or the same unit in different designs), on the page
  and in the planning report. The buttons sit in "Add an analysis" and
  "Keep or share this plan" cards. A saved time no longer leaves a space
  before the full stop that follows it.

# powerkit 0.79.3

* App: the replication planner's notes and field help follow the
  explanations switch as one `explanation_ui()` each (open in full with
  explanations on, behind an info button beside the card legend or field
  label with them off); the two sample-size routes sit in a separate
  "Get the sample size" panel; tile descriptions are no longer bold; a
  `form-group-box` legend takes only its own width so its info button
  sits beside it on every input screen.

# powerkit 0.79.2

* One-sided exact tests with no difference (the false-positive rate) now run in the direction asked. pwrss takes the tail of `power.exact.oneprop()` and `power.exact.fisher()` from the sign of the effect, so with equal proportions it chose the upper tail for one proportion and group 1's upper tail for Fisher's test, whatever the spec said; with a null proportion other than 0.5, or unequal groups, the two tails' rates differ (2.85% against 4.32% for one proportion at n = 40 against 0.2). The other direction is now passed as its mirror image (the other answer's proportion, or the groups swapped), in the engine and the R script, and is checked against `binom.test()` and `fisher.test()` applied to every possible outcome.
* The exact binomial test of one proportion (E25) can use R's `binom.test()` p-value (`target_test > method` `binom_test`), which when two-sided adds up every count no more likely than the one observed instead of putting alpha / 2 in each tail. No package computes its power, so it is summed over every count from `binom.test()`'s own steps (`backend-binom-test.R`, as `backend-corrected-exact.R` does for `prop.test()`), checked against `binom.test()` on every count; power, sample size and the smallest detectable proportion, with a base-R script. For 20% against 10% at 80% power it needs 83 people against 94 with equal tails. Equal tails stays the default, and the write-up names which rule was used.
* The power visualiser says "1 degree of freedom" and "1 predictor", and its one-sided threshold refers to the direction expected rather than only the positive one.

# powerkit 0.79.1

* The generated R scripts for the BayesFactor-based Bayes factor designs
  (one-way, factorial, repeated-measures and three-factor ANOVA, ANCOVA,
  regression, R-squared change, two proportions and contingency tables)
  describe each prior's starting value as "the package default" instead
  of as JASP's. `bayes_robustness()` labels the medium width "Medium (the
  usual default)".

# powerkit 0.79.0

* Explain which analysis goals finish in the app and which use local R. Strengthen the release sweep's download and print checks.

* Recruitment and sample-size validation retain whole groups for multicategorical or binary-predictor mediation and grouped repeated-outcome models. Reopen and recalculate older results to update recruitment figures that used the total.

* `export_citations()`: powerkit's own citation has a year again. Installed from its source folder, powerkit's DESCRIPTION has no Date/Publication, Date or Packaged field, so `citation()` printed "Thornton J (????)"; the year the installed version was built now stands in (`powerkit_citation()`, internal).
* `export_citations()`: a package citation whose `url` only repeats its DOI (Superpower's) no longer prints the same link twice.

* Compare publication assumptions in the replication planner, keep test estimates and posterior means separate, and show what the optional conceptual sensitivity scenario changes.

* Replication plans (app): the criterion that can show absence is always one planned for no effect (the Bayes factor t-test for no effect where the design has one, else the equivalence test); "show it is absent" uses the Bayes factor t-test for no effect for a Bayesian t-test original; the planner asks for the smallest effect before running when an equivalence test has no d33; criteria the original can't give are greyed out; a correlation's Bayes factor original is redirected at once; the chances at a sample size you could recruit are shown in view; write-up labels give the threshold instead of "at your threshold"; headline and table brackets no longer double; the between-study SD note again says the presets are illustrations (Kenny & Judd, 2019); the 1-df ANOVA note says BUCSS appears only with a p-value criterion. The conceptual-replication button now applies its settings to a 1-df ANOVA original (it passed too few fields to tell a 1-df effect from one with several, so nothing changed while the page said "Done"), and the study design table asks a conceptual replication whether the effect appears in the changed conditions. With "whether the effect is there or not", the result now says when the planned sample size leaves the absence criterion below the chance aimed for, with the size that criterion needs, since a null result at the main criterion's size may be unable to show anything. An extension that adds a changed version of the original condition is told that the replication's sample size covers the original condition alone, that the difference between the versions is an interaction with the original comparison (a three-way interaction for a 2 x 2 original, planned on the three-factor ANOVA card), and that showing an effect disappears needs about four times as many people as finding it.
* `replication_recruitment()` (new): the number to recruit for a replication plan's sample size, allowing for an expected dropout, by the rule every card uses for its recruitment target (each group's analysed size divided by 1 - attrition, rounded up). `replication_planning_script()` gains `attrition`, and with a main criterion the script ends by working out the same number. The replication planner (app) takes the expected dropout under Goals and gives the number to recruit under the headline, in the methods paragraph and in the R script, for every original including ANOVA effects planned with BUCSS. Factorial ANOVA write-ups name the target effect with the factors' own names ("the three-way interaction of Vignettes, Role and Message") instead of "interaction ABC".

* App only: a replication plan meant to "settle it either way" gives both sample sizes, the main criterion's and the absence criterion's (a Bayes factor for no effect or an equivalence test, planned for no effect), in its headline and methods paragraph, and recommends the larger; the note under the result explains why they differ. The Bayes factor t-test's prior is described as the usual default (scale 0.707, as in the BayesFactor package, JASP and jamovi) rather than as one program's.

* `replication_planning(original_analysis = "pooled")`: the original is the pooled estimate of several studies or a meta-analysis, given as d (d_z for pairs) or r with its standard error (`original_se`) or confidence interval (`original_ci`, `original_ci_level`), and no sample size. Every goal is judged against that estimate and standard error, as for a Bayesian original; small telescopes and BUCSS need one study's test and sample size and are left out. For r, a standard error of r is moved to Fisher's z with the delta method (se / (1 - r^2)) and an interval is transformed end by end. `replication_planning_script()` writes the same (queue item 28).

* `replication_planning(reliability_original =, reliability_replication =)` now takes correlation originals too. An observed r is the true r times the square root of both measures' reliabilities (Schmidt & Hunter, 1996), so the reliabilities given are those of the measure that changes (or the products of both measures' reliabilities when both change); r is scaled by the square root of their ratio, moved back to Fisher's z, and its standard error scaled so that its z is unchanged, as for d. A simulation test checks the attenuation of r. `replication_planning_script()` does the same. Pairs (d_z), where measurement error also changes the correlation between the two measurements, are still not covered (queue item 28).

* `replication_planning(reliability_original =, reliability_replication =)`: for two groups or one group, a replication whose outcome measure is more or less reliable than the original's. An observed d is the true d times the square root of the measure's reliability (Schmidt & Hunter, 1996, added to refs.bib), so the original's estimate and standard error are multiplied by sqrt(reliability_replication / reliability_original) before every goal (its z is unchanged); a simulation test checks the attenuation. Small telescopes and BUCSS work in the original's own units and are left out when the reliabilities differ. Pairs (d_z, where error also changes the correlation between the measurements) and correlations (both measures' reliabilities, on Fisher's z) are not covered yet. `replication_planning_script()` scales the same way (queue item 28).

* `replication_planning(allocation_ratio =)`: a replication of two groups can have unequal groups (group 2's size over group 1's, as the cards' `options > allocation_ratio`). Each total is split into whole groups by the cards' rule (`rounded_groups()`), every goal is judged at those groups' standard error sqrt(1/n1 + 1/n2), and the sample size is the smallest total whose groups reach it. The Bayes factor t-tests use bfpwr's `ptbf01()` at the two groups (its `ntbf01()` searches equal groups only), the smallest total found by bisection; small telescopes runs the card with the same ratio. `goals` gains `n1` and `n2`. BUCSS's correction plans equal groups only, so `bias_corrected` is `NULL` for unequal ones. `replication_planning_script()` reproduces the numbers, and `replication_recruitment(allocation_ratio =)` allows for dropout in each group (queue item 28).

* Study plans: the plan page offers the planning report on its own (print or PDF, Word, Markdown) beside "Download everything". A plan opened from its file now gives that report and the zip their methods paragraphs and references: an analysis's project, read from the file, held its result as plain JSON lists, and the plan document now gets the result back with `saved_result()`, as opening a project does.

* Study plans: `write_study_plan()` takes `settings` (the plan's `alpha` and `power` for every analysis, each between 0 and 1) and `read_study_plan()` returns them; written only when given, so older files and older versions are unaffected. The app sets them once on a plan's page and starts each analysis added from the plan with them, and the plan page offers "I know my analysis" (the searchable list) beside "Help me choose an analysis" (queue item 29).
* Study plans: the study-wide planning document has a Registered Report study design table (as Peer Community In Registered Reports asks for), one row for each analysis: the card's test and success rule, its N and power, the effect and its source, how each outcome would be read, and cells for the question, hypothesis and theory left for the researcher.

# powerkit 0.78.29

* Validate converter inputs, identify pooled-variance t conversions, and distinguish unavailable safeguard intervals from intervals including zero. Clarify signed significance thresholds in the power visualiser.

# powerkit 0.78.28

* Clarify analysis save status and distinguish print actions from file downloads in the app.

* Group detectable-effect goals, keep balanced alpha under Advanced goals, and simplify form and result guidance in the app.

* Clarify the replication planner's help and fix the evidence threshold layout. Show settings for the frequentist and Bayesian criteria selected for the replication.

# powerkit 0.78.27

* Replication plans: an ANOVA original's effect with one numerator
  degree of freedom (a factor with two levels, or a 2 x 2 interaction)
  goes through every goal. `replication_planning()` takes
  `design = "anova_between"`, `"anova_within"` or `"anova_mixed"` with
  `levels_a`, `levels_b`, `effect` and the F (`original_f`) or partial
  eta-squared (`original_partial_eta`, `original_df_error`), and plans
  the two-mean comparison the effect is, t = sqrt(F) (Lakens, 2013), as a
  t-test original. BUCSS's correction beside the goals is the ANOVA's own
  function. The plan records the comparison and both sets of error
  degrees of freedom (`anova_effect`), and its script says how the F was
  read. An effect with several degrees of freedom is refused with a
  pointer to the two routes for it.
* New `replication_anova_smallest()`: the sample size for an ANOVA
  effect's F test from the smallest partial eta-squared that would
  matter, through the matching card's own calculation (`run_spec()`,
  pwrss), for effects with several degrees of freedom.
* `replication_bucss()` accepts a one-sided test for an ANOVA effect with
  one degree of freedom (F = t²), planned as for a t-test; an effect with
  several degrees of freedom is still refused one.

# powerkit 0.78.26

* App: the replication planner in the input screens' style. Each step
  has a numbered title (`rep_section_title()`) and its questions are in
  titled cards (`rep_card()`); every choice is shown as the input
  screens' tiles, by CSS on the same radio buttons; number boxes are
  sized for a number (`rep-num`, with a number keyboard on phones where
  the value can't be negative); "Show the sample size" sits in one
  action bar with what is still needed (`replication_still_needed()`),
  as the input screens' bar does; the answer is in its own card; finished
  steps are ticked in the step bar (`replication_steps_done()`); and the
  result tables scroll sideways on phones.
  The write-up step previews the document as it will read
  (`document_body_html()`, shared with the printable page, so typed text
  stays text). Every study plan's header is shorter: "About this study"
  is folded until it has text, beside "Rename", and the save explanation
  shows one sentence with the rest under "More".

# powerkit 0.78.25

* `replication_bucss()` and `replication_planning()` gain
  `publication_filter` (default `TRUE`). `FALSE`, for an original that
  would have been published whatever it found, passes BUCSS
  `alpha_prior = 1`, correcting for uncertainty only; the scripts say
  so. App: the replication plan asks whether the original was published
  because it was significant (`rep_published`); explains BUCSS's large
  numbers and offers the other routes to a sample size beside them;
  shows 50% assurance beside the chosen one for ANOVA originals; marks
  results calculated from earlier answers as out of date instead of
  jumping the page; shows the pairs-only effect type for pairs only;
  names the unit in every sample size; folds "Also report"; and states
  d33 once.

# powerkit 0.78.24

* Two variances: the input screen preselects the Brown-Forsythe test
  (Departure 32), with Levene's test and the F test in the same dropdown;
  the direction question is shown for the F test only, and for McNemar's
  exact test only on the McNemar card. A spec naming `f_var` is unchanged.
  `test-backend-levene.R` measures the departure's size (with normal
  scores, 0.466 against the F test's 0.518 at 200 people).
* The analysis search finds Levene's test, the Brown-Forsythe test of
  equal variances, the F test of two variances and McNemar's three tests
  by name (tree.yaml `test_versions`), opening the input screen with that
  test chosen.

# powerkit 0.78.23

* App: replication plan review fixes. The planner's guidance goes
  through `rep_note()` (one sentence in view, the rest under "More";
  folded behind an info button with explanations off, except caveats
  and prompts) and its text fields through `rep_field()`, as the input
  screens' fields are laid out. `replication_analyses_ui` gains "both"
  (a significance test and a Bayes factor): the engine is called as for
  a test, with the Bayes factor's prior scale (`original_prior_scale`),
  and the Bayes factor (`rep_bf_both`, optional) is recorded in the
  write-up. With the notes' outcome "Not worth replicating",
  `replication_report()` returns the negative pre-replication report,
  the downloads are named for it, the R script is not offered and the
  planning steps say they aren't needed.

# powerkit 0.78.22

* New `replication_bucss()`: the replication's sample size for a
  significant result, with the original's effect corrected for
  publication bias and uncertainty by BUCSS (Anderson, Kelley & Maxwell,
  2017), at each level of assurance. It covers t-test and correlation
  originals and ANOVA originals from between-subjects, within-subjects
  and mixed designs, reported as an F or as a partial eta-squared with
  its error degrees of freedom (moved to F by Lakens, 2013). An original
  that BUCSS can't plan from is reported (`reason`), not an error. BUCSS
  joins Suggests and `renv.lock`; its two method papers join `refs.bib`
  from its own `citation()`.
* `replication_planning()` gains `bias_corrected` for t-test and
  correlation originals analysed with a test (BUCSS at 50% and 80%
  assurance), and its full script repeats it.
* App: the replication plan's design "An ANOVA effect" (`rep_anova_*`,
  `rep_f_from`, `rep_eta`, `rep_df_error`, `rep_epsilon`,
  `rep_assurance`) plans with `replication_bucss()`. Its Goals show only
  the settings BUCSS uses, and its write-up, references and script come
  from it. Forms.yaml's `replication_effects` mark the ANOVA cards (E7,
  E8, E18, E20, E21, E22, E54, E55), so a plan opened from one starts on
  the new design. Queue item 28.

# powerkit 0.78.21

* `scripts/close-batch.R` keeps `whats-new.yaml` newest first when it
  files the waiting Updates entries: a note dated earlier than one already
  on the list (its pull request merged later) now goes below it rather
  than on top, which had put the list out of date order and failed
  `test-whats-new.R` on main. The list was re-sorted once with the same
  function.

# powerkit 0.78.20

* The smallest detectable indirect effect for simple, parallel and serial
  mediation (E10, E11, E12, E16), and the smallest index of moderated
  mediation for PROCESS models 7 and 14 (E13, E14, E17, E40), by the
  simulated search (`simulated_effect_sensitivity()`, with a 95% interval).
  The paths whose product is the effect tested are each multiplied by
  x^(1/k) for k paths, so the effect is x times the one entered and keeps
  its sign; every other path, correlation and residual correlation is kept.
  The search stops where an equation's R-squared would reach 0.99
  (`mediation_scale_limit()`). The difference between conditional indirect
  effects (E38) is not searched: its residual variances are given
  explicitly and change with every path. The exported script's
  `set_effect()` rebuilds power4mome's `pop_es` with the same arithmetic
  (`mediation_pop_es_script()`), including parallel mediators' residual
  covariances. Tests (`test-sensitivity-mediation.R`): the script's
  population values equal `power4mome_inputs()` at three sizes of the
  effect for every model, and simple mediation's answer is checked against
  a fresh simulation of 2,000 studies and reproduced by its script.

# powerkit 0.78.19

* The after-merge workflow reads the new version from `engine/DESCRIPTION`
  for its commit title, rather than from R's output, where the
  repository's renv start-up message had ended up (0.78.18's title).

# powerkit 0.78.18

* Versions are given after each merge rather than by each pull request:
  `.github/workflows/after-merge.yaml` runs the new `scripts/after-merge.R`
  on main, which numbers the waiting change notes with
  `scripts/close-batch.R` (minor when a merged pull request has the
  "minor" label), adds the decision entries waiting in the new
  `docs/decisions.d/` to `docs/decisions.md`, dates `docs/status.md` and
  regenerates `docs/release-support-inventory.json`, then tags the
  release. Pull requests no longer conflict over the version, NEWS.md,
  whats-new.yaml or those shared lines. `scripts/tag-releases.sh` now tags
  the version main is on as well, since it no longer changes.
  `test-release-support.R` checks the inventory a pull request's code
  produces rather than the committed file. `docs/status.md` was cut to
  its current state; its history moved to `docs/archive/status-history.md`.

* App: a replication plan's original analysis is chosen from the
  searchable list of every analysis first (`rep_pick_design`), with a
  note naming the plan, and the design finder's questions second
  (`rep_find_design`). The card's input screen starts on the
  sample-size question at the plan's significance level and chance of
  success, and on E1 to E4 with the original's d, d_z or r as the plan
  holds it (`replication_form_values()`, `replication_card_effect_field()`);
  values already chosen are kept. The plan's five sections are drawn as
  numbered steps (still radio buttons) with a "Next" button under each
  (`replication_next_step_ui()`). Queue item 28.

* App: a replication plan asks what the replication keeps (`rep_keeps`:
  close, extension, conceptual, new). "Add an extension analysis" opens
  the list of analyses as an ordinary route and marks the card's result
  `extension = TRUE` when it is added, kept when the result is replaced,
  so `replication_original_index()` never takes it for the original's.
  A conceptual replication's button applies
  `replication_conceptual_settings()` (the shrunk belief and more
  variation between studies); a new study is offered a study plan. The
  extension and conceptual answers ask for the checks that the study
  still tests the same thing (`rep_diff_checks`), which the write-up
  reports; Goals note the written changes, and the card status explains
  why the card and the Goals can differ. Queue item 28.

# powerkit 0.78.17

* Mediation with a mediator in three or more ordered categories (E39,
  template `ordinal_mediator`): the latent-response model, simulated by
  Spower and analysed by `lavaan::sem()` with the mediator (and a yes/no
  outcome) declared ordered, WLSMV and the theta parameterisation; the
  indirect effect a*b is tested by the delta method. X two groups or a
  score, Y a score or yes/no. New `backend-mediation-ordm.R`, schema
  definition `template_mediation_ordinal_mediator` (population metric
  `latent_response`: `m_probabilities`, `a`, `b`, `direct`, `y_baseline`),
  example spec, check run, simulated-data code and exported R script, and
  the validation chunk `mediation_ordm` (an independent simulation in
  lavaan's delta parameterisation with its own delta-method test, and the
  Type I error).

# powerkit 0.78.16

- McNemar's test (template `mcnemar`) takes `target_test > method`:
  `"mcnemar_exact"` (the default, pwrss's exact power, unchanged),
  `"mcnemar_chisq"` or `"mcnemar_chisq_corrected"`. The chi-square
  versions are simulated with Spower's `p_mcnemar.test()`
  (`stats::mcnemar.test()`, with or without the continuity correction) in
  powerkit's experiment `p_mcnemar_chisq()` (`backend-mcnemar-chisq.R`),
  with a check run, an exported script and the smallest detectable change
  by simulation. They are two-sided; a one-sided plan is refused.
- Two variances (template `two_variances`) take `target_test > method`
  `"levene"` or `"brown_forsythe"` beside `"f_var"`, with
  `population > score_shape` (normal, skewed or heavy-tailed). They are
  simulated with Spower in powerkit's experiment `p_levene()`, which runs
  `car::leveneTest()` (center = mean or median), with unequal groups
  allowed, a check run, simulated data, an exported script and the
  smallest detectable variance ratio by simulation (`backend-levene.R`).
  Two-sided only.
- New validation: `test-validation-mcnemar-chisq.R` and section 4 of
  `test-validation-variance-tests.R` compare both routes with simulations
  written without their packages and check their Type I error (chunk
  `variances`).

# powerkit 0.78.15

* App: field labels on the input screen are the same with explanations on
  or off (`field_ui()` no longer swaps in `compact_field_label()`, which
  now names fields only in the "still needed" line). The "Effect size:"
  prefix on box headings (0.78.10) is replaced by one line under the
  effect section's title, `effect_boxes_ui()`, naming in quotes the boxes
  with an effect field that show with the default answers.

# powerkit 0.78.14

* Planning (no code change): the designs that had no decision are
  decided and queued as `next.md` item 15, in order: an audit of the
  E46 one-proportion route, then prevalence estimation; diagnostic
  accuracy (sensitivity, specificity, ROC); group-sequential designs with
  rpact; and assurance as an option beside power. Single-case designs and
  network models come later. `coverage-roadmap.md` rows B53, B57, B60,
  B63, B65 and B66 say so.

# powerkit 0.78.13

* `replication_planning()` counts a replication or sceptical Bayes factor
  as a success only in the original's direction: BayesRepDesign's
  `ssdBFr()`, `porsBFr()`, `ssdBFs()` and `porsBFs()` are called with
  `paradox = FALSE`, where the package defaults to `TRUE` (Departure 31,
  `docs/conventions.md`). Sample sizes for those goals can rise sharply
  under the shrunk belief (26,086 against 7,393 for an original d = 0.3
  with 90 per group and tau = 0.1). The scripts, the validation chunk's
  simulation and the app's result and methods paragraph follow.

# powerkit 0.78.12

* `replication_planning_script()` takes `goal`, `also` and `prior`: the
  script then plans the main criterion's sample size under that belief
  and gives each other criterion's chance at it, with the functions and
  levels `replication_planning()` uses (tested to reproduce its numbers).
  Without them it gives every goal under every belief, as before.
* `replication_planning()` gains `alternative = "one.sided"`: the
  significance goal at alpha, one-sided in the original's direction, and
  the pooled goal at alpha squared. The default is unchanged
  (BayesRepDesign's two-trials rule at alpha / 2). The scripts name the
  level as `level`. The replication validation chunk checks the
  one-sided rules against its simulation of the method's model.
* Replication plans (app): the write-up adds a study design table for
  Registered Reports, one row per chosen criterion; the R script runs the
  chosen criteria only; a one-sided significance test can be chosen.

# powerkit 0.78.11

* `replication_planning()` offers bfpwr's Bayes factor t-test goals
  (`bf_repeat`, `bf_null`) for every t-test original (two groups, one
  sample, pairs), at the default prior scale 0.707 when the original
  reported no Bayes factor, so a replication of a frequentist study can
  plan a default Bayes factor. The script names the test as "a default
  Bayes factor t-test" or "the original's Bayes factor test repeated".
* Replication plans (app) ask the researcher's purpose first and give one
  sample size, from one main criterion under one chosen belief; each
  criterion under "Also report" is given as its chance at that sample
  size, from a second engine call at that n. A criterion that can show
  absence starts ticked (Departure 30, `docs/conventions.md`): the Bayes
  factor for no effect, else the replication Bayes factor, with a Bayes
  factor main criterion, and the equivalence test otherwise, bounded by
  d33 (Simonsohn, 2015) when no smallest effect is entered. The
  smallest effect and the evidence threshold are asked only when a chosen
  criterion uses them; references and the write-up's table follow the
  chosen criteria. The table of every criterion under every belief is
  folded under the answer.

# powerkit 0.78.10

* App: the input screen's group headings are the same with explanations
  on or off (`group_heading()` in `forms_ui.R`): a group with an effect
  field is headed "Effect size: <its title>" instead of swapping to a bare
  "Effect size", which gave two groups one heading, and the screen shows
  the card's "Standard name:" line. A field inside Shiny's conditional
  wrapper (`display: contents`) no longer rises beside its group's floated
  heading: the wrapper's children clear the float.

# powerkit 0.78.9

* New: `target_test > covariate_model` for the ANCOVAs (`oneway_ancova`,
  `factorial_ancova`). "random", the default, is Shieh's (2020) method for
  covariates measured on each person (`power.f.ancova.shieh()`), as
  before; "fixed" plans covariates set by the design as G*Power does:
  pwrss's `power.f.ancova()` from the partial eta-squared of the adjusted
  means, with noncentrality N gamma^2. For one factor this equals pwrss's
  `power.f.ancova.keppel()`; the exported script reproduces it, and the
  ancova validation chunk checks it against lm()'s F test on simulated
  studies with fixed covariate values. An effect given as partial
  eta-squared is planned this way and refuses "random".

* New: `target_test > df_method` for the simr mixed models with a score
  (`crossed_two_condition`, `crossed_conditions`, `two_level`,
  `three_level`, `item_predictor`; cards E33, E41, E62, E63, E67, E68).
  "satterthwaite", the default, is lmerTest's Satterthwaite test, as
  before (Departure 16); "kenward_roger" tests each simulated study with
  Kenward and Roger's degrees of freedom: simr's `fixed(term, "kr")`
  (pbkrtest), or lmerTest's `anova()` and `contest()` with
  `ddf = "Kenward-Roger"` for three or more conditions. pbkrtest's version
  is recorded with the result, the exported script reproduces it, and a
  validation test in the mixed_model chunk checks it against
  `pbkrtest::KRmodcomp()` on independently simulated studies. A yes/no
  outcome refuses it.

# powerkit 0.78.8

* The smallest detectable effect (goal `sensitivity`) for the remaining
  regression and moderation cards, latent profiles and factor analysis.
  - By the simulated search (`simulated_effect_sensitivity()`, with a 95%
    interval): moderation of a yes/no outcome (the X x W odds ratio) and
    of a count (the X x W rate ratio; `count_interaction_backend()` gains
    `simulated_sensitivity`); an outcome in unordered categories and its
    moderation (the pattern of log odds ratios against the first category
    scaled, reported as the Wald test's category or, for the
    likelihood-ratio test, the category furthest from 1); moderated
    regression with a yes/no X or W (the correlation of XW with Y, which
    InteractionPoweR simulates; the exported script now repeats that
    search rather than the fixed-model one).
  - By the simulated search, too: latent profiles (the separation between
    neighbouring profiles) and factor recovery (every item's loading, kept
    below 0.95). Both run in the background in the app, with usual times.
  - By the formula search (`formula_search_sensitivity()`): the three-way
    interaction's standardised coefficient, with InteractionPoweR's
    `power_interaction_3way_r2()`; coefficients impossible with the
    correlations entered count as no power.
  The results' label for the interaction correlation loses its article
  ("is correlation of the interaction with Y = 0.1"), so the figure no
  longer reads "the smallest the correlation". Tests: power simulated
  afresh at each effect found (4,000 replications, another seed), every
  script run, and the three-way coefficient checked against
  InteractionPoweR's own sample size at the value found.

# powerkit 0.78.7

* New validation chunk `replication` (`test-validation-replication.R`)
  for `replication_planning()`. Each goal's chance (significance, pooled,
  agreement, replication Bayes factor, too small to matter), under each
  design prior, is checked against a simulation of Pawel, Consonni and
  Held's (2026) normal-normal model written separately: true effects
  drawn from the design prior, replication estimates around them, and the
  paper's success rules applied to the draws. The classical goal and small
  telescopes are also checked against t-tests on simulated people; the
  normal approximation's excess over the t-test is bounded at the 2
  points recorded in conventions.md. Published examples (Pawel, Consonni
  and Held's worked example; Simonsohn, 2015; a sceptical Bayes factor)
  are `TODO_PUBLISHED_VALUE` placeholders.

# powerkit 0.78.6

* Fixed: `replication_planning()` reported a goal as unreachable when any
  replication meets it. After a strong original, the pooled goal's chance
  is above 99.9% even for three people, so BayesRepDesign's sample-size
  search finds no root; the plan said "not reachable" (Shnabel et al.,
  2009, Study 1, F(1, 118) = 15.38, N = 120). The search now checks the
  smallest replication (three people, four for two groups or a
  correlation) and, when it already reaches the target power, returns
  `n = NA` with `reason = "any_size"` and that chance as `limit`. The
  Bayes factor goals do the same.
* `replication_planning()` takes a t-test original as its t statistic
  (`original_effect_type = "t"`) and a paired original as d_rm with the
  correlation between its two measurements (`original_effect_type =
  "d_rm"`, `original_r`), converted to the design's d by Lakens (2013):
  d = t sqrt(1/n1 + 1/n2) for two groups, d_z = t / sqrt(n) for pairs, and
  d_z = d_rm / sqrt(2(1 - r)). Papers report several kinds of
  repeated-measures d, which can differ from d_z by a factor of two or
  more. Another design's uncertainty can be an F with one numerator df
  (`original_f`), whose square root is its t. The inputs record what was
  entered, and the R script shows the conversion.

# powerkit 0.78.5

* New: pairwise rank comparisons after the Kruskal-Wallis test (E18,
  `oneway_between`: methods `mann_whitney` and `dunn`) and after
  Friedman's test (E54, `oneway_within`: methods `wilcoxon_signed_rank`
  and `conover`), with `target_test > effect` "pairwise", a
  `comparison` and a `p_adjust`. Simulated with Spower by the new
  experiment `p_rank_pairs()`, which adjusts the p-values of every pair
  together and returns the chosen pair's; Dunn's and Conover's tests are
  PMCMRplus's. Scores take `population > score_shape`, as for the
  omnibus rank tests, and the exported R script reproduces the result.
  New validation file `test-validation-rank-pairs.R` in the rank chunk.

# powerkit 0.78.4

* Fixed: the ordinal outcome in two groups (E29) shifted group 2 the wrong
  way in `powertools::propodds()`. powertools takes group 1's shares from
  best to worst and shifts group 2 towards the first category; powerkit
  passed its shares lowest first, so an odds ratio above 1, which powerkit
  defines as group 2 tending to higher categories, was planned as group 2
  tending to lower ones. Whitehead's variance uses the two groups' average
  shares, so with uneven shares the answer was wrong: with group 1's shares
  .7, .2 and .1, an odds ratio of 2.5 and 50 per group, power was .477
  where it is .634 (a simulation of the Wilcoxon-Mann-Whitney test on the
  same population gives about .63, and of the proportional-odds model's
  Wald and likelihood-ratio tests about .65). An odds ratio above 1 now
  passes the shares highest first; one below 1 passes them as given with
  the reciprocal (`propodds_inputs()`). The input screen no longer says
  power is the same for an odds ratio and its reciprocal, and the R script
  says which order it passes. With even shares the change is small.

# powerkit 0.78.3

* Fixed: Friedman's test (E54) with heavy-tailed scores often refused to
  run, saying powerkit's translation had not reproduced the population.
  The check run's standard errors for each condition's SD and the average
  correlation assumed normal scores; heavy-tailed deviations (t, 3 df)
  have no finite fourth moment, so the sample SDs and correlation vary far
  more and the check failed by chance on about half of the seeds. The SD's
  error now allows for the scores' kurtosis and the correlation's comes
  from its influence function, as the check of Yuen's paired test already
  did (`rank_check_run()`). The check passes on every seed tried for each
  shape and still flags scores drawn with the wrong correlation.

# powerkit 0.78.2

* A rank test's result (the Wilcoxon signed-rank test on E1 and E3,
  Mann-Whitney on E2, Kruskal-Wallis on E18, Friedman on E54) gives, under
  Details, the same plan by the card's default test, by formula assuming
  normal scores, and says why the two differ from the numbers themselves:
  a little less power with normal scores, because ranks use only the
  order; more with skewed or heavy-tailed scores; and for Friedman's test,
  which ranks within each person, noticeably less even with normal scores
  (`rank_comparison_line()` in `app/routing/R/results.R`; one more engine
  call). The default test's result on those cards offers the rank test in
  one line, to be chosen before the data are seen, citing Rochon, Gondan
  and Kieser (2012, added to refs.bib from its Crossref and PubMed
  records) for how choosing the test after a normality test alters the
  error rates of the test then run (`rank_switch_ui()`).

# powerkit 0.78.1

* `r2_increase` and `single_coefficient` take `target_test.method`
  "bayes_factor" (`backend-bayesfactor-r2change.R`): the Bayes factor of
  the full model against the model without the tested predictors, each
  model's Bayes factor from BayesFactor's `linearReg.R2stat()`, simulated
  from the three independent sums of squares of a regression with fixed
  predictors. The chance of evidence for no increase and of misleading
  evidence come from studies with no increase. `single_coefficient`
  takes `population.r2_reduced`, the R-squared of the other predictors,
  which this Bayes factor needs. Validation chunk `bayes_r2change`.

# powerkit 0.78.0

* The list of every analysis finds test versions by their own names
  (tree.yaml's new `test_versions`: endpoint, form value, name and search
  words). A search for Brunner-Munzel, Mann-Whitney, Kruskal-Wallis,
  Friedman, Spearman, Kendall, Fisher's exact test, the aligned rank
  transform, PERMANOVA, quantile regression, HC3 standard errors or a
  zero-inflated model shows a "Test version" line under the analysis that
  holds it. Choosing the line opens the card with a note and then the
  input screen with that version chosen, together with any question the
  choice depends on (`test_version_fields()`, `version_form_values()`,
  `version_card_note()` in `app/routing/R/ui.R`). The search now matches
  each typed word at the start of a word rather than anywhere, so "sign"
  no longer matches "design"; "nonparametric", "non-parametric" and
  "rank based" find every rank-based version, and the ordinal regression
  card answers to "proportional odds".

# powerkit 0.77.2

* Cochran's Q has a card of its own (E78, "The same people, a yes/no
  outcome in each of three or more conditions") in the yes/no and
  categories group. Its form asks only for the conditions, the outcome,
  each condition's chance of 'yes' and the SD of people's tendency to say
  yes, and runs the existing engine route (`repeated_glmm` with
  `target_test > method = "cochran_q"`). Before, the test was a version of
  the generalised mixed model card, which a search for Cochran's Q
  reached under that card's name, in the multilevel group, with simr and
  a several-minute run on its header. The design finder's yes/no branch
  for three or more conditions now asks how each person answers: once in
  each condition (Cochran's Q) or any other way (the mixed model card).

# powerkit 0.77.1

* The result note for moderated mediation with a yes/no X (E17) gives the
  20,000-study null check (5.38%, likely slightly above 5%;
  `validation-log.md`, 14 November 2026) in place of the earlier
  3,000-study figure of about 6.7%, which overstated the excess.

* The continuity-corrected two-proportion test and the corrected 2 x 2
  chi-square test are worked out exactly by default
  (`backend-corrected-exact.R`): power sums every possible result's
  probability where R's `prop.test()` or `chisq.test()` (with
  `correct = TRUE`) rejects, so the sample size is the smallest that
  reaches the target, with no simulation error. Simulation with fresh
  confirmation checks stays available through `options > method`. The
  standalone script needs base R only. `expect_power_near()` holds an
  exact result to 0.0005 against a finite reference.

# powerkit 0.77.0

* The result screen's "How sure can you be?" card asks which assumption
  matters most (`app/routing/R/assumptions.R`). For a sample size or
  power worked out by formula, the researcher gives a lowest and highest
  plausible value for the effect and for any other uncertain input listed
  in forms.yaml's new `assumption_fields`; each is changed on its own
  through the input screen's checks and the engine, and the answers are
  drawn as a tornado chart with an accessible table. An optional two-way
  grid changes the effect and one other input together. No values are
  suggested, and the saved plan is unchanged. Simulated designs remain
  next.md item 23.

# powerkit 0.76.2

* No developer-facing changes; see the Updates entries.

# powerkit 0.76.1

* The smallest detectable effect (goal `sensitivity`) for four more
  simulated tests, by the simulated search
  (`simulated_effect_sensitivity()`), with a 95% interval:
  - The Jonckheere-Terpstra trend test: the pattern of group means is
    scaled about its average, the SD and the score shape kept, and the
    result is reported as the difference between the largest and smallest
    mean.
  - The factorial logistic regression (Wald test of one effect): the tested
    effect's coefficients on the log-odds scale (sum-to-zero coding) are
    scaled, the other effects kept. A main effect is reported as the odds
    ratio between the factor's levels with the most and the fewest 'yes',
    averaged over the other factor on the log-odds scale; the interaction
    as the largest ratio of odds ratios over any two levels of each factor
    (in a 2 x 2 design, the ratio of the odds ratios).
  - Moderation by three or more groups (the F test of the X x A terms):
    the groups' correlations of X with Y are scaled about their average
    (kept within -0.99 to 0.99), the group means kept, and the result is
    reported as the difference between the largest and smallest
    correlation.
  - The interrupted time series: the change in level or in trend tested,
    the rest kept; when both are tested together they are scaled together
    and the change in level is reported.
  A flat pattern is refused plainly. The exported scripts repeat the
  search. Tests: power simulated afresh at each effect found (4,000
  replications, another seed) is within 0.04 of the target, every script
  is run, and the reported odds ratios are checked by hand.

# powerkit 0.76.0

* Moderation of an outcome in three or more unordered categories
  (`logistic_regression / multinomial_interaction`, new
  `R/backend-multinomial-interaction.R`): whether X's effect on the odds
  of each category against the first depends on W, in a multinomial
  logistic regression with X, W and X x W. No package computes its power,
  so Spower runs powerkit's experiment `p_multinomial_interaction()`
  around `nnet::multinom()`: the default test is the likelihood-ratio
  test of the K - 1 product terms (y ~ x * w against y ~ x + w), and the
  Wald z test of one category's product is an option
  (`target_test > method "wald_z"`, `category`). X and W are each a score
  or a yes/no group, correlated through `r_xw`. The population is given by
  the shares in each category at the starting point and, for each
  category but the first, the odds ratios for X and W and the ratio of
  odds ratios for X x W. A data set with an empty category counts as not
  significant. The check run recovers every coefficient; the exported
  script reproduces both tests; the minimum n allows ten people per
  coefficient. New example spec `multinomial_interaction.json`;
  validation in test-validation-multinomial-interaction.R (an independent
  simulation drawing the categories by the Gumbel-maximum rule and fitting
  the model by its own multinomial log-likelihood with `stats::optim()`,
  Type I error with both
  main effects, a published-example placeholder), run in the `multinomial`
  chunk.

# powerkit 0.75.3

* The smallest detectable effect (goal `sensitivity`) for three simulated
  tests, by the simulated search the Hartung-Knapp meta-analysis uses
  (`simulated_effect_sensitivity()`): power is simulated at values of the
  effect around a starting guess, a probit curve fitted to the rejections,
  and the effect read where it reaches the target, with a 95% interval.
  - Two paired variances (the Pitman-Morgan test): the ratio of the first
    measurement's variance to the second's, the second's and the
    correlation kept.
  - A trend in proportions (the Cochran-Armitage test): the pattern of
    proportions scaled about its mean, reported as the difference between
    the highest and lowest; `simulated_scale_search()` gains a `limit`, so
    no proportion leaves 0 to 1. A flat pattern is refused plainly.
  - d' in two conditions: the second condition's average d', the first's
    and the rest kept.
  The exported scripts repeat the search. Tests: power simulated afresh at
  each effect found (4,000 replications, another seed) is within 0.04 of
  the target, and every script is run.

# powerkit 0.75.2

* The smallest detectable effect (goal `sensitivity`) for five more
  formula tests, by the same search over the backend's own exact power at
  the fixed n (`formula_search_sensitivity()`). No new formula.
  - Two groups on an ordinal outcome (powertools' `propodds()`): the odds
    ratio, group 1's shares kept. With no odds ratio entered (1, which
    powertools refuses) the check run uses 2.
  - The log-rank test (Hmisc's `cpower()`): group 2's proportion with the
    event by the reference time, group 1's kept.
  - A Cox regression predictor (powerSurvEpi): the hazard ratio per SD.
  - Growth curves (longpower): the difference in rates of change, the SDs
    and correlation kept (Diggle's formula, or Hu, Mackey and Thomas's).
  - Reliability (the ICC by its F test or Walter's approximation,
    Cronbach's alpha by statpsych, kappa by kappaSize): the value the
    study could show is beyond the one named. The Bland-Altman limits are
    simulated and have no sensitivity analysis yet.
  Tests (`test-sensitivity-search.R`): Hmisc's `popower()`, which gives
  the same power from the shares pooled over the groups; powerSurvEpi's,
  statpsych's and kappaSize's own sample sizes at the value found;
  longpower's own solver for `delta`; simulations of the log-rank test
  (survival's `survdiff()`) and of the ICC's F test; every script is run.

# powerkit 0.75.1

* The smallest detectable effect (goal `sensitivity`) for the
  meta-analysis's average effect and for structural equation models, by
  the same search over the backend's own power at the fixed n
  (`formula_search_sensitivity()`, `R/sensitivity-search.R`). No new
  formula.
  - Meta-analysis, average effect (metapower's z test): the average d or
    r, the typical study's size and I-squared kept. The Hartung-Knapp
    test, which powerkit simulates with metafor, searches the average
    effect by simulation (`simulated_effect_sensitivity()`, sharing
    `simulated_scale_search()` with Welch's F), with a 95% interval, and
    its exported script repeats the search. The other meta-analysis
    questions still refuse the goal plainly.
  - SEM model fit: the population RMSEA. For the test of exact fit
    (semPower) the smallest misfit it detects; for close fit (WebPower)
    the smallest RMSEA above the null value; for not-close fit the largest
    below it at which the test shows close fit. `population > rmsea` may
    be left out for this goal only (schema and `check_sem()`).
  - SEM factor correlation and latent slope (semPower): the correlation or
    the slope tested, the rest of the model kept, the slope within the
    values that keep the outcome's explained variance below 1
    (`sem_slope_limit()`). Invariance compares a pattern and still has no
    sensitivity analysis.
  Tests (`test-sensitivity-search.R`): metapower's z test against
  metafor's DerSimonian-Laird test on simulated meta-analyses, the
  Hartung-Knapp search against a fresh simulation at the effect found,
  the RMSEA against WebPower's own solver for `rmsea1` (to its default
  `uniroot()` tolerance), and the factor correlation and slope against
  semPower's own a-priori sample size at the value found; every script
  is run.
* `run_spec()`'s help says which tests have a sensitivity analysis.

# powerkit 0.75.0

* Cochran's Q: power and sample size for a yes/no answer given once by
  every person in each of three or more conditions, as a test version of
  the repeated-measures generalised mixed model card
  (`mixed_model / repeated_glmm`, `target_test > method "cochran_q"`).
  No package computes its power, so Spower runs powerkit's experiment
  `p_repeated_cochran()`: the answers are drawn from the card's logistic
  model (each person's intercept from N(0, sd_person^2)), and each study is
  tested with `stats::friedman.test()` on the 0/1 answers, which is
  Cochran's Q (test-backend-glmm.R checks it against Q's own formula, and
  McNemar's test with two conditions). Its check run compares each
  condition's share of 'yes' across everyone with the share the model
  implies. `check_repeated_cochran()` refuses two conditions (McNemar's
  card), several answers per condition, groups and a between factor. New
  example spec `repeated_glmm_cochran.json`; validation in
  test-validation-cochran-q.R (an independent simulation computing Q from
  its formula, Type I error, a published-example placeholder), run in the
  `glmm` chunk. The exported script and the design line say Cochran's Q.

# powerkit 0.74.0

* The smallest detectable effect (goal `sensitivity`) for more formula
  tests, found by searching the backend's own exact power over the effect
  at the fixed n, as for pwrss's tests: the first grid point that reaches
  the target, then `uniroot()` (`formula_search_sensitivity()`, new
  `R/sensitivity-search.R`; `pwrss_search_root()`). No new formula.
  - Two dependent correlations (Steiger's z, pwrss): the second
    correlation, the others kept, within the values that keep the
    correlation matrix positive definite (`dependent_correlation_range()`).
  - One and two variances (stats, the G*Power manual's chi-square and F
    distributions): the ratio of the variances, on the side the test
    looks at.
  - One-sample Hotelling's T-squared and the two-group MANOVA by its means:
    the Mahalanobis distance, the pattern of means scaled. MANOVA given by
    Pillai's V already had it in the engine; the card now offers it.
  - Equivalence tests (TOSTER, all five versions): the narrowest
    equivalence bounds the test shows with the target power, the expected
    difference kept. `population > bound` may be left out for this goal
    only (schema and `check_equivalence_test()`); TOSTER's check run then
    checks the expected difference alone.
  The exported R script repeats each search with its own `power_at()`
  (`formula_search_section()`, sharing `search_section()` with pwrss's).
  Tests: `test-sensitivity-search.R` checks each against a simulation of
  the test itself (`psych::r.test()`, `var.test()`, Spower's Hotelling
  simulation, two one-sided `t.test()`s and Fisher z tests) and runs all
  eleven scripts. Steiger's z: pwrss's asymptotic power, as G*Power's, is
  about 0.03 below the test's simulated rejection rate at both the entered
  and the found correlations.

# powerkit 0.73.0

* Long runs can carry on in a study plan. A run on an input screen that
  has gone on for ten seconds offers "Keep it running in my study plan":
  the run moves to the current plan (or a new one), the person can use
  the rest of the app, the plan's page shows it with an estimated
  progress bar and a Stop button, and the result is added to the plan
  when it finishes (`kept_run_moved_ui()`, `plan_running_ui()`, the
  `kept` runs in app.R's server). Runs still end with the browser tab,
  and the screens say so; the connection is kept open while one reports
  progress (`kept_progress`, R/connection.R).
* `simulated_version_times` (forms.yaml) gives the one-way repeated-measures, mixed and
  two-factor within cards their measured times, so the simulated
  corrected F test (Departure 28) shows its usual wait and a progress bar.

# powerkit 0.72.0

* The app's "If the effect were different" and "What if the true effect is
  smaller?" panels, which had worked on the basic tests only, now work on
  the formula cards whose effect is one number: multiple regression (the
  R-squared, a coefficient's partial R-squared or the R-squared increase),
  logistic and Poisson regression (the odds or rate ratio, on the side of 1
  the plan is on, so weaker means closer to 1), the ANOVAs given by partial
  eta-squared, moderated regression given by the R-squared change, one
  proportion, two proportions and two correlations. `explore_effect()` now
  carries each card's own range, the value meaning no effect and how to set
  the effect in the spec (dropping any conversion, such as Cohen's
  f-squared, so the value set is the one run); every curve is still the
  engine's. Means-based ANOVA and ANCOVA, the Bayes factor versions beyond
  the basic tests and the simulated designs have no panels yet
  (`docs/next.md`, item 11). Tests: `test-explore-more-cards.R`.

# powerkit 0.71.1

* Small fixes on screens colleague testers meet (left for later by the
  15 November 2026 completeness and design review):
  - The progress steps show "Your numbers" on a study plan's page and on
    its whole-study simulation, and "Result" once that simulation has
    finished (`screen_step()`); both had shown "Find your analysis".
  - "Or calculate each analysis on its own" on a study plan's page is the
    size of the page's other headings rather than a large `h4`.
  - Help me choose: the example under "Two, crossed, at least one with
    three or more levels" no longer describes timepoints, which
    contradicted an earlier "measured once" answer.
  - The effect section no longer asks "Not sure what number to put
    here?" just below "Don't know what effect to expect?": where the
    smallest-detectable-effect prompt is shown, the list of sources is
    headed "Have an effect in mind? Four ways to a number you can
    defend". Each group's "What these terms mean" disclosure names its
    terms (`terms_summary()`), so two on a screen no longer read as the
    same link.
  - Field prompts (such as the significance level's) are no longer in
    italics, so the power and alpha rows look alike.
  - Searching "I know my analysis": words every analysis shares
    ("power", "G*Power", "analysis") are left out of the match, and a
    search of those alone says what to search for instead; groups whose
    analyses hold every word in their own name are listed first ("Fisher"
    now lists the Fisher exact test before the correlations); the
    moderated regression cards are found by "simple slopes".

# powerkit 0.71.0

* The smallest detectable effect (a sensitivity analysis) for every
  formula test pwrss computes that lacked one: logistic and Poisson
  regression (the odds or rate ratio, the proportion of 'yes' or the base
  rate kept), one proportion (against its fixed value), McNemar's exact
  test (the proportion changing only in the second condition), two
  independent correlations (group 2's, searched on Fisher's z scale),
  goodness of fit (Cohen's w), the planned contrast and one- and two-way
  ANCOVA (the pattern of means kept and scaled), every ANOVA given by its
  partial eta-squared, and a two-way interaction given by its R-squared
  change. pwrss's power functions solve for n or power only, so
  `pwrss_sensitivity()` (new file `sensitivity-pwrss.R`) searches the
  effect with the package's own power call: power on a fixed grid from the
  smallest effect up, then `uniroot()` between the first grid value that
  reaches the target and the one before. Multiple regression's search
  (`regression_sensitivity()`, removed) moves to the same function. No
  new formula.
* The exported R script repeats that search (`pwrss_search_section()`),
  so it reproduces the result to the last digit; before, the script for
  multiple regression's smallest R-squared stopped with an error
  (`reproduced` was never defined).
* `test-sensitivity-pwrss.R` checks each against a calculation that does
  not use pwrss: G*Power's noncentral F for regression and the
  interaction, `pwr` for goodness of fit and the ANOVA from eta-squared,
  the exact binomial and McNemar tests and the contrast's noncentral t
  from `stats`, Fisher's z by its normal approximation, WebPower for
  logistic and Poisson regression, and a simulation of `glm()` for
  logistic regression.

# powerkit 0.70.7

* No pre-selected count model on the repeated-measures counts card (E75,
  `glmm_distribution`) or on moderation and mediation with a count
  outcome (E32, `count_model` and `med_count_model`): the researcher
  chooses Poisson or negative binomial, and the help says what each
  costs (`decisions.md`, 16 November 2026). E28 keeps Poisson.
* Simple mediation's quick estimate (joint significance) is labelled
  "Validation in progress" in its choice note, the result's estimate
  notice and E10's validation note: the 16 October full run covers the
  Monte Carlo simulation only.
* Exported R scripts list the variant evidence record in a closing
  "Checks recorded for this analysis" section, which says that "no
  linked record" is not a failed check, instead of in the header before
  the code (`evidence_section()`).
* Plain wording: a number field typed with a % sign says what proportion
  to type; the non-numeric message gives a neutral example; two
  spec-check messages name the screen's goal choices instead of "goal
  type 'power'"; the paired d_z box says what d_z is; the effect-size
  help describes the rule-of-thumb source instead of discouraging it.

# powerkit 0.70.6

* The analysis list's groups sit in two columns that stand on their own
  (the first half on the left, the rest on the right) instead of a grid
  of rows. In the grid, opening a group stretched its row and left a gap
  in the other column; now each column stays packed, and on a phone the
  stacked columns keep the groups in their usual order.

# powerkit 0.70.5

* The validation note on moderated mediation with a yes/no X (tree.yaml),
  the validation log and the upstream questions give the Type I error from
  20,000 simulated studies (5.38%, about 2.4 Monte Carlo SEs above 5%,
  against 5.17% for the same Monte Carlo interval from separate OLS fits)
  in place of the older 6.7% from 3,000 studies, and call it a slight
  excess rather than consistent with 5%.

# powerkit 0.70.4

* Tools starts a replication plan again: a "Replication planner" card,
  first under "For planning", opens a new replication plan
  (`labs_replication_card()`).
* About's "What it can plan" folds the coloured list of every analysis
  that calculates, by family (`about_plans_ui()`, restored).
* The capability table on About has one row per analysis, with its usual
  name, the test versions it offers and how it runs
  (`capability_summary()`). Its search ranks rows whose name matches
  before rows whose test versions match, before rows that match only in
  their limits, so "anova" lists the ANOVAs first. The full per-choice
  table downloads as a spreadsheet (`capability_table_csv()`, readable
  column names), from a button outside the fold.
* Feedback: once a message is stored, Send becomes "Sent" and is disabled,
  and a green panel confirms it, until the message is edited (`fb_sent`).

# powerkit 0.70.3

* The local launcher (`run_powerkit.R`, `scripts/local-setup.R`) no longer
  needs compilers on Windows or macOS. CRAN keeps binaries of only each
  package's newest version, so recorded versions with a newer CRAN release
  (Hmisc 5.3-0 among twelve compiled packages, since 15 November 2026) fell
  back to source and needed Xcode, gfortran or Rtools. For each such
  package the launcher reads CRAN's release dates, picks as few weekdays as
  cover every recorded version while it was CRAN's newest, and adds Posit
  Package Manager's dated CRAN snapshots for those days as extra
  repositories. renv 1.0.3 still installs exactly the versions in
  `renv.lock`, preferring CRAN where CRAN has them; Linux is unchanged, and
  if CRAN can't be read the launcher carries on as before.
* The `run-it-yourself` check switches every compiler off
  (`R_MAKEVARS_USER`) on its clean Windows and macOS machines, so a
  package that would need compiling fails the check as it would fail a
  tester, and it lists any package installed from source.

# powerkit 0.70.2

* App styles (design review): buttons, text boxes, menus and file pickers
  share one corner radius on every screen (they kept Bootstrap's defaults
  outside the input form), and a text box's or menu's border is `#8794a6`,
  3.1:1 against white, which meets WCAG 1.4.11 (the form's `#c6cfdb` was
  1.6:1); `btn-outline-secondary` takes the app's navy; ionRangeSlider's
  shiny skin takes the app's blue, so the Tools sliders match the result
  screen's; a fold whose summary is laid out with flex (`.result-more`,
  `.result-validation`, `.card-more`, `.mismatch`, `.capabilities-fold`)
  draws its own arrow, since flex removes the browser's; the sticky action
  bar is a whole rounded bar pinned 0.6rem above the window's edge; the
  Settings and "Guess the answer first" folds centre their line; on a phone
  the "Keep this result" buttons take the full width.
* `power_curve_plot()` puts the "This analysis" label on the side of the
  point with room for it, and shortens it to the number when neither side
  has room (it ran off the edge of a phone's chart).
* The result's departures heading reads "Where Powerkit differs from other
  tools' defaults".

# powerkit 0.70.1

* Repository tidy: a stray app log removed and logs ignored; the queue
  page's opening narrative condensed, with rows for testers' reports and
  the Mac installation steps. No change to the engine or the app.

# powerkit 0.70.0

* App only: the saved things have one name each (analysis, analysis
  file, study plan, replication plan, report). No change to the engine
  or the file formats.
* App only: the top row is Power and sample size, Study plans, Tools and
  About. Labs is renamed Tools, Updates moves into About, and the
  Feedback tab gives way to the top bar's Feedback button; the old
  ?page= addresses still work.
* App only: one Share button in the top bar shares what is open (the
  analysis with its result, the answers so far, the study plan, or the
  page), replacing the separate "Copy a link" buttons. The result's ways
  of coming back are together in "Keep this result"; the documents are
  under "Write it up".
* App only: "Replicate a published finding" starts a replication plan at
  "The original study", and the whole-study route shows which route it is
  on each screen.
* App only: the app's sentences spell the name "Powerkit"; the R package
  and its code keep "powerkit".

# powerkit 0.69.4

* `repeated_ordinal_wald()` (E75, ordered categories in two or more
  groups, Wald test) tests the group-by-condition terms on their own
  degrees of freedom, (groups - 1) x (conditions - 1), rather than
  conditions - 1. With three groups the old test rejected about 17% of
  null studies at alpha .05 and overstated power; a null-rate test with
  three groups now covers it.
* `pwr_sensitivity_p2()` (E5, two proportions, smallest detectable
  effect) starts its search just past `p1`, so unequal groups no longer
  stop with pwrss's "The value of margin should be different from the
  prob1 - prob2 difference".
* The Bayes factor methods paragraphs and exported scripts call the
  Bayes factor the study should reach its evidence threshold ("the
  evidence threshold is BF10 of at least 10"), as the cards do, rather
  than "strong evidence".

# powerkit 0.69.3

* Prediction model development (E77): new design `prediction_model /
  development` and goal type `"criteria"`, the minimum sample size for
  developing a multivariable prediction model by the criteria of Riley et
  al. (2019), computed by pmsampsize's `pmsampsize()` (Suggests) for a
  binary, continuous or time-to-event outcome. Population: `metric`
  (`c_statistic`, `cox_snell_r2`, `nagelkerke_r2` or `r2`), the matching
  value, `parameters`, and `prevalence`, `mean` and `sd`, or `rate`,
  `timepoint` and `mean_follow_up`; goal: `shrinkage` (default 0.9) and,
  for a continuous outcome, `intercept_margin` (default 1.1). A
  C-statistic's conversion always uses pmsampsize's default seed (123456),
  recorded in the provenance. New file `backend-prediction-model.R`: spec
  checks, the result's `$prediction` (each criterion's sample size, the
  binding criterion, events and events per parameter), check run, R
  script and design description. Riley et al. (2019) is in refs.bib as
  `pmsampsize_method`. New validation chunk `prediction`: agreement with
  pmsampsize called directly, and the binary criteria from their closed
  forms.
* Prediction model validation (E77): template `prediction_model /
  validation`, the minimum sample size for validating an existing model of
  a binary outcome by the criteria of Riley et al. (2021), computed by
  pmvalsampsize's `pmvalsampsize()` (Suggests): precise O/E ratio,
  calibration slope, C-statistic and, given `population > threshold`,
  standardised net benefit. Population: `prevalence`, `c_statistic`,
  `lp_distribution` (`normal` with `lp_mean` and `lp_sd`, or `beta` with
  `beta_a` and `beta_b`), and optionally `oe`, `calibration_slope`,
  `threshold`, `sensitivity` and `specificity`; goal: `oe_ci_width`,
  `cslope_ci_width`, `cstat_ci_width` and `nb_ci_width` (pmvalsampsize's
  defaults). The linear predictor is simulated with pmvalsampsize's
  default seed and draws, recorded in the provenance. New file
  `backend-prediction-validation.R`; Riley et al. (2021) is in refs.bib as
  `pmvalsampsize_method`. The `prediction` chunk adds agreement with
  pmvalsampsize and the O/E and C-statistic criteria from their closed
  forms; pmvalsampsize's grid search for the O/E standard error is noted
  in docs/upstream-questions.md.

# powerkit 0.69.2

* App only, no engine change. Three findings from the 15 November 2026
  completeness review, on cards added in this round:
  - P-01: on the online app (`powerkit.local` not set), the engine's
    message for a missing optional backend no longer tells the person to
    run `install.packages()`, which nobody visiting can do there. It says
    the analysis isn't available on the online app right now and asks for
    a note through Feedback (`online_package_message()` in
    `app/routing/R/forms.R`, called by `plain_engine_message()`). A local
    copy keeps the install advice.
  - P-03: the E32 card named another card by its internal code. It now
    names the card ("Mediation when a mediator isn't a score"), and a test
    refuses an internal code in any card's text.
  - P-21: the hints under a card's name came from its `doc_name`, which a
    card with a `technical_name` never shows. E75 explained "ordinal
    outcome", and E18 "omnibus test", above names that don't contain those
    words. The hints now come from the name the card shows
    (`technical_name()`); the backend line's hints leave out the same terms.

# powerkit 0.69.1

* Bayes factor three-factor ANOVA (E56): `factorial_anova /
  factorial_three` takes `target_test > method` `"bayes_factor"`, with
  `evidence_threshold`, `prior_scale` (default 0.5) and `inclusion`, JASP's
  Bayesian ANOVA defaults. New file `backend-bayesfactor-three.R`: Spower
  runs `p_bayes_three()`, which draws equal groups across the between
  factors, each person scored in every within cell with their own level
  (correlation `r`), and scores each study with BayesFactor's
  `anovaBF(whichModels = "withmain")` (participants a random factor with
  a within factor) and bayestestR's `bayesfactor_inclusion()`; the
  no-effect side removes the effect from the cell means by the
  equal-weight decomposition. Check run, spec checks (no `eta_squared`
  metric, no sphericity correction), R script and design description. New
  validation chunk `bayes_three`.

# powerkit 0.69.0

* Replication plans and study plans, from the colleague-testing review of
  15 November 2026 (app only, apart from one message): the replication
  planner's Bayes factor goals say "Evidence, at your threshold" instead
  of "Strong evidence", and the threshold is labelled "Evidence
  threshold" with 10 as "a common threshold", as on the cards. Variation
  between studies starts at Small (tau 0.05) rather than none, a
  departure from BayesRepDesign's default recorded in
  docs/conventions.md and shown on the result; the engine's default stays
  0. The replication's alpha and power start empty with one-click
  buttons, and the planner asks for them before calculating. The
  pre-replication notes show one box per part in plain words, the
  second question folded and Karhulahti et al.'s questions in the help.
  The references are listed once, folded, with links. The result's
  headline names the belief the write-up starts on, and the table's
  caption is above it. `replication_planning()`'s threshold error is
  worded the same way.
* Study plans: each plan on the Study plans list has its own Delete
  (with the plan page's confirmation), the description saves when its box
  is left, an empty plan no longer says so twice, and a line tells a
  project file (one analysis) from a study plan (several).

# powerkit 0.68.0

* A clustered trial with a yes/no outcome (E34's cluster-randomised and
  multisite templates) can be planned by simulation as well as by
  powertools' `crt.parallel.bin()` and `multisite.bin()`: method
  `glmer_simulation` (`backend-cluster-glmer.R`) runs a Spower experiment
  that draws each group's log odds (cluster-randomised: a random
  intercept; multisite: a random effect of condition, coded +-1/2), fits
  `lme4::glmer()` and tests the condition with the Wald z test, one- or
  two-sided. It has no factor 1.2, so Known difference 16 is shown only
  for the formula, which stays the default (decisions.md, 15 November
  2026). Check runs at 400 groups recover the log odds ratio and the
  random-effect SD; the exported script reproduces the run; with full
  validation, the simulation agrees with the formula without the factor.

# powerkit 0.67.5

* The ICC on the reliability card (E69) is planned by the F test's exact
  power by default (Donner & Eliasziw, 1987): under the one-way
  random-effects model MSB/MSW is F(n - 1, n(k - 1)) scaled by
  (1 + (k - 1) rho) / (1 - rho), so power is a `stats::pf()` tail at the
  critical value scaled by the ratio of that factor under the null and the
  alternative (both tails when two-sided). New method `icc_test` (default,
  backend `stats`, function `icc_exact_power()`); `icc_walter` keeps
  ICC.Sample.Size's `calculateIccPower()` (Walter, Eliasziw and Donner's
  normal approximation). For an ICC of 0.8 against 0.6 with 3 raters,
  one-sided, the exact power needs 26 subjects where the approximation
  asks for 27. Departure 29; the schema's ICC method is now an enum. The
  exported R script for the exact route uses base R only. Tests in
  `test-backend-reliability.R` check the formula, the two-sided tails,
  agreement with 4,000 simulated studies and the script; reference
  `Donner1987_icc` added to `refs.bib` (specialist maths review, M-16).

# powerkit 0.67.4

* Bayes factor ANCOVA (E23): `factorial_anova / oneway_ancova` and
  `factorial_ancova` take `target_test > method` `"bayes_factor"`, with
  `evidence_threshold`, `prior_scale` (default 0.5), the new
  `prior_scale_covariates` (default 0.354) and `inclusion`, JASP's
  Bayesian ANCOVA defaults. New file `backend-bayesfactor-ancova.R`:
  Spower runs `p_bayes_ancova()`, which draws equal cells and independent
  standard normal covariates explaining `r2_covariates` within cells, and
  scores each study with BayesFactor's `generalTestBF(whichModels =
  "withmain")` and bayestestR's `bayesfactor_inclusion()`; the no-effect
  side with the effect removed from the cell means. Check run, spec
  checks (no `eta_squared` metric), R script and design description.
  Validation: `test-validation-bayes-ancova.R`, new chunk `bayes_ancova`,
  against every model fitted with `lmBF()` and the inclusion Bayes factor
  averaged by hand.

# powerkit 0.67.3

* Bayes factor for R-squared (E24): `multiple_regression / r2_zero` takes
  `target_test > method` `"bayes_factor"`, with `evidence_threshold` and
  `prior_scale` (default 0.354, JASP's Bayesian linear regression and
  BayesFactor's "medium"). New file `backend-bayesfactor-regression.R`:
  BayesFactor's `linearReg.R2stat()` rises with the regression's F, so the
  chance of strong evidence is the noncentral F (noncentrality f^2 n)
  beyond the F at which BF10 reaches the threshold, found by root-finding;
  the no-effect side from the central F. Check run against `lmBF()` on a
  data set with exactly the spec's R-squared; R script; spec checks. The
  schema now restricts `single_coefficient`'s methods to the four it
  supports. Validation: `test-validation-bayes-regression.R` in chunk
  `bayes`.

# powerkit 0.67.2

* `goal > unit` takes `"observations"` (E41, within-person moderation):
  for `mixed_model / two_level` without `groups_per_site`, `goal.n` then
  counts observations (people times occasions, a whole number of people)
  instead of participants. `sample_structure()` reports the unit and a
  note; `check_goal()` refuses `"observations"` on any other template and,
  newly, `"items"` on any template but `crossed_two_condition`. The R
  script's design description and sample-size comment describe occasions
  within people when the unit is observations.

# powerkit 0.67.1

* `replication_planning()` gains `original_analysis` (`"test"`,
  `"bayes_factor"`, `"posterior"`), `original_bf`, `original_prior_scale`
  and `original_prior`. A t-test's Bayes factor is read back to its t
  statistic and effect (BayesFactor's `ttest.tstat()` inverted); a
  posterior from a vague or default prior stands in for the estimate and
  standard error, and an informative prior is refused. Either Bayesian
  route leaves out small telescopes and, for a t-test, adds `bf_repeat`
  (the original's Bayes factor test repeated, under each belief) and
  `bf_null` (evidence for no effect), with bfpwr's `ntbf01()`. The result
  gains `sequential`, each belief as a design prior for
  `bayes_sequential()`, and the R script reproduces the new goals.
* refs.bib: Verhagen and Wagenmakers (2014), Ly et al. (2018, 2019) and
  McLatchie, Warmelink and Tkacheva (2020), from the published articles.
* Tests: the Bayes factor round trip; bfpwr's Bayes factor against
  BayesFactor's; the Bayesian goals against bfpwr; the script; and an
  absolute tolerance for the generic correlation gap, which a `scale`
  argument testthat 3e ignores had made unable to fail.

# powerkit 0.67.0

* `replication_planning()` gains `design = "generic"`: the goals table for
  any effect that is one number, from the original's estimate and its
  standard error (`original_se`), confidence interval (`original_ci`,
  `original_ci_level`) or test statistic (`original_statistic`), on the
  scale given by `scale` (`"none"`, `"log"` for ratios, `"fisher_z"` for
  correlations). The replication's standard error is the original's
  scaled by the square root of the sample-size ratio (BayesRepDesign's
  `se = unitSD / sqrt(n)`); small telescopes is not offered on this route.
  The exported R script reproduces the table. Tests show it equals the
  one-sample and paired routes exactly and give the size of the gap for
  two groups and a correlation, which keep their exact routes.
* forms.yaml: `replication_effects` lists every card's focal effect and
  scale for the replication goals (exact route, one effect, multi-df test
  pointed to its focal contrast, or none); the replication plan's card
  status and fields follow it.

# powerkit 0.66.9

* New template `poisson_regression / interaction` (E32): moderation of a
  count outcome, X and W each a score or a yes/no group. Spower runs
  `p_count_interaction()` (new file `backend-count-interaction.R`), which
  draws Poisson or negative binomial counts (variance mu + k mu^2) whose
  log mean is linear in X, W and X x W, fits `glm(family = poisson())` or
  `MASS::glm.nb()`, and tests the product by its Wald z test. Population
  fields `base_rate`, `rate_ratio_x`, `rate_ratio_w`, `rate_ratio_xw`,
  `dispersion` (negative binomial only), `x_prob`, `w_prob` and `r_xw`;
  methods `wald_z` (Poisson) and `negative_binomial`. The poisson design's
  `variables` block moves into `template_single_predictor_count`. Check
  run, spec checks, zero-effect check, simulated-data code, R script and
  example spec `poisson_interaction.json`. New validation chunk
  `count_interaction`: agreement with the Wald test's large-sample power
  from each model's expected information, an independent simulation, Type
  I error, and a published-example placeholder.

* New template `mediation / binary_or_count_outcome` (E32): mediation with
  a yes/no or count outcome and a mediator that is a score, X two equal
  groups or a score. Spower runs `p_mediation_yglm()` (new file
  `backend-mediation-yglm.R`), which draws M from a linear model and Y from
  a logistic, Poisson or negative binomial one, and analyses each study
  with `regmedint::regmedint(mreg = "linear")` (regression-based causal
  mediation analysis, Valeri and VanderWeele 2013): significant when the
  natural indirect effect's delta-method p value is below alpha. Population
  fields `a`, then `y_baseline`, `b_odds_ratio` and `direct_odds_ratio`
  (yes/no Y) or `base_rate`, `b_rate_ratio`, `direct_rate_ratio`,
  `count_model` and `dispersion` (count Y); method `delta_method`. Check
  run, spec checks, zero-effect check, group split rule, simulated-data
  code, R script and example spec `mediation_binary_or_count_outcome.json`.
  New validation chunk `mediation_yglm`: agreement with an independent
  simulation for a yes/no, Poisson and negative binomial outcome, Type I
  error, and a published-example placeholder.

# powerkit 0.66.8

* The model-7 yes/no-X Type I error check in
  `test-validation-modmed-binary.R` uses seed 1500 (chosen by the
  maintainer before it was run) instead of 1703, whose 1,000 null studies
  were rejected 7.5% of the time and failed the nightly run on the same
  draw every night. The rate is 5.38% in 20,000 studies; with seed 1500
  the check gives .051 against its .0707 limit.

# powerkit 0.66.7

* Two groups in a ratio other than 1 (`options > allocation_ratio`) are
  rounded to whole people at every total, as a researcher would recruit
  them: group 1 is n / (1 + ratio) rounded to the nearest person (a half
  rounds up), group 2 the rest (`rounded_groups()`). The sample size
  search now looks at every total, and the required n is the smallest
  total whose rounded groups reach the target. `route_backend()` wraps the
  backend (`rounded_ratio_backend()`): each calculation at a total runs
  the backend for that total's exact whole-group ratio (`spec_at_total()`),
  so no backend changed its maths. This replaces the 11 November 2026
  rule (a rounded decimal planned as the simplest whole split that rounds
  to it), which still moved the total in steps and could need up to about
  four people more. Against G*Power: its variance-test example at
  N2/N1 = 2 now agrees (148 + 295 = 443, was 444); for two proportions at
  N2/N1 = 2 and 95% power powerkit gives 371 (124 + 247) where G*Power
  gives 370, whose groups fall just short of the target (was 372). The
  result's `allocation` gives the groups at the total and the ratio they
  achieve; `n_step` is 1. `minimum_n()` asks each rounded group for what
  one of two equal groups needs. Spower's two-group generators get group
  2's size from the total (nudged by a relative 1e-12 so that a truncated
  product can't drop a person), and the R scripts round the same way
  (`floor(n / (1 + ratio) + 0.5)` throughout).

# powerkit 0.66.6

* New template `mediation / binary_mediator` (E39): mediation with a yes/no
  mediator, X two equal groups or a score, Y a score or yes/no. Spower runs
  `p_mediation_binm()`, which draws M from a logistic model and Y from a
  linear or logistic one and analyses each study with
  `regmedint::regmedint()` (regression-based causal mediation analysis,
  Valeri and VanderWeele 2013, now in refs.bib): significant when the
  natural indirect effect's delta-method p value is below alpha. Population
  fields `m_baseline`, `m_odds_ratio`, then `b` and `direct` (score Y) or
  `y_baseline`, `b_odds_ratio` and `direct_odds_ratio` (yes/no Y); method
  `delta_method`. Check run, spec checks, zero-effect check, group split
  rule, simulated-data code, R script and example spec
  `mediation_binary_mediator.json`. regmedint joins Suggests (sandwich and
  assertthat join renv.lock). New validation chunk `mediation_binm`:
  agreement with an independent simulation of the published formulas for
  each kind of X and Y, Type I error, and a published-example placeholder.

# powerkit 0.66.5

* `mixed_model / repeated_glmm` (E75) takes two or more groups measured
  more than once: `variables > W`, a between factor, with X within
  people, `target_test > effect` `"interaction"`, and `rates`,
  `probabilities` or `odds_ratios` given one row per group of W (one
  value per condition of X; for ordered categories the first group's
  first condition is 1). The model is `y ~ group * cond + (1 | person)`,
  the people split equally between the groups, and the test is of
  `group:cond`: simr's `fixed("group:cond", "lr" or "chisq")` for
  Poisson and yes/no, and for negative binomial counts and ordered
  categories the likelihood-ratio test against `y ~ group + cond +
  (1 | person)` or the Wald chi-square test of the interaction terms, in
  `p_repeated_nb()` and `p_repeated_ordinal()` (new argument `groups`).
  `repeated_glmm_fixef()` solves for the treatment-coded fixed effects
  that reproduce every cell; the check run, the exported script and the
  simulated-data code follow the interaction model. Spec checks refuse
  rows of the wrong length, W not between people, X not within people,
  an interaction without W and, for a sample size, groups that change
  alike. New example spec `repeated_glmm_interaction.json`; the `glmm`
  validation chunk adds four interaction cases against a separately
  written simulation and a Type I check.

# powerkit 0.66.4

* Mediation with X in three or more groups is a new template,
  `mediation / multicategorical` (E42): X categorical with at least three
  levels, dummy-coded against the first; `population > metric`
  `"standardised"` with `m_differences` (each later group's Cohen's d on
  M, its path a_j), `b` (the within-group path M -> Y, between -1 and 1)
  and optional `direct_differences`; `target_test > path` `"X->M->Y"`,
  `method` `"monte_carlo_ci"` and `group` (`"all"`, the default, or one
  later group). Each study is drawn in equal groups and fitted by
  `lavaan::sem()`, and each tested relative indirect effect a_j * b gets a
  Monte Carlo percentile interval from `manymome::do_mc()`'s draws, in
  Spower running powerkit's experiment `p_mediation_mcx()`, since
  power4mome's `x_fun` can't draw the dummies of one factor. With `group`
  `"all"` a study counts only when every interval excludes 0. New backend
  file `backend-mediation-mcx.R`, with a check run recovering every path,
  an R script that reproduces the run exactly (the data are drawn before
  the fit, so lazy evaluation inside lavaan can't reorder the random
  numbers), simulated-data code and spec checks (fewer than three groups,
  mismatched lengths, an unknown group, reliability). The group split
  rule asks for a multiple of the number of groups. Citations name lavaan
  and manymome when a Spower run uses them; Hayes and Preacher (2014)
  joins refs.bib. New validation chunk `mediation_mcx`
  (`test-validation-mediation-mcx.R`): agreement with an independent OLS
  simulation for one group and every group, and Type I error.

# powerkit 0.66.3

* A Greenhouse-Geisser or Huynh-Feldt corrected F test whose effect is
  not spherical (Greenhouse-Geisser epsilon below 1) is simulated by
  default with `Superpower::ANOVA_power()` (Departure 28). Superpower's
  `ANOVA_exact()` multiplies the noncentrality and degrees of freedom by
  epsilon. That is an approximation, which missed the corrected test's
  simulated power by -3.2 to +3.3 points (`docs/validation-log.md`,
  14 November 2026). It stays available with `options > method =
  "exact"`, and it still finds the smallest detectable effect: the
  backend's new `sensitivity_method`. The backend reads the population
  epsilon from afex's sphericity corrections on the exact dataset
  (`superpower_gg_epsilon()`). The MANOVA approach is still reported
  beside the simulated test, from the exact dataset. Spherical designs
  and uncorrected tests are unchanged.
* App: the one-way repeated-measures, mixed and two-factor within cards
  start "How power is worked out" at simulation once the SDs or
  correlations differ and a correction is chosen (`gg_method`). The
  exact dataset, chosen or used for the smallest detectable effect,
  puts a warning above the answer; Departure 28 is listed when the test
  is simulated. Departure 3 is no longer listed for a simulated ANOVA.
* The nightly mixed-design GG failure is explained by the approximation
  above. The binary-X moderated-mediation null failure comes from its
  fixed seed: the true rate is 5.38% in 20,000 studies.
  `docs/upstream/superpower-gg-grid.R` is the independent check.

# powerkit 0.66.2

* The same people measured more than once with a count, yes/no or
  ordered-categories outcome are a new template, `mixed_model /
  repeated_glmm` (E75): `population > metric` `"rate"` (with `rates`),
  `"probability"` (with `probabilities`) or `"proportion"` (Y
  categorical, with `category_probabilities` for the first condition and
  `odds_ratios`, the first 1), `sd_person`, `measurements` (default 1) and, for a
  negative binomial count, `dispersion` (variance mu + k mu^2); X a
  within or between factor with two or more levels; `target_test >
  effect` `"condition"`, `method` `"likelihood_ratio"` (default) or
  `"wald"`. The model is `y ~ cond + (1 | person)`: Poisson and logistic
  through simr's `makeGlmer()` and `powerSim()` (`fixed("cond", "lr")` or
  `"chisq"`); negative binomial through Spower running powerkit's
  experiment `p_repeated_nb()`, lme4's `glmer.nb()`, since simr has no
  negative binomial family; ordered categories through Spower running
  `p_repeated_ordinal()`, ordinal's `clmm()` (logit link, proportional
  odds), with the likelihood-ratio or Wald chi-square test of cond.
  ordinal joins Suggests. New backend file `backend-glmm.R`;
  `simr_model()` accepts a family. Spec checks refuse one measurement per
  person between people, and one yes/no answer per condition (McNemar's
  test or Cochran's Q), and category shares that don't add up to 1. The
  check run recovers each log rate (or odds) ratio, the person SD, the
  overdispersion and the thresholds. The R script and the simulated data
  set cover all four models. Validation:
  `test-validation-glmm.R` (chunk `glmm`).

# powerkit 0.66.1

* The Bland-Altman limits of agreement are a new template,
  `reliability / bland_altman` (`population > metric` `"bland_altman"`,
  with `bias`, `sd_difference` and `margin`; `target_test > effect`
  `"limits_of_agreement"`, `method` `"mover"` (default),
  `"bland_altman"` or `"lu_formula"`, and `agree_level`, default 0.95).
  The simulated methods run powerkit's experiment `p_bland_altman()` in
  Spower, analysing each study with SimplyAgree's `agreement_limit()`
  (its `alpha` given alpha / 2, so the outer bounds are those of
  two-sided 1 - alpha intervals); `"lu_formula"` is SimplyAgree's
  `blandPowerCurve()`, clipped at 0. New backend file
  `backend-agreement.R` (backend name "SimplyAgree"). SimplyAgree joins
  Suggests and `renv.lock` (with patchwork). Planning for the simulated
  MOVER analysis rather than Lu et al.'s formula is Departure 27. Spec
  checks refuse limits that already reach the margin, and a calculation
  method that doesn't fit the chosen test version. The check run
  recovers the bias, the SD of the differences and the upper limit. The
  R script reproduces both routes. `refs.bib` gains SimplyAgree's paper
  (`SimplyAgree_method`), Bland and Altman (1999), Zou (2013) and Lu et
  al. (2016), the last cited for the formula route. Validation:
  `test-validation-agreement.R` (chunk `agreement`).
* In the app, `simulations > method_routes` accepts a list of test
  versions (E69's two simulated ones).

# powerkit 0.66.0

* `write_study_plan()` takes an optional `replication` list, the app's
  record of a replication plan (the pre-replication notes', the
  planner's fields and the original's card), kept as given;
  `read_study_plan()` returns it as `replication` (`NULL` when absent).
  Absent, it is not written.
* App: replication plans (queue item 23). A replication plan is a study
  plan with a `replication` record, started from the Study plans page,
  Labs or the input screen's signpost. Its page holds the
  pre-replication notes and the replication planner's sections, which
  leave Labs (`R/study-plan-replication.R`, `replication_notes_ui()`,
  `replication_planner_sections()`). The original's design is found
  with the design finder's questions and planned on its card, whose
  effect fields are labelled as the original's and whose result joins
  the plan. The write-up adds the original's analysis as its card
  planned it, and Download everything adds the write-up. With no
  analysis yet, the plan is saved as the Labs planner's file with the
  record beside it, so the previous version opens it; files the Labs
  planner saved open as new replication plans. No calculation changes.

# powerkit 0.65.5

* Yuen's trimmed-means tests are a test version of the two-group and
  paired t-tests (`target_test > method` `"yuen"` on templates
  `independent_t` and `paired_t`), simulated with Spower by powerkit's
  experiments `p_yuen()` and `p_yuend()`, which call WRS2's `yuen()` and
  `yuend()` (WRS2 joins Suggests). New spec fields: `target_test > trim`
  (default 0.2, WRS2's default) and, for the paired version,
  `population > r`, the correlation between the two measurements, which
  it needs because it trims each measurement separately. The two-group
  version takes `score_shape` and `sd_ratio` as the Brunner-Munzel test
  does. The check run recovers d (or d_z), the SD ratio and the
  correlation, the last with a standard error from r's influence
  function so that heavy-tailed scores don't fail it. The R script and
  the simulated data set cover both versions. Validation:
  `test-validation-yuen.R` (chunk `yuen`).

# powerkit 0.65.4

* App: cards and input screens tidied (queue item 13, layout part). An
  in-progress card says "Validation in progress" once, in its facts, with
  the note below headed "Checks so far" (it said it three times); the
  input screen shows the label as one line with how far the checks got
  behind its info button. With explanations off, a group's info button
  sits beside its heading instead of repeating the heading as a link, and
  a choice's note is labelled "About this choice". The in-progress label
  is amber everywhere (it was blue on the input screen and the analysis
  list, amber on the card), a card's points use the same bullets as
  "What you'll need", and glossary terms read "term: meaning" without a
  space before the colon. Styling and labels only; no calculation changes.

# powerkit 0.65.3

* `write_study_plan()` takes an optional `guided` list, the app's record
  of a guided whole-study plan, kept as given; `read_study_plan()` returns
  it as `guided` (`NULL` when absent). Absent, it is not written.
* App: "Plan my whole study" joins a study plan. When the guided route
  first reaches its list of analyses it fills the plan whose "Add an
  analysis" was pressed, or makes "Whole-study plan, <date>"; the guided
  record (now with the last whole-study run's summary) is kept in the
  plan and updated as the guided plan changes, and each analysis
  calculated from it joins the plan with the guided plan's role. The
  plan's page shows the guided plan, its last whole-study result and
  "Open the guided plan". "Save this plan" and its link on the guided
  screens save the study plan. A plan with a guided plan but no
  calculated analysis is saved as a guided-plan file carrying the plan's
  id, name and description, so the previous version still opens it; an
  older guided-plan file opens as a new whole-study plan.

# powerkit 0.65.2

* App: each study plan has an overview (its analyses counted by role) and
  "Download everything (.zip)" (`R/plan-bundle.R`): the plan file, written
  first and checked for in the finished zip; a study-wide planning document
  as Markdown and Word (the plan's name and description, a table of
  analyses with role, N, unit, target and backend, the largest comparable
  N or why there is none, joint power when it was calculated for the plan
  as it stands, each card's methods paragraph, and the references merged
  from the results' own citations); `references.txt`; and each analysis's
  own "Download everything" under `analyses/`, made from its saved spec
  and result without recalculating. Opening the zip opens the plan file at
  its top. `planning_methods_text()` gives a card's full methods paragraph
  on its own, and the Word documents now keep Markdown tables.

# powerkit 0.65.1

* New template `basic_test/repeated_measures_correlation` (card E76): the
  repeated-measures (within-person) correlation of Bakdash and Marusich
  (2017), for two scores measured together on several occasions. Power is
  a Pearson correlation's at the effective sample size N(k - 1) + 1, the
  method rmcorr's documentation gives, computed by the exact distribution
  of r (`pwrss::power.exact.onecor()`), as for the correlation card (new
  `backend-rmcorr.R`). Sample size (number of people), power and the
  smallest detectable correlation; the exported script reproduces each.
  Checked against `pwrss` directly, rmcorr's documented example (0.8159
  against its Fisher's z 0.8157), and simulated studies analysed by
  `lm(y ~ person + x)`, with the Type I error (new validation chunk
  `rmcorr`). New reference `Bakdash2017_rmcorr`.

# powerkit 0.65.0

* `write_study_plan()` takes optional `id`, `name` and `description`, and
  keeps each analysis's `plan_role` (`"primary"`, `"secondary"` or
  `"check"`) and `plan_note`; `read_study_plan()` returns them (`roles`
  and `notes` have one element per analysis, `NA` where absent). Absent
  fields are not written and the format version is unchanged, so a file
  saved now opens in the previous version, which ignores them.
* App: several named study plans (`R/study-plans.R`). A Study plans page
  (`?page=plans`, a tab hidden from the tab row) opens from the top bar
  and lists every plan kept in the browser; each plan has a page with its
  name, description, largest comparable N, joint power where offered, and
  each analysis with a role, a note, Open and Remove. Opening an analysis
  restores its card, answers and saved result as a project file does; a
  changed result offers "Update it in the plan" or "Add it as a new
  analysis". The browser keeps one key per plan
  (`powerkit-study-plan:<id>`) and an index (`powerkit-study-plans`)
  within a 3 MB budget; the old single plan becomes "My study plan", and
  its key is removed only after the new one is written. Opening a plan
  file never overwrites a plan: a different version with the same id is
  kept beside it. Each plan shows whether it has been saved to a file,
  the top bar marks unsaved plans, and the app asks the browser for
  persistent storage (`navigator.storage.persist()`).

# powerkit 0.64.0

* No developer-facing changes; see the Updates entries.

# powerkit 0.63.0

* Mediation and moderated mediation (power4mome): the Monte Carlo interval
  of each simulated study's indirect effect, index of moderated mediation or
  difference between conditional indirect effects is computed directly from
  manymome's own draws (`fast-mediation-test.R`), with manymome's percentile
  rule (`boot::boot.ci(type = "perc")`). Every replication's estimate,
  interval and decision is the same as manymome's (to about 1e-17;
  `test-fast-mediation-test.R` checks nine designs), and each simulated
  study is 3 to 7 times faster, because manymome's general code formats
  labels for every draw. Bootstrap intervals and OLS fits use the original
  tests unchanged. The slowness is raised with manymome's author
  (`docs/upstream-questions.md`, power4mome question 7).

* App: the result screen separates keeping a result from the documents
  made from it (`R/keep-result.R`). "Keep this result", at the foot of
  the answer card, holds Save project file (now the screen's primary
  button), Copy a link and Add to my study plan, with a status that
  changes from "Not saved yet" once one is used; "Documents for your
  study" holds the planning document, the R script, citations and a new
  "Download everything (.zip)" (project file, planning document as
  Markdown and Word, R script, citations, the simulated data set where
  there is one, and a README). "Open a saved or shared project" accepts
  that zip and opens the one project file inside it. The last current
  result is kept in the browser's local storage beside the autosaved
  draft, and the "Continue your plan?" offer brings the result back when
  it matches the draft's answers; the browser asks before leaving a
  result that hasn't been kept. No engine change.

* The design schema's description no longer lists an AI assistant among
  the front doors that write a spec; the planned assistant is dropped
  (docs/decisions.md, 13 November 2026). No change to the schema itself.

* Cross-lagged panel (RI-CLPM): a design with reliability below 1 no
  longer stops with a check-run error. The check run compared the lagged
  effects recovered from scores with measurement error, which powRICLPM's
  fitted model attenuates by design, with the error-free population
  values. It now runs on error-free scores (reliability 1), which checks
  that the population reaches powRICLPM as specified; power is still
  simulated at the reliability entered. New test at reliabilities 0.9
  and 0.8.

* App: "Copy a link" beside each save button (project, study plan, the
  whole-study plan and unfinished drafts) puts the same text the button
  downloads, compressed with the browser's CompressionStream
  (deflate-raw, base64url), into the link's fragment (`#shared=1.`).
  Browsers don't send the fragment to the server, so nothing about the
  study reaches the host's logs or any store. Opening the link unpacks it
  in the browser, clears it from the address bar and passes the text to
  the same reader and checks as "Open a saved or shared project"
  (`open_saved_file()` in app.R, `R/share-link.R`). Links over 60,000
  characters are refused in favour of the file; unpacking stops at 5 MB.
  No engine change.

* Known difference 16 is recorded and tested: powertools' `crt.parallel.bin()`
  and `multisite.bin()` multiply the variance of the log odds ratio by an
  unsourced 1.2, so a clustered yes/no design asks for about a sixth more
  groups than a `glmer()` simulation needs (28 against 24 groups in the
  example). `test-backend-powertools.R` shows the size.
* Known difference 17 is recorded and tested: the three-way interaction's
  fixed-model formula (`power_interaction_3way_r2()`) gives about 4 points
  more power than simulated studies with random predictors at the example's
  N (853 people: 80% against 76%; about 940 needed).
  `test-backend-three-way.R` shows the size.
* Cronbach's alpha: `docs/conventions.md` records that statpsych's formula
  plans Bonett's test about a point below its target power at typical sizes
  (84.1% at the example's 139 for 85%).

* Every change that reaches main now gets a version number. Each pull
  request that writes a change note runs `scripts/close-batch.R` (`minor`
  for the first of a batch of features, `patch` otherwise) as its last
  commit, and `test-repo-consistency.R` refuses a branch that leaves
  notes without a number. Previously notes waited on main until a batch
  closed, so the app could change while its version stayed the same.

* Welch's one-way ANOVA (`target_test > method = "welch_f"`) is worked out
  by Levy's (1978) noncentral F approximation in base R's `stats::pf()`
  (new `backend-welch-anova.R`), as Jan and Shieh (2014) recommend and
  program it, instead of by simulation: power, sample size and the
  smallest detectable effect come at once and have no Monte Carlo error.
  Spower's simulation stays available with `options > method =
  "simulation"`. The approximation reproduces Jan and Shieh's published
  Levy powers (Tables 1 and 2) to four decimals, and agrees with Spower's
  simulation and with separately generated `stats::oneway.test()` studies
  within .01 plus Monte Carlo error (`test-backend-welch-levy.R`, the
  `welch_spreads` validation chunk). The exported script computes it in
  base R. New reference `Jan2014_welch_anova`.

# powerkit 0.62.0

* App: the top bar's buttons ("Copy page link", "Feedback on this
  screen") show a focus ring when reached by keyboard, and the "Tip:
  press 1 to N" line under the finder's answers has enough contrast
  (WCAG AA). The repository's accessibility audit script
  (app/routing/walkthroughs/accessibility.js) follows the current
  finder again (the aim question first, the analysis list without
  screening questions, names opened before filling them) and runs end
  to end with no axe-core violations at 1000px and 375px.
* App wording (review S-21): the About page says powerkit doesn't use AI
  when you use it (every calculation is a package's or a documented
  implementation, the write-up fixed wording); observed power is the
  last source of an effect size, and its warning points to where the
  expected effect comes from; the Labs learning-aid line is shorter.

* Unequal groups: a group-size ratio typed as a rounded decimal (0.67, 0.33, 1.37) is now planned as the simplest whole-number split that rounds to it (2 : 3, 1 : 3, 19 : 26) when the exact split would need a step above 50 in the total sample size. Taken exactly, 0.67 is 67 : 100, so only multiples of 167 were searched and the two-group t-test returned 167 people where about 133 are needed; it now returns 135. Applies to every two-group design with `options > allocation_ratio`. The result carries the split used (`allocation`), and the app states it on the result and in the methods paragraph.
* Non-inferiority t-tests (one sample, paired, two groups) are planned as the one-sided t-test of the difference from minus the margin, with the margin fixed in the outcome's units, as G*Power's shifted-null t-tests are. pwrss's `margin` argument, used before, fixes the margin in SD units and gave sample sizes about two too small (one sample, margin 0.3, one-sided alpha .025, 80% power: 88, now 90). Checked against pwr's one-sided t-test. Sample sizes for these three designs rise slightly; two proportions are unchanged.
* A sample size search whose power does not rise with the sample (a one-sided test pointed away from the effect, or a zero effect) now says that no sample size reaches the target, instead of suggesting a larger sample might.
* Precision planning: `template_precision_one_group` and
  `template_precision_paired` accept `goal.assurance`, which
  `MBESS::ss.aipe.sm()` has always supported; the schema refused it, so the
  app's starting settings for those two estimates failed.
* App: exports no longer require a written effect-size justification
  (the write-up records that none was given); the run button is
  "Calculate"; Welch's t-test gets the explore panels; a form-level check
  catches partial eta-squared with a test version other than the
  classical F; whole-number percentages get a specific message.
* `effect_justification.type` accepts `convention` (a benchmark such as
  Cohen's small, medium or large), with advice from `validate_spec()` that
  a convention is not evidence about the effect (Lakens, 2022).
* App: the study plan is reachable from the top bar on every screen and
  kept in the browser's localStorage in the study-plan file format;
  results are cached per session by the spec without its free-text
  answers, so a text-only edit reuses the result (with the spec hash
  recomputed for the spec as saved).

* App: the Bayes factor switch ("I'll analyse with Bayes factors") moves
  from the start screen to the top of "I know my analysis", where it
  narrows the list to the designs with a Bayes factor version, and to the
  first question of "Help me choose". Its effect on a card is unchanged.

* App: the claim ("How many tests does your conclusion rest on?") is asked
  in the study section of the input screens rather than under Settings,
  and gains a choice for several claims from a related group of tests,
  corrected as a group by Bonferroni's division of alpha, for the
  error-statistical view (Mayo, 2018). Screens opened from a study plan
  say the plan sets the claim.

* App: `usual_test_line()` gives Student's answer beside a Welch's t-test
  result; `alpha_cost_line()` gives the sample size at alpha .05, .01 and
  .005 for formula-based basic tests; the justified-alpha goal no longer
  asks for alpha (0.05 is passed for the comparison row); Cohen's f is
  named on the ANOVA forms' conversion choice; evidence panel, Bayes
  add-on, single-study and meta-analysis advice, Bayes threshold labels
  and the between-study variation help and table are reworded.

* Pearson's correlation (`basic_test / correlation`) is computed from the
  exact distribution of r by `pwrss::power.exact.onecor()`, as G*Power,
  for power, the sample size, the smallest detectable correlation (searched
  with the same call) and a justified alpha. `options >
  correlation_formula = "fisher_z"` keeps `pwr::pwr.r.test()`. A
  correlation with `population > tau` stays on Fisher's z. The exported
  script calls the same function. Departure 10 is retired.

* App: results arrive sooner. The warm spare R process now runs one
  small example while it waits, so the spec checker (the JSON schema,
  compiled in V8) and Superpower's first-call setup are ready before a
  calculation starts; they took 1.3 of the 1.4 seconds of a t-test's
  sample size in a fresh process. A sample-size search that takes more
  than a second (Superpower's ANOVAs, InteractionPoweR) now shows its
  result first, with "Working out the sample sizes for 80%, 90% and 95%
  power" where the comparison table goes; the table's two further
  searches run next in the background and fill it in. On the example
  values, a t-test's answer came in 0.9 seconds instead of 2.1, and the
  2 x 2 mixed ANOVA's in 2.5 seconds instead of about 7. Welch's ANOVA
  (the one-way ANOVA's default), the trend test and two paired variances
  have usual run times (forms.yaml, `simulated_times`), so their progress
  bars estimate and say how long the run usually takes.

* App: each field shows one line of help, its prompt or the first
  sentence of its help (`help_lead()`, `help_sentences()`), and keeps the
  rest, the input guide and the starting value's source behind an info
  button beside its label (`field-more`), closed in both explanation
  modes. With explanations off the line folds too. A reason field for the
  write-up (`*_reason`) is one closed "Add a reason for the write-up"
  line.

* App: "How many things did you vary or compare?" (F1) asks how many
  groups for people measured once, under "One thing", and offers the
  several-outcomes designs under "Several outcomes at once", so F2 is
  no longer its own screen for them; options with a `group` in
  tree.yaml are shown under small headings (`choice_groups()`). The aim
  screen leads with "Test a prediction"; the screening warning under it
  is removed. Question cards align to the top, a card under the pointer
  when a screen opens isn't highlighted until the pointer moves, and the
  answers trail shows answers only.
* App: the analysis list shows its groups in two columns at desktop
  width and one closing line for both ways out. The search ignores
  apostrophes, and more cards carry the names researchers search for
  (Cohen's f, f squared, mixed ANOVA, chi-square, difference between
  correlations). "Go-between" is "mediator" throughout.

* App: a select field with `buttons: true` is shown as a row of buttons
  over its hidden menu (app/routing/R/choice-buttons.R), with short
  titles from `button_labels`; used for the goal (`goal_button_labels()`)
  and the test's direction. The "still needed" line names the first
  empty answers (`needed_name()`, `data-needed-name`). The effect
  section's groups use the standard card style, and its two helpers are
  plain lines. With explanations off, info buttons not beside a field's label
  show their label as a small link (`data-label`). The settings summary uses short names.

* App: opening a Labs tool straight after the Labs tab (the two changes
  reaching the server together) now records the Labs menu as its own
  history entry, so the browser's Back button returns to the menu rather
  than leaving Labs.

* A MANOVA (`template` "manova") can be given by Pillai's V
  (`population > metric` "pillai_v", `population > pillai_v`) instead of
  the groups' means. Power, the sample size and the smallest detectable V
  are computed by Faul, Erdfelder, Lang and Buchner's (2007, refs.bib
  Faul2007_gpower) formula, Table 5, Pillai's V with the O'Brien and Shieh
  algorithm: f^2(V) = V / (s - V), F with a c and s (N - r - a + s)
  degrees of freedom and noncentrality N s f^2(V)
  (`pillai_backend()`). It agrees with Spower's simulation of the same
  MANOVA from means whose population V is known, and with two groups it
  equals the exact Hotelling's T-squared (`test-backend-pillai-v.R`). The
  exported script reproduces it with base R, and the citations export
  names the paper as the formula's source. `pillai_v_from_means()` gives
  the population V of a table of means.

* Simple mediation (one mediator, `template` "process_4") gains a quick
  estimate: `target_test > method` "joint_significance", the test that
  counts the indirect effect when both paths are significant, with power
  from pwrss's `power.z.mediation(method = "joint")` formula. It is
  instant and gives a sample size, which the simulated Monte Carlo
  interval cannot do in the app. It is optimistic: with paths of .3 and
  N = 100 it gives 75.0% power, against 72.4% for a simulation of the
  joint-significance test with regressions and 71.1% for powerkit's
  simulated Monte Carlo interval (2,000 replications). powerkit passes R-squared of Y with the
  2 a b c' term, which pwrss's default leaves out.

* Minimum-effect tests on the one-sample, paired and two-group t-tests are
  now planned as the test researchers run, `t.test(mu = margin)` (a
  central t shifted by the smallest effect of interest), as
  non-inferiority tests already are: pwrss's `power.t.student()` receives
  the effect minus the margin. pwrss's `margin` argument, used before,
  tests a margin fixed in SD units and asked for a few more people (282
  rather than 278 for d = 0.5, a margin of 0.2 and 80% power). Two-sided
  tests add the far tail from pwr's one-sided t-test. The smallest
  detectable effect is found by root-finding, and the R script reproduces
  every goal. Known difference 10 is retired.

* App: the moderated regression cards (E9 and E15) no longer stop with
  "An error has occurred" when the sample size or power is calculated.
  The check that offers to verify a smallest-effect result read a field
  that those results hold as a bare value.

* Engine: `convert_effect()` and a spec's `effect_justification >
  conversion` take Cohen's f-squared (`from: "f2"`) for multiple
  regression: into R-squared (`r2_zero`), the partial R-squared
  (`single_coefficient`), or R-squared with all the predictors given
  `population > r2_reduced` (`r2_increase`), with effectsize's
  `f2_to_eta2()`. New argument `r2_reduced`.
* App: the regression card (E24) offers "As Cohen's f-squared, as in
  G*Power" for the sample size and power goals; the result and write-up
  show the conversion.

* The design finder's "Replicate a published finding" asks the original
  study's design instead of opening the Labs replication planner, which
  covers four designs. The card it ends on says how to plan the
  replication: the planner's designs (two groups, one sample, pairs and a
  correlation) link to it on the same design, and every other card plans
  for a significant result again, with the effect's source starting as an
  earlier study (app only).

* App, Labs replication planner: section 1 has a "Show the sample size
  to replicate it" button, so a sample size comes before any choice of
  goal or belief, and the result opens with one sentence giving the
  sample size for a significant result again in the original's
  direction, if the true effect is as large as reported and if it is
  shrunk towards zero. The numbers are the goals table's own first row;
  the table, the other goals and the beliefs follow unchanged.

* Welch's t-test with equal groups now reports its critical effect size
  (the smallest observed d that would be significant). It is Student's
  value, which Welch's test gives exactly when the two groups' observed
  SDs are equal, and is stated as such; unequal groups still give none.
* Welch's t-test needs four people in the smaller group (eight in all
  with equal groups), so that pwrss's `power.t.welch()` always has the
  three degrees of freedom it needs; a smaller sample is refused in plain
  English instead of failing inside pwrss.
* App: the smallest-effect result says beside it which observed effect
  would be significant in any one study; factorial sample sizes say they
  are whole groups, where G*Power's total can be a few lower; the ANCOVA
  result shows that Shieh's method differs from G*Power's (Known
  difference 15); an empty "How you adjusted it" says where the box is
  and why it is asked.

* App: the result's answer card says the answer once. The plain reading
  is the headline's second sentence (`reading_sentence()`); the sample
  size at other target powers and significance levels is a small table
  (`comparison_ui()`, from the numbers `cost_line()` and
  `alpha_cost_line()` now attach to their sentences); the usual tool's
  answer, the power reached, the effect size's source and the method
  note share one "Details" paragraph (`result_details_ui()`). "How it was
  calculated" keeps the checks and the differences from the usual tools
  visible and puts the values, seed, technical details, versions and
  spec under one "Technical records" fold. The downloads are one primary
  button and a row of equal ones with a line each; the simulated data's
  note is one line with the rest folded. After calculating, focus moves
  to the "Your result" heading.

* App: no route through the design finder quietly drops what the user
  said. A card reached with the aim "Show there's no meaningful effect"
  that has no equivalence test says so at the top, and the equivalence
  card says when the design described isn't one it covers. Cards built
  for a score (growth curves, interrupted time series, cross-lagged
  panels) name a yes/no, count or rating outcome they can't take, as does
  the cluster card for ordered categories and McNemar's card for three or
  more conditions; such a card is headed "The closest analysis powerkit
  has". "Plan my whole study" says when the Bayes factor switch is on
  that its plan and simulation use p-values, and gives the right reason
  when an aim leads to one card. Counts and ratings over many trials go to
  the repeated counts card (E75). The safety net offers search and the
  methods map; cards without the smallest-effect goal say so for a fixed
  sample; E24's goal label no longer refers to an option it lacks; the
  precision card lists all its estimates and says it assumes separate
  people.

* App: shorter field help for power, alpha and test direction; default
  notes shown only for pre-filled numbers; a `fold` field attribute puts a
  rarely changed field under a closed line (the Welch SD ratio and
  between-study variation); the card's other versions are folded.

* App: with an SD per condition or a correlation per pair, the one-way
  repeated-measures, mixed and two-factor within forms default to the
  Greenhouse-Geisser correction (Departure 26 in `docs/conventions.md`);
  choosing no correction shows a warning above the answer. The engine's
  handling of a spec without `target_test > correction` is unchanged.

* App: the start screen opens with a title and a one-sentence introduction, gives the three routes more room, and moves the saved-project panel, the Bayes mode switch (its explanation behind "What is this?") and the local-download link into one row under a divider. The step bar is hidden on the start screen, only "Help me choose" carries a tag, and the header switch reads "Show explanations".

* App: table inputs (means, SDs and proportions on E6, E20, E21, E23,
  E47, E55, E56 and E59) are entered in a labelled grid
  (app/routing/R/table-grid.R). Rows and columns are named from the
  fields in `rows_from` and `cols_from`, with counts expanded as
  `expand_level_counts()` does and two-factor rows named as
  combinations. The grid writes the same comma-and-line text into the
  field's text box, which the server still reads, so validation, drafts
  and exports are unchanged; "Type it as text instead" shows the box. The
  label names what goes in; the line-by-line layout is shown only with
  the text box. Each grid has an example and, for means, a line on why
  powerkit asks for means.
* App: a table field with an `alternative` (forms.yaml on E6;
  `with_eta_squared()` on the ANOVA and ANCOVA cards) shows a link beside
  the grid that sets the card's effect-size choice to Cohen's w or
  partial eta-squared, which was otherwise offered only as a choice under
  "Units of the means".

# powerkit 0.61.3

* Explanations-off now puts routine field help, default provenance, group notes and basic result interpretation behind native, named info disclosures. Keep errors, required units, selected methods and scientific warnings visible; preserve input values and active error descriptions when help toggles. Add concise shared field/group labels without changing spec metadata or calculations.
* Replace the solitary 80% power shortcut with equally styled 80%, 90% and 95% examples, with a blank target, editable values and guidance on missed-effect consequences, resources and the conventional status of 80%.

# powerkit 0.61.2

* Clarify that an attrition percentage adds a recruitment buffer rather than modelling missing data, and retain this limitation in the result and copied methods. Correct input guidance that treated small pilot estimates as necessarily inflated; describe uncertainty and selection without an automatic halving rule. No attrition formula, effect value or default changes.

* Corrected count-test sample-size searches now confirm candidate integer sample sizes using fresh simulation, retaining failures as unsuccessful studies. A one-sided binomial lower bound must reach the target; a 1% error budget covers at most ten candidate checks. The search increases N or refuses a recommendation rather than trusting a smooth fitted crossing. Record and replay all confirmation draws, distinguish checked from minimum N, retain historical warnings, and compute recruitment from the confirmed N.

# powerkit 0.61.1

* Build deployment commits with a temporary Git index from checked main plus the pinned generated manifest. Preserve prior deployment ancestry without switching or cleaning the build checkout; test staged/untracked build edits and manifest lifecycle. Push the explicit commit to the deployment ref with a normal fast-forward push.

* Prevent phone form action bars from obscuring inputs and value-shortcut buttons; use normal document flow below 576 pixels and keep shortcut touch targets at least 44 pixels high. Desktop sticky actions are retained.

* Surface known corrected-ANOVA and binary-X moderated-mediation limitations before numerical inputs are complete and before result headlines; retain these notes in copied methods and the lay planning text. Keep bootstrap evidence scoped and preserve all statistical methods/defaults.
* Correct power help on mixed significance/Bayes-factor forms, add an explicit 80% shortcut without pre-filling the target, and explain the paired-change-SD route when a correlation is unknown.
* Check eleven common form-to-backend analysis identities and add browser checks for incomplete-input warnings, compact mode, mobile paired inputs and regression prerequisites. These checks are not new scientific validation.

# powerkit 0.61.0

* Add curated conventional display names for all analysis entries and families. Compact mode removes duplicate subtitles, uses the same short names on cards/forms/recent entries, and retains status, assumption guidance and unchanged test identifiers/defaults.

* Add explicit continuity-corrected two-proportion and 2 by 2 Pearson chi-square variants via Spower/base R, with attempted-study failure accounting, matching standalone exports, scoped independent validation and plain-language analysis choices. Preserve uncorrected defaults and reject unsupported corrected sensitivity/formula plans.
* Include the OLS-bootstrap example in the zero-effect fixture registry used by CRAN quick tests.

* Restrict paired/mixed-card crossover claims to their actual analysis scope. Remove the unvalidated one-df/close-approximation assurance; surface the limitation before calculation and state omitted period/sequence/carry-over terms in paired methods. No new crossover computation or formula is introduced.

* Default new all-tests-required plans to the existing unknown-dependence union-bound target. Explicit and historical saved independence plans retain their meaning.
* Show selected-spec evidence before calculation; incomplete inputs show an explicit pending state. No evidence status is upgraded.
* Expose the unresolved corrected-ANOVA discrepancy and add a matched fixed-N simulation handoff; interaction sensitivity also hands the proposed effect to its supported simulation route.
* Archive four independent corrected-count fitted-N checks. Warn that smooth fitted power and its interval do not cover all discrete-test approximation error, and offer a fixed-N check.

* Correct overgeneralised Welch/Student and interaction-method guidance, identify analytic sensitivity as an approximation, and clarify individual versus family-level power. No engine calculation, benchmark or saved-plan default changes.

* Archive the completed OLS/percentile-bootstrap null calibration: 2 PASS and 1 direct-reference TODO SKIP, with frozen source identities, exact settings and uncertainty. Link only the two N=250/B=1000 scenarios; guard other counts, targets and path models. Existing ML/Monte-Carlo findings and published references remain unresolved.

* New ordinary t-test and Pearson correlation plans start without between-study variation. Nonzero variation remains an explicit optional scenario; stored assumptions and engine formulae are retained. Explain averaged significance and display scenario power at the exact analysed sample size.

* Add an explicit OLS/casewise-percentile-bootstrap mediation method through power4mome and lmhelprs, alongside the existing ML Monte Carlo and ML bootstrap methods. Expose selection/resample counts on applicable forms and record the actual analysis in results, methods and standalone exports. Bootstrap jobs use the local script, which now saves a reopenable app project; fix restoration of the supported longer simulation routes. Add paired independent regression references and scoped null-calibration checks; do not claim equivalence to every PROCESS option or upgrade evidence badges.

# powerkit 0.60.1

* Recover interrupted local package downloads with bounded per-file retries, a built-in downloader and alternate public CRAN mirrors, retaining lockfile versions and normal archive/certificate checks. Apply recovery to project bootstrap and launcher setup. Check the engine install exit status and version before writing its completion stamp.
* Record a 20,000-study independent mixed-ANOVA GG investigation, with same-data afex agreement and a paired fixed-epsilon comparison. Clarify that estimating epsilon alone does not explain the known exact-data discrepancy; preserve original tests and expected values.

* Define the broad first-release benchmark and variant-level evidence gates; reconcile roadmap scopes and add a reproducible discovery inventory with a source-drift check. No calculations or evidence records are changed.

# powerkit 0.60.0

* Welch planning with between-study variation refuses unequal group sizes:
  the adjustment uses Student's degrees of freedom, which do not equal
  Welch's with unequal allocation. This does not change ordinary Welch planning.

* Historical ordinary-test evidence is no longer linked to between-study
  variation or small-telescopes decision rules without a route-specific record.
* Sensitivity with between-study variation explains when the target chance
  is already reached at an average effect of zero, instead of failing in
  root-finding. Existing published benchmark constants are unchanged.
* Local downloads have an optional read-only release check; the launcher
  asks for an R restart before replacing a changed engine already loaded
  in memory. A separate current-dependency workflow exercises CRAN's tests.

# powerkit 0.59.0

* Preparing the engine for CRAN. Thirty backends that only some designs
  use move from Imports to Suggests (ARTool, brunnermunzel, gsl,
  ICC.Sample.Size, irtpwr, JustifyAlpha, kappaSize, longpower, MBESS,
  mclust, metafor, metapower, mirt, nnet, pbkrtest, PITS, PMCMRplus,
  POMADE, powerSurvEpi, powRICLPM, presize, pscl, PUMP, quantreg,
  semPower, statpsych, survival, TOSTER, vegan, WebPower), leaving 25
  non-base Imports; installing the engine alone now brings 228 locked
  packages rather than 300 (`docs/dependency-footprint.md`). `run_spec()`
  checks the packages its backend lists before calling any of them, and
  `joint_power()` checks PUMP; a missing package stops the run with the
  error class `powerkit_missing_package` and a message naming what to
  install, as does a backend call that can't load its package
  (`R/optional-packages.R`). The app's `optional-packages.R` names every
  Suggests package so the online app still installs them all, and a test
  keeps it in step with `DESCRIPTION`.
* The install line in exported run scripts, the app's "run it yourself"
  steps and the README is now
  `remotes::install_github("JoelThornton/Powerkit", subdir = "engine", dependencies = TRUE)`.
* Every exported function has an example; examples that need a package in
  Suggests are guarded with `requireNamespace()`, and the `\dontrun{}`
  examples of `write_project()` and `write_study_plan()` now run.
* On CRAN (`NOT_CRAN` not `"true"`), `tests/testthat.R` runs 23 quick test
  files that need only Imports; GitHub's checks still run every file.
* `DESCRIPTION`: the maintainer's address is a monitored one, URL and
  BugReports fields are added, and GPArotation, hypergeo, Matrix and withr,
  which tests use, are declared in Suggests.

# powerkit 0.58.2

* Labs, pre-replication notes: the screen and the notes speak as a tool
  rather than restating the source paper ("the paper says ..."), with
  plain step names (what you want to learn, the original study's quality,
  why a replication). The three questions stay word for word, with one
  credit line; the report's assessment headings are unchanged.

# powerkit 0.58.1

* The app's document downloads (a card's planning document, the
  whole-study planning document, the pre-replication notes and the
  replication plan) are one button each: the PDF, with a menu beside it
  for Word and Markdown (`document_menu()`).

# powerkit 0.58.0

* The app's whole-study result now offers a planning document (PDF, Word
  or Markdown), built from the result and the text of
  `export_whole_study_script()`: every analysis with its role, the claim,
  the population assumed, the joint and separate powers, the implied
  values, the methods paragraph, the reproducibility record and the
  script. Code blocks in the app's printed documents now show `<-` as
  written, and keep their lines apart in Word.

# powerkit 0.57.1

* Housekeeping: decisions recorded in October 2026 moved to
  `docs/archive/decisions-2026-10.md`, with a dated index at the top of
  `docs/decisions.md`. `scripts/close-batch.R` now moves Updates entries
  more than a month older than the newest one from `whats-new.yaml` to
  `whats-new-archive.yaml`, and the Updates tab reads both, so the file a
  pull request edits stays short. No change to what users see.

# powerkit 0.57.0

* App only: the significance level and the Bayes factor threshold start
  empty on every card, as target power does, with a button that fills in
  the usual value (0.05; 10) and an optional reason that goes into the
  methods paragraph. With no reason given, the paragraph states the value
  alone. Each analysis prior keeps its software's default, with a short
  question beside it on whether that default fits the user's field.

# powerkit 0.56.0

* Precision planning on MBESS's routes (d, standardised means and
  standardised regression coefficients) asks for an assurance by default:
  the chance that the interval is no wider than the target, starting empty
  as target power does, with "only on average" (MBESS's expected width)
  kept as a choice. The result compares the sample size on average and at
  80%, 90% and 95% assurance, and the methods paragraph states the
  assurance and, when given, why it was chosen (Departure 25,
  `docs/conventions.md`).
* Every mediation card's result and methods paragraph say that the plan is
  for power4mome's Monte Carlo interval while PROCESS reports a percentile
  bootstrap interval by default (Known difference 14).
  `test-validation-mediation-crosscheck.R` compares the two tests' power
  for simple mediation.

# powerkit 0.55.0

* Two-level and three-level models with predictors at each level
  (`mixed_model` / `two_level`) can test several effects together for joint
  power: `target_test > effect` `"within_and_interaction"` (X's effect and
  the cross-level interaction), `"both_interactions"` (X's interactions with
  W and with Z; three levels only) and `"all_effects"` (every fixed effect).
  Each effect gets simr's own `fixed()` test on the same fitted model, and a
  data set counts as significant only when every one is (the largest of their
  p-values against alpha). The exported script runs the same test, a sample
  size search needs every effect non-zero, and the validation file checks
  joint power against the independent lmerTest simulation.

# powerkit 0.54.0

* Mediation with a two-group X (simple mediation, `process_4`, and the
  moderated mediation templates) takes `population > group_d`: Cohen's d
  of the groups on the mediator (`M`, in place of `X->M`) and on the
  outcome overall (`Y`, in place of `X->Y`). `run_spec()` finds the
  standardised paths that give these d from a simulated sample of 100,000
  people drawn by power4mome with the run's seed (`resolve_group_d()`,
  as the whole-study simulation does), records them in
  `result > group_d`, and `export_script()` uses the paths found. The
  spec hash is the spec as given. Checks before the search use small
  placeholder paths in the direction of each d.

# powerkit 0.53.0

* No developer-facing changes; see the Updates entries.

# powerkit 0.52.0

* Two proportions (`two_proportions`) take a published odds ratio or risk
  ratio in `effect_justification > conversion` (`from` "odds_ratio" or
  "risk_ratio"), with group 1's proportion in `population > p1`:
  `convert_effect(..., p0 = )` gives group 2's proportion, an odds ratio
  through effectsize's `oddsratio_to_riskratio()` times p1, a risk ratio
  as RR times p1 (base R; not added to the provenance's packages). A ratio
  that would put group 2's proportion at 1 or more is refused in words.

# powerkit 0.51.0

* Effects that vary between studies now cover the correlation template:
  `population > tau` is an SD on Fisher's z, and power follows McShane and
  B<U+00F6>ckenholt's (2014) normal model through `pwr.r.test()` with a scaled
  significance level and correlation (`heterogeneity_adjustment_r()`).
  The R script reproduces it with pwr alone. Rank correlations and the
  Bayes factor test are refused in plain words.
* The heterogeneity record gains `range` (the goal's answer with no,
  small, medium and large variation and with the value entered, Kenny and
  Judd's 25% of a small, medium and large effect), `range_goal`, `scale`
  and `source`.

# powerkit 0.50.0

* No developer-facing changes; see the Updates entries.

# powerkit 0.49.0

* New: `population > tau` on the one-sample, two-group and paired t-test
  templates plans for a true effect that varies between studies, with the
  given SD in d (d_z for pairs) around the planned average effect, following
  Kenny and Judd (2019). Power is pwr's own t-test power given their
  effective significance level and adjusted effect, for power, the sample
  size and the smallest detectable effect. Results record it in
  `result$heterogeneity` (tau, the effective alpha, q, and the power with
  and without the variation), and the R script reproduces it with pwr alone.
  It reproduces Kenny and Judd's worked example and agrees with an
  independent simulation. Student's t-test, or Welch's with equal SDs, by
  formula; not with rank tests, Bayes factors, simulation or small
  telescopes. Empty or 0 leaves the usual analysis unchanged; the app's
  t-test cards start at 0.05, Kenny and Judd's small variation
  (Departure 23 in `docs/conventions.md`).

# powerkit 0.48.1

* No developer-facing changes; see the Updates entries.

# powerkit 0.48.0

* New: `replication_planning()` and `replication_planning_script()`, for the
  Labs replication planner. For an original study's effect and sample size
  (two groups, one sample, pairs or a correlation), the replication's sample
  size for each goal Anderson and Maxwell (2016) describe, under three design
  priors (the original estimate as reported, with its uncertainty, and
  shrunk by empirical Bayes) and an optional between-study heterogeneity:
  a significant result in the original's direction, a significant pooled
  estimate, agreement with the original, the replication and sceptical Bayes
  factors (BayesRepDesign, Pawel, Consonni & Held, 2026), showing the effect
  is too small to matter (TOST, planned for no effect) and small telescopes
  (the card's own pwr and pwrss calculation). Goals no replication can reach
  report the highest chance reachable. BayesRepDesign is in Suggests, with a
  plain message when it is missing, and pinned in `renv.lock`.
* `porsTOST()` and `ssdTOST()` in BayesRepDesign 0.42 take the confidence
  interval's level (they use `qnorm(1 - level / 2)`), so the usual TOST at
  alpha is called with `level = 2 * alpha`, as `ssdEqu()` is; recorded in
  `docs/upstream-questions.md`.
* New references: Pawel, Consonni & Held (2026), Anderson & Maxwell (2016)
  and Kenny & Judd (2019), each checked against the published PDF.

# powerkit 0.47.3

* No developer-facing changes; see the Updates entries.

# powerkit 0.47.2

* Small telescopes: d33 (r33) is now worked out at the significance level
  the original study used (`effect_justification > small_telescopes >
  alpha`, two-sided, 0.05 unless given), and only the replication's test
  uses the card's alpha. Before, one alpha did both jobs, so a stricter
  replication moved the yardstick and got a smaller sample: at alpha .005,
  d33 for an original of 20 per group was 0.79 rather than 0.50, and the
  plan 38 per group rather than 96. The R script sets `original_alpha`.
* Small telescopes results record `if_small`: the replication's power to
  show the effect is smaller than d33 when the true effect is 0, a
  quarter, half and three quarters of d33 (pwrss, at the replication's
  sample size), shown under "How sure can you be?".
* The wording says what a result below d33 shows (the original study was
  too small to reliably detect an effect that size) and what it doesn't
  (that the original was a false positive), and that it bears on the
  original only as far as the replication recreated its conditions
  (Simonsohn, 2015, p. 567). It points to the equivalence test for an
  effect that matters only above some size.

# powerkit 0.47.1

* The review's checks are kept for releases. `scripts/release-checks/property-checks.R`
  runs property checks on every example spec (the example runs and records
  its provenance; the recommended n reaches the target power and, by
  formula, one fewer doesn't; power grows with n; the same seed gives the
  same answer; with no effect, power is about alpha).
  `app/routing/walkthroughs/every-card.js` opens every card in a browser,
  calculates its example and fetches every download. Both exit with
  status 1 on any problem; `docs/repository-protection.md` says how to run
  them.

# powerkit 0.47.0

* Small telescopes for replications (Simonsohn, 2015;
  `Simonsohn2015_telescopes` in `refs.bib`): `effect_justification >
  small_telescopes` with the original study's sample size plans the
  replication's one-sided test of whether the effect is smaller than d33
  (r33), the effect the original study had 33% power to detect, for a
  true effect of 0. d33 comes from pwr at `power = 1/3`, the test's power
  from pwrss (`power.t.student()` with the margin d33, `power.z.onecor()`
  with `null.rho = r33`). For the one-sample, paired and two-group
  t-tests and the correlation; power and sample size goals. Results
  record `small_telescopes` (d33, the original sizes and estimate), and
  the exported script reproduces both steps. The answers match
  Simonsohn's 2.5-times rule (`test-small-telescopes.R`).

# powerkit 0.46.0

* The design finder no longer ends at "No matching design" for a count or
  an outcome in ordered categories measured twice or more on the same
  people. A difference goes to a new card (E75, a generalised mixed model,
  which powerkit doesn't calculate yet; it names simr and mixpower), and a
  relationship to the within-person card (E41), as for a score. The guided
  route does the same, and also sends groups measured twice on a yes/no
  outcome to E75.
* A yes/no outcome measured twice, with a relationship as the aim, now
  reaches the within-person card instead of logistic regression, which
  assumes separate people.
* Two tests walk every answer in "Help me choose" and every combination in
  the guided route, and fail when one reaches "No matching design" without
  the user choosing it, unless it is on a short list of known gaps.

* Welch's F has a smallest detectable effect, by simulation
  (`welch_f_sensitivity()`): the pattern of means keeps its shape and its
  size is scaled, starting from the F test's exact answer (Superpower),
  and the scale is read from a probit curve of Spower's simulated
  rejections, with a 95% interval. `run_spec()` calls a backend's
  `simulated_sensitivity` when it has one; the exported script repeats the
  simulations at each scale and fits the same curve.

* Welch's F takes means in SD units when every group has the same SD
  (`population > sd`, no `sds`).

* The one-way ANOVA card plans for Welch's F by default, the classical F
  test as a choice (Departure 22, `docs/conventions.md`;
  `Delacre2019_welch_f` in `refs.bib`). `test-welch-anova-default.R`
  shows the size of the difference: 231 rather than 228 people with one
  SD of 6 and means 10, 11 and 13. The `welch_spreads` validation chunk
  now checks Welch's F against separately simulated `oneway.test()`
  studies, its false-positive rate with unequal SDs, and its smallest
  detectable effect.

* Welch's t-test is worked out by pwrss's formula (`power.t.welch()`)
  unless `options > method = "simulation"` asks for Spower's simulation;
  before, it was simulated unless the formula was requested. The two
  agree (the `welch_spreads` validation chunk), and the formula has no
  random error and takes a fraction of a second.

* Welch's t-test gains the smallest detectable effect
  (`welch_sensitivity()`: d searched with pwrss's own power, keeping the
  spread ratio and the group sizes) and a justified alpha (JustifyAlpha's
  `optimal_alpha()` on `power.t.welch()`), with scripts that reproduce
  both.

* The two-group card plans for Welch's t-test by default, Student's as a
  choice (Departure 21, `docs/conventions.md`; `Delacre2017_welch` in
  `refs.bib`). `test-welch-default.R` shows the size of the difference:
  none with equal spreads and equal groups, and 147 rather than 144
  people for d = 0.5 when group 2 is twice the size of group 1.

# powerkit 0.45.2

* Only the afternoon publishing run waits for a gap since the last
  publish (now 10 hours). In 0.45.1 every scheduled run waited 20 hours,
  so a publish by hand in the morning would have held back the next day's
  04:23 run.

# powerkit 0.45.1

* `renv.lock` takes curl 8.1.0 and V8 8.2.1. CRAN now serves Windows and
  macOS binaries only for these versions, so with 8.0.0 and 8.2.0 a
  run-it-yourself install had to build both from source, which fails
  whenever the libraries they download while building can't be fetched.

* The online app's daily publish has a second scheduled look at 16:23 UTC,
  which publishes only if the last publish is more than 20 hours old, so a
  morning run that GitHub starts late or skips no longer leaves the app a
  day behind.

# powerkit 0.45.0

* Change notes no longer go straight into `engine/NEWS.md` and
  `app/routing/whats-new.yaml`: each pull request writes its own files in
  `engine/news.d/` and `app/routing/whats-new.d/`, and
  `scripts/close-batch.R` gives them their version when a batch closes,
  setting `DESCRIPTION`, `CITATION.cff` and the NEWS heading in one step.
  Parallel pull requests no longer edit the same lines, so they no longer
  need catch-up merges over these files.
* The Updates tab shows entries still waiting for a version beside the
  rest (`load_whats_new()` reads `whats-new.d/`).
* From 0.45.0, `scripts/tag-releases.sh` tags a version at the commit that
  set it, since the number is now set when its batch closes.
* Tests check that waiting notes are well formed, that the top heading of
  `NEWS.md` is the version in `DESCRIPTION`, and that closing a batch joins
  and removes the notes.

# powerkit 0.44.0

* New `simulation_margin()`: the half-width of a 95% interval around a
  power estimated from a number of simulated studies (at 50% power by
  default, the widest it can be). The engine's advice on few replications,
  the whole-study screens and Labs' sequential Bayesian planning all take
  their precision from it, so one number of studies is never described two
  ways. Labs' sequential plan now states its margin with 1.96 rather than
  2 standard errors, so it reads about 2% smaller.
* Removed `cronbach_size()`, an internal function nothing called.
* Repository: the stale copy of the online app's manifest is gone from main
  (it is written on the `connect-cloud` branch when the app is published);
  `docs/dependency-footprint.md` is written by its script and a test keeps
  its counts current; the docs map lists every page (a test checks);
  `status.md` is one short paragraph per area and `next.md` rows say only
  what is left; the working rules live in `CLAUDE.md` alone, with local
  testing of the changed files plus the repository checks, and a short
  visual style guide in `docs/accessibility-review.md`.

# powerkit 0.43.0

* Labs, the app's experimental tools, and the result page:
  - every chart (the result page's curves, the power visualiser, Bayesian
    planning and 1,000 studies) is drawn in one style: the app's colours,
    upright axis numbers, light gridlines, and the key in its own strip
    below the chart, where it can't cover a line;
  - the power visualiser hatches the Type I error area, so it still reads
    where it overlaps the power area, and says in words when a curve is
    cut off at the top or rises steeply at 0 (F and chi-square with one
    degree of freedom);
  - the methods map gives each kind of test its own colour and shape,
    merges "Any of these" into "Other", and names its long regions
    briefly ("Equivalence", "Latent variables"), with the full name in the
    panel;
  - every Labs tool opens with its name and one notice saying what it is
    for and how far it is checked, without the whole Labs header above
    it; Labs headings use the app's heading style, and its number boxes
    are sized like the input screen's;
  - results for the t-tests, the correlation and two proportions link to
    the power visualiser at their own sample size, effect and alpha, and
    two-group results to "1,000 studies".
* Bayesian planning (Labs) and the Bayes factor t-test cards share one
  set of bfpwr calls (`bfpwr_chance()`), so the same study gives the same
  numbers in both (a test checks); the sequential planner's fixed-design
  comparison uses them too. No number changes.
* Labs uses the cards' wording: the Bayesian planning labels are the
  cards' own, and the effect size converter gives the cards' safeguard
  sentence.
* A Bayes factor t-test planned for exactly one effect offers "Not sure of
  the effect?" under "How sure can you be?": given an SD, it shows the
  chance of strong evidence averaged over true effects spread around the
  planned one (assurance), and the sample size for the target on average,
  without changing the plan.

# powerkit 0.42.0

* Goodness-of-fit proportions given as exact fractions (1/6, 1/6, 2/3)
  are rescaled to sum to exactly 1 before pwrss's `probs.to.w()`, which
  refused them after the spec's own check had accepted them; the
  exported script does the same.
* A simulated sample-size search that can't settle says so plainly, and
  a target power above 0.99 is named as the reason when it is. A formula
  search stopped by a very large effect asks the user to check the
  effect size first.
* `docs/conventions.md` notes that powertools' formulas for yes/no
  outcomes in clustered trials, and powerSurvEpi's Cox formula, count
  one tail (2.5% power with no effect at a two-sided 5%).
* The app's input screens:
  - target power starts empty on every card, including mediation and
    reliability where the package starts at 0.8, and the result compares
    80%, 90% and 95% power;
  - "Which test you'll run" is in view on every card with more than one
    test (two proportions with Fisher's exact test, the correlation with
    Spearman's rho, and others), not folded into Settings;
  - the scientific question folds away below the study's section, and
    the Monte Carlo draws for mediation are in Settings rather than on the
    card's list of what you need;
  - moderation asks "What do you have for the interaction?" and starts at
    the R-squared change, as papers and G*Power give it, with the
    correlations as the other choice;
  - no small/medium/large labels for Cohen's w in the help;
  - the ten cards whose default test is simulated show their measured
    usual run times, not "in a second or two", and their progress bars
    estimate from them; exploratory factor analysis's time is updated to
    its measured 320 seconds;
  - engine messages name the screen's own settings, and sentences about
    settings the screen doesn't show are left out;
  - the generic noncentrality tests no longer say "with NA participants";
  - plain names: the mediation questions name the go-between before
    asking about it, the safety net is "No matching design", and two
    proportions is "Calculated by" its packages.

# powerkit 0.41.0

* Whole-study simulation (experimental): `run_whole_study()` offers a new
  analysis, `x_m`, the effect of X on the mediator alone (a manipulation
  check), fitted as M on X by OLS and tested by power4mome's
  `test_parameters()` on the same simulated data sets as the mediation.
  Its implied values are the correlation and, for two groups, Cohen's d
  on the mediator. It needs one mediator, named M. A test checks its
  power against the two-sample t test's.
* An experiment's whole-study result prints its own backend (Superpower)
  instead of failing on power4mome's version, and the exported script
  saves the result and the citations before printing, so a long run is
  never lost.
* The app: "Plan my whole study" offers the manipulation check beside a
  mediation, card by card (the two-group comparison or the correlation,
  on the mediator) and in the simulation. In a study measured twice, "a
  baseline measure" as the covariate is the first measurement already, so
  the plan is simulated as it is with "None". The simulation screens ask
  what the variables are called, so results no longer say "Predictor" and
  "Moderator"; the "You entered on its screen" column appears only when
  something was entered; the script's R minimum is the higher of
  powerkit's and the backend's; and the "all results" note says when
  89.4% each holds (independent tests) and that 90% each always does.
* `whole_study_curve()`: a rough power curve for a whole study, simulated
  at a few sample sizes around the spec's n (by default 0.5 to 2 times,
  200 replications each) with the same routine and seed as
  `run_whole_study()`, read by the claim's criterion as in its sample
  size search. For experiments and regressions; a mediation is refused,
  since its confidence intervals make even a rough curve slow.
* Whole-study specs accept Cohen's d for a two-group X
  (`population > group_d`, for the outcome `Y` and the mediator `M`) in
  place of the path. `run_whole_study()` finds the standardised path that
  gives this d in the large simulated data set its implied values come
  from (the engine's own `whole_study_group_d()`, by `uniroot()`), so no
  conversion formula is introduced; the result records the d and the
  path found (`group_d`, `found_paths`). A d the other paths make
  impossible is refused with the range they allow.
* `sample_structure()`: analyses of the same people on different cards
  (an independent t-test and two proportions on the same two groups, a
  paired t-test and McNemar's test) now share a compatibility key when
  their unit, allocation, grouping variables, attrition and fixed
  structure match. The outcome and the template no longer enter the key,
  so a study plan gives one sample size for them.
* The app: "Save this plan" saves the guided plan (variables, analyses,
  claim, the values entered on each analysis's screen and the
  whole-study inputs) to a file that reopens on the plan screen; a
  whole-study specification opened there is pointed to R. Every analysis
  calculated from the guided plan joins the study plan, replacing its
  earlier result, so the two plans are one. The whole-study result offers
  the rough power curve, and its screen asks for Cohen's d of the groups
  when X is two groups. The variables screen has a Back link and boxed
  questions, a single possible analysis starts as the main one, and the
  single-analysis result says "this analysis" where it said "your plan".

# powerkit 0.40.0

* The app stays responsive while people calculate. Every sample-size
  search (and the result's "80% and 95% power" comparison line, two more
  searches) runs in a separate R process instead of the app's own one,
  while there is room under the background limit; at the limit it runs in
  the app's process as before. The ANOVAs, Welch's t-test, the trend test
  and the three-way interaction took 2 to 20 seconds there, and nobody
  else's screen moved meanwhile. A spare process with the engine and the
  common backends (pwr, pwrss, Superpower, Spower) loaded waits for the
  next search, so it starts at once; each process runs one calculation
  and is closed.
* The About page is built in a separate process started with the app,
  not in the app's own process, so the first click after a restart no
  longer waits about 7 seconds for it.
* Labs, Updates and Feedback are rendered to HTML once at start-up, with
  the app's theme, instead of for every visit (about 0.6 seconds of the
  app's process each, which made twenty people arriving together wait 13
  to 16 seconds for the first screen).
* The methods map's graph library (373 KB) is fetched when the map is
  first shown, not with every first page.
* `docs/hosting-options.md` records what one R process holds (memory by
  number of visitors and background runs) and why a host with two or more
  app processes still helps.

# powerkit 0.39.0

* Safeguard power results name the effect the calculation used: the
  headline, the plain-words reading and the "Assuming" box say "Cohen's d
  = 0.258 (the safeguard value; the earlier estimate was 0.45)" instead of
  "the effect you entered". The safeguard sentence reads the interval as
  repeated sampling ("across studies like the earlier one, a bound found
  this way falls below the true effect 80% of the time"), as Perugini,
  Gallucci and Costantini (2014) motivate it, rather than as a probability
  about the true effect; "a 80%" reads "an 80%" throughout.
* A pilot study's effect size is treated like a previous study's: "How
  you adjusted it" is shown and needed (unless safeguard power is used),
  and the engine's advice names that box instead of a spec path
  (`spec_advice()`).
* "Not sure what number to put here?" covers pilot studies (for checking
  feasibility, not for the effect; Albers & Lakens, 2018) and says to
  prefer a bias-adjusted meta-analytic estimate where one is reported
  (Carter, Sch<U+00F6>nbrodt, Gervais & Hilgard, 2019). Both added to `refs.bib`
  from their Crossref records.
* Labs, effect size converter: refuses impossible values (a correlation
  outside -1 to 1, partial eta-squared outside 0 to 1, a non-positive F
  or odds ratio); refuses a t whose degrees of freedom disagree with the
  study's size (n = df + 1 for one group or pairs, n1 + n2 = df + 2 for
  two groups, n = df + 2 for a correlation); and no longer asks an ANOVA
  for a safeguard protection it can't use.
* Labs, pre-replication notes: the smallest detectable effect checks its
  own boxes in its own words, passes engine refusals without spec paths,
  states the significance level, and keeps its provenance line in the
  downloaded document; empty sections read "(not answered)".

# powerkit 0.38.0

* App: an unfinished draft is offered on the plan tab's first screen
  only, as "Continue my plan", "Not now" (keeps the draft) or "Discard
  my draft" (the only button that deletes it), instead of a dialog over
  every tab whose "Start fresh" deleted it; the saved time shows in the
  visitor's own time ("today at 13:05").
* On phones the tabs take short names (Plan, About, Labs, Updates,
  Feedback) so all five fit on one row.
* One heading style in Labs, About and dialogs; Labs' calculate buttons
  read "Show the result" (or "Show the smallest detectable effect") as
  filled primary buttons; the draft download and "I don't know my effect
  size" buttons are the usual size.
* The analysis card's "Checks recorded" points to "More about this
  analysis", which now says it holds the checks.
* About: "Can you trust it?" comes before the capability table, which is
  folded behind "Every test version and its checks"; its rows no longer
  read "?:" and the screen-as-it-starts row is named in words. About
  counts analyses as the methods map does (the "not sure" card is not an
  analysis).
* Slider tick labels at the app's small text size, every other one on
  phones.

# powerkit 0.37.0

* Design finder (app): a two-group before/after study no longer asks
  whether the groups are equal in size, since its cards (the mixed ANOVA
  and the ANCOVA) take groups of either kind; a randomised before/after
  trial is pointed to ANCOVA as the recommended analysis, with the group
  by time interaction kept as an option; a moderation in a before/after
  trial (a treatment and a measured score) reaches the multiple
  regression card, with what to enter, and "Plan my whole study" plans it
  the same way; one factor measured twice goes straight to the paired
  t-test.
* Questions with one possible answer are skipped (a test checks every
  route), the hypothesis list shows the five common hypotheses with the
  rarer ones behind "Something else", and the factorial question asks
  about two factors in two forms (2 x 2, or larger) without a follow-up.
* Input screens: a goal the chosen test version can't answer is not
  offered (a justified significance level with a Bayes factor test), and
  is refused in words if chosen; the planning line and the target power's
  source are worded for the Bayes factor test; the checker's messages no
  longer name the engine's functions.
* Search on "I know my analysis" knows the names researchers type
  (Cohen's d, between-subjects, crossover, ANCOVA, partial correlation)
  and lists analyses whose name has every word first.
* The paired t-test and mixed ANOVA cards say how to plan a crossover
  (AB/BA) study; the t-test cards point to the sequential Bayes factor
  plan; "Plan my whole study" says that nested data, pairs and many
  trials per person are planned one analysis at a time.

# powerkit 0.36.0

* Exported text names powerkit as a prototype until version 1.0: the
  methods paragraph's software sentence, the ethics and precision
  versions, the whole-study paragraph and the planning document say
  "powerkit (version x, a prototype in development whose results are not
  yet fully validated)" (`powerkit_cited()` in the app).
* The methods paragraph keeps to methods. The evidence registry's lines
  ("Software agreement: ...", "Evidence registry ...; SHA-256 ...") are no
  longer pasted into the full write-up or the reproducibility record; the
  planning document has a "Validation evidence" section that says in
  words what was checked, followed by a "Reproducibility record".
* The planning document's assumptions use the write-up's wording rather
  than the input screen's labels, and its decision rule reads "A
  significance test at alpha = 0.05, two-sided." rather than "Selected
  significance test at alpha 0.05 with alternative two sided ;".
* Write-up wording: effect sizes are named in lower case without the
  screen's ranges ("correlation r = -0.2", not "Correlation r (-1 to 1) =
  -0.2"); the time-to-event write-up names the test used (the log-rank
  test or a Cox regression); Welch's paragraph says "equal population SDs"
  when the ratio is 1 and mentions the simulation only when one was run.
* The whole-study methods paragraph states the population assumed (the
  cell means and SD of an experiment, or the standardised paths and
  correlations of a path model), fixes the broken sentence about cell
  means, words the joint power as the study's claim, and reports counts of
  simulated studies that could not be analysed only in the full version
  and only when some failed ("Joint all criterion" is gone).
* Departure 9 (the basic tests' formula) is retired: using pwr's formula
  is pwr's default and G*Power's practice, so it departs from no
  established tool; it moves to "Not departures, but worth stating" in
  `docs/conventions.md`. Departure 3 (Superpower's exact dataset built
  under the run's seed, about 1e-15) stays on the result screen but not
  in the methods paragraph.
* Bayes factor results and Labs call power averaged over a design prior
  "the average power over your uncertainty", keeping "assurance" as
  O'Hagan, Stevens and Campbell's (2005) name for it, so that "assurance"
  in precision planning (the chance the interval is narrow enough) has one
  meaning.
* References: seven sources named in user-facing text are added to
  `refs.bib`, each opened by its DOI (Boos and Zhang, 2000; Dziak et al.,
  2020; Bonett and Wright, 2015; Demidenko, 2007; Hsieh and Lavori, 2000;
  Shieh, 2020; Sommet et al., 2023). Anderson's (2003) textbook, which has
  no DOI, is no longer named in the Hotelling's T-squared cards, provenance
  or R scripts; the engine's source comments still cite it. A new app test
  checks that every author-year reference in user-facing text matches
  `refs.bib` or a package's `citation()`.
* About says that the browser keeps unfinished answers, recently opened
  analyses and display choices, that they are not sent anywhere, and how
  to clear them on a shared computer.
* The README describes the current app (70 analyses that run, the
  families and packages), and "validated" has one meaning throughout, the
  validation log's.

# powerkit 0.35.1

* The example spec `process_7.json` runs again: it gave the moderator a
  reliability, which moderated mediation doesn't offer yet, so running it
  stopped with "not available yet". A test now checks that every bundled
  mediation example asks only for what the mediation route offers.
* Validation on GitHub: tests are dealt to a chunk's parts by their
  recorded or estimated time, longest first, instead of by position, so
  the longest whole-study tests no longer share a part and run out of time;
  the whole-study chunk runs one test at a time on four cores, as the
  mediation chunks do. Each run saves the time every test took
  (`validation-results/timings.csv`), lists the tests that failed or did
  not run at the top of its summary, and names the commit it checked. The
  scheduled run ends with one list, on its summary page, of every test
  that needs attention.

# powerkit 0.35.0

* The smallest detectable effect for every equal-groups ANOVA layout
  (one-way between and within, mixed, factorial between and within, three
  factors): the pattern of means entered keeps its shape and is scaled
  until the effect tested reaches the target power, as for the 2x2 designs
  (`superpower_sensitivity()`). The result gives Cohen's f and the largest
  difference between the scaled means, in the outcome's units.
* The smallest detectable R-squared for multiple regression
  (`regression_sensitivity()`): pwrss's own F-test power searched over the
  partial R-squared, so no effect size is needed; it matches pwr's
  `pwr.f2.test()`. The regression screen gets the "I don't know my effect
  size" route, and a note while "What you want to test" is unchosen.
* Whole-study simulation of experiments (experimental): a whole-study spec
  may give an `experiment`, a factorial ANOVA design spec with one or two
  factors between or within participants, in place of `variables` and
  `population`, and analyses with `test: "anova_effect"` and an `effect`
  (main_effect_A, main_effect_B or interaction). `run_whole_study()` reads
  every F test's p-value per simulated data set from Superpower's
  `ANOVA_power()` (`sim_data`), so each test's power and the joint power
  (claims "each", "all", "any") come from the same replications; the
  sample size search is `search_n()`, and the R script runs the same.
  Each test's power agrees with Superpower's exact power for it, and the
  joint power with a separately written `stats::aov()` simulation
  (`test-whole-study-experiment.R`). The guided plan sends factorial
  experiments with a score outcome here (`whole_study_experiment_plan()`).

# powerkit 0.34.1

* The pre-replication notes (Labs) and the study-planning document can be
  saved as a proper PDF or as a Word document. "Save as PDF or print" and
  "Planning document (PDF)" typeset the document as a page of its own
  (`R/documents.R`; title, headings, the citation and powerkit's version, A4
  margins) and the browser prints that page alone, so its "Save as PDF"
  gives a clean document; the old button printed the app's screen. "Download
  for Word (.docx)" and "Planning document (Word)" write an editable .docx,
  built from the same Markdown with xml2 and zip (new app dependencies,
  without system libraries). The Markdown downloads stay. Anything typed is
  shown as text, never as markup.
* The pre-replication notes now become the document Karhulahti, Marton<U+010D>ik
  and Adamkovi<U+010D> (2025) describe for where the user landed: "Not worth
  replicating" gives a negative pre-replication report in the shape of the
  paper's appendix examples ("Pre-replication of:" the study, then short
  prose); "Go ahead" gives a pre-replication section for the replication
  itself under the paper's three assessments (epistemic, methodological,
  value), which the paper says belongs inside the replication study; and
  "Change the plan" gives the same section for a redesigned study, leading
  with how the design changes. With no outcome chosen, the full
  question-and-answer notes as before.
* A link straight to Labs (`?page=labs`, for example the guide's link to
  a Labs tool) no longer leaves the "Starting powerkit" screen over the
  page. It went only when the main screen arrived, which a page opened on
  another tab never draws; it now also goes once the connected app is
  first idle (`R/connection.R`).

# powerkit 0.34.0

* Interrupted time series calculate (card E45, new design
  `time_series / its`): powerkit's Spower experiment `p_its()` simulates
  each series with PITS's `simulate_its_data()` (the segmented regression
  with AR(1) errors) and fits it with nlme's `gls()` by REML, testing the
  level change, the slope change or both; PITS's own maximum-likelihood
  test is an option. PITS's test rejects too often with no effect in short
  series, so every result also reports the Type I error at the planned
  length (`its_type1()`, the result's `type1`). n is the number of points
  after the intervention; the search stops at 240 and explains why a
  change judged against a fixed number of points before the intervention
  can level off below the target (`bracket_n()` takes a backend's limit
  and message). Validated against a separately written simulation and
  PITS's `calculate_power()` (`test-validation-its.R`, chunk `its`). PITS
  joins the engine's imports and `renv.lock`.

* New design `panel / riclpm` (card E74): power for a lagged effect in a
  random-intercept cross-lagged panel model (Hamaker, Kuiper and Grasman,
  2015), two scores at three or more waves. powerkit's Spower experiment
  `p_riclpm()` has powRICLPM (Mulder, 2023) simulate each study and fit the
  model with lavaan, and tests the lagged effect by its Wald z test; a
  cross-lagged or autoregressive effect, from the first wave to the second
  (powRICLPM's default) or held equal over time, with reliability below 1
  as an option. A preview and a full run of power in the app; a sample
  size by R script. Spec checks refuse lagged effects that aren't
  stationary or can't hold with the within-person correlation. Validated
  against a simulation written separately in lavaan
  (`test-validation-riclpm.R`, chunk `riclpm`). powRICLPM joins the
  engine's imports and `renv.lock`; both sources are in `refs.bib`.
# powerkit 0.33.2

* The online app costs less to keep running. Its host charges for every
  hour it runs, and it was being rebuilt on every change to main (about 36
  a day) and kept awake by open tabs and search crawlers. The
  `online-app-manifest` workflow now publishes to the `connect-cloud`
  branch once a day, and only when the app, the engine or `renv.lock`
  changed, rather than after every merge; the page's keep-open message stops after 20
  minutes without use or when the tab is hidden, unless a calculation is
  running; and the pages search engines index (a new landing page, the
  guide and the sitemap) are static files in `site/`, published to GitHub
  Pages, while the app's `robots.txt` asks crawlers to stay away.

# powerkit 0.33.1

* Input screens read more plainly, after a walk through the commonest
  analyses as a first-time user would take them (app only; no calculation
  changes):
  * a card's "What you'll need" marks the names as optional, as the input
    screen does;
  * the box that chooses the test is headed "Which test you'll run" rather
    than the card's list of every test version;
  * the note under a pre-selected choice starts "Selected to start with:",
    so it no longer reads as a fragment, and no default's note uses
    developer wording ("the design spec's default", "as decided on");
  * the note on what a significance plan answers, and the simulation-accuracy
    note, lead with one plain sentence; the detail is folded away, and
    nothing it said is dropped;
  * the footer's full stop no longer has a space before it.

# powerkit 0.33.0

* Input screens explain raw/published summaries and genuinely missing inputs.
  Reported t/F text fills the supported conversion fields; fractional df and
  unsupported F contrasts are refused without rounding or partial edits.
* Shared sample descriptions keep analysis, recruitment, comparison and
  planning-document counts in their stated units.
* Browser checks audit accessibility, keyboard focus and narrow-screen reflow.
* Validation checkpoints are tied to source/package/R fingerprints; long
  chunks can be split across jobs without reducing replications or benchmarks.
* A measured dependency assessment scopes optional installations. The complete
  locked runtime and validation environment is retained.
* Publishing uses a separate deployment branch so main can require checked
  pull requests without an app bypass or another credential.

# powerkit 0.32.0

* Exploratory factor analysis (E73, `factor_analysis / efa`): the chance every
  factor's loadings are recovered (Tucker's congruence), simulated with
  Spower around psych's `fa()`.

* Latent profile analysis (E58, `mixture / lpa`): the chance the BIC finds
  the right number of profiles, simulated with Spower around mclust (a new
  dependency).

* Signal detection (E72, `signal_detection / dprime`): d' in two conditions
  or groups, simulated with Spower (hits and false alarms, d' with the
  log-linear correction, a paired or Student's t-test).

* Growth curves (E35) with drop-out over the occasions (`population >
  retention`) or unequal groups (`options > allocation_ratio`), by
  longpower's `hu.mackey.thomas.linear.power()`.
* Input screens take the number of groups, conditions or categories in
  place of their names ("3" for Group 1, Group 2, Group 3).

* The app fetches the About page in the background once the first screen is
  up, so opening it takes a fraction of a second.
* Bayes factor t-test results offer "Check as you go?": the plan as a
  sequential design with its sample size as the largest
  (`bayes_sequential()`, as in Labs).

* `bayes_robustness()`: a Bayes factor t-test plan's chances under JASP's
  three widths of the default prior (medium, wide, ultrawide) as well as
  its own, shown on the result as "Does the prior matter?". The input
  screen reads the uncertainty about the effect as a range.

* `bayes_companion()`: what a Bayes factor would add to a plan made with a
  p-value (its chances at thresholds of 3 and 10, the sample size for both
  tests, and for t-tests how often the two agree, exactly). In the app,
  "Add a Bayes factor?" on p-value results of the t-tests, the correlation,
  proportions and the one-way ANOVA.

* "Plan a study analysed with Bayes factors" in the list of analyses is a
  page of every design with a Bayes factor test version, each opening its
  input screen with the Bayes factor chosen; searching "Bayes" finds them.

* Input screens hide a box when all its fields are hidden, and means in SD
  units no longer ask for the SD (it is 1).

* The app shows that it is starting or working, keeps an open page's
  connection alive, reconnects when it can, reloads a disconnected page
  when the visitor comes back to it, and keeps the answers on an input screen in the browser so a
  new visit can continue where the last one left off (`R/connection.R`).
* The Bayes factor of an effect in the repeated-measures ANOVAs (templates
  `oneway_within`, `factorial_within`, `2x2_mixed` and `mixed`,
  `target_test > method` "bayes_factor"): JASP's inclusion Bayes factor with
  the participants as a random factor (r scale 1), each person's scores
  sharing their level with the spec's correlation. In the app, a rough
  preview and an R script (`forms.yaml`, simulations > method_routes).
  Validation chunk `bayes_factorial`.

* The app starts in about 0.5 s instead of 3: the About tab is built the
  first time it is opened, not when the app starts.
* The Bayes factor of an effect in a two-factor between-participants ANOVA
  (templates `2x2_between` and `factorial_between`, `target_test > method`
  "bayes_factor", with `prior_scale` 0.5 by default and `inclusion`
  "all_models" or "matched_models"): JASP's inclusion Bayes factor, from
  BayesFactor's `anovaBF()` over the models that respect marginality and
  bayestestR's `bayesfactor_inclusion()`, simulated with Spower
  (`p_bayes_factorial()`), with the no-effect side. New import: bayestestR
  (already in `renv.lock`). Validation chunk `bayes_factorial`.

* Dyadic data (template `dyadic / apim`, card E44): an optional pair-level
  moderator (`variables > W`, `population > moderation` and `w_y`, or one
  of each per member, and `r_xw`) moderates each member's actor effect.
  `target_test > effect` adds "moderation" and "actor_and_moderation"
  (shared effects) and "moderation_1", "moderation_2", "both_moderations"
  and "actors_and_moderations" (each member's own). Each Y's residual
  variance comes from the products' exact moments, supplied with
  power4mome's standardisation off. Validation chunk `dyadic`: a
  simulation written separately with lavaan.

* Document the current session-bound calculation lifecycle and a staged
  proposal for durable jobs and statistically valid resumability. No
  runtime or infrastructure changes.

* Whole-study simulation: X as two groups may now correlate with the
  moderator W and the first measurement B (`population > correlations`
  "X<->W" and "X<->B"; 0 if not given, as for randomised groups). W and B
  are drawn from X in the population, each residual variance comes from
  the exact moments of the products (`whole_study_moments()`), and
  power4mome's own standardisation is switched off for these studies.
  Validation (chunk `whole_study`): a simulation written separately.
* The package title and description, the app's page title, search
  description and footer, and the guide describe powerkit as power analysis
  for research studies, not only psychology.

* Results capture a versioned, hashed evidence registry for the selected
  analysis variant. Package agreement, independent references, published
  examples and opt-in method-validation runs remain separate; unmatched
  variants stay unknown. Saved records and scripts preserve the snapshot.
* The About page generates a searchable capability table from current
  forms and cards, including access routes, declared choices and limits.

* Welch two-group planning accepts separate raw SDs or a population SD ratio.
  Its standardised difference uses a fixed root mean square SD. Formula
  calls convert to pwrss's weighted units at each actual allocation;
  simulation, example data and reproduction scripts retain the same spreads.
  Equal-SD plans retain their existing populations and answers.

* Separate directional predictions from one/two-sided decisions, and explain
  nonzero, minimum-effect, equivalence, precision and SEM-fit/path goals.
* Add pointwise simulation-accuracy presets, conditional controls and
  input guides with definitions, illustrations, source routes and explicit
  unknown-value advice, including generic-test, Bayes, IRT, SEM and count
  parameters. Every declared numeric input has a structured guide; specific
  parameter meanings take precedence over ambiguous keywords. Population
  uncertainty remains distinct from Monte
  Carlo error; precision width is not a maximum-width guarantee. Basic-test
  simulations above 1,000 repetitions run in the background with Cancel,
  while the usual short route retains its lower startup overhead.
* Preserve sourced assumption statuses and named full-answer alternatives
  in drafts/projects. Formula comparisons use the existing engine and refuse
  simulation or unsupported goals; alternative sources are not certified.
* Export a planning decision draft from captured result answers, with
  question, assumptions/sources, units, recruitment, alternatives, decision
  rule, evidence and provenance. Edits and stale reasoning block export.
* Add an isolated, locked Playwright browser gate for calculation/edit/file
  round trips, blank drafts/scenarios, precision, cancellation and Labs history.
  Fixed-N explorer/scenario plots use the analysed N instead of reading a
  nonexistent required-N record. Development tests/tools are excluded from
  the production app bundle.

# powerkit 0.31.0

* Differential item functioning (template `irt / dif`, card E71): whether
  some items of a test with yes/no answers work differently in two groups,
  in a two-parameter logistic IRT model, by irtpwr's analytical method
  with its DIF preset (the likelihood-ratio, Wald, score or gradient
  statistic). Items are entered as discrimination and difficulty. By
  default the test frees both of each DIF item's parameters, the omnibus
  test in mirt's `DIF()` help; `target_test > free_parameters =
  "differing"` keeps irtpwr's choice of only the parameters that differ
  (Departure 20). The preset's hypothesis-building functions are replaced
  through `setup.hypothesis(type = <list>)`, which also works around its
  failure with one differing parameter (`upstream-questions.md`). New
  imports: irtpwr (1.0.3) with mirt (1.48) and their dependencies, added
  to `renv.lock`. Validation chunk `irt`: mirt multigroup models fitted
  to simulated studies, and Type I error.

* Growth curves (template `mixed_model / growth_curve`, card E35): two equal
  groups measured at three or more occasions, the difference in their
  average rates of change in a linear mixed model with a random intercept
  and slope, by Diggle, Heagerty, Liang and Zeger's (2002) formula in
  longpower's `diggle.linear.power()`. The covariance of a person's
  measurements is built from the random effects as longpower's help example
  builds it. The package's own power for a given n fails for small groups
  and returns about 0 for large ones (`upstream-questions.md`), so powerkit
  solves its sample size for the power instead. New import: longpower
  (1.0.27, added to `renv.lock`). Validation chunk `growth`: lme4 fits to
  simulated studies.

* Moderation by a factor with three or more groups (template
  `regression_interaction / group_moderator`, card E30): the correlation of
  a score X with Y in each group (and optionally each group's mean), equal
  or unequal groups (`options > group_ratio`). powerkit's experiment
  `p_group_moderator()` fits `lm()` and returns the F test of the X x group
  terms. Validation chunk `group_moderator`: pwr's F test formula with f^2
  from the population, a separately written simulation, and Type I error.

* Moderation of a yes/no outcome (template `logistic_regression /
  interaction`, card E32): logistic regression of Y on X, W and X x W,
  each a score or a yes/no group, with the base proportion, the odds ratios
  for X and W and the interaction as a ratio of odds ratios. powerkit's
  experiment `p_logistic_interaction()` fits `glm()` and returns the Wald z
  test of the product's coefficient, one-sided on request. Validation chunk
  `logistic_interaction`: the Wald test's large-sample power from the
  model's expected information, a separately written simulation, and Type I
  error.

* PERMANOVA as a test version on the MANOVA template (`target_test >
  method` "permanova", with `population > score_shape`): powerkit's
  experiment `p_permanova()` draws the groups' scores (multivariate normal,
  or each person's common level plus a deviation of the chosen shape) and
  runs vegan's `adonis2()` on Euclidean distances between the standardised
  outcomes, 999 permutations; two factors take the effect's sequential
  test. Two groups are simulated too. New imports: vegan (2.7-6) and its
  dependency permute (0.9-10), added to `renv.lock`. Validation chunk
  `permanova`.

* The aligned rank transform ANOVA with a within-participants factor: the
  2 x 2 mixed, larger mixed and two-factor within-participants templates
  accept `target_test > method` "aligned_rank_transform" with
  `population > score_shape`. powerkit's experiment `p_art_within()` draws
  each person's scores as their own level plus a deviation of the chosen
  shape (one correlation between any two of their scores, one per group in
  the 2 x 2 mixed design) and analyses them with ARTool's `art()` and the
  participants as an error term; with unequal groups, a random intercept
  for each person and car's Type III F tests with Kenward-Roger df
  (pbkrtest). Check run, exported script and simulated data (long format)
  draw the same way. Validation chunk `aligned_rank_within`.

* Zero-inflated Poisson and negative binomial regression as model choices
  for a count outcome (`poisson_regression / single_predictor_count`,
  `target_test > method` "zero_inflated_poisson" or
  "zero_inflated_negative_binomial"): `population > zero_prob` is the
  share of extra zeros at the starting point and `zero_odds_ratio` the
  predictor's odds ratio for being one; `target_test > effect` tests the
  count part ("rate_ratio"), the zero part ("zero_odds_ratio") or both
  ("rate_and_zero", the likelihood-ratio test, 2 df). Spower simulates
  powerkit's experiment `p_zero_inflated()`, which fits pscl's
  `zeroinfl()` with the predictors in both parts, as its default formula
  does. A data set with no zeros or no positive counts, or whose fit fails,
  counts as not significant. New import: pscl (1.5.9, added to
  `renv.lock`). Validation chunk `zero_inflated`: the zero-inflated
  likelihood written out and maximised separately, and the Type I error of
  each part's test when the predictor changes only the other part. The zero
  part's Wald test is conservative with negative binomial counts (3.9% at
  alpha 0.05 in the check), and a test records its size.

* Multinomial logistic regression (template `logistic_regression /
  multinomial`, card E70): an outcome in three or more unordered categories
  on one predictor, a score or a yes/no group, with other predictors
  through its R-squared with them. The effect is each category's share at
  the starting point and either the shares at a second point (one SD
  higher, or the second group) or each category's odds ratio against the
  first. Spower simulates powerkit's experiment `p_multinomial()`, which
  fits nnet's `multinom()` and returns the likelihood-ratio test of the
  predictor (every category, K - 1 df; the default) or the Wald z test of
  one category against the first (`target_test > category`). A data set
  with an empty category counts as not significant. Check run, exported
  script and simulated data draw the same way. Validation chunk
  `multinomial`: the G test of the 2 x K table and a Poisson log-linear fit,
  each simulated separately, pwr's chi-square formula and Type I error.

# powerkit 0.30.0

* Unfinished form answers can be saved and reopened as explicitly labelled
  drafts, independently of validated project/result files. Blank answers
  survive recovery and no previous result is restored as current.

* Simulation records retain attempted, valid, failed and successful counts
  for fixed-N and sample-size searches. Results and methods distinguish
  conditional success among valid decisions from success per attempted study,
  while preserving the backend's reported-power denominator convention.

* All-tests planning offers a sufficient per-test target under unknown
  dependence, derived from the union bound, alongside the existing
  independence rule. Alpha is unchanged; notes distinguish a bound from an
  estimated joint power and require unconditional successful-test probabilities.
  A single-test target is returned unchanged, including near-zero probabilities.

* About and the README accurately describe package adapters and sourced
  implementations in Powerkit. About distinguishes hosted calculations,
  local execution and optional feedback. Stale screen scaffolds are removed
  and historical coverage/decision notes link to current implementation data.

* Meta-analysis study-count comparisons retain participants per study and
  dependent effects per study, so different study structures stay separate.

* Script handoffs derive their package list and R requirement from the
  selected backend, including supporting packages. Mixed-model handoffs
  correctly name simr. `analysis_requirements()` exposes this metadata
  without performing a power calculation.

* Feedback explicitly discloses optional entered answers and the browser
  information accompanying Send. About credits include the precision and
  robust-analysis packages already used by the app.
* Cards, results and About distinguish design-level check records from
  validation of every option; completed checks no longer universally claim
  agreement with published examples.

* Precision planning is described as available, with its estimate selector
  visible among study inputs. MBESS's expected width is distinguished from
  presize's width at the supplied values; neither is described as a median
  or a probability guarantee.
* Simulation method guidance states its supplied population assumptions;
  Welch's equal-population-SD limitation is visible at the method choice.
  Independence-based all-tests planning no longer claims to be conservative
  for dependent tests.

* Study plans identify whether N counts participants, pairs, items or
  studies and compare requirements only when their recorded sample
  structures match. Cluster-trial totals are labelled as participants.
* Recruitment and standalone scripts share one allocation description,
  including non-inferiority, two-proportion equivalence, invariance,
  MANOVA and nested designs. Each group's recruitment is rounded separately.
* Exact allocation periods are derived from whole group weights instead
  of a scan capped at 1,000. A ratio of 1.333 uses blocks of 2,333 people;
  invalid fixed totals get nearby valid choices, with no fallback to step 1.

* Labs separates research and educational tools. The new 1,000 studies
  tool generates fresh normal two-group data and runs actual pooled
  t-tests, showing p-values, signed Cohen's d estimates, significance
  selection, magnitude exaggeration and wrong directions. CSV exports
  identify simulated results and preserve the population and run details.
* Browser history distinguishes the Labs menu and each tool, restores the
  selected tool on Back/Forward, and avoids intermediate restoration steps.
  The page-link button explicitly describes what it shares.

* Sample-size bracketing checks the largest valid allocation at its search
  limit before reporting failure. A limit is described as a search limit,
  rather than as proof that the effect cannot be detected in practice.

* Joint power refuses independent-group test versions that PUMP does not
  reproduce. Exploratory curves retain the plan's minimum-effect margins,
  design priors and other population assumptions.
* Moderated mediation models 58 and 59 use full product moments for their
  feasibility checks and explicit population residual variances, avoiding
  power4mome 0.2.1's outdated-product standardisation. Reproduction scripts
  use the same corrected population (Departure 19).

* Public crawling is allowed by an app-owned robots file. A sitemap lists
  the home page and a static guide that does not need a Shiny connection.
  Publishing notes describe the deployment probe and public verification.

* Saved calculations keep the answers used for that run. Editing a form
  marks its result out of date and prevents saving or adding it to a study
  plan until it is recalculated. Opened files are checked for inconsistent
  form answers as well as spec/result hashes.
* Re-saving a study plan preserves each analysis's saved result and original
  provenance, including older files without a typed result screen.
* Numerical project records and reproduction checks include precision,
  justified alpha and other goal-specific outputs. Older records recover
  missing fields from an intact saved result screen where available.

# powerkit 0.29.0

A batch of new features, built as one round (1 and 2 November 2026).

* Technical details for more designs: SEM (model fit, invariance, a
  factor correlation and a latent slope) now gives the likelihood-ratio
  chi-square test's df, critical value and noncentrality, as semPower's
  `semPower.postHoc()` returns them (`sempower_details()`); they
  reproduce semPower's power. Pearson's correlation gives its t test's df
  and critical t (`critical_effect_details()`), the critical t that pwr's
  `pwr.r.test()` also uses, with the critical r; pwr's power then comes
  from Fisher's z, so no noncentrality is given. Bayes factor designs say
  why a critical value doesn't apply. TOSTER and powertools still return
  no details; powertools computes them internally (a question for its
  authors, `docs/upstream-questions.md`).

* The critical effect size (Perugini et al., 2025; Lakens, 2022): for the
  one-sample, paired and two-group t-tests (Student's) and Pearson's
  correlation, every result now gives the smallest observed effect that
  would be significant at the n analysed, the alpha and the sides
  (`result$critical_effect`, `critical_effect()`), on the results screen
  as an observed value, not an assumed effect, and in the methods
  paragraph. No CRAN package computes it (the authors' criticalESvalue is
  on GitHub only), so it is the closed form of Perugini et al.'s Table 1
  from the critical t (d_c = t_c sqrt(1/n1 + 1/n2), d_c = t_c sqrt(1/n)
  for one sample or d_z, r_c = t_c / sqrt(n - 2 + t_c^2)). Validation
  (`test-validation-critical-effect.R`, in the `basic` chunk): in simulated
  studies an observed effect beyond the critical value is exactly a
  p-value below alpha by R's `t.test()` and `cor.test()`, for each test
  and side; the article's worked examples are left for the maintainer.
  Not given for Welch's t, the minimum-effect, rank or Bayes factor
  versions, or a justified alpha.

* The start screen keeps to three short choices, each with a small icon;
  "Help me choose" is tagged as a good first choice. A returning visitor
  sees the analyses they opened last ("Recently opened", kept in the
  browser's local storage, `powerkit-recent`), which open the card
  directly (`pick` value `recent:<id>`). Labs lists its tools in a
  two-column grid. The Feedback tab shows the reasons as buttons, keeps
  the exact message to be sent a click away, and puts the form in one
  card. On a phone, About's analysis families start folded. The study
  plan's row styles no longer reach the whole-study plan, which shares
  the `plan-item` class. App only; engine unchanged.

* The precision, study plan and whole-study screens are laid out like the
  other results. A precision result has the section links, a big figure
  (the sample size, or the width) with what it assumes, and the write-up
  before the downloads; a precision result that finds a sample size can
  now join the study plan (`plan_n()`). The study plan puts the largest
  sample size first, shows each analysis's N, marks the one that sets the
  sample size, lets an analysis be removed (`input$plan_remove`), and names
  each analysis by its card's plain name (`plan_label()`), where it had
  shown the card's code. The whole-study result has section links, the
  joint chance as its big figure, each analysis's power as a bar with its
  95% interval, and the methods paragraph in the copyable write-up box.
  App only; engine unchanged.

* Multiple regression has a third template, `single_coefficient`: the
  test of one predictor's coefficient from its partial R-squared
  (`population.partial_r2`, G*Power's "single regression coefficient";
  pwrss's `power.f.regression(k.tested = 1)`). It can also be tested
  with HC3 or HC4 standard errors (`target_test.method = "ols_hc3"`,
  `"ols_hc4"`; car's `linearHypothesis()` and `hccm()`) or by quantile
  regression (`"quantile_regression"`, `population.quantile`; quantreg's
  `rq()` and `summary.rq(se = "nid")`), simulated by Spower with
  powerkit's experiment `p_coefficient()` for errors whose spread changes
  with the predictor (`population.variance_ratio`) and of a chosen shape
  (`population.error_shape`). quantreg joins Imports. New validation
  chunk `robust_regression`.

* Negative binomial regression is a test version of
  `single_predictor_count` (`target_test.method = "negative_binomial"`,
  with the overdispersion in `population.dispersion`), simulated by
  Spower with powerkit's experiment `p_negative_binomial()` around MASS's
  `glm.nb()`. New validation chunk `negative_binomial`.

* The aligned rank transform ANOVA is a test version of `2x2_between` and
  `factorial_between` (`target_test.method = "aligned_rank_transform"`,
  with `population.score_shape`), simulated by Spower with powerkit's
  experiment `p_art()` around ARTool's `art()` and `artlm()` and car's
  `Anova(type = 3)`. Equal or unequal cells, one SD or one per cell.
  New validation chunk `aligned_rank`. New Imports: ARTool.

* The Brunner-Munzel test is a test version of `independent_t`
  (`target_test.method = "brunner_munzel"`), simulated by Spower with
  powerkit's experiment `p_brunner_munzel()` around brunnermunzel's
  `brunnermunzel.test()`. A new population field, `sd_ratio`, sets group
  2's SD relative to group 1's; d is over the average of the two
  variances. Validation chunk `rank` adds its checks. New Imports:
  brunnermunzel.

* Reliability and agreement (E69, design `reliability`): tests that an
  ICC exceeds a null value (ICC.Sample.Size's `calculateIccPower()`,
  one-way random effects, one- or two-sided), that Cronbach's alpha does
  (Bonett and Wright's test; statpsych's `size.test.cronbach()` for the
  sample size and the same formula solved for power), and of kappa among
  2 to 6 raters on 2 to 5 categories (kappaSize's `PowerBinary()` to
  `Power5Cats()`; power by root-finding on their power). Power and
  sample size. Validation chunk `reliability`. New Imports:
  ICC.Sample.Size, kappaSize, statpsych.

* Time-to-event outcomes (E43) now run, as design `survival`: two groups
  compared by the log-rank test (Hmisc's `cpower()`, exponential times,
  recruitment and follow-up, equal or unequal groups) and a measured
  score's hazard ratio in a Cox regression, beside other predictors
  (powerSurvEpi's `powerEpiCont.default()`, Hsieh and Lavori's formula).
  Power and sample size, two-sided. Checked against simulated log-rank
  tests and Cox models (validation chunk `survival`); published values to
  transcribe. New Imports: Hmisc, powerSurvEpi, survival.

* SEM model fit (E37) offers MacCallum, Browne and Sugawara's (1996) tests
  of close fit (`target_test > method` "chi_square_close_fit") and
  not-close fit ("chi_square_not_close_fit"), computed by WebPower's
  `wp.sem.rmsea()`, with the null RMSEA as `population > rmsea_null`
  (default 0.05). The test of exact fit stays the default. WebPower is a
  new dependency.

* Measurement invariance (E37) takes more groups (`population >
  n_groups`, up to 10, equal in size beyond two), more occasions
  (`n_occasions`, up to 10) and several factors (`factors`, up to 5, with
  `factor_correlation`), through semPower's `semPower.powerMI()` and
  `semPower.powerLI()`. The first factor's last items differ in the last
  group or on the last occasion.

* A Bayes factor test of association for tables of any size (E6,
  `target_test > method` "bayes_factor" on `chi_square_independence`):
  BayesFactor's `contingencyTableBF()` with JASP's sampling plan (rows
  fixed) and prior concentration 1 by default, or the Poisson, joint
  multinomial or columns-fixed plan (`target_test > sampling_plan`).
  Simulated with Spower: each study's table drawn from the cell
  probabilities with the total n. Checked against the exact sum over
  every table at small n. The R scripts of the exact Bayes factor tests
  no longer name bfpwr where BayesFactor does the calculation.

* `joint_power()` covers multisite trials (people randomised within each
  group): PUMP's design `d2.1_m2fr`, with powertools' ICCs converted so
  that each outcome's noncentrality is the card's (`multisite.cont()`).
  PUMP's shifted central t gives a little less power than the card's
  noncentral t with few groups (Known difference 14, stated with the
  result). A cluster-randomised trial with a baseline score is now
  refused (PUMP was given it without the baseline), and groups given with
  a size SD of 0 count as equal. The Updates tab's dates for the
  power visualiser and the moderated mediation entries are corrected.

* A Bayes factor one-way ANOVA (E18, `target_test > method`
  "bayes_factor" on `oneway_between`): BayesFactor's ANOVA Bayes factor
  (`oneWayAOV.Fstat()`, equal to `anovaBF()` on the data), with JASP's
  r scale of 0.5 for the group effects by default (`prior_scale`). BF10
  rises with F, so power is exact: the chance from the noncentral F that
  F passes the value where BF10 reaches the threshold. The no-effect side
  (strong evidence for no effect, misleading evidence) is reported as for
  the other Bayes factor tests, and the R script reproduces the result.

* The Labs picture of power covers a chi-square test
  (`power_picture_chisq()`: pwr's `pwr.chisq.test()`, the central and
  noncentral chi-square with noncentrality w^2 N, the smallest significant
  w) and a regression's R-squared (`power_picture_f2()`: pwr's
  `pwr.f2.test()`, the central and noncentral F with u and n - u - 1 df,
  the smallest significant R-squared), and `power_picture()` and
  `power_picture_paired()` take `alternative = "greater"` for a one-sided
  test (one critical value, as pwr's `alternative = "greater"`).

* Moderated mediation with parallel mediators (E40) takes a yes/no X or W,
  as the single-mediator card (E17) does, and the simulated data set for
  moderated mediation now draws a yes/no W with `rbinary_rs()` too (it
  drew W as a score).

* Mixed designs with unequal groups (`options > group_ratio` on
  `2x2_mixed` and `mixed`): no Superpower function takes unequal groups
  when a factor is within participants, so power is simulated with Spower.
  The experiment, `p_mixed_anova()`, draws each group's scores at its own
  size from `ANOVA_design()`'s means and covariances and tests the effect
  with `afex::aov_car()` (Type III, with the sphericity correction asked
  for). The exact method and the smallest detectable effect are refused;
  the sample-size search keeps whole groups in the ratio; the R script,
  the recruitment target and the simulated data use each group's own
  size. Validated against pwr's `pwr.t2n.test()` for the 2 x 2 design's
  between factor and interaction, against `ANOVA_exact()` at equal groups,
  and for Type I error (`test-validation-anova-mixed-unequal.R`).

* Moderated mediation with a yes/no X, W or both (E17, PROCESS models 7
  and 14): each drawn by power4mome's `rbinary_rs()` (`population >
  x_prob`, `w_prob`) and rescaled to mean 0 and SD 1, so paths stay per
  SD, as for E16's X; a yes/no X or W must be uncorrelated with the other
  predictor. With a yes/no W, manymome's `index_of_mome()` treats the
  moderator as categorical and stops, so the test is the difference
  between the two groups' conditional indirect effects (the index times
  the distance between W's two rescaled values, from the same Monte Carlo
  draws: the same decision). Checked against a simulation written
  separately (a yes/no variable standardised by its population mean and
  SD, OLS for each equation and its own Monte Carlo interval). With a
  yes/no X the test is slightly liberal (about 6.7% at alpha .05 with no
  moderation, against 5.3% for the separate simulation), and the results
  screen says so. A yes/no mediator is still not available.

* Moderated mediation with W on both links or the direct path (E38,
  templates `process_8`, `process_58` and `process_59`, one mediator):
  these models have no single index of moderated mediation, so the test
  is of the difference between the conditional indirect effects at two
  values of W (`target_test > effect` "conditional_indirect_difference",
  `w_values`, by default -1 and 1 SD), by its Monte Carlo or bootstrap
  confidence interval. Simulated with power4mome, with powerkit's test
  function `test_cond_indirect_diff()` (manymome's
  `cond_indirect_effects()` and `cond_indirect_diff()`). For models 58
  and 59 the fitted model is given to power4mome explicitly, leaving out
  the residual covariance of M with W that power4mome adds but lavaan
  cannot estimate when W predicts M (docs/upstream-questions.md). Checked
  against a simulation written separately (OLS for each equation and its
  own Monte Carlo interval), with the Type I error at most alpha.

* The Labs picture of power covers three more tests:
  `power_picture_paired()` (pwr's paired t-test, the central and
  noncentral t with n - 1 df), `power_picture_anova()` (pwr's one-way
  ANOVA, the central and noncentral F with k - 1 and n - k df, the
  smallest significant Cohen's f) and `power_picture_2p()` (pwr's
  two-proportion test on Cohen's h, the z statistic's two normal curves).

* A Bayes factor version of the test of two proportions (`target_test >
  method` "bayes_factor" on `two_proportions`): BayesFactor's
  `contingencyTableBF()` with independent multinomial sampling and the
  group sizes fixed, prior concentration `target_test >
  prior_concentration` (1 by default), the default of JASP's Bayesian
  contingency tables. Power is summed exactly over every possible table,
  scored with the closed form of that Bayes factor (equal to
  `contingencyTableBF()`, tested and in the check run). One-sided tests
  follow JASP's rule, with the posterior probability calculated exactly
  (Known difference 13); `population > p_sd` gives the assurance
  (Departure 15). Unequal groups as on the z test.

* Meta-analysis (E61): a moderator that is a score (template
  `meta_regression`: the average effect at the moderator's mean and the
  slope per SD of a moderator measured on each study, residual
  I-squared), tested by the Hartung-Knapp test by default (Departure 18)
  or the z test; and the test of heterogeneity (template
  `heterogeneity`: Cochran's Q from the fixed-effect fit). Both simulated
  with Spower and metafor's `rma()`, since no package computes the first
  and metapower's formula for the second disagrees with simulation.
  Checked against simulations written separately with metafor, with the
  Type I error near alpha.

* Meta-analyses whose studies give several correlated effect sizes each
  (E61, template `dependent_effects`): POMADE's `power_MADE()` for the
  test of the average effect under the correlated and hierarchical
  effects (CHE) model with robust variance estimation (J - 1 degrees of
  freedom), POMADE's default. The inputs are the average effect (d or r),
  a typical study's size (each effect's sampling variance computed as
  metapower computes it), the effects per study, the SD of the studies'
  average effects (`tau`), the SD of the effects within a study (`omega`)
  and the correlation of a study's sampling errors (`rho`); n is the
  number of studies. Checked against a simulation written separately
  with metafor's `rma.mv()` and `robust()`. New dependency: POMADE (with
  furrr).

* Whole-study simulation measured twice now covers mediation through two
  mediators (side by side or in a chain) and moderated mediation of one
  link (X to the mediator, or the mediator to the outcome); the guided
  routes ask how the mediators connect and which link the moderator
  changes, as they do measured once. New agreement checks against the
  serial mediation and second-stage moderated mediation cards
  (test-validation-whole-study-twice.R, in the `whole_study` chunk).

* App: the "Help me choose" questions and the analysis cards are easier
  to read. Each question shows its number ("Question 3"), the answers are
  numbered and the number keys choose them, and "None of these fit / I'm
  not sure" sits on its own row under the answers. The answers so far show
  the question each answered, as well as the answer. A card that runs now
  opens with three facts (how it calculates, from forms.yaml; which
  package; whether its published checks are in), lists what you'll need
  openly (it was folded), and gathers the rank-test and Bayes factor
  versions in one box; the package, the terms and the questions asked
  next stay folded. A card reached by answering questions says it is the
  analysis that fits your answers.

# powerkit 0.28.1

* The app moves between screens faster: about 40 ms on a laptop for the
  list of analyses and an input screen, from 160-200 ms. The list's
  groups, and each group of fields on an input screen, are built once and
  kept as HTML (`cached_html()`, a 32 MB `cachem` cache keyed on what
  they are built from); a field's attributes are added by walking its
  tags rather than with `htmltools::tagQuery()`; and the app's own
  functions are no longer byte-compiled on first use (`compiler::
  enableJIT(0)` in `app.R`), which added 100-200 ms to each screen's first
  visit in a new R process. The HTML is unchanged apart from indentation.
  Engine unchanged.

# powerkit 0.28.0

A batch of new features, built as one round.

* A predictor measured on each trial (E67, template `item_predictor`,
  `population > x_level` "trial"): a value that varies from trial to
  trial, such as how long a stimulus is shown, rather than one per item.
  Each participant meets every value once, rotated across the items, so
  X varies within items too and its effect may vary across items
  (`population > sd_item_slope`): y ~ x + (1 + x | participant) + (1 + x
  | item). Checked against a simulation written separately with
  lmerTest, with the Type I error near alpha.

* Predictors at all three levels (E62, template `two_level`): with
  `population > groups_per_site` the groups are in sites (classes in
  schools), with a predictor Z on each site (`variables > Z`), its
  effect between sites (`b_Z`) and its interaction with X (`b_XZ`), and
  the sites' own intercepts (`sd_site`) and, optionally, X slopes
  (`sd_site_slope`): y ~ x + w + z + x:w + x:z + (1 + x | site) + (1 + x
  | site:group). W is spread across each site's groups and Z across the
  sites, so the predictors are uncorrelated. `target_test > effect` also
  takes "site_effect" and "site_interaction"; n is a whole number of
  sites. Works with a score or a yes/no outcome. Checked against a
  simulation written separately with lmerTest, with the Type I error at
  most alpha.

* Participants and items in two conditions (E33) can plan the number of
  items (stimuli) instead of participants: `goal > unit` "items", with
  `population > participants` fixed; `goal > n` is then the number of
  items (an even number when each item is in one condition). The search,
  the exported script and the write-up count items. Checked against the
  E33 independent simulation at a fixed number of participants
  (`test-validation-mixed-model.R`).

* Precision planning (E46) for four more estimates: a difference between
  two groups' means in the outcome's units (template `mean_difference`,
  presize's `prec_meandiff()`), an odds ratio between two groups
  (`odds_ratio`, `prec_or()`, the second group's odds over the first's,
  with presize's default independence-smoothed logit interval or Gart's
  or Woolf's), an intraclass correlation (`icc`, `prec_icc()`, which gives
  the expected width but not the limits) and a standardised regression
  coefficient (`regression_coefficient`, MBESS's `ss.aipe.reg.coef()`,
  with assurance; the width at a given n is the narrowest for which the
  same function needs no more than n). New dependency: gsl (MBESS needs
  it for the regression coefficient), with the system library libgsl in
  the CI image and the online app. Validation
  (`test-validation-precision.R`): for each, the median width of
  intervals computed from their textbook formulas (the t interval, Woolf's
  logit interval, the one-way ICC's F interval and the least-squares
  interval) in simulated studies of the planned size is the width
  planned; published examples are left for the maintainer.

* A yes/no outcome in the two-level (E62, template `two_level`) and
  three-level (E68, template `three_level`) designs (`variables > Y >
  type` "binary", `population > metric` "probability"): a logistic mixed
  model built by simr's `makeGlmer()` and refitted with lme4's `glmer()`.
  E62 takes the chance of 'yes' for a typical group at the average X and
  W (`population > probability`), with every effect and SD on the
  log-odds scale; E68 each condition's chance for a typical site and
  group (`population > probabilities`) and, in place of the shares of
  variance, the SDs of the sites' and groups' intercepts and of the
  effect on the log-odds scale (`sd_site`, `sd_group`, `sd_effect_site`,
  `sd_effect_group`). Tested by glmer's Wald z test (`target_test >
  method` "wald", the default, simr's for a numeric or two-condition
  predictor) or the likelihood ratio ("likelihood_ratio"). The check run,
  exported script and simulated data set follow the model. Checked against
  a simulation written separately with glmer, with the Type I error near
  alpha.

* A Bayes factor version of the test of a correlation (`target_test >
  method` "bayes_factor" on `correlation`), by exact calculation with
  BayesFactor's `correlationBF()`: a stretched beta analysis prior on rho
  of width `target_test > prior_width`, 1 (uniform) by default, JASP's
  default, where BayesFactor's own is 1/3 (Known difference 12). At the
  same width the two-sided Bayes factor equals JASP's exact one (tested
  against its formula). The Bayes factor rises with r, so strong evidence
  is a sample correlation past a critical value, found by root-finding,
  and its chance comes from the exact distribution of r (SuppDists'
  `pPearson()`). BayesFactor and SuppDists are new imports, both already
  in the lockfile. One-sided tests truncate the prior to that side,
  against rho = 0, as JASP does. The expected correlation can carry an SD
  (`population > r_sd`, a stretched beta design prior; Departure 15). As
  for the other Bayes factor tests, the chances of strong evidence for no
  effect and of misleading evidence are given, and the exported script
  reproduces the result. Validation: `test-validation-bayes-correlation.R`
  in the `bayes` chunk, against simulated studies whose Bayes factors are
  computed without BayesFactor.

* A Bayes factor version of the test of one proportion (`target_test >
  method` "bayes_factor" on `one_proportion`), by exact calculation with
  bfpwr: the binomial Bayes factor with a Beta(a, b) analysis prior
  (`target_test > prior_a`, `prior_b`; Beta(1, 1) by default, as in JASP
  and bfpwr), the threshold as BF10 (`evidence_threshold`), and the
  expected proportion exactly or with an SD (`population > p_sd`, a beta
  design prior). Two-sided, it is bfpwr's `pbinbf01()` (the same Bayes
  factor as JASP's two-sided test). One-sided, the default is JASP's test
  of p = p0 against one side (`one_sided_null` "point"): bfpwr's two-sided
  Bayes factor times the ratio of the posterior to the prior probability
  of that side, summed over the outcomes 0 to n; bfpwr's directional test
  (p <= p0 against p > p0) is `one_sided_null` "directional". Power goes
  up and down with n, as for the exact binomial test, so the sample size
  is the smallest that reaches the target. With no effect, the chances of
  strong evidence for none and of misleading evidence are given, as for
  the Bayes factor t-tests. The exported script reproduces every version.
  Departure 15 now covers this test too (bfpwr's default design prior is
  the analysis prior). Validation: `test-validation-bayes-binomial.R` in
  the `bayes` chunk, against Bayes factors computed from their definition
  for simulated studies.

* Sequential Bayes factor designs, in the Labs Bayesian planning tool
  (`bayes_sequential()`): a Bayes factor t-test (two groups, one group or
  pairs; one- or two-sided) checked after every `step` participants from
  `n_min` on, stopping at a BF10 of `threshold` for an effect, a BF01 of
  `threshold_null` for no effect, or at `n_max`. The chances of each
  ending, the outcome of the studies that reach the maximum (BF10 above 3,
  below 1/3 or between) and the sample size at the stop (mean, median and
  80th percentile) are simulated under the design prior, drawn afresh for
  each simulated study, and with no effect, as in Schonbrodt and
  Wagenmakers (2018); bfpwr's `ptbf01()` gives a single test at `n_max`
  beside them. Every Bayes factor is bfpwr's `tbf01()`: it depends on the
  data only through t, and grows with t, so each look's thresholds are
  found once as values of t and the simulation compares each study's t
  with them, which gives the same decisions as computing the Bayes factor
  at every look (tested). With the published settings, the simulation
  reproduces the paper's examples to within about a percentage point
  (the published values are left as `TODO_PUBLISHED_VALUE` for the
  maintainer), and it agrees with a simulation written separately, which
  integrates the Bayes factor itself and uses `t.test()` at every look
  (new validation file in the `bayes` chunk).

* Assurance: where a Bayes factor card or the Labs tool averages over the
  planner's uncertainty about the effect (a design prior with an SD), the
  chance of strong evidence is named as the study's assurance, after
  O'Hagan, Stevens and Campbell (2005). Three new `refs.bib` entries:
  O'Hagan et al. (2005), Schonbrodt and Wagenmakers (2018) and Schonbrodt,
  Wagenmakers, Zehetleitner and Perugini (2017), each checked against the
  full text.

* App: the methods map in Labs is rebuilt around the questions
  researchers bring to it: where is a study like mine, what is it, what is
  it next to, and can powerkit plan it. It opens full screen with the
  families of analyses as regions; search suggests analyses as you type,
  and a panel offers common starting points. Choosing an analysis puts it
  in focus: the simpler designs that lead to it gather on its left and
  the ways to change it on its right, each line saying what changes ("with
  three or more groups", "adjusting for a covariate"), and a trail leads
  back. Its panel gives the kind of test it usually reports (t, F,
  chi-square, z, rank, a test in a fitted model, a confidence interval, a
  Bayes factor) in plain words, and "Plan this study" opens it on "Plan a
  power analysis" (asking first if a plan is in progress). The analyses
  chosen only by name (precision, Bayes factor t-tests, generic tests,
  meta-analysis) now appear too. The tags and connections are in
  `app/routing/methods-map.yaml`, a test checks that every analysis has a
  tag and every connection joins two analyses, and they await the
  statistician's review with the rest of the methods. Nothing on the map
  is calculated. The question-tree and aims views are replaced by the
  focus view (the list under the map keeps every route).

* App: the result is easier to read and use. It opens with the answer
  as one large figure (the sample size, the power, the smallest
  detectable effect or the justified alpha, the same number as the
  sentence under it) with what it assumes beside it (the effect, the test
  and the target power); links along its top lead to its parts. "How sure
  can you be?" brings the effect slider and the cautious and hopeful
  guesses into one card, and the power curves are redrawn with the target
  power and the plan's sample size marked (the cautious and hopeful curves
  appear once a value is entered). "Write it up and save it" puts the
  methods paragraph first, with a Copy button on each version, and the
  downloads after it. What is calculated is unchanged.

* App: the About and What's new tabs are redesigned, and What's new is
  renamed Updates and moved between Labs and Feedback (`?page=updates`;
  old `?page=whats-new` links still open it). About leads with what
  powerkit does and its prototype status, links to its sections, and says
  in three steps how it works. "What it can plan" shows every analysis
  that calculates, grouped by family (`tree.yaml`'s `analysis_families`)
  and marked by how it calculates (in a second, in the background,
  simulated here, or a preview with an R script); clicking one opens its
  card, as the methods map's "Plan this study" does. Trust, limits and
  feedback are cards, and each package's own `citation()` folds under
  "How to cite". Updates opens as a timeline of titles, each opening its
  description, with "Full details" showing every description (the choice
  is remembered); the latest day is open and older days fold by month; a
  search box filters them; and the browser remembers (localStorage only)
  the newest change seen, so later changes are marked New and the tab
  shows a dot until they are read. Every tab now uses the same column as
  the tab bar, the page keeps its scrollbar space so switching tabs no
  longer shifts it sideways, the top bar spans the window at every width
  (its side margins follow Bootstrap's gutter, which grows with the root
  font size), and on a phone the tabs stay on one row that scrolls
  sideways. The About page and the start banner no longer say powerkit is
  only for psychology.

# powerkit 0.27.0

A batch of new features, built as one round.

* Minimum-effect tests on the one-sample, paired and two-group t-tests
  (`target_test > method` "minimum_effect", with the smallest effect of
  interest in `population > margin`, or `population > raw > margin` in the
  outcome's own units): the effect shown to be larger than the margin, by
  pwrss's `power.t.student()` with the margin on the effect's side
  (one-sided, or outside both margins for a two-sided hypothesis). Power,
  sample size and the smallest detectable effect (pwrss's own solution);
  the exported script reproduces each. pwrss's test treats the margin as a
  value in SD units; a margin fixed in the outcome's units, tested with a
  shifted central t, gives very slightly more power (Known difference 10).
  The smallest detectable d for 57 per group and a margin of 0.2 is
  0.6735; the 0.681 a calculation by hand gives comes from using one
  group's degrees of freedom (56) instead of the test's (112).
* The two-group t-test takes a point-biserial correlation
  (`population > metric` "point_biserial", `population > r`), as G\*Power's
  point-biserial model does: d is worked out from r and the planned share
  in group 2, which gives the model's power at any allocation (G\*Power's
  example, r = .25 one-sided with power .95, needs 164). The smallest
  detectable effect is also given as r.
* A justified alpha (`goal > type` "justified_alpha", at a fixed `goal > n`):
  the significance level that minimises the weighted total of the two
  error rates, or (`goal > error_rule` "balance") makes them equal, with
  JustifyAlpha's `optimal_alpha()` on pwr's power, for the one-sample,
  paired and two-group t-tests and the correlation. The weights are how
  many times worse a false positive is than a missed effect
  (`goal > cost_ratio`, default 1) and the prior odds of an effect
  (`goal > prior_odds`, default 1). The result gives the alpha, the power
  and beta at it, and the power at the conventional alpha
  (`target_test > alpha`) for comparison; the exported script reruns
  `optimal_alpha()`. Balancing with a cost ratio q is G\*Power's
  compromise power analysis (Known difference 11: minimising, the
  default, gives a lower alpha). New dependency: JustifyAlpha (with
  BayesFactor, qpdf and their dependencies).
* `power_picture_r()`: the Labs picture of power for a correlation. pwr's
  `pwr.r.test()` power, with the two normal curves on Fisher's z scale that
  its formula uses (SD 1 / sqrt(n - 3), centred on 0 and on Fisher's z of r
  with pwr's bias correction), the critical value from the t test with
  n - 2 df, and the smallest significant r. The app's power visualiser
  offers it beside the two-group t-test.
* An independent t-test with unequal groups started its sample-size search
  below two people in the smaller group (for example four in all at 1 : 3),
  which pwr refuses; the smallest n now keeps two in each group.
* App: the "I know my analysis" list is easier to scan and use. The search
  box is larger, with a live count of matching analyses (announced to
  screen readers); common starting points (`tree.yaml`,
  `known_shortcuts`) open a card in one click; each group is a card with
  its count ("5 of 11" while searching) and its analyses in an even grid;
  the status of an analysis is a small label ("Validation in progress",
  "Coming soon", "Not in powerkit yet") instead of a line of text; "Open
  all groups" opens every group at once; Escape clears the search; and
  Back from a card returns to the same search and open groups, with focus
  on the analysis just viewed. Layout only: what each analysis opens is
  unchanged.
* App: the input screen is tidier and says what is left to fill in. Each
  group's title sits inside its box (it sat on the border); sections are
  spaced and underlined; number boxes are sized for a number and choice
  lists capped in width on wide screens; the "Don't know what effect to
  expect?" and "Not sure what number to put here?" help look alike; and
  the action bar shows how many needed answers are still empty ("4 answers
  still needed"), by the same rule as the check, going to the first one
  when clicked (opening Settings if it is there). On phones the bar keeps
  its two buttons side by side. Names of groups and outcomes that are all
  optional fold into one closed line (open once one is filled in). The
  status box drops its repeated "Runs, validation in progress". What is asked and checked is unchanged.
* Participants and items in three or more conditions (E63, design
  `mixed_model`, template `crossed_conditions`): every participant in
  every condition, a mean per condition, the SDs of participants'
  averages, of their condition effects (one shared by every condition,
  `(1 | participant:cond)`), of items' averages and of the residual, and
  the items split equally between the conditions or (with an optional
  item-by-condition SD) in every condition. Simulated with simr's
  `powerSim()`, testing that the conditions differ with lmerTest's
  Satterthwaite F test (`target_test > effect` "condition"), or one pair
  (`effect` "pairwise", `comparison`) with its Satterthwaite t test
  adjusted for all the pairs by `stats::p.adjust()` (`p_adjust`, Holm by
  default, as on the one-way ANOVA cards). The check run, exported
  script and simulated data set follow the design. Agrees with a
  simulation written separately without simr, with the Type I error near
  alpha; published value to come. Reached from the design finder's
  question on many trials or stimuli.
* Participants and items in three or more conditions (E63) may have the
  conditions between participants (`variables > X > type`
  "between_factor"): the participants split equally between the
  conditions, each with a random intercept only
  (`sd_participant_condition` doesn't apply), every participant
  responding to every item or to their condition's own block of items.
  The check run allows for the residual noise in each group's estimate
  when it checks an SD. Checked against a simulation written separately,
  with the Type I error near alpha.
* A yes/no outcome on each trial (correct or not) for participants and
  items (E33 and E63, `variables > Y > type` "binary", `population >
  metric` "probability"): each condition's chance of "yes" for a typical
  participant and item (`population > probabilities`), every SD on the
  log-odds scale and no residual SD, simulated as a logistic mixed model
  (simr's `makeGlmer()`, lme4's `glmer()`). The test is the Wald test
  (`target_test > method` "wald": glmer's z test for two conditions,
  simr's Wald chi-square through car for three or more, car's
  `linearHypothesis()` for a pair) or the likelihood-ratio test
  ("likelihood_ratio"; for a pair, against the model in which that pair
  shares a mean). The app's default is the Wald test for two
  conditions and the likelihood-ratio test for three or more, simr's
  default for a factor: there, with no difference, the Wald chi-square
  test rejected 6.2% of 2,000 simulated studies at alpha .05 and the
  likelihood ratio 5.65%. New dependency: car (already installed with
  simr).
  Checked against a simulation written separately with glmer, with the
  Type I error near alpha. The design finder's question on many trials
  or stimuli takes yes/no outcomes to these cards.
* Three levels (E68, design `mixed_model`, template `three_level`):
  people in groups in larger groups (pupils in classes in schools), with
  two conditions assigned to whole sites, to groups within each site or
  to people within each group (`population > assignment`). The inputs
  are Cohen's d over the outcome's total SD, the sites' and groups'
  shares of the variance (`icc_site`, `icc_group`), how much the effect
  varies across sites or groups where it can (`icc_effect_site`,
  `icc_effect_group`), the group size and the groups per site; n is a
  whole number of sites. Simulated with simr on y ~ cond + (1 | site) +
  (1 | site:group) (with the condition's random effects where they
  apply), tested by Satterthwaite's t test (Departure 16). Agrees with a
  simulation written separately, with the Type I error near alpha;
  published value to come. The design finder asks whether the groups
  are part of larger groups (C2).
* A predictor measured on each item (E67, design `mixed_model`, template
  `item_predictor`): participants responding to many items that differ
  on a score (word frequency), standardised across the items, in y ~ x +
  (1 + x | participant) + (1 | item): the effect per SD of the score,
  participants' own slopes and the items' variation beyond the score. A
  score outcome is tested by Satterthwaite's t test (Departure 16), a
  yes/no outcome by glmer's Wald z test or the likelihood ratio. Checked
  against a simulation written separately (lmerTest or glmer without
  simr), with the Type I error near alpha. The design finder's question
  on many trials or stimuli offers it.
* Dyadic data (E44, design `dyadic`, template `apim`): the actor-partner
  interdependence model for pairs of people, each member's X predicting
  their own Y (actor) and their partner's (partner), with the members'
  X correlated (`r_x`) and their Y residuals correlated (`r_y`), as
  standardised paths. Distinguishable members (`population >
  distinguishable` true, `members`) have their own actor and partner
  effects (`actor_1`, `actor_2`, `partner_12`, `partner_21`);
  indistinguishable members share one of each (`actor`, `partner`),
  fitted with the two constrained equal. Simulated with power4mome (the
  model fitted by lavaan in every replication), the chosen effect tested
  by `test_parameters()`, lavaan's Wald z test; n is the number of pairs.
  The check run, exported script and simulated data set (one row per
  pair) follow the design. Agrees with a simulation written separately
  (MASS and lavaan), with the Type I error near alpha; published value to
  come. App: the design finder asks pairs what the hypothesis involves
  (D1): something measured on each member (E44), conditions given to
  whole pairs (the cluster-randomised card, groups of two) or another
  design (E65, not yet covered); the result screen counts pairs.
* Dyadic data (E44): several effects tested together (`target_test >
  effect` "actor_and_partner" for indistinguishable members, or
  "both_partners", "both_actors" and "all_four" for distinguishable
  ones): joint power, the share of simulated studies in which every one
  is significant, each effect tested on the same fitted models.
* Meta-analysis subgroups (E61, template `subgroups`): does the average
  effect differ between kinds of study (a categorical moderator, such as
  lab against online)? The studies are split equally between the kinds,
  each with its own average effect (`population > effects`), and the test
  is the between-groups Q test: metapower's `mod_power()` under the
  fixed-effect model and on request under the random-effects model
  (checked against simulated meta-analyses first: 55.8% against 57.2%
  for the fixed-effect model, 31.9% against 33.9% for the random-effects
  model), or by default under the random-effects model the Hartung-Knapp
  test (metafor's `rma()` with the kinds as a moderator, `test = "knha"`,
  simulated with Spower; Departure 18). The card asks what the
  meta-analysis tests.
* Trend tests across three or more groups in a set order, both simulated
  with Spower by powerkit's own experiments. The Jonckheere-Terpstra test
  of a trend in scores (template `oneway_between` with `target_test >
  method` "jonckheere_terpstra"; PMCMRplus's `jonckheereTest()`, normal
  approximation) on normal, skewed or heavy-tailed scores, and the
  Cochran-Armitage test of a trend in proportions (new template
  `proportion_trend`; `stats::prop.trend.test()` with optional scores,
  default 1, 2, 3, ...). Both are one- or two-sided (`target_test >
  alternative`: "greater" is a rise along the order) and take unequal
  groups (`options > group_ratio`, whole numbers; attrition is allowed for
  in each group's share). A one-sided Cochran-Armitage test halves
  prop.trend.test()'s two-sided p-value when the observed trend goes the
  way predicted, which is the one-sided p-value of the Cochran-Armitage z
  statistic. `jonckheereTest()` is given the scores and their groups,
  because given a list it ignores `alternative`
  (docs/upstream-questions.md). For the example design (means 10, 11, 13,
  SD 6, 20 per group) the Jonckheere-Terpstra test has power .31 against
  the Kruskal-Wallis test's .23. Exported scripts reproduce every variant;
  validation chunk `trend` (`test-validation-trend.R`).
* The mixed designs and the two-factor within design take an SD per cell
  and correlations per pair, as the one-way repeated-measures design does:
  the 2 x 2 mixed design (`template` "2x2_mixed") an SD per cell and a
  correlation per group; the larger mixed design ("mixed") an SD per cell
  and a correlation per pair of the within factor's levels, the same in
  every group; the two-factor within design ("factorial_within") an SD
  per cell and a correlation per pair of cells. Superpower's
  `ANOVA_design()` takes them as the whole correlation matrix (0 between
  groups). The mixed and within designs take a sphericity correction
  (`target_test > correction` "GG" or "HF", Superpower's `correction`),
  and the MANOVA approach is shown beside the F test. For the interaction
  in a 2 x 3 mixed design (SDs 6, 7, 8 and 6, 8, 10; correlations 0.6,
  0.4, 0.6; n = 40) power is 26.7% uncorrected and 25.0% with
  Greenhouse-Geisser. The result screen and write-up no longer say that
  sphericity is assumed when the SDs or correlations differ (this also
  corrects the one-way repeated-measures card's wording).

* Precision planning (design "precision", E46): the sample size for a
  target confidence-interval width (`goal > type` "precision" with
  `goal > width`), or the width expected at a given n (`goal > n`), rather
  than power. Cohen's d between two equal groups, d_z for paired scores and
  a standardised mean by MBESS's `ss.aipe.smd()` and `ss.aipe.sm()`, with an
  optional `goal > assurance` (the chance the interval is no wider than the
  target), and the interval at n by `ci.smd()` and `ci.sm()`; a correlation
  (Pearson's, Spearman's or Kendall's) and a proportion (Wilson's interval
  by default, or Agresti-Coull, exact or Wald) by presize's `prec_cor()`
  and `prec_prop()`. The confidence level is `1 - target_test > alpha`.
  The result gives n, the expected interval and its width; the exported
  script reruns the package call. MBESS restores the warning level it
  changes. New dependencies: MBESS (with OpenMx and its dependencies) and
  presize. New validation chunk: `precision`.
* Simulated data sets (`simulated_data()` and the R script's data section)
  for the designs that had none: multiple regression's R-squared tests
  (independent standard normal predictors, equal weights within each
  set), logistic and Poisson regression with other predictors (one
  column, `Other_predictor`, sharing their R-squared with X and with no
  effect of its own), the two-way ANCOVA, the Cochran-Armitage trend test,
  multisite trials (site means and site effects with the ICCs
  `multisite.cont()` defines), yes/no outcomes in cluster-randomised,
  multisite and group treatment trials (the logistic models
  `crt.parallel.bin()` and `multisite.bin()` assume, and beta-distributed
  group proportions with the ICC for `irgtt.bin()`), a baseline score in
  cluster trials (explaining `baseline_r2_between` between groups and
  `baseline_r2_within` within them) and precision planning. Each choice
  the plan leaves open is stated by `simulated_data_note()`. Still
  without: the three-way interaction, meta-analysis, SEM, McNemar's test
  and the generic tests.
* `bayes_planning()`: the Labs Bayesian planning tool for a Bayes factor
  t-test (one sample, paired or two groups) at a fixed sample size. The
  analysis prior (a Cauchy prior with the scale chosen) and the design
  prior (a normal belief about the effect, with an SD for uncertainty) are
  set apart, as bfpwr keeps them. It returns bfpwr's chances of strong
  evidence for an effect, strong evidence for no effect and neither, both
  under the design prior and with no effect (`ptbf01()`); the largest
  evidence for no effect the study can give (`tbf01()` at t = 0); the
  sample size for a chosen chance of strong evidence for an effect
  (`powertbf01()`); the curves against the sample size; and the two
  priors' densities. At 120 per group, d about 0.5 give or take 0.15 and a
  threshold of 10: 71.1% for an effect, 0% for no effect (BF01 can reach
  only 7.1), and 159 per group for 80%. Checked against simulated Bayes
  factors (`test-validation-bayes-factor.R`, section 5).

# powerkit 0.26.0

Fixes from a review of 0.25.0, and its follow-ups.

* The variance tests of one and two groups are computed exactly, from the
  chi-square and F distributions the G*Power 3.1 manual gives (sections
  26.5 and 15.5), with base R's `pchisq()` and `pf()`
  (`backend-variance.R`), instead of simulated: they give the manual's
  examples exactly (N = 81 and 103; 193 per group, power 0.800105) and
  agree with Spower's simulation, which stays available with
  `options > method` "simulation". Known difference 4 is retired. The
  formula takes an allocation ratio for two groups (the simulation still
  can't). The exported script reproduces the result with base R alone.
* Hotelling's T-squared is computed exactly, by its noncentral F
  distribution (Anderson, 2003, *An Introduction to Multivariate
  Statistical Analysis*, 3rd ed., sections 5.3.4 and 5.4), with base R's
  `pf()` (`backend-hotelling.R`), instead of simulated: for one group
  against fixed values (E60; p and N - p df, noncentrality N times the
  squared Mahalanobis distance) and for a MANOVA of two groups (E59;
  p and N - p - 1 df, noncentrality N1 N2 / N times the distance). It
  gives the same power as pwrss's noncentral F tests and agrees with
  Spower's simulation, which stays available with `options > method`
  "simulation". Known difference 8 now applies only to MANOVA with three
  or more groups.
* Project rule: where no package has a formula, a closed-form result from a
  published source may be written in the engine, cited and checked against
  simulation (`CLAUDE.md`); where a method is clearly better, it becomes the
  default and the conventional one stays an option.
* Repeated-measures and mixed ANOVA from a *published* partial
  eta-squared (as SPSS, R and JASP report it) gave too little power, and
  too large a sample size, when a within factor has three or more levels:
  pwrss's `power.f.mixed.anova(rho.within = NA)` takes the noncentrality
  as f-squared times N, but a published value needs f-squared times the
  effect's error df, as Superpower's `ANOVA_exact()` and G\*Power's "as in
  SPSS" option use. The engine now rescales the value it passes to pwrss
  (`pwrss_mixed_eta()`), and the exported script does the same. Three
  conditions, means 600/620/650, SD 100, r = .6, 40 people: 60.3% before,
  88.8% now, as `ANOVA_exact()` gives. Two levels were right before and
  are unchanged; the "planned" (G\*Power) route is unchanged.
  `conventions.md` states the rescaling.
* MANOVA (E59) and one-sample Hotelling's T-squared (E60) failed on the
  result screen: `effect_from_units()` now returns NULL for designs other
  than the t-tests and equivalence tests it describes.
* 2 x 2 ANOVA with unequal group sizes (E22): the sample-size search now
  steps by the smallest N that splits into the cells' ratio
  (`cell_ratio_step()`), instead of failing with "non-conformable
  arguments".
* New `runs_simulation(spec)`: whether `run_spec()` would simulate. The app
  uses it to run long simulations (pairwise comparisons, Friedman's and
  Kruskal-Wallis tests, factorial logistic regression, the Hartung-Knapp
  meta-analysis) in the background with a progress bar, rather than
  holding up the app.
* Plain-English messages: choosing partial eta-squared with a test that
  needs means names the test in words, once; the smallest-effect message
  no longer says "goal type"; a backend's error isn't repeated twice.
* App: the meta-analysis result, write-up and ethics version count
  studies, not participants, name the test used (Hartung-Knapp or z) and
  the effect (d or r); F, chi-square and rank tests are no longer called
  "two-sided"; the pair to compare matches group names whatever their
  case; internal notes no longer show in the help; the About page lists
  every backend and no internal codes, and its opening line is current.
* App: the analysis search also finds tests by their other names (rank
  tests, post hoc, ICC, mixed models, HLM and more; `tree.yaml`,
  `search_words`), treats hyphens as spaces and matches one- and
  two-letter words only whole. "I know the terms" becomes an
  "Explanations" switch, on by default, and no longer hides the help
  under each field. The Labs tools are renamed: Methods map, Power
  visualiser and Effect size converter; "Pre-replication notes" keeps
  the term of the paper it comes from (Karhulahti et al., 2025).
* Whole-study simulation (experimental): people measured twice. A
  baseline B (`variables > B`, the outcome's first measurement) predicts
  Y (path `B->Y`), may correlate with W and with a measured X
  (`population > correlations` "X<->B", "W<->B"; 0 for two groups), and
  every analysis adjusts Y for it, as the ANCOVA card (E23) does
  (decided 31 October 2026). In the app's plan this covers the
  comparison when the ANCOVA is chosen, and the moderation and a
  mediation through one mediator measured twice, which have no card of
  their own yet; the mixed ANOVA's group x time test, moderated
  mediation and two mediators measured twice are not yet simulated. The
  check run confirms the baseline's path and correlations, the implied
  values add its correlation with Y, and the methods paragraph says that
  every analysis adjusted for the first measurement.
* Two-way MANOVA: the `manova` template takes a second between factor B
  (one row of means per combination of A and B, A's levels outer) and
  tests either main effect or the interaction (`target_test > effect`)
  with Pillai's trace of `stats::manova(y ~ A * B)`, simulated with
  Spower. The check run recovers every cell's means; the exported script
  and the simulated data set carry both factors. Checked against a
  simulation written separately (fitted in the other order), with the
  Type I error near alpha for each effect. The app's MANOVA card (E59)
  asks whether the groups come from one factor or two.
* Participants and items (E33): the condition may vary between
  participants (`variables > X > type` "between_factor"): half the
  participants in each condition, each with a random intercept only
  (`sd_participant_slope` and `r_participant` don't apply), every
  participant responding to every item (items in both conditions, with
  an optional by-item condition slope) or each condition with its own
  half of the items. n must be even. The check run, exported script and
  simulated data set follow the design; checked against a simulation
  written separately without simr, with the Type I error near alpha.
  The design finder's question on many trials or stimuli offers "each
  person is in one of them".

# powerkit 0.25.0

* Two-level model (E62, design `mixed_model`, template `two_level`):
  people within groups, with a predictor measured on each person (X), one
  measured on each group (W) and their cross-level interaction, fitted
  by simr's `powerSim()` on `y ~ x + w + x:w + (1 + x | group)` and each
  effect tested by lmerTest's Satterthwaite t test (`target_test >
  effect` "within_effect", "between_effect" or
  "cross_level_interaction"). The inputs are each effect per SD of its
  predictor, the SDs of the groups' averages and of their X effects and
  the correlation between them, the residual SD and the group size; n is
  the number of people, a whole number of groups. Agrees with a
  separately written simulation (MASS and lmerTest), with the Type I
  error near alpha; published value to come. App: a new question for
  people within groups (C1) separates conditions given to groups (E34)
  from measured predictors at either level (E62); outcomes other than
  scores still go to E34.
* Whole-study simulation (experimental): X may be two groups or
  conditions (`variables > X > type` "binary", `population > x_prob`, the
  share in the second group, 0.5 by default), drawn by power4mome's
  `rbinary_rs()`. The group comparison is the regression of Y on the
  groups (Student's t test); moderation and mediation with a yes/no X
  are simulated on the same data sets, so a study plan can give joint
  power for a group comparison with a moderation or a mediation on the
  same people. The groups must be uncorrelated with W (power4mome draws
  them on their own), as when people are randomised; the check run
  confirms the share, and the implied values give the comparison's d.
* App: an "I know the terms" setting in the top bar, remembered in the
  viewer's browser, shows the technical names first (on the cards and in
  the list of analyses) and hides the plain-English hints, the help
  under the fields and the "also called" lines; notes, assumptions,
  departures and known differences stay. Plain English stays the default.
* App: "I know my analysis" goes straight to every analysis, in closed
  groups by family (`tree.yaml`, `analysis_families`) with a search box,
  without the screening questions; a test checks every analysis is in
  exactly one group. "Help me choose" keeps the questions.
* Meta-analysis (E61): the random-effects model plans for the
  Hartung-Knapp test by default (`target_test > test` "hartung_knapp";
  Departure 18), simulated with Spower and powerkit's experiment
  `p_meta_hk()`, which fits metafor's `rma(method = "DL", test = "knha")`
  (new dependency, metafor 5.2-1); metapower's z test stays available
  (`test` "z"). It gives less power with few studies: about 16.5% against
  21.4% for d = 0.15 in ten studies of 40 with I-squared 0.5. Checked
  against a separately written simulation of IntHout, Ioannidis and
  Borm's (2014) formulas, with the Type I error near alpha. IntHout et al.
  added to `refs.bib`.
* A planned meta-analysis (E61): design `meta_analysis`, template
  `mean_effect`, through metapower's `mpower()` (new dependency,
  metapower 0.2.2). Power, or the number of studies needed (n is the
  number of studies), for the z test of the average effect under the
  fixed-effect or random-effects model, from Cohen's d or r, the size of a
  typical study and I-squared. Validated against simulated meta-analyses;
  Valentine, Pigott and Rothstein's (2010) worked examples are ready to
  transcribe. metapower's rounding of Fisher's z for r is Known
  difference 9 (up to about 1.3 points); its power for the heterogeneity
  test disagrees with simulation and isn't used
  (`docs/upstream/metapower-homogeneity.R`). Jackson and Turner (2017) and
  Valentine et al. (2010) added to `refs.bib`.
* Cohen's w, as G*Power takes it, for the chi-square tests: `population >
  metric` "w" with `population > w` on `chi_square_independence` (pwr's
  `pwr.chisq.test()`) and `chi_square_gof` (pwrss's `power.chisq.gof()`),
  the degrees of freedom from the numbers of levels. Power, sample size
  and the smallest detectable w all work; the check run confirms w and the
  df, and the exported scripts reproduce the result. A simulation needs
  the proportions, so it is refused with w in plain words, and there is no
  simulated data set. The same table gives the same power from its
  proportions and from its w (a test).
* Partial eta-squared, as G*Power takes it, for the one-way and two-way
  ANCOVA and for three-factor ANOVA with every factor between
  participants: `population > metric` "eta_squared" on `oneway_ancova`,
  `factorial_ancova` and `factorial_three`, run with pwrss's
  `power.f.ancova()` (with `k.covariates` for the ANCOVAs; the covariates'
  R-squared isn't needed, as a published ANCOVA's partial eta-squared
  already allows for them). A published F or Cohen's f converts into it.
  Three factors with a within-participants factor are refused in plain
  words. The check run confirms the error df (N minus the groups minus
  the covariates). From the same population, Shieh's method (the means
  route) and G*Power's (partial eta-squared) differ a little: 81.3%
  against 81.8% in the test example (`docs/conventions.md`, ANCOVA).
* One-way repeated measures without sphericity: `oneway_within` takes an
  SD per condition (`population > sd` as a list) and a correlation per
  pair (`population > r`, the upper triangle row by row), passed to
  Superpower's `ANOVA_design()`, and `target_test > correction` ("none",
  the default as in Superpower, "GG" or "HF"), passed to `ANOVA_exact()`
  and `ANOVA_power()`. Impossible correlation matrices are refused in
  plain words. With unequal correlations a Greenhouse-Geisser correction
  can cost several points of power (56.1% against 47.6% in the test
  example). The app's E54 asks whether the SD and correlation are the same
  in every condition, and the write-up names the correction.
* `power_picture()`: for a two-group t-test, the central and noncentral t
  densities (`stats::dt()`) with the critical t, pwr's power, beta, the
  df, the noncentrality and the smallest significant d (critical t times
  sqrt(1 / n1 + 1 / n2), Lakens, 2013). The app's Labs draws it as "A
  picture of power".
* Simulated data sets for MANOVA and one-sample Hotelling's T-squared
  (the multivariate normal scores the simulation draws) and the one-way
  ANCOVA (one standard normal covariate carrying all of the covariates'
  R-squared, the outcome with the unadjusted SD within each group). New
  `simulated_data_note()` says what a data set chooses that the plan
  leaves open; the app shows it under the download.
* Friedman's test: `target_test > method` "friedman" on `oneway_within`,
  with `population > score_shape` (normal, skewed or heavy-tailed).
  Simulated with Spower and powerkit's own experiment, `p_friedman()`
  (`stats::friedman.test()`), on scores that are each condition's mean, the
  person's own level and a deviation of the chosen shape, so the
  correlation between conditions is r (at least 0). Checked against a
  simulation written separately with `MASS::mvrnorm()`; Type I error near
  alpha for every shape. The app offers it on E54, whose card no longer
  says the ANOVA figure only approximates it.
* Spearman's rho and Kendall's tau on skewed or heavy-tailed scores:
  `population > score_shape` on the correlation template, drawn by
  powerkit's `shaped_pair_scores()` and passed to Spower's `p_r()` as its
  generator; normal scores keep Spower's own. The app's write-up now names
  the rank correlation (it said "a Pearson correlation"), and neither the
  formula's departures nor the formula-based explore panel are shown for
  it.
* Pairwise comparisons after a one-way ANOVA: `target_test > effect`
  "pairwise" with `method` "t_test" on `oneway_between` and
  `oneway_within`, `comparison` (the two levels whose difference is
  tested) and `p_adjust` ("holm", the default, "bonferroni" or "none").
  Simulated with Superpower's `ANOVA_power(p_adjust =)`, which adjusts the
  p-values of all the pairwise t-tests together; the power is the chosen
  pair's (`pc_results`). Bonferroni's power matches `stats::power.t.test()`
  at alpha / m. Departure 17: Holm's adjustment by default where
  Superpower adjusts none. The app offers it as a test version on E18 and
  E54.
* One-sample Hotelling's T-squared: template `basic_test/hotelling_one`
  (one group, two to nine outcomes `Y1` to `Y9`) with `population > means`,
  `mu0` (the fixed values), `sds` and `r`, `target_test > method`
  "hotelling_t2". Simulated with Spower and powerkit's own experiment,
  `p_hotelling_one()`: multivariate normal scores, and the test of the
  intercept of `lm(scores - mu0 ~ 1)` (`stats::anova()`, exact with one
  group). Matches the exact noncentral F test (0.620 against 0.6195 at
  N = 40 for the example). Known difference 8 now covers it. The app's
  card is E60, reached from F2.

# powerkit 0.24.1

* Effect-size conversion: a t statistic, or an F with one numerator df,
  is converted into Cohen's d or d_z by psych's `t2d()`, the exact
  relation (d = t / sqrt(n) for one group or pairs, t sqrt(1 / n1 + 1 / n2)
  for two groups; Lakens, 2013, now in `refs.bib`), instead of effectsize's `t_to_d()` and `F_to_d()`, which
  divide by the error df and assume equal groups (`conventions.md`,
  "Effect-size conversion": 2.6% larger d for one group of 20, 11% smaller
  for groups of 10 and 30). `conversion > n1` and `n2` now enter a t or F
  conversion, and are refused when only one is given, for a design with one
  group, or with more error df than n1 + n2 - 2. The provenance and the
  citations name the package that converted (psych, or effectsize for r, d
  and odds ratios); psych is now cited whenever it ran, safeguard power
  included. A spec saved with 0.24.0's conversion keeps its value, and
  `effect_conversion$earlier` says so.
* `reproduce_project()` runs a simulation on the number of cores the
  project records (`provenance > cores`, now saved): Spower, simr and
  InteractionPoweR draw one random stream per core, so the same seed gave
  another answer on another number of cores, and a saved project failed to
  reproduce. A file saved before this says why a simulated result may
  differ.
* The app: the two-group t-test card and Labs' "Plan from a published
  result" take the published group sizes for a conversion; the result and
  the write-up name the package that converted. The MANOVA card says why it
  asks for means rather than an effect size. An unexpected engine fault on
  the input screen, the whole-study plan or Labs now gives a plain message
  instead of R's own.
* `man/` regenerated with roxygen2 8.1.1; three pages had fallen behind
  their sources.
* Repository: the app's suite runs on GitHub as two jobs side by side
  (`test-results.R`, and the rest). `scripts/setup-cloud-session.sh` writes
  the shell settings R needs to `~/.powerkit-env.sh`, sourced from the
  first line of `~/.bashrc`, where non-interactive shells read it too;
  `CLAUDE.md` gives test and check commands that work without devtools.
  `docs/status.md` is again a short current-state page with item numbers
  that match `next.md`; `adding-a-test.md`'s old queue is gone.
* Tests: the mixed-model tests share one simulation instead of running
  three (about half that file's time).

# powerkit 0.24.0

* One-way MANOVA: template `basic_test/manova` (two or more groups, two to
  nine outcomes named `Y1` to `Y9`) with `population > means` (one row per
  group), `sds` (one per outcome) and `r` (between every pair of outcomes),
  tested with Pillai's trace (`target_test > method` "pillai_trace"; with
  two groups, Hotelling's T-squared). Simulated with Spower and powerkit's
  own experiment, `p_manova()` (multivariate normal scores from
  SimDesign's `rmvnorm()`, `stats::manova()`); SimDesign is a new import.
  Exported scripts carry the experiment. Known difference 8.
* `joint_power()`: the chance that every one of several outcomes of the
  same randomised comparison is significant, with PUMP's `pump_power()`
  (designs `d1.1_m1c` for independent t-tests and `d2.2_m2rc` for
  cluster-randomised trials), given each outcome's effect, one correlation
  between the outcomes and the study's N. PUMP is a new import (1.0.5, in
  `renv.lock` with the packages it needs). The app's study plan offers it.
* `refs.bib` adds the four sources of the app's new latent profile and
  latent class guidance card: Tein, Coxe and Cham (2013), Nylund,
  Asparouhov and Muth<U+00E9>n (2007), Nylund-Gibson and Choi (2018) and Spurk
  et al. (2020).
* `write_study_plan()` and `read_study_plan()`: several analyses in one
  file (format "powerkit-study-plan"), each stored as a project, so each
  reopens and reproduces on its own with `reproduce_project()`. The app's
  study plan saves and opens through them.
* `refs.bib` adds Brysbaert and Stevens (2018), whose Table 2 (a
  masked-priming lexical-decision study) gives the example values the app
  now shows beside each input of the crossed participants-and-items model.
* Moderation by its R-squared change: template `two_way` takes
  `population > metric` "r2_change" with `r2_change` (the R-squared the
  product term adds) and optional `r2_main` (X and W's R-squared, 0 if not
  given), instead of InteractionPoweR's correlations. Power from pwrss's
  `power.f.regression()` with Cohen's f^2 = R2_change / (1 - R2_full), the
  fixed-model test G*Power uses; slightly above InteractionPoweR's own
  formula (Known difference 7, sized in `conventions.md`). Reliability and
  yes/no X or W still need the correlations, and say so; no simulated data
  set. The moderation input screen asks how the interaction is given.
* Repeated-measures and mixed ANOVA by effect size: templates
  `oneway_within`, `2x2_mixed` and `mixed` take `population > metric`
  "eta_squared" with `eta_squared` and `eta_source`: "published" (as a
  repeated-measures ANOVA reports it, already reflecting the correlation
  between measurements) or "planned" (G*Power's default, with the
  correlation in `population > r`). Power from pwrss's
  `power.f.mixed.anova()` (`rho.within = NA` for the published kind;
  sphericity assumed). A published F converts only into the published
  kind. The app's input screens ask which kind it is, required, with no
  default. Validation placeholder for the G*Power manual's repeated-measures
  example (`test-validation-anova-eta.R`).
* App, Labs: "Plan from a published result" takes an effect as a paper
  reported it (a t or F statistic, r, d, an odds ratio or f, or the
  effect size itself, for two groups, paired data, one group, a
  correlation or a between-participants ANOVA) and shows the converted
  effect size (`convert_effect()`) and the safeguard effect size
  (`safeguard_effect()`, for the t-tests and the correlation), with a note
  that published effects tend to be too large. The app only calls the
  engine.
* Between-participants ANOVA by its effect size: templates
  `oneway_between`, `2x2_between` and `factorial_between` take
  `population > metric` "eta_squared" with `population > eta_squared`, the
  partial eta-squared of the effect tested (for one factor, its
  eta-squared), as G*Power takes it, instead of group means. Power comes
  from pwrss's `power.f.ancova()` (no covariates, equal groups, the ANOVA F
  test; Welch's F, rank tests and unequal cells still need means, and say
  so). `convert_effect()` also turns a published F (with both dfs, new
  `conversion > df`) or Cohen's f into it. The check run confirms pwrss's
  df and its f^2 (noncentrality / N); the R script reproduces the result;
  no simulated data set (there are no means to draw from); the smallest
  detectable effect isn't available on this route yet. The app's one-way,
  2 x 2 and factorial input screens offer "An effect size: partial
  eta-squared, as in G*Power" beside the means. Validation placeholders in
  `test-validation-anova-eta.R` (anova chunk).
* Effect-size conversion: `effect_justification > conversion` gives the
  effect as published in another form (`from`: "t", "F" with one
  numerator df, "r", "d" or "odds_ratio"; `value`; `df_error` for t and F;
  optional `n1`, `n2` for r and d with unequal groups), instead of the
  population effect. `validate_spec()` converts it with the effectsize
  package before the schema is checked, puts the result in the population
  (d for the one-sample and independent t-tests, d_z for the paired t-test,
  r for the correlation) and records it as `conversion > result`; it then
  feeds safeguard power if that is asked for. New exported
  `convert_effect()`. The result gains `effect_conversion` (the published
  value, the converted effect and the effectsize call), the provenance and
  the citations export list effectsize, and the app's input screens for
  those four cards ask "Is your effect size published in another form?",
  with the conversion shown beside the result and in the write-up.
  effectsize 1.0.3 and its dependencies (bayestestR, datawizard, insight,
  parameters, performance) are added to `renv.lock`, with insight 1.6.0:
  1.7.0, released the same day, was not yet on the package server CI uses.

# powerkit 0.23.0

* Participants responding to many items in two conditions (E33): design
  `mixed_model`, template `crossed_two_condition`. The condition varies
  within participants; items are in one condition each (`item_design`
  "between", the default) or in both ("within", with an optional by-item
  slope). Inputs in the outcome's units: the difference, the SDs of
  participants' intercepts and slopes (and their correlation), of items'
  intercepts and of the residual, and the number of items; `goal$n` is the
  number of participants. Simulated with simr's `powerSim()` on a
  `makeLmer()` model, the condition tested with lmerTest's Satterthwaite t
  test (`fixed("cond", "sa")`, Departure 16, not simr's default `"z"`). The
  check run refits a large simulated data set and recovers every value;
  exported scripts call simr alone; the simulated data set is long (one
  row per trial). New dependencies: simr and lmerTest (and lme4,
  already installed). In the app, the E33 card calculates (power in the
  app, the number of participants from the R script), reached through a
  new question after "Many trials or stimuli per person".
* Mediation with a yes/no X (E16): templates `process_4` and `process_6`
  take a binary X, drawn by power4mome's `rbinary_rs()` with
  `population$x_prob`, the share in X's second level (0.5 if omitted), and
  rescaled to SD 1, so the paths stay standardised. The check run recovers
  the split; exported scripts pass `x_fun`; simulated data show X as its
  level names. `implied_group_difference()` now returns one entry per
  difference and covers each mediator that X alone predicts (the general
  relation for an unequal split, `psych::r2d()` for equal groups). In the
  app, the E16 card calculates (one mediator), and the parallel and serial
  mediation screens ask whether X is a score or two groups.
* Moderated regression with a yes/no X or W (E15): template `two_way`
  takes a binary X or W, simulated with InteractionPoweR's
  `power_interaction(k.x1 or k.x2 = 2)` (a 50/50 split; the yes/no
  variable's correlations are those of the observed 0/1 data). A
  reliability for the yes/no variable is refused; both variables yes/no
  is pointed to the 2 x 2 ANOVA; sensitivity analysis isn't offered (the
  fixed-model formula assumes continuous variables, and is used only to
  bracket the sample-size search). New `implied_group_difference()`: the
  difference between the groups that the yes/no variable's correlation
  with Y implies (`psych::r2d()`). Exported scripts and simulated data
  use the two-level variable. In the app, the E15 card calculates.
* Simulated data sets for planned contrasts (Spower's `gen_anova.test()`
  with equal SDs), logistic and Poisson regression with one predictor
  (X standardised or a yes/no group, Y from the model pwrss's formulas
  assume; only without other predictors) and cluster trials with a score
  outcome (cluster-randomised and group treatment: a random intercept per
  group with variance `icc`, total SD 1; a `cluster` column numbers the
  groups). Multisite trials, yes/no cluster outcomes and a baseline
  covariate aren't covered yet.
* Simulated data sets for more designs: the rank tests (scores of the
  chosen shape, shifted by the effect), equivalence and non-inferiority
  tests (drawn as the t-test, two proportions or correlation they test),
  one proportion, goodness of fit, two independent and two dependent
  correlations (Spower's `gen_r()` and `gen_2r()`), factorial logistic
  regression (each cell's 'yes' with its proportion) and ordinal outcomes
  in two groups (group 2's shares from `Hmisc::pomodm()`). McNemar's test
  isn't covered: its spec gives only the discordant proportions.
* Unequal group sizes in a 2 x 2 between-participants ANOVA:
  `options$cell_ratio`, the relative size of each cell (two rows of two
  positive whole numbers), for template `2x2_between`. `goal$n` is split
  in that ratio and must give whole cells. Power is simulated with
  Superpower's `ANOVA_power()` and one n per cell (Type III sums of
  squares); the exact method and sensitivity analysis are refused, since
  `ANOVA_exact()` takes equal cells only, and `cell_ratio` is refused for
  any other template. Checked against pwrss's `power.f.ancova.shieh()`
  with one covariate that explains nothing. Recruitment, exported scripts
  and the simulated data download use the unequal cells. In the app, the
  unequal-groups card (E22) now calculates; a mixed design with unequal
  groups goes to the safety net.
* Technical details: `run_spec()` results have `details`, the test's
  statistic, degrees of freedom, critical value(s) and noncentrality at
  the n analysed, read from the backend package's own output (pwrss's
  `df`, `ncp` and `t.alpha` / `f.alpha` / `z.alpha` / `chisq.alpha`;
  for z tests, the mean of z under the alternative; for the exact test of
  one proportion, its critical counts and actual alpha). pwr returns
  none, so for Student's t-tests, the two-proportions z test and the
  chi-square test of independence pwrss's own version of the same test
  supplies them, only when its power equals pwr's. Superpower's exact
  ANOVAs give df (the ANOVA table) and noncentrality (`main_results`),
  with the critical F from `stats::qf()`, kept only if they reproduce
  Superpower's power. `NULL` for simulated results, sensitivity analyses
  and backends that don't report them. In the app, a folded section
  "Technical details (for checking against G*Power or R)" under "How it
  was calculated" shows them, or says why they aren't given.
* A simulated required sample size now reports the power reached there:
  `n_required$power`, with `power_lower` and `power_upper`, the fitted
  probit curve's power at the required n and its 95% interval. The app
  shows it under the result, as it already did for exact results.
* Factorial logistic regression: template `factorial` for design
  `logistic_regression` (A and B between-participants factors, a yes/no
  Y, and `population$probabilities`, the proportion of 'yes' in each
  cell, one row per level of A; `target_test$method` `"wald_chi_square"`
  and `effect` one main effect or the interaction). Simulated with
  Spower's `p_glm(family = binomial())`: the logistic model with both
  factors and their interaction in effect (sum-to-zero) coding, its
  coefficients solved so that every cell's proportion is reproduced
  exactly, and the Wald test of the effect's coefficients through
  `car::lht()`. Equal cells. The check run recovers every cell's
  proportion; exported scripts call Spower alone. In the app, the
  factorial logistic regression card now calculates.
* Ordinal outcomes in two groups: design `ordinal_regression`, template
  `ordinal_two_groups` (X, the two groups; Y, categorical with its levels
  in order; `population$probabilities`, group 1's share in each
  category, and `population$odds_ratio`, group 2 against group 1 under
  proportional odds). Power is powertools' `propodds()` (Whitehead's
  method, two-sided), which matches Hmisc's `popower()`; an odds ratio
  below 1 is passed as its reciprocal, which gives the same power. Groups
  may differ in size (`options$allocation_ratio`). Shares that don't
  match the categories or don't add up to 1 are refused in plain
  English. In the app, the ordinal outcome card now calculates.
* Moderated mediation with parallel mediators: templates `process_7` and
  `process_14` take mediators M1, M2, ... as well as a single M, with
  `population$residual_correlations` between them and
  `target_test$path` (`"X->Mk->Y"`) naming the mediator whose index of
  moderated mediation is tested. In model 14 the product of Mk and W is
  `MkW`. power4mome fits every mediator's equation and the residual
  covariance; in a model with a product term power4mome reads that value
  as the residual correlation (checked by simulation), so it is passed
  as given. The check run recovers every path and the residual
  correlation. In the app, the moderated mediation card for several
  mediators calculates (a preview, then an R script), with the link W
  changes chosen on its input screen; the guided route sends a moderator
  of three or more groups to the "no end point" note rather than to that
  card.
* Three-way regression interactions: template `three_way` for design
  `regression_interaction` (variables X, W, Z and Y; the correlations of
  X, W, Z and the products XW, XZ and WZ with Y, the correlations among
  X, W and Z, optional reliabilities, and `population$b_XWZ`, the
  standardised coefficient of the three-way product; `target_test$effect`
  `"three_way_interaction"`). Power is InteractionPoweR's analytic
  `power_interaction_3way_r2()` (the change in R-squared when XWZ is
  added; predictors treated as fixed, as InteractionPoweR has no
  three-way simulation). Correlations InteractionPoweR can't turn into a
  valid matrix are refused in plain English. The check run confirms the
  values InteractionPoweR received; exported scripts call it alone. In
  the app, the three-way interaction card (reached from the design
  finder's moderation questions) now calculates, with an input screen.

# powerkit 0.22.0

* Simulated data sets: `simulated_data(spec, n, seed, file)` draws one
  data set of `n` participants from the spec's population with the
  backend's own generator (Spower's `gen_*()`, Superpower's
  `ANOVA_design()`, InteractionPoweR's `generate_interaction()`,
  power4mome's `power4test(do_the_test = FALSE)`), and writes it as CSV.
  The first column, `SIMULATED_NOT_REAL_DATA`, marks every row; columns
  are named after the variable labels, in a form SPSS, JASP, jamovi,
  Python and R all accept; repeated measures are one row per
  participant. `simulated_data_available()` says whether a design is
  covered (the basic tests except the rank tests, the Superpower ANOVA
  designs, Welch's ANOVA, regression interactions, mediation and
  moderated mediation). The R script from `export_script()` ends with
  the code that builds the same data set for the same seed. In the app,
  a CSV download on the results screen, with a note that it is for
  writing analysis code, not evidence or a pilot.
* Non-inferiority: templates `noninf_independent`, `noninf_paired`,
  `noninf_one_sample` and `noninf_two_proportions` for design
  `equivalence_test`, with `target_test$method = "non_inferiority"`,
  `population$margin` and `population$better` (`"higher"` or `"lower"`).
  A one-sided test against the margin, by pwrss's `power.t.student()` and
  `power.z.twoprops()` (`margin`, `alternative = "one.sided"`). pwrss
  picks the side from the sign of the effect minus the margin, so the
  spec checks refuse an expected effect at or beyond the margin, in plain
  English. Unequal groups through `options$allocation_ratio`. Exported
  scripts call pwrss alone. In the app, four more choices under "What you
  are comparing" on the equivalence screen.
* Spearman's rho and Kendall's tau: `target_test$method = "spearman"` or
  `"kendall"` for template `correlation`, simulated with Spower's
  `p_r(method =)` on bivariate normal scores whose Pearson correlation is
  `population$r`. In the app, a test version on the correlation screen.
* The Pitman-Morgan test of two paired variances: template
  `paired_variances` (`population$var1`, `var2` and `r`, the correlation
  between the measurements), simulated with Spower's `p_r()` on the sum
  and the difference of the paired scores, whose correlation is zero
  exactly when the variances are equal. In the app, its own card (E57),
  reached from the design finder's variance question when each person is
  measured twice.
* Measurement invariance over time: `population$over = "occasions"` for
  template `invariance`, with `population$stability` (the factor's
  correlation between the two occasions), by semPower's
  `semPower.powerLI()`, the same people measured twice. In the app, an
  "Across what" question on the invariance screen.

# powerkit 0.21.0

* Structural equation models: three templates for design `sem`, each the
  chi-square difference (likelihood ratio) test of one restriction
  against the model without it, by semPower's own functions. Measurement
  invariance (template `invariance`, `semPower.powerMI()`): one factor of
  `population$indicators` items with loading `population$loading` in two
  groups, the last `population$noninvariant` items having loading
  `population$loading_group2` (level `"metric"`, against the configural
  model) or intercepts shifted by `population$intercept_difference` item
  SDs (level `"scalar"`, against the metric model) in the second group;
  `options$allocation_ratio` splits n between the groups. The correlation
  between two factors (template `factor_correlation`,
  `semPower.powerCFA(nullEffect = "cor = 0")`), from each factor's items
  and loading. One slope of a latent regression (template
  `latent_regression`, `semPower.powerRegression()`), with one to five
  latent predictors, one correlation between every pair, and the items and
  loading of every factor. Power at each n is `semPower.postHoc()` on the
  F0 of one call to the function, which is what it computes at that n.
  Spec checks in plain English (an item must stay invariant; impossible
  slopes or predictor correlations). `sem_summary()` gains `template`, and
  gives the restriction's df for these templates. Exported scripts call
  semPower alone and reproduce the result. Unit tests against each
  function called directly, power and required N
  (`test-backend-sempower.R`); validation file
  `test-validation-sem-latent.R` (chunk `sem_latent`) with published
  placeholders and checks against semPower's simulated power. In the app,
  the latent variables card's screen starts with "What you want to test".

* Welch's one-way ANOVA: `target_test$method = "welch_f"` for template
  `oneway_between`, simulated with Spower's
  `p_anova.test(var.equal = FALSE)`, with `population$sds` (each group's
  SD, in the outcome's own units; `sd` for every group if absent). The
  check run recovers each group's mean and SD; exported scripts call
  Spower alone. In the app, a test version on the one-way ANOVA screen.
* Equivalence for a correlation (template `tost_correlation`,
  `TOSTER::power_z_cor(alternative = "equivalence")`) and for two
  proportions (template `tost_two_proportions`,
  `TOSTER::power_twoprop(alternative = "equivalence")`, equal groups). In
  the app, two more choices under "What you are comparing" on the
  equivalence screen.
* Repeated measures: the result gains `manova` (`manova_summary()`), the
  MANOVA approach's power (Pillai's trace) at the n analysed, from the
  same `Superpower::ANOVA_exact()` run, when the target effect involves a
  within factor with three or more levels. The result screen and the
  write-up give it beside the univariate F.

# powerkit 0.20.1

* The package description (`DESCRIPTION`), `CITATION.cff` and the README
  now name every backend powerkit calls (pwrss, powertools, TOSTER,
  semPower and bfpwr were missing) and every family of designs it runs.
  The README's status table, which still listed only the first seven
  designs, now groups everything that runs by family and package.
* `_dependencies.R` declares bfpwr, TOSTER and psych, which the engine
  imports, and pkgload, which the app uses to load the engine from source.
  `scripts/setup-cloud-session-apt.sh` installs exactly this list, so
  without them the engine couldn't be installed on that route. A test in
  the app's suite (`test-repo-consistency.R`) now checks that every
  package the engine imports is declared there.
* In the app, when the engine isn't available, the input screen now says
  how to get it (start with `run_powerkit.R`, or use the online app)
  instead of only that it is missing; `run_routing_prototype.R` warns at
  start-up when the engine can't be loaded. The "How you adjusted it"
  field for an effect from a previous study now asks for the reason when
  the effect was kept as published.
* In the app, names of variables and their levels (groups, conditions,
  the outcome) are optional: they only label the result and the write-up.
  An empty name stands for a neutral one taken from the field's label
  ("Group 1", "Outcome"), shown greyed in the box. Lists of level names,
  which set how many levels there are, are still needed.
* Documentation: the app's READMEs and header comments no longer say the
  app calculates nothing, and five relative links in `docs/archive/` that
  broke when those pages moved there now resolve.

# powerkit 0.20.0

* Bayes factor t-tests (one sample, paired, two groups): templates
  `one_sample_t`, `paired_t` and `independent_t` with
  `target_test$method = "bayes_factor"`, computed in closed form by bfpwr's
  `powertbf01()` (new dependency, bfpwr 0.1.6; Pawel & Held, 2025). Power
  is the probability that the JZS Bayes factor BF10 reaches
  `target_test$evidence_threshold` (default 10, bfpwr's), with a Cauchy
  analysis prior of scale `target_test$prior_scale` (default 1/sqrt(2),
  bfpwr's) and a normal design prior on the effect with SD
  `population$effect_sd` (default 0: exactly the effect entered;
  Departure 15). These tests have no alpha (the schema refuses one), no
  simulation and no sensitivity goal; two groups must be equal. The result
  gains `bayes`: the settings and, at the analysed n, the probability of
  strong evidence for no effect and of misleading strong evidence for an
  effect when there is none (`ptbf01()`). Exported scripts call bfpwr.
  bfpwr treats the effect estimate as normal, so at small samples it gives
  a little less power than simulated Bayes factors (Known difference 6).
  Unit tests against direct bfpwr calls (`test-backend-bayes.R`);
  validation file `test-validation-bayes-factor.R` (chunk `bayes`) with a
  published placeholder, checks against simulated Bayes factors, the
  no-effect side and the size of Known difference 6. In the app, the
  one-sample, paired and two-group cards offer the Bayes factor t-test as a
  test version.

# powerkit 0.19.0

* Three-factor ANOVA (design `factorial_anova`, template
  `factorial_three`): three crossed factors `A`, `B` and `C`, each a
  `between_factor` or a `within_factor` with two or more levels, the
  between factors listed first. Means are a nested array (A by B by C),
  with one SD and, when any factor is within participants, one
  correlation `r` between every pair of a participant's cells, so
  sphericity holds. Power for any main effect, two-way interaction or the
  three-way interaction (`target_test$effect`: `main_effect_A`/`B`/`C`,
  `interaction_AB`/`AC`/`BC`/`ABC`) on Superpower's `ANOVA_exact()` (or
  `ANOVA_power()` by simulation), with the design string built from the
  factor types (such as `"2b*2w*2w"`). `goal > n` is the total number of
  participants, split equally across the combinations of the between
  factors. No sensitivity goal yet. Unit tests against direct
  `ANOVA_exact()` calls (`test-backend-factorial-three.R`); validation
  file `test-validation-anova-three.R` (chunk `anova`) with a published
  placeholder, analytic and simulation checks and a Type I error check. In
  the app, a new three-factor ANOVA card, reached from the design finder's
  "how many factors" question.

# powerkit 0.18.0

* Rank tests, simulated with Spower: the Wilcoxon signed-rank test for one
  sample (`one_sample_t`) and for pairs (`paired_t`), with
  `target_test$method = "wilcoxon_signed_rank"`; the Mann-Whitney test
  (`independent_t`, `"mann_whitney"`, unequal groups allowed); and the
  Kruskal-Wallis test (`factorial_anova/oneway_between`,
  `"kruskal_wallis"`). Spower's `p_wilcox.test()` and `p_kruskal.test()`
  run the tests on scores drawn from `population$score_shape`: `normal`
  (the default), `skewed` (standardised chi-square with 10 df, as in
  Spower's examples) or `heavy_tailed` (t with 3 df, rescaled to SD 1),
  shifted by the effect, so d, d_z and the means in SD units mean what
  they mean for the t-tests and ANOVA. The signed-rank test assumes
  symmetric scores (or differences), so `skewed` is refused for it. No
  formula (`options$method = "exact"` is refused), and no sensitivity goal
  yet. Exported scripts write the score generators out. Unit tests against
  direct Spower calls (`test-backend-rank.R`); validation file
  `test-validation-rank-tests.R` (chunk `rank`) with placeholders for
  G*Power's values, direct-call and Type I error checks, and the size of
  the difference from the t-test. Known difference 5 in
  `docs/conventions.md`: G*Power adjusts the t-test by an efficiency factor
  instead of simulating the rank test. In the app, the one-sample,
  paired, two-group and one-way ANOVA cards offer the rank test as a test
  version.

# powerkit 0.17.0

* Two-factor ANOVA beyond the 2 x 2 between and mixed designs (design
  `factorial_anova`): template `factorial_within`, both factors within
  participants, 2 x 2 or larger (Superpower's `"kw*mw"` design, one SD and
  one correlation between every pair of cells, so sphericity holds; the
  correlation must be above -1 / (cells - 1)), and template
  `factorial_between`, both factors between participants with at least one
  at three or more levels (`"kb*mb"`, equal cells, one SD; 2 x 2 stays
  `2x2_between`). Either main effect or the interaction, on
  `ANOVA_exact()` (`ANOVA_power()` on request); power and the required
  sample size, no sensitivity goal yet. `population$means` has one row per
  level of A, as for `mixed`. The check run recovers every cell's mean and
  SD and, for the within design, every pairwise correlation. New example
  specs `anova_factorial_within.json` and `anova_factorial_between.json`;
  unit tests against `ANOVA_exact()` called directly; validation file
  `test-validation-anova-factorial.R` with placeholders, in the `anova`
  chunk.

* Two-way ANCOVA (template `factorial_anova/factorial_ancova`): two
  crossed between factors, adjusting for one or more covariates, either
  main effect or the interaction, by pwrss's `power.f.ancova.shieh()`
  (Shieh's method) with `factor.levels = c(k, m)` and the effect's rows of
  pwrss's `factorial.contrasts()` (pwrss alone tests only the interaction).
  Equal cells, one SD; power and the required sample size. Agrees with
  Superpower's `ANCOVA_analytic()` in the unit tests
  (`test-backend-factorial-ancova.R`); validation file
  `test-validation-anova-ancova.R` with placeholders, chunk `ancova`. New
  example spec `anova_factorial_ancova.json`. In the app, the ANCOVA card
  (E23) asks whether the groups are formed by one factor or two.

* App: cards E20 (two-factor within, now 2 x 2 or larger) and E21
  (two-factor between beyond 2 x 2) calculate, with input screens taking
  the cell means as a table. The design finder sends "both factors:
  everyone got every level" to E20; E21's card says three-factor designs
  are not covered yet.

# powerkit 0.16.1

* The app opens faster when a new copy of it starts: the About tab's
  credits now read each package's `citation()` without loading the
  package (`about_citation_text()` checks `system.file()` instead of
  `requireNamespace()`). Loading the backends there took about 2.5 of
  the 3 seconds a new app process spent before showing its first page;
  the backends now load when a calculation first needs them. The credits
  shown are unchanged.

# powerkit 0.16.0

* Clustered designs (card E34) with a yes/no outcome: `population$metric`
  `"proportion"` with `p1`, `p2` and `sigma_u` (the SD between groups, or
  of the effect across groups, on the log-odds scale) runs on powertools'
  `crt.parallel.bin()` or `multisite.bin()`, the z test of the log odds
  ratio (Y binary, effect `odds_ratio`, method `logistic_mixed`). Power
  and the required number of participants (a whole number of groups);
  no sensitivity goal, and groups of equal size only (`cluster_size_sd`
  is refused; see `docs/upstream-questions.md`). `cluster_summary()` now
  returns `outcome` and `sigma_u`. The exported script prints powertools'
  `crt.varexplore()` or `ms.varexplore()` table. New example specs
  `cluster_randomised_binary.json` and `multisite_binary.json`.

* Group treatment trials (design `cluster_trial`, template
  `group_treatment`; card E34): people are randomised one by one and the
  second condition is delivered in groups (for example, group therapy
  against individual treatment), the same number of people in each
  condition. A score runs on powertools' `irgtt.cont()` (t test with
  Satterthwaite df), a yes/no outcome on `irgtt.bin()` (z test of the
  difference in proportions); both inflate the grouped condition's
  variance by 1 + (m - 1) ICC. Power, the required number of participants
  (a whole number of groups, and as many people again) and, for a score,
  the smallest detectable d, found from the t-based power by root-finding
  rather than `irgtt.cont()`'s normal approximation (which falls a few
  points short of the target power; `docs/conventions.md`).
  `cluster_summary()` gains `grouped_design_effect`. New example specs
  `group_treatment.json` and `group_treatment_binary.json`.

* Clustered designs with a score outcome can adjust for a baseline score
  (one covariate): `population$baseline_r2_within` and, for a
  cluster-randomised trial, `baseline_r2_between`, passed to
  `crt.parallel.cont()` as `ncov = 1`, `RsqW` and `RsqB` (df J - 3), or to
  `multisite.cont()` as `Rsq`. `cluster_summary()` gains `baseline` and
  `design_effect_without_baseline`; its `design_effect` includes the
  adjustment, as powertools computes it. The help page's description of
  `RsqB` and `RsqW` is recorded in `docs/upstream-questions.md`.

* App: the "People nested in groups" screen asks whether the outcome is a
  score or yes/no, and for yes/no asks for the proportion in each
  condition and how much the groups differ. The result and the write-up
  describe the yes/no analysis. A third choice of assignment covers
  studies where only condition 2 is delivered in groups, and an optional
  question about a baseline score; a field in `forms.yaml` may name
  another to stand for it when left empty (`copy_if_empty`).

# powerkit 0.15.0

* Mixed ANOVA beyond 2 x 2 (design `factorial_anova`, template `mixed`;
  card E55): one between-participants factor A by one within-participants
  factor B, at least one with three or more levels (for example group by
  time with three timepoints), by Superpower's `ANOVA_exact()` on the
  design `"kb*mw"` (`ANOVA_power()` on request), for the main effect of A,
  of B, or the interaction. `population$means` has one row per level of A,
  each with one mean per level of B; one SD and one correlation `r`, so
  sphericity holds. Equal groups; `goal > n` is a multiple of the number
  of groups. The check run recovers every cell's mean and SD and, in each
  group, every pairwise correlation. Unit tests in `test-backend-mixed.R`;
  validation placeholders in `test-validation-anova-mixed.R` (in the
  `anova` chunk).

* Superpower's exact route now asks for more participants per group than
  there are cells in the design (at least 5), which is what
  `ANOVA_exact()` needs; before, a design with six or more cells per group
  could reach Superpower with too few and fail with Superpower's own
  message.

* App: a card and input screen for the mixed design. A new design-finder
  question after "No: at least one factor has three or more" asks which
  factors are different people; one between and one within leads to it,
  as does the guided route for three conditions measured twice. The
  input screen's table of cell means takes its rows and columns from the
  two factors' levels (`rows_from`, `cols_from` in `forms.yaml`).

* App: in the write-up, a table of values (the mixed design's cell means,
  the chi-square test's proportions) now reads as bracketed rows on one
  line instead of breaking across lines.

# powerkit 0.14.2

* App: the design finder asks once whether the aim is to show there is no
  meaningful effect, on the aim screen; the later goal question (S4) is
  answered from it. The analysis card no longer lists effect-size
  sources (the input screen does). The input screen drops repeated
  wording: the goal's section is titled "Your goal", effect sizes no
  longer say "(starts empty)", and the smallest-detectable-effect route
  is offered once. Validation notes no longer name test files, and
  "as in G*Power" asides are removed from cards and menus. On the result,
  departures that leave the answer practically unchanged (`forms.yaml`
  `departures_folded`: 2, 3, 8, 9, 11) are folded under "How it was
  calculated"; the others stay in view, with a pointer from the answer.
  The methods paragraph still states every departure. The whole-study
  screen says "experimental" once and describes "your study", not "the
  population".

# powerkit 0.14.1

* App: the plain reading of a target power counts out of 10 only for a
  whole number of tenths (80%, 90%) and otherwise out of 100, so 95% power
  reads "about 95 in 100 studies", not "10 in 10". For an equivalence
  test it now says the studies would show the difference lies inside the
  bounds, and that fewer would if the true difference is closer to a
  bound (not "if the true effect is smaller").
* App text corrected where it was out of date or misleading: the About
  tab's banner lists what now calculates (equivalence, multilevel trials,
  and mediation's quick look plus R script); the "I know my analysis"
  list shows standard names without internal codes or PROCESS model
  numbers; the methods paragraph names mediation models without PROCESS
  numbers; the equivalence card is named for what powerkit runs (TOST),
  not minimum-effect or non-inferiority tests; a choice's default note no
  longer repeats the choice ("Starts at As Cohen's d: ..."); and an empty
  number of Monte Carlo draws shows as power4mome's 1,000, not "none".

# powerkit 0.14.0

* One-way repeated-measures ANOVA (design `factorial_anova`, template
  `oneway_within`; card E54): one within-participants factor with three or
  more levels, the omnibus F test, by Superpower's `ANOVA_exact()` on the
  design `"kw"` (`ANOVA_power()` with `options > method = "simulation"`).
  The spec gives one mean per condition, one SD and `population$r`, the
  correlation between any two conditions; with one SD and one correlation
  the covariance matrix has compound symmetry, so sphericity holds and no
  correction applies. `goal > n` is the number of participants, each in
  every condition (at least 5, as `ANOVA_exact()` needs). The check run
  recovers each condition's mean and SD and every pairwise correlation.
  Unit tests in `test-backend-oneway-within.R` (against `ANOVA_exact()` and
  `power_oneway_within()` called directly, and the exported script);
  validation placeholders in `test-validation-anova-oneway-within.R` (in
  the `anova` chunk).

* App: a card and input screen for the one-way repeated-measures ANOVA.
  The design finder reaches it from "Three or more" conditions when the
  screening says the same people are in three or more conditions; "Any
  difference among the groups" (E18) is now shown only for different
  people in each group, and its card no longer says powerkit can't
  calculate the repeated-measures case.

# powerkit 0.13.0

* Structural equation model fit (design `sem`, template `model_fit`; card
  E37, "Check that a model or questionnaire structure fits"): the power of
  the chi-square test of exact fit to reject a model whose misfit in the
  population is a given RMSEA, and the sample size for a target power, by
  semPower's `semPower.postHoc()` (noncentrality (N - 1) x RMSEA^2 x df).
  The model is given by its degrees of freedom, or, for a confirmatory
  factor analysis, by its number of items and correlated factors, whose df
  `semPower.getDf()` counts with lavaan. New backend
  `engine/R/backend-sempower.R`; semPower 2.2.0 joins Imports and
  `renv.lock`. Every result for this design has `sem` (`sem_summary()`):
  the RMSEA, the df and, for a CFA, the lavaan model. No sensitivity goal
  or simulation yet; the test of close fit is not offered. semPower's
  method paper is in `refs.bib` (`semPower_method`). Validation
  placeholders in `test-validation-sem-model-fit.R` (chunk `sem_fit`).

* App: the card for model fit calculates, with an input screen asking for
  the items and factors of a CFA (or another model's df) and the RMSEA to
  detect. The result, the write-up and the ethics-board version say that
  this is power to show a model is wrong.

# powerkit 0.12.0

* Cluster-randomised trials (design `cluster_trial`, template
  `cluster_randomised`; card E34, "People nested in groups"): whole
  groups are assigned to one of two conditions, the same number of groups
  in each, and a score is compared. Power, the required number of
  participants (a whole number of groups) and the smallest detectable d,
  by powertools' `crt.parallel.cont()` (the design effect, with degrees of
  freedom from the number of groups, and its adjustment when group sizes
  vary). New backend `engine/R/backend-powertools.R`; powertools 1.0.0
  joins Imports and `renv.lock`. Every result for this design has
  `clusters` (`cluster_summary()`): the number of groups, the design
  effect and the effective sample size, which the result screen and the
  write-up state. Validation placeholders in
  `test-validation-cluster-randomised.R` (chunk `cluster`).

* Multisite trials (template `multisite`, design `cluster_trial`): people
  are randomised to two conditions within each group, half to each, by
  powertools' `multisite.cont()` (degrees of freedom from the number of
  groups, J - 1). The spec adds `population$icc_effect`, the share of the
  outcome's variance from the effect varying between groups (powertools'
  `icc1`); `icc` is the ICC of the group means (`icc0`). Valid sizes are a
  whole number of groups. `cluster_summary()` gains `assignment` and
  `icc_effect`; its design effect for a multisite trial is relative to an
  individually randomised trial, so it can be below 1. Validation
  placeholders in `test-validation-multisite.R` (chunk `multisite`).

* App: the "People nested in groups" card (E34) calculates, for whole
  groups assigned or for people randomised within groups (a first
  question on its input screen; the effect's variation between groups is
  asked for only in the second case). The design
  finder now asks the goal (S4) after "People within groups" before
  suggesting it, as for every card that calculates; equivalence for
  grouped data goes to the same card, which says it isn't covered yet,
  rather than to the equivalence card for separate people.

# powerkit 0.11.0

* Whole-study simulation (experimental): a sample size search. The goal
  of a whole-study spec can now be `sample_size` with a target `power`:
  `run_whole_study()` finds the smallest n by powerkit's simulation search
  (`search_n()`: short runs to bracket it, then `nrep` replications at
  several n smoothed by a probit curve), then reports a full run at that
  n, with the search's curve and simulations in `sample_size`. What
  reaches the target follows the claim: the one main analysis's power;
  the chance that every main analysis is significant ("all"); that at
  least one is ("any"); or, under "each", the power of the weakest main
  analysis at each n. The runs and their seeds are split into batches
  that don't depend on the number of cores.
* `export_whole_study_script()`: an R script that runs a whole-study
  spec, with its seed, on the user's own computer and saves the result
  and the citations, as `export_run_script()` does for one analysis.
  `export_citations()` now takes a whole-study result.
* App: the whole-study screen runs a quick look of 200 simulated studies
  (the choice of 1,000 is gone), and the result offers the script for the
  full run: the sample size for a target power (80% to 95%), or the power
  at the N entered from 1,000 simulated studies, with the expected run
  time of each.

# powerkit 0.10.1

* App: on "Plan my whole study", when the whole-study simulation covers
  the plan it is now the plan's first step ("Your whole study in one
  go"), with the analyses it will run; the separate calculations are
  folded below it. Each analysis on the plan is one line with its button,
  its full card folded behind "More about this analysis", and the note on
  the claim and the consistency check folded too. Where the simulation
  doesn't cover the plan, one folded line says what it would need.

* App: cards no longer lead with a PROCESS model number. The standard
  name is the analysis's own (for example "Simple mediation"), and a
  second line says which PROCESS model number Hayes's tool gives it.

# powerkit 0.10.0

* Equivalence tests (design `equivalence_test`, card E36): the two
  one-sided tests (TOST) for two independent groups (`tost_independent`),
  paired data (`tost_paired`) and one sample (`tost_one_sample`), by
  TOSTER's exact `power_t_TOST()`. The spec gives a symmetric equivalence
  bound (`population$bound`) and the expected true difference (`d`, or
  `dz` for paired data), as standardised values or in the outcome's own
  units (`population$raw$bound` with the means and SD; the bound is
  divided by the same SD as the difference). Each one-sided test is at
  level alpha, as TOST is defined. Goals: sample size and power; no
  smallest detectable effect (the bound, not the effect, is what a user
  would solve for, and TOSTER has no such function). An expected
  difference at or beyond the bound is refused in plain words. Checked
  against TOSTER called directly (including raw units), a large-sample
  approximation in base R, and Type I error at the bound; published
  examples are placeholders (`test-validation-equivalence-tests.R`, a new
  `equivalence` chunk in the full validation run). TOSTER (with jmvcore,
  ggdist and distributional) is added to `renv.lock`.

* Whole-study simulation (experimental, not yet checked by a
  statistician; `docs/conventions.md`, Departure 13). A new kind of spec
  (`kind: "whole_study"`, `inst/schema/whole-study.schema.json`) gives one
  population model for a whole study as standardised paths, and the
  planned analyses: the regression of Y on X (`x_y`), a two-way
  interaction (`interaction`), an indirect effect through one mediator or
  two (parallel or serial; `indirect`) and moderated mediation (PROCESS
  models 7 and 14; `index_of_mome`). `run_whole_study()` simulates the
  data with power4mome and fits each analysis to every simulated data set
  with its own model (`power4test()` with several fitted models), so each
  analysis's power and the joint power of the main analyses (all
  significant, or at least one at a Bonferroni-corrected alpha) come from
  the same replications. It runs a check run on 100,000 cases, reports a
  Clopper-Pearson interval for each rate, and gives the values the
  population implies for each analysis's own input screen.
  `validate_whole_study()` checks a spec in plain words (missing or extra
  paths, impossible R-squared); `whole_study_parameters()` lists the
  values a study's population needs. Power at a fixed N only. Tests:
  `test-whole-study.R` (exact bookkeeping of the joint power) and
  `test-validation-whole-study-crosscheck.R` (each analysis against
  powerkit's own calculation of it, and the size of the departure).

* App: the guided plan ("Plan my whole study") can simulate the whole
  study, as an experimental option, when every planned analysis is one
  the simulation covers. Its screen asks for each path once (values from
  the plan's input screens are filled in where they mean the same thing),
  runs in the background with a progress bar and Cancel, and shows each
  analysis's power, the chance the claim succeeds, the implied values
  beside what was entered on each analysis's screen, a draft methods
  paragraph and the run's details. This replaces the "coming soon" note
  on the plan.

* App: the equivalence card now calculates, with one input screen for the
  three comparisons ("What you are comparing"). The result, write-up and
  ethics-board text say what is being shown (that the difference lies
  inside the bounds) and give the bounds. Form groups can now be shown
  only for some choices (`shown_if` on a group), used for the group-size
  question, which only two groups need.

# powerkit 0.9.1

* Six designs are now marked validated (their cards, `tree.yaml` and
  table 2.3 of `docs/decision-tree.md`): planned contrasts, logistic
  regression, the generic t, F, chi-square and z tests, two dependent
  correlations, one variance against a fixed value and two variances.
  Each now matches the G*Power 3.1 manual's published examples in the
  validation tests (`docs/validation-log.md`, 27 October 2026); the two
  variance tests also match direct Spower calls and keep Type I error
  near alpha. No calculation changes.

# powerkit 0.9.0

* App: a "Share this page" button in the top bar copies a link that opens
  the page on show (`?page=labs&tool=prereplication` opens the Labs
  pre-replication notes directly). The online
  app runs inside Posit Connect Cloud's frame, where the address bar can't
  show the page, so this is how a page is shared there. No calculation
  changes.

* App: the result screen can show three effects side by side. Under the
  explore panel, the user may enter a conservative (smaller) and an
  optimistic (larger) effect; powerkit draws power by sample size for
  those and the plan's own effect, and states the N each needs at the
  plan's target power. Neither value is suggested or filled in. Offered
  where the explore panel is (the t-tests and the correlation by
  formula), not for a smallest-detectable-effect plan. The app only calls
  the engine; the plan is unchanged.

* App, Labs: a map of the methods (`app/routing/R/map.R`), drawn as an
  interactive node graph. `map_graph()` turns `tree.yaml` into one node per
  question and per analysis (an analysis reached by several routes is one
  node) and one edge per answer, and tags each analysis with what the study
  wants to show, the outcome and how often people are measured, from the
  routes that reach it. The page draws it as a "cosmos" with Cytoscape.js
  and its dagre layout (bundled in `app/routing/www/vendor`, MIT licence,
  no new R package): each thing a study can want to show is a star, and
  its analyses are planets on rings around it, spaced so labels don't
  meet; an analysis that belongs to several stars orbits one and is joined
  to the others by dashed lines. A filter panel down the side (research
  question, outcome, measurements, whether powerkit calculates it), search
  that flies to matches, clicking a star or planet to zoom in, a details
  panel with the route to an analysis through "Help me choose" and a link
  to its card, a switch between plain-words names and the tests' usual
  names, and a second view of every question as a left-to-right
  tree. A nested list of the same map is provided for screen readers.
  Nothing is calculated (docs/decisions.md, 27 October 2026).

* Safeguard power (Perugini, Gallucci & Costantini, 2014; refs.bib
  `Perugini2014_safeguard`). When the effect size comes from a previous
  study or a pilot, `effect_justification > safeguard` asks the engine to
  plan with the lower bound of a two-sided confidence interval around that
  estimate: the 60% interval for 80% protection against the estimate being
  too large (the default), or the 90% interval for 95%. Covers the
  one-sample, paired and independent t-tests and the correlation. The
  interval comes from psych: `cohen.d.ci()` (noncentral t, given the
  earlier study's n, or n1 and n2) for d and d_z, `r.con()` (Fisher's z)
  for r. `validate_spec()` puts the safeguard effect in the population and
  keeps the estimate in the justification, once, so the hash is stable;
  the result's `safeguard` element records the estimate, the interval, the
  bound used and psych's version. New export `safeguard_effect()`. psych
  joins Imports (it was already installed as a dependency of power4mome).
  A previous study's effect needs an `adjustment` or a `safeguard`.
* App: the effect-size source question offers safeguard power for those
  four tests, asking for the earlier study's sample size and the protection
  wanted. The result card and the write-up say which effect size was used
  and why; the explore panel starts from it.

# powerkit 0.8.0

* Engine and app: the one-sample, independent-samples and paired t-tests
  accept the effect in the outcome's own units (`population > metric`
  "raw", with `population > raw`): the expected mean, the fixed value and
  the SD (one sample); each group's mean and one within-group SD (two
  groups); or each condition's mean with either the SD of the differences
  or one SD and the correlation between the two measurements (paired).
  `validate_spec()` works out Cohen's d or d_z by the definition the schema
  gives (for paired data from one SD and r, the SD of the differences is
  SD * sqrt(2 * (1 - r))), so the backends and the exported R script are
  unchanged and the result equals giving that d directly (tests in
  test-effect-from-units.R). The result has a new `effect_from_units`
  element: the standardised effect, the difference and the SD it was
  divided by, and for a sensitivity goal the smallest detectable effect
  as a difference in the outcome's units. In the app, these three input
  screens ask how the effect will be given (Cohen's d, or the means and
  SD); the result states the d it was worked out to, the write-up gives
  the means and SD with d, and the explore panel starts from that d.

# powerkit 0.7.1

* App: each tab has its own address (`?page=about`, `whats-new`, `labs`,
  `feedback`; the plan tab is the plain address), so a page can be shared
  by link. Opening an address with `?page=` shows that tab, and the
  browser's history entries carry the page, so the address bar follows the
  tab when the app runs on its own. The online app runs inside Posit
  Connect Cloud's frame, where the address bar can't change, but a link
  with `?page=` still opens that page. No calculation changes.

# powerkit 0.7.0

* App: on large screens the base text size rises (17 to 19 px), and the
  page's width is set in rem, so the layout scales with it; long unbroken
  text (the spec hash, web addresses) wraps instead of widening the page.
  After "Check my answers" the result is scrolled to the top of the window
  and focused, once it has been drawn (the message used to arrive before
  the result, so the page scrolled only part way). The result screen's
  cards are reordered: the result with its notes, exploring, save and
  share with the write-up, then how it was calculated (departures, known
  differences, the reproducibility record and the spec). The result card
  points to the known differences when there are any. The short write-up
  no longer ends with the sentence pointing to departures in the
  supplement (docs/decisions.md); the full and plain-words versions are
  folded. No calculation changes.

* App: "Plan my whole study" works out the combined sample size. Each
  sample size calculated from the plan is kept, shown under its analysis,
  and the plan reports the largest N among the main analyses, naming the
  analysis that sets it (the rule recorded on 22 October 2026). Until
  every main analysis has one, the plan shows the largest so far and
  lists the main analyses still to calculate, and those powerkit can't
  calculate yet. Extra analyses don't count. A calculation for an end
  point the analysis no longer leads to (after a changed follow-up
  answer) is ignored.
* App: "Plan my whole study" asks for shared values once (open question
  12, decided 26 October 2026). An input that two analyses on the plan
  both ask for, under the same name (the correlation of X with the
  outcome or with the moderator, and the X -> M, M -> Y and direct
  X -> Y paths of mediation and moderated mediation), is filled in on
  the second analysis's input screen from the first, with a note naming
  where it came from; it stays editable, and the latest value is used
  from then on. The plan lists these values and which analyses use
  them. Inputs asked for in different ways (Cohen's d against cell
  means, a total effect against a direct path) are not converted; the
  plan still lists them for checking by eye. Each analysis also keeps
  the values last entered for it, so "Change your values" reopens them.

# powerkit 0.6.0

Batch 1: the five designs the engine already computed become reachable in
the app (docs/next.md).

* App: logistic regression with one predictor (E27) calculates in the app.
  Its card now says what powerkit does instead of "not in powerkit"; the
  input screen asks for the outcome and the predictor, whether the
  predictor is a score or a yes/no group (with the group names and split),
  the odds ratio, the proportion of "yes" at the starting point, and the
  predictor's R-squared with any other predictors. The direction question
  is asked, as for the other tests with a direction. When that R-squared is
  above 0, the result screen and the methods paragraph state Known
  difference 3 (forms.yaml, `known_differences_if_above_zero`, a new key).
  `single_predictor` leaves `engine_only`.

* App: Poisson regression with one predictor (E28) calculates in the app.
  Its card now says what powerkit does, and that negative binomial
  regression (for overdispersed counts) is still not covered; the input
  screen asks for the count outcome and the predictor, whether the
  predictor is a score or a yes/no group (with the group names and split),
  the rate ratio, the starting rate, the mean exposure and the predictor's
  R-squared with any other predictors, with the direction question.
  `single_predictor_count` leaves `engine_only`. Count outcomes now go
  through the screening questions like the others: a count measured once
  per person reaches E28, a count measured twice or more reaches the
  safety net, and moderation or mediation with a count reaches E32.

* App: planned contrasts (E19) calculate in the app. The design finder
  already sent "a specific comparison" among three or more groups to E19,
  whose card said powerkit couldn't do it. The input screen asks for the
  groups, the outcome, the group means, the SD and the contrast weights
  (one per group, adding up to 0), with an example of a comparison and a
  linear trend. Equal groups and two-sided only, as pwrss's
  `power.t.contrasts()` offers. `oneway_contrast` leaves `engine_only`.

* App: two dependent correlations get their own card (E51) and calculate
  in the app. The design finder reaches it from the relationship path
  ("one correlation stronger than another in the same people"), next to
  two independent correlations (E49), whose card now points to it. The
  input screen asks which kind (sharing a variable, or none in common),
  the variables' names, the two compared correlations and the
  correlations among the other pairs, with the direction question. The
  result screen and methods paragraph state Departure 12 (G*Power's
  unpooled Steiger test, not pwrss's pooled default). Both templates
  leave `engine_only`.

* App: the two variance tests get cards (E52, one variance against a fixed
  value; E53, two independent groups) and calculate in the app, by
  Spower's simulation. The design finder reaches them from a new answer to
  "What do you want your study to show?" (scores more spread out or more
  consistent; offered for a score measured once) and a new question, V1,
  "Whose spread of scores are you comparing?". The input screens ask for
  variances (the SD squared), with the direction question; the two-group
  test has equal groups only. Known difference 4 (simulated, where
  G*Power is exact) is on the result screen and in the methods paragraph.
  Both templates leave `engine_only`.

# powerkit 0.5.1

* App: the start screen asks only how to start (I know my analysis, Help
  me choose, Plan my whole study). The aim ("What is your study trying to
  do?") follows on its own screen, before the screening questions;
  estimation and equivalence still go to their cards. Whether the sample
  size is fixed is asked on the input screen with the goals that take a
  sample size, and still sets the write-up's wording. The claim (one test,
  several standing alone, any of several, all of several) is a setting on
  the input screen that starts at one test, with its note under the chosen
  claim; from a whole-study plan or an older project it starts at the
  claim given then. A number of tests typed before the claim is set back
  to one test is ignored. No calculation changes.

# powerkit 0.5.0

* App: a cleaner, card-based layout. Back and Start again sit at the top
  of every screen, and the screen's next step ("Enter your values",
  "Check my answers", the whole-study route's Next and Show my plan) is in
  a bar pinned to the bottom of the window, so neither needs scrolling to
  find. Choices are cards, two to a row on wide screens; the start
  screen's three questions sit side by side, with each option's
  explanation shown under the chosen option only. The header is a slim
  bar with the name, "Prototype" and the version; what the prototype can
  do moves to the About tab (renamed from "About this prototype").
  Validated designs no longer show a "Runs in powerkit" box (their
  validation note is under "More about this analysis"), and cards no
  longer show the internal design ID and engine template outside the
  maintainer's view. Results are in cards (the answer; exploring it; how
  it was calculated, with departures from the tools' defaults still in
  view; saving and sharing), with the values used, the seed and the
  limits of power folded under "More about this result". Input screens
  give a default's source without the function calls in brackets; the
  full source is the line's tooltip and stays in every export. No
  calculation or routing changes.

# powerkit 0.4.1

* App: in "Plan my whole study", each analysis on the plan that powerkit
  can calculate now has an "Enter your values" button that opens its
  input screen, as the card does on the other routes. Before, the plan
  showed the analyses' cards with no way to calculate any of them. When
  two or more analyses are main analyses, the input screen takes its
  claim from the plan's answer to "What does your study's claim need?"
  (each on its own, every one significant, or any one significant), with
  the number of main analyses as the number of tests; an extra analysis
  is powered on its own. "Back to my plan" returns to the plan.

# powerkit 0.4.0

powerkit has a version number from here on: 0.x.y while it is a prototype,
where the minor number counts batches of user-visible work that have
shipped, and 1.0.0 at release (docs/adding-a-test.md, "Version numbers").
0.4.0 is what is already online: the first prototype, the four-screen
design, the tests by formula, and the shorter input screen with Labs,
feedback and browser history. The version shows on the About page, in
every exported R script and in each result's provenance.

* Docs: docs/adding-a-test.md is the one page to follow when powerkit
  gains a power analysis it couldn't do before <U+2014> what counts as added
  (engine, validation placeholders, card, input screen, a plain-words
  "What's new" entry, a version bump and the status update, all in one
  pull request), how a backend package is chosen with the maintainer,
  every file a design touches, and the queue of what to add next.

* Engine (not yet in the app): two dependent correlations in one group,
  by Steiger's z test with pwrss's `power.z.twocors.steiger()`. Template
  `overlapping_correlations` compares X with Y against X with Z;
  `nonoverlapping_correlations` compares X1 with Y1 against X2 with Y2
  (for example, the same two measures at two ages). Power at a fixed N or
  the required N, by formula; one-sided tests run in the direction of the
  specified difference. powerkit uses the unpooled test, as G*Power, not
  pwrss's pooled default (Departure 12); the required N is 1 to 4% larger
  than with pwrss's default. Correlations that can't hold together are refused with a
  plain-English message.
* Engine (not yet in the app): Poisson regression, the Wald z test of one
  predictor of a count outcome, by pwrss's `power.z.poisson()`
  (Demidenko's method with its variance correction, pwrss's default).
  Design `poisson_regression`, template `single_predictor_count`: a count
  outcome Y and a predictor X that is a score (rate ratio per SD, base
  rate at X's mean) or a yes/no group (rate ratio of the second group
  against the first, and the proportion in the second group), counted over
  a mean exposure, optionally adjusted for other predictors through X's
  R-squared with them. Power at a fixed N or the required N; one-sided
  tests run in the direction of the rate ratio. `variables` accepts a new
  type, `count`.

* Engine (not yet in the app): logistic regression, the Wald z test of one
  predictor, by pwrss's `power.z.logistic()` (Demidenko's method with its
  variance correction, pwrss's default). Design `logistic_regression`,
  template `single_predictor`: a yes/no outcome Y and a predictor X that is
  a score (odds ratio per SD, base probability at X's mean) or a yes/no
  group (odds ratio of the second group against the first, and the
  proportion in the second group), optionally adjusted for other
  predictors through X's R-squared with them. Power at a fixed N or the
  required N; one-sided tests run in the direction of the odds ratio.
* Engine (not yet in the app): planned comparisons (contrasts) between the
  levels of one between-participants factor, by pwrss's
  `power.t.contrasts()`. Template `oneway_contrast` of design
  `factorial_anova`: the group means, the within-group SD, and one weight
  per level in `target_test > weights`, adding up to 0. Trend tests are
  contrasts with the matching weights, and the weights' scale doesn't
  matter. Power at a fixed N or the required N; one contrast at a time,
  equal groups, two-sided.
* Engine: two variance tests, the ones G*Power computes in its sections 26
  and 15 (templates `one_variance` and `two_variances` of the basic-test
  design). One group's variance is compared with a fixed value by the
  chi-square test; two groups' variances by the F test. Both run through
  Spower's `p_var.test()` and are simulated, because no package powerkit
  builds on has a formula for them (`docs/conventions.md`, Known
  difference 4), so `options > method` can only be `"simulation"`. An
  allocation ratio is refused for the two-group test: Spower's generator
  cannot draw unequal groups (`docs/upstream-questions.md`). Not wired
  into the app.

* App: the browser's Back and Forward buttons move between powerkit's
  screens and tabs. Before, the app changed screens without the browser
  knowing, so Back left powerkit altogether. Values typed on an input
  screen are kept when you go back and forward again; a calculation is
  run again rather than restored.

* App: help for people unsure of their effect size, in the effect-size
  section. "Don't know what effect to expect?" is in view, with a button
  that sets the goal to the smallest detectable effect (and the source to
  "I can't justify an effect size" for the basic tests); on the 2 x 2
  designs and regression interactions it scales the entered pattern. "Not
  sure what number to put here?" sets out the four honest routes: the
  smallest effect that would matter, starting in the measure's own units
  (with how to turn a difference into d or d_z), a meta-analysis, one
  previous study reduced for bias, and not knowing. No number is
  suggested or filled in.

* App: Labs opens on a list of tools, so that more can be added; the
  pre-replication notes open when chosen, with a link back to the list,
  and stay open after a reload. "Plan the replication's sample size" no
  longer wipes a plan in progress without asking: it asks first. The
  notes' finding, original study and smallest effect that would matter
  go into "Why this effect size?" on the replication's input screen (the
  user's own words; no number is filled in), and a strip on the
  replication's screens links back to the notes, which are kept.

* App: shorter labels on the input screen, with the detail as help text
  under the field ("Why this effect size?" instead of a two-line label).
  Definitions of terms and the reason the direction is asked first open
  on request ("What these terms mean"); warnings stay in view. "How you
  adjusted it" appears only for a previous study. After "Check my
  answers", each problem also shows under its own field, and the
  settings open if a problem is inside them.

* App: four steps across the top of "Plan a power analysis" (Your study,
  Find your design, Your numbers, Result) show where you are: named steps,
  not a percentage, as the design finder's length depends on the answers.
  Cards fold what you'd enter, the package that calculates it and the
  next questions into "More about this analysis", so a card fits on
  about one screen; the effect-size guidance stays in view.

* App: the input screen is shorter and in a clearer order (about a third
  less scrolling). "What do you want to find out?" comes first, and the
  target power and the number of participants appear only for the goals
  that need them. The effect size and where it comes from are together
  in one highlighted section. Settings that start at a tool's default
  (test version, method, group-size ratio, attrition, seed) fold into one
  line that shows their values and opens to change them; it opens by
  itself when one has been changed. Everything is needed unless marked
  optional, instead of "(required)" on every field.

* App: the About, What's new, Labs, Feedback and maintainer tabs are built
  once when the app starts, not for every visitor, so the page opens
  faster when many people arrive together. The Labs citation falls back
  to a link instead of failing when the engine is only partly loaded.

* Spec: `effect_justification.type` accepts `own_study_result`, an effect
  size from the finished study itself (observed power). It is valid, and
  the checker warns that observed power is widely discouraged (Rubin,
  2025, p. 14).

* App: four decisions of 22 October 2026. Observed power can be chosen as
  the effect-size source, with a warning. The t-test, correlation and
  one-way ANOVA cards say their figure only approximates the rank-based
  test (Mann-Whitney, Wilcoxon, Spearman, Kruskal-Wallis). The "not
  covered" cards for time-to-event, dyadic, precision and factorial
  yes/no designs name established tools (Hmisc, apimpower, MBESS,
  Spower). Parallel mediation offers two mediators until more are
  validated.

* App: at most two long calculations (interactions in regression, and
  mediation's preview and full run) run at once across everyone using the
  app; anyone else is told plainly that powerkit is busy and to try again
  in a minute or two. Each runs in its own R process, and many at once
  could use up the online server's memory and stop the app for everyone.
  The limit is `background_limit` in `forms.yaml`, or
  `POWERKIT_BACKGROUND_LIMIT`.

* App: a Feedback tab for bug reports, questions, suggestions and other
  comments, linked from the top of every page and from each card's
  "Something doesn't fit?". It fills in where the user is (route,
  answers, the analysis reached and the values entered) and shows the
  whole message before it goes. Send stores it, with an optional email
  for a reply, in a feedback table in Supabase through one function,
  `send_powerkit_feedback()`, which checks the kind and length and caps
  messages per hour; the publishable key can't read the table. No account
  is needed. It is the only thing the app sends, and only on Send. The
  tab also offers a GitHub issue and copying the message, and an email
  button when an address is set (`tree.yaml`, `feedback: email`, or
  `POWERKIT_FEEDBACK_EMAIL`).

* App: the undecided settings (the "Undecided, for the maintainer"
  placeholders, recorded decisions and the "For the maintainer" tab) are
  now shown only in the maintainer's view, so people using the app see
  only what applies to them. Open the app with `?view=maintainer`, or set
  `POWERKIT_MAINTAINER_VIEW=true`, to see them.

* App: the banner names the analyses that calculate in plain words
  instead of end-point codes (E1<U+2013>E9 and so on), and the browser tab reads
  "powerkit (prototype)". In "Plan my whole study", the combined sample
  size and the consistency check are labelled "Coming soon" instead of
  "once the engine is connected", and the combined N says what to do
  meanwhile (use the largest N from the analyses' cards).

* App: the generic t, F, chi-square and z tests (E50), as G\*Power's
  generic tests, for people who have worked out their test's noncentrality
  parameter. Found only from "I know my analysis". There is no sample
  size: the result is the power for a noncentrality, or the noncentrality
  needed for a target power, and the write-up says so. Engine: pwrss
  1.3.3's search for the noncentrality needed goes wrong for a t test with
  few degrees of freedom (with 3, it gives about 8331 where the answer is
  about 4.26), so the engine checks the answer with pwrss's own power and
  refuses a wrong one with a plain message.

* App: three changes to the input screen on test direction and multiple
  tests. (1) Tests that can be one-sided now start with "Does your
  hypothesis predict a direction?", with no answer filled in; the
  packages' two-sided default is still named. A two-sided p-value does
  not support a directional claim (Rubin, 2022). (2) When the claim needs
  all of several tests to be significant, the screen asks how many, and
  each test's target power is raised to the k-th root of the target
  (0.8 for two tests becomes 0.894 each), so that all succeed together
  with the target power if the tests are independent; the result, the
  80%/95% comparison and the write-up say so, and name the "reverse
  Bonferroni" (Francis & Thunell, 2021) as another approach powerkit
  doesn't take. Power at a fixed sample size is unchanged. (3) Where
  powerkit says no correction is needed for separate claims, it adds that
  under the error-statistical view a correction may be expected for a
  related group of tests (Mayo, 2018; Rubin, 2024, Journal of Trial and
  Error). Four references added to refs.bib.

* App: a new "Labs (experimental)" tab, kept apart from the main route.
  Its first tool, pre-replication notes, walks through the three
  questions of Karhulahti, Marton<U+010D>ik and Adamkovi<U+010D> (2025) in the user's
  own words: the finding, epistemic goals (with the smallest effect that
  would matter), methodological quality (what the original did and what
  the replication will improve), value, and where they landed (go ahead,
  change the plan, or not worth replicating, as equal choices). An
  optional panel finds the original study's smallest detectable effect
  for the basic tests with the engine's sensitivity. Notes download as
  Markdown, copy, or print; they stay in the browser tab only, with a
  "Clear notes" button. Nothing is required or scored. On the input
  screen, choosing "A previous study" as the effect size's source shows
  one optional line pointing to Labs, which can be hidden. The paper is
  added to `refs.bib`.

* App: a plan checker. On the start screen, "Or check a plan someone
  shared with you" opens a saved project for a supervisor, reviewer or
  colleague: what the plan is for and what it found, the questions worth
  asking (no reasoning for the effect size, an estimate from a pilot or a
  previous study, a changed significance level or one-sided test with no
  reason, no target-power reason, no allowance for drop-out, a claim
  needing several tests), the reasons in the author's words, and every
  value entered. It reads the file only; "Open it in the app and rerun
  it" reruns it. The questions are prompts, not a pass or fail.

* App: the write-up has a third box, a plain-words version for an ethics
  application. It says why this many participants in words a lay panel
  can follow: how many will take part (and be recruited, allowing for
  drop-out), the effect planned for and your reasoning, the chance that a
  study of this size finds that effect and the chance it misses it, and
  whether the number came from a power analysis or from the resources
  available. It describes the plan; it doesn't say whether the study is
  ethical.

* App: the About tab now also says what powerkit doesn't do (it doesn't
  choose your effect size, collect data, use AI or replace a
  statistician), where the numbers come from and how far along it is. A
  new "What's new" tab lists dated changes in plain words, newest first,
  from `app/routing/whats-new.yaml`; each PR that changes what users see
  adds an entry there.

* App: changing the significance level from its default, or choosing a
  one-sided test, now opens a box asking why (optional). The reason goes
  into the write-up, for example "The significance level of .01 was chosen
  because ..." and "A one-sided test was used because ...". This builds
  the maintainer's decision of 18 October 2026 (alpha and a two-sided test
  stay pre-filled; a reason is asked only if either is changed).

* App: two new cards that calculate. The chi-square goodness-of-fit test
  (E48) has its own card, as the maintainer decided (judgement call 3.7):
  one group's outcome in several categories, compared with fixed
  proportions (equal ones if none are given), on pwrss's
  `power.chisq.gof()`. A test of two independent correlations (E49,
  Fisher's z, pwrss's `power.z.twocors()`): the same two variables measured
  in two separate groups. "Help me choose" reaches them from the
  categorical-outcome question and the relationship question. Both match
  pwrss in the engine's tests but haven't been checked against G\*Power;
  their cards say so.

* App: "Guess first", an optional teaching step at the end of every input
  screen. Write down the sample size, power or smallest effect you expect
  before pressing "Check my answers"; the result screen shows your guess
  next to the answer (for example, "Your guess: 60 participants. The answer: 394, 6.6
  times your guess."). The guess isn't part of the plan, the R script or
  the write-up, and nothing is collected.

* Regression interactions (E9) can now find the smallest effect you
  could detect at a given sample size: the correlation of the interaction
  with Y, with the other correlations kept as entered. It uses
  InteractionPoweR's fixed-model formula, `power_interaction_r2()`, which
  is quick but gives slightly higher power than the simulation used for
  sample size and power, so the true smallest effect may be slightly
  larger. The result screen, the write-up and the R script say so. In the
  engine, a backend can name its own method for the smallest detectable
  effect (`sensitivity_method`), recorded as `"analytic"`.

* Running powerkit on your own Mac works again: RcppArmadillo is updated
  to 15.6.2-1 in `renv.lock`. CRAN replaced 15.6.0-1 on 17 October 2026,
  so a Mac had to build the old version from source, which needs
  developer tools most people don't have.

* App: "I can't justify an effect size" and "the smallest effect I could
  detect across a range of sample sizes" now work for two proportions
  (E5) and the chi-square test (E6), as for the t-tests and the
  correlation. For two proportions, group 1's proportion is still needed
  and group 2's can stay empty: powerkit finds how far above group 1's it
  would need to be (a lower value looks for a decrease). For chi-square,
  the table can stay empty: powerkit finds the smallest Cohen's w for the
  numbers of categories, straight from `pwr.chisq.test()`. Engine: these
  two designs accept a zero effect for the smallest detectable effect.

* App: if you change the effect size after writing your reasoning for it,
  the result screen asks "Does your reasoning still apply?" and shows the
  old and new values. Your reasoning is kept, not wiped. Until you confirm
  it ("Yes, it still applies") or edit it, the plan can't be saved or
  exported and there is no write-up, so the write-up never quotes a reason
  written for a different number.

* App: Fisher's exact test is now a test version on the two-proportions
  screen (E5), for small samples or small expected counts; with it, the
  formula and simulation choices are hidden (it is pwrss's exact test
  only), Known difference 2 is shown and the z test's departures are not.
  One-way ANCOVA (E23) calculates on its own input screen: adjusted group
  means, one SD, the covariates' R-squared and their number, on pwrss's
  Shieh method. Both match pwrss in the engine's tests but haven't been
  checked against G\*Power; their cards say so.

* Engine: generic t, F, chi-square and z tests (design `generic_test`, not
  yet in the app), as G\*Power's "Generic" tests: power from a
  noncentrality parameter and degrees of freedom, or the noncentrality
  needed for a target power (goal `sensitivity`). There is no sample size,
  because the noncentrality already reflects it. Each is one pwrss call
  (`power.t.test()`, `power.f.test()`, `power.chisq.test()`,
  `power.z.test()`), checked against pwrss called directly and against
  base R's noncentral distributions. A generic binomial test is the exact
  test of one proportion, which powerkit already has.

* The online app can now update itself after each merge: Posit Connect
  Cloud publishes it from GitHub using `app/routing/manifest.json`, which a
  new workflow keeps current. One-time setup on the Connect Cloud website:
  `docs/hosting-options.md`, "Publishing from GitHub".

* App: the result screen now has a write-up, replacing the methods-paragraph
  placeholder. A short version for the paper and a full version for a
  supplement or preregistration state the test and its sides, alpha, the
  target power and why (a new optional field), the effect size with your
  reasoning word for word, N in total and per group with the power reached,
  the number to recruit, how a claim over several tests was handled, the
  package, version and seed, and the departures. Both are editable, and like
  saving they need your reasoning. The noncentrality parameter and critical
  value are left out (the maintainer's decision, 18 October 2026).
  `export_citations()` now points to the write-up instead of a placeholder.

* Engine: four more tests by formula, each one pwrss call (not yet in the
  app): Fisher's exact test of two proportions (`target_test > method =
  "fisher_exact"`), the chi-square goodness-of-fit test (template
  `chi_square_gof`; equal fixed proportions unless given), two independent
  correlations (template `two_correlations`, Fisher's z test) and one-way
  ANCOVA (template `oneway_ancova`, Shieh's method). Each has an example
  spec, an R script that reproduces it, and tests against pwrss called
  directly; goodness of fit also agrees with pwr's formula, and ANCOVA
  with Superpower's. Not yet checked against G\*Power.

* App: four more designs calculate on their input screens. One-way ANOVA
  for three or more separate groups (E18, Superpower), multiple regression
  for R-squared against 0 or an R-squared increase, which also covers one
  predictor's coefficient (E24, pwrss), one proportion against a fixed
  value (E25, pwrss's exact binomial test) and McNemar's test (E26,
  pwrss's exact test). Welch's t-test (E2) can now be worked out by
  pwrss's formula as well as by simulation. One proportion and McNemar
  show Known difference 2 (power goes up and down with N for exact tests
  of counts). These designs match G\*Power in the engine's tests but are
  not yet in the full validation run; their cards say so.

* App, "Plan my whole study" analyses screen: each analysis now has one
  choice (not planned, main analysis, or extra analysis) instead of two
  separate ticks, so an analysis can no longer be marked "primary" without
  being planned. The question about how the main analyses support the claim
  appears only when two or more are main, and its options are written in
  plain words (no "intersection-union").

* The result screen now states every departure and known difference that
  applies: for mediation (E10<U+2013>E14), lavaan's maximum-likelihood fit rather
  than PROCESS's OLS (Departure 6) and Boos and Zhang's method switched off
  (Departure 8); for parallel mediators (E11), residuals free to correlate
  (Departure 7); and for regression interactions (E9), that fixed-model
  tools such as G\*Power give slightly higher power than powerkit's
  simulation (Known difference 1, under a separate heading).

* App, screen D of the new design: every result now has a plain reading
  that keeps the condition ("if the true effect is the one you entered,
  about 8 in 10 studies like this would get a significant result"), the
  effect-size source and the user's reasoning beside the number, and a line
  on what power can't tell you. A required N is shown at 80% and 95% power
  side by side. The t-tests and the correlation have an explore panel: a
  slider for the effect size and a plot of power by sample size, which
  never changes the plan. A test checks that no output template uses a
  verdict word such as "justified" or "adequate".

* App, screen C of the new design: the effect-size source now includes
  "I can't justify an effect size" (spec type `none`, new in the schema)
  for the t-tests and the correlation. It leads to the smallest effect you
  could detect, at one sample size or across a range of sample sizes (a
  table at 80% and 95% power). The reasoning ("source") is optional to
  calculate and required only to save a project or download the R script;
  the spec schema no longer requires it. An effect size from one earlier
  study gets a short warning pointing to bias correction (BUCSS).

* App, screen A of the new design: the start screen now asks three
  questions before the design finder. "Your sample size" (choose or fixed)
  starts the input screen at the smallest effect you could detect when N
  is fixed. "Your aim" sends estimation and equivalence to their cards.
  "Your claim" (one test; several claims, each on its own; any of several;
  all of several) adds a note, and for "any of several" divides alpha
  between the tests (Bonferroni). The basic tests (E1<U+2013>E6) now offer the
  smallest detectable effect, and the t-tests and correlation need no
  effect size for it.

* Smallest detectable effect for the basic tests (engine only; not in the
  app yet): goal type `sensitivity` now works for the one-sample, paired
  and independent t-tests, the correlation, two proportions and the
  chi-square test on the formula path. pwr solves for the effect when it is
  left empty (for two proportions, group 2's proportion is searched with the
  same power call), in the direction of the effect you specified. For the t-tests and the
  correlation no effect size is needed (a zero effect gives a positive
  result). The exported R script reproduces it. This is the first step of the fixed-N
  route in the new design.

* New `write_project()`, `read_project()` and `reproduce_project()`: save a
  power analysis (spec with its seed, how it was reached in the app, the
  result, and the powerkit, R and package versions) as one JSON file, open
  it again with any differences reported in plain English, and rerun it to
  check it reproduces the saved numbers. The app has "Save project" on the
  result screen and "Or open a saved project" on the start screen, which
  puts the input screen back with the same values.

* Trying the prototype: `docs/run-it-yourself.md` gives plain-English
  steps for Windows and macOS (install R 4.5.3, download the ZIP, run one
  line), with troubleshooting. `run_powerkit.R` restores the recorded
  packages and the engine if needed and opens the app. A new CI workflow
  (`run-it-yourself.yaml`) follows those steps on clean Windows and macOS
  machines and checks the app answers. The app has an "About this
  prototype" tab: what it does, that it's a prototype, which end points
  calculate, how to report problems, and credits for every foundation tool
  from its own `citation()`. `docs/hosting-options.md` compares ways to
  host it (options only).

* Wave 2 groundwork (engine only; not in the app yet): `run_spec()` now
  runs a one-way between-participants ANOVA (template `oneway_between`,
  Superpower's `ANOVA_exact()`), multiple regression R<U+00B2> against 0 and R<U+00B2>
  increase (new design `multiple_regression`, pwrss's
  `power.f.regression()`), one proportion against a fixed value (exact
  binomial, pwrss's `power.exact.oneprop()`) and McNemar's exact test
  (pwrss's `power.exact.mcnemar()`). Welch's t-test can be calculated by
  formula on request (`options > method = "exact"`, pwrss's
  `power.t.welch()`); its default stays Spower simulation. Each has an
  example spec, an exported script that reproduces it with the backend
  alone, and tests against the backend called directly. For exact tests
  of counts the required N is the smallest that reaches the target, which
  can be lower than pwrss's own answer; G\*Power reports the same N as
  powerkit (Known difference 2). One-way ANOVA, R<U+00B2> against 0, R<U+00B2> increase and one
  proportion match the maintainer's G\*Power screenshots to seven
  decimals, a priori N included (G\*Power also reports 90 for the
  one-proportion example). McNemar matches G\*Power's exact
  option too (power, and N = 129).

* Documentation: `docs/judgement-session.md` sets out the nine open calls
  that change what users see, ordered by impact, for the maintainer's
  judgement session, and `docs/saving-projects.md` compares five ways to
  save projects (judgement call E6). Options and sources only; no code
  change.

* Validation: the `basic` chunk now checks two proportions in unequal
  groups against the maintainer's G\*Power screenshots (1 : 2 and 1 : 3 in
  both directions, one tail at 1 : 2, and a priori at 1 : 3), so E5's
  "Validated" label is backed by the validation chunk as well as the unit
  tests. No change to results.

* New `export_run_script()`: an R script that runs a spec, with its seed,
  through `run_spec()` on the user's own computer, then saves the result
  and writes the backend-only reproduction script and the citations. The
  app offers it for calculations too long to run there (a mediation
  required N, and moderated mediation).

* New `power_interval()`: an exact binomial (Clopper-Pearson) range for a
  simulated power, from the recorded rejections (base R's `binom.test()`).
  The app shows its quick previews as this range.

* The app prototype now runs mediation and moderated mediation (E10-E14).
  For power at a fixed N: a rough preview from 100 simulations, shown as a
  range and labelled not to be reported, then either the full analysis in
  a separate process with a progress bar and Cancel (mediation) or the R
  script to run the full analysis on your computer (moderated mediation).
  A required N goes straight to the R script: a preview of it would take
  15 minutes or more and often couldn't narrow the N down.

* Documentation: the walkthrough pictures in `docs/figures/walkthroughs/`
  are re-rendered from the current app prototype (for example, E4's card
  now names Fisher's z and Departure 10). No code change.

* Attrition is now applied. With `options > attrition`, `run_spec()`
  returns the number to recruit (`recruitment`): each group's analysed n
  divided by (1 - attrition) and rounded up, for example 72 + 72 = 144 to
  recruit for 64 + 64 analysed at 10%. The app's result screen shows the
  numbers analysed and to recruit, with a caveat that this common heuristic
  ignores how missing data will be handled (Rubin, 2025), and the exported
  R script works it out too.

* The app prototype's card for two proportions (E5) says "Validated"
  again, after the `basic` validation chunk was rerun with the z test
  (pwrss for unequal groups).

* `refs.bib` now holds four sources the maintainer checked in full text:
  Rubin (2021), Rubin (2024), Mikael Rubin (2025) and Frane (2019). An
  entry may now be verified "from full-text PDF held by the maintainer" as
  well as from a URL a session opened. `pwrss_method` and `stats_method`
  stay placeholders: neither package's `citation()` names a method paper.

* Two proportions (E5) in unequal groups now use pwrss's z test
  (`pwrss::power.z.twoprops(std.error = "pooled")`), which matches
  G*Power's power, instead of Cohen's h, which under-estimated the
  required N (360 rather than about 370 for 95% power at a 1 : 2 split).
  pwrss is now a required package and is cited from its own
  `citation()`; the exported R script calls it for this case.

* Two proportions (E5) now use the z test as G*Power runs it: base R's
  `stats::power.prop.test(strict = TRUE)` for equal groups, which matches
  G*Power to seven decimals. Results change slightly from pwr's Cohen's h
  formula (for example 164 rather than 160 per group for 95% power with
  proportions .10 and .25). Cohen's h stays available with
  `options > proportions_formula = "arcsine"`, and unequal groups still use
  it (Departure 11 in `docs/conventions.md`). The result's backend is
  recorded as stats, and the exported R script calls `power.prop.test()`.

* When the app prototype reports a required N calculated exactly, the
  result screen also shows the power that N actually gives, for example
  "With 64 per group, power is 80.1%." Not shown for a simulated N.

* Correlations (E4) keep pwr's Fisher's z formula. This is now recorded as
  Departure 10 in `docs/conventions.md`: G*Power uses the exact
  distribution of r, and the two differ by at most 0.004 in power and 1
  participant in N (r = .3 to .5, N = 20 to 100). It is shown on E4's card
  and on the result screen.

* The app prototype (`app/routing/`) now calculates regression interactions
  (E9) on the input screen. The engine runs in a background R process, with
  an estimated progress bar and a Cancel button (about 5 seconds for power,
  about 80 seconds for a required N). The result screen, fixed seed, R
  script and citations are the same as for E1<U+2013>E8. No engine change.

* Basic tests (one-sample, independent and paired t-tests, correlation, two
  proportions, chi-square test of independence) are now calculated by
  formula with the pwr package by default, not by simulation: the same
  inputs always give the same answer, with no Monte Carlo noise. Spower
  simulation stays available with `options > method = "simulation"`, and
  is used for Welch's t-test, which pwr doesn't cover. The correlation and
  two-proportion formulas are approximations (Fisher's z, Cohen's h). The
  exported R script calls pwr, and the citations export credits pwr. pwr is
  now a dependency (Imports). Departure 9 in `docs/conventions.md`.

* Basic tests now need Spower 0.7 or later. One-sided tests use Spower's
  own one-sided test (its new `alternative` argument) instead of powerkit's
  workaround for Spower 0.6.4, which halved the two-sided p-value whatever
  the direction (Departure 4, now retired). Results are unchanged: with the
  same seed, every basic test gives the same power as before. Exported
  scripts for one-sided tests now call Spower's `p_t.test()`, `p_r()` or
  `p_prop.test()` with `alternative`, and need Spower 0.7.
* Validation (for maintainers): two new chunks,
  `mediation_crosscheck_parallel` and `mediation_crosscheck_serial`,
  compare the joint-significance test for parallel and serial mediation
  in power4mome (with powerkit's translation of the spec) and in simsem,
  with data generated from residual variances worked out separately from
  the engine. Run with `scripts/run-validation.R --only <chunk>` or the
  `full-validation` workflow.

* The citations export (text and BibTeX) doesn't print a refs.bib entry's verification
  note ("Verified ..."), which records where the entry was checked rather
  than being part of the reference.
* Moderated mediation (PROCESS models 7 and 14) has passed its full
  validation again, rerun after the seeding fix (17 October 2026). The
  mediation cross-check against pwrss and simsem passed its first full run.
* Validation (for maintainers): a new `mediation_crosscheck` chunk
  (`scripts/run-validation.R --only mediation_crosscheck`, and the
  `full-validation` workflow) compares simple mediation with two tools
  written independently of power4mome: pwrss's `power.z.mediation()`
  (Monte Carlo interval and joint tests) and simsem (joint test). pwrss and
  simsem are new Suggests, used only by this chunk. The tolerance rule is
  in docs/validation-log.md.

* New `export_script(spec, result, file)` writes a standalone R script that
  reproduces a result by calling the package that computed it (Spower,
  Superpower, InteractionPoweR or power4mome) directly, with your values
  filled in and a comment on each argument. powerkit isn't needed to run
  it. With the same package versions it gives the same numbers: it uses
  powerkit's seeds and batches, and for a sample-size goal it simulates the
  same sample sizes and fits the same curve. It ends by comparing its
  numbers with powerkit's and printing `sessionInfo()`. Available for every
  design `run_spec()` runs.
* New `export_citations(result, format = "text" or "bibtex")` lists what to
  cite: the package that computed the result (its own `citation()`), its
  method paper, powerkit, and the software used underneath (SimDesign;
  afex and MASS; lavaan and manymome; and R), each from its own
  `citation()`. Method papers come from powerkit's curated reference list,
  copied from the packages' own `citation()`: Superpower's and
  InteractionPoweR's are included; Spower's and power4mome's, and
  powerkit's own paper, are shown as placeholders. The methods paragraph
  is a placeholder too (not written yet). The repository now has a
  `CITATION.cff`.
* Results record each simulated sample size's seed in
  `provenance$simulations` (with its rejections, analysable replications,
  and whether the required-n curve was fitted to it), so every simulated
  value can be reproduced.
* Moderated mediation (PROCESS models 7 and 14): a run's result now depends
  only on its seed. For a model with a product term, power4mome
  standardises the population by Monte Carlo before its own seed takes
  effect, so results depended slightly on earlier calls in the session (and
  on the number of cores). powerkit now seeds that step too. Results for
  these two models differ slightly from earlier runs with the same seed;
  other designs are unchanged. Their validation is being rerun.
* Tests that use more than 2 cores are skipped on CRAN.

* `validate_spec()` no longer fails with "non-character argument" when a
  field that accepts more than one kind of value is `null`, such as
  `population > sd` in the 2x2 ANOVA designs (reported in PR #4). It now
  gives a plain-English problem: "'population > sd' should be a number or a
  list ([ ... ]), but it is empty (null)." A missing SD is reported as
  missing, and an SD given for a design that has none is reported as a field
  that doesn't belong there.

* Validation (for maintainers): the `full-validation` GitHub workflow now
  installs the system library igraph needs (glpk) before restoring
  packages, checks that the packages load before the chunk starts, and
  doesn't start or summarise a chunk if setup failed.
  `scripts/run-validation.R` stops with a clear message if `--cores` or
  `--cores-per-test` is missing a value or isn't a positive whole number.

* Mediation and moderated-mediation simulations now run in batches of at
  most 200 replications per power4mome call (fewer above 1,000 draws per
  confidence interval), keeping only each batch's counts. Memory use no
  longer grows with the number of replications: before, 10,000
  replications of a PROCESS model 7 design needed many gigabytes, more than
  most laptops have. The method is unchanged (each batch is an ordinary
  `power4test()` call), but results are not identical to earlier,
  unbatched runs with the same seed. The batch size is recorded in the
  result's provenance (`batch_size`). The number of batches depends only
  on the number of replications and the batch size, so the same seed and
  batch size give the same result on any number of cores.
* Validation (for maintainers): a `full-validation` GitHub Actions
  workflow runs one validation chunk on demand on GitHub's machines and
  uploads the results (docs/validation-log.md, "Running the full
  validation on GitHub"); `scripts/run-validation.R --cores-per-test k`
  gives each test k cores (Linux and macOS), and its summary now also
  records the manymome version.

* The "not available yet" messages for a yes/no (binary) X or W in
  regression interactions and mediation designs no longer suggest treating
  the variable as continuous: they say that doing so may give an
  inaccurate power estimate. For regression interactions, a 2x2 ANOVA
  design is suggested only when both X and W are yes/no.
* Validation (for maintainers): published required sample sizes can be
  given as a range (`c(lower, upper)`), which passes if it overlaps
  powerkit's interval, with narrow overlaps reported; and
  `scripts/run-validation.R --retry-skipped` reruns tests saved as SKIP
  (for example, after published values are filled in) without discarding
  other results.
* `run_spec()` now runs every MVP design:
  * basic tests (one-sample, independent and paired t-tests, correlation,
    two proportions, chi-square test of independence) via Spower;
  * two-way regression interactions, with or without measurement error,
    via InteractionPoweR;
  * simple, parallel and serial mediation (PROCESS models 4 and 6) and
    first- and second-stage moderated mediation (PROCESS models 7 and 14,
    index of moderated mediation) via power4mome, with Monte Carlo or
    percentile bootstrap confidence intervals.

  These designs are simulated (`options > nrep` replications, seeded and
  reproducible). Goals: power at a fixed n, or the required n with a 95%
  interval. Every run first checks, on one large simulated data set, that
  the backend reproduces the population you specified.
* One-sided basic tests (`target_test > alternative` `"greater"` or
  `"less"`) test the direction you specify; "greater" means the spec's
  effect (d, dz, r, or p2 minus p1) is positive.
* In paired designs, d_z is the second condition minus the first (in the
  order of X's levels). Printing a paired spec says so, in your labels.
* The two-proportions z test and the Pearson chi-square have no continuity
  correction, as in G*Power.
* Mediation designs use power4mome's default number of Monte Carlo draws
  per confidence interval (1,000) when `options > ci_draws` isn't given,
  and always test with the confidence interval (Boos and Zhang's method is
  off).
* Exact 2x2 ANOVA results now equal a direct `ANOVA_exact()` call with the
  same seed on every platform (they could differ around the 15th decimal
  place).
* Not available yet, with a plain-English message: sensitivity goals for
  designs other than 2x2 ANOVAs; binary X or W in regression interactions
  and mediation designs; measurement error (reliability) in mediation
  designs.
* powerkit is now licensed under the GPL (>= 3).
* New `run_spec()` runs a power analysis for 2x2 between and 2x2 mixed ANOVA
  designs, via Superpower. Goals: power at a fixed n, the required n, or
  the smallest detectable effect (sensitivity: the specified pattern of
  means is scaled, and the effect is reported in your units and as Cohen's
  f). Power is exact by default (`ANOVA_exact()`); set
  `options > method` to `"simulation"` for Monte Carlo simulation (95%
  interval for the required n; `options(powerkit.cores = k)` or
  `POWERKIT_CORES` spreads replications over cores). Every result includes
  a check that Superpower reproduces the specified population and a
  provenance record (spec hash, method, seed, backend, R and package
  versions).
* New optional spec field `options > method` (`"exact"` or `"simulation"`).
* New design specification format (spec version 0.1), defined by the JSON
  schema in `inst/schema/design.schema.json`. It covers the MVP designs:
  basic tests (one-sample, independent and paired t-tests, correlation, two
  proportions, chi-square test of independence), 2x2 between and 2x2 mixed
  ANOVA, two-way regression interactions, simple, parallel and serial
  mediation (PROCESS models 4 and 6) and moderated mediation (PROCESS
  models 7 and 14).
* `read_spec()` reads a spec from a JSON file or string.
* `validate_spec()` checks a spec's structure and that the population it
  describes is possible (e.g. path values imply an R-squared below 1,
  correlations are possible together, cell probabilities add up to 1, the
  sample size splits into whole groups). All problems are reported together
  in plain English.
* `spec_hash()` gives a content hash of a spec that ignores field order.
* Example specs for every template are in `inst/specs/`.
