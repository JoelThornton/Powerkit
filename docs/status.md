# Project status

*Last updated: 2 December 2026.*

*Where the project is
now, one short paragraph per area; replace a paragraph rather than adding
to it. What to do next is [`next.md`](next.md). History is in git,
[`engine/NEWS.md`](../engine/NEWS.md) and
[`archive/status-history.md`](archive/status-history.md), which holds this
page as it stood before each rewrite.*

powerkit is in development and **not ready for use**: results are not yet
fully validated ([`validation-log.md`](validation-log.md)). The working
rules are in `CLAUDE.md`. There is no AI assistant: it was dropped from
the plan (`decisions.md`, 13 November 2026).

## Now

Colleague testing began on 16 November 2026. New designs and features are paused while it runs, except where a design fixes a current problem (21 November 2026). What testers report, and
what the 15 November reviews left for later (the whole-study step bar,
the reliability-left-empty wording on the moderation cards and the
smaller items), is `next.md` item 22 and comes first while testing runs;
the audit of every card that runs is finished (23 November 2026): every
card has a power check independent of the package it wraps (a group
treatment trial now uses Satterthwaite's degrees of freedom, Departure
38; and the multiple regression card's F tests and Bayes factors now
treat the predictors as measured unless they are set by the design,
Departure 39, because G*Power's fixed model gave about 1 to 2 points too
much power for measured predictors; the record is in
`validation-log.md`, "Independent checks by card"), as is the audit of
the method choices each card makes for the
researcher (every card's are listed in `conventions.md`, "Choices each
card makes for the researcher"; the planned contrast offers a one-sided
test and uses the alpha set, which pwrss's contrast function ignored
(22 November 2026), and the factorial logistic regression asks which
test the researcher will run, Firth's, the likelihood-ratio or the Wald
test (22 November 2026); input screens no longer preselect a test where
neither is clearly better (the mixed models' yes/no test and degrees of
freedom, the multinomial, interaction and item-bias tests), a mediation
analysis or a pairwise adjustment, and the whole-study finder asks what a
claim with two or more main analyses needs; "How many tests does your
conclusion rest on?" starts unanswered, a corrected claim names its
correction, by purpose (Holm's recommended for confirmatory tests,
the false discovery rate for exploratory ones, with Bonferroni's, the
two Šidák methods and Hochberg's) and is planned at the strictest level
that method gives one test, the safe number; for several outcomes of one
randomised comparison (two groups, cluster-randomised and multisite
trials) the result can also simulate the tests together with PUMP
(`corrected_power()`) and give Holm's, Hochberg's or the false discovery
rate's own sample size beside Bonferroni's, and whole-study simulation
applies those methods to each simulated study's p-values (`claim_method`;
a main analysis tested by a confidence interval keeps Bonferroni's
level). A significance level that
looks already divided by the number of tests is flagged, and study plans
and whole-study simulation offer separate claims corrected as a group
(2 December 2026); questions that describe the
study, and levels that work like alpha (the confidence level, the factor
analysis's congruence, the whole-study screen's alpha and target power,
the replication planner's and Tools' thresholds), start unanswered (22
November 2026);
so far E18, E23, E26, E33 and the other mixed models, E53
and E54 offer the alternatives researchers commonly run; McNemar's card
offers the chi-square test with or without the continuity correction,
and the two-variance card Levene's and the Brown-Forsythe test, the Brown-Forsythe test preselected; both cards' tests are found by name in the search). The input screen's headings and labels are the
same with explanations on or off, and a line names the boxes the effect
size goes in (17 November 2026). Every screen that asks how the effect is given (means with an SD or an effect size from earlier work on the ANOVAs and ANCOVA; d or raw means on the t tests; proportions or w; paths or d; R-squared, f-squared, t or partial r) starts with nothing preselected and shows the effect boxes once it is answered, and every screen that takes means and an SD shows the effect size they give as they are typed (`implied_effect_size()`; 28 November 2026). The justification box asks where the numbers come from, with an optional line for the other numbers' source, and the write-up names the effect tested apart from the other values assumed (`effect_role()`; 28 November 2026). The 2 x 2 screens' cell boxes take the level names typed (28 November 2026). Mediation, two proportions, tables of proportions, the MANOVA, cluster trials and the 2 x 2 logistic design also show what their numbers give (indirect effects, odds ratio, Cohen's w, Pillai's V, design effect; 28 November 2026). One regression coefficient can be given by its t and df or its partial correlation, and a yes/no predictor in logistic regression by the two groups' proportions (28 November 2026); the other ways in that need a published formula are queue item 28. Write-ups, results, input screens and R scripts state each choice by its method; another program is named only to help find a number in the researcher's own output or match a setting in their analysis software, and the packages that calculated the result are cited (`test-writeup-software.R`; 28 November 2026). The same rule now covers the input screens, the design finder, study plans, the whole-study screen and the variation tool (20 November 2026), and the results screen's sentences, evidence panel included, are plainer and shorter (21 November 2026), as are the cards, the design finder's help, form help and the downloads, and new Updates entries follow a checked style rule (22 November 2026); the full methods paragraph follows Lakens's (2022) reporting tables, with fill-in prompts for what only the author can say (why this significance level and target power, where the code is shared, and what a fixed sample's data are for). On the input screens, the simulation accuracy now sits in Settings, named on its line when the analysis is simulated, the first step in moving what doesn't apply to the chosen method out of view (22 November 2026). Folded sections share one turning-arrow style, underlines mark links only, the optional rows at the foot of a form (assumptions, Settings, the guess) share one card, and with explanations off the unknown-effect sentence's own phrase links to the smallest detectable effect, every fold opens with the same arrow, and each box has one info button beside its first line, which also opens the box's term definitions; a note that applies to one goal shows only for that goal, which opens every explanation in it under its own field, the note on the chosen test included. Headings that only restated their question, button lines that repeated their title and general meanings that repeated a field's own help are gone (22 November 2026). The test box's link explains how the tests it offers differ, the goal note says what each goal works out and opens in one click, "Still needed" marks every question still to answer, the direction question lists two-sided first (marked as the usual one, nothing chosen), and help with published or missing numbers sits in the effect section (23 November 2026). A field's info button shows its example, where to look and what to do if unknown in one click, with no second fold to open; a names box puts each factor and its levels on one row; and the sources and alternatives panel has one part for noting where a number comes from and one for comparing saved sets of answers (2 December 2026). The results screen is about a fifth shorter: the two what-if tools that ask for your own values open from their questions, and notes that only explain follow the explanations switch. A design-and-reporting review of 20 November 2026 found nine gaps between what powerkit calculates and what its write-ups, ethics paragraph and screens say; the first, write-ups describing a different design, is fixed: the methods, ethics and sample-size sentences now give the group split the engine ran (`sample_structure()`, so unequal cells are written as run) and the design's own unit (pairs, time points, items). The ethics paragraph now says what success means for designs without a significance test (factor recovery, the number of profiles) and, for the test of not-close fit, the chance of showing the model fits closely. A simulated chance of zero for evidence of no effect is reported as none of the simulated studies, with an upper bound, not as impossible. The assumptions comparison also looks inside each range, so a range that crosses no effect no longer reads as "no change". Search finds cards by the tests they offer (RMSEA, sphericity corrections, the likelihood-ratio and Wald tests), an empty search offers a way back to the full list, and the main power figure shows a decimal near 80%, 90% and 95%. The full write-up's sample-size rule states only what the calculation assumes and leaves the recruitment cap, replacement and stopping rule for the author. A plan's downloads carry joint power only for the correlation and analyses now entered. Every mediation card and write-up says the power is for a statistical path and what a causal reading assumes. The last, the Bayes factor tables, now simulates the group sizes its sampling plan fixes (decided 21 November 2026), so all nine are closed. Messages about the answers name fields and choices as the screen shows them, a simulated sample-size search with few replications adds points rather than stopping without an answer, and the SEM card's factor analysis takes up to 100 items (21 November 2026).
Replication plans compare BUCSS publication assumptions when the original's
publication process is unknown. Goals and exports describe what the selected
criterion can show, including the replication Bayes factor for designs without
a Bayes factor t-test (Departure 30). A replication claim that rests on several
tests can be planned at the chance that makes all of them succeed together
(the cards' rule; 21 November 2026).

Added since 13 November 2026, each with validation in progress (its
simulation chunk passes; published examples await transcription): the
repeated-measures correlation (E76), prediction models (E77), Cochran's
Q (E78), repeated counts, yes/no answers and ordered categories (E75),
mediation with X in three or more groups (E42) or a yes/no or
ordered-category mediator (E39), count, multinomial and yes/no outcomes on E32, within-person
moderation (E41), Yuen's trimmed-means t-tests (E2, E3), the
Bland-Altman limits of agreement (E69), and Bayes factor versions of
regression (E24), ANCOVA (E23) and the three-factor ANOVA (E56), and,
as an exception to the pause that the maintainer asked for, a screening
measure's accuracy (29 November 2026): the sample size for precise
intervals for its sensitivity and specificity at a cut-off, or for its
ROC area (E79), and the power of a test of its sensitivity or
specificity against a set value, or of two measures compared in
different or the same people (E80), each with the prevalence asked for
and reached from one aim through a question of their own (A1). The
multinomial test (E48) and JASP's A/B test (E5) are decided and queued
(`next.md` item 2). Still uncovered: mediation of a categorical outcome
and within-person mediation.

A review of Tools, the exports and the exact tests (19 November 2026)
found that a one-sided exact test of one proportion or Fisher's test,
given no difference, ran in the tail pwrss chose rather than the one
asked; that is fixed. E25 now offers R's `binom.test()` p-value beside
equal tails (the default) and names the rule in the write-up, and (21
November 2026) the z test of one proportion, `prop.test()` with or
without the continuity correction, its power summed over every count
rather than pwrss's normal approximation (Departure 36). Which rule
G*Power uses for a fixed value other than 0.5 is not checked yet. A
calculation audit the same day found wrong numbers on several cards,
package faults powerkit passed through, and export and wording errors.
The wrong numbers are fixed, the replication searches last: the
replication planner now checks each goal at whole totals and plans the
smallest total from which every larger one meets it, saying when a
smaller range also does, because BayesRepDesign's own searches could
stop short or fail (`upstream-questions.md`). E36's equivalence of a correlation or two proportions is
planned with pwrss, because TOSTER's planning functions give wrong
answers (Departure 33), and needs at least 10 people per group, as
TOSTER's test does; two-sided tests of Cronbach's alpha (E69) and of a
measured predictor of survival (E43) count both tails (Departures 34
and 35; powerSurvEpi's one tail is in `upstream-questions.md` for its
maintainer, with TOSTER's and pmsampsize's faults); E77 says when
pmsampsize's answer leaves the mean outcome or a
time-to-event risk less precise than the criteria ask. The audit's
labels and wording are fixed too: E51 says which correlation is the value under no difference, E2's converter asks for a pooled t, E77 says its calibration slope doesn't change the sample size, E69's agreement note gives each limit's level, E74's help says measurement error biases a cross-lagged path either way, and a simulated design whose fits sometimes fail now says how many studies could be analysed. E75 keeps refusing one
yes/no answer per condition: in simulations its tests found a difference
too often when there was none, and fitting by adaptive quadrature
instead of glmer()'s default fit didn't cure it (up to 10% in small
or rare-answer settings; with two or more answers the two fits agree).
A yes/no outcome is now tested by the likelihood ratio only, the Wald
test having run about 6.2% (`validation-log.md`, 20 November 2026).
When one answer is rare it still finds a difference too often (6.3% to
8.9% in the 21 November grid), so every yes/no run also simulates the
test with no difference and the result warns with that rate when it is
above alpha. Validation expectations
written with the code (simulation, Type I error and formula checks) may
now be corrected with an approved method change; values transcribed
from published sources or G*Power stay the maintainer's (CLAUDE.md,
decisions.md, 20 November 2026). The alpha null check and the
minimum-effect simulation were corrected under that rule.

