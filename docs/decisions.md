# Decisions log

Short records of decisions that are not obvious from the code. Newest last.
A pull request adds a new entry as a file in [`decisions.d/`](decisions.d/README),
which is added to the end of this page after it merges.
Full validation runs are recorded in `docs/validation-log.md`.

## Before 1 November 2026

Decisions from 12 to 31 October 2026 are in
[`archive/decisions-2026-10.md`](archive/decisions-2026-10.md), unchanged.
Search there for a design, package or date; a reference elsewhere to
`decisions.md` with a date in October 2026 means that file. Its entries:

- 2026-10-12 · Phases 0–1 (set-up, specification and tests)
- 2026-10-12 · Published values for the 2x2 validation tests
- 2026-10-12 · Phase 2: answers to open questions
- 2026-10-12 · Phase 2: 2x2 designs via Superpower
- 2026-10-12 · Phase 2 follow-up: maintainer decisions
- 2026-10-13 · Phase 3: basic tests, regression interactions, mediation
- 2026-10-13 · Phase 3: maintainer decisions
- 2026-10-13 · Regression interactions: analytic method, before any switch
- 2026-10-13 · Regression interactions: grid results; simulation stays the default
- 2026-10-13 · Bug in scripts/run-validation.R: loop-generated tests (fixed)
- 2026-10-13 · Housekeeping: published ranges, rerunning skipped tests, sources
- 2026-10-15 · Upstream reports fixed; upstream watch; validation log
- 2026-10-15 · Running power4mome simulations in batches
- 2026-10-15 · full-validation workflow: first run failed in setup (fixed)
- 2026-10-15 · Maintainer decisions: binary X and W phase
- 2026-10-15 · Published values: InteractionPoweR notes (comments only)
- 2026-10-15 · The prototype app (PR #4) stays a draft
- 2026-10-15 · Project goal and coverage matrix
- 2026-10-16 · Phase 4, part 1: script and citation exports
- 2026-10-16 · Maintainer follow-up on PR #20: seeding, validation status, citation rule
- 2026-10-16 · Why power4mome for mediation and moderated mediation
- 2026-10-16 · Routing prototype: maintainer decisions from PRs #21 and #22
- 2026-10-17 · Routing prototype: the two contradictions from PR #24
- 2026-10-17 · Validation reruns, and refs.bib entries verified at their DOI
- 2026-10-17 · CI installs packages from renv.lock
- 2026-10-17 · Who merges PRs
- 2026-10-17 · Spower 0.7: Departure 4 retired
- 2026-10-17 · Basic tests (E1–E6): pwr's exact formula by default
- 2026-10-17 · The maintainer's decisions on G4–G6 and the Spower flag
- 2026-10-17 · E5: G\*Power's z test by `power.prop.test()` (waits for the maintainer's yes)
- 2026-10-17 · E5: unequal groups by pwrss (waits for the maintainer's yes)
- 2026-10-17 · Phase 5, part 2: E10–E14
- 2026-10-17 · Attrition: the number to recruit
- 2026-10-17 · Sources the maintainer checked in full text
- 2026-10-18 · Wave 2: smallest N for exact tests of counts
- 2026-10-18 · The new design
- 2026-10-18 · What the methods paragraph reports (judgement call G4)
- 2026-10-18 · Hosting for testing: Posit Connect Cloud
- 2026-10-19 · Chi-square goodness of fit gets its own card (judgement call 3.7)
- 2026-10-19 · Test direction and "all of several" claims (waits for the maintainer's yes)
- 2026-10-22 · Plain-words banner and "Coming soon" labels (judgement call B14, update)
- 2026-10-22 · Settings that record what is already built
- 2026-10-22 · Observed power, rank-based tests, named tools and parallel mediators
- 2026-10-22 · The input screen: less effort on the mechanics, more on the effect size
- 2026-10-22 · Progress steps and shorter cards
- 2026-10-22 · Shorter labels, help on request, problems in place
- 2026-10-22 · Labs: a list of tools, and planning from the notes without losing work
- 2026-10-22 · Help for people unsure of their effect size
- 2026-10-25 · Two dependent correlations: engine
- 2026-10-25 · Logistic regression: engine
- 2026-10-25 · Poisson regression: engine
- 2026-10-25 · Conventions: the G\*Power entries filled in from the manual
- 2026-10-25 · Planned comparisons (contrasts): engine
- 2026-10-25 · Three candidate packages recorded for rows that had none
- 2026-10-25 · Two of the eight unchecked rows checked against the manual
- 2026-10-25 · The roadmap said six designs weren't wired; they were
- 2026-10-25 · Four consistency tests for the parts no test was watching
- 2026-10-26 · Every design is reachable from the design finder
- 2026-10-26 · The toolbox doesn't decide the method
- 2026-10-26 · Three product ideas from an outside review, recorded not adopted
- 2026-10-26 · "I know my analysis" can skip the screening
- 2026-10-26 · Consistency between analyses in the whole-study plan (open question 12)
- 2026-10-26 · CI runs in a prebuilt image
- 2026-10-26 · The short write-up leaves out the departures pointer
- 2026-10-27 · The Labs methods map: an interactive node graph
- 2026-10-27 · Safeguard power: psych works out the interval
- 2026-10-27 · What each part of the version number means
- 2026-10-27 · Equivalence tests: TOSTER's exact power, three comparisons first
- 2026-10-27 · Whole-study simulation: built as an experimental option, for a statistician's check
- 2026-10-27 · Clustered designs: formulas first (powertools), simulation later
- 2026-10-27 · Structural equation models: semPower, model fit first
- 2026-10-27 · Repeated measures: Superpower's exact route, sphericity assumed
- 2026-10-28 · Mentioning other tools: where the answer differs, and in the details
- 2026-10-28 · Group treatment trials: the smallest detectable d from the t-based power
- 2026-10-28 · Clustered designs: a baseline score asked for at both levels
- 2026-10-28 · Two-factor designs: the same route as the repeated-measures designs
- 2026-10-28 · Two-way ANCOVA: Shieh's method, the effect chosen by pwrss's own contrasts
- 2026-10-28 · Rank tests: simulated with Spower, for a chosen shape of scores
- 2026-10-28 · Three-factor ANOVA: Superpower's exact data set, any mix of factors
- 2026-10-28 · Bayes factor t-tests: bfpwr, in closed form, as a test version
- 2026-10-29 · SEM: measurement invariance, factor correlations and latent slopes on one screen
- 2026-10-29 · Welch's ANOVA, equivalence for correlations and proportions, and the MANOVA approach
- 2026-10-29 · Non-inferiority by pwrss, and invariance over time by semPower
- 2026-10-29 · Unequal group sizes in a 2 x 2 between-participants ANOVA (E22)
- 2026-10-29 · Binary X and W (phase 3b) and E15
- 2026-10-29 · E16: mediation with a yes/no X
- 2026-10-30 · Mixed models: the first design (E33), via simr
- 2026-10-30 · When the validation runs
- 2026-10-30 · Effect-size conversion
- 2026-10-30 · ANOVA from its effect size
- 2026-10-30 · Repeated-measures and mixed ANOVA from its effect size, and the study plan
- 2026-10-30 · Joint power in the study plan, and MANOVA's convention
- 2026-10-31 · Converting t and F by n, MANOVA's inputs, and reproducing on the saved cores
- 2026-10-31 · Ten queue items decided
- 2026-10-31 · Sphericity corrections, and effect sizes as G\*Power takes them
- 2026-10-31 · The meta-analysis card (E61)
- 2026-10-31 · Fixes from a review of 0.25.0, and clearer names (0.26.0)
- 2026-10-31 · Published formulas where no package has one, and better methods by default
- 2026-10-31 · Point-biserial r and minimum-effect tests
- 2026-10-31 · Justified alpha

## 2026-11-01 · Trend tests (E64, E66)

- **Backends:** both simulated with Spower by powerkit's own experiments,
  as decided on 31 October 2026: the Cochran-Armitage test with
  `stats::prop.trend.test()` (new template `proportion_trend`) and the
  Jonckheere-Terpstra test with PMCMRplus's `jonckheereTest()` (a method
  on the one-way between-participants template, beside Kruskal-Wallis).
- **Variants built:** one- and two-sided tests and unequal groups
  (`options > group_ratio`), since dose-response hypotheses are usually
  directional and dose groups are often unequal. A one-sided
  Cochran-Armitage test halves the two-sided p-value of
  `prop.trend.test()` when the observed trend goes the way predicted: its
  statistic is the square of the Cochran-Armitage z, so this is z's
  one-sided p-value, and a test checks it against z written out.
- **Reached from the design finder:** F2a (a steady rise or fall across
  groups in order) leads to the Jonckheere-Terpstra card; Q3's yes/no
  branch (three or more groups in order) to the Cochran-Armitage card.
- **Not built:** an exact (permutation) Jonckheere-Terpstra p-value, which
  matters only for very small groups; PMCMRplus's normal approximation is
  its default.

## 2026-11-01 · Unequal SDs and correlations in the mixed and within designs (E8, E55, E20)

- **Route:** Superpower, as for the one-way repeated-measures card (E54):
  `ANOVA_design()` with an SD per cell and the upper triangle of the whole
  correlation matrix, `ANOVA_exact(correction =)` and
  `ANOVA_power(correction =)`. No new maths in powerkit.
- **What is asked:** the 2 x 2 mixed design, an SD per cell and a
  correlation per group (its one pair of measurements); the larger mixed
  design, an SD per cell and a correlation per pair of the within
  factor's levels, the same in every group (the usual pattern over time;
  a different pattern per group would mean a table of correlations most
  researchers can't supply); the two-factor within design, a correlation
  per pair of cells, as E54 asks per pair of conditions.
- **Correction:** none by default (Superpower's and G\*Power's epsilon of
  1), Greenhouse-Geisser or Huynh-Feldt on request, only where a within
  factor has three or more levels; not a departure. Replaced on 11
  November 2026: Greenhouse-Geisser by default ("Sphericity correction by
  default", Departure 26).
- **Not built:** mixed designs with unequal groups, which Superpower's
  simulation refuses (`next.md`); built since, see "Mixed designs with
  unequal groups" below.


## 2026-11-01 · Bayesian planning in Labs (fixed N)

The first step of `bayes-planning.md`: a Labs tool for the Bayes factor
t-tests at a fixed sample size, `bayes_planning()`, every number from
bfpwr (`ptbf01()`, `powertbf01()`, `tbf01()`; Pawel and Held, 2025).

- **Two priors, chosen apart.** The analysis prior is the Cauchy prior
  the Bayes factor uses (scale 0.707 by default, bfpwr's); the design
  prior is the planner's belief, normal with an SD for uncertainty. The
  tool's default design prior is d = 0.5 give or take 0.15, so that a
  first look shows what uncertainty costs; an SD of 0 gives the card's
  "exactly the effect entered" (Departure 15, unchanged here).
- **No single power figure.** The three outcomes (strong evidence for an
  effect, for no effect, neither) are shown under the belief and with no
  effect, the misleading ones labelled, with the sample size for a chosen
  chance of strong evidence for an effect, the largest BF01 the study can
  give (two-sided only: a one-sided BF01 has no largest value), and the
  chances against the sample size.
- **Small samples.** Below 50 degrees of freedom the tool says that
  bfpwr's normal approximation gives a chance of strong evidence a few
  points lower than simulation (the same difference the Bayes factor
  cards carry, `test-validation-bayes-factor.R` section 4).
- **Sources.** Only bfpwr's own citation is used. The tool avoids the
  term "assurance" and does not cover sequential designs, so no new
  reference was needed; adding Schönbrodt and Wagenmakers (2018) and an
  assurance source to `refs.bib` comes with those steps.

## 2026-11-01 · Precision planning (E46)

Planning for the width of a confidence interval rather than power, as
`next.md` set out on 31 October 2026: a new design, `precision`, with a
goal of a target width (find n) or a given n (find the width).

- **Packages.** MBESS for Cohen's d between two equal groups
  (`ss.aipe.smd()`), d_z and a standardised mean (`ss.aipe.sm()`, the
  paired case on the differences), the noncentral t interval that
  `ci.smd()` and `ci.sm()` compute; presize for a correlation
  (`prec_cor()`, Fisher's z, with its corrections for Spearman's and
  Kendall's coefficients) and a proportion (`prec_prop()`). Each is cited
  from the package's own `citation()` (Kelley, 2007; Haynes et al., 2021).
- **Assurance.** For d and standardised means, an optional chance that the
  interval is no wider than the target (MBESS's `assurance`); without it
  the plan is for the expected width, which about half of studies exceed.
  The result says so in words. presize has no assurance option, so the
  correlation and proportion plan for the expected width only.
- **Proportion interval.** Wilson's by default, presize's own default;
  Agresti-Coull, Clopper-Pearson (exact) and Wald are options, Wald only
  with at least 5 expected in each outcome. There is no G\*Power
  convention to follow for precision, so nothing here is a departure.
- **Confidence level** is entered as such (0.95 by default) and stored as
  `target_test > alpha` = 1 - level, so the spec keeps one place for it.
- **Validation.** The engine's tests match each package called directly;
  `test-validation-precision.R` simulates studies at the planned n and
  checks the average width, and with assurance the share narrow enough,
  against intervals computed independently (a noncentral t inversion,
  Fisher's z and Wilson's formula). A published example for d and for a
  proportion is left as `TODO_PUBLISHED_VALUE`.

## 2026-11-01 · Simulated data sets for the remaining designs

`next.md` set the choices on 31 October 2026: simple ones, each stated in
the data set's note (`simulated_data_note()`).

- **Regression.** The R-squared tests draw independent standard normal
  predictors with equal weights within each set (the predictors already
  in the model, then those tested). Logistic and Poisson regression with
  other predictors get one column carrying their overlap with X (pwrss's
  `r.squared.predictor`) and no effect of its own on the outcome.
- **Cluster trials** follow the model each powertools formula assumes:
  site means and site effects with `multisite.cont()`'s ICCs (the effect's
  variance 4 times its ICC, the conditions coded -1/2 and +1/2); a random
  intercept on the log odds with SD `sigma_u` (`crt.parallel.bin()`); a
  log odds ratio varying between sites with SD `sigma_u`
  (`multisite.bin()`); and, for a group treatment trial's yes/no outcome,
  group proportions from a beta distribution with the ICC, under which
  `irgtt.bin()`'s design effect holds. A baseline score has the outcome's
  ICC and explains the two R-squared values the spec gives. Groups are all
  of the planned size.
- **Paired precision plans** draw the two measurements with correlation
  0.5, so that the difference has SD 1 and mean d_z.
- **Left without:** the three-way regression interaction (its data would
  need the regression weights worked out from the correlations it takes,
  which no package does), the meta-analysis, SEM, McNemar's test and the
  generic tests.

## 2026-11-01 · Sequential Bayes factor designs and assurance (Labs)

Step 4 of `bayes-planning.md` (sequential designs by powerkit's own
simulation with bfpwr, decided 31 October 2026), with the sources the plan
needed first.

- **Sources.** O'Hagan, Stevens and Campbell (2005) for assurance;
  Schönbrodt, Wagenmakers, Zehetleitner and Perugini (2017) and Schönbrodt
  and Wagenmakers (2018) for the Sequential Bayes Factor design and its
  planning by simulation. Each was checked against the full text and
  Crossref and added to `refs.bib`. The binomial Bayes factor preprint
  (Kelter and Pawel, arXiv 2502.02914) asks on its first page not to be
  cited without the authors' permission, so it is not added; the binomial
  card can cite bfpwr's own citation.
- **Method.** The 2018 paper's procedure: a first look at `n_min`, then a
  look after every `step` participants (in each group), stopping at a BF10
  threshold for an effect, a BF01 threshold for no effect (they may
  differ, as in the paper's SBF+maxN example) or at `n_max`; the true
  effect drawn from the normal design prior for each simulated study, and
  the same with no effect. The paper's outputs are reported: the chance of
  each ending, the studies at the maximum split by BF10 above 3, below 1/3
  or between, and the mean, median and 80th percentile of N at the stop.
  A maximum N is required: an open-ended design is a large maximum, with
  the share reaching it shown.
- **Computation.** The Bayes factor is bfpwr's `tbf01()` (the JZS Bayes
  factor, exact numerical integration). It depends on the data only
  through t and grows with t (|t| two-sided), so at each look the two
  thresholds are found once as values of t (`uniroot()`), and each
  simulated study's t is compared with them. The decisions are the same as
  computing `tbf01()` at every look (tested at every look, both ways, for
  each test type and direction), and a run takes about a second for 61
  looks and 2,000 studies under each truth, instead of minutes. At most
  2,000 looks.
- **Checks.** With the paper's settings the simulation reproduces its two
  sequential examples to within about a percentage point (for example
  70.4% / 1.8% / 27.8% under H1 against 70.6% / 1.6% / 27.8%); those
  values are placeholders for the maintainer in
  `test-validation-bayes-sequential.R`. A simulation written separately
  (data drawn study by study, `t.test()` at every look, the Bayes factor
  integrated over the noncentral t likelihood, not bfpwr) agrees for two
  groups one-sided with asymmetric thresholds, two groups two-sided with a
  look every 10, and paired data one-sided towards a negative effect.
- **Words.** No "power": the tool reports chances of each ending. On
  optional stopping it says only what the 2018 paper says (more looks
  raise the rate of misleading evidence a little; most of it happens at
  early looks). Where the design prior has an SD, the chance of strong
  evidence is called assurance, on the Bayes factor cards and in Labs.

## 2026-11-01 · Three method choices from the 0.27.0 round, confirmed

- **Yes/no trials, three or more conditions (E63):** the likelihood-ratio
  test stays the default, and the Wald test is offered; with two
  conditions the Wald z test stays the default. With no difference, the
  Wald chi-square test rejected 6.2% of 2,000 simulated studies at alpha
  .05 and the likelihood ratio 5.65%. The likelihood ratio is also simr's
  default for a factor, so it is not a departure.
- **Three levels, few sites (E68):** the Satterthwaite t test stays,
  though it is conservative when few sites are assigned (3.1% at alpha
  .05, against 3.65% in a simulation written without simr). The test
  causes this, not powerkit, so the validation checks that the Type I
  error is at most alpha and agrees with that simulation.
- **POMADE (several effects per study, `next.md` item 5):** its own pull
  request in the next round. It needs a new dependency, and so a rebuilt
  CI image.

## 2026-11-01 · A yes/no outcome in the two- and three-level models (E62, E68)

- **Inputs on the log-odds scale.** As for the participants-and-items
  cards (E33, E63, E67): the chance of 'yes' for a typical group (E62) or
  each condition's chance for a typical site and group (E68), and every
  effect and SD on the log-odds scale. E68's score version takes shares of
  variance (intraclass correlations); for a yes/no outcome it takes SDs
  instead, since turning a latent-scale ICC into an SD needs a formula
  with a published source, and none is in `refs.bib` yet.
- **The test:** glmer's Wald z test by default, simr's default for a
  numeric or two-condition predictor and the p-value glmer's summary
  reports, with the likelihood ratio offered, as on E33 and E67.

## 2026-11-01 · Predictors at all three levels (E62)

- **One card, not a new one.** "Predictors at every level of a
  three-level design" (`next.md` item 2) extends E62, the card for
  predictors at each level, with an optional third level, rather than
  E68, which is about conditions assigned at a level. The form asks
  whether the groups are in larger groups.
- **The model.** A site predictor Z, its effect and its interaction with
  X (the cross-level interactions researchers usually test), the sites'
  random intercepts and, optionally, X slopes: `y ~ x + w + z + x:w + x:z
  + (1 + x | site) + (1 + x | site:group)`. W's interaction with Z, and
  the W slopes across sites, are left out: they are rarely the planned
  effect and would need many more sites to estimate.
- **The design.** W is spread across each site's groups and Z across the
  sites, so the predictors are uncorrelated, as X and W are at two
  levels.

## 2026-11-01 · A predictor measured on each trial (E67)

- **On E67, as a choice of where X is measured.** A trial-level predictor
  (a stimulus duration, a trial's position) is the item-predictor model
  with X varying within items, so it is the same card with one question
  more, not a new one.
- **The design.** Each participant meets every value of X once, in an
  order rotated across participants (a Latin-square rotation), so X is
  centred within every participant, varies within every item, and is
  balanced across items when the number of participants is a multiple of
  the number of items. The items' slopes on X can then be estimated, and
  are in the model when their SD is above 0.
## 2026-11-01 · Moderated mediation decisions, and the shape of the queue

- **W on both links or the direct path (E38, PROCESS models 8, 58 and
  59):** powerkit powers the difference between the conditional indirect
  effects at two values of W the user chooses (by default the mean minus
  and plus one SD), tested by its Monte Carlo confidence interval. Models
  58 and 59 have no single index of moderated mediation (the indirect
  effect is quadratic in W), and manymome's `index_of_mome()` refuses
  model 8, so one comparison serves all three: the one reported when no
  single index exists.
- **A yes/no X or W in moderated mediation (E17, models 7 and 14):**
  built with power4mome and checked against a simulation written
  separately, for how a binary W is standardised in a model with a
  product term and for the Monte Carlo CI's coverage with a binary X. If
  they agree, it ships with the check recorded here; this replaces the
  question for power4mome's author (judgement call E4, now archived).
- **POMADE** moves into this round (0.28.0) rather than the next.
- **The queue holds only work a thread can do.** The statistician's check
  of the whole-study simulation and the published values for the eight
  cards still marked "validation in progress" move from the queue to
  "Waiting on the maintainer, not a PR" in `next.md`.

## 2026-11-01 · Moderated mediation with W on both links or the direct path (E38)

- **The effect tested:** the difference between the conditional indirect
  effects at two values of W, by default one SD below and above its mean,
  for models 8, 58 and 59 alike (decided 1 November 2026, this page,
  "Moderated mediation decisions"). For model 8 it is the index of
  moderated mediation times the distance between the two values.
- **Its test:** manymome's `cond_indirect_effects()` and
  `cond_indirect_diff()` with power4mome's Monte Carlo draws, through a
  powerkit test function in the shape power4mome's own take; the
  confidence-interval rule, as for the other moderated mediation cards
  (Departure 8).
- **One mediator:** models 8, 58 and 59 with parallel mediators are left
  for later; nobody has asked for them.
- **The fitted model for 58 and 59** leaves out power4mome's residual
  covariance of M with W, which lavaan can't estimate when W predicts M
  (`upstream-questions.md`, power4mome).

## 2026-11-01 · Moderated mediation with a yes/no X or W (E17)

- **Answered by checking, not by asking power4mome's author:** the
  separately written simulation standardises a yes/no variable by its
  population mean and SD and forms the product from the standardised
  variables; powerkit's power agrees with it (the standardisation). The
  Monte Carlo interval with a yes/no X is slightly liberal: with no
  moderation it rejected in about 6.7% of 3,000 simulated studies at
  alpha .05, against 5.3% for the separate simulation
  (`upstream-questions.md`, power4mome, question 6).
- **Released with the excess stated** (maintainer, 1 November 2026): the
  card stays "validation in progress" and the results screen says, for a
  yes/no X, that the test was found slightly liberal and the power shown
  may be a little high, until power4mome answers. The power checks agree,
  and the excess is small.
- **A yes/no W is tested as the difference between its two groups'
  conditional indirect effects**, because manymome's `index_of_mome()`
  treats a two-valued moderator as categorical; for models 7 and 14 that
  is the index times a constant, so the decision is the same.
- **A yes/no X or W must be uncorrelated with the other predictor**, as
  the card already said: `rbinary_rs()` draws it on its own.

## 2026-11-01 · Several effects per study in a meta-analysis (E61, POMADE)

- **POMADE's defaults:** the correlated and hierarchical effects (CHE)
  working model, with the average effect tested by robust variance
  estimation on J - 1 degrees of freedom, as POMADE recommends.
- **Balanced studies,** as for E61's other questions: every study the
  same size with the same number of effects, each effect's sampling
  variance that of a typical study computed as metapower computes it, so
  a researcher moving between E61's questions gives the same inputs.
  POMADE's notice that balanced assumptions can mislead is noted on the
  form's help for rho (try several values); drawing study sizes from a
  distribution is left for later.
- **Heterogeneity as SDs (tau, omega),** POMADE's own inputs, not
  I-squared, which has no single meaning with two levels of variation.

## 2026-11-01 · A score moderator and the test of heterogeneity (E61)

- **Simulated with metafor in Spower,** as the Hartung-Knapp tests are:
  no package computes a meta-regression's power, and metapower's
  `homogen_power()` disagrees with simulated Q tests
  (`upstream-questions.md`), so powerkit doesn't wait for it.
- **The moderator** is standardised across the studies and spread
  evenly (normal quantiles), a fixed design as in simr's models, so the
  slope is per SD of the moderator and the average effect is at its
  mean. The moderator's test defaults to Hartung-Knapp, as the average
  effect's does (Departure 18, sized for the moderator).
- **Heterogeneity** is Cochran's Q from the fixed-effect fit, the test
  meta-analyses report; the row in `next.md` is done.

## 2026-11-01 · A score moderator and the test of heterogeneity (E61)

- **Simulated with metafor in Spower,** as the Hartung-Knapp tests are:
  no package computes a meta-regression's power, and metapower's
  `homogen_power()` disagrees with simulated Q tests
  (`upstream-questions.md`), so powerkit doesn't wait for it.
- **The moderator** is standardised across the studies and spread
  evenly (normal quantiles), a fixed design as in simr's models, so the
  slope is per SD of the moderator and the average effect is at its
  mean. The moderator's test defaults to Hartung-Knapp, as the average
  effect's does (Departure 18, sized for the moderator).
- **Heterogeneity** is Cochran's Q from the fixed-effect fit, the test
  meta-analyses report. With the score moderator and POMADE, the
  meta-analysis row in `next.md` is done; study-level power (metameta)
  moves to the Labs row.
## 2026-11-01 · Precision for more estimates (E46)

- **Packages, as for the first estimates:** presize for a raw mean
  difference (two equal groups, equal variances), an odds ratio and an
  ICC; MBESS for a standardised regression coefficient (with assurance).
- **The odds ratio's direction:** the second group's odds over the
  first's, as powerkit's other two-group results run; presize's own is
  the other way, so the groups are passed to `prec_or()` reversed. Its
  interval defaults to presize's own default, the independence-smoothed
  logit interval, with Gart's and Woolf's offered.
- **The regression coefficient at a given n:** MBESS gives the sample
  size for a width, not the width at a size, so powerkit reports the
  narrowest width for which `ss.aipe.reg.coef()` needs no more than n,
  rather than computing a standard error itself.
- **gsl** is a new dependency (MBESS needs it for this function), with
  the system library in the CI image and the online app's build.

## 2026-11-01 · The number of items as the sample size (E33)

- **The same simulation, counted the other way:** the participants are
  fixed and the search varies the number of items; the power at a given
  number of items is the same as the power with those items and
  participants planned the usual way (tested). With each item in one
  condition the number of items is even. Attrition isn't offered here:
  the participants given are those analysed.
## 2026-11-01 · Bayes factor test of one proportion (E25)

Item 3 of `next.md`: the other Bayes factor cards, giving researchers who
analyse in JASP answers that match JASP's.

- **What JASP does.** Read from its source (jaspFrequencies,
  `R/binomialtestbayesian.R` and `inst/qml/BinomialTestBayesian.qml`): a
  Beta(a, b) prior, Beta(1, 1) by default; two-sided, p = p0 against p !=
  p0; one-sided, p = p0 against p > p0 (or < p0) with the prior truncated
  to that side. Two-sided, this is bfpwr's `binbf01(type = "point")`
  exactly. bfpwr's one-sided test (`type = "direction"`) is a different
  hypothesis: p <= p0 against p > p0.
- **Decision.** JASP's tests by default: two-sided from bfpwr's
  `pbinbf01()`, one-sided against a point null computed as bfpwr's
  two-sided Bayes factor times the ratio of the posterior to the prior
  probability of the side (which follows from the Bayes factor's
  definition, checked against that definition integrated numerically),
  summed over the outcomes 0 to n. bfpwr's directional test is an option
  (`one_sided_null` "directional"), labelled on the card. No new package.
- **Design prior.** The expected proportion exactly, or a beta design
  prior with its mean and an SD, as the t-tests' SD (Departure 15 extended:
  bfpwr's default is the analysis prior, which for p = 0.65 against 0.5
  needs 229 people where exactly 0.65 needs 161).
- **Sample size.** Power goes up and down with n, as for the exact
  binomial test: the smallest n that reaches the target, every n below the
  bisection's answer checked (`sawtooth`).
- **Not used.** Kelter and Pawel's preprint on these Bayes factors (arXiv
  2502.02914) asks not to be cited without the authors' permission, so it
  is not in `refs.bib`; bfpwr's own citation is cited.
- **Correlations next.** JASP's correlation Bayes factor (jaspRegression,
  `R/correlationbayesian.R`) calls `bstats::bcor.test()` with a stretched
  beta prior of width 1 (`inst/qml/CorrelationBayesian.qml`); bstats is on
  GitHub only and bfpwr computes a z-test Bayes factor on Fisher's z
  instead. Whether CRAN's BayesFactor matches JASP is to be checked once
  CRAN is reachable from the cloud environment.

## 2026-11-01 · Bayes factor test of a correlation (E4)

Item 3 of `next.md`, giving researchers who analyse in JASP answers that
match JASP's.

- **What JASP does.** Read from its source (jaspRegression,
  `R/correlationbayesian.R`, which calls the GitHub package bstats): a
  stretched beta prior on rho, width 1 (uniform) by default, and the exact
  Bayes factor of Ly, Marsman and Wagenmakers (2018), bstats'
  `bf10CorExact()`; one-sided, rho = 0 against one side with the prior
  truncated to it.
- **Package.** CRAN's BayesFactor `correlationBF(rscale = w)` gives the
  same two-sided Bayes factor at the same width (equal to eight digits
  against JASP's formula, and to the Bayes factor integrated from the
  exact density of r); its one-sided interval Bayes factor is within 0.1%
  of the exact one. So BayesFactor is the backend; bstats isn't on CRAN.
- **Default width.** JASP's 1, not BayesFactor's 1/3 ("medium"): JASP is
  where psychologists run this test. Recorded as Known difference 12 (162
  people against 146 for r = .3, BF10 of at least 10, 80%).
- **Power.** No package computes it. The Bayes factor depends on the data
  only through n and r, and rises with r (or |r|), so strong evidence is a
  sample correlation past a critical value, found by root-finding on
  `correlationBF()`; its chance is from SuppDists' exact distribution of r
  for bivariate normal scores (`pPearson()`, lower tail, which is the more
  accurate). No new maths beyond the root-finding; no simulation.
- **Design prior.** The expected correlation exactly, or a stretched beta
  design prior with its mean and an SD (Departure 15 extended: a design
  prior equal to the uniform analysis prior gives 76.4% at 162 people,
  where exactly r = .3 gives 80%).
- **Not built.** bfpwr's z-test Bayes factor on Fisher's z as a second
  version: it needs a normal analysis prior on z that no common tool uses
  for correlations, and researchers who analyse in R with BayesFactor get
  their answer by setting the width to 1/3.

## 2026-11-01 · Bayes factor test of two proportions (E5)

Item 3 of `next.md`, with answers matching JASP's by default.

- **What JASP does.** Read from its source (jaspFrequencies,
  `inst/qml/ContingencyTablesBayesian.qml` and
  `R/contingencytablesbayesian.R`): BayesFactor's `contingencyTableBF()`,
  with "Indep. multinomial, rows fixed" and prior concentration 1 by
  default; one-sided ("Group one > Group two"), BF10 times the share of
  10,000 posterior draws in that direction, over 0.5.
- **Package.** BayesFactor is the backend: JASP calls it, so the two-sided
  Bayes factor is the same by construction.
- **Power.** No package computes it. Power is the chance of the tables
  whose BF10 reaches the threshold, summed exactly over every possible
  table (each group's count binomial). `contingencyTableBF()` scores one
  table at a time (about 5 ms each), too slow for every table at every n
  of a sample size search, so powerkit uses its closed form for a 2 x 2
  table with rows fixed (each group's proportion Beta(a, a) under the
  alternative, one shared Beta(2a - 1, 2a - 1) under the null, as
  BayesFactor's internal `contingencyIndepMultinomial()` computes it;
  Gunel and Dickey, 1974, the reference in BayesFactor's help). It equals
  `contingencyTableBF()` to ten digits (tested on several tables and
  concentrations, and in every run's check run), and power by brute force
  with `contingencyTableBF()` on every table matches to ten digits at
  n = 30.
- **One-sided.** JASP's rule, with the posterior probability calculated
  exactly instead of estimated from draws (for a whole-number
  concentration, a beta-binomial tail sum: P(p2 > x) is a binomial lower
  tail when p2's Beta parameters are whole numbers; otherwise numerical
  integration; both tested against each other and against posterior
  draws): Known difference 13 (JASP's
  estimate varies by about 0.1%). "greater" means group 2's proportion is
  the higher, as on the z test.
- **No effect.** Both groups at group 1's proportion, as the z test's
  smallest detectable effect keeps group 1's.
- **Design prior.** Each group's expected proportion exactly, or a beta
  design prior on each with the same SD (beta-binomial counts; Departure
  15 extended: uniform design priors give 75.3% at 354 people, where
  exactly .4 and .6 give 80%).
- **Not built.** JASP's other sampling plans (Poisson, joint multinomial,
  columns fixed, hypergeometric): for two groups compared on a yes/no
  outcome the group sizes are fixed by the design, which is JASP's
  default; tables larger than 2 x 2 (the chi-square card, E6) are left
  for later.

## 2026-11-02 · SEM: the tests of close and not-close fit (E37)

Part of item 3 of `next.md`; the method was decided on 1 November 2026
(MacCallum, Browne and Sugawara, 1996).

- **Package.** semPower tests exact fit only. WebPower's `wp.sem.rmsea()`
  computes both of MacCallum and colleagues' tests (its help cites them),
  so powerkit calls it rather than writing the formula. Its noncentrality,
  (N − 1) × df × RMSEA², is semPower's, so at a null RMSEA of 0 its test
  of close fit equals semPower's test of exact fit (checked to 1e-8).
- **Choices.** The card asks which test: exact fit (the default, the test
  SEM software reports), close fit (H0: RMSEA at most 0.05, to detect
  misfit beyond it) or not-close fit (H0: RMSEA at least 0.05; a
  significant result supports close fit). The null value 0.05 is the one
  commonly used with these tests and can be changed. Exact fit stays the
  default because it is the test researchers report; the card explains
  why close and not-close fit are often more useful.
- **Validation.** No published example is transcribed yet (a placeholder
  is left for the maintainer in `test-validation-sem-model-fit.R`).

## 2026-11-02 · SEM: invariance with more groups, occasions and factors (E37)

The rest of the SEM queue item, decided on 1 November 2026 (semPower).

- **Package.** semPower's `semPower.powerMI()` (groups) and
  `semPower.powerLI()` (occasions) take any number of groups, occasions
  and factors, so powerkit passes them on (`population > n_groups`,
  `n_occasions`, `factors`, `factor_correlation`). Power at each n is
  still semPower's F0 through `semPower.postHoc()`, as before; the tests
  check it against the functions called directly with the arguments
  written out, and the restriction's df against (units − 1) × factors ×
  (items − 1).
- **What differs.** The first factor's last items differ in the last
  group or on the last occasion; every other group, occasion and factor
  is invariant. This is the smallest departure from invariance a study
  would want to detect, and the one the two-group card already used.
- **Correlations.** Across groups, the factors correlate by
  `factor_correlation`. Over occasions, a factor correlates `stability`
  with itself between any two occasions, and two factors on different
  occasions correlate by the product (the Kronecker product of the
  occasions' and the factors' correlation matrices, which is always a
  valid matrix and needs no extra inputs). A model with stabilities that
  fall with the lag between occasions isn't offered yet.
- **Group sizes.** Three or more groups are equal in size; the
  allocation ratio stays for two groups.

## 2026-11-02 · Bayes factor test of a contingency table (E6)

Part of item 2 of `next.md` (larger contingency tables), with answers
matching JASP's by default.

- **What JASP does.** Its Bayesian contingency tables call BayesFactor's
  `contingencyTableBF()` with "Indep. multinomial, rows fixed" and prior
  concentration 1 by default (jaspFrequencies'
  `ContingencyTablesBayesian.qml`, read for the two-proportion test on
  1 November). Poisson, joint multinomial and columns fixed are offered for
  any table; hypergeometric for 2 x 2 tables only, so it is not offered
  here.
- **Power.** No package computes it, and the exact sum over every table is
  out of reach beyond very small samples (a 3 x 2 table of 200 people has
  billions of tables), unlike the 2 x 2 table with fixed group sizes. So
  it is simulated: each study's table is drawn from the multinomial with
  the cell probabilities and the total n, the design the chi-square card
  assumes, scored by `contingencyTableBF()` itself (about 3 ms a table),
  with Spower running the replications. The no-association side (the same
  margins, cells their products) is simulated with the same number of
  studies.
- **Validation.** `test-validation-bayes-table.R` (chunk `bayes`) sums the
  exact power and both no-association outcomes over every table at small
  n (a 2 x 2 table of 40 with rows fixed, a 3 x 2 table of 20 with the
  joint multinomial plan) and compares the simulation with them (passed
  at 1,000 studies).
- **Not built.** A design prior on the cell probabilities, and the
  hypergeometric plan.

## 2026-11-02 · Joint power for multisite trials

Part of item 1 of `next.md` (nested designs).

- **Package.** PUMP's `pump_power()`, design `d2.1_m2fr` (people
  randomised within each group, the effect varying at random across
  groups, tested with J - 1 degrees of freedom), the model powertools'
  `multisite.cont()` assumes for the card.
- **Mapping.** powertools' ICCs are shares of the total variance with the
  condition coded -1/2 and 1/2; PUMP's are shares of the variance without
  the effect's. So `ICC.2 = icc / (1 - icc_effect)`, `omega.2 = 4
  icc_effect / icc`, and the effect size is `d / sqrt(1 - icc_effect)`,
  which gives exactly `multisite.cont()`'s noncentrality (tested). A
  baseline score divides d by `sqrt(1 - R-squared)`, as `multisite.cont()`
  does. With no variation in the group means, `ICC.2` is set just above 0
  with `omega.2` scaled to keep the effect's variance.
- **Known difference 14.** PUMP's test statistics are a shifted central t
  (as PowerUp!'s), the card's the noncentral t: about 3 points lower with
  10 groups, under 1 point from 20. Recorded, shown with the joint power
  and tested; PUMP is the only package that gives joint power for these
  designs.
- **Fixed alongside.** A cluster-randomised trial with a baseline score was
  passed to PUMP without it, so its joint power ignored the baseline; it
  is now refused in plain words until PUMP's covariate model is matched to
  powertools' design effect. Group sizes given with an SD of 0 (the form's
  default) were refused as unequal; they are accepted now.
- **Still open in item 1.** Dyadic designs have joint power for several
  actor and partner effects on their own card (E44); a whole-study
  simulation that mixes designs with nested or dyadic data, three or more
  groups and three or more occasions are not built.

## 2026-11-02 · Bayes factor one-way ANOVA (E18)

Part of item 2 of `next.md`, with answers matching JASP's by default.

- **What JASP does.** Read from its source (jaspAnova,
  `inst/qml/common/bayesian/AdditionalOptions.qml`): the Bayesian ANOVA
  calls BayesFactor with "r scale fixed effects" 0.5 by default, which is
  also BayesFactor's own default (`rscaleFixed = "medium"`, 1/2).
- **Package.** BayesFactor is the backend, as JASP's is. For a balanced
  one-way design the Bayes factor depends on the data only through F, the
  group size and the number of groups, and `oneWayAOV.Fstat()` computes it
  from them; it equals `anovaBF()` on the data (tested to eight digits, and
  in every run's check run).
- **Power.** No package computes it. BF10 rises with F, so power is the
  chance that F passes the F at which BF10 reaches the threshold (found by
  root-finding), from the noncentral F with noncentrality f^2 n, the
  distribution pwr and G\*Power use for the F test. Exact, with no random
  numbers; checked against `anovaBF()` on simulated data
  (`test-validation-bayes-anova.R`, chunk `bayes`), for power and for the
  two outcomes with no effect.
- **Not built.** Unequal groups (no F-only form of the Bayes factor), a
  design prior on the means, and Bayes factor versions of the factorial
  and repeated-measures ANOVAs: left for later.

## 2026-11-01 · The critical effect size (t-tests and correlation)

- **Shown, as an observed value** (maintainer, 1 November 2026, with
  Perugini et al., 2025, and Lakens, 2022, added to `refs.bib`): the
  smallest observed effect that would be significant at the n analysed,
  on the results screen and in the methods paragraph, worded as what the
  data can show rather than an assumed population effect.
- **Scope:** the one-sample, paired and two-group t-tests (Student's) and
  Pearson's correlation, the designs Perugini et al.'s Table 1 covers and
  pwr computes. Welch's t is left out: its critical d depends on the
  sample variances (Perugini et al., p. 5), so it has no single value
  before the data are in.
- **The closed form, not a package:** criticalESvalue, the authors'
  package, is on GitHub only, so the engine uses Table 1's formulas with
  `stats::qt()`, checked against simulated studies (each study
  significant exactly when its observed effect is beyond the critical
  value).
- **One worked example to check before transcribing:** for 42 and 15
  participants, t(55), the article reports a critical d of 0.62, where
  Table 1's formula for Student's t gives 0.603; its other examples (r =
  .44 at n = 20, d = 0.75 with 15 per group, r = .03 at N = 5,000) match.

## 2026-11-01 · Technical details for the remaining designs

- **Read from the package where it reports them:** semPower's
  `semPower.postHoc()` returns the chi-square test's df, critical value
  and noncentrality, so SEM shows them; they reproduce its power.
- **The correlation from a published closed form:** pwr's `pwr.r.test()`
  computes the t test's critical t and critical r but doesn't return
  them; Perugini et al.'s (2025) formula gives the same values, so they
  are shown, with no noncentrality (pwr's power comes from Fisher's z).
- **Not rebuilt where a package hides them:** powertools computes df,
  noncentrality and the critical value internally; rewriting its formulas
  in the engine would duplicate a package's maths, so the question goes to
  its authors instead. TOSTER returns none. A Bayes factor design has no
  critical value in this sense, and says so.
## 2026-11-01 · Mixed designs with unequal groups (E8, E55)

**Decided (maintainer, 1 November 2026):** simulate with Spower and afex,
for every mixed design, rather than an exact formula for the 2 x 2 case
only.

- **Why simulation:** Superpower's `ANOVA_exact()`, `ANOVA_exact2()` and
  `ANOVA_power()` all stop for unequal groups when a factor is within
  participants (`conventions.md`, "Superpower and unequal group sizes").
  A closed form exists only for some effects of the 2 x 2 design (below),
  and none covers the within factor or larger designs.
- **How:** `options > group_ratio` gives each group's relative size; the
  total n is split in that ratio and must give whole groups. Spower runs
  powerkit's experiment `p_mixed_anova()`: every group's scores drawn at
  its own size from `ANOVA_design()`'s means and covariances, and the
  effect's p-value from `afex::aov_car()` with Type III sums of squares
  and the sphericity correction asked for, the analysis Superpower runs on
  its own simulated data. The exact method and the smallest detectable
  effect are refused with a plain message; the form hides the method when
  the groups are unequal.
- **Validation** (`test-validation-anova-mixed-unequal.R`, chunk
  `anova_mixed_unequal`): in a 2 x 2 mixed design the between factor's
  and the interaction's F tests are two-sample t-tests (on each person's
  mean, and on each person's difference), so pwr's `pwr.t2n.test()` gives
  their power with unequal groups exactly; at a 1 : 1 ratio the same
  simulation is checked against `ANOVA_exact()` for a 2 x 3 design; and
  the Type I error is checked with unequal groups for the interaction
  (3 x 3) and the between factor (2 x 2).
- **Not a departure:** G\*Power's repeated-measures analysis takes equal
  groups only, so there is no convention to differ from.


## 2026-11-02 · Negative binomial regression (E28's model choice)

- **What:** the count card offers negative binomial regression beside
  Poisson regression, for counts that vary more between people than a
  Poisson distribution allows. Spower simulates it with an experiment of
  powerkit's own, `p_negative_binomial()`: the predictor (a score or a
  yes/no group), any other predictor, then each count with the
  overdispersion k given, fitted by MASS's `glm.nb()` and tested by the
  Wald z test of the predictor. Goals: power and sample size.
- **Why:** overdispersed counts (visits, symptoms, errors) are common in
  psychology, and planning them with Poisson regression's formula
  overstates power. No package powerkit uses has a power function for
  negative binomial regression with a score predictor: MKpower's
  `power.nb.test()` covers two groups only and brings many dependencies;
  MASS is already one of powerkit's. Simulation covers a score and a
  group alike.
- **Inputs:** those of Poisson regression and the overdispersion k
  (variance mu + k mu^2), which the form explains how to estimate from
  earlier data; `conventions.md`, "Not departures, but worth stating".
- **Validation** (`test-validation-negative-binomial.R`, chunk
  `negative_binomial`): agreement with counts drawn as a gamma-Poisson
  mixture and fitted separately; with almost no overdispersion, Poisson
  regression's power by pwrss's formula (within 0.02); the rejection rate
  with no effect. A published worked example is a placeholder for the
  maintainer.

## 2026-11-02 · The aligned rank transform ANOVA (E7, E21 and E22's test version)

- **What:** the two-factor between-participants cards (2 x 2 with equal
  or unequal cells, and larger designs) offer the aligned rank transform
  ANOVA as a test version, simulated by Spower with an experiment of
  powerkit's own, `p_art()`: each cell's scores in the chosen shape
  (normal, skewed or heavy-tailed), with the cell means, SDs and sizes
  entered, then ARTool's `art()` and `artlm()` and car's
  `Anova(type = 3)` for the effect tested. Goals: power and sample size.
- **Why:** the aligned rank transform (Wobbrock, Findlater, Gergle and
  Higgins, 2011, cited by ARTool's `citation()`) is the rank-based test
  researchers use for interactions in factorial designs, which the
  Kruskal-Wallis test cannot test. ARTool is its reference
  implementation on CRAN. No package has a power formula for it, so it is
  simulated like the other rank tests. Reading the one effect through
  `artlm()` takes about a third of the time of the full `anova()` table
  and gives the same p-value.
- **Scope:** between-participants factors only. Designs with a
  within-participants factor need correlated scores of a chosen shape;
  they are left for a later step (`next.md`).
- **Validation** (`test-validation-art.R`, chunk `aligned_rank`): the
  procedure written out from its published definition (subtract the cell
  means, add back the estimated effect, rank, and read that effect's F
  test in the full factorial ANOVA of the ranks) matches ARTool's
  p-values on balanced data, and powerkit's power agrees with a plain loop
  of it; the interaction's rejection rate stays near alpha with skewed
  scores and both main effects present. A published worked example is a
  placeholder for the maintainer.

## 2026-11-02 · The Brunner-Munzel test (E2's test version)

- **What:** the two-group card's test version offers the Brunner-Munzel
  test, simulated by Spower with an experiment of powerkit's own,
  `p_brunner_munzel()`, which draws both groups in the chosen shape
  (normal, skewed or heavy-tailed) and calls brunnermunzel's
  `brunnermunzel.test()`. Goals: power and sample size, as for the
  other rank tests.
- **Why:** the Mann-Whitney test assumes the groups differ only in level;
  when their spreads differ too its Type I error rate drifts from alpha,
  most with unequal groups. The Brunner-Munzel test tests the same
  quantity (the chance a score in one group exceeds one in the other)
  without that assumption. No package has a power formula for it, so it
  is simulated, like the other rank tests. brunnermunzel is on CRAN and
  needs no other package.
- **Inputs:** Cohen's d over the average of the two variances, the SD
  ratio (default 1) and the shape; `conventions.md`, "Not departures, but
  worth stating".
- **Validation** (`test-validation-brunner-munzel.R`, chunk `rank`): the
  statistic written out from its published definition matches the
  package's p-values; Spower's power agrees with a plain loop of the same
  experiment; with no effect the rejection rate stays near alpha with
  unequal spreads and group sizes. A published worked example is a
  placeholder for the maintainer.

## 2026-11-02 · Time to event: the log-rank test and Cox regression (E43)

- **What:** E43 now runs, as design `survival` with two templates. Two
  groups compared on how soon an event happens (`log_rank`): Hmisc's
  `cpower()`. A measured score's hazard ratio in a Cox regression
  (`cox_predictor`): powerSurvEpi's `powerEpiCont.default()`. Goals:
  power and sample size; the smallest detectable effect is not offered
  (neither package solves for it).
- **Why these packages:** both are closed forms from published sources,
  named in their help: `cpower()` uses Schoenfeld's expected events and
  George and Desu's variance; `powerEpiCont.default()` is Hsieh and
  Lavori's (2000) formula for a Cox model with other predictors (through
  the R-squared of the score on them). powerSurvEpi's `ssizeCT()` for two
  groups needs the survival curves, more than researchers planning a
  psychology study usually know; `cpower()` takes each group's proportion
  with the event by one time, the recruitment period and the shortest
  follow-up, which they can estimate from earlier studies.
- **Inputs and conventions:** both two-sided. `cpower()` assumes
  exponential times, so the two proportions fix one hazard ratio, which
  the results screen shows. `powerEpiCont.default()` takes the hazard
  ratio per SD, so the score's variance is 1. Unequal groups for the
  log-rank test through `options > allocation_ratio`. Recorded in
  `conventions.md`, "Not departures, but worth stating".
- **Validation** (`test-validation-survival.R`, chunk `survival`): the
  formulas against log-rank tests (`survival::survdiff()`) and Cox models
  (`survival::coxph()`) simulated separately from the model each formula
  assumes, with recruitment and censoring, within 0.02: both are
  large-sample approximations, so they are not expected to agree to the
  Monte Carlo error alone. Equal and 2 : 1 groups, with and without other
  predictors. The rejection rate with no effect is checked too. Published
  worked examples are placeholders for the maintainer.

## 2026-11-02 · Reliability and agreement: the ICC, Cronbach's alpha and kappa (E69)

- **What:** a new card, E69, reached from the aim screen ("Show that a
  measure is reliable, or that raters agree"), as design `reliability`
  with three templates: `icc` (ICC.Sample.Size's `calculateIccPower()`),
  `cronbach_alpha` (Bonett and Wright's test, statpsych's
  `size.test.cronbach()`) and `kappa` (kappaSize's `PowerBinary()` to
  `Power5Cats()`). Goals: power and sample size.
- **Why these:** each is a published closed form in a package, and each
  tests the value against a null value the researcher names (an ICC above
  0.6, an alpha above 0.7), the usual planning question; testing against
  zero is rarely of interest. Where a package gives only a sample size
  (statpsych, kappaSize), power at a given n is obtained without new
  statistics: for alpha the published formula solved for power (checked
  against statpsych's sample size in every combination tested), for
  kappa by root-finding on kappaSize's own `power` argument.
- **Not yet:** McDonald's omega (no package or published sample-size
  formula found for a test of omega), Krippendorff's alpha (later), and
  two-way ICCs (ICC.Sample.Size and statpsych cover the one-way model).
  The precision card (E46) already plans an ICC's confidence interval.
- **Validation** (`test-validation-reliability.R`, chunk
  `reliability`): each formula against studies simulated without the
  packages and tested by the test the formula approximates: the exact F
  test of a one-way random-effects ANOVA for the ICC, the test of
  ln(1 - alpha) for parallel items, and Donner and Eliasziw's
  goodness-of-fit test of two raters' agreement patterns for kappa
  (prevalence estimated, 1 df), within 0.03 beyond the Monte Carlo
  error. Published worked examples are placeholders.

## 2026-11-02 · One regression coefficient: robust standard errors and quantile regression (E24)

- **What:** a third multiple regression template, `single_coefficient`,
  on the E24 card ("Whether one predictor's coefficient differs from 0,
  controlling for the others"). The effect is the predictor's partial
  R-squared with the number of predictors, as G*Power's single
  regression coefficient test asks. The usual test is pwrss's
  `power.f.regression(k.tested = 1)`, the square of the t test, so it
  equals the R-squared increase of one predictor exactly.
- **Test versions, simulated with Spower** (powerkit's experiment
  `p_coefficient()`): least squares with HC3 or HC4 standard errors
  (car's `linearHypothesis(white.adjust = )`, which uses car's
  `hccm()`), and quantile regression (quantreg's `rq()`, tested by
  `summary.rq(se = "nid")`, the standard error that allows the spread to
  change with the predictor and gives a p-value; quantreg's default for
  small samples, rank inversion, gives intervals only). No package powerkit
  uses has a power function for these tests.
- **Data model:** the tested predictor and the others are independent
  standard normal scores (only the part of the predictor the others don't
  share affects its test, which the partial R-squared describes); the
  slope is sqrt(partial R² / (1 − partial R²)) error SDs; the error
  variance is exp(g x − g²/2), averaging 1, with g = log(variance ratio)
  / 2, where the variance ratio compares 1 SD above the predictor's mean
  with 1 SD below; errors are normal, skewed (standardised chi-square, 10
  df) or heavy-tailed (t, 3 df), the shapes the rank tests use. For
  quantile regression the error's quantile is moved to 0, so the
  outcome's quantile rises by the slope.
- **Default:** the usual t test stays the default, as in G*Power, with
  robust standard errors one choice away. Whether HC3 should become the
  default for every regression coefficient is a method question for the
  maintainer; not changed here.
- **Two-sided only**, as the card's other tests.
- **Validation** (`test-validation-robust-regression.R`, chunk
  `robust_regression`): HC3 and HC4 against the usual test's formula when
  errors are normal with a constant spread (within 0.02 beyond the
  Monte Carlo error), quantile regression against a simulation that draws
  the outcome from its quantile function and calls `rq()` directly, and
  the Type I error with a changing spread. A published example is a
  placeholder.
- **Open question for the maintainer:** quantreg's "nid" test rejects
  too often when errors are skewed and their spread changes: 9.4% at
  alpha 0.05 (n = 150, three predictors, variance ratio 4), while
  `se = "ker"` gave 0.7%. Power for quantile regression is then
  optimistic. The card says so, and a validation test records the size.
  Alternatives are the bootstrap (`se = "boot"`, much slower) or rank
  inversion (intervals only); a statistician's view is wanted.

## 2026-11-04 · Multinomial logistic regression (E70)

- **What:** a new card and template, `logistic_regression / multinomial`,
  for an outcome in three or more unordered categories predicted by one
  score or yes/no group, other predictors entering through the predictor's
  R-squared with them (as on the logistic and Poisson cards). Spower
  simulates powerkit's experiment `p_multinomial()`, which fits nnet's
  `multinom()`. Goals: power and sample size.
- **Why:** `next.md` item 6 (decided 1 November 2026: by simulation with
  Spower). Multinomial logistic regression is how psychologists analyse a
  choice among several options or a category membership predicted by a
  score, and the design finder had no card for it (the guided route sent
  a categorical outcome with a score predictor to the safety net). No
  package powerkit uses has a power function for it and G\*Power has no
  such test; nnet ships with R as a recommended package, so the only new
  import adds no installation.
- **Inputs:** the share in each category at the starting point (X's mean,
  or X's first group) and the effect as the shares at a second point (one
  SD higher, or X's second group) or as each category's odds ratio against
  the first, the form papers report (SPSS's Exp(B)). Both fix the model
  exactly: intercept_k = log(p_k / p_1) at the start, slope_k = log of the
  odds ratio.
- **Tests:** the likelihood-ratio test of the predictor (K − 1 df) by
  default, the omnibus test researchers report for a predictor; the Wald z
  test of one category against the first as an option, for a hypothesis
  about one category. Two-sided only, since the omnibus test has no
  direction.
- **Empty categories:** a simulated study with nobody in some category
  can't be fitted and counts as not significant. The minimum n is ten per
  coefficient (2(K − 1)).
- **Validation** (`test-validation-multinomial.R`, chunk `multinomial`):
  with a yes/no predictor the likelihood-ratio test is exactly the G test
  of the 2 x K table, which an independent simulation computes from
  `rmultinom()` counts; with a score, an independent simulation draws the
  categories by the Gumbel-maximum rule and fits the same model as a
  Poisson log-linear model in `glm()`; pwr's chi-square formula within
  0.02; Type I error. A published worked example is a placeholder for the
  maintainer.

## 2026-11-04 · Zero-inflated count regression (E28's model choice)

- **What:** the count card offers zero-inflated Poisson and negative
  binomial regression beside Poisson and negative binomial regression.
  Spower simulates powerkit's experiment `p_zero_inflated()`, which fits
  pscl's `zeroinfl()`. Goals: power and sample size.
- **Why:** `next.md` item 6 (decided 1 November 2026: by simulation with
  Spower). Counts in psychology often include people who could not have
  had an event (non-drinkers when counting drinks, people without a
  symptom), and planning them with a model that ignores the extra zeros
  misstates power. pscl (CRAN, GPL-2, depending only on MASS and base R)
  is the reference implementation of these models in R; no package
  powerkit uses has a power function for them.
- **Inputs:** those of the Poisson or negative binomial model, which now
  describe the count part, plus the share of extra zeros at the starting
  point and the predictor's odds ratio for being an extra zero (1 by
  default). The analysis model has the predictor in both parts, pscl's
  default for one formula, whatever the true effect on the zeros.
- **Tests:** the Wald z test of the predictor in the count part (the
  default, the rate ratio the card asks for first) or the zero part, or
  the likelihood-ratio test of both parts (2 df, two-sided).
- **Failed fits:** a simulated study with no zeros or no counts above 0,
  or whose fit fails, counts as not significant. The minimum n is 30.
- **Validation** (`test-validation-zero-inflated.R`, chunk
  `zero_inflated`): an independent simulation draws the counts as a
  mixture (with a gamma frailty for negative binomial counts) and
  maximises the zero-inflated likelihood written out with `optim()`; each
  part's test keeps its Type I error when the predictor changes only the
  other part. A published worked example is a placeholder for the
  maintainer.
- **Not covered:** hurdle models (pscl's `hurdle()`), in which every zero
  comes from the binary part; a candidate for a later step if researchers
  ask for it.
- **The zero part's Wald test (decided 4 November 2026: keep it):** with
  negative binomial counts the Wald test of the predictor in the zero part, which `summary()` of
  `zeroinfl()` reports, is conservative: 3.9% of 10,000 studies with no
  zero effect rejected at alpha 0.05 (n = 400, base rate 2, 30% extra
  zeros, k = 0.5), against 5.6% for the likelihood-ratio test of the same
  coefficient (3,000 studies); with Poisson counts the Wald test holds its
  level. powerkit computes power for the Wald test researchers will
  report, so that power is conservative; the input screen says so, and a
  validation test records the size. The maintainer kept the Wald test,
  because it is the test researchers report from `summary()`; the
  likelihood-ratio test of the zero part remains a possible option.

## 2026-11-04 · The aligned rank transform with a within-participants factor (E8, E55 and E20)

- **What:** the 2 x 2 mixed (E8), larger mixed (E55) and two-factor
  within-participants (E20) cards offer the aligned rank transform ANOVA
  as a test version, simulated by Spower with powerkit's experiment
  `p_art_within()`. Goals: power and sample size.
- **Why:** `next.md` item 5, Ready for this part since 31 October 2026.
  Researchers use the aligned rank transform for factorial designs with
  repeated measures as well as between-participants ones (ARTool's help
  shows a split-plot example), and the between-participants version left
  group-by-time designs without one.
- **Data model:** correlated scores of a chosen shape, as Friedman's test
  draws them (the queue item's wording): each score the cell's mean plus
  its SD times (sqrt(r) times the person's own level plus sqrt(1 - r)
  times a deviation of the chosen shape). So one correlation holds between
  any two of a person's scores, one per group in the 2 x 2 mixed design;
  the spec checks refuse different correlations per pair and a
  correlation below 0, and a sphericity correction (which has nothing to
  correct).
- **Analysis:** ARTool's documented model for repeated measures is a random
  intercept per person; with equal groups powerkit fits its error-term
  equivalent (`Error(id)`), which gives identical p-values in a balanced
  design and is several times faster; with unequal groups, the random
  intercept model with car's Type III Kenward-Roger F tests, because
  `aov()`'s sequential sums of squares would differ from Type III for the
  within factor's main effect.
- **Validation** (`test-validation-art-within.R`, chunk
  `aligned_rank_within`): the procedure written out from its published
  definition with an error term matches ARTool's p-values; powerkit agrees
  with a plain loop of it for a 2 x 2 and a 2 x 3 mixed design and two
  within-participants factors; the interaction's rejection rate stays near
  alpha with skewed scores and both main effects present. A published
  example is a placeholder for the maintainer.

## 2026-11-04 · Decisions for the rest of the queue (`next.md` items 2 to 6)

Recommendations made with the 0.31.0 work and accepted by the maintainer.

- **Item 2, the Bayes factor of an effect in factorial and repeated
  measures ANOVAs:** JASP's inclusion Bayes factor across all models, with
  uniform model priors and the principle of marginality, as its Bayesian
  ANOVA's Effects table gives it (jaspAnova's
  `inst/qml/common/bayesian/DefaultOptions.qml`: `effectsType` "allModels",
  checked by default; `AdditionalOptions.qml`: `modelPrior` "uniform", r
  scale 0.5 for fixed and 1 for random effects), by default; the
  comparison across matched models as an option. Between-participants
  designs (about 0.1 s per simulated study with BayesFactor) run in the
  app; repeated measures (about 0.8 s) take the preview and R script route.
- **Item 3, three or more occasions:** growth curves first, by longpower's
  closed form (CRAN 1.0.27), checked against a simr simulation; then the
  random-intercept cross-lagged panel model with powRICLPM (CRAN 0.2.1).
  Experience sampling waits: PowerAnalysisIL is not on CRAN.
- **Item 4, designs that need a custom simulation:** one PR per design,
  starting with a moderator with three or more groups (E30) and moderation
  with a yes/no outcome (E32); then interrupted time series (E42).
- **Item 5, the rest of the non-parametric comparisons:** PERMANOVA by
  simulation with vegan's `adonis2()` (CRAN 2.7-6). Quade's non-parametric
  ANCOVA is not covered: no package implements it, and base R's
  `quade.test()` is a different test (Quade's test for unreplicated
  blocks).
- **Item 6, psychometric models:** IRT and DIF with irtpwr (CRAN 1.0.3)
  first; Krippendorff's alpha and two-way ICCs once a package with a
  sample-size or power method is found; EFA, latent profiles and signal
  detection each scoped in its own PR.

## 2026-11-04 · PERMANOVA (E59's test version)

- **What:** the MANOVA card offers PERMANOVA (permutational MANOVA) as a
  test version, for one or two factors, simulated by Spower with
  powerkit's experiment `p_permanova()` around vegan's `adonis2()`. Goals:
  power and sample size. This finishes `next.md` item 5 (decided 4
  November 2026, this page).
- **Why:** PERMANOVA is the distance-based alternative researchers use when
  several outcomes are not multivariate normal; no package powerkit uses
  has a power function for it, and vegan is its reference implementation
  (CRAN 2.7-6, GPL-2; it brings permute, the only new dependency besides
  itself, and needs a Fortran compiler to build from source).
- **Distance:** Euclidean distances between the outcomes standardised in
  each data set, not vegan's default Bray-Curtis, which is for ecological
  abundance data and needs values of 0 or more (`conventions.md`).
  Permutations: vegan's default 999.
- **Data:** normal scores as for MANOVA; scores of another shape as each
  person's common level plus a deviation of that shape, so the correlation
  must be at least 0.
- **Validation** (`test-validation-permanova.R`, chunk `permanova`): the
  pseudo-F written out from its definition equals `adonis2()`'s F; powerkit
  agrees with a separate permutation test of that pseudo-F, without vegan;
  Type I error with skewed scores. A published example is a placeholder.

## 2026-11-04 · Moderation of a yes/no outcome (E32)

- **What:** E32 calculates moderation of a yes/no outcome: a new template,
  `logistic_regression / interaction`, simulated by Spower with powerkit's
  experiment `p_logistic_interaction()` around `glm(family = binomial())`.
  Goals: power and sample size. A count or categorical outcome, and
  mediation with an outcome that isn't a score, stay on the card as
  designs with no ready-made tool.
- **Why:** `next.md` item 4 (decided 4 November 2026: one PR per design,
  starting with E30 and E32). Moderation of a yes/no outcome is the most
  common of E32's designs; no package powerkit uses has its power, and
  G\*Power's logistic regression has no product term.
- **Data model:** X and W scores (standard normal, correlated as given) or
  yes/no groups (coded 0 and 1, drawn on their own); the outcome logistic
  in X, W and X x W with the base proportion and three odds ratios.
- **Test:** the Wald z test of the product's coefficient, the test
  `summary()` of a logistic regression reports; one-sided on request.
- **Validation** (`test-validation-logistic-interaction.R`, chunk
  `logistic_interaction`): the large-sample power of the Wald test from
  the model's expected Fisher information (within 0.02); a separately
  written simulation; Type I error with both main effects present. A
  published example is a placeholder.

## 2026-11-05 · Moderation by a factor with three or more groups (E30)

- **What:** E30 calculates: a new template, `regression_interaction /
  group_moderator`, simulated by Spower with powerkit's experiment
  `p_group_moderator()` around `lm()`. Goals: power and sample size.
- **Why:** `next.md` item 4 (decided 4 November 2026: E30 and E32 first).
  Comparing a relationship across three or more groups (age groups,
  conditions, sites) is common, and the design finder's moderation route
  sent it to a custom simulation.
- **Inputs:** the correlation of X and Y in each group, the effect size
  researchers usually have for each group, and optionally the groups'
  means; equal or unequal groups (`options > group_ratio`).
- **Data model and test:** in each group X standard normal and Y = m_g +
  r_g X + sqrt(1 - r_g^2) e; the F test of the X x group terms (k - 1 df),
  comparing `lm(y ~ x * a)` with `lm(y ~ x + a)`. When the correlations
  differ, so do the groups' residual variances, which the F test assumes
  equal; the simulation reports the power of the test as researchers run
  it.
- **Validation** (`test-validation-group-moderator.R`, chunk
  `group_moderator`): pwr's F test formula with f^2 from the population
  (within 0.02), a separately written simulation, and Type I error when the
  groups differ only in their means.

## 2026-11-05 · Growth curves (E35)

- **What:** E35 calculates growth curves: a new template, `mixed_model /
  growth_curve`, by longpower's `diggle.linear.power()` (Diggle, Heagerty,
  Liang and Zeger, 2002). Goals: power and sample size. Cross-lagged panels
  and experience sampling stay on the card as designs not calculated yet.
- **Why:** `next.md` item 3 (decided 4 November 2026: growth curves first,
  longpower's closed form checked against a simulation).
- **Which formula:** longpower offers several. Diggle and colleagues'
  textbook formula fits the model researchers usually fit, with its own
  starting level for each group, for equal groups and complete data.
  `edland.linear.power()` adds attrition and unequal allocation but cites
  work "in process"; Hu, Mackey and Thomas (2021,
  `hu.mackey.thomas.linear.power()`) adds them in a published method that
  assumes both groups start at the same level, as in a randomised trial.
  Diggle's first; Hu, Mackey and Thomas's is the candidate for attrition
  and unequal groups.
- **A package fault worked around:** `diggle.linear.power()` given n finds
  the power by root-finding that fails for small groups and returns about 0
  for large ones; powerkit solves the package's sample size for the power
  instead (`upstream-questions.md`, longpower).
- **Validation** (`test-validation-growth.R`, chunk `growth`): lme4 fits to
  simulated studies, the group x time coefficient tested by its Wald z test
  (within 0.03, since the formula takes the covariance as known); Diggle and
  colleagues' published table is a placeholder for the maintainer.

## 2026-11-05 · Differential item functioning in a 2PL IRT model (E71)

- **What:** a new card, E71, and template, `irt / dif`: whether some items
  of a test with yes/no or right/wrong answers work differently in two
  groups, by irtpwr's analytical method (`irtpwr()`, Zimmer and Debelak,
  2023, the package's citation()) with its `"DIF2PL"` preset. Goals: power
  and sample size. Reached from Q1 ("That a test's items work the same way
  in two groups") and the latent-variables family in "I know my analysis".
- **Why:** `next.md` item 5 (decided 4 November 2026: IRT and DIF with
  irtpwr first). Of the IRT designs, DIF between two groups (for example
  two language versions of a test) is the one psychologists most often
  plan for; irtpwr's other presets (1PL against 2PL, a partial credit
  model against the generalised one) can follow if researchers ask.
- **Inputs:** each item's discrimination a and difficulty b, as calibrations
  report them (irtpwr's intercept is d = -a b); the DIF items, each one's
  change in difficulty and, optionally, in discrimination; the statistic
  (likelihood ratio by default, or Wald, score or gradient). Two groups of
  equal size with standard normal abilities and the other items as
  anchors, as the preset assumes; the spec checks require an anchor item
  and an even n.
- **Which parameters are tested (judgement call B19, decided 5 November
  2026: both, explained to users):** both of each DIF item's parameters by default (2 df per item),
  the omnibus test in mirt's `DIF()` help; irtpwr's preset tests only the
  parameters that differ, offered as `target_test > free_parameters =
  "differing"`. Departure 20 records the difference (53.6% against 64.1%
  in the example at 600 people).
- **Package faults worked around:** the preset stops when one parameter
  differs (`upstream-questions.md`, irtpwr), and it builds its hypothesis
  from the differences only; powerkit passes the preset with its `res()`
  and `unres()` replaced through `setup.hypothesis(type = <list>)`, the
  package's documented way to give a custom preset, and checks that it
  gives the package's own power where both run.
- **Validation** (`test-validation-irt.R`, chunk `irt`): mirt's
  `multipleGroup()` fitted to simulated studies with every item equal and
  with the DIF item's parameters free, compared by their likelihood ratio,
  for a change in difficulty and in discrimination and both choices of
  parameters (within 0.04 plus the simulation's error, since irtpwr's
  method is large-sample), and the Type I error with no DIF. The method
  paper's example is a placeholder for the maintainer.

## 2026-11-05 · Whole-study simulation: non-randomised groups

- **What:** in the whole-study simulation, X as two groups may correlate
  with the moderator W and the first measurement B, as for groups people
  aren't randomised to (gender with a personality score, for example).
  Before, the correlation had to be 0. The input screen asks for it, 0 if
  people are randomised to the groups.
- **Why:** `next.md` item 1 (decided 31 October 2026: extend the
  whole-study simulation one design at a time); the first design its row
  listed as not yet covered.
- **How:** power4mome draws a two-group X on its own (`rbinary_rs()`), so
  it can't be given a covariance with W. W is regressed on X in the
  population, and B on X and W, with the standardised coefficients that
  give the correlations entered; W is normal within each group, with the
  groups' means apart. The analyses' own models are unchanged.
- **Moments:** a product of a two-group X with W doesn't have the moments
  of a product of jointly normal variables (for equal groups its variance
  is 1 - r^2, not 1 + r^2), which power4mome's standardisation and
  powerkit's `implied_r_squared()` assume. Each residual variance is
  computed from the exact moments (`whole_study_moments()`, the polynomial
  method of Departure 19 generalised to the whole-study model), supplied
  explicitly, and power4mome's standardisation is switched off. Randomised
  groups keep the existing path, so their results don't change.
- **Validation** (`test-validation-whole-study-groups.R`, chunk
  `whole_study`): a simulation written separately (Y's residual SD found
  numerically from a million draws, each analysis fitted by `lm()`), for
  equal and unequal groups and with a first measurement; each analysis's
  power and the joint power agree within Monte Carlo error. A question for
  the statistician (`whole-study-method.md`, question 8): whether a
  correlation is the right input for a group, or the groups' standardised
  difference.

## 2026-11-05 · The About tab is built on first opening, for a faster first visit

- **What:** the About tab's content (the capability table above all) is
  built the first time a visitor opens it and kept for the rest of that R
  process, instead of when the app starts.
- **Why:** visitors reported that the site often sat on "loading" until
  they refreshed. Posit Connect Cloud starts a new R process for a visit
  after a quiet spell, so that first visit waits for the whole app start;
  a refresh reaches the process that is by then running. Of the 3.1
  seconds the app spent before it could answer, building the About tab
  took 1.9 (the capability table, added on 5 November 2026, 1.7 of them);
  the app now starts in 0.5. The time Connect Cloud takes to start a
  process and load R is outside the app.
- **Trade-off:** the About tab's first opening in a new process takes
  about 2 seconds; later openings are instant. Search engines read the
  static guide (`www/guide.html`), not the About tab.
## 2026-11-05 · Dyadic data: a pair-level moderator of the actor effects (E44)

- **What:** the actor-partner card (E44) takes an optional pair-level
  moderator W (one value per pair, such as relationship length) that
  predicts each member's outcome and moderates each member's actor effect.
  The moderation can be tested alone or jointly with the actor effects,
  counted in the same simulated studies.
- **Why:** `next.md` item 1 (decided 31 October 2026: extend joint power
  one design at a time). For independent people the whole-study
  simulation covers a comparison, a moderation and a mediation on the
  same data; for pairs the joint claim so far was the actor and partner
  effects together. Whether the actor effect depends on something about
  the pair is the moderation dyadic studies most often add, and power4mome
  fits it with no new engine.
- **Model:** Y1 ~ X1 + X2 + W + X1:W and Y2 ~ X2 + X1 + W + X2:W, W
  correlated r_xw with each member's X; for indistinguishable members W's
  path and the moderation are constrained equal across members, as the
  actor and partner paths already are. W moderating the partner effects
  is not offered yet.
- **Moments:** the two products correlate (r_x + r_xw^2 for jointly normal
  variables), so each Y's residual variance is computed from the exact
  moments and supplied explicitly, with power4mome's standardisation off
  (as for PROCESS models 58 and 59, Departure 19).
- **Validation** (`test-validation-apim-moderation.R`, chunk `dyadic`): a
  simulation written separately (the data drawn with MASS, the products
  formed by hand, each Y's residual variance found numerically from a
  million draws, lavaan fitted directly) for the moderation alone, with
  the actor effect, and both members' moderations; Type I error with no
  moderation. lavaan's Wald z test of the moderation is liberal with few
  pairs: with no moderation it rejected 7.2% of 4,000 studies at 60 pairs,
  5.1% at 200 and 800 (the independent simulation, lavaan alone).
  powerkit reports the power of the test lavaan prints, as for the other
  tests it simulates; a test records the size, and the input screen says
  so.
## 2026-11-05 · powerkit is not only for psychology

- **What:** the page title, search description and footer of the app,
  the static guide, the README, the engine's DESCRIPTION title and
  description, and CITATION.cff no longer describe powerkit as a tool for
  psychology; they describe it as power analysis and sample size planning
  for research studies.
- **Why:** the maintainer's direction: powerkit serves researchers beyond
  psychology. The wording had been removed before but came back with the
  search-engine text added on 4 November 2026, which took its phrasing
  from the project's own self-descriptions (CLAUDE.md's first line, the
  README, DESCRIPTION, CITATION.cff), all of which still said psychology.
- **How it stays out:** those self-descriptions now say research studies,
  CLAUDE.md says never to describe powerkit to users as a psychology tool,
  and `app/routing/tests/testthat/test-wording.R` fails if the title,
  description, footer, guide, DESCRIPTION, CITATION.cff or the README's
  opening call it one. Psychology examples on the cards and citations of
  psychology journals are unaffected.

## 2026-11-05 · The Bayes factor of an effect in a two-factor between-participants ANOVA (E7, E21, E22)

- **What:** the 2 x 2 (E7), unequal-groups 2 x 2 (E22) and two-factor
  (E21) between-participants ANOVA cards offer the Bayes factor of the
  chosen effect (either main effect or the interaction) as a test version:
  the chance that the study gives strong evidence, an inclusion Bayes
  factor past the threshold, and the no-effect side. Simulated with Spower.
- **Why:** `next.md` item 2, decided 4 November 2026: JASP's inclusion
  Bayes factor across all models, with uniform model priors and the
  principle of marginality, by default; the comparison across matched
  models as an option; between-participants designs in the app first.
- **How:** each simulated study draws normal scores in each cell (the
  cells' means, one SD, each cell's share of n); BayesFactor's `anovaBF()`
  fits every model that respects marginality (`whichModels = "withmain"`)
  with JASP's r scale of 0.5, and bayestestR's `bayesfactor_inclusion()`
  gives the effect's inclusion Bayes factor (posterior over prior inclusion
  odds), across all models or matched models. The no-effect side removes
  only the tested effect from the cell means. About 0.1 s per simulated
  study.
- **Validation** (`test-validation-bayes-factorial.R`, chunk
  `bayes_factorial`): a simulation written separately, with the inclusion
  Bayes factor across all models computed by hand from the models' Bayes
  factors, for an interaction and a main effect, equal and unequal cells;
  the matched-models option against the same loop. A published example is
  a placeholder for the maintainer.
- **Next:** the repeated-measures designs, by the preview and R script
  route (about 0.8 s per simulated study).

## 2026-11-05 · Keeping the visitor's place, and showing that the app is working

- **What:** the app (1) shows "Starting powerkit" while a new server
  process wakes up, instead of a blank page; (2) shows a bar with
  "Working…" whenever it is busy for more than a quarter of a second;
  (3) keeps an open page's connection from being closed for being quiet
  (a small message every 20 seconds) and reloads a page by itself when the
  visitor comes back to it after its connection was lost, leaving the
  host's own lost-connection message and Reload button as they are, so
  there is only ever one; (4) asks Shiny to reconnect to the same
  session when the connection drops while its process is still running;
  (5) saves the answers on an input screen in the visitor's own browser
  (localStorage, in the draft format "Save a draft" already uses) and, on
  a new visit, offers to continue where they left off; and (6) builds the
  About tab in the background a few seconds after the app starts, with a
  loading message if it is opened before then.
- **Why:** visitors reported losing their progress when they came back to
  the page after a while (the server ends idle sessions, and the app's
  state lived only in the session), and pages that seemed broken while they
  loaded, with nothing to say they were loading.
- **What is not kept:** the position in the design finder before an input
  screen (a few clicks to redo), and results (the answers are kept, so
  checking them again recalculates).
## 2026-11-05 · The Bayes factor of an effect in repeated-measures ANOVAs (E8, E54, E55, E20)

- **What:** the one-way repeated-measures (E54), two-factor
  within-participants (E20), 2 x 2 mixed (E8) and larger mixed (E55)
  ANOVA cards offer the Bayes factor of an effect as a test version, the
  inclusion Bayes factor of JASP's Bayesian repeated-measures ANOVA.
- **Why:** `next.md` item 2, decided 4 November 2026: repeated measures by
  the preview and R script route, as mediation does.
- **How:** the same experiment as the between-participants designs
  (`p_bayes_factorial()`), with each person's scores sharing their own
  level (the spec's one correlation r between any two of their scores, a
  random intercept, as JASP's model assumes) and `anovaBF()` taking the
  participants as a random factor with JASP's r scale of 1 for random
  effects. One correlation of at least 0 and equal groups are required.
  About 0.8 s per simulated study, so in the app this test version gives a
  rough preview (100 simulated studies, about four minutes with the
  no-effect side) and an R script for the full analysis; the F test on
  the same cards still calculates at once (`forms.yaml`, simulations >
  method_routes, the route chosen by test version).
- **Validation** (`test-validation-bayes-repeated.R`, chunk
  `bayes_factorial`): a simulation written separately (each person's
  scores from a multivariate normal, the inclusion Bayes factor computed by
  hand) for a two-factor within-participants design and a 2 x 2 mixed
  design. A published example is a placeholder for the maintainer.

## 2026-11-05 · Growth curves with drop-out and unequal groups (E35)

- **What:** the growth-curve screen asks whether anyone drops out before
  the last occasion and, if so, the share still in the study at each
  occasion (`population > retention`, the same in both groups), and the
  second group's size relative to the first (`options >
  allocation_ratio`). With either, the engine uses longpower's
  `hu.mackey.thomas.linear.power()` (Hu, Mackey and Thomas, 2021,
  Biometrical Journal, the reference in longpower's help), which keeps
  everyone's measurements up to the occasion they leave after (monotone
  drop-out) and takes unequal allocation. Without them it keeps Diggle and
  colleagues' formula, as decided on 5 November 2026.
- **Why:** `next.md` item 3 named attrition and unequal groups as the next
  step for growth curves. Recruiting more to make up for people who leave
  (`options > attrition`) wastes their earlier measurements, which a
  mixed model uses; the two can't be combined, and the spec checks say so.
- **The model it assumes:** both groups start at the same level, as in a
  randomised trial (no group main effect), where Diggle's formula lets each
  group have its own. The card and the screen say so. With complete data
  and equal groups the two formulas differ (192 against 228 for the
  example spec), which is why Diggle's stays the default there.
- **Validation** (`test-validation-growth-dropout.R`, chunk `growth`):
  lme4 fits of the formula's model to simulated studies with monotone
  drop-out drawn with the given shares, the group x time term tested by its
  Wald z test, agree within a point (79.2% against 79.6%; 93.0% against
  93.7%; 63.9% against 63.4%; 1,000 studies each), inside the 0.03
  allowance the complete-data formula has. A published example from Hu,
  Mackey and Thomas is a placeholder for the maintainer.
## 2026-11-05 · Groups by number or by name

A variable's groups, conditions or categories (every `levels` field of a
variable) may be given as how many there are instead of their names:
"3" stands for "Group 1, Group 2, Group 3" (or Condition, Category, Time
or Level, from the field's wording). G\*Power asks only for the number of
groups; powerkit uses names to label the means, the results and the
write-up, and they stay available for anyone who wants them. A count is
written out as names before the screen's checks and the spec
(`expand_level_counts()`), so the engine sees names as before.
## 2026-11-05 · How Bayes factors fit powerkit: a four-part plan

Open question 8 (where Bayes factors enter) and the rest of `next.md`
item 2, decided together. powerkit plans a Bayes factor test for fifteen
designs, but the only way in was each card's test version, and the
"Bayes factor design" page still said "not in powerkit yet".

- **No extra question for everyone.** Asking "p-values or Bayes factors?"
  at the start adds a question for every user, most of whom plan with
  p-values. Bayes factors are found from "I know my analysis" and its
  search instead, and offered on the results of the designs that have
  them.
- **Part 1 (this change): a page of every design with a Bayes factor
  version.** E-bayes becomes a guide (`guide: bayes` in `tree.yaml`): a
  short explanation, the designs with a Bayes factor test version (found
  from `forms.yaml`, so the list stays complete as designs are added),
  each opening its input screen with the Bayes factor chosen, and a link
  to Bayesian planning in Labs. Searching "Bayes" lists those designs.
- **Part 2: what a Bayes factor would add, on frequentist results.** At
  the sample size planned for the p-value, the chance of strong evidence
  for the effect if it is real, and of strong evidence for no effect if
  there is none, with JASP's default priors. A non-significant p-value
  cannot show that an effect is absent; a Bayes factor or an equivalence
  test can (Lakens, McLatchie, Isager, Scheel and Dienes, 2020).
- **Part 3: planning for both tests.** Many researchers report a p-value
  and a Bayes factor for the same test. That is sound when one is named
  as primary before the data are collected; choosing afterwards the one
  that reads better is not. A study meant to be judged both ways needs a
  sample size that serves both, since they can disagree (in a large
  study, p just under .05 can come with a Bayes factor favouring no
  effect). "Plan for both" finds the sample size meeting both targets,
  shows how often the two would agree, and writes the plan's wording
  with the primary test named.
- **Part 4: a full Bayesian planner on the cards.** The Labs tool's
  separate design and analysis priors, a design prior entered as a
  plausible range, informed analysis priors (bfpwr's prior location,
  scale and degrees of freedom), sequential designs, and a check of how
  the plan changes with the prior's width.

Sources for parts 2 to 4 are added to `refs.bib`, checked against the
full text, in the PRs that cite them; Schonbrodt and Wagenmakers (2018)
and O'Hagan, Stevens and Campbell (2005) are there already.

## 2026-11-05 · What a Bayes factor would add, and planning for both (parts 2 and 3)

Parts 2 and 3 of the plan above, on the designs whose Bayes factor
version is calculated exactly: the three t-tests, the correlation, one
proportion, two proportions and the one-way ANOVA. The tables and the
two-factor and repeated-measures ANOVAs are simulated (seconds to minutes
a study), so they are left out.

- **Engine.** `bayes_companion(spec, n, thresholds, target)` runs the
  plan's Bayes factor test version (the same function the card's Bayes
  factor version uses, with its default priors, JASP's) at the planned
  sample size, and, with the target power, finds the sample size giving
  the Bayes factor the same chance. A plan with no counterpart says why
  (Welch's t-test or Welch's F with SDs that differ).
- **Two thresholds, 3 and 10.** At ordinary sample sizes a Bayes factor
  of 10 for no effect is often out of reach (90 people in a one-sample
  test can't give it, however the data fall), so one threshold would
  show 0% where 3 shows most studies finding evidence of no effect.
- **Agreement (t-tests).** The p-value and the JZS Bayes factor both
  depend on the data only through t, so each test's decision is a
  region of t: the Bayes factor's bounds from bfpwr's `tbf01()` (as in
  `bayes_sequential()`), the p-value's from the t distribution; the
  chance of each pair of decisions is a probability of t between two
  values, from the noncentral t (as for the t-test's power). With no
  effect the p-value's share is exactly alpha, with the effect it is
  pwr's power, and a simulation written separately (`t.test()` and
  BayesFactor's `ttestBF()`) agrees cell by cell
  (`test-validation-bayes-companion.R`, `validation-log.md`). The table
  is exact; bfpwr's closed form, which the chances above it use so that
  they match the card's Bayes factor version, is slightly low (Known
  difference 6), so the two can differ by a few tenths of a point. The
  p-value side of the table is Student's t-test also when the plan uses
  Welch's with equal SDs and equal groups, where the two agree closely.
- **In the app.** "Add a Bayes factor?" sits under the answer on those
  designs' p-value results, with one button: the numbers take one to four
  seconds, so they are worked out when asked for. It shows the chances at
  both thresholds, the sample size for both, how often the two agree,
  advice on reporting both (name the main test in advance), wording for
  the plan with the p-value test as the main one, and a button switching
  the plan to the Bayes factor test.

## 2026-11-05 · The Bayesian planner on the cards, first part: priors (part 4)

- **Does the prior matter?** A Bayes factor t-test result now shows the
  same study's chances under its own analysis prior and JASP's three
  named widths of the default Cauchy prior (medium 1/sqrt(2), wide 1,
  ultrawide sqrt(2)), each the card's own bfpwr calculation with only the
  scale changed (`bayes_robustness()`). A wider prior finds small effects
  less often and shows there is no effect more easily; at sizes where the
  default prior can't give strong evidence for no effect at all, a wider
  one often can. The JASP reporting guidelines ask for this kind of
  robustness check.
- **The design prior in words.** Under "How unsure you are about the
  effect", the screen reads the SD as a range: about 95% sure the true
  effect is within 1.96 SDs of the effect entered (the normal design
  prior), so the number means something to someone who has not met a
  design prior before.
- **Informed analysis priors: not offered yet.** bfpwr's Bayes factor
  with an informed t prior (`tbf01()` with `plocation` away from 0) is
  exact, matching a numerical integration, but `powertbf01()` gives wrong
  power at small samples (1 where simulation gives about 0 at n = 3 and
  5; 0 against 5% at n = 10), agreeing only from about n = 30. A sample
  size search starting at the smallest n would stop at 3. The question is
  with the package (`upstream-questions.md`, bfpwr question 2). An exact
  calculation in the engine (the Bayes factor's thresholds on t, from
  `tbf01()`, and the noncentral t over the design prior, checked against
  simulation) is possible, but it is new maths for the maintainer to
  decide on.

## 2026-11-05 · Sequential designs on the Bayes factor t-test cards (part 4)

A Bayes factor t-test result offers "Check as you go?": the same plan as
a sequential design with the planned sample size as the largest, Schonbrodt
and Wagenmakers's design with a maximum N, from the engine's
`bayes_sequential()` (the Labs tool's, so the same validation:
`test-validation-bayes-sequential.R`). The researcher sets the first look,
the number between looks and the threshold for stopping for no effect;
the effect, its uncertainty, the prior, the threshold for an effect and
the direction come from the plan. It shows how often the study stops each
way, its size when it stops, and a single test at the maximum beside it.
Worked out on request (2,000 simulated studies each way, about a second).
The planned sample size stays the plan's: a sequential design is offered
as a way to run that study, not as a different answer to it.
## 2026-11-05 · Input screens: no empty boxes, and no SD for means in SD units

- **Empty boxes.** A box of fields whose fields are all shown only for
  some choices now hides with them (`group_shown_js()`), so choosing
  partial eta-squared, for example, no longer leaves an empty "The SD"
  heading on the screen.
- **Means in SD units.** Their SD is 1 by definition, so choosing "SD
  units" for the means fills in an SD of 1 and hides the question
  (`with_sd_units()`, on every screen with that choice and one common
  SD). Separate SDs for Welch's F are still asked, in the same units as
  the means.

## 2026-11-05 · Signal detection: d' in two conditions or groups (E72)

- **What:** a new card, E72, and design, `signal_detection / dprime`:
  whether sensitivity (d') differs between two conditions done by the same
  people, or between two groups, as in recognition memory or perception
  studies. Reached from Q1 ("That people tell a signal from noise better in
  one condition or group than another") and the "Other" family.
- **Why:** `next.md` item 5 (decided 4 November 2026, and the order on 5
  November 2026: signal detection first). No package plans this: sensR's
  `d.primePwr()` tests one d' against chance in sensory discrimination
  protocols, not a difference between conditions as psychologists analyse
  it.
- **Method (the maintainer's choice of a simulation, 5 November 2026):**
  powerkit's Spower experiment `p_dprime()`. People's hits and false alarms
  come from the equal-variance Gaussian signal detection model (yes on a
  signal trial with probability pnorm(d / 2 - c), on a noise trial
  pnorm(-d / 2 - c)), with each person's true d' drawn around the
  condition's average (correlated across conditions for the same people)
  and their criterion around its average. Each person's d' is estimated as
  researchers usually do, with the log-linear correction (Hautus, 1995,
  which found it less biased than the 1/(2N) rule), and the conditions are
  compared with the paired t-test or Student's t-test, the analysis most
  studies report. No new statistics: the model's definition, the published
  correction and the t-test.
- **Inputs:** the average d' in each condition, signal and noise trials per
  person, the SD of people's true d' (and for the same people, its
  correlation across conditions), and the average criterion and its SD (0
  by default: unbiased observers).
- **Validation** (`test-validation-signal-detection.R`, chunk
  `signal_detection`): a simulation written separately, drawing every trial
  as an evidence value against the person's criterion, agrees within Monte
  Carlo error in three cases, including one near ceiling where the
  correction matters most (88.7% against 88.1%, 88.0% against 88.7%, 59.5%
  against 58.5%). A published example is a placeholder for the maintainer.
- **Not covered yet:** rating-scale (confidence) designs, unequal-variance
  models, and d' fitted in a hierarchical model of the trials.
## 2026-11-05 · The About page, fetched before it is opened

The About page is about 1.5 MB of HTML (its table of every capability has
over 1,000 rows). It was built once per R process, but turning it into
text took 1.2 seconds at every opening, and the whole page then went
through the Shiny connection. Now the server builds it once as text,
just after the first visitor's first screen has gone out, and writes it
to a file (`about-cache/about.html`); the browser fetches that file in the
background once its first screen is up and puts it in the tab. Opening
About then takes about a third of a second. If someone opens the tab
before the file arrives, the server sends its finished copy as before.
Building it straight after start had delayed the first visitor's first
screen by about five seconds, so it waits for that screen.

## 2026-11-05 · Latent profile analysis: the chance of finding the right number of profiles (E58)

- **What:** E58 calculates. A new design, `mixture / lpa`: the chance that
  a study finds the right number of profiles (class enumeration), which is
  what sample size planning for a latent profile analysis is about (no
  significance test is involved). Its published guidance (Tein, Coxe and
  Cham, 2013; Nylund, Asparouhov and Muthén, 2007; Nylund-Gibson and Choi,
  2018; Spurk and colleagues, 2020) stays on the card.
- **Why:** `next.md` item 5, the second of its designs in the order the
  maintainer chose on 5 November 2026. No package plans it.
- **Method (the maintainer's choice of a simulation, 5 November 2026):**
  powerkit's Spower experiment `p_lpa()`. People are drawn into k profiles
  with the given shares (sizes vary from study to study, as in the
  published simulations) and their indicators are independent normal
  scores with SD 1, profile j's mean being (j - 1) times the separation on
  every indicator, as in Tein, Coxe and Cham's design. mclust (a new
  dependency, CRAN, base R only) fits its EEI models, the usual latent
  profile model with equal variances and local independence, with 1 to
  k + 1 profiles, and the BIC chooses. The share of studies choosing k is
  the "power"; the experiment returns 0 or 1, so Spower counts it. The BIC
  is used because it did best, with the bootstrap likelihood ratio test,
  in those simulations; the bootstrap test fits every model many times
  per study and is too slow to simulate here.
- **No alpha:** forms take `no_alpha` (the alpha questions are left out
  and "Target power" is relabelled), the spec has no `target_test >
  alpha` (method `bic`, like a Bayes factor), and the result reads as the
  chance of finding the profiles, not power to detect an effect.
- **Validation** (`test-validation-lpa.R`, chunk `lpa`): the same model
  fitted by an expectation-maximisation algorithm written separately
  (started from k-means, BIC by hand) on studies drawn separately; a
  published table from Tein, Coxe and Cham is a placeholder for the
  maintainer.
- **Not covered yet:** yes/no indicators (latent class analysis), profiles
  that differ in other patterns or in their spread, and correlated
  indicators within a profile.

## 2026-11-05 · Exploratory factor analysis: recovering the factors (E73)

- **What:** a new card, E73, and design, `factor_analysis / efa`: the
  chance that an exploratory factor analysis recovers every factor's
  loadings. Reached from Q1 ("That a questionnaire's items form the
  factors you expect, found by exploratory factor analysis") and the
  latent-variables family.
- **Why:** `next.md` item 5, the last of its three designs in the order
  the maintainer chose on 5 November 2026. An EFA has no significance test
  to power; the sample-size literature asks whether the loadings are
  recovered, which depends on the communalities and the items per factor
  more than on any people-per-item rule (MacCallum, Widaman, Zhang and
  Hong, 1999). No package plans it.
- **Method (the maintainer's choice of a simulation, 5 November 2026):**
  powerkit's Spower experiment `p_efa()`. Data come from the common factor
  model with simple structure (each item loads the same amount on one
  factor), the factors correlating as given. psych's `fa()` is fitted with
  its defaults (minimum residual, oblimin rotation), following the package
  most researchers in R use; each true factor is matched one-to-one to an
  estimated factor (the matching that makes the congruences largest in
  total, sign ignored); a study succeeds when every factor's Tucker
  congruence reaches the level asked, .95 by default, the level at which
  Lorenzo-Seva and ten Berge (2006) treat factors as equal. Both sources
  are in `refs.bib`.
- **No alpha:** as for latent profiles (`no_alpha`, method `congruence`).
- **Validation** (`test-validation-efa.R`, chunk `efa`): fits by base R's
  `factanal()` (maximum likelihood, oblimin from GPArotation) on data drawn
  separately, with matching and congruence computed separately, agree
  within 0.03 (89.2% against 86.6%, 87.7% against 84.6%, 99.9% against
  99.8%): minimum residual recovers the loadings about three points more
  often than maximum likelihood at these sizes, so a plan for an ML
  analysis would be slightly optimistic (not offered as a choice yet); a
  published table from MacCallum and colleagues is a placeholder for the
  maintainer.
- **Not covered yet:** choosing the number of factors (parallel analysis,
  for example), cross-loadings, and items with different loadings.


## 2026-11-06 · Random-intercept cross-lagged panel model (E74)

- **What:** a new card, E74, and design, `panel / riclpm`: power for one
  lagged effect in a random-intercept cross-lagged panel model (Hamaker,
  Kuiper and Grasman, 2015), two scores measured at three or more waves.
  Reached from T1 ("Two scores measured over time, to see whether each
  predicts later changes in the other") and the multilevel and
  longitudinal family; E35's card now points to it.
- **Why:** `next.md` item 3, the step after growth curves in the order the
  maintainer decided on 4 November 2026 (powRICLPM, CRAN 0.2.1).
- **Method:** powerkit's Spower experiment `p_riclpm()` calls
  `powRICLPM::powRICLPM()` with one replication for each simulated study,
  so powRICLPM generates the data and fits the model (lavaan's maximum
  likelihood), and the experiment returns the Wald z test's p-value of the
  lagged effect from that fit's estimate and standard error. Wrapping
  powRICLPM in Spower, rather than calling it once for many replications,
  gives the design powerkit's own sample-size search, seeds, check run and
  R script; it costs about twice as long per study (0.13 s against 0.06 s
  at 200 people and four waves).
- **powRICLPM's conventions, kept:** the lagged effects are standardised
  (powRICLPM sets the within-person residual variances so every
  within-person part has variance 1); `constraints = "none"` by default,
  with the effect from the first wave to the second tested, as in
  powRICLPM's documentation, and the lagged effects held equal over time
  as an option; reliability 1 by default. powRICLPM has no default for the
  correlation between the random intercepts or the within-person
  correlation, so the screen asks for both rather than supplying one.
- **Route:** about 0.13 s per simulated study, so a preview (100 studies,
  about 15 s), a full run of power in the app (1,000 studies, about two
  and a half minutes), and a sample size by R script, as for mediation.
- **Checks:** a spec check refuses lagged effects that aren't stationary
  (powRICLPM's own condition) or that leave no valid residual covariance
  with the within-person correlation given; the check run fits one study
  of 20,000 people and compares the four lagged effects with the
  population values.
- **Validation** (`test-validation-riclpm.R`, chunk `riclpm`): a
  simulation written separately (data drawn in base R, the model written
  out in lavaan syntax) agrees with no allowance beyond Monte Carlo error;
  Mulder's (2023) illustration is a placeholder for the maintainer.
- **Not covered yet:** more than two scores, measurement error estimated
  in the model (the STARTS model), and the traditional cross-lagged panel
  model without random intercepts.

## 2026-11-06 · The online app: published daily, quiet tabs allowed to close, public pages on GitHub Pages

The online app runs on Posit Connect Cloud, which charges usage credits
for each hour an app runs (Basic, $19 a month: 100 credits). Between 1
and 5 November 2026 the app used 63 credits. The causes were in the
repository: Connect Cloud republished on every change to main (179 in
those days, as each merge was followed by a manifest commit), search
crawlers were invited to the app's address from 4 November, and from 5
November the page kept its connection open for as long as any tab stayed
open. Decided by the maintainer on 6 November 2026, on the condition that
the site stays findable by search engines.

- **Publishing:** the `online-app-manifest` workflow publishes to the
  `connect-cloud` branch Connect Cloud watches (5 November) once a day
  (04:23 UTC) instead of after every merge, and only when something the
  app runs (the app, the engine or `renv.lock`, tests aside) differs
  between main and `connect-cloud`; "Run workflow" publishes at once.
- **Keep-open message:** sent every 20 seconds only while the page is in
  view and has been used in the last 20 minutes, or while a calculation
  reports progress. A page left alone may lose its connection; its answers
  on an input screen come back from the browser's copy (5 November).
- **Search engines:** the pages they index (a new landing page, the guide
  and the sitemap) are static files in `site/`, published to GitHub Pages
  by the `site` workflow, and link to the app. The app's `robots.txt`
  disallows crawling, so crawlers no longer start the app.
- **Not changed:** the host. With these changes the credits measure real
  use; whether real use outgrows the plan, and what to move to then (a
  fixed-price server, `hosting-options.md`), is for when there are usage
  figures.

## 2026-11-06 · Interrupted time series (E45)

- **Decided by the maintainer** (`judgement-calls` E8, now archived): the
  recommendation. PITS 0.1.0's own test (nlme's `gls()` by maximum
  likelihood) rejects too often with no effect in short series
  (`upstream-questions.md`, PITS question 1), so powerkit simulates each
  series with PITS's `simulate_its_data()` and fits the same segmented
  regression with AR(1) errors by REML by default, reports the Type I
  error at the planned length beside the power, and offers PITS's own
  test as an option.
- **What:** E45 now calculates: design `time_series / its`, powerkit's
  Spower experiment `p_its()`. The level change and the slope change are
  tested by their t tests and both together by the F test of the two
  coefficients (PITS's likelihood-ratio test under maximum likelihood).
  n is the number of time points after the intervention, as in PITS
  ("the primary design lever"); the number before is an input.
- **The Type I error:** `its_type1()` simulates the same series with no
  change, as many as the power used, under the run's seed, and the
  result screen says how often the test finds a change that isn't there,
  and that part of the power is false positives when it exceeds alpha.
- **The search's limit:** a change is judged against the trend before the
  intervention, so with the points before fixed the power can level off
  below the target however many points come after (with 24 points before,
  the slope change's standard error stayed at the earlier trend's, 0.10,
  with 240 after). The search stops at 240 points after the intervention,
  where gls() still takes under a second (its time grows with the cube of
  the series' length), and explains the ceiling in plain words.
  `bracket_n()` takes the backend's limit and message for this.
- **Validation** (`test-validation-its.R`, chunk `its`): series drawn and
  fitted separately in the test agree with powerkit's REML route, and
  powerkit's maximum-likelihood route agrees with PITS's
  `calculate_power()`, with no allowance beyond Monte Carlo error; a
  published power table is a placeholder for the maintainer.
- **Not covered yet:** a breakpoint estimated from the data, several
  series, a control series, and other error structures than AR(1).

## 2026-11-06 · The smallest detectable effect for every ANOVA layout and for regression

- **What:** the sensitivity goal, decided first-class in judgement call G9,
  now reaches the one-way, mixed, factorial and three-factor ANOVAs
  (E18, E20, E21, E54, E55, E56) and multiple regression (E24).
- **ANOVAs:** the rule the 2x2 designs already used: keep the pattern of
  means entered and scale its deviations from the grand mean until the
  effect tested reaches the target power by Superpower's exact
  calculation. A code comment had left the one-way designs out ("which
  pattern to scale is not settled yet"); scaling the researcher's own
  pattern is the only choice that needs no pattern powerkit would have to
  invent. The result gives Cohen's f and the largest difference between
  the scaled means. Unequal cells and pairwise tests, which are simulated,
  still have no sensitivity goal.
- **Regression:** pwrss's `power.f.regression()` searched over the partial
  R-squared (no new formula); for R-squared against 0 it agrees with
  pwr's `pwr.f2.test()`. No effect size is needed, so the screen offers
  "I don't know my effect size"; an empty R-squared with all the
  predictors means no increase.
- **Why now:** a first-time-user pass (status.md) found the "I don't know
  my effect size" route only on the basic tests, while the ANOVAs and
  regression are among the commonest analyses.

## 2026-11-06 · Whole-study simulation: experiments analysed with a factorial ANOVA

- **Why:** the whole-study simulation covered a measured predictor or two
  groups (power4mome), so the commonest experiment in psychology, two
  conditions crossed with a second factor and analysed with a two-way or
  mixed ANOVA, could only be planned card by card, and the chance that
  both the main effect and the interaction come out significant was the
  guided plan's rule of thumb (as if the tests were unrelated). The
  maintainer's priority (6 November 2026): planning a whole study in one
  go for most psychology studies (`next.md` item 1).
- **What:** a whole-study spec can now give an `experiment` instead of
  `variables` and `population`: a factorial ANOVA design spec (one or two
  factors, between or within participants: templates oneway_between,
  oneway_within, 2x2_between, 2x2_mixed, factorial_between,
  factorial_within, mixed), whose cell means, SD and correlation are the
  population. Each analysis is one of its F tests (`test: anova_effect`,
  with `effect` main_effect_A, main_effect_B or interaction).
  `run_whole_study()` runs Superpower's `ANOVA_power()` once per batch and
  reads every F test's p-value for every simulated data set from its
  `sim_data`, so each test's power and the joint power come from the same
  replications. No new statistics: Superpower builds the data and afex
  fits the ANOVA; powerkit counts. The sample size search is powerkit's
  `search_n()`, as for the other whole studies.
- **On the guided plan:** a condition with three or more groups, or two
  or three groups of a moderator crossed with a condition, measured once,
  and two conditions within participants crossed with groups of a
  moderator (or none), with a score outcome and no covariates or
  mediators, go to the experiment route. "The effect of X" is then the
  ANOVA's main effect of X, and the moderation its X x W interaction, as a
  researcher analysing a factorial experiment would test them; the card
  the plan opens for the effect of X alone (the t test, E2) ignores W.
  The screen asks for the levels, a grid of cell means, one SD and, with a
  within factor, one correlation. Two groups and no moderator stay on the
  power4mome route, as before.
- **Checks** (`test-whole-study-experiment.R`; 4,000 replications, the
  2 x 2 between example, N = 160): the main effect 35.6% and the
  interaction 35.0% against Superpower's exact 34.9% each; both
  significant together 12.7% against 12.3% from a simulation written
  separately with `stats::aov()` (and 12.2% if the tests were unrelated);
  Type I error 5.1% and 5.0% with equal means.
- **Not covered yet:** within factors with three or more levels on the
  guided plan (the plan's screening sends three or more conditions per
  person elsewhere), three factors, unequal groups in a design with a
  within factor, pairwise comparisons and contrasts as analyses.

## 2026-11-07 · What exports say: prototype status, methods only, one meaning of "validated"

- **Why:** the project review of 7 November 2026 found the methods
  paragraph carrying the evidence registry's codes, exports that did not
  say powerkit is a prototype, the whole-study paragraph without its
  effect sizes, references in user text that were not in `refs.bib`, and
  two meanings of "validated". The maintainer agreed the fixes.
- **Exports:** every exported sentence that names powerkit says "a
  prototype in development whose results are not yet fully validated"
  until version 1.0 (`powerkit_cited()`), since text copied out of the
  app loses its banner. The evidence record moves out of the methods
  paragraph into a worded "Validation evidence" section of the planning
  document.
- **Departures:** Departure 9 (the basic tests' formula) is retired, as
  it departs from no established tool, only from powerkit's own earlier
  default; its comparison stays under "Not departures, but worth stating"
  in `docs/conventions.md`. Departure 3 (about 1e-15) stays on the result
  screen and leaves the methods paragraph, which names only departures
  that can change a number.
- **References:** each author-year reference shown to users is either in
  `refs.bib`, opened by its DOI, or a package's `citation()`, or is taken
  out of user text. Seven were added; Anderson (2003), a textbook with no
  DOI, is cited in the engine's source comments only. A test in the app
  suite (`test-user-references.R`) keeps it that way.
- **"Validated":** one meaning, the validation log's ("What 'validated'
  means"), in CLAUDE.md, the README and status.md.
- **Assurance:** power averaged over a design prior is called "the
  average power over your uncertainty"; "assurance" in precision planning
  keeps its meaning (the chance the interval is narrow enough).


## 2026-11-07 · Design-finder routes: ANCOVA for randomised trials, moderation before and after, no one-answer questions

- **Why:** the project review of 7 November 2026 followed researchers'
  descriptions through "Help me choose" and found routes that ask
  questions with one answer, a two-group before/after study sent away
  when its groups are unequal, no recommendation between ANCOVA and the
  group by time interaction for a randomised trial, no route for a
  treatment effect moderated by a measured score in a before/after
  trial, and goals offered that the chosen test cannot answer.
- **Randomised before/after trials:** ANCOVA on the after score,
  adjusting for the before score, is marked recommended; the mixed
  interaction stays an option. With randomisation the groups are equal
  at baseline in expectation, so ANCOVA is unbiased and has more power;
  without randomisation the two answer different questions (Lord's
  paradox) and powerkit still asks rather than recommends.
- **Moderation in a before/after trial:** routed to the multiple
  regression card (E24), the standard adjusted analysis: the after score
  on the before score, the treatment, the moderator and their product,
  testing the product (one of four predictors). "Plan my whole study"
  uses the same card.
- **Crossover (AB/BA) designs:** guidance on the paired and mixed ANOVA
  cards (plan with the paired card's difference-score effect size;
  adding order as a factor uses the same differences with one fewer
  degree of freedom) until a dedicated card is built (`next.md`).
- **One-answer questions:** a question whose answers, given the answers
  before it, leave only one choice is skipped by an automatic node, and
  a test walks every route of the design finder to keep it so.
- **Goals:** a choice can be offered only with other answers
  (`choices_shown_if`); the justified significance level is hidden with
  a Bayes factor test version and refused in words if chosen anyway.

## 2026-11-07 · Effect sizes from one study: pilots like published studies, safeguard power read as repeated sampling

- **Why:** the project review of 7 November 2026 found that a pilot
  study's effect size met less scrutiny than a published one, although
  pilot estimates are the least precise source, and that a safeguard
  result's headline named the effect entered rather than the smaller one
  the calculation used.
- **Pilots:** "How you adjusted it" is shown and needed for a pilot as
  for a previous study (unless safeguard power is used), and the effect
  guidance says a pilot is for feasibility, citing Albers and Lakens
  (2018) on the bias of planning from pilot effects. The meta-analysis
  guidance prefers bias-adjusted estimates (Carter et al., 2019).
- **Safeguard wording:** the bound is described by repeated sampling
  (across studies like the original, a bound found this way falls below
  the true effect at the protection rate), following Perugini, Gallucci
  and Costantini (2014), not as a probability that the true effect
  exceeds it.
- **Converter checks:** a t's degrees of freedom must match the study's
  size, since the conversion uses one and the safeguard value the other.

## 2026-11-08 · Speed: sample-size searches and the About page leave the app's own process

- **Why:** the project review of 7 November 2026 measured that a
  sample-size search on the common ANOVA, Welch and trend cards took 2 to
  20 seconds in the app's single R process, during which nobody else's
  screen moved; that the About page, built there after a restart, froze
  the first visitor's first click for about 7 seconds; and that rendering
  the fixed tabs for every visit made twenty people arriving together
  wait 13 to 16 seconds.
- **Searches:** every sample-size goal runs in a separate process (with
  the comparison line's two searches), while the background limit allows;
  at the limit it runs in the app's process rather than refusing, since a
  search is seconds, not minutes. A spare process with the engine and
  common backends loaded is kept ready, because starting R and loading
  Superpower takes two to three seconds; each process serves one
  calculation and is closed, so no state passes between visitors.
- **Pages:** About is built in a separate process at start-up (built in
  the app's process only if that fails); Labs, Updates and Feedback are
  rendered once with the app's theme; the methods map's library loads when
  the map is shown.
- **Hosting:** the measurements are in `hosting-options.md`; a host that
  runs two or more app processes is preferred (queue item 8).

## 2026-11-08 · Whole-study planning: the manipulation check, and a baseline in a study measured twice

- **Why:** the project review of 7 November 2026 found that a mediation's
  manipulation check (the effect of X on the mediator), a very common
  companion analysis that often sets the minimum sample, couldn't be
  planned beside it, and that answering "a baseline measure" for a study
  measured twice switched the whole-study simulation off although it is
  the same study as answering "None".
- **Manipulation check:** a new guided analysis, X on the mediator alone,
  on the card for a score outcome (the two-group comparison, the paired
  comparison, the one-way ANOVA or the correlation). The whole-study
  simulation fits it as M on X by OLS, tested by power4mome's
  `test_parameters()` (`x_m`), with one mediator; not adjusted for the
  outcome's first measurement, which is not the mediator's. Its power
  agrees with the two-sample t test's in a test.
- **Baseline:** measured twice, "a baseline measure" is the first
  measurement, which every analysis already adjusts for; other covariates
  are still outside the simulation.
- **Order of the whole-study simulation's next designs:** covariates;
  fully within-people designs; yes/no and other outcomes; nested data;
  pairs (`next.md`, item 1).

## 2026-11-08 · Whole-study planning: saving the plan, a rough curve, Cohen's d, one study plan

- **Why:** the project review of 7 November 2026 found that the guided
  plan and the whole-study inputs couldn't be saved; that the simulation
  couldn't say how many people a study needs without leaving the app;
  that a two-group predictor had to be entered as a standardised path;
  that the guided plan and the study plan were two separate plans on one
  screen; and that analyses of the same people on different cards never
  shared a sample size.
- **Saving:** "Save this plan" writes a `powerkit-guided-plan` file
  (answers, analyses, claim, the values entered for each analysis and the
  whole-study inputs). Like a draft it holds inputs, not results: card
  sample sizes are kept as a summary and calculations are run again from
  the same values and seed.
- **Rough curve:** `whole_study_curve()` simulates the whole study at five
  sample sizes (0.5 to 2 times the N entered, 200 replications each) for
  experiments and regressions, read by the claim's criterion. It is
  labelled rough (each power within about 7 points); the sample size to
  report comes from the script's search. Mediation is left to the script,
  since its intervals make even a rough curve take minutes.
- **Cohen's d for two groups:** `population > group_d` gives d for the
  outcome or the mediator; the engine finds the path whose large
  simulated sample (100,000 people, the spec's seed) gives that d, with
  `uniroot()`. This uses the engine's own implied-value routine rather
  than a conversion formula, since no sourced conversion is in
  `refs.bib`. The mediator's path is found first, as the outcome's d
  depends on it.
- **One study plan:** an analysis calculated from the guided plan joins
  the study plan itself, replacing its own earlier result.
- **Shared sample size:** the compatibility key keeps the sample unit,
  the design family, the grouping variables (with their names and
  levels), the allocation, attrition and fixed structure, and drops the
  outcome and the template. An independent t-test and two proportions on
  the same two groups therefore share one sample size; the plan still
  says that a shared count also needs the same population and schedule.

## 2026-11-08 · Input screens: target power, test versions, moderation's input, benchmarks

- **Why:** the project review of 7 November 2026 found target power
  pre-filled at 0.8 on two cards and empty on the rest; the test version
  in view on some cards and folded into Settings on others (hiding
  Fisher's exact test and Spearman's rho); moderation starting at four
  correlations most researchers don't have; and Cohen's small/medium/
  large labels in the help while that question was open.
- **Target power:** empty on every card, whatever the package's own
  default, because the target is the researcher's choice to justify; the
  result compares 80%, 90% and 95% power. Not a departure: no result
  changes for a given target.
- **Test version:** "Which test you'll run" is in section 2 on every card
  with more than one version.
- **Moderation:** asks "What do you have for the interaction?" and starts
  at the R-squared change, as papers report it and G*Power takes it; the
  correlations (InteractionPoweR's inputs) remain the other choice. The
  R-squared route's difference from InteractionPoweR is already shown and
  recorded (Known difference 7).
- **Benchmarks:** no small/medium/large labels are shown (`tree.yaml`,
  `effect_size_benchmarks: hide`); whether to offer bias-corrected
  planning stays a separate question.

## 2026-11-08 · Labs: one chart style, one frame per tool, links from results

- **Why:** the project review of 7 November 2026 found the Labs charts in
  R's default look beside the result page's (small keys over the lines,
  sideways axis numbers), the visualiser's curves cut off without saying
  so, two pairs of near-identical colours on the methods map, three ways
  of labelling a Labs tool, and the two teaching tools reachable only
  through Labs.
- **Charts:** one style in `app/routing/R/results.R` (`chart_start()`,
  `chart_axes()`, `chart_key()`), used by the result page and every Labs
  chart. A density has no axis numbers, since its height means little to
  a reader. The Type I error area is hatched so the overlap with power
  reads in greyscale; a cut-off curve and the rise at 0 with one degree of
  freedom are explained under the chart.
- **Methods map:** each test has a colour and a shape (`methods-map.yaml`),
  the colours kept apart (a test checks the distance), and "Any of these"
  joins "Other". Long family names have a short name for the map region
  (`tree.yaml`, `short`).
- **Labs tools:** each opens with its name and one notice: what it is for
  and how far it is checked (`labs_tools`, `labs_tool_head()`). Labs stays
  a home for research and teaching aids, as decided with the review.
- **Links from results:** the t-tests, the correlation and two
  proportions link to the power visualiser at the result's n, effect and
  alpha; two-group results also to "1,000 studies". The link says the
  picture is the textbook version of the test, so its power can differ
  slightly from the result's (Welch's test, unequal groups).

## 2026-11-08 · Labs' Bayesian planning and converter share the cards' code; the uncertain effect on Bayes factor results

- **Why:** the project review of 7 November 2026 found that Bayesian
  planning and the effect size converter repeated the main cards with
  their own code and words, and that the design prior (planning over an
  uncertain effect) was easy to miss on the cards.
- **Decided with the review:** both tools stay in Labs as stand-alone
  tools, sharing the main app's engine code and wording.
- **Shared code:** `bfpwr_chance()` (backend-bfpwr.R) is the one bfpwr
  call for the chance of strong evidence. The cards, `bayes_planning()`
  and `bayes_sequential()`'s fixed comparison all use it, and a test
  checks that Labs and the card give the same numbers for the same
  study. No number changed (checked against the previous code before
  the change). The converter already used `convert_effect()` and
  `safeguard_effect()`; it now also gives the cards' safeguard sentence.
- **Uncertain effect on the cards:** a Bayes factor t-test planned for
  exactly one effect (design prior SD 0, powerkit's default, Departure
  15) offers "Not sure of the effect?": the user gives an SD and sees the
  chance of strong evidence averaged over it (assurance; O'Hagan, Stevens
  and Campbell, 2005) and the sample size for the target on average, from
  `run_spec()` with `population.effect_sd` set. The plan doesn't change,
  and powerkit suggests no SD, since the size of one's uncertainty is the
  researcher's to defend.

## 2026-11-08 · Docs and start-up reading: rules in one place, current-state pages, one precision rule

- **Why:** the project review of 7 November 2026 found that a new thread
  read about 70 KB before starting, that `status.md` and `next.md` had
  become histories, that the working rules disagreed between `CLAUDE.md`
  and `handover.md`, that the docs map missed six pages, that the
  dependency counts were old, and that the app worked out simulation
  precision by a different rule from the engine.
- **Decided with the review (7 November 2026):** locally, run the tests
  for the changed files plus `test-repo-consistency.R`, and let the
  required checks be the gate; "work from `next.md`" replaces "one build
  phase at a time"; single-card packages move to Suggests card by card
  when a PR touches them; very large files are split only when a PR
  touches them; a short visual style section in `accessibility-review.md`.
  All are now in `CLAUDE.md`, with the file layout in
  `routing-prototype.md`, "Splitting the large files".
- **Pages:** `status.md` is one short paragraph per area (under 8 KB; the
  old page is in `archive/status-history.md`); `next.md` rows say only
  what is left; `handover.md` points to `CLAUDE.md` for the rules and
  keeps only where things live; `docs/README.md` lists every page, with a
  group for the statistician, and a test checks it stays complete.
- **Dependencies:** `docs/dependency-footprint.md` is written by
  `scripts/dependency-footprint.R` from `renv.lock` and `DESCRIPTION`
  (58 Imports, 304 locked packages), and a test checks the page matches.
- **Precision:** `simulation_margin()` in the engine is the one formula,
  1.96 times the binomial standard error, stated at 50% power (the widest
  margin) unless a power is given. The app calls it rather than computing
  its own.
- **Manifest:** `app/routing/manifest.json` is removed from main and
  ignored there; the publishing workflow writes it on `connect-cloud`,
  and `prepare-publish-branch.py` works with or without a tracked copy
  (its test covers both).

## 2026-11-08 · Change notes in files of their own; the version set when a batch closes

- **Why:** the project review of 7 November 2026 found that since 1
  November 26 of 32 pull requests needed a catch-up merge from main,
  almost all over the tops of `engine/NEWS.md`, `whats-new.yaml`,
  `DESCRIPTION` and `CITATION.cff`, each costing a conflict read and
  another round of checks.
- **Decided with the review (7 November 2026):** one small change-note
  file per pull request, joined by a script and checked by the tests, with
  the version and NEWS heading set once when a batch closes.
- **How:** engine notes go in `engine/news.d/<topic>.md` (left out of the
  built package) and Updates entries in `app/routing/whats-new.d/<topic>.yaml`,
  which the app shows at once. The pull request that finishes a batch runs
  `scripts/close-batch.R minor` (or `patch`, or a chosen number), which
  sets `DESCRIPTION` and `CITATION.cff`, writes the notes under one NEWS
  heading, moves the Updates entries into `whats-new.yaml` and deletes the
  files. Every note waiting on main joins that version.
- **Releases:** from 0.45.0 a version's tag goes on the commit that set it
  (`scripts/tag-releases.sh`); earlier versions keep the last-commit rule
  they were made under.
- **Trade-off:** between closes, main's code is newer than its number, so
  a result computed then records the previous version (with its spec hash
  and seed). Batches are therefore closed as soon as their last pull
  request is ready. Recording the engine's commit beside the version
  would remove the ambiguity; it is a question for the maintainer.


## 2026-11-08 · Welch's t-test by default on the two-group card

- **Decided with the review (7 November 2026):** the two-group t-test
  plans for Welch's t-test by default, worked out by formula, with
  Student's as a choice, recorded as a departure from G\*Power
  (`conventions.md`, Departure 21) and cited to Delacre, Lakens and Leys
  (2017, `Delacre2017_welch`), who recommend Welch's test by default
  because it keeps the false-positive rate when the groups' spreads differ
  and loses almost nothing when they don't.
- **The formula by default:** pwrss's `power.t.welch()`, which the
  `welch_spreads` validation chunk checks against simulated studies, now
  answers unless simulation is asked for; Spower's simulation stays a
  choice. With equal spreads and equal groups it gives Student's answer
  exactly (its df are n - 2); with unequal groups Welch's needs a few
  more people (147 rather than 144 for d = 0.5 with group 2 twice the
  size of group 1, `test-welch-default.R`).
- **Nothing lost by the default:** the smallest detectable effect (d
  searched with pwrss's own power, as for regression) and a justified
  alpha (JustifyAlpha on `power.t.welch()`) now cover Welch's test, with
  scripts that reproduce both. Two things stay with Student's test only:
  the critical effect size, which for Welch's test depends on the sample
  variances (1 November 2026), and joint power for several outcomes,
  which uses PUMP's pooled-variance t-test (the study plan now says to
  choose Student's test for it).
- **The one-way ANOVA:** Welch's F becomes its default too (maintainer,
  8 November 2026: follow best practice), in the next pull request of
  this batch (`next.md`, R12b).

## 2026-11-08 · Welch's F by default on the one-way ANOVA card

- **Decided by the maintainer (8 November 2026: follow best practice):**
  the one-way ANOVA card plans for Welch's F by default, with the
  classical F test as a choice, recorded as a departure from G\*Power and
  Superpower (`conventions.md`, Departure 22) and cited to Delacre, Leys,
  Mora and Lakens (2019, `Delacre2019_welch_f`), who recommend Welch's F
  over the classical F test by default.
- **Simulated, because no package has a formula:** Welch's F's power is
  simulated with Spower (`p_anova.test(var.equal = FALSE)`), as it was as
  a choice. No R package gives it in closed form, and the published
  approximations are not implemented in one, so none is written into the
  engine. With one SD of 6 and means 10, 11 and 13 it needs 231 people
  for 80% power against the F test's 228 (`test-welch-anova-default.R`).
- **Nothing lost by the default:** the smallest detectable effect, which
  the F test has exactly, is now simulated for Welch's F
  (`welch_f_sensitivity()`): the pattern of means is scaled, starting
  from the F test's exact answer, and read from a probit curve of the
  simulated rejections, as the simulated sample size is, with a 95%
  interval and a script that reproduces it. Means in SD units now work
  with one SD for every group; the card asks whether the spreads are
  expected to differ, and only then for an SD per group.
- **When to choose the classical F test:** the card's note names a direct
  replication or preregistration that fixes it, or an ANOVA inside a
  larger equal-variance model, and suggests reporting Welch's F beside
  it, as the two-group card does for Student's test.
- **Still the classical F test:** the experimental whole-study plan's
  factorial experiments, which simulate every effect of one Superpower
  design together; Welch's F has no factorial form there.

## 2026-11-08 · Small telescopes for replications

- **Decided with the review (7 November 2026):** offer Simonsohn's (2015)
  small-telescopes plan beside safeguard power on the t-test and
  correlation cards (`next.md`, R13), and in the Labs pre-replication
  notes.
- **How, without new maths:** no R package plans a small-telescopes
  replication (RSmallTelescopes 1.0.4 analyses one that is finished), so
  powerkit composes it from pwr (d33: the effect the original study had
  33% power to detect) and pwrss (the replication's one-sided test of
  whether the effect is smaller than d33, for a true effect of 0, as a
  test against a margin). The answers match Simonsohn's rule of thumb of
  about 2.5 times the original sample (`conventions.md`, "Small
  telescopes for replications").
- **Student's test:** the replication's test is Student's t-test, as in
  the method and the original studies it is usually applied to, whatever
  version the card has selected; the card's note says to report Welch's
  test beside it. The Labs panel says to run the test the original used.
- **What it doesn't do:** it plans the test of d33 only. Power to detect
  the original effect, if it is real, is a separate plan, and the result
  says so.
- **The original's own significance level (0.47.2):** d33 is worked out
  at the level the original study used (0.05 unless the user gives
  another), and only the replication's test uses the card's alpha, as in
  Simonsohn's definition of d33 as the effect the original study had 33%
  power to detect. One alpha for both had made a stricter replication
  smaller (38 rather than 96 per group at .005 for an original of 20 per
  group).
- **What a result claims (0.47.2):** the result, the choice note and the
  Labs sentence say that a result below d33 means a study the size of the
  original could not reliably have detected an effect that small, not
  that the original was a false positive (Simonsohn, 2015, p. 567), and
  that it bears on the original only as far as the replication recreated
  its conditions (manipulation, its strength, measurement, sample). "How
  sure can you be?" shows the power if the true effect is a quarter, half
  or three quarters of d33, since the plan assumes exactly 0. The "about
  2.5 times" rule of thumb is named once, as Simonsohn's, beside the
  computed ratio.


## 2026-11-08 · The review's checks, kept for releases

- **Decided with the review (7 November 2026):** keep the review's
  property checks over every example spec and its run of every card in a
  browser, so they can be rerun before each release (`next.md`, R14).
- **Where:** `scripts/release-checks/` (the property checks, in R) and
  `app/routing/walkthroughs/every-card.js` with
  `every-card-list.R` (the browser run, beside the other Playwright
  scripts). Both exit with status 1 on any problem; how to run them is
  in `repository-protection.md`, "Checks before a release".
- **Not in CI:** each takes one to two hours, and the full validation run
  already covers the published values. A test in the app suite runs the
  property checks on one formula design and writes the card list, so
  neither script falls out of step with the engine or the forms
  unnoticed.
- **Changed from the review's versions:** the browser run opens folded
  sections before filling a field and doesn't count the Bayes factor
  box, which stays empty until asked for, as a blank output; its
  thirteen "blank" findings in the review were that box.


## 2026-11-08 · Labs: a replication planner

- **Decided (8 November 2026):** build a replication planner, with its
  Bayesian goals, as its own Labs tool rather than a design card: a
  replication is a set of decisions (what counts as success, how far to
  trust the original's effect, how the new study differs), not one test.
  It comes after the pre-replication notes (Karhulahti et al., 2025),
  which stay their own tool and decide whether to replicate at all; the
  planner reads their study and smallest effect and includes the notes in
  its write-up, and is not offered when the notes end at "not worth
  replicating". It is in four sections that can be filled in any order
  and saved to a file, since a replication is rarely planned in one sitting.
- **Ways in:** "Replicate a published finding" on the start screen's aim
  question, the notes' "go ahead" and "redesign" outcomes, and the main
  route's signpost beside a previous study as the effect's source.
- **Goals:** Anderson and Maxwell's (2016) goals beyond significance, each
  planned with BayesRepDesign (Pawel, Consonni & Held, 2026): a
  significant result in the original's direction, a significant pooled
  estimate, agreement with the original, the replication and sceptical
  Bayes factors, and showing the effect is too small to matter (TOST,
  planned for no effect); small telescopes is the card's own calculation.
  ReplicationSuccess (Held and colleagues) was the other candidate; it
  adds the sceptical p-value, which BayesRepDesign also has (`ssdPs()`),
  so one package covers every goal. The sceptical p-value is left out
  for now: it is rarely used in psychology, and each goal shown needs
  words that explain it.
- **Three beliefs, side by side:** every goal is shown under the original
  estimate as reported, with its uncertainty, and shrunk towards zero
  (BayesRepDesign's conditional, predictive and empirical Bayes design
  priors), so the table shows how much the answer rests on trusting the
  original. The write-up's default belief is "with its uncertainty",
  following the paper's argument that ignoring the original's uncertainty
  makes replications too small; "as reported" stays for comparison with
  the usual power analysis.
- **Variation between studies:** none, or Kenny and Judd's (2019)
  representative 0.05, 0.125 and 0.20 in d, for the uncertain and shrunk
  beliefs. None stays the starting value here, so the planner's first
  table matches the usual analysis; the note under the field gives Kenny
  and Judd's argument that zero should not be the default. Whether to
  start at a non-zero value is the maintainer's call (the heterogeneity
  option for the t-test cards is the next queue item).
- **The normal approximation:** BayesRepDesign's model is normal, so the
  significance goal under "as reported" asks for slightly fewer people
  than the t-test cards (66 against 68 for d = 0.7); stated in
  `conventions.md`, "Replication planner (Labs)", on the result and in
  the methods paragraph.

## 2026-11-08 · Effects that vary between studies, on the t-test cards

- **Decided (8 November 2026):** the one-sample, two-group and paired
  t-test cards take an optional "how much might the true effect vary
  between studies", an SD in d (d_z for pairs), following Kenny and Judd
  (2019): a power analysis that assumes the new study's true effect is
  exactly the planned one ignores the variation between labs, samples
  and procedures, and Kenny and Judd show it changes the sample size
  needed (352 in total for 80% power at d = 0.3 with none, 830 with
  their "large" 0.20).
- **Method:** Kenny and Judd's published formula, not a simulation: no
  package computes power averaged over a normal distribution of true
  effects for a t-test (BayesRepDesign does it on a normal model for a
  replication of a given original, which is the Labs planner's job, not a
  new study's). Their paper notes that a conventional power program gives
  their answer when given the effective significance level and the
  adjusted effect, so powerkit calls pwr that way and writes no
  noncentral-t maths of its own. Checked against their worked example,
  their appendix function and an independent simulation
  (`conventions.md`, "Effects that vary between studies").
- **Scope:** Student's t-test, or Welch's with equal SDs (whose power then
  equals Student's on the card's own backend), for power, the sample size
  and the smallest detectable effect. Refused in plain words with rank
  tests, Bayes factors, simulation, unequal SDs and small telescopes
  (which plans for no effect). The other cards follow if it is useful.
- **Starting value (the maintainer's decision, 8 November 2026):** 0.05,
  Kenny and Judd's small variation, following their argument that zero
  should not be the default; emptying the field gives the usual analysis.
  It is Departure 23 (`conventions.md`), shown on the result whenever the
  variation is above 0 and stated in the methods paragraph: 376 people
  against 352 for d = 0.3 at 80% power. The field is hidden where the
  formula doesn't apply (rank tests, Bayes factors, minimum-effect tests,
  simulation, small telescopes, a justified alpha, the power curve), so
  those plans are unchanged; Welch's test with unequal SDs is refused in
  plain words, asking the user to empty the field.


## 2026-11-08 · Correlations that vary between studies, and the range on the result

- **Decided (8 November 2026):** the correlation card (E4) takes an
  optional "how much might the true correlation vary between studies",
  an SD on Fisher's z, following McShane and Böckenholt (2014), whose
  Appendix B gives power when the estimate's variance is its sampling
  variance plus the between-study variance. On Fisher's z the sampling
  variance is 1 / (n - 3), and powerkit gives pwr's `pwr.r.test()` the
  significance level and correlation that scale both its critical z and
  its z for r by q = se0 / sqrt(se0^2 + tau^2), the analogue of Kenny and
  Judd's effective alpha and adjusted effect, so no new maths beyond the
  scaling is written. Checked against the model written out directly and
  an independent simulation (`conventions.md`, "Correlations that vary
  between studies").
- **Starting value (the maintainer's decision, 8 November 2026):** 0.025,
  Kenny and Judd's rule for small variation (25% of a small effect,
  based on past meta-analyses and replication projects) applied to
  r = .1, for the same reasons as the t-tests' 0.05. It is Departure 24.
- **The range (the maintainer's decision, 8 November 2026):** a single
  starting value risks becoming a number copied without thought, as a
  "medium" effect has. So the t-test and correlation results also show
  the goal's answer with no, small, medium and large variation and with
  the value entered, and the field's help says that a meta-analysis's
  estimate of tau for the effect is better evidence than any of them.
- **Not yet on other cards:** two proportions, regression and ANOVA have
  no published power formula of this kind that a backend package can be
  given in the same way. McShane and Böckenholt (2014) define the
  variation per condition, not on the effect, and their 2016
  power-calibrated effect size plans for uncertainty about the effect
  rather than variation between studies. Each needs its own method
  choice, so they are not added here.

## 2026-11-08 · Bayes mode: an opt-in switch, Bayes factor versions first, a design prior by default

- **Decided (8 November 2026):** an opt-in "Bayes mode" switch on the start
  screen, for researchers who will analyse with Bayes factors. It keeps the
  5 November 2026 decision not to ask everyone "p-values or Bayes factors?":
  the switch is off unless chosen, and is kept for the browser tab only.
- **What it does:** every card with a Bayes factor version opens its input
  screen with that version chosen (the test version's note says why, and
  any other version can still be picked); a card without one says so
  before the input screen. Results already lead with the chance of strong
  evidence for an effect, strong evidence for none and misleading
  evidence, so they are unchanged.
- **A design prior by default (the maintainer's decision):** in Bayes mode
  every "how unsure you are" field starts empty, so the plan waits for the
  user's own SD and averages over the effects they think plausible
  (assurance; O'Hagan, Stevens & Campbell, 2005). powerkit suggests no
  value, as on the results screen, because any default SD would be one
  more convention; 0 still plans for exactly the value entered. Recorded
  under Departure 15 in `conventions.md`.
- **Still to come (`next.md`):** goals without a threshold (a posterior
  interval's width, or a region of practical equivalence), once a package
  that plans them has been checked, and Bayesian wording in methods
  paragraphs and scripts. Bayesian replication goals are in the Labs
  replication planner.

## 2026-11-08 · Bayesian write-ups, and a write-up for plans that report both

- **Decided (8 November 2026):** the methods paragraph and plain-words
  version of every Bayes factor result are worded as a Bayes factor
  design analysis (Schönbrodt & Wagenmakers, 2018), not as a power
  analysis with words swapped. The paragraph names the analysis prior
  (the prior the Bayes factor is computed with) and the design prior (the
  belief about the true effect the plan averages over) separately; says
  whether the design prior is a point or spread, and that a spread one
  gives assurance (O'Hagan, Stevens & Campbell, 2005); gives the
  probability of strong evidence for the effect, and, if there were no
  effect, of strong evidence for its absence and of misleading evidence;
  and speaks in the third person, as a paper does.
- **Both together:** a p-value plan with "Add a Bayes factor?" opened now
  gets a "Write-up for both": the card's own methods paragraph, then the
  Bayes factor as the pre-stated secondary analysis (its test and prior,
  the evidence thresholds, which analysis decides if they disagree, the
  probabilities at the planned size, how often both find the effect for
  the t-tests, and the size needed for both), with a full and a
  plain-words version. It uses the companion's numbers only; nothing new
  is computed.
- **Left for now:** goals without a Bayes factor threshold (next.md item
  20), at the maintainer's request.


## 2026-11-08 · Precision planning with assurance, and mediation's planned interval

- **Decided (8 November 2026):** on MBESS's routes of the precision card
  (d, a standardised mean, a standardised regression coefficient), the
  target width carries an assurance by default: the chance that the
  interval is no wider than the target. Its value starts empty, as target
  power does, with an optional reason. "Only on average", MBESS's
  expected width, stays as a choice. The result compares 80%, 90% and
  95%. Recorded as Departure 25 (`conventions.md`). Built 9 November 2026.
- **Mediation:** the planned test stays the Monte Carlo interval, because
  a bootstrap in every simulated study is too slow to plan with. Every
  mediation result and methods paragraph says that PROCESS reports a
  percentile bootstrap interval by default (Known difference 14). The
  `mediation_crosscheck` validation chunk measures the difference for
  simple mediation.
- **Why:** an expected width is an average, so about half of the studies
  planned for it get a wider interval. And a plan that never says its
  test differs from the usual analysis diverges silently (CLAUDE.md).

## 2026-11-08 · Conventional values start empty

- **Decided (8 November 2026):** the significance level (0.05 on every
  card) and the Bayes factor threshold (10 on 15 cards) start empty, as
  target power does. A button beside each fills in the usual value in one
  click, and an optional reason goes into the methods paragraph. With no
  reason, the paragraph states the value alone ("α = .05"). It never says
  that no reason was given. The analysis priors keep their software's
  defaults (JASP's and bfpwr's), with a short question beside each on
  whether the default fits the field. Built 9 November 2026.
- **Why:** a filled-in convention is chosen without anyone choosing it.
  One click keeps the work small, while the choice stays the user's.

## 2026-11-09 · Whole-study planning: a planning document

- **What:** the whole-study result offers a planning document as the
  cards do (PDF by the browser's print, Word, Markdown), from the same
  Markdown: every analysis with its role, power and interval, the claim
  and its joint power, the population assumed, the values it implies for
  each analysis's own screen, Departure 13 in words, the full methods
  paragraph, the reproducibility record (seed, number of simulated
  studies, spec hash, check run, R and package versions) and, in full,
  the script `export_whole_study_script()` writes for the spec that was
  run, so the document alone reproduces its numbers.
- **Before the statistician's check:** offered now, because the document
  only gathers what the result already shows, and the result is already
  marked experimental. Its first page says the method has not been
  checked and that the numbers come from the quick look, with their
  Monte Carlo margin, and points to the full-run script for numbers to
  report.
- **Code in documents:** the printed page escapes every "<" before
  commonmark runs, so text a user typed can't become markup; inside code,
  commonmark escaped the "&" again and an R script's `<-` read as
  `&lt;-`. That second escape is undone inside `<code>` only, which keeps
  the text escaped. Word keeps a code block's lines apart with line breaks.

## 2026-11-09 · Preparing the engine for CRAN

- **Decided (9 November 2026):** prepare the engine for a CRAN release,
  and move every backend that only some designs use from Imports to
  Suggests in one pull request. This replaces the rule of 7 November 2026
  that a backend moves only when a pull request next touches its card
  (`dependency-footprint.md`), which would have taken months. The
  maintainer address in `DESCRIPTION` is one the maintainer reads, since
  CRAN writes to it when a change in another package breaks powerkit.
- **Why:** every package the engine uses is already on CRAN, so nothing
  blocks a release, but `R CMD check --as-cran` reported "Imports includes
  55 non-default packages" and asks for as many as possible to be used
  conditionally: if any package in Imports leaves CRAN, so does powerkit.
  A CRAN release lets researchers install powerkit with one line and cite
  a fixed version, and gets it checked on every R version CRAN tests.
- **How:** 30 packages moved (25 non-base Imports remain). Each run
  checks the packages its backend lists before calling any of them
  (`need_packages()`), because a simulation that counted a failed call as
  a failed replication would give a wrong power rather than an error; a
  missing package stops the run with a plain message naming what to
  install. The online app's manifest includes every Suggests package
  through `app/routing/optional-packages.R`, checked against
  `DESCRIPTION` by `test-repo-consistency.R`. On CRAN, `tests/testthat.R`
  runs a quick set of test files, since the full suite takes hours of
  simulation; GitHub's checks run every file. With the moved packages
  uninstalled, every example spec that could use one either ran or
  stopped with the missing-package message, and `R CMD check --as-cran`
  (with the examples in `\donttest{}` and the CRAN test set) passed, apart
  from the notes a first submission always gets.
- **When to submit** is a queue item (`next.md`); the recommendation is
  the 1.0.0 release.

## 2026-11-10 · Broad first-release scope and evidence

Aim for more than 99% of primary quantitative analyses in a defined,
representative psychology benchmark, including complex challenge cases.
Powerkit remains a general research tool. This is a target, not measured
coverage or a reason to narrow the benchmark after failures. Implementation,
case-specific evidence, whole-study claims and usable completion are
separate assessments. Source choices are generated for discovery; the
existing evidence registry remains authoritative. The benchmark and release
gates are in [v1-support-plan.md](v1-support-plan.md); P0 audits and
investigation of the two recurring failures lead next.md.


## 2026-11-10 · Explicit variation scenarios, usual power first

The maintainer approved starting new ordinary t-test and Pearson correlation
plans with between-study variation empty. The earlier nonzero defaults
(Departures 23 and 24) changed the meaning of the reported power without an
intentional choice. Variation remains supported and important to examine;
zero is not asserted to be universally realistic. Nonzero entries average
significance across differing true effects and can raise or lower the answer.
They are not automatic protection against underpowering at the entered effect.
Saved values and the existing engine calculations are retained.

The smaller/larger-effect comparison stays prominent and now displays power
at the actual analysed sample size for each assumption, using the existing
engine, without interpolating from the plotted grid. No variation magnitude
or alternative effect is selected on the researcher's behalf.


## 2026-11-10 · Match mediation planning to the intended analysis

The maintainer asked for both ordinary mediation and PROCESS-style
planning. The forms expose estimator and interval together: existing ML
Monte Carlo (default), existing ML percentile bootstrap, and explicit OLS
casewise percentile bootstrap. PROCESS is a mediation workflow rather than
a different design. Use power4mome's documented lm route, not a new power
formula. Keep selected settings in the result, methods, saved plan and
standalone script. OLS bootstrap starts at 5,000 resamples unless the user
provides a count; existing method defaults and saved specifications retain
their meaning. The scope is complete independent observations in the
displayed supported models, not every PROCESS option or direct software
equivalence. Paired independent regression checks, null calibration and
an archived PROCESS reference are separate evidence requirements; no
whole-card validation status is promoted by implementation alone.

## 10 November 2026 — conventional names in compact mode

With Explanations off, analysis and family headings use curated conventional
names without instructional suffixes or duplicate plain-language subtitles.
Explicit technical_name/technical_label metadata preserves the detailed
documentation and search aliases. Cards, forms and recent entries share
the same display names; old recent entries resolve names from the current
catalogue. Common method choices use short test names, with assumptions
and implementation details in guidance rather than the label. Selected
method identifiers, stored studies, calculations, status and scientific
warning visibility are unchanged. Explanations remain on by default.

## 10 November 2026 — restrict crossover guidance to the actual model

The ordinary paired card does not estimate period, sequence or carry-over
terms. Remove the claim that an adjusted crossover costs just one df and
is therefore a close approximation. State the restriction on both the
paired and mixed cards and input screens, and in the paired methods text.
No new crossover capability or numeric adjustment is introduced. A
dedicated model remains queued. Dwan et al. (2019), verified in refs.bib,
distinguish the simple paired analysis's assumptions from other crossover
analyses.

### Planning safeguards, 10 November 2026

Use the existing sufficient unknown-dependence target for new all-required-test
plans; independent significance decisions require an explicit choice. Preserve
historical saved calculations. Surface selected-setting evidence before
calculation and known corrected-ANOVA limitations throughout the workflow.
Offer matched fixed-N checks for approximate interaction sensitivity,
exact-data corrected ANOVA and simulated corrected-count sample sizes.
The four independent fitted-N count checks are archived, including shortfalls:
a fitted search and its interval must not imply a guaranteed attained power.

### Pre-sharing input and result clarity, 10 November 2026

Known numerical-method limitations must appear when the affected method/type
is selected, even while effect or sample-size inputs are incomplete, and
precede the result headline. Preserve the same limitations in exported text.
An explicit 80% target-power shortcut does not prefill the target or choose
an effect assumption. Explain the existing paired change-score-SD route when
the correlation is unavailable. This round changes no statistical formula
or analysis default and does not close the scientific validation requirements.

### Pre-tester review fixes, 11 November 2026

Group sizes given as a decimal ratio are planned as the simplest whole
split that rounds to the ratio as typed when the exact split would move the
total in steps above 50 (0.67 as 2:3); the result and write-up state the
split used. This replaces "always honour the typed ratio exactly", which
returned up to a full step too many people. A search over rounded group
sizes at every total is queued in `next.md`. Non-inferiority t-tests are
planned as the one-sided t-test of the difference against the margin (a
central-t null), the test researchers run, not pwrss's noncentral-null
`margin`; minimum-effect tests keep pwrss's form (Known difference 10; changed 12 November 2026, see below)
until that is decided separately. A search that cannot reach the target
because power does not rise with n says so.

Saving, the R script and the write-up no longer require a written reason
for the effect size: a required text box produces filler, and a blocked
export stops a plan being shared for criticism. The write-up states "No
justification for the effect size was recorded." instead. Explanations
stay on by default once the basic screens are cut to about 450 words. The
alpha box stays empty by default and the result is to show what another
level would cost. A Bonferroni option for related tests is to be offered
under separate claims. Prototype warnings stay, with one line for testers
on the start screen. Between-study variation stays, folded. The claim
setting stays folded for this round.

An effect size taken from a convention can be recorded as one
(`effect_justification.type = "convention"`), with advice that it is not
evidence about the effect: without it, a researcher using Cohen's
benchmarks had to record the value as a smallest effect of interest.
Finding the smallest detectable effect asks for no effect-size source.


### Sphericity correction by default, 11 November 2026

When a repeated-measures design's SDs or correlations are entered as
different, the app plans for the Greenhouse-Geisser corrected F test
unless the user chooses Huynh-Feldt or none (Departure 26 in
`conventions.md`). The earlier default, no correction, followed
Superpower's argument default, but the uncorrected test is not valid once
sphericity fails: in the review's example it rejected a true null 6.7% of
the time at alpha = .05, and its power (80.5%) was shown beside no warning.
"None" stays as a choice and carries a warning. The corrected power from
Superpower's exact data set is itself an approximation (a few points off
in either direction in the two recorded checks), which the result states
and the simulation route checks; the open mixed-design discrepancy in
`validation-log.md` is unchanged by this.

### Exact method for the correlation, 12 November 2026

A Pearson correlation is planned from the exact distribution of r (pwrss's
`power.exact.onecor()`), G\*Power's default, with pwr's Fisher's z as an
option (`options > correlation_formula`). This reverses the decision of 17
October 2026 to keep Fisher's z (Departure 10, now retired). That decision
rested on the two methods agreeing within 0.004 in power for r = .3 to .5;
outside that range they do not (r = .9, N = 6: 77.2% against 81.6%), the
exact method is in a package powerkit already calls, and a researcher
comparing powerkit with G\*Power met the difference on the first
correlation tried (85 against 84 for r = .3). A correlation that varies
between studies stays on Fisher's z, where McShane and Bockenholt's method
is defined, and its comparisons with no variation are made on the same
scale. The Labs power picture still draws Fisher's z curves.


### Significance level: the usual level labelled, two stricter ones beside it, 12 November 2026

The significance level stays empty on every card, with 0.05 one click
away and labelled as the usual level, as most studies in the behavioural and social sciences and their
readers use it. 0.01 and 0.005 sit beside it, with one line on when they
fit (many tests, or a surprising claim that needs stronger evidence), and
formula-based results show the sample size at all three. Three equal
buttons were considered and not adopted: they would suggest the three are
equally common, which would confuse more than it informs.

### Minimum-effect tests planned as the shifted t-test, 12 November 2026

The minimum-effect test versions of the one-sample, paired and two-group
t-test cards are planned as the test researchers run: a t-test of the
difference against the smallest effect of interest held fixed in the
outcome's own units (`t.test(mu = margin)`, TOSTER's
`t_TOST(hypothesis = "MET")`), a central t shifted by the margin. pwrss
computes its power when given the effect minus the margin, as for
non-inferiority since 11 November 2026. pwrss's own `margin` argument,
used until now, tests a margin held fixed in SD units and has slightly
less power (Known difference 10, now retired): for d = 0.5, a margin of
0.2 and 80% power it asked for 282 people where 278 are enough. A
two-sided test adds the small far tail from pwr's one-sided t-test, which
pwrss's one-sided test cannot give.

### The claim in view, with a correction for related tests, 12 November 2026

The claim question ("How many tests does your conclusion rest on?") moves
from Settings into the study section of every input screen, starting at
one test. It carries powerkit's position on multiple testing, which the
usual tools never ask about, and folded away it was rarely seen. A fifth
choice, several claims from a related group of tests corrected as a group
(Bonferroni), lets a researcher who holds the error-statistical view
(Mayo, 2018) act on it; the default for separate claims stays
uncorrected (Rubin, 2021), and both views are stated on the screen.
Screens opened from a study plan say the plan sets the claim.

### Simple mediation: a quick estimate first, the simulation for the report, 12 November 2026

The simple mediation screens (one mediator, X a score or two groups) start
on a quick estimate: the joint-significance test (both paths significant),
with power from pwrss's `power.z.mediation(method = "joint")` formula. It
is instant and gives a sample size, where the simulated Monte Carlo
interval needs about 12 minutes for power at one N and an R script for a
sample size. A researcher planning a study could otherwise get no number
in the app at all. The result says at the top that it is an estimate for
planning, how optimistic it is (with paths of .3 and N = 100: 75.0%,
against 72.4% for a simulation of the joint test with regressions and
71.1% for the simulated Monte Carlo interval), and how to get the number
to report: choose a simulated method. pwrss's default test, Sobel's, was
not used: it is much further from the simulated interval (58.3% at the
same settings). powerkit passes R-squared of Y with the 2 a b c'
term that pwrss's default leaves out (docs/upstream-questions.md).
Parallel, serial and moderated mediation keep the simulated methods only.

### Bayes factors: a switch where analyses are chosen, not a mode on the start screen, 12 November 2026

The "Bayes mode" switch on the start screen never showed which analyses
have a Bayes factor version (15 of 77), so a researcher found out card by
card. The switch, now "I'll analyse with Bayes factors", sits at the top
of "I know my analysis", where turning it on lists only those 15 designs
with the count, and on the first question of "Help me choose", whose end
card says whether the design has a Bayes factor version. What it does to
a card is unchanged: the input screen opens on the Bayes factor version
and asks how unsure the user is about the effect. A filter alone was
considered and not adopted: it would leave cards opening on the p-value
version and give "Help me choose" no way to plan with Bayes factors.

### Replication: a plan around the design's own card, and the original's design asked first, 12 November 2026

"Replicate a published finding" in the design finder went straight to the
Labs replication planner, which covers four designs (two groups, one
sample, pairs and a correlation). A researcher replicating any of the
other designs, such as a factorial ANOVA, a regression, a mediation or a
mixed model, reached a dead end. A replication needs two things: the
power analysis for the original's design, which only that design's card
can do, and a replication layer (scepticism about the published effect,
a goal, how the replication differs, and a write-up). The replication
planner is therefore to become a replication plan that wraps the card,
in the way the study plan does:

- The replication plan replaces the Labs planner as the way in; Labs
  keeps no separate replication tool once the plan exists.
- The goals table (BayesRepDesign; Pawel, Consonni & Held, 2026) is
  extended to any design whose focal effect is one number, from its
  estimate and standard error. The replication's standard error is the
  original's scaled by the square root of the ratio of sample sizes,
  which assumes the replication copies the original's design; for the
  four designs with an exact entry it must reproduce the existing table.
  A source for the scaling is to be checked in the package documentation
  before one is cited.
- All three beliefs about the true effect stay in view, with the shrunk
  belief first, because a published effect has been through selection.
- An original analysed with a Bayes factor is entered as the Bayes factor
  and the sample size, and converted to t with BayesFactor; a posterior
  is used as the estimate only when the original's prior was vague or a
  default.

The first step ships now: the finder's replicate aim asks the original's
design like any other aim. The four designs the planner covers are offered
it from their card, on the same design; every other card says it plans
the replication for a significant result again, and the input screen
starts with the effect's source as an earlier study. The other steps are
queue items in `next.md`.

### Welch's t-test: a critical effect size with equal groups, 12 November 2026

Perugini et al.'s (2025) critical effect size is defined for Student's
t-test. With equal groups, Welch's t equals Student's t whenever the two
groups' observed SDs are equal, and Satterthwaite's degrees of freedom
then equal n1 + n2 - 2, so the critical observed d is Student's exactly
under that condition. powerkit now reports it for Welch's test with equal
groups, stated as holding at equal observed SDs (with unequal observed
SDs it is a little different); a test checks that `t.test()`'s Welch
p-value at that observed d is alpha. With unequal groups Satterthwaite's
df differs from Student's even at equal SDs, so none is reported. The
smallest-effect result now gives the critical effect beside it, because
"the smallest effect you could detect" is often read as the smallest
result that would be significant.

### ANCOVA: Shieh's method shown as a difference from G*Power, 12 November 2026

The ANCOVA card plans with Shieh's (2020) method, which treats the
covariate as random; G*Power treats it as fixed and gives a slightly
smaller sample size. This was recorded in conventions.md but not shown on
the result. It is now Known difference 15, shown on every ANCOVA result
and in the methods paragraph. Shieh's method stays the default: in most
studies the covariate (such as a before score) is measured on people as
they come, not fixed by design.

### Routes say what their card can't do, 12 November 2026

A route through the design finder carries the user's answers (the aim,
the outcome, the number of measurements) to a card. Where the card can't
hold an answer, it now says so at the top, names the answer, and says
where to go, and is headed "The closest analysis powerkit has" rather
than "The analysis that fits your answers". This covers the equivalence
aim on cards without an equivalence test, the equivalence card for
designs it doesn't cover, non-score outcomes on score-only cards, and
Bayes factors on "Plan my whole study". Counts and ordered categories over
many trials now reach the repeated counts and ratings card (E75), whose
design they are. Building equivalence or other outcomes into those cards
is separate work; the note is the minimum so that no route drops an
answer silently.

### Tables of means entered in a labelled grid, 12 November 2026

Cards whose effect is a pattern of means, SDs or proportions across
groups and outcomes, conditions or factor levels asked for it as text,
one line per row and one number per column, with the order of rows set
out in the label. That is hard to follow and easy to get wrong in the
order. Each such table is now a grid: its rows and columns are named
from the levels the user has already typed (a count such as 3 gives
Group 1 to Group 3, as elsewhere), combinations of two factors are rows
named "first × second", and each box takes one number. An example shows
a filled grid, and one line says why powerkit asks for means: they can be
justified from earlier studies or from the difference that would matter,
and powerkit works out the effect size from them, where a single effect
size such as f or Pillai's V hides which differences it assumes. The
grid writes into the same text value as before, so checks, saved work,
drafts and exports are unchanged, and "Type it as text instead" shows the
text box for pasting. Means stay the default. Where a card already
takes one overall effect size (Cohen's w on the chi-square card, partial
eta-squared on the ANOVA and ANCOVA cards), a link beside the grid
switches to it; until now it was a choice under "Units of the means".
Cards without one (MANOVA, the within-participants factorial and the
logistic factorial) are separate work.

### MANOVA: Pillai's V as an alternative to the means, 12 November 2026

The MANOVA card asked only for each group's means on each outcome, with
the outcomes' SDs and correlation, because its power for three or more
groups was simulated and a simulation needs a population. Researchers
coming from G\*Power have a single effect size, Pillai's V, and no way to
use it. The card now offers "As an effect size: Pillai's V, as in
G\*Power" beside the means (and as a link beside the grid). Power is then
computed by the published formula G\*Power uses (Faul, Erdfelder, Lang &
Buchner, 2007, Table 5: Pillai's V with the O'Brien and Shieh algorithm
that paper recommends over Muller and Peterson's, f^2(V) = V / (s - V),
noncentrality N s f^2(V)), under CLAUDE.md's rule on published
closed-form results. It agrees with Spower's simulation of the same
MANOVA from means whose population V is known, and with two groups it
equals the exact Hotelling's T-squared. Means stay the default: they
show which outcomes are expected to differ and can be justified from
earlier studies, where one V hides the pattern it assumes and a
published V is a biased estimate, as the field's help says. The
smallest detectable V is available in the engine; the card doesn't offer
that goal yet, because the means route has none.


### Choosing an analysis: fewer screens and calmer cards, 12 November 2026

A design review found that "Help me choose" took seven screens to reach
the independent-samples t-test, the commonest design, and that "I know my
analysis" read as a long ladder of groups. Five changes, none of which
changes where any answer leads:

- For people measured once, "How many things did you vary or compare?"
  (F1) now also asks how many groups, under "One thing", and offers the
  several-outcomes designs (E59, E60) under "Several outcomes at once".
  F2 is no longer a screen of its own for them, so the t-test, one-way
  ANOVA and MANOVA routes take one question fewer. People measured twice
  or more still answer "One" and go on as before (F2 is answered by S3).
- On the aim screen, "Test a prediction" is one wide card at the top and
  the other aims sit under "Or, if your study aims to…". The line
  warning that four screening questions come first is gone. A "Question
  N of M" count was tried and left out: the questions still to come
  range from one to eleven at the start and from one to four even at F1,
  so no honest total could be given.
- Question cards align their words at the top, a card under the pointer
  when a screen opens doesn't light up until the pointer moves (it read
  as already chosen), and the answers trail shows the answers only, with
  each question in the chip's tooltip and accessible name.
- The analysis list shows its groups in two columns on a wide screen,
  and its two dashed boxes ("None of these fit", "Not sure which?") are
  one closing line with both links.
- The search matches the names researchers use: "Cohen's f" and
  "cohens f" match each other, and the ANOVA cards, the regression card
  (f squared, R squared change, hierarchical regression), the chi-square
  card and the two comparisons of correlations carry those words. The
  mediation cards say "mediator", not "go-between".

### The input form: the goal as buttons, named answers still needed, one card style, 12 November 2026

The same design review found that the form's deciding question ("What
do you want to find out?") was a "Choose one" menu of long sentences,
that the bar counted the answers still needed without naming them, that
the effect section used four box styles, and that with explanations off
some info buttons stood on lines of their own. Changes:

- The goal and the test's direction are rows of buttons, each with a
  short title ("Sample size", "Power", "Smallest detectable effect";
  "Positive only", "Negative only", "Either direction") over the
  choice's full wording (R/choice-buttons.R). The menu stays underneath
  as the value the server reads, so drafts, checks and exports are
  unchanged, and a choice hidden by another answer leaves the buttons
  too. Every goal is shown; the review's "More goals" fold was not
  needed with five short buttons.
- The bar names the first answers still needed ("Still needed: your
  goal, significance level and 3 more") and its link goes to the first
  one.
- The effect and its source are white cards like every other group;
  blue borders are kept for focus and the chosen answer. "Don't know
  what effect to expect?" and "Not sure what number to put here?" are
  quiet lines rather than coloured panels.
- With explanations off, an info button that is not beside a field's
  label is a small link naming what it explains ("Hypothesis",
  "What this planning goal means"), not a bare button on its own line.
- The settings line uses short names ("Group 2 / group 1: 1 · Dropout:
  none · Seed: 1 · Change").

The review's other form findings (one line of help per field, D-11;
f-squared for regression, C-07) are separate changes.

### Multiple regression given by Cohen's f-squared, 12 November 2026

G*Power's multiple regression asks for Cohen's f-squared; the regression
card asked for R-squared values only (R-squared, R-squared with and
without the tested predictors, or a predictor's partial R-squared), so a
researcher with f-squared had to work them out. The card now offers "As
Cohen's f-squared, as in G*Power" for the sample size and the power. The
engine converts it, as it converts the other effect sizes given in
another form, with the effectsize package's f2_to_eta2() (f^2 / (1 +
f^2)): R-squared against 0, the partial R-squared of one predictor, and
for a tested set the R-squared with all the predictors given the
R-squared without them, R2_full = R2_reduced + partial (1 - R2_reduced),
so that (R2_full - R2_reduced) / (1 - R2_full) is the f-squared given.
The result and the write-up show the conversion. The power is the same
as for the R-squared values that give that f-squared, and equals the
noncentral F power with lambda = f^2 N
(engine/tests/testthat/test-effect-conversion-f2.R).

### The result said once, 12 November 2026

The result's answer card repeated the answer three or four times (the
figure, the headline, an "In plain words" paragraph, the comparison
sentences and the power at the whole sample size), in alternating dark
and grey text. It now shows the figure, then one sentence with its
plain reading ("If the true effect is the one you entered, about 8 in
10 studies like this would get a significant result"), then the sample
size at 80%, 90% and 95% power and at alpha .05, .01 and .005 as two
small tables with the level used marked, then one smaller "Details"
paragraph (the usual tool's answer, the power reached, the effect
size's source, how the number was found), then the notes. The plain
reading is part of the answer and is shown whether explanations are on
or off. "How it was calculated" keeps the checks and the differences
from the usual tools in view, as the conventions rule requires, and
puts the values and seed, the technical details, the versions and the
spec file under one "Technical records" fold. The R script is the
main download; the planning document, project file and citations are
equal buttons beside it, each explained in one line. After calculating,
focus moves to the "Your result" heading, so a screen reader starts at
the answer.

### One line of help per field, 12 November 2026

A field carried up to four layers of help, all in view: a prompt, a
paragraph of help, a "What this means and where to find it" fold, a line
on its starting value, and an optional reason box with its own help. Each
field now shows its label, its input and one line: its prompt where it
has one, otherwise the first sentence of its help. Everything else (the
rest of the help, the input guide, the starting value's source) opens
from an info button beside the label, closed to start with whether
explanations are on or off; with explanations off the line folds too.
The optional reasons for the write-up ("Why this significance level",
"Why this target power" and the like) are one closed "Add a reason for
the write-up" line. The effect size's own reason stays in view, because
the write-up and saved files say when it is missing.

### The replication planner's simple answer first, 12 November 2026

The planner asked for a goal, three beliefs about the true effect and
several settings before showing any number, and its result was a table
of six goals by three beliefs. Most people planning a replication first
want the sample size for a significant result again, the goal the
planner's other goals (Anderson & Maxwell, 2016) are compared with.
Section 1 now ends with a button that plans straight from the original
study, using section 2's settings, and the result opens with one
sentence: the sample size for a significant result again in the
original's direction if the true effect is as large as reported, and if
it is shrunk towards zero. Both beliefs are given, not only the
reported one, because planning on a published effect as reported
usually underpowers a replication. The numbers are the table's own;
the table and the other goals follow, so nothing is hidden.

### Results sooner: a warmed process, and the answer before its comparison, 12 November 2026

Colleague testing timed formula answers at 6 to 12 seconds online and
ANOVA designs at about 35. Timing the app locally showed where the time
went. Each calculation runs in a fresh R process, and that process's
first spec check compiles the JSON schema in V8: 1.3 of the 1.4
seconds of a t-test's sample size. The ANOVA cards' sample-size search
was followed by two more (80%, 90% and 95% power, for the comparison
table), tripling the wait. The spare process now runs one small example
while idle, so the checker and Superpower are ready. A search that takes
more than a second shows its answer at once, and the comparison's
searches follow and fill in the table. Nothing in the numbers changes.
Welch's ANOVA, the default for one-way ANOVA, is simulated (about 11
seconds here for a sample size) because no package has a formula for its
power. A published approximation could make it instant, but that is a
method choice and is queued, not made here.

### Welch's ANOVA by Levy's approximation, 13 November 2026

Welch's F, the one-way ANOVA card's default test (Departure 22), was
simulated with Spower because no package powerkit uses gives its power
by formula: about 11 seconds for a sample size locally and several times
that online, with Monte Carlo error. Delacre, Leys, Mora and Lakens
(2019) give Welch's statistic and degrees of freedom but study power by
simulation only. Jan and Shieh (2014) compare two published
approximations to Welch's F's distribution under the alternative, Levy's
(1978) noncentral F and Luh and Guo's (2011), across mean patterns,
variance patterns and group sizes, find Levy's within .01 of simulated
power in every case, and recommend it for power and sample size, with
R code in their appendices. powerkit now uses it by default
(`backend-welch-anova.R`), under CLAUDE.md's rule for a closed-form
result from a published source where no package has one. It reproduces
the paper's Levy powers (Tables 1 and 2) to four decimals and the
paper's equal-group sample sizes, and agrees with Spower's simulation
and with separately generated `stats::oneway.test()` studies within .01
plus Monte Carlo error. The simulation stays available as "How power is
worked out: Simulation" on the card (`options > method`), for anyone who
wants the answer from repeated studies. The test planned for is the
same, so this is not a departure from the established tools (G*Power and
Superpower have no Welch's F).

### No AI assistant, 13 November 2026

The build guide's phase 7, an optional assistant that would turn a typed
description of a study into suggested design-finder answers, is dropped
from the plan, and the reserved `assistant/` folder is removed. powerkit
has two front doors: the design finder with its forms, and the full-model
builder. Reasons: the finder is deterministic (the same answers always
lead to the same form) and reaches every design, including rare ones,
from a description of the study; an assistant would send researchers'
unpublished study plans to a third-party service, add a running cost and
an API key to a public site, and need its own evaluation set to show it
picks the right design; and a suggested design or number from a language
model is a new kind of tool-supplied default, which powerkit's defaults
are meant to avoid. The design specification stays the only input the
engine reads, so a future front door of any kind would still go through
it and the confirmation screen.

## 2026-11-13 · Every change on main gets a version number

- **Why:** under the 7 November rule, notes waited on main until a batch
  closed, so the app could change while its version stayed the same.
  Someone checking whether a new build had arrived, or quoting a number
  from a result, could not tell two different states of the code apart.
- **Decided by the maintainer (13 November 2026):** every update changes at
  least the last number. Each pull request that writes a change note runs
  `scripts/close-batch.R` as its last commit before merging: `minor` for
  the first pull request of a batch of new features, `patch` for anything
  else. Main never holds notes without a number, and
  `test-repo-consistency.R` refuses a branch that leaves any.
- **What stays:** the note files (`engine/news.d/`,
  `app/routing/whats-new.d/`), the script, and the meaning of each part
  of the number. A batch still raises the middle number once.
- **Trade-off:** two pull requests open at once both set the version, so
  the second to merge redoes its close after catching up with main
  (`docs/adding-a-test.md`, "Change notes and version numbers"). The
  required checks already make it catch up, so the extra step is small.
  This replaces the 7 November entry's trade-off, under which results
  computed between closes recorded the previous number.

## 2026-11-13 · Several named study plans

- **Why:** the study plan was one unnamed list shown inside "Plan a power
  analysis". A researcher with several studies could keep only one plan,
  an analysis opened from a saved plan could not be opened again, and the
  plan read as part of the start page.
- **Decided by the maintainer (13 November 2026):** several named plans,
  kept in the browser and each saved as its own file or link (accounts
  stay rejected: powerkit stores nothing); a Study plans page of its own,
  reached from the top bar and `?page=plans`; every analysis opens again;
  "Download everything" for a plan and "Plan my whole study" starting a
  plan follow in later pull requests. Because the browser's copy can be
  cleared without warning, the app keeps asking for a saved file: each
  plan shows its save status, adding work says the plan is only in this
  browser, and the top bar marks unsaved plans.
- **Calls made in building it:** the page is a tab hidden from the tab
  row, so the tabs still fit one row on a phone; opening a plan file adds
  it, keeping a different version with the same id beside the existing
  one rather than replacing it; roles (primary, secondary, check) label
  analyses and change no number; plan files keep format version 1 with
  optional new fields, so the previous version still opens them.
- **Design:** `docs/saving-projects.md`, "Study plans".

### Repeated-measures correlation by its effective sample size, 13 November 2026

A within-person correlation (two scores measured together on several
occasions, as in diary, experience-sampling and physiology studies) is
planned on a new card, E76, by the method rmcorr's authors document
(Bakdash and Marusich, 2017): the repeated-measures correlation is a
partial correlation controlling for N - 1 person indicators, so its test
has the distribution of a Pearson correlation's at the effective sample
size N(k - 1) + 1. powerkit computes that by the exact distribution of r
(pwrss's `power.exact.onecor()`), as the correlation card does, rather
than by Fisher's z as in rmcorr's own example; the two differ by about
0.0002 in power. No new maths is written: the backend changes only the
sample size passed to pwrss. Simulated studies analysed by the
repeated-measures correlation's own regression (`lm(y ~ person + x)`)
agree within Monte Carlo error at three settings, and the Type I error
holds (`test-validation-rmcorr.R`). E41, relationships within people,
keeps within-person moderation and mediation (`next.md` item 2) and
points to E76 for the correlation; a new design-finder question (R2)
separates the two after "measured twice" or "many conditions".

### Yuen's trimmed-means t-tests on E2 and E3, 14 November 2026

Yuen's tests of trimmed means, offered by JASP as robust t-tests, are a
test version on the two-group and paired cards. WRS2's `yuen()` and
`yuend()` (Mair and Wilcox, 2020) test each simulated study, run by
Spower as powerkit's experiments `p_yuen()` and `p_yuend()`, since no
package gives the power of a trimmed-means test in closed form and its
power depends on the scores' shape. Trimming defaults to WRS2's 20%. The
two-group version takes the score shape and the SD ratio as the
Brunner-Munzel version does; the paired version asks for the correlation
between the two measurements (with no default), because it trims each
measurement separately and so its power depends on that correlation as
well as on d_z. Validation: simulated studies tested by Yuen's statistics
written out from their definitions agree within Monte Carlo error; the
Type I error holds with heavy tails, unequal spreads and unequal groups;
with no trimming the paired version matches pwr's exact power
(`test-validation-yuen.R`). Conventions: `docs/conventions.md`, "Yuen's
trimmed-means tests".
### Replication plans: a kind of study plan, 14 November 2026

The replication layer moves out of Labs into the study plans (queue item
23; `saving-projects.md`, "Replication plans"):

- A replication plan is a study plan with a `replication` record (the
  pre-replication notes' and the planner's fields, and the original's
  card). It is kept, saved, shared and downloaded as any study plan, and
  its analysis is the original's, planned on its own card. Labs keeps no
  replication tools; a note there starts a replication plan.
- On the card, each effect field is labelled ", as the original study
  reported it". The test is not preset: the card's note asks the
  researcher to choose the test the original used, because the
  original's test is known only from what they entered under "The
  original study" as free text, and a guessed preset would be silent.
- A plan with no analysis yet is saved as the Labs replication planner's
  file with the record and the plan's name beside it, so the previous
  version still opens it; files the Labs planner saved open as new
  replication plans.

### Bland-Altman limits of agreement on E69, 14 November 2026

The Bland-Altman limits of agreement, which JASP offers, are a fourth
question on the reliability card: whether two methods of measurement
agree closely enough to be used in place of each other. The researcher
gives the expected bias, the SD of the differences and the largest
difference that would not matter, and agreement is shown when both
limits, at the outer ends of their two-sided 1 - alpha confidence
intervals, lie within plus and minus it. powerkit simulates the analysis
(Spower, with SimplyAgree's `agreement_limit()` on each study), with MOVER
intervals by default and Bland and Altman's as an option; Lu et al.'s
(2016) formula, SimplyAgree's `blandPowerCurve()`, is a labelled quick
option. The formula approximates the analysis it plans for (several points
off, in either direction) and Bland and Altman's intervals are too narrow
in small samples, so planning for the simulated MOVER analysis is
Departure 27 (`docs/conventions.md`). In the app, power at a fixed sample
size runs on the card and a required sample size comes as an R script
(about 5 minutes on one core), the route other slow simulations take
(`forms.yaml`, `simulations > method_routes`, which now accepts several
test versions). Validation: `test-validation-agreement.R`.

The same review recorded, from de Winter (2026, *Quality & Quantity*), a
queue item for a permutation test on Welch's t as a test version on E2
(`next.md` item 28); Welch's t-test stays the default (Departure 21).

### Repeated counts, yes/no answers and ordered categories on E75, 14 November 2026

E75, the same people measured more than once with a count, a yes/no
answer or an answer in ordered categories, now calculates, by the method `next.md` named for it: a
generalised linear mixed model with a random intercept for each person,
`y ~ cond + (1 | person)`, simulated with simr as E33 does for yes/no
trials. People can be in every condition (before and after a programme)
or in one of them, measured several times; a count is Poisson or, when
counts vary more than a Poisson distribution allows, negative binomial
(the overdispersion k as on E28). simr cannot build or refit a negative
binomial mixed model, so that version is a Spower simulation of
powerkit's experiment `p_repeated_nb()`, fitted with lme4's `glmer.nb()`.
The test is the likelihood-ratio test of the conditions by default, as on
E63's yes/no version, with car's Wald chi-square test as the option.
Poisson stays the count default, since the person intercepts already let
people differ; the input screen says when to choose the negative binomial
model. Ordered categories are a cumulative link mixed model with the
logit link and proportional odds, ordinal's `clmm()`, in a Spower
simulation of `p_repeated_ordinal()`: the researcher gives a typical
person's share of answers in each category in the first condition and
each condition's odds ratio of a higher category, as on the
proportional-odds card for two groups (E29). Power at a fixed number of
people runs on the card; a required number comes as an R script. Two
groups measured more than once (a group-by-time interaction) and count
trials with stimulus variation stay in `next.md` item 1. Validation: `test-validation-glmm.R`. Conventions:
`docs/conventions.md`, "The same people measured more than once".

### Two or more groups measured more than once on E75, 14 November 2026

E75 now plans the group-by-time interaction for a count, yes/no or
ordered-categories outcome, the follow-up `next.md` named for it: two or
more groups of people (W, a between factor), each person measured in
every condition or on every occasion of X, analysed with
`y ~ group * cond + (1 | person)` and tested for the interaction of group
and condition (do the groups change differently?). The families, the
simulation routes (simr for Poisson and yes/no, Spower with
`glmer.nb()` or `clmm()` for negative binomial counts and ordered
categories) and the two tests are those of the one-group design; the
likelihood-ratio test against the additive model stays the default. The
researcher gives the expected count, chance of 'yes' or odds ratio of a
higher category in each group and condition, one row per group, and
powerkit solves for the fixed effects that reproduce them exactly. The
people are split equally between the groups. Validation:
`test-validation-glmm.R`, with four interaction cases against a
separately written simulation and the Type I error with both groups
changing by the same ratio. Conventions: `docs/conventions.md`, "The
same people measured more than once".

### Mediation with a yes/no or count outcome on E32, 14 November 2026

E32's mediation now calculates for a yes/no or count outcome with a
mediator that is a score. As on E39, the analysis is regression-based
causal mediation analysis (Valeri and VanderWeele, 2013) by regmedint, the
R version of the authors' macro: a linear regression for the mediator and
a logistic, Poisson or negative binomial regression for the outcome,
without an X-by-M interaction, with the natural indirect effect tested by
its delta-method standard error. PROCESS fits a logistic outcome model but
offers nothing for counts, and power4mome draws only scores, so Spower
simulates studies of powerkit's experiment `p_mediation_yglm()` (its own
backend file). X is two equal groups or a score; the researcher gives X's
effect on the mediator in the mediator's SD, the outcome's chance of 'yes'
or mean count in the first group, and the odds or rate ratio per SD of
the mediator (with the overdispersion for a negative binomial count). The
card's form gains a choice between moderation and mediation. Power and a
required sample size both run on the card. Recommendation for the
maintainer: keep the delta-method test, as on E39, since it is what the
authors' tool reports; a Monte Carlo interval of the indirect effect, as
on the score-mediator cards, is a candidate option for both cards
together. A categorical outcome (three or more unordered answers) stays
in `next.md` item 1. Validation: `test-validation-mediation-yglm.R`
(independent simulations for a yes/no, Poisson and negative binomial
outcome, and the Type I error). A normal-approximation power formula
isn't used as a reference, since the delta-method statistic's power
differs from it by several points at planned sample sizes. Conventions:
`docs/conventions.md`, "Mediation with a yes/no or count outcome (E32)".

### Moderation of a count outcome on E32, 14 November 2026

E32's moderation now takes a count outcome (0, 1, 2, ...) beside a yes/no
one. The analysis is the count model researchers fit: a Poisson regression
with the X x W product, or a negative binomial regression when the counts
vary more than their mean, tested by the Wald z test of the product's
coefficient, as `summary()` of `glm()` or `MASS::glm.nb()` reports it.
G\*Power and pwrss have no count interaction test, so Spower simulates
studies of powerkit's experiment `p_count_interaction()` (its own backend
file, `backend-count-interaction.R`). The researcher gives the mean count
at the starting point, the rate ratios for X and W and the interaction as
a ratio of rate ratios, and for negative binomial counts the overdispersion
k (variance mu + k mu^2), as on E28. X and W are each a score or a yes/no
group, as for the yes/no outcome. The default is Poisson, as on E28; the
field's help says to choose negative binomial for counts of behaviour,
since a Poisson model overstates power when the counts are overdispersed.
Recommendation for the maintainer: keep Poisson as the default for
consistency with E28 and G\*Power's count test, and revisit both together
if negative binomial is made the default for counts. Power and a required
sample size both run on the card. A categorical outcome stays in `next.md`
item 1. Validation:
`test-validation-count-interaction.R`. Conventions: `docs/conventions.md`,
"Moderation of a count outcome (E32)".

### Mediation with a yes/no mediator on E39, 14 November 2026

E39, mediation where the mediator is yes or no, now calculates. PROCESS
can't model a yes/no mediator (it fits every mediator's equation by OLS),
and power4mome can't draw one, so the card runs the analysis designed for
it: regression-based causal mediation analysis (Valeri and VanderWeele,
2013), a logistic regression for the mediator and a linear or logistic
regression for the outcome, with the natural indirect effect tested by its
delta-method standard error, as regmedint, the R version of the authors'
macro, computes it. Spower simulates studies of powerkit's experiment
`p_mediation_binm()`; X is two equal groups or a score, the outcome a score
or yes/no. regmedint joins Suggests (with sandwich and assertthat in
renv.lock); the run checks it is installed before it starts. Power and a
required sample size both run on the card (about 25 seconds for power).
An X-by-M interaction, covariates and a bootstrap interval are not offered
yet. Recommendation for the maintainer: keep the delta-method test as the
default, since it is what the authors' tool reports; a Monte Carlo
interval of the natural indirect effect, as on the other mediation cards,
would need either regmedint's internal formulas or new code, and is a
candidate option rather than the default. Validation:
`test-validation-mediation-binm.R`. Conventions: `docs/conventions.md`,
"Mediation with a yes/no mediator".

### Mediation with X in three or more groups on E42, 14 November 2026

E42, mediation where X is three or more conditions or groups, now
calculates. The analysis is the one PROCESS runs for a multicategorical X
by default (Hayes and Preacher, 2014): X dummy-coded against its first
group, and one relative indirect effect per later group, its path to M
times M's path to Y. power4mome can't draw the dummies of one factor
(`x_fun` draws each variable separately), so the design is a Spower
simulation of powerkit's experiment `p_mediation_mcx()`: equal groups,
the model fitted by lavaan, and each tested relative indirect effect's
Monte Carlo percentile interval computed from `manymome::do_mc()`'s
draws, the interval and estimator of the other mediation cards
(Departure 6, Known difference 14). The researcher gives each later
group's Cohen's d on M, the within-group path from M to Y and,
optionally, the direct effects, and chooses one comparison or every
comparison; with every comparison a study succeeds only when all the
intervals exclude 0. Power at a fixed sample size runs on the card; a
required sample size comes as an R script. The bootstrap intervals PROCESS
reports, and codings other than dummy coding, are not offered yet; the
Monte Carlo interval is the recommendation, as for every other mediation
card. Validation: `test-validation-mediation-mcx.R`. Conventions:
`docs/conventions.md`, "Mediation with X in three or more groups".

### Corrected repeated-measures tests simulated by default, 14 November 2026

A Greenhouse-Geisser or Huynh-Feldt corrected F test whose effect is not
spherical (epsilon below 1) is now simulated by default with Superpower's
`ANOVA_power()`. It is no longer worked out from `ANOVA_exact()`'s exact
dataset (`conventions.md`, Departure 28). The exact dataset multiplies
the noncentrality and both degrees of freedom by epsilon. That is an
approximation, not the corrected test's power. In independent
simulations it was between 3.2 points too low and 3.3 points too high
(`validation-log.md`, 14 November 2026). It is also the reason the
nightly mixed-design comparison failed (.231 against .218).

Recommendation accepted: simulate by default, because only simulated
studies analysed with the corrected test give that test's power, and an
error of a few points matters near a target.

- The exact dataset stays available, labelled as an approximation, with
  a warning above the answer.
- The smallest detectable effect is still found with the exact dataset,
  because the engine has no simulated search for it, and carries the
  same warning.
- Spherical designs and uncorrected tests keep the exact dataset, which
  is exact for them.
- The engine decides from the population's epsilon, which afex reads on
  the exact dataset.
- The cards' "How power is worked out" starts at simulation once the SDs
  or correlations differ and a correction is chosen.
- With the maintainer's approval, the three corrected-test comparisons in
  `test-validation-anova-within-covariance.R` were rewritten. After the
  change, each compared two simulations while counting only one's Monte
  Carlo error, so a fixed seed could fail every night. Each now compares
  the simulated default with an independent reference: .4658 (one-way),
  .2169 (mixed) and .0971 (two-factor, Huynh-Feldt). The references come
  from 400,000 studies drawn from sufficient statistics in base R
  (`docs/upstream/superpower-gg-grid.R`). Each test also checks that the
  exact dataset is within 4 points of its reference. Each simulated call
  keeps the seed of the original test's simulated call.

### Two groups in a ratio rounded at every total, 14 November 2026

Two groups in a ratio other than 1 are planned at every total with the
groups rounded to whole people, as a researcher would recruit them: group
1 is N / (1 + ratio) rounded to the nearest person (a half rounds up), and
group 2 is the rest. The required N is the smallest total whose rounded
groups reach the target power, and the result states the groups and the
ratio they achieve. This replaces the rule of 11 November 2026 (a rounded
decimal planned as the simplest whole split that rounds to it), as
`next.md` item 20 set out, because the total still moved in steps of that
split and could need up to about four people more.

- G\*Power also rounds each group of a total. The two agree wherever
  G\*Power's groups reach the target (its variance-test example, 443; two
  proportions at a ratio of 3, 280). Where G\*Power's rounded groups fall
  just short (two proportions at a ratio of 2: 370 at 0.9498668),
  powerkit gives the next total (371), because a plan has to reach the
  target. Recorded under "Group sizes given as a ratio" in
  `conventions.md` and in Departure 11.
- Equal groups keep their step of 2.
- The backends are unchanged: at each total the engine runs the backend
  for that total's exact whole-group ratio.

### The binary-X null check's seed changed to 1500, 14 November 2026

The model-7 yes/no-X Type I error check in
`test-validation-modmed-binary.R` simulates 1,000 null studies and fails
above .0707 (alpha plus three binomial standard errors). Its seed, 1703,
drew a set of studies rejected 7.5% of the time, so the nightly run
failed on the same draw every night. In 20,000 studies the rate is 5.38%
(99.9% interval 4.87% to 5.92%; `validation-log.md`, 14 November 2026),
consistent with 5%, so the failure was that draw, not the test.

The maintainer chose seed 1500 before it was run; the replications and
the limit are unchanged. With it the rejection rate is .051 (limit
.0707), and the rest of the file passes. The test remains one 1,000-study draw: at the
true rate of about 5.4%, roughly one seed in 80 would exceed the limit.
More replications would remove that chance and remain an option if the
check fails again.

### The Bayes factor three-factor ANOVA on E56, 15 November 2026

The third design of `next.md` item 2: E56 (three crossed factors, any mix
of between and within participants) takes a Bayes factor test version,
JASP's inclusion Bayes factor of the effect, from BayesFactor's
`anovaBF()` over the models that respect marginality (participants a
random factor with a within factor) and bayestestR's
`bayesfactor_inclusion()`, with JASP's r scales (0.5 fixed, 1 random),
as the two-factor ANOVAs' version does. No package plans it, so it is
simulated with Spower in a backend of its own
(`backend-bayesfactor-three.R`): equal groups, one SD, and one
correlation between a person's scores. A study takes about 1 s between
participants and 5 s with repeated measures, so the app gives a preview
and the R script, as for the repeated-measures ANOVAs' Bayes factor.
Validation: `test-validation-bayes-three.R` (chunk `bayes_three`),
against a simulation that fits all 19 models with `lmBF()` and averages
the inclusion Bayes factor by hand. Conventions: `docs/conventions.md`,
"Bayes factor of a three-factor ANOVA effect (E56)".

### The ICC planned by its F test's exact power, 15 November 2026

The reliability card's ICC (E69) was planned with ICC.Sample.Size's
`calculateIccPower()`, Walter, Eliasziw and Donner's normal
approximation to the power of the one-way random-effects F test. The F
test's power has an exact form: under that model MSB/MSW is an F(n − 1,
n(k − 1)) variable scaled by (1 + (k − 1)ρ)/(1 − ρ) (Donner and Eliasziw,
1987), so power is one F tail (two when two-sided). The approximation
asks for slightly more subjects than needed (27 rather than 26 for an
ICC of 0.8 against 0.6 with 3 raters, one-sided, 80% power) and powerkit
already plans a correlation by its exact distribution rather than
Fisher's z (Departure 21). The exact power is now the default
(`icc_exact_power()` in `backend-reliability.R`), under CLAUDE.md's rule
for a closed-form result from a published source; it agrees with 4,000
simulated studies, and the reliability validation chunk passes with it.
The approximation stays as "How power is worked out" on the card, for
comparison with ICC.Sample.Size. Recorded as Departure 29.
### The Bayes factor ANCOVA on E23, 15 November 2026

The second design of `next.md` item 2: E23 (one-way and two-way ANCOVA)
takes a Bayes factor test version. The Bayes factor is the one JASP's
Bayesian ANCOVA reports: the effect's inclusion Bayes factor across all
models that respect marginality, with the covariates entered as ordinary
model terms (JASP's default; `AncovaBayesian.qml`) and JASP's r scales,
0.5 on the effects and 0.354 on the covariates' slopes
(`AdditionalOptions.qml`), computed with BayesFactor's `generalTestBF()`
and bayestestR's `bayesfactor_inclusion()`, as the factorial ANOVAs'
version does with `anovaBF()`. No package plans it, so it is simulated
with Spower; each study has equal cells and independent standard normal
covariates with equal slopes explaining the covariates' R-squared within
cells. About 0.08 s per simulated study for one factor and one covariate,
so it runs in the app in the background like E7's Bayes factor.
Validation: `test-validation-bayes-ancova.R` (chunk `bayes_ancova`),
against a simulation that fits every model with `lmBF()` and averages
the inclusion Bayes factor by hand. While adding it, the factorial and
repeated-measures ANOVAs' Bayes factor write-ups were found to omit the
sentence naming the test and to call the effect an "association"; both
are fixed for every inclusion Bayes factor. Recommendation for the
maintainer: keep JASP's default of covariates as model terms rather than
nuisance terms; the nuisance option ("Add to null model") can be added if
researchers ask for it. Conventions: `docs/conventions.md`, "Bayes
factor of an ANCOVA effect (E23)".

### The Bayes factor for R-squared on E24, 14 November 2026

The first design of `next.md` item 2: E24's question "whether the
predictors together explain anything" takes a Bayes factor test version.
The Bayes factor is BayesFactor's linear-regression (JZS) Bayes factor of
the model with all the predictors against the intercept-only model, with
an r scale of 0.354, JASP's default for its Bayesian linear regression and
BayesFactor's "medium". It depends on the data only through R-squared, so
BayesFactor's `linearReg.R2stat()` gives it from the F statistic, and the
chance of strong evidence is exact: the noncentral F beyond the F at which
BF10 reaches the threshold, as for the Bayes factor ANOVA (E18). JASP
computes the Bayes factor with BAS rather than BayesFactor; on one
simulated data set BAS's JZS Bayes factor was 15.73 and
`linearReg.R2stat()`'s 15.75, which is within the numerical integration
of the two packages. Validation: `test-validation-bayes-regression.R`
(chunk `bayes`), against `lmBF()` on data simulated with fixed predictors.
The R-squared increase and one coefficient are not offered yet: their
Bayes factor depends on two R-squared values, and JASP reports a
coefficient's evidence as a model-averaged inclusion Bayes factor.
Recommendation for the maintainer: plan the Bayes factor of the full model
against the model without the tested predictors (what
`regressionBF(whichModels = "top")` reports, and the direct analogue of
the F test), simulated from the three independent sums of squares;
JASP's inclusion Bayes factor depends on the predictors' correlations,
which researchers rarely know when planning. Conventions:
`docs/conventions.md`, "Bayes factor for R-squared in a linear regression
(E24)".

### Within-person moderation on E41, 14 November 2026

E41 now calculates within-person moderation, the design `next.md` item 1
named for it: people measured on many occasions (a diary or
experience-sampling study), an occasion-level predictor X centred within
each person, a person-level moderator W, and their cross-level
interaction. No new model was needed: it is E62's two-level model
(`mixed_model / two_level`, simr with lmerTest's Satterthwaite test, or
glmer's Wald or likelihood-ratio test for a yes/no outcome) with occasions
at level 1 and people at level 2. What differs is the unit: the spec's
`goal > unit` is `"observations"`, so the sample size counts people times
occasions, and the result, the methods paragraph and the R script give
both ("80 people measured on 14 occasions each"). mlmpower, the other
package for this design, plans level-2 units and observations per unit
together; it was not used as the route because E62's simulation already
covers the model, a yes/no outcome included.
Recommendation for the maintainer: keep simr as the route for both cards,
so that one validated model serves them. Within-person mediation (1-1-1
mediation) stays not calculated: no package plans it, and a simulation of
a multilevel mediation model is a separate piece of work. Validation:
`test-validation-two-level.R`. Conventions: `docs/conventions.md`, "People
within groups, predictors at both levels".


### Replication goals for any one-number effect, 15 November 2026

A replication plan's goals table (queue item 21) now covers every card
whose focal effect is one number, not only an original t-test or
correlation:

- The four designs with exact routes (two groups, one sample, paired,
  a correlation) keep them. For any other card the table is planned on
  the effect's own scale from the original's estimate, its standard
  error and its sample size. The standard error can be given directly,
  from a confidence interval (`(upper − lower) / (2 z)`) or from a test
  statistic (`|estimate / statistic|`). The replication's standard error
  is the original's scaled by √(original n / replication n), which is
  BayesRepDesign's relation `se = unitSD / √n` (Pawel, Consonni & Held,
  2026) with the unit SD read from the original.
- Ratios (odds, risk, hazard and rate ratios) are planned on the log
  scale and correlations on Fisher's z, so the normal approximation the
  goals rest on holds. Each card's effect and scale are listed in
  `forms.yaml` under `replication_effects`; a multi-df test is told to
  plan the focal contrast on the card named there, and a card with no
  single focal effect (a meta-analysis's average, an agreement study)
  says the goals table does not apply.
- Small telescopes is not offered on the generic route: d33 needs the
  design's own power function, which the design's card already has.
- A test shows the generic route reproduces the exact one-sample and
  paired tables. For two groups and a correlation it shows the size of
  the gap: about (1 + d²/8) times as many people for two groups (138
  against 130 at d = 0.7 for the shrunk prior), and n_o / (n_o − 3) ×
  (exact − 3) for a correlation (89 against 85), because the generic
  route reads the unit SD at the original's estimate. This is why the
  four keep their exact routes.

### Replication plans for an original analysed with Bayes factors, 15 November 2026

A replication plan now asks how the original was analysed (queue item
21): a significance test, a Bayes factor or a posterior distribution.

- **A Bayes factor.** For a t-test (two groups, one group or pairs), the
  original's BF10, its sample size and its Cauchy prior's scale (0.707 by
  default) give its t statistic, by inverting BayesFactor's
  `ttest.tstat()`, which grows with |t|; the t gives the standardised
  effect. This is the reverse of the summary-statistics reanalysis of
  Ly et al. (2018). A test checks the round trip at three t values and
  three prior scales for each design. The effect is read as positive:
  the goals are symmetric in its sign. Other designs are told to give a
  posterior or the estimate with its standard error, because no package
  gives their Bayes factor from summary statistics alone.
- **A posterior.** Its mean and SD (or credible interval) stand in for
  the estimate and its standard error, only when its prior was vague or
  a default one. An informative prior's posterior is refused with a
  plain message: it mixes the prior's beliefs into the original's
  evidence (McLatchie, Warmelink & Tkacheva, 2020, pp. 75–76). A
  correlation's posterior SD is moved to Fisher's z by the delta method,
  SD / (1 − r²).
- **Goals.** Either route leaves out small telescopes and the original's
  significance level, which rest on a significance test. For a t-test it
  adds the original's Bayes factor test repeated on the replication's
  data under the three beliefs, and evidence for no effect (BF01 at the
  threshold, planned for a true effect of zero), both with bfpwr's
  `ntbf01()` (Pawel & Held, 2025), whose Bayes factor equals
  BayesFactor's (tested). The replication and sceptical Bayes factors
  stay. The queue item named BayesRepDesign's `ssdBF01()` for evidence
  for no effect; its help says success is BF01 below the level, which is
  evidence for an effect, so bfpwr's `ntbf01(lower.tail = FALSE)` is used
  instead.
- **Sequential.** `bayes_sequential()` takes a normal design prior
  (`effect`, `effect_sd`), so the results offer to plan the replication
  as a sequential Bayes factor design in Labs, filled from the chosen
  belief, the original's prior scale and the threshold.
- The references (Verhagen & Wagenmakers, 2014; Ly et al., 2018, 2019;
  McLatchie et al., 2020) were added to `refs.bib` from the published
  articles.

### Clustered yes/no outcomes: formula by default, simulation offered, 15 November 2026

For the cluster-randomised and multisite cards with a yes/no outcome
(E34), powertools' `crt.parallel.bin()` and `multisite.bin()` stay the
default, with the variance factor of 1.2 they apply (no published
source) shown as Known difference 16 with its size. A `glmer()`
simulation of the same trial is offered as the alternative method
(`glmer_simulation`, `engine/R/backend-cluster-glmer.R`, run through
Spower), so a researcher whose groups are expensive can plan without the
factor. The formula stays the default because it is instant, it errs
towards more groups rather than fewer, and it matches the package
researchers cite; the simulation is the check. The simulated model is
the one researchers fit: a random intercept for each group in a
cluster-randomised trial, and a random effect of condition across groups
in a multisite trial (the model `multisite.bin()` describes), each with
the Wald z test of the condition's coefficient. With the example's
values the simulation agrees with the formula without the factor (24
groups: 84.5% in 200 simulated studies for a cluster-randomised trial;
22 groups: 86.3% in 1,000 for a multisite trial, against 86.9% from the
formula without the factor).

## 2026-11-15 · Replication plans: starting values and wording (colleague-testing review)

- **Variation between studies starts at Small (tau 0.05).** The
  replication plan's help already cited Kenny and Judd (2019) arguing
  zero should not be the default, while the box started at "None". It now
  starts at their smallest example value, as the maintainer chose. The
  engine's `replication_planning()` keeps BayesRepDesign's default of 0;
  the departure is recorded in docs/conventions.md ("Variation between
  studies in replication plans"), shown on the result and tested.
- **Alpha and power start empty**, with the cards' one-click buttons
  (the 8 and 12 November decisions for the input screens), and the
  planner asks for them before calculating.
- **"Evidence threshold"**, with 10 labelled "a common threshold", and
  "Evidence, at your threshold" in the Bayes factor goals, as on the cards
  since 11 November; 10 stays selected, labelled.

## 2026-11-15 · Three Bayes factor methods, before they are built

Three Bayes factor versions in the queue (`next.md` item 2) each needed a
method chosen first. All follow JASP's default priors.

- **The R-squared increase and one regression coefficient: the full
  model against the model without the tested predictors.** This is the
  comparison BayesFactor's `regressionBF(whichModels = "top")` reports,
  and it depends only on the two R-squared values. JASP's model-averaged
  inclusion Bayes factor was the alternative; it also depends on how the
  predictors correlate with each other, which researchers rarely know
  when planning. Power is simulated from the three independent sums of
  squares.
- **The multinomial test (E48): JASP's closed form, in the engine.** JASP
  computes this Bayes factor in closed form, a Dirichlet prior against
  fixed proportions (jaspFrequencies' `.multBayesBfEquality()`). The one
  package with it, multibridge, covers only equal proportions and needs
  the MPFR system library to compile, so the closed form is written in
  the engine, as `CLAUDE.md` allows where no package does it. It is cited
  to Sarafoglou et al. (2021, Psychological Methods, doi
  10.1037/met0000411) once that article is checked at the source and
  added to `refs.bib`, and checked against an independent simulation and
  JASP's function.
- **JASP's A/B test prior on E5: simulated.** abtest's `ab_test()`
  computes each Bayes factor by importance sampling, so power cannot be
  summed exactly over every table as E5's contingency-table Bayes factor
  is. Each simulated study's Bayes factor comes from `ab_test()` with
  JASP's default normal priors on the log odds ratio and the grand mean,
  and JASP's default two-sided hypothesis.


## 2026-11-16 · No pre-selected count model, and the mediation estimate's validation label

- **The model for counts is not chosen for the researcher** on the
  repeated-measures card for counts (E75) and on moderation and
  mediation with a count outcome (E32). Both screens started on
  Poisson. Counts of behaviour are usually more spread out than a
  Poisson distribution allows, and a Poisson model then gives too much
  power, so a pre-selected Poisson was an optimistic default chosen for
  the researcher. They now pick Poisson or negative binomial, and the
  help says what each costs. The count-regression card (E28) keeps
  Poisson as its starting model, the test G*Power and pwrss compute,
  with negative binomial and the zero-inflated models one choice away.
- **Simple mediation's quick estimate (E10) says "Validation in
  progress".** The card's full validation run (16 October 2026) covers
  the Monte Carlo simulation; the quick estimate, the method the input
  screen starts on since 12 November 2026, has no validation run. Its
  choice note, the result's estimate notice and the card's status line
  say so; the card stays validated for the simulation.

## 2026-11-16 · Long runs can carry on in a study plan

- **"Keep it running in my study plan".** A run on an input screen that
  has gone on for ten seconds (a simulated design, a sample-size search,
  or mediation's full run) offers to move to a study plan: the current
  plan, or a new one. The person can then leave the screen and use the
  rest of the app; the plan's page shows the run with an estimated
  progress bar and a Stop button, the list of plans counts running
  analyses, and when it finishes the result is added to the plan (as
  "Add this to my study plan" would add it) with a notice that links to
  the plan. Still on the same input screen, the result is shown there too.
- **Within the open tab only.** Runs belong to the visitor's session, as
  every run does: the app keeps nothing on its server, so closing the
  tab stops them, and the screens say so. While one runs, the page sends
  the progress messages that keep its connection open. Runs that outlast
  a closed tab need a durable job queue, which waits on the hosting
  decision (`next.md`, hosting).
- **The usual wait for corrected repeated measures.** The one-way
  repeated-measures, mixed and two-factor within cards simulate the
  corrected F test when the SDs or correlations differ (Departure 28),
  which takes from about 20 seconds (power) to two minutes (sample size)
  on a recent computer. Their measured times are in `forms.yaml`'s
  `simulated_version_times`, so the progress bar and the "usually takes" line
  apply to them.

## 2026-11-16 · Cochran's Q, simulated from the repeated yes/no model

- **What it covers.** A yes/no answer given once by every person in each
  of three or more conditions (with two, McNemar's test, E26). It is a
  test version of the repeated-measures card (E75: Y binary, X within
  people, `measurements` 1, no groups), chosen on its input screen when
  those answers are given; the design finder's "the same people, three or
  more conditions" with a yes/no outcome now reaches it, and E26's card
  points to it.
- **Method.** No package computes Cochran's Q's power, and no closed form
  from a published source is in `refs.bib`, so it is simulated. The
  answers come from the model the card already uses for yes/no (each
  person's intercept from N(0, sd_person^2), each condition's chance of
  'yes' for a typical person), because Cochran's Q needs the answers in
  different conditions to go together and the person SD is what makes
  them do so. Each study is tested with Cochran's Q, computed by
  `stats::friedman.test()` on the 0/1 answers: with its correction for
  ties, the Friedman statistic is Cochran's Q on yes/no data, which the
  engine's tests check against Q's own formula. The mixed model's own
  tests are refused here, because one yes/no answer per condition is too
  little to estimate the person SD (the existing check).
- **Shares across everyone.** With people who differ, the share saying
  'yes' across everyone is closer to 1/2 than a typical person's chance;
  the check run shows those shares, and the input screen says so.
- **Runs in the app.** About 0.01 s per simulated study, so power and the
  required sample size both run in the app like any other simulated card
  (`forms.yaml`, `simulations > quick_methods`), not as an R script.

## 2026-11-17 · Moderation of an outcome in three or more unordered categories

- **What it covers.** E32's moderation route when Y is one of three or
  more unordered categories: does X's effect on the odds of each category
  (against the first) depend on W? X and W are each a score or a yes/no
  group, as for a yes/no outcome.
- **Method.** The usual analysis is a multinomial logistic regression with
  X, W and X x W, as fitted by `nnet::multinom()` (the function powerkit
  already uses for the multinomial card). No package computes this test's
  power and no closed form for it is in `refs.bib`, so it is simulated
  with Spower. The default test is the likelihood-ratio test of all K - 1
  product terms together, because the question "does W moderate X's
  effect on the outcome" is about all the categories at once and that
  test answers it with K - 1 df; the Wald z test of one category's
  product is kept as an option for a question about one category, the
  test researchers see first in most software output.
- **Inputs.** The share in each category with X and W at their starting
  points (averages or first groups), and for each category but the
  first, the odds ratios for X and W and the ratio of odds ratios for
  X x W, the same scale as the yes/no card.
- **Runs in the app.** About 0.01 s per simulated study, so power (about
  10 s) and the sample size (one to two minutes) run in the app.
- **Mediation with a categorical outcome** stays uncovered: it needs a
  definition of the indirect effect on K - 1 log-odds scales, and no
  package checked so far provides one (docs/next.md, item 1).

## 2026-11-17 · Mediation through a mediator in ordered categories

- **Decided by the maintainer (17 November 2026):** plan it with the
  latent-response model fitted by lavaan, the structural equation
  modelling programs' usual analysis of an ordered variable, rather than
  an ordered logistic regression for the mediator combined with
  regression-based causal mediation analysis.
- **What it covers.** E39 now asks whether the mediator is yes or no or
  in three or more ordered categories. For ordered categories, X is two
  groups or a score, and the outcome a score or yes/no.
- **Method.** The mediator's categories are cut from an underlying normal
  score; a and b are on that score, and the indirect effect a*b is tested
  by lavaan's delta method (`lavaan::sem()`, WLSMV, theta
  parameterisation, so the paths are on the scales the researcher gives).
  No package computes this test's power, so it is simulated with Spower.
- **Inputs.** The share of people in each category in the first group,
  a as X's shift of the underlying score in its SD (the ordered probit
  coefficient), b as the outcome's change per SD of that score, X's
  direct effect, and for a yes/no outcome its chance of "yes" in the first
  group at the middle of the mediator's score.
- **Runs in the app.** About 0.1 s per simulated study, so power (about
  20 s at 200 studies) and the sample size (a few minutes) run in the
  background, as the yes/no mediator does.
- **Still uncovered:** a mediator in unordered categories, which needs
  one indirect effect per category (docs/next.md, item 1).

## 2026-11-17 · Which assumption the answer depends on most

- **What it does.** On the result screen's "How sure can you be?" card,
  for a sample size or power worked out by formula, the researcher can
  give a lowest and a highest plausible value for the effect and for each
  other uncertain input the screen asked for (forms.yaml's
  `assumption_fields`: SDs and SD ratios, correlations between measures,
  reliabilities, ICCs, base rates and similar). Each is changed on its
  own with the rest as planned, and the engine works out the answer at
  each end. The rows are drawn as a tornado chart, the input the answer
  moves most with at the top, with the same values in a table.
- **Two-way grid.** Optionally, the effect and one chosen input are
  changed together over five values each, drawn as a heatmap with each
  cell's answer written in it, because the one-at-a-time rows can't show
  what a weaker effect and a worse value of another input cost together.
- **No suggested values.** The ranges are blank: they come from the
  researcher's evidence, as for the effect scenarios, so no default range
  becomes a new ritual.
- **Why one at a time, not global sensitivity analysis.** Sobol or Morris
  methods need a probability distribution for every input, which
  researchers rarely have; one-at-a-time ranges need only a plausible low
  and high. The planning literature's treatment of uncertain inputs as
  distributions is assurance (O'Hagan, Stevens and Campbell, 2005), which
  Bayes mode and the assurance tools already offer.
- **Scope.** Designs whose answer is simulated are left out for now (each
  value would be a fresh simulation); next.md item 23 holds that part.
  Each changed set of answers goes through the input screen's own checks
  and the engine, so the app computes nothing itself, and the comparison
  never changes the saved plan.

## 2026-11-17 · Continuity-corrected count tests worked out exactly

- **What changes.** The continuity-corrected two-proportion test (E5,
  R's `prop.test(correct = TRUE)` with fixed group sizes) and the
  corrected 2 x 2 chi-square test (E6, `chisq.test(correct = TRUE)` with
  a fixed total) are worked out exactly by default: power is the
  probability of every possible result of the study times whether R's
  test rejects on it, summed (`backend-corrected-exact.R`). They were
  simulated, and a sample size came from a curve fitted to simulations
  with fresh confirmation checks (10 November 2026), which could
  recommend more people than needed and carried random error.
- **Why.** The finite enumeration was already the validation reference
  for the two-proportion test; using it directly removes the simulation
  error and finds the smallest sample size that reaches the target, as
  for the exact binomial test. No package computes this test's power;
  the test itself is base R's, written out for many tables at once
  (`corrected_prop_statistic()`) and checked against `prop.test()` and
  `chisq.test()` on every table, and the power against table-by-table
  enumerations.
- **The 2 x 2 table.** With the total fixed, the row totals are binomial
  and, given them, each row's count is binomial. Power goes up and down
  a little with n, so the search checks smaller totals too: every one
  for two groups, and for the table (up to a second per total) a walk
  down from the bisection's answer until power is 0.03 below the target,
  twice the largest dip measured (0.015 where power is above 0.3, totals
  10 to 300, four tables), with a quick upper bound skipping totals that
  can't reach the target. A test checks the walk against every smaller
  total.
- **Simulation stays an option** (`options > method` "simulation" in a
  spec), with its confirmation checks. The app no longer offers
  simulation accuracy for these tests.
- **Validation.** The corrected_counts chunk passes on the exact route
  (`validation-log.md`, 17 November 2026); an exact result is held to
  `expect_power_exact()`'s 0.0005 against a finite reference.


## 2026-11-17 · Bayes factors for an R-squared increase and one coefficient

- **What changes.** E24's R-squared increase and one-coefficient
  questions offer a Bayes factor, as R-squared against 0 already did:
  the Bayes factor of the model with all the predictors against the
  model without the tested ones (one for a coefficient), the comparison
  `regressionBF(whichModels = "top")` reports and the analogue of the F
  test of the increase, as decided on 15 November 2026. JASP's r scale
  0.354 and an evidence threshold the researcher chooses, with no
  pre-filled value.
- **How.** Each model's Bayes factor against the intercept-only model is
  BayesFactor's `linearReg.R2stat()` from that model's R-squared, so a
  simulated study needs only its two R-squared values. With fixed
  predictors (as for the F test) the reduced model's sum of squares, the
  sum the tested predictors add and the residual sum are independent
  noncentral chi-squares, so each study is three draws rather than a
  data set and a model fit (`backend-bayesfactor-r2change.R`).
  `linearReg.R2stat()` is interpolated by a cubic spline from 64 values
  spanning a batch's studies, within 0.1% of calling it for every study.
  Power is the share of studies whose Bayes factor reaches the
  threshold; the chance of evidence for no increase and of misleading
  evidence come from studies with no increase, as for E24's other Bayes
  factor.
- **One coefficient needs R-squared without it.** The F test of a
  coefficient depends only on its partial R-squared, but the Bayes factor
  depends on both models' R-squared, so the screen asks for the
  R-squared of the other predictors when the Bayes factor is chosen
  (spec `population.r2_reduced`), and the full model's R-squared follows
  from the partial one.
- **Not JASP's coefficient table.** JASP reports a coefficient's
  evidence as an inclusion Bayes factor averaged over every model, which
  also depends on how the predictors correlate; the card names the
  comparison it plans for in its result and methods text.
- **Validation.** Chunk `bayes_r2change` against `lmBF()` on data
  simulated with fixed predictors, for two increases and one coefficient
  (`validation-log.md`, 17 November 2026); a published example is a
  placeholder for the maintainer.

## 2026-11-17 · Pairwise rank comparisons after the Kruskal-Wallis and Friedman tests (E18, E54)

- **What is offered.** Two kinds of follow-up for each rank test, as test
  versions on the card. After the Kruskal-Wallis test (E18): a
  Mann-Whitney test of each pair, or Dunn's test. After Friedman's test
  (E54): a Wilcoxon signed-rank test of each pair, or Conover's test.
  Each powers one pair, with the p-values of every pair adjusted
  together (Holm, Bonferroni or none), as the t-test pairwise version
  already does.
- **The researcher chooses; neither is preselected.** The two kinds
  answer slightly different questions. Separate tests of each pair use
  only that pair's scores, so a pair's result does not depend on the
  other groups. Dunn's and Conover's tests rank all the groups (or all of
  each person's conditions) together, so a pair's result can change with
  the other groups, and Conover's test, using only each person's ranks,
  usually has less power (at n 30 with normal scores, 0.58 against the
  signed-rank tests' 0.69). They are JASP's follow-ups to these tests,
  and researchers who will report them need to plan for them. The choice
  notes on the form say this; the method is the one the researcher will
  report.
- **Backends.** Simulated with Spower by powerkit's own experiment
  `p_rank_pairs()`: `stats::wilcox.test()` and `stats::p.adjust()` for the
  separate tests, PMCMRplus's `kwAllPairsDunnTest()` and
  `frdAllPairsConoverTest()` (its default t distribution) for the others.
  Scores are drawn in the shape the researcher chooses, as for the
  omnibus rank tests. Equal groups only, as for the Kruskal-Wallis card's
  pairwise t-tests.
- **Not built:** the smallest detectable effect, which no pairwise
  version offers yet (the t-test one included), and unequal groups.
- **Validation.** The rank chunk's new file checks each test against a
  simulation written out separately (Dunn's z from mean ranks,
  Mann-Whitney and signed-rank tests with `wilcox.test()`, Conover's test
  on `MASS::mvrnorm()` scores) and the Type I error of each test and
  shape; a published example is left for the maintainer to transcribe.

## 2026-11-17 · Replication plans: a review, its fixes, and the plan for the rest

A review of replication plans against several research questions (a
direct replication, a replication with an extension, a test of whether
the original was a false positive, and a mixed-design original reported
as an F: Shnabel et al., 2009, Study 1) found output that was wrong or
misleading, fixed here, and a plan that asks for its settings before the
researcher's question, which the queue now rebuilds (`next.md` items 28
to 32).

- **Fixed.** A goal that any replication meets (the pooled goal after a
  strong original, whose chance is above 99.9% for three people) is
  reported as met at any size; BayesRepDesign's search finds no sample
  size there, and the plan had said "not reachable". Variation between
  studies is on each design's scale (the conventions entry gives the
  sizes). The plan warns when the design entered and the original's card
  differ, keeps only a card that plans as the original's design, reports
  other analyses in the plan under their own heading, and cites only the
  methods its goals, settings and original used.
- **Inputs.** A t-test original can be entered as its t statistic, and a
  paired one as d_rm (or d_av with equal SDs) with the correlation
  between the measurements, converted by Lakens (2013): papers report
  several kinds of repeated-measures d, which can differ from d_z by a
  factor of two or more. Another design's uncertainty can be an F with
  one numerator degree of freedom, whose square root is its t.
- **p-values and Bayes factors (the maintainer's decision, 17 November
  2026).** A researcher is never made to choose one or take both. A
  replication plan sets its sample size by one primary criterion, of
  either kind, fixed before the data are collected, and reports any
  others beside it as their chance of success at that sample size. The
  replication Bayes factor was built for frequentist originals
  (Verhagen & Wagenmakers, 2014; Ly et al., 2019), and a replication can
  have several goals (Anderson & Maxwell, 2016). One criterion that can
  show the effect is absent (an equivalence test for a significance
  plan, the replication Bayes factor otherwise) starts ticked, because a
  non-significant replication alone cannot tell a failed replication from
  an inconclusive one; it does not change the sample size. This replaces
  the 8 November 2026 table of every goal under three beliefs as the
  first answer; the table stays available.
- **Replications that change something (the maintainer's decision).** The
  plan asks what the replication keeps: everything (a close
  replication), the original comparison with something added (a
  replication with an extension, whose extension analyses join the plan
  under their own heading, with their own effect sizes), the idea in
  changed conditions (a conceptual replication, planned from the shrunk
  belief with more variation between studies) or not the comparison (a
  new study, planned as an ordinary study plan).
- **BUCSS (the maintainer's decision).** Originals reported as an F or a
  partial eta-squared from between, within and mixed ANOVAs, and
  publication-bias-corrected planning, come from BUCSS (Anderson,
  Kelley & Maxwell, 2017; Anderson & Kelley, 2024), not new maths. On
  Shnabel et al.'s interaction (F(1, 118) = 15.38, N = 120, 90% power)
  BUCSS gives 86 people at 50% assurance and 152 at 80%, against the
  plan's 82, 109 and 127 for the three beliefs. Its references join
  `refs.bib` from its own `citation()` when it is added.
- **Still to decide:** the package for group-sequential designs with
  interim analyses (rpact or gsDesign), which replications and other
  expensive studies need (`next.md` item 15).

## 2026-11-17 · The ANCOVA asks whether the covariates are measured or fixed (E23)

- **What changes.** E23 asks how the covariates come about: measured on
  each person (a before score, age) or set by the design (doses or times
  chosen in advance). Neither answer is preselected. Until now the card
  always used Shieh's (2020) method, for measured covariates, and named
  G*Power's fixed-covariate answer only as a known difference; a
  researcher whose covariate is fixed by the design couldn't plan for it.
  This is the first fix of `next.md` item 27's audit of decisions made for
  the researcher.
- **Measured** (`target_test > covariate_model` "random", the engine's
  default for older specs): Shieh's method, pwrss's
  `power.f.ancova.shieh()`, unchanged.
- **Fixed** ("fixed"): the F test's noncentrality is N gamma^2, as
  G*Power takes it, where gamma^2 is the standardised effect of Shieh's
  equations, (C mu)' (C Q C')^-1 (C mu) / (SD^2 (1 - R-squared)), computed
  in the engine as pwrss computes it internally (unexported), then pwrss's
  `power.f.ancova()` from the partial eta-squared gamma^2 / (1 + gamma^2).
  For one factor it equals pwrss's `power.f.ancova.keppel()` (checked to
  1e-10); for two factors it equals each effect's sum of squares of the
  adjusted cell means, and agrees with lm()'s F test on simulated studies
  with fixed covariate values (validation chunk ancova).
- **Partial eta-squared.** An effect given as partial eta-squared was
  already planned with fixed covariates (power.f.ancova()), but its
  methods paragraph named Shieh's method and showed Known difference 15.
  It now names the fixed-covariate F test and drops that note; giving
  partial eta-squared with "random" is refused with a plain message.
- **Size.** Adjusted means 20, 18 and 16, SD 6, one covariate explaining
  36%, 90 people: 81.8% fixed against 81.3% measured.

## 2026-11-17 · The mixed-model cards offer Kenward and Roger's degrees of freedom (E33, E41, E62, E63, E67, E68)

- **What changes.** The six cards simulated with simr and a score outcome
  ask which degrees of freedom the t or F test uses: Satterthwaite's
  (lmerTest), preselected as decided on 30 October 2026 (Departure 16), or
  Kenward and Roger's (pbkrtest). Both are small-sample corrections that
  researchers report from lme4 models; until now a researcher who would
  report Kenward-Roger had no way to plan for it. The second fix of
  `next.md` item 27's audit of decisions made for the researcher.
- **How.** `target_test > df_method` ("satterthwaite" or "kenward_roger").
  With Kenward-Roger, simr's `fixed(term, "kr")` replaces `"sa"`; with
  three or more conditions (E63), lmerTest's `anova()` and `contest()`
  take `ddf = "Kenward-Roger"`. pbkrtest's version joins the result's
  record, and the exported script loads it. A yes/no outcome, tested by
  glmer's Wald or likelihood-ratio test, refuses the choice.
- **Why Satterthwaite stays preselected.** It is the maintainer's earlier
  decision and the p-value lmerTest prints by default; Kenward-Roger is
  slower to simulate (each simulated study refits pbkrtest's adjusted
  covariance matrix). The form says both usually give similar p-values
  and to plan with the one that will be reported.
- **Size.** E33's example at 20 participants, the same 500 simulated
  data sets: 27.0% with Kenward-Roger against 27.4% with Satterthwaite
  (29.2% with simr's z test); the two reach the same decision in 99.6% of
  them. A validation test in the mixed_model chunk compares the
  Kenward-Roger route with `pbkrtest::KRmodcomp()` on independently
  simulated studies.

## 2026-11-17 · McNemar's chi-square test (E26) and Levene's and the Brown-Forsythe test (E53)

The second round of `next.md` item 27's audit of method choices made for
the researcher: two cards offered one test where researchers commonly
run another.

- **E26, McNemar's test.** The card computed McNemar's exact test only
  (pwrss's exact power, as G\*Power's exact option). R's
  `mcnemar.test()` runs the chi-square test with the continuity
  correction by default, and jamovi reports the uncorrected chi-square
  test, so the input screen now asks which test will be run
  (`target_test > method`: "mcnemar_exact", the default and unchanged;
  "mcnemar_chisq"; "mcnemar_chisq_corrected"). No package gives the
  corrected test's power, so both chi-square versions are simulated with
  Spower's own `p_mcnemar.test()` (`backend-mcnemar-chisq.R`). Only the
  discordant proportions enter the test; the concordant pairs are split
  equally between the two concordant cells, and a study with no
  discordant pairs counts as not significant. The chi-square tests are
  two-sided; a one-sided plan is refused with a pointer to the exact test.
  Known difference 2 (the exact tests' smallest N) is shown for the exact
  test only.
- **E53, two variances.** The card computed the F test only, which
  assumes normal scores and whose false-positive rate is far from alpha
  when they aren't. It now also offers Levene's test (deviations from the
  means; SPSS's) and the Brown-Forsythe test (deviations from the medians;
  `car::leveneTest()`'s default), with the shape of the scores (normal,
  skewed or heavy-tailed) asked for those two, since their power depends
  on it. Spower's `p_var.test()` always runs the F test for two groups,
  so powerkit's experiment `p_levene()` draws the scores and calls
  `car::leveneTest()` (`backend-levene.R`). Unequal groups are simulated;
  both tests are two-sided.
- **Defaults.** The exact test and the F test stay preselected: they are
  G\*Power's, and changing a default is the maintainer's call. For E53
  the literature favours a test that doesn't assume normality whenever
  normality is in doubt, so the Brown-Forsythe test is a candidate for
  the default (recommendation in the pull request).
- **Sizes.** At 120 pairs, discordant proportions 0.10 and 0.25: exact
  0.769, uncorrected chi-square 0.812, corrected 0.764. At 200 people,
  variances 1.5 and 1, normal scores: F test 0.518, Levene 0.467,
  Brown-Forsythe 0.466; Brown-Forsythe with heavy-tailed scores 0.25.
- **Validation.** Both routes agree with independent simulations written
  without their packages (McNemar's statistic from multinomial counts; an
  ANOVA of the absolute deviations) and keep the Type I error at alpha
  (the corrected McNemar test at or below it): validation chunk
  `variances`, run 17 November 2026, all passing; a published example for
  McNemar's chi-square test is left as a placeholder.

## 2026-11-17 · The input screen's headings and labels with explanations on or off

The 10 November decision (conventional names in compact mode) also
swapped the input screen's box headings and some field labels for short
names with explanations off. That gave two boxes the same heading
("Effect size" for both the group means and the SD of a one-way ANOVA)
and made the screen read differently in the two modes, while with
explanations on no box said it took the effect size and the screen never
gave the analysis's standard name. Now:

- Box headings and field labels are the same in both modes; the short
  field names are used only in the "still needed" line.
- A line under the effect section's title names the boxes the effect
  size goes in, by their headings in quotes ("For this analysis, the
  effect size and the values it depends on go in the boxes headed "The
  expected group means" and "The SD"."). Prefixing each such box with
  "Effect size:", tried first, was wrong for boxes of SDs, correlations
  between conditions or variance components, which the calculation needs
  but which are not the effect.
- The input screen shows the card's "Standard name:" line under its
  plain title when explanations are on; with them off the screen's
  heading is that name, as before. Analysis names elsewhere still follow
  the 10 November decision.

## 2026-11-17 · Replication plans start from the question

Queue item 29, part 1 (the page and its criteria). A replication plan's
Goals section now asks the researcher's purpose first: to confirm the
original's effect, to settle whether it is there either way, or to test
whether it is absent. Each purpose has a usual main criterion (the
original's own test repeated where it was a Bayes factor, else
significance; the default Bayes factor t-test, else the replication
Bayes factor; the equivalence test), which the researcher can replace
with any criterion the original allows. The sample size is the main
criterion's, under one chosen belief about the true effect (with its
uncertainty by default), and every criterion under "Also report" is
given as its chance at that sample size, computed by the engine at that
N. The table of every criterion under every belief stays, folded under
the answer.

- **A default Bayes factor t-test for p-value originals.** bfpwr's
  goals for the Bayes factor t-test, for an effect and for no effect,
  are offered for every t-test original (two groups, one sample, pairs),
  at the default prior scale 0.707 (JASP's default; the card's), not
  only when the original reported a Bayes factor. A researcher who
  replicates a frequentist study can then plan a Bayes factor without
  entering one the paper never reported.
- **The criterion that can show absence** (Departure 30). With a Bayes
  factor main criterion it is the Bayes factor for no effect where the
  original was a t-test, otherwise the replication Bayes factor; with
  any other main criterion, the equivalence test, whose bound is the
  smallest effect that matters or, left blank, d33 (Simonsohn, 2015)
  where the original was a t-test. Where neither is available, the plan
  says what to enter.
- **The smallest effect that matters and the evidence threshold** are
  asked only when a chosen criterion uses them, and the quick answer
  uses alpha .05 and power .80 when none are entered.
- **References** follow the criteria chosen, not every criterion the
  engine computed.
- **Still to come (part 2):** a write-up with one sample size and a
  registered-report design table, an R script that runs only the chosen
  criteria, a one-sided option, alpha and power passed to the card, the
  card opened in replication mode, and a step bar for the page.

## 2026-11-17 · Replication plans: a study design table, a script for the chosen criteria, and a one-sided option

Queue item 29, part 2a. Researchers preregistering a replication, or
submitting it as a Registered Report, need its criteria written up as
they will be tested.

- **Study design table.** The write-up adds the table Registered Report
  journals ask for: one row for each criterion in the plan, the main one
  first, with the question (from the plan's purpose), the hypothesis,
  the sampling plan (the main criterion's sample size, and the others'
  chances at it), the analysis plan, what sets the test's sensitivity
  (the belief about the true effect, the bound, the evidence threshold),
  how each outcome will be read, and a cell for the theory, left for the
  researcher.
- **The script runs the chosen criteria only.**
  `replication_planning_script()` takes the main criterion, the others
  and the belief: it plans the main criterion's sample size under that
  belief and gives each other criterion's chance at it, with the same
  functions and levels as `replication_planning()` (tested to give its
  numbers). Without them it gives every goal under every belief, as
  before.
- **One-sided.** `replication_planning(alternative = "one.sided")` tests
  the significance goal at alpha, one-sided in the original's direction,
  and the pooled goal at alpha squared; the default stays BayesRepDesign's
  two-trials rule at alpha / 2 (a two-sided test at alpha that also needs
  the original's direction). The other goals do not depend on it. The
  plan asks only when significance or pooling is used, and the methods
  paragraph and settings line say which was chosen. Checked against the
  simulation of the method's model (`validation-log.md`).

## 2026-11-17 · A replication Bayes factor in the opposite direction is not a success

The maintainer's decision (queue item 28). BayesRepDesign's replication
and sceptical Bayes factors default to `paradox = TRUE`, which counts a
replication whose Bayes factor passes the threshold on either side of
zero as a success (Pawel, Consonni & Held, 2026, the "replication
paradox"). A replication plan describes success as evidence for the
original's effect, which an estimate on the other side of zero is not,
so `replication_planning()` sets `paradox = FALSE`, recorded as
Departure 31 in `conventions.md` with its size: little under the
as-reported belief, but for an original d = 0.3 with 90 per group and
tau = 0.1 the shrunk belief needs 26,086 people against the default's
7,393. The result screen says so whenever these Bayes factors are in a
plan, and the methods paragraph states it.

## 2026-11-17 · Designs nobody had decided on: which to offer, and in what order

The maintainer accepted the recommendation in `next.md` item 15.
powerkit is for research studies generally (5 November 2026), and
several of these designs are common outside psychology's usual ones.

- **First: prevalence and diagnostic accuracy.** The E46
  one-proportion precision route is audited first (its interval,
  denominator and sampling assumptions), because prevalence estimation
  extends it (roadmap B66; presize). Diagnostic accuracy follows:
  sensitivity and specificity, and the area under the ROC curve (B63;
  pROC, MKpower, presize).
- **Group-sequential designs with interim analyses use rpact** (B57;
  `getDesignGroupSequential()`, `getSampleSizeMeans()`,
  `getPowerMeans()`), the package the recommendation named; replications
  and other expensive studies need these designs, and replication plans
  will offer them.
- **Assurance as an option beside power** (B60): power averaged over a
  prior on the effect (Spower's expected power) on the cards that can
  take it, named so it is not confused with the precision cards' width
  assurance.
- **Later: single-case designs** (B65, scan) **and network models**
  (B53, powerly), kept off the queue until the designs above are in.

Each package's methods are checked against its help files before its
card is built; departures from the package or G\*Power are recorded in
`conventions.md`.

## 2026-11-18 · Versions are given after a merge, not by each pull request

From 13 November 2026 every pull request ran `scripts/close-batch.R` as
its last commit, so that every change on main had its own number. With
several pull requests open at once, each merge took the number the
others had claimed: each of them then had to merge main, renumber and
run its checks again (up to an hour each time), and the same happened
with the status page's "Last updated" line, the end of this log and the
release inventory, which every pull request rewrote.

Decision: pull requests write only files of their own and the lines
their change is about. After each merge, `.github/workflows/after-merge.yaml`
runs `scripts/after-merge.R` on main: the waiting change notes get the
next version (minor when a merged pull request has the "minor" label,
otherwise patch), the entries waiting in `decisions.d/` are added here,
oldest first, `status.md` gets the date, and the release inventory is
regenerated, in one commit marked `[skip ci]`. The same job tags the
version and publishes its release. Every change on main still gets its
own number; it arrives a minute or two after the merge.

The job pushes to main with the `RELEASE_TOKEN` secret, so the "Require
checked pull requests" ruleset lists the repository admin role as its one
bypass actor (`repository-protection.md`). Everything else still reaches
main only through a pull request with passing checks.

`status.md` was cut from 58 KB to 25 KB at the same time, since every
thread reads it in full: the dated history of each area moved to the end
of `archive/status-history.md`, word for word.

## 2026-11-18 · Replication plans: replications that change something

Queue item 28, carrying out the 17 November decision above ("Replications
that change something").

- **The question.** "How the replication differs" opens with what the
  replication keeps: everything it can (close), the original comparison
  with something added (an extension), the idea in changed conditions
  (conceptual), or not the original comparison (a new study). It starts
  unanswered.
- **Extensions.** "Add an extension analysis" opens the list of every
  analysis as an ordinary route, not the replicate aim, so its card
  takes the effect expected for what is added (there is no original
  estimate) and doesn't become the original's. "Add to plan" marks the
  entry `extension = TRUE`, which a replaced result keeps, so it is never
  reported as the original's analysis, even when it uses the original's
  card or is added before that card is chosen.
- **Conceptual replications.** A button sets the shrunk belief and the
  next larger variation between studies (the design's medium value at
  least). It is a button rather than an automatic change, because the
  answer is restored when a saved plan opens and must not overwrite the
  settings saved with it. A generic effect's variation is on its own
  scale, so it is left to the researcher, and the note says so.
- **A new study.** The plan says the original's effect doesn't tell the
  researcher what to expect and offers an ordinary study plan instead.
- **Checks and the goals.** An extension or conceptual replication is
  asked for the checks that show it still tests the same thing (a
  manipulation check, the original's measure kept, a condition where the
  effect is known to appear); the write-up reports them. Goals show a
  note asking for more variation between studies once changes are
  written down, and the original's card status says why the card (an
  ordinary power analysis for the effect entered) and the Goals (which
  allow for an uncertain, often inflated estimate and for variation
  between studies) can give different sample sizes.

## 2026-11-18 · Replication plans: ANOVA originals and publication-bias-corrected sample sizes (BUCSS)

Queue item 28, carrying out the 17 November decision above ("BUCSS").

- **ANOVA originals.** A new design, "An ANOVA effect", takes the
  original's F, or its partial eta-squared with the F test's error
  degrees of freedom, for a main effect or interaction in a
  between-subjects, within-subjects or mixed design (one or two
  factors). The replication's sample size for a significant F test is
  BUCSS's own (`ss_buc_one_way_anova()`, `ss_buc_factorial_anova()`,
  `ss_buc_rm_anova()`, `ss_buc_mixed_anova()`), at the assurance the
  researcher chooses (80%, BUCSS's default, to start). The plan's other
  goals need a one-number estimate with a standard error and are not
  offered; a one-degree-of-freedom contrast entered under "Another
  design" still has them. A partial eta-squared is moved to F with
  eta / (1 - eta) * df2 / df1 (Lakens, 2013), df1 being the effect's
  degrees of freedom in the design.
- **Beside t-test and correlation goals.** For an original analysed
  with a test, the plan shows BUCSS's corrected sample size for a
  significant result at 50% and 80% assurance, and the write-up reports
  it for comparison. It does not set the plan's sample size; that stays
  with the main criterion and belief, so the purpose-first page of
  17 November is unchanged. BUCSS's test is two-sided, so a one-sided
  replication is planned as BUCSS's two-sided test at twice its level
  (the same critical value in the original's direction).
- **A conceptual replication of an ANOVA original changes no setting.**
  BUCSS's assurance allows for the original's sampling error and
  publication bias (Anderson, Kelley & Maxwell, 2017); nothing in BUCSS
  allows for a changed procedure changing the true effect, which is what
  makes a conceptual replication harder to plan. Raising the assurance
  for every conceptual replication would buy a larger sample with a
  number that does not answer that question, and would make "conceptual
  means 90%" a new convention with no basis. So the assurance stays at
  BUCSS's default of 80% unless the researcher chooses another, from
  the table of every level the results show, and the page says so in
  plain words. It points to the two routes that do address the change:
  planning from the smallest effect that would matter, as an ordinary
  power analysis on the original's card, and, for an effect with one
  degree of freedom, entering its estimate and F under "Another design",
  which has every goal and the variation between studies. The
  conceptual-replication button (the shrunk belief and more variation
  between studies) stays for the one-number designs, where it sets the
  parameter that describes the change.
- **ANOVA cards.** E7, E8, E18, E20, E21, E22, E54 and E55 are marked
  `anova` in `forms.yaml`'s `replication_effects`, so a plan opened from
  one starts on "An ANOVA effect"; entering them under "Another design"
  is not flagged as a mismatch. The three-factor ANOVA (E56) is left
  out: BUCSS's general functions need the effect's degrees of freedom
  worked out by hand, which is for a later change.
- **Validation.** Every number is BUCSS's: tests check powerkit's
  results against direct calls, and against the figures recorded on
  17 November (86 and 152 people for Shnabel et al.'s interaction). A
  published example is left as a placeholder for the maintainer to
  transcribe (`test-validation-replication.R`).

## 2026-11-18 · Replication plans: an original analysed with both a significance test and a Bayes factor

Many papers report a t-test's p-value and a default Bayes factor for the
same comparison. The replication plan now has "Both: a significance test
and a Bayes factor" beside the three single analyses.

- **The effect comes from the test.** The test's effect (d, d_z, r, or
  the t statistic) is the original's most direct report of its estimate.
  Reading the effect back out of the Bayes factor (as the Bayes-factor
  route does, by inverting BayesFactor's `ttest.tstat()`; Ly et al., 2018)
  would add rounding in the reported Bayes factor to a number the paper
  already gives. So the engine is called exactly as for a test original,
  and every goal, the BUCSS comparison and the card's effect field work
  as they do for one.
- **The Bayes factor's prior is kept.** For a t-test, the scale of the
  original's Cauchy prior is passed as `original_prior_scale`, so the
  goal "Evidence for an effect, from the original's own Bayes factor
  test, repeated" repeats the test the paper ran rather than the default
  one. The Bayes factor itself is optional and is recorded in the
  write-up with its prior.
- **The main criterion is not changed.** With "The usual one" chosen, a
  plan for confirming the effect uses a significant result, as for a
  test original; the Bayes factor goals stay available to choose or to
  report beside it. Choosing between them is the researcher's call.

## 2026-11-18 · Defaults the researcher can see; the Brown-Forsythe test first for two variances

- **How powerkit sets defaults.** A preselected test is fine when it sits
  in the input screen's dropdown, where the researcher sees it every time
  and changes it in one click. What powerkit avoids is G\*Power's
  pattern: defaults in an options menu few people open, or method choices
  a card makes without showing them. So: preselect where the literature
  shows one method is better (Welch's tests, the Brown-Forsythe test);
  preselect nothing where the researcher's study decides the answer (the
  ANCOVA's measured or fixed covariates); and put every method choice a
  card makes on its input screen (`next.md` item 27). Cards say which
  tests they can run and leave the choice to the researcher, without
  extra warnings steering them.
- **Two variances (E53).** The Brown-Forsythe test is now preselected,
  with Levene's test and the F test in the same dropdown (Departure 32):
  the F test's false-positive rate was 12% with skewed and 43% with
  heavy-tailed scores at alpha .05, against about 5% for the
  Brown-Forsythe test, at a small cost in power with normal scores
  (0.466 against 0.518 at 200 people, variances 1.5 and 1).
- **Not an assumption-check category.** Testing equal variances before a
  t-test or ANOVA is the use most people know (SPSS prints Levene's test
  beside every independent-samples t-test), but powerkit plans studies,
  and its t-test and one-way ANOVA already preselect Welch's tests
  (`Delacre2017_welch`, `Delacre2019_welch_f`). The card stays one
  analysis, spread as the research question; the search finds it under
  Levene's test, the Brown-Forsythe test, the F test of two variances,
  equality and homogeneity of variances, and opens it with that test
  chosen. McNemar's three tests are searchable the same way.
- **One-sided tests.** Only the F test and McNemar's exact test have a
  one-sided version, so the direction question is shown with them alone.

## 2026-11-18 · Replication plans: the publication filter, and the other routes beside BUCSS

BUCSS's sample sizes can grow far past the original's: for d = 0.6 with
40 per group, a significant replication with 80% power needs 162
participants at 50% assurance and 6,336 at 80%. That is BUCSS working as
designed (an original near its threshold is, once the significance
filter is undone, consistent with a very small effect), but shown alone
it reads as a sample size researchers must reach, and it would rule out
most conceptual replications and extensions.

- **The publication filter is the researcher's to set.** The plan asks
  whether the original was published because it was significant. The
  default is BUCSS's own assumption (yes, or unknown). "No: it would
  have been published whatever it found", for a Registered Report or a
  journal that publishes null results, passes `alpha_prior = 1`, which
  corrects for uncertainty only (Anderson, Kelley & Maxwell, 2017,
  p. 1552); the example above then needs 90 and 194. The engine's
  `replication_bucss()` and `replication_planning()` take
  `publication_filter`.
- **Large numbers are explained, not just shown.** When the higher
  assurance needs over three times the 50% figure, over ten times the
  original's sample size, or can't be planned at all, the result says
  why, and that the number is a finding about the original (how little
  it pins down the effect), not a sample size to reach.
- **Other routes are offered as equals**, each with where to do it: the
  smallest effect that would matter (suited to conceptual replications
  and extensions); what the researcher's resources allow, reporting what
  that sample can show (Lakens, 2022); a sequential design (the Bayesian
  planning tool); several originals or a meta-analysis; and the
  publication filter itself. No route is recommended over the others:
  which fits depends on the study.
- **50% beside 80% for ANOVA originals.** 80% stays the default, as
  BUCSS's own; the 50% figure (planning for the corrected estimate
  itself) is now stated under the headline, not only in the table.

## 2026-11-18 · Replication plans: an ANOVA original's full goals, and the smallest effect for one with several degrees of freedom

Queue item 28, the first of its remaining parts. Until now an ANOVA
original had one goal (a significant F test, BUCSS's corrected sample
size), while a t-test original had every goal, three beliefs, variation
between studies and its own smallest effect. Nothing about an ANOVA
justified the difference for most effects researchers replicate.

- **An effect with one numerator degree of freedom goes through every
  goal.** A factor with two levels, or a 2 x 2 interaction, is a
  comparison of two means, and its F is the square of that comparison's
  t, F(1, df) = t² (Lakens, 2013). The engine
  (`replication_planning()` with `design = "anova_between"`,
  `"anova_within"` or `"anova_mixed"`) moves the effect to the
  comparison it is and plans it as that t-test original, t = sqrt(F),
  converted to d as for any t statistic (Lakens, 2013). Which comparison
  each effect is:
  - a between-subjects factor with two levels: two groups, the two
    marginal means;
  - a between-subjects 2 x 2 interaction: two groups, d being half the
    difference between the simple effects (its standard error with N / 4
    a cell is that of two groups of N / 2);
  - a within-subjects factor with two levels or 2 x 2 interaction:
    pairs, each person's difference (or difference of differences), d_z;
  - in a mixed design, the between-subjects factor with two groups: two
    groups on each person's mean;
  - the within-subjects factor with two conditions: pairs, each person's
    change;
  - the 2 x 2 interaction: two groups on each person's change.
  No new maths is involved: the conversions are the published ones the
  t-test originals already use. BUCSS's correction stays beside the
  goals and is the ANOVA's own function. For the mixed 2 x 2 interaction
  it gives the same numbers as the two-group t (the error df are the
  same), which the tests check. The goals judged against the original's
  effect work on its estimate and standard error, so the ANOVA's error
  degrees of freedom matter only to small telescopes and the Bayes
  factor t-test, through the t-test's df. Where the two differ (a
  between-subjects factor averaged over another, the mixed design's
  within-subjects factor with three or more groups), the result says so
  and by how much. A one-sided test in the original's direction is now
  allowed for these effects, in BUCSS as for a t-test (its two-sided
  test at twice the level).
- **An effect with several degrees of freedom gains a goal from the
  smallest effect that would matter.** It has no one number for the
  other goals, so the plan offers two routes to a significant F test,
  side by side. One is BUCSS's correction of the original, as before.
  The other is the researcher's smallest effect that would matter, as a
  partial eta-squared, through the matching ANOVA card's own F test
  (`replication_anova_smallest()`: `run_spec()` on a spec given by its
  partial eta-squared, so pwrss's `power.f.ancova()` or
  `power.f.mixed.anova()`). There is no default value: the smallest
  effect that matters is the researcher's judgement, and the original's
  effect is not a guide to it. Within-subjects and mixed designs take it
  as those analyses report it (`eta_source = "published"`), so no
  correlation between measurements is asked for. A within-subjects
  design with two factors has no card that takes a partial
  eta-squared, so the plan says to plan it from its means on its card.
- **The design list says where the designs it doesn't name go.**
  - An ANCOVA's effect with one degree of freedom (the adjusted
    difference between two groups) is one number, so "Another design"
    gives it every goal. BUCSS has no ANCOVA function, so there is no
    corrected figure.
  - With three or more groups, the one comparison the hypothesis is
    about is entered the same way.
  - No published method plans a replication from a MANOVA's result, so
    a MANOVA is planned as an ordinary power analysis on its card, from
    the smallest effect that would matter, or its one focal outcome and
    comparison is replicated as its own design.
- **A conceptual replication of a 1-df ANOVA original** is planned as
  any one-number original's is: the shrunk belief and more variation
  between studies. One with several degrees of freedom still changes no
  setting, and now points to the smallest-effect goal on the same page.

## 2026-11-19 · Replication plans: the "show it is absent" default and the reliability correction

Two method choices in the replication planner, recommended in the review
of its criteria, are kept as the defaults.

- **"Show it is absent".** A Bayesian t-test original (a Bayes factor or a
  posterior, for two groups, one group or pairs) is planned with the Bayes
  factor t-test for no effect; every other original with the equivalence
  test against the smallest effect that matters (d33 when none is entered
  and the original had a significance test). Both are planned for a true
  effect of zero, so their chance of showing absence is the one planned.
- **A changed measure's reliability.** When the replication's outcome
  measure is more or less reliable than the original's, the original's
  effect is attenuated by the square root of the ratio of the two
  reliabilities (Schmidt & Hunter, 1996): d directly, r through Fisher's
  z, the original's z kept the same in both. It is optional, stated on the
  result and in the methods paragraph, and small telescopes and BUCSS,
  which work in the original's own units, are left out when it is used.

## 2026-11-19 · Replication plans: criteria that fit every kind of original

A review of the replication plan across every design and every way an
original can be analysed (a p-value, a Bayes factor, a posterior, or
both) found combinations whose usual criteria failed or reported nothing
that could show the effect is absent. The rules are now:

- **The criterion that can show absence is one planned for no effect.**
  With a Bayes factor main criterion it is the Bayes factor t-test for
  no effect where the design has one (two groups, one group, pairs, a
  1-df ANOVA effect); otherwise the equivalence test. This replaces the
  17 November rule's replication Bayes factor for a correlation or
  another design: the engine plans that Bayes factor's chance of
  evidence *for* the original's effect, not its chance of evidence
  against it, so it could not show absence with a planned chance
  (conventions.md, Departure 30). An interim version (18 November)
  reported nothing in its place.
- **"Confirm" for a Bayesian original whose own test can't be repeated**
  (a correlation or another design, from a posterior) uses the
  replication Bayes factor, keeping a Bayesian original's plan Bayesian;
  it was significance before 18 November.
- **"Show it is absent" for a Bayesian original** uses the Bayes factor
  t-test for no effect where the design has one, as "confirm" uses the
  Bayes factor t-test for an effect. Elsewhere it stays the equivalence
  test, which for a Bayesian original needs the researcher's smallest
  effect (d33 rests on a significance test): the planner now asks for it
  before running, instead of failing after.
- **Criteria the original can't give are greyed out** in the list (the
  Bayes factor t-test for a correlation or another design; small
  telescopes for a Bayesian original or another design), and a Bayes
  factor original of a correlation or another design is told at once to
  give its posterior or its test instead (a Bayes factor gives the
  effect only for a t-test).

Recommendation: these defaults, because each keeps the plan within the
framework the original was analysed in and every reported criterion has
a planned chance. The maintainer may prefer the equivalence test for
every "absent" plan; that is one line in `replication_resolve_goals()`.

## 2026-11-19 · A Bayesian confirmation criterion follows the available design

For a Bayesian original and a confirmation aim, the planner suggests repeating the Bayes factor t-test where that test is available. A Bayesian original with another design suggests the replication Bayes factor. An explicit main criterion stays selected when the original changes.

When the original's publication process is unknown, compare BUCSS sample sizes for publication requiring significance and publication regardless of the result. Saved plans retain their publication assumption.

## 2026-11-19 · Replication plans: "settle it either way" shows both sample sizes

A replication meant to settle a question either way needs two things: a
good chance of showing the effect if it is there, and a good chance of
showing it is absent (a Bayes factor for no effect, or an equivalence
test) if it is not. Evidence for no effect builds up more slowly, so the
second usually needs many more people than the first. Until now the plan
gave the first number and warned when the second was out of reach.

The plan now gives both sample sizes in its headline and its methods
paragraph, says which is larger, and recommends planning for the larger,
which gives at least the chosen chance of a clear answer whichever is
true; the note under the result explains why the two differ and offers a
sequential design as the alternative. The main criterion's sample size
still sets the plan's other numbers (recruitment, the chances table), so
nothing changes without the researcher choosing it: they enter the
larger number as "a sample size you could analyse" under Goals to see
every criterion's chance there.

## 2026-11-19 · E25: the two-sided exact binomial test offers binom.test()'s p-value

Two-sided exact binomial tests form their p-value in different ways.
pwrss's `power.exact.oneprop()`, E25's default, puts alpha / 2 in each
tail; R's `binom.test()` adds up the probability of every count no more
likely than the one observed, so its tails need not hold half each. For
20% against a fixed value of 10% at alpha .05 the first n with 80% power is
94 by equal tails and 83 by `binom.test()`, and the card did not say which
it used.

- **Both are offered.** The test-version choice lists "alpha / 2 in each
  tail" and "the p-value R's binom.test() gives", because R users run the
  second and should plan for the test they will run.
- **Equal tails stays the default**, as the route E25's validation was
  built on; the write-up names the rule used for a two-sided test.
  One-sided, the two are the same test.
- **How it is computed.** No package computes `binom.test()`'s power, so
  it is summed over every count from `binom.test()`'s own steps
  (`backend-binom-test.R`), the approach `backend-corrected-exact.R` takes
  for `prop.test()`, with its p-values checked against `binom.test()` on
  every count. The engine's G*Power comparison for E25 uses a fixed value
  of 0.5, where the two rules agree; which rule G*Power uses for other
  fixed values is not checked yet.

## 2026-11-19 · Concise labels, the same with explanations on or off

Many labels carried their own explanation, as a clause after a colon or
in brackets ("Whether the effect is there or not: either answer would
tell me something"; "Optional: unequal groups in the replication, as
group 2's size over group 1's, such as 2 for twice as many in group 2").
Swapping in short names with explanations off was considered and
rejected, because it would undo the 17 November 2026 decision that a
screen's labels read the same in both modes, which was taken after
mode-swapped names gave two boxes the same heading. Instead:

- A label is the question or quantity itself, in full words, kept short
  (the replication planner's test caps labels and choices at 75
  characters). No symbol stands in for a word: "Significance level", not
  a Greek letter.
- What a long label explained moves to the field's help, shown with
  explanations on and behind the field's info button with them off. A
  text box's examples go in the box as placeholder text.
- Text that only explains is hidden with explanations off, as field help
  already is.

The replication planner follows this from 19 November 2026; queue item
29 applies it to the rest of powerkit.

## 2026-11-20 · Package faults from the calculation audit, and both tails for two-sided z tests

- **E36, equivalence of a correlation or two proportions:** planned with
  pwrss for the tests TOSTER runs, not with TOSTER's planning functions,
  which give wrong answers (docs/conventions.md, Departure 33). Two
  proportions need 10 people a group, `twoprop_test()`'s own minimum.
- **E69 and E43, two-sided z tests whose package formula counts one tail**
  (statpsych's for Cronbach's alpha, powerSurvEpi's for a measured score in
  a Cox regression): powerkit counts both tails, the two-sided test's
  power (Departures 34 and 35). Sample sizes are unchanged in practice.
- **E77:** pmsampsize's answer is reported, with a check of the precision
  criteria it does not enforce.
- **E75, one yes/no per condition:** kept refused until a larger null
  check (`next.md`).

## 2026-11-20 · Which validation expectations agents may change

The validation files mix values transcribed from published sources or
G*Power, which the maintainer owns, with analytic, simulation and Type I
error checks written with the code. The rule in CLAUDE.md now protects
the first kind outright; the second may change only as part of a method
change the maintainer has approved, stated in the pull request. Two
checks written with the code were wrong under the old rule and are
corrected: E69's null-value test expected the one-tail 0.025 (simulated
scales reject 5.2%), and the minimum-effect simulation still simulated
the test planned before 12 November 2026.

## 2026-11-20 · The critical effect size and the sample size rule in the methods text

Perugini et al. (2025) recommend reporting the critical effect size in
empirical articles, most strongly when the sample size was not planned
a priori, and name no section for it. A planned-sample methods paragraph is
the case where they say the interpretation is already straightforward. So the
sentence stays on the results screen and in the full methods version, and
appears in the short paragraph only when the goal is the smallest detectable
effect, where it keeps "detect" from being read as the smallest significant
observed effect. The full version also gains a sample size rule line (the
number analysed, one analysis at that size, no interim looks), the item a
preregistration asks for. The prototype statement in exported text stays
(decided 7 November 2026).

## 2026-11-20 · Repeated yes/no answers: the likelihood-ratio test only; quadrature not adopted

E75 now tests a yes/no outcome by the likelihood ratio only: with two or
more answers per condition, the designs it plans, the Wald test ran
about 6.2% at alpha .05 when people differ a lot while the
likelihood-ratio test, already the default and simr's for a factor,
stayed near 5% (`validation-log.md`, 20 November 2026). This is not a
departure. Fitting each study by adaptive Gauss-Hermite quadrature
(`nAGQ = 10`) instead of glmer()'s Laplace approximation was tested as a
way to allow one answer per condition with groups, and not adopted:
with one answer it kept the likelihood-ratio test too liberal in five of
eight settings (6.6% to 10% through the engine; the Laplace fit reached 15.6% in one), and
with two or three answers the two fits gave the same rates, so it would
cost about 40% more time for no gain where E75 runs. One yes/no answer
per condition stays refused (one group: McNemar's test or Cochran's Q).
Small groups with a rare answer still run about 7% with two answers per
condition; queue item 32 decides how to tell researchers.

## 2026-11-21 · Bayes factor tables: simulate the totals the sampling plan fixes

E6's contingency table Bayes factor scored each simulated table with the
sampling plan chosen (JASP's default, "Indep. multinomial, rows fixed")
but drew every table with only the total fixed (2 November 2026), so the
group sizes varied by chance while the analysis assumed they were set in
advance. That understated power: with 15 a group, rates .70 and .30,
prior concentration 1 and a threshold of 10, 36.0% instead of the 43.2%
for the plan the researcher described. When the plan fixes the rows (or
the columns), each simulated study now has those totals, at the table's
row (or column) shares of n in whole people (largest remainder), and each
row (or column) is drawn from its conditional probabilities; the joint
multinomial and Poisson plans keep the fixed total. The option's label
says the totals are set in advance, the gap is larger than the
simulation's error, and no other tool plans this power, so this follows
what the plan describes and is not a departure. Relabelling the option,
or offering only plans that match a fixed total, were the alternatives
considered: the first would knowingly report too little power for the
usual experiment, and the second would drop JASP's default analysis.

## 2026-11-21 · Replication planner: the size from which every larger replication meets the goal

The replication planner's BayesRepDesign goals are searched over whole
totals from the package's pors*() chance functions, not its ssd*()
searches, which assume the chance crosses the target once on a continuous
standard error. The pooled (meta-analytic) goal can be met by a tiny
replication, because the original's result carries the pooled estimate,
missed at moderate sizes, and met again at large ones; ssdMeta() also
reports numerical problems where the chance rises steadily
(upstream-questions.md, BayesRepDesign question 3). The planned size is
the smallest total from which every larger total, up to the largest
searched, meets the goal: a plan then does not rest on a size just below a
gap, and adding participants never loses the goal. Smaller totals that
also meet it are reported beside that size, and a goal met only by small
replications is reported as such and does not set the sample size. Every
total up to 1,000 is checked; beyond it a 400-point grid, with each change
pinned to the exact total by bisection, since the standard error falls
smoothly as the total grows. The exported R scripts use the same search.

## 2026-11-21 · Repeated yes/no answers: warn with the simulated Type I error

E75's likelihood-ratio test of a yes/no outcome finds differences that
aren't there more often than alpha when one answer is rare: 6.3% to
8.9% at alpha .05 with two or fewer of the rarer answer expected in the
rarest cell, and 7.3% with a 2% chance of yes even at 100 people a group
(validation-log.md, 21 November 2026). Fitting by quadrature did not
remove it (20 November 2026). Options were to refuse designs below a
minimum expected number of the rarer answer, or to run them and warn.
The design is a real one researchers run, so powerkit runs it and
warns. The grid showed no rule on the inputs that marks where the excess
starts (the expected count in the rarest cell, people a group and the
chance of yes each matter), so every yes/no run also simulates the test
with no difference at the planned sample size, with the run's seed and
number of studies, and the result, the write-up and the planning
document state that rate among the analysis's limitations when it is
more than 2 Monte Carlo SEs above alpha, with the advice the grid
supports: more answers from each person in each condition, which helps
more than more people. The extra cost is one simulation at the planned
sample size. Counts and ordered categories are unchanged.

## 2026-11-21 · One proportion: the z test offered beside the exact binomial test, its power summed over the counts

Many researchers test one proportion against a fixed value with the z test
(R's `prop.test()`, which applies the continuity correction by default, or
the equivalent chi-square test against the fixed value). E25's card named it as an alternative but offered only the exact
binomial tests, so a researcher who will run `prop.test()` planned for a
different test. Part of the audit of method choices (next.md item 25).

- **Choice:** E25 offers the z test without (`z_test`) and with
  (`z_test_corrected`) the continuity correction beside the two exact
  binomial tests. The exact binomial test with alpha / 2 in each tail stays
  preselected, as in G*Power and pwrss; nothing about the researcher's study
  decides between the tests, so the dropdown shows the default and the help
  says to choose the test that will be run.
- **Method:** power is the probability of every count times whether
  `prop.test()` rejects on it, summed, as for `binom.test()`'s rule (19
  November 2026) and the corrected two-proportion test (worked out exactly
  over every possible result). pwrss's `power.z.oneprop()` uses a normal
  approximation, which is off by a few percentage points either way and
  cannot show that the correction often changes no decision; the sum is the
  test's own power, with no random error. Recorded as Departure 36
  (conventions.md), with its size: 78 people against pwrss's 86 without the
  correction, 89 against 96 with it, for 20% against 10% at 80% power.
- **Not offered:** the Wald version of the z test (the standard error from
  the observed proportion). `prop.test()` and pwrss's default
  (`std.error = "null"`) use the standard error under the fixed value, the
  score test; the Wald version can be added if researchers ask for it.

## 2026-11-21 · Informed priors for the Bayes factor t-tests, worked out exactly

- **Decided by the maintainer (17 November 2026):** plan Bayes factor
  t-tests with an informed analysis prior by an exact calculation in the
  engine, rather than waiting for a corrected `bfpwr::powertbf01()` or
  simulating studies.
- **What it covers.** E1, E2 and E3's Bayes factor version take a t
  analysis prior with any location, scale and degrees of freedom
  (`target_test > prior_location`, `prior_scale`, `prior_df`), as bfpwr's
  `tbf01()` defines it. Empty location and degrees of freedom keep the
  default JZS prior, which still goes to `powertbf01()`.
- **Method.** bfpwr's own Bayes factor; the t values where BF01 crosses
  the threshold found by root-finding (BF01 has one peak in t); the
  noncentral t distribution's chance beyond them; numerical integration
  over the normal design prior (`bayes-informed-t.R`). No simulation, so
  no random error, and a run takes a fraction of a second.
- **Departure 37** in docs/conventions.md records the difference from
  `powertbf01()` and its size.

## 2026-11-21 · New designs paused while colleague testing runs

While colleague testing runs, the queue's fixes come first: wrong or
misleading results, wording and assumptions, and the independent checks
of item 24. New designs and features wait, except a design that fixes a
current problem, such as a gap that sends researchers to the wrong
analysis. Why: testers are judging what is already there, and a check
that doesn't depend on a card's own package does more for trust in the
results than another design. Recorded at the top of docs/next.md.

## 2026-11-21 · The online app: no publishing by hand, and quiet tabs close sooner

Posit Connect Cloud's credits are now enforced: at the monthly limit the
account, and the online app with it, is paused until the reset. On the
free plan (20 credits) the app had used 16 by 21 November, three days
into the month, with eight publishes, five of them started by hand after
merges. The account moved to the Basic plan (100 credits) the same day.

- **Publishing:** the daily schedule is unchanged. A publish by hand
  ("Run workflow") is the maintainer's, for an urgent fix; pull requests
  and sessions don't start one after a merge (`CLAUDE.md`).
- **Keep-open message:** sent while the page is in view and has been used
  in the last 10 minutes (20 before), or while a calculation runs, so a
  tab left open stops holding the app up sooner. Answers on an input
  screen still come back from the browser's copy after a reconnect.

## 2026-11-22 · Input screens: settings that don't apply move into Settings

The plain-wording pass (queue item 26) measured the input screens with
explanations on: the longest (two groups, paired, ANCOVA, one-way ANOVA,
multiple regression) show about 550 to 650 words, about 40 of them
navigation, and their help already meets the wording rule. A cleaner
screen is better for the researcher, so what doesn't apply to the chosen
method moves into the folded Settings section, provided nothing that
changes a decision is hidden and no default becomes a new ritual. First
step: the simulation accuracy, used only when the analysis is simulated,
moves into Settings, and the Settings line names it ("Simulation:
Standard") whenever it applies. The claim (how many tests the conclusion
rests on) stays in view, as decided on 12 November 2026, since it can
change the significance level or the power each test needs. The line
"Fields marked optional can be left empty" is dropped: each optional
field already says so.

## 2026-11-22 · The full methods paragraph asks why the significance level and target power were chosen

Lakens (2022, "Sample size justification", Table 4; refs.bib
Lakens2022_justification) asks an a priori power analysis to list and
justify the significance level and the desired power. Until now, with no
reason entered, the paragraph stated the value alone and never said a
reason was missing (2026-11-08, "Conventional values start empty").
Decided: when no reason is entered, the full methods paragraph leaves a
bracketed prompt for each ("[Say why this significance level was
chosen.]", "[Say why this target power was chosen.]"), as it does for the
sample size rule, where the code is shared, and what a fixed sample's
data are for. The short paragraph still states the value alone, and a
reason, when entered, is written as a sentence as before.

## 2026-11-22 · Input forms: one info button per box

With explanations off, every field on an input form had its own info
button, so a box carried a column of them. Decided: each box with any
explanation has one info button in its top-right corner, as the
replication planner's boxes already do (2026-11-19); it opens or closes
every explanation in the box at once, and each still opens under its own
field, so a note that belongs to one field stays beside it. With
explanations on, nothing changes. To keep a whole box readable when it
opens, a field guide's labels (Example, Where to look, If unknown) sit
beside their text, its default "If unknown" line is one sentence, and the
opened notes in a box share one size and colour.

## 2026-11-22 · One style for folded sections, and underlines only for links

Folded sections used several markers (the browser's triangle, a chevron on
the results screen, underlined blue text) and underlines also marked
things that only fold open, so a reader could not tell a link to another
page from a section that opens in place. Decided: every folded section
opens from a small chevron that turns when it opens (except where a fold
has its own marker, such as the help "?" or an analysis group's arrow on
the right); a fold's title is not underlined, and underlining is kept for
links and for action words inside a sentence (it shows on hover for fold
titles). The optional sections at the foot of an input form (assumptions
and named alternatives, Settings, the guess) share one card, a row each;
the Settings row still shows its summary of the choices that change the
result.

## 2026-11-22 · Group treatment trials with a score use the Welch-Satterthwaite degrees of freedom

**Decision (maintainer).** For a group treatment trial (people randomised
one by one, the second condition delivered in groups) with a score
outcome, powerkit keeps the variance of powertools' `irgtt.cont()` and
tests it with the Welch-Satterthwaite degrees of freedom, (Uc + Ue)² /
(Uc² / (n − 1) + Ue² / (J − 1)), instead of `irgtt.cont()`'s own df
(Departure 38).

**Why.** The independent check of item 24 drew such trials as the input
screen describes them and analysed them by Welch's test of the people
taking part individually against the groups' means. Their power agreed
with Satterthwaite's df (.546 simulated, .548 by formula, at 10 groups
of 8 and 80 individuals, ICC 0.1, d = 0.4) and not with `irgtt.cont()`
(.512), whose df, a weighted average of J − 1 and n − 1 with no source
on its help page, are about half as many. The difference is under a
point with 30 or more groups and up to about 12 points with 4 to 6, so
the old answer asked for more groups than a trial needs. A yes/no
outcome still runs on `irgtt.bin()`'s z test, which has no df. The
question is recorded for powertools' authors in
`docs/upstream-questions.md`.

## 2026-11-22 · The planned contrast offers a one-sided test

The planned contrast card (E19) was two-sided only, because pwrss's
`power.t.contrasts()` has no one-sided option. A planned contrast is
usually a directional prediction (a linear trend up the doses, two
treatments above a control), and its one-sided power is the same
noncentral t with the critical value at alpha, so the card now offers the
direction choice every directional card has, with nothing preselected. The
same change bypasses a fault in pwrss 1.3.3: without covariates,
`power.t.contrasts()` gives the power at alpha 0.05 whatever alpha it is
passed (docs/upstream-questions.md, pwrss). The engine passes the
function's own noncentrality and df to pwrss's `power.t.test()`; at alpha
0.05, two-sided, results are unchanged. Not a departure: the test and its
noncentrality are pwrss's.

## 2026-11-22 · The factorial logistic regression offers the likelihood-ratio test

The factorial logistic regression card (E47) ran the Wald test of the
effect's coefficients only, the test Spower's `p_glm()` runs. R's usual
commands for this model, `car::Anova()` and `anova(test = "LRT")`, report
the likelihood-ratio test, so researchers commonly run it. The card now
offers it, as the type III test of the same hypothesis
(`car::Anova(type = 3, test.statistic = "LR")`), and preselects it; the
Wald test stays an option. With sparse cells the Wald test loses power
the likelihood-ratio test keeps (17% against 30% in a 2 x 2 example with
20 per cell), while the likelihood-ratio test runs a little above alpha
(about 7% at 0.05 there, where Wald's ran at 0.4% to 2.4%); the form's
help says both (docs/conventions.md, "Choices each card makes for the
researcher").

## 2026-11-22 · The factorial logistic regression asks which test will be run

The factorial logistic regression card (E47) offers three tests of the
same effect: Firth's penalised likelihood-ratio test (logistf), the
likelihood-ratio test and the Wald test. None is preselected. They test
the same hypothesis and differ in how the p-value is worked out, so the
power should be for the one the researcher will run, and the form says
when each fits. Firth's test was added because, with few events, the
likelihood-ratio test runs above alpha and the Wald test loses power,
while Firth's test kept false positives near alpha and kept the power
(docs/conventions.md, "Choices each card makes for the researcher"). This
replaces the same day's preselection of the likelihood-ratio test.

## 2026-11-22 · Input screens leave equivalent tests and corrections to the researcher

Extends the factorial logistic regression decision of the same day (no
test preselected where several test the same effect) to every card. Where
the alternatives test the same hypothesis and the literature does not
make one clearly better, the menu starts on "Choose one", with the usual
option marked: the yes/no-outcome test on the mixed-model cards (E33,
E67, E68, E41, E62; Wald marked as the usual one, the p-value glmer's
summary reports), Satterthwaite's or Kenward and Roger's degrees of
freedom (Satterthwaite's marked), E75's count test, E70's and E32's
choice between the whole outcome and one category (a choice of
hypothesis, so nothing is marked), and E71's test statistic (the
likelihood ratio marked). Where a method is clearly better it stays
selected, under the rule that the better method is the default: the
likelihood-ratio test on E63, where the Wald test rejected 6.2% of 2,000
null studies at alpha .05, now says so on the screen. Whether to adjust
pairwise comparisons depends on the claim (Rubin, 2021; Mayo, 2018), so
the adjustment starts unselected, with Holm's method recommended among
the adjustments; the whole-study finder's rule for two or more main
analyses likewise starts unselected instead of at "each analysis on its
own". The Greenhouse-Geisser correction stays selected (Departure 26). The mediation
cards' analysis menu also starts unselected, with PROCESS's ordinary
regression and percentile bootstrap marked as the usual one: researchers
report the analysis they run, and simple mediation opened on the
joint-significance quick estimate, which can give a sample size about
10% short; it stays as an option, described as a rough first look.

## 2026-11-22 · Questions about the study and levels like alpha start empty

A review of every option the input screens fill in before the researcher
chooses found 51 questions that describe the study itself (which effect
is tested, the outcome type, who is assigned, whether participants see
every condition, what a meta-analysis or prediction model is for)
starting on the commonest or first answer. A researcher who clicks
through then plans a different study from their own, the failure the
21 November finder audit set out to remove, and the cards disagreed
(E59 chose the interaction where E7, E20, E21, E55 and E56 leave "Which
effect" empty). They now start on "Choose one". Levels that work like
the significance level, which has started empty since 8 November 2026,
now do the same, with the usual value one click away: the confidence
level, Tucker's congruence target (Lorenzo-Seva & ten Berge, 2006), the
whole-study screen's significance level and target power, the
replication planner's Bayes factor threshold and BUCSS assurance, and
the Tools tab's targets. A correlation between factors or predictors
starts empty, since 0, the old value, is the most hopeful case. The
replication planner's direction and between-study variation start
unselected; its quick answer still fills in the usual settings, visibly
(the variation at Kenny and Judd's smallest example, decided 15 November
2026). The Tools Bayes factor planner no longer starts at d = 0.5, a
"medium effect" default the app says it never uses. Kept: equal group
sizes, one SD throughout, two mediators (the number validated), the
published criteria of Riley and colleagues, the RMSEA null of 0.05
(MacCallum et al., 1996) and the 95% limits of agreement.

## 2026-11-22 · Multiple regression: measured predictors by default

The independent check of the multiple regression card (E24, queue item 24)
found that its F tests, pwrss's `power.f.regression()` and G*Power's fixed
model (noncentrality f² N), give about 1 to 2 points more power than
studies whose predictors are measured afresh each time: 75.3% against
73.8% simulated for two predictors added to three at N = 150 (20,000
studies). The maintainer chose measured predictors as the default, with
G*Power's fixed version kept as an option.

- **Method:** the fixed-predictor power averaged over multivariate normal
  predictors (Shieh, 2007): given the predictors the noncentrality is f²
  times a chi-square on N − 1 − (k − q) df, so power is one integral. No
  package powerkit builds on computes it (pwrss 1.3.3, MBESS 5.0.1 and
  WebPower 0.9.4 take the fixed model), so it is written in the engine
  from the published result and checked against simulated studies.
- **Input screen:** the card asks whether the predictors are measured or
  set by the design, preselecting neither, as the ANCOVA card does for
  its covariates (18 November 2026, nothing preselected where the study
  decides). A spec without the setting is planned with measured
  predictors.
- **Recorded as** Departure 39 (conventions.md), shown on the result
  screen and in the methods paragraph. The Bayes factor versions on the
  same card still take the predictors as fixed; changing them is queued.

## 2026-11-22 · Multiple regression's Bayes factors: measured predictors too

The decision of the same day to plan multiple regression's F tests with
measured predictors by default (Departure 39) covers the card's Bayes
factors, which answer the same questions and had taken the predictors as
fixed in the same way.

- **R-squared against 0:** the Bayes factor rises with F, so its power is
  the F test's measured-predictor integral with the F at which BF10
  reaches the threshold in place of the critical value. Still exact.
- **An R-squared increase or one coefficient:** each simulated study now
  draws the noncentralities of its sums of squares first, as the
  predictors vary, then the sums of squares as before; checked against
  `lm()` and `lmBF()` on data sets with new normal predictors in each.
- **Size:** a few people, as for the F tests: 193 against 189 for
  R-squared .10 with three predictors at a threshold of 10.
- **Input screen:** the question about the predictors is asked for the
  Bayes factors too, preselecting neither answer; predictors set by the
  design keep the fixed-predictor answer.

## 2026-11-28 · Name another program only to find a number or match a setting

A methods paragraph is read as a description of what was done, and an
input screen as a description of the choice in front of the researcher.
A sentence such as "as in G*Power" says which program someone else might
use rather than what the analysis does, and it ties powerkit's choices to
another tool's conventions instead of to the reasons for them.

**Rule.** Powerkit names another program in what researchers read only
where it helps them:

- find a number in their own output (for example "SPSS calls them
  Exp(B)", or "lavaan, Mplus and other SEM software report this"); or
- match a setting in the software they will analyse with (JASP's default
  priors and sampling plans, a test's continuity-correction default,
  PROCESS model numbers).

Everything else states the method by name. In particular:

- **No other power-analysis program** (G*Power, MorePower, PANGEA,
  PAMLj, BFDA and the like) is named on an input screen, the results
  screen, a write-up or the R script's lines. A departure from common
  practice is still shown and stated, as conventions.md requires, by
  comparing methods ("the usual planning formula is for the classical F
  test", "treating the covariates as fixed gives a little more power").
- **Write-ups** (the short and full methods paragraphs, the ethics
  paragraph, the planning document and the study plan report) state each
  departure in the words of `departures_methods` in forms.yaml and each
  known difference in `known_differences_methods`. The full write-up's
  headings read "Where these methods differ from common defaults" and
  "Where other methods give a different answer".
- **Kept:** the packages Powerkit runs, cited as attribution for what
  calculated the result; a published source of a formula, such as a
  manual's section, on the card and in the R script; and the cards'
  validation records, which say what each result was checked against.
- **Guard:** app/routing/tests/testthat/test-writeup-software.R checks the
  departures and known differences, the write-up's wording and a
  calculated write-up, every input screen's labels, choices, help and
  notes, the cards, and the R script's lines.

This replaces the first version of this entry (earlier on 28 November
2026), which still let input screens name another program where its
answer differs.

## 2026-11-28 · One earlier study's F on the ANOVA screens

When an ANOVA or ANCOVA effect comes from one earlier study's F, the screen
asks how to plan from it, with nothing chosen, and offers both corrections:
BUCSS's correction for publication bias and uncertainty (Anderson, Kelley &
Maxwell, 2017) first, and safeguard power (Perugini, Gallucci & Costantini,
2014) second, beside planning from the F as published.

- BUCSS corrects for both sources of inflation in a published estimate. It
  gives a sample size, so it is offered for that goal and shown beside the
  plan's own sample size. It is not offered on the ANCOVAs, because BUCSS has
  no design with covariates. It assumes the earlier study had the same design,
  and refuses an F whose degrees of freedom don't match.
- Safeguard power works for every goal and on the ANCOVAs. It plans with the
  lower end of the two-sided interval around the partial eta-squared
  (effectsize's `F_to_eta2()`), as the t-tests do for d and r. It corrects
  for uncertainty, not for publication bias.

Why: a partial eta-squared from one published study is the most inflated
effect a plan can start from, and the ANOVA screens could only warn about it.
Offering both keeps the choice with the researcher, with the method that
corrects for publication bias listed first.

## 2026-11-29 · Precision planning for a risk difference, a raw mean, a paired difference and kappa

The confidence interval card (E46) gains four estimates that precision
planning in clinical and behavioural research commonly needs (Machin,
Campbell, Tan and Tan, 2009, chapters 10 and 14), each from a package:

- A difference between two independent proportions: presize's
  `prec_riskdiff()`, with Newcombe's hybrid score interval as the
  default (presize's own default: equation 10 of Newcombe, 1998, which
  presize's help cites, built on Wilson's interval for each proportion,
  the default of the card's single-proportion plan), and Miettinen-Nurminen,
  Agresti-Caffo and the Wald interval as options. The Wald interval is
  kept because it is the textbook formula researchers compare with.
- A mean and the mean of paired differences in the outcome's own units:
  presize's `prec_mean()`, the t interval. Machin and colleagues' formula
  uses z, which gives slightly smaller samples (157.4 against 160 for an
  SD of 0.32 and a width of 0.1); the t interval is the one researchers
  report, so it is the only option.
- Kappa: kappaSize's `CIBinary()` to `CI5Cats()` (Donner and Rotondi's
  goodness-of-fit approach) for an interval symmetric about the expected
  kappa. presize's `prec_kappa()` wraps the same functions but passes
  twice the alpha (a 95% interval planned as a 90% one), so powerkit
  calls kappaSize directly. For Machin and colleagues' Example 14.4 this
  gives 1,547 subjects against their 1,516 (a different large-sample
  formula); simulated Fleiss kappas at 1,547 give the planned width.

Recommendation for the maintainer: keep these defaults (Newcombe for the
risk difference, t for raw means, kappaSize for kappa).

## 2026-11-29 · A screening measure's accuracy: estimated or tested, and both AUC methods

The first part of diagnostic accuracy (`next.md` item 13 (b); roadmap B63)
is a card of its own, "Check how well a measure picks out people with a
condition" (E79), reached from the aim question. It plans for the width
of confidence intervals, not for power: a validation study of a
questionnaire against a clinical interview usually reports its
sensitivity, specificity and AUC with intervals, rather than testing them
against a set value. A second card (E80) tests a sensitivity or
specificity against a set value, or compares two measures in different or
the same people (Machin, Campbell, Tan and Tan, 2009, Equations 13.15 to
13.18). The aim leads to a question of its own (A1) that chooses between
the two.

- **The prevalence is always asked for.** Sensitivity is estimated only
  from the people with the condition and specificity only from the rest,
  so each group's number is divided by the prevalence, or one minus it
  (Machin et al., Equation 13.16; presize's `prec_sens()` and
  `prec_spec()`). That total gives the expected numbers, so about half of
  such studies end up with fewer people with the condition than the
  interval needs; the result says how likely that is (a binomial
  probability), rather than adding a margin of its own choosing.
- **The AUC's standard error: both methods, Hanley and McNeil's first**
  (the maintainer's choice, 29 November 2026). presize's `prec_auc()`
  (Hanley and McNeil, 1982) is the default; Obuchowski and McClish's
  (1997) binormal formula, which Machin et al. tabulate, is an option,
  written in the engine because no package exports it. In simulated
  studies of normal scores both standard errors were larger than the
  AUC's spread across studies, Hanley and McNeil's by less. The size of
  the difference is Known difference 18 in `conventions.md`.
- **Reference intervals** (the book's Section 13.2) are left out: they
  plan a normal range of a clinical measurement, which behavioural
  researchers rarely need; test norms are planned from their own
  sampling designs.
- **Tests of a sensitivity or specificity reuse the engine's tests.** A
  sensitivity is a proportion among the people with the condition, so the
  one-proportion, two-proportion and McNemar tests (cards E25, E5 and E26)
  run unchanged on those people, with `target_test > accuracy` and the
  prevalence giving the number to recruit (no new maths). The defaults are
  those cards': the exact binomial test (which gives the book's exact
  total of 133 in its Example 13.3), the uncorrected z test (the book's
  Equation 13.17, 200 in its Example 13.4) and McNemar's exact test.
- **Two measures in the same people: the correlation is asked for, not
  assumed.** The book's Equation 13.18 assumes the two measures' results
  are unrelated among the people with the condition. Measures of the same
  condition usually agree more than that, and then fewer people are
  needed, so the card asks for that correlation (phi), with 0 described as
  the cautious value the formula assumes. At 0 the uncorrected chi-square
  test needs about the formula's number (27 with the condition against
  25.6 in Example 13.4); the exact test needs 30. The book's software
  gives a smaller total for this example (80 in all) that these methods
  don't reproduce; its published values are left for the maintainer to
  transcribe and compare.
- **Attrition isn't offered with a prevalence yet**: the two would
  compound, and the engine refuses the pair rather than choose an order.

## 2026-12-02 · Several tests: ask the claim, name the correction, plan at its strictest level

The input screen's question "How many tests does your conclusion rest on?"
starts with no answer, as the significance level does: whether a
conclusion rests on one test or several is the researcher's to say, and a
preselected "One test" let a study of several confirmatory tests go
uncorrected without the question being read.

When the claim is corrected ("several claims from a related group,
corrected as a group", or "any of several"), the researcher may name the
method they will report (optional: every method but Šidák's is planned
at the same level, so the choice names the method in the write-up; left
blank, the test is planned at Bonferroni's level), chosen by purpose. For confirmatory tests,
where one false positive would undermine the conclusion, the menu marks
Holm's method as recommended: it controls the same familywise error as
Bonferroni's under any dependence and never has less power; Bonferroni's,
Holm-Šidák, Šidák's and Hochberg's are the alternatives. For exploratory
tests it marks Benjamini and Hochberg's false discovery rate as
recommended (Benjamini & Hochberg, 1995), which controls the expected
share of false positives among significant results rather than the
chance of any. The question's help says that adjusted p-values and a
lowered significance level are the same correction written two ways. A single test's power under a stepwise method depends on the other
tests' p-values, which are unknown when planning, so each test is planned
at the strictest level its method can apply to it: alpha / k for
Bonferroni's, Holm's, Hochberg's and the false discovery rate (each
rejects any p-value at or below alpha / k), and 1 - (1 - alpha)^(1/k) for
Šidák's and Holm-Šidák. The power shown is therefore a lower bound under
the stepwise methods, so the sample size may be larger than they
need; the result and write-up say so. No setting changes this, because
any less strict level could overstate the power.

A stepwise method's own power depends on how many of the tests have a
real effect and how their statistics are correlated: with one real effect
Holm's method has Bonferroni's power, and with six real effects of
d = 0.5 correlated 0.3 it needs about 164 people for 80% power against
Bonferroni's 198. That needs the tests simulated together, so it is
offered where an established package does it, beside the safe number
rather than in place of it, because the gain rests on two assumptions the
safe number doesn't need:

* For several outcomes of one randomised comparison (two independent
  groups, a cluster-randomised or a multisite trial), the result offers
  the method's own sample size or power from PUMP (Hunter, Miratrix &
  Porter, 2024), the package powerkit already uses for joint power, which
  applies Bonferroni's, Holm's or Benjamini and Hochberg's procedure to
  correlated test statistics (`corrected_power()`). The researcher says
  how many of the tests have a real effect (nothing is filled in) and how
  correlated the outcomes are; "not sure" tries 0, 0.3 and 0.6 and plans
  for the least favourable. Bonferroni's number from the same simulation
  is shown beside it. PUMP has no Hochberg procedure; Hochberg's method
  rejects whatever Holm's does (Hochberg, 1988), so Holm's number is
  shown as a bound for it. The Šidák methods are not offered: Šidák's is
  exact at its level, and Holm-Šidák stays at Šidák's level.
* Whole-study simulation applies Holm's, Hochberg's or the false
  discovery rate with R's `p.adjust()` to the main analyses' p-values in
  each simulated study, so its powers are the method's own. Indirect
  effects are tested by Monte Carlo confidence intervals, which give no
  p-value, so with one among the main analyses each main analysis stays
  at the strictest level, and the result says the power is the least the
  method gives.

Other cards keep the safe number: a correlated-tests simulation for
them would mean writing new simulation code with no package behind it.

Study plans and whole-study simulation gain the "corrected as a group"
claim, so the choice offered on a single input screen is also available
for a plan. The significance level's prompt and the study plan's settings
now ask for the level for the whole set, since Powerkit adjusts it, and a
level that looks already divided by the number of tests is flagged.