Moderated mediation with a yes/no X tests slightly liberally (5.38% at alpha .05 in 20,000 studies, `validation-log.md`); its card note says so.

The release-readiness and first-release reviews keep their own open
items: [`release-readiness-review.md`](release-readiness-review.md) and
[`v1-support-plan.md`](v1-support-plan.md).

Since 18 November 2026 pull requests don't number themselves: the
after-merge workflow gives each merge its version, joins the decision
entries waiting in `decisions.d/`, dates this page and regenerates the
release inventory (`adding-a-test.md`, "Change notes and version
numbers").

The page as it stood before this rewrite, with the dated history of
each area, is at the end of
[`archive/status-history.md`](archive/status-history.md).

A wording review of 29 November 2026 brought the screens that recent
changes had passed by into line: the cards' "What you'll need" lists name
the newer ways to give an effect (mediation from correlations, McNemar's
test from each condition's share, logistic regression from two
proportions, a regression coefficient from its t, survival from a hazard
ratio), the website and the run-it-yourself guide describe the Share
button, Tools and the Feedback button as they are now, About credits
every package that calculates a result, and the exported scripts give a
working `citation("stats")` call. Write-ups leave a bracketed prompt
where a reason is missing, and the citations export no longer shows
placeholders meant for the maintainer. Where Powerkit computes a
published formula with base R, the write-up names the formula before R's
functions.

## Where things are

- **Review fixes (7 November 2026):** the earlier project review grouped 21 serious problems
  and about 110 smaller ones into fourteen fix batches, all done by
  8 November: validation runs that finish and report, what the app says,
  design-finder routes, the draft box and page structure, effect-size
  guidance, speed, whole-study planning, input screens, Labs, docs and
  start-up reading, change notes that no longer need catch-up merges
  (each pull request writes its own note files and sets the version with
  `scripts/close-batch.R` before it merges, so every change on main has
  a number: `decisions.md`, 13 November 2026), Welch's tests by default
  (Welch's t-test on the two-group card, by formula, Departure 21;
  Welch's F on the one-way ANOVA card, by Levy's approximation as Jan
  and Shieh, 2014, recommend, simulated on request, Departure 22), small
  telescopes for replications (0.47.2: d33 at the original study's own
  significance level, the power if the true effect is small but not
  zero, and wording that says what a result below d33 does and doesn't
  show), and the review's own checks kept for
  each release: property checks over every example spec and a run of
  every card in a browser (`repository-protection.md`, "Checks before a
  release"), which fails a result missing an expected download or the
  print button and checks each file's type and completeness (21 November
  2026). A check of every review finding against what merged
  (8 November) found a few left: the small ones are fixed, and the
  larger ones are in `next.md`; two proportions now take a published
  odds ratio or risk ratio, mediation with two groups takes X's
  effects as Cohen's d, the card for people in groups offers joint
  power for several effects, precision planning by MBESS asks for a
  chance (assurance) that the interval is narrow enough, and mediation
  results say that the planned Monte Carlo interval differs from
  PROCESS's percentile bootstrap, and the significance level and the
  Bayes factor threshold start empty, as target power does, with the
  usual value one click away and an optional reason (9 November).
  Decisions from October are archived (`archive/decisions-2026-10.md`,
  indexed at the top of `decisions.md`), and closing a batch moves Updates
  entries over a month old to `whats-new-archive.yaml`, which the Updates
  tab still shows. Each document's downloads are one PDF button with a menu
  for Word and Markdown, and the pre-replication notes in Labs are worded
  as a tool rather than as a summary of their source paper. Effects that vary between
  studies are on the t-test and correlation cards, with a table of the
  answer at no, small, medium and large variation, and an opt-in Bayes
  mode is on the start screen, with Bayes factor write-ups worded as
  design analyses and a write-up for plans that report a p-value and a
  Bayes factor together (8 November). Next: the queue in `next.md`; the rest of
  Bayes mode (item 17) waits on a decision.

- **What calculates:** About groups supported analyses by the route in
  `forms.yaml`. Some finish in the app, immediately or in the background.
  Others give a preview, then run power in the app or hand off the
  selected goal to an R script. The
  [release support inventory](release-support-inventory.json) records
  the available routes by card. The other dyadic designs card guides
  researchers to the pair cards. Every design but the
  generic tests is reached from the design finder, and "I know my
  analysis" lists all of them by family with a search. No answer leads to
  "No matching design" unless the user chooses it, apart from a short list
  of known gaps that two tests in `test-misroutes.R` hold fixed: a new
  gap fails them (8 November 2026, after counts and ratings measured twice
  had reached it). The 61 walkthrough examples were re-recorded against
  today's cards on 21 November 2026: the MANOVA, factor-analysis,
  goodness-of-fit and rank-test examples now reach E59, E73, E48 and the
  cards offering each rank test, and the whole-study route sends several
  outcomes or latent variables to the safety net rather than a one-score
  card (`walkthroughs.md`). Since 22 November 2026 a curved relationship
  reaches E24 in "Help me choose" (the whole-study route has no answer
  for a curve yet), several outcome scores related to predictors
  together reach the safety net, and examples whose brief names something
  the analysis must keep list the cards that would drop it, which
  `test-walkthroughs.R` refuses. Whether researchers give those answers is for
  testers (`next.md` item 22). The result's evidence panel is headed
  "Evidence for this analysis method", since its records match the method
  and options, not the sample size, effect or alpha entered; with nothing
  recorded it says so in one line.
  The finder's answers set the input screen they settle (outcome type,
  who is in which condition; `finder_form_values()` in `route-fit.R`);
  the note listing them is redrawn as fields change, so a field changed
  after the finder set it is named with both values. A yes/no-or-categories answer on trials, in groups or measured
  twice is asked how many categories it has before a card is offered;
  three or more reach the safety net with a note on what Powerkit can't
  plan (21 November 2026, from the finder audit of that day). Many
  measurements ask whether one group's trajectory or a difference in
  slopes is the hypothesis, and offer two scores measured together;
  mediation over time is told the within-person card has no indirect
  effect. Two groups measured once are asked whether the score is adjusted
  for a covariate and whether several scores are one joint test or
  separate claims; a curved relationship goes to multiple regression with
  a squared term.

- **Test versions researchers commonly need:** rank tests for skewed or
  heavy-tailed scores; robust standard errors and quantile regression;
  negative binomial and zero-inflated counts; minimum-effect and
  equivalence tests; a justified alpha; pairwise comparisons with Holm's
  adjustment, including rank comparisons of pairs after the Kruskal-Wallis
  and Friedman tests (separate tests of each pair, or Dunn's or Conover's
  test, as the researcher chooses); effects that vary between studies on the three t-test
  cards (Kenny & Judd, 2019, through pwr; an SD of 0.05 in d to start
  with, Departure 23) and the correlation card (McShane & Böckenholt,
  2014, through pwr; 0.025 on Fisher's z, Departure 24), each result
  showing the answer at no, small, medium and large variation;
  precision planning (a confidence interval's width, by MBESS,
  presize and kappaSize: standardised and raw means and differences,
  correlations, proportions and their differences, odds ratios, ICCs,
  kappa and regression coefficients; the risk difference, raw means and
  kappa since 29 November 2026) as a goal beside power. Bayes factor versions exist for
  fifteen designs, with the usual default priors, each stated in the write-up and the design finder without naming the program it comes from; p-value results of the
  exact ones offer "Add a Bayes factor?", and Bayes factor t-test results
  show three prior widths, a sequential plan and an uncertain effect.
  An opt-in switch, "I'll analyse with Bayes factors", at the top of
  "I know my analysis" (where it narrows the list to the 15 designs with
  a Bayes factor version) and of "Help me choose" (12 November; it was a
  "Bayes mode" on the start screen), opens every card on its Bayes factor
  version and asks how unsure the user is about the effect instead of
  assuming 0.
  The three Bayes factor t-tests also take an informed prior (a t prior
  with its own location, scale and degrees of freedom); its power is
  worked out exactly around bfpwr's Bayes factor, because bfpwr's own
  power function fails for these priors at small samples (Departure 37).

- **Effect sizes:** the commonest cards take what researchers have: a
  published t, F, r, d or odds ratio, partial eta-squared, Cohen's w, the
  R-squared change, the variance tests' SDs and the log-rank test's
  hazard ratio (29 November 2026); safeguard power for an effect from one study or a
  pilot, or small telescopes for a replication (Simonsohn, 2015); for one
  earlier study's F on the ANOVAs, BUCSS's sample size corrected for
  publication bias and uncertainty beside the plan's own (not on the
  ANCOVAs), or safeguard power from the interval around its partial
  eta-squared (28 November 2026); McNemar's test from each condition's
  share of yes and their correlation (pwrss's `joint.probs.2x2()`, 28
  November 2026); simple, parallel and serial mediation from a
  correlation table of X, the mediators and Y (psych's `lmCor()`, 29
  November 2026); the
  smallest detectable effect on the t-tests, the correlation,
  proportions, the ANOVAs (Welch's F by formula; by partial eta-squared
  too), multiple, logistic and Poisson regression, moderated regression,
  one proportion, McNemar's test, two independent correlations, goodness
  of fit, planned contrasts, ANCOVA and the clustered design (16 November
  2026: pwrss's power searched over the effect, checked against G*Power's
  F test, pwr, WebPower, stats and a simulation), and since 17 November
  2026 the dependent correlations, one and two variances, Hotelling's
  T-squared, MANOVA by Pillai's V or with two groups, and equivalence
  tests, where the answer is the narrowest bounds the sample could show,
  the meta-analysis's average effect (metapower's z test, and the
  Hartung-Knapp test by simulation) and structural equation models (the
  RMSEA for exact, close and not-close fit, a factor correlation, a latent
  slope), two groups on an ordinal outcome, the log-rank test and a Cox
  predictor, growth curves, and the ICC, Cronbach's alpha and kappa (each
  backend's power searched, checked against simulations of the tests and
  the packages' own solvers), and, by a simulated search with a 95%
  interval, two paired variances, a trend in proportions, d' in two
  conditions the Jonckheere-Terpstra trend test and
  the factorial logistic regression's main effects and interaction and
  moderation by three or more groups, the interrupted time series,
  moderation of a yes/no or count outcome, an outcome in unordered
  categories, moderated regression with a yes/no X or W, latent
  profiles (the separation) and factor recovery (the loading), and by
  InteractionPoweR's formula the three-way interaction; and the mediation
  cards' smallest indirect effect or index of moderated mediation, and the
  mixed models' smallest difference, slope, d or coefficient, and the
  repeated count, yes/no or rating card's smallest rate or odds ratio
  (Cochran's Q in the app), by the same
  search through the R script they hand out (the rest is `next.md` item
  11). Results show the critical effect size for the
  t-tests (Student's) and the correlation. The "If the effect were
  different" and "What if the true effect is smaller?" panels work on the
  basic tests and, since 16 November 2026, on the formula cards whose
  effect is one number: multiple regression (R-squared, partial R-squared
  or the R-squared increase), logistic and Poisson regression (the odds
  or rate ratio, weaker meaning closer to 1), the ANOVAs from partial
  eta-squared, the interaction's R-squared change (also with a yes/no
  variable, and for a three-way interaction, 29 November 2026), one proportion, two
  proportions and two correlations. Not yet: an ANOVA or ANCOVA given by
  its means (a pattern, not one number) and the simulated designs.

- **Results and documents:** a result opens with the answer and what it
  assumes, then "How sure can you be?", the write-up with a methods
  paragraph, and downloads: a project file, an R script that reproduces
  it with the backend alone, citations and, for most designs, a simulated
  data set. A "Keep this result" box under the answer holds Save project
  file, Copy a link and Add to my study plan, with a "Not saved yet"
  status, a warning before leaving and browser recovery of the last
  result; the documents sit apart, with a "Download everything" zip that
  the Open button also reads. "Copy a link" beside each save button puts the same file
  inside a link's fragment, so a project, study plan or draft opens on
  any computer with nothing stored and no account
  ([`saving-projects.md`](saving-projects.md); not yet tried inside
  Connect Cloud's frame). A draft saved before a screen stopped asking a
  question still opens, without that answer (`retired_draft_fields`). Every result records its spec hash, seed,
  backend, and R and package versions. The pre-replication notes and the study-planning
  document save as PDF, Word and Markdown. Results link to the Labs tool
  that explains them.

- **Study plans:** several named plans, each with a description, kept
  in the browser and saved as a file or a link that opens on any
  computer. "Study plans" in the top bar opens a page of its own
  (`?page=plans`) listing them; each plan's page gives the largest
  comparable N, joint power where it can be calculated, and each analysis
  with a role (primary, secondary, check), a note, and Open, which brings
  back its card, answers and saved result. Each plan says whether it has
  been saved to a file, since the browser's copy can be cleared. Each plan
  has an overview (its analyses by role) and "Download everything": one
  zip with the plan file, a study-wide planning document (Markdown and
  Word, with a Registered Report study design table: question,
  hypothesis, sampling plan, analysis plan, what sets the sensitivity,
  interpretation of each outcome, theory at stake; also on its own from
  the plan's Study plan report button), the merged references and each analysis's own files; the zip
  opens again as the plan. The table's analysis and interpretation cells, the plan's target column and the single-analysis
  planning document's decision rule come from one source (`decision-rule.R`, 21 November 2026), so a
  non-inferiority test, a test of not-close fit, a minimum-effect test, a validation plan, factor
  recovery, profile selection and a precision plan each state the same decision as their write-ups,
  with no alpha where there is no test. The write-ups keep the researcher's quoted reasons as written
  (unit rewording never reaches a quotation), count occasions within people as observations, and the
  ethics paragraph gives the power reached at the N found beside the target, says a several-tests
  claim's chance is for one test, names a meta-analysis's subgroup, slope or heterogeneity test, treats
  observed power as retrospective with no case for recruiting, and leaves the investigators' weighing of
  burden against precision for them to state. A study plan's page and document check the shared N: each
  analysis the engine can calculate is rerun at the largest separate requirement, its power shown, and
  N stepped up to the first value meeting every target (an analysis that can't be rerun leaves the N an
  unchecked candidate), and a replication plan's agreement criterion has a third, inconclusive outcome
  (Lakens, 2017). That audit's findings are all fixed. "Plan my whole study" makes or fills a study
  plan that keeps the guided plan, its analyses (with the roles the
  guided plan gives them) and the last whole-study result, and reopens
  the guided screens from the plan's page. A plan's significance level
  and target power are set once on its page and start each analysis
  added from it, and "Help me choose an analysis" and "I know my
  analysis" both add to it
  ([`saving-projects.md`](saving-projects.md), "Study plans"). The page
  follows the replication plan's layout: a titled settings card whose
  help follows the "Show explanations" switch, notes that keep their
  first sentence in view (a plan without one study-wide N says why:
  a result without a sample size, different units, or the same unit in
  different designs), and the buttons in two cards, "Add an analysis"
  and "Keep or share this plan".

- **Experimental: whole-study planning.** The guided plan simulates
  several analyses of one study together, so the chance all succeed is
  counted rather than assumed: measured predictors or two groups
  (randomised or not), people measured once or twice, up to three
  covariates that every analysis adjusts for, mediation and
  moderated mediation (power4mome), factorial experiments (Superpower),
  including the same people in three or more conditions, and the
  moderator's own effect beside its interaction,
  and a pair-level moderator in dyadic studies. Joint power for several
  outcomes of one randomised trial uses PUMP. Its result gives a
  planning document (PDF, Word or Markdown) with every analysis and its
  role, the claim, the population assumed, the joint and separate powers
  and the R script that reproduces them, marked experimental on its first
  page. It waits for a statistician's check ([`whole-study-method.md`](whole-study-method.md));
  the designs still to add are in `next.md` item 7.

- **Replication plans** (14 November 2026). A replication plan is a kind
  of study plan, started from "New replication plan" on the Study plans
  page, from Labs or from the input screen's signpost for an effect from
  an earlier study. Its page holds the sections that were Labs' tools:
  the pre-replication notes (whether to replicate), the original study,
  the goals table for an original t-test or correlation finding
  (Anderson & Maxwell, 2016; BayesRepDesign, Pawel, Consonni & Held,
  2026; the small-telescopes card's calculation) under three beliefs
  about the true effect, how the replication differs, and one write-up.
  The original's analysis is chosen from the searchable list of analyses
  (the design finder's questions as a second way); its card, with each
  effect field labelled as the original's, plans the replication and
  keeps the result in the plan. The plan saves, shares
  and downloads like any study plan. Since 15 November 2026 the goals
  table covers any card whose focal effect is one number: the original's
  estimate with its standard error, interval or test statistic, ratios on
  the log scale and correlations on Fisher's z (each card's effect is in
  `forms.yaml`, `replication_effects`); the four keep their exact routes.
  An original analysed with Bayes factors (15 November 2026) is read
  from its Bayes factor (a t-test, inverted with BayesFactor's
  `ttest.tstat()`; Ly et al., 2018) or from a posterior with a vague or
  default prior; small telescopes is left out, and the goals add the
  original's Bayes factor test repeated and evidence for no effect
  (bfpwr), with a way on to a sequential Bayes factor design in Labs.
  After the colleague-testing review (15 November 2026) the notes show
  one box per part, the references are listed once at the foot, the
  Bayes factor goals use the cards' "Evidence threshold" wording,
  variation between studies starts at Small (0.05; docs/conventions.md),
  and the replication's alpha and power start empty with buttons. Each
  study plan can be deleted from its row on the Study plans list. A
  review on 17 November 2026 fixed what gave wrong or misleading output:
  a goal met by any replication (the pooled goal after a strong
  original) said "not reachable"; variation between studies was applied
  in d to a correlation's Fisher's z and to another design's own scale;
  the plan accepted a card for a different design from the one entered,
  and kept the "None of these fit" card as the original's design; an
  extension added to the plan was written up as the original's analysis;
  and the write-up cited every method. A paired original can now be
  entered as its t or as d_rm or d_av with the correlation (Lakens,
  2013), and another design's uncertainty as an F with one numerator df.
  Validation (17 November 2026, `validation-log.md`): every goal's
  chance agrees with a separate simulation of the method's model, and the
  classical goal and small telescopes with t-tests on simulated people;
  the published examples are placeholders, so the plan says "Validation
  in progress". A replication or sceptical Bayes factor counts as a
  success only in the original's direction (Departure 31; BayesRepDesign
  counts either side by default). Since 17 November 2026 the
  Goals section asks the purpose first (confirm the effect, settle it
  either way, or test its absence) and gives one sample size, from one
  main criterion under one belief, with each criterion under "Also
  report" as its chance at that size; a criterion that can show absence
  starts ticked (Departure 30), the default Bayes factor t-test is
  offered for p-value originals, d33 is the equivalence bound when none
  is entered, and the table of every criterion folds under the answer.
  Since 19 November 2026 the criteria fit every kind of original: the
  list is grouped into frequentist and Bayesian criteria with those the
  original can't give greyed out, only the settings the chosen criteria
  use are asked for, the absence criterion is always one planned for no
  effect (the Bayes factor t-test for no effect, else the equivalence
  test), a bound the plan can't default is asked for before the run,
  "settle it either way" gives both sample sizes (for showing the
  effect and for showing its absence) and recommends the larger, an expected
  dropout gives the number to recruit (the cards' rule), and a
  two-group replication can have unequal groups (the cards' allocation
  ratio) and, for two groups, one group or a correlation, a measure of
  different reliability (the original's d attenuated; Schmidt & Hunter,
  1996). The original can be several studies or a meta-analysis: their
  pooled estimate with its standard error or interval, without a sample
  size (small telescopes and BUCSS then left out).
  The write-up adds the study design table Registered Reports ask for,
  the R script runs only the chosen criteria under the chosen belief,
  and the significance test can be one-sided. The page's five sections
  are numbered steps with a "Next" button under each, and the original's
  card starts on the sample-size question with the plan's significance
  level, chance of success and, for the four exact designs, the
  original's effect. The plan asks what the replication keeps: an
  extension's analyses join it as extensions, never as the original's; a
  conceptual replication is planned from the shrunk belief with more
  variation between studies; and a new study is offered an ordinary
  study plan. An original reported as an F or a partial eta-squared from
  a between, within or mixed ANOVA goes through every goal when its
  effect has one degree of freedom (a factor with two levels or a 2 x 2
  interaction: F = t², planned as the two-mean comparison it is), with
  BUCSS's corrected sample size beside them; an effect with several
  degrees of freedom is planned with BUCSS at a chosen assurance and,
  beside it, from the researcher's smallest partial eta-squared by the
  ANOVA card's own F test. t-test and correlation originals also show
  BUCSS's corrected sample sizes beside their goals (validation in
  progress: a published example is still to be transcribed). The design
  list says where ANCOVA and MANOVA originals go. An original can be entered as analysed with both a
  significance test and a Bayes factor (the effect from the test, the
  Bayes factor's prior for repeating its test). "Not worth replicating"
  goes straight to the write-up, a negative pre-replication report, and
  the planning steps say they aren't needed. The pages' guidance follows
  the "Show explanations" switch: with explanations on, the guidance is
  in full view with no info buttons; with them off, it sits behind an
  info button beside its card's heading or field label (as on the input
  screens, where a card's heading now takes only its own width so its
  button sits beside it). The two ways to the sample size (the quick
  answer and the original's card) sit in their own tinted "Get the
  sample size" panel, apart from the questions, and the tile choices'
  descriptions are in normal weight under bold titles. The plan
  asks whether the original was published because it was significant
  (if not, as for a Registered Report, BUCSS corrects for uncertainty
  only, `alpha_prior = 1`), explains BUCSS's large numbers as a finding
  about the original, and offers the other routes beside them (the
  smallest effect that matters, what resources allow, a sequential
  design, several originals); results from earlier answers are marked
  out of date. The planner looks like the input screens: numbered step
  titles, titled cards, tile choices, number-sized boxes, ticked steps
  and one "Still needed" bar beside the button. Since 19 November 2026 a
  plan is named after its original study and the kind of replication
  until the researcher names it, a "This replication so far" card sums up
  what has been entered (with the sample size once planned), the main
  criterion's line says which criterion the answer to "What should the
  replication show?" gives and that it sets the sample size, each box's
  notes open from one info button in its corner with explanations off,
  and Delete is a small red button beside the plan's title. A field reached with Tab is scrolled clear of the sticky action bar on every form, and an ANOVA original's assurance choices run from 50% up, with BUCSS's 80% selected. Its labels are concise and the same in both modes, with what they explained in each field's help (queue item 25 applies this to the rest of powerkit; the input screens', design finder's, study plans', results screens' and exports' labels are done; the ethics and preregistration paragraphs and about 175 labels that keep a bracket naming a quantity remain). Still to come: the rest
  of item 24 (unequal groups for an ANOVA original, reliability for
  pairs, claims resting on several tests). A three-factor ANOVA original
  (between, within or mixed) is planned through BUCSS's general functions.

- **Experimental: Labs.** The methods map, the effect-size converter,
  the power visualiser, the repeated-studies tool and Bayesian planning
  (fixed and sequential), all on the cards' engine code and one chart
  style. The replication tools moved to replication plans.


## Validation

Most designs are checked against the package each one calls, plus their
Type I error; independent checks exist for the basic tests (G\*Power), for
mediation (pwrss and simsem), for the two-group MANOVA and for several
simulations (a separately written simulation each). 17 published examples
are transcribed and pass; the rest keep `TODO_PUBLISHED_VALUE` for the
maintainer. 20 of the 77 cards that run are validated in the validation
log's sense; the other 57 say "validation in progress". Validation runs
for a design before its PR merges, every night the engine changed, and in
full every Sunday from 00:05 UTC (`scripts/validation-plan.R`), with
tests dealt to parts by their recorded times so each part ends within
GitHub's six hours, and one list at the end of each run of the tests that
need attention. The recorded full run of 8 November took 4 hours 13
minutes (389 pass, 2 fail, 110 skipped; skips include partitioning and
published placeholders). An earlier inspected nightly,
[9 November run 42570428222](https://github.com/JoelThornton/Powerkit/actions/runs/42570428222),
also failed the ANOVA and binary-X checks (the latter .077 in 1,000).
The latest completed nightly inspected,
[11 November run 42968983200](https://github.com/JoelThornton/Powerkit/actions/runs/42968983200),
at fbbd237 (0.61.1), failed only the two recurring partitions: GG .2130
versus .2313, and binary-X ML/Monte-Carlo null .0750 versus a .0707 limit.
Both are explained (14 November, `validation-log.md`). The GG reference
.2313 is Superpower's epsilon-scaled approximation; the corrected test's
power is .217. Such tests are now simulated by default (Departure 28).
With the maintainer's approval, the chunk's three corrected-test checks
now compare the simulated default with independent references (.4658,
.2169 and .0971), and bound the exact dataset's approximation at 4 points. The binary-X null rate is 5.38% in
20,000 studies, consistent with 5%; seed 1703 drew a 1-in-80 sample every
night. The maintainer chose seed 1500 for that check (`decisions.md`, 14
November 2026), which gives .051.

The worked examples and tables of Machin, Campbell, Tan and Tan (2009),
chapters 3, 5, 7, 9, 10, 12 and 14, were compared with the cards that
match them (29 November 2026): no answer was wrong. Where they differ,
the book uses a large-sample formula where powerkit uses the exact test,
or rounds up; its Table 10.1 is the Wald formula, although labelled as
Wilson's interval. The comparison showed that a design's smallest sample
(for example 10 for the reliability tests) was reported as the smallest
giving the target power when it gave more; the result now says so.

## Known gaps on cards that run

- Simulated data sets are missing for the three-way regression
  interaction, the meta-analysis, SEM, McNemar's test and the generic
  tests.
- MANOVA with three or more groups is simulated (no formula in a package
  or the G\*Power manual).
- SEM doesn't cover invariance with more than two groups of unequal size,
  or with only some factors differing in their own items.
- Technical details (df, critical value, noncentrality) are missing where
  the package reports none (TOSTER, powertools) and for Bayes factors.
- With a yes/no X and no moderated mediation, power4mome's Monte Carlo
  interval rejected in 5.38% of 20,000 studies (likely about 0.4 points
  above 5%); the results screen states it (`validation-log.md`,
  14 November 2026; `upstream-questions.md`).
- Long simulations end with the visitor's session; no durable job queue
  (`hosting-options.md`, `next.md` item 11).
- No usability sessions with researchers yet
  ([`usability-session-pack.md`](usability-session-pack.md)); no
  ease-of-use result is claimed.

## The online app and releases

The app is online at
<https://joelthornton-powerkit.share.connect.posit.cloud>, published at
most once a day from the `connect-cloud` branch (at 04:23 UTC, with a
second look at 16:23 in case GitHub skips the first), which the
`online-app-manifest` workflow writes with the manifest Connect Cloud
installs from ([`hosting-options.md`](hosting-options.md)). It runs on
Connect Cloud's Basic plan (100 credits a month, enforced: the account
is paused at the limit until the reset on the 18th;
[`hosting-options.md`](hosting-options.md), "The plan's limit"). A
publish by hand costs credits and is the maintainer's to run. "Copy page
link" gives the open tab, the Labs tool or the open card (`?card=E8`,
which opens that card as the list of every analysis does). The pages
search engines index are static, in `site/`, on GitHub Pages. Main
requires a pull request with passing checks; each finished version is
tagged and published as a GitHub pre-release
([`repository-protection.md`](repository-protection.md)). Verify the static site, download page and indexing configuration against
the actual deployment; Search Console registration alone does not prove
that every page is indexed.

**CRAN (11 November 2026):** every package the engine uses is on CRAN,
and the engine has been prepared for submission: the backends only some
designs use are in Suggests (25 non-base Imports remain, and installing
the engine alone brings 228 locked packages rather than 300,
[`dependency-footprint.md`](dependency-footprint.md)), a run whose
backend is missing says which package to install, every exported
function has an example, and on CRAN a quick set of 23 test files runs
(`engine/tests/testthat.R`). The online app still installs every
backend (`app/routing/optional-packages.R`). The v0.60.0 Linux current-dependency
quick CRAN suite passed on R release and devel with NOT_CRAN=false.
The 0.61.1 release job also passed; the development-job outcome was not yet
recorded at the handoff. This is compatibility evidence, not scientific
validation or CRAN acceptance. Other platforms, optional-backend
coverage and submission checks remain. Submitting is a queue item
in [`next.md`](next.md).

## Working environment

- **Claude Code sessions:** `.claude/settings.json` caps the context
  window before compaction at 400,000 tokens (`autoCompactWindow`), for
  every Claude Code session on this repository.
- **CI:** R CMD check and the engine's tests in five parts when the
  engine, `renv.lock` or the CI setup changed; the app's suite in two
  parts and the browser checks on every pull request; each part runs
  four test files at a time, dealt by recorded times
  (`.github/ci/run-test-part.R`); the Windows and
  macOS install test when the launcher or lockfile changes, and weekly;
  all in a prebuilt image with R and the locked packages.
- **Cloud sessions:** `scripts/setup-cloud-session.sh`, as the
  environment's setup script, copies R and the packages from the CI image.
  roxygen2 isn't in the image; `CLAUDE.md` says what to do instead.
- **Open PRs:** GitHub is the list; this page doesn't duplicate it.
- **Upstream reports:** the questions in `upstream-questions.md` were
  rerun on 13 November 2026 for longpower 1.0.27, irtpwr 1.0.3 and
  semPower 2.2.0; all three still reproduce, and none has been sent yet.
