# Open questions for backend packages

Technical questions about packages powerkit builds on that are not yet
answered. Each would be raised with the package's authors, for example as
an issue on the package's repository. Questions that were raised and
answered are recorded in `docs/conventions.md` (Departures 4 and 8) and
`docs/decisions.md` ("Upstream reports fixed; upstream watch").

Before contact, follow the [author-review preparation protocol](release-readiness-review.md#preparing-package-author-contact-and-a-validation-paper):
verify the current package version, attach a minimal direct-package
example and its environment, distinguish uncertainty from a confirmed
fault, and ask a small number of specific questions. Technical replies,
collaboration, paper authorship and endorsement are separate. This
register alone does not mean a question has been sent or answered.

## Exposure and recheck register

*Reviewed 4 November 2026 against the adapters and the questions below.*
An open upstream question is not automatically an exposed Powerkit defect.
"Bypassed" describes the current route, not a claim that upstream fixed it.
Independent numerical evidence is named where recorded; a source inspection
alone is not an independent numerical validation. The detailed questions
below retain their reproduction information and limitations.

| Package / affected variant | Evidence to retain | Current exposure and mitigation | Recheck condition |
|---|---|---|---|
| InteractionPoweR: regression-interaction sensitivity from correlations | Known differences 1/7; formula/df inspection and recorded comparison with G*Power | Used with the disclosed fixed-model convention; not evidence of random-predictor equivalence | New version, clarified effect definition/df, or replacement method; repeat the same fixed and simulated comparisons |
| powertools: binary cluster/multisite outcome, variance multiplier 1.2 | Source inspection; source of multiplier remains unknown | Approximation retained and disclosed; provenance question remains open | Author supplies derivation or implementation changes; check representative event rates and ICCs |
| powertools: varying cluster sizes with a binary outcome | `re.clustsize.bin()` source comparison; no independent validation recorded here | Restricted: this simulated/planning combination is not enabled; equal sizes remain available | Corrected formula plus independent checks before enabling variable sizes |
| powertools: continuous cluster covariates, RsqB/RsqW | Recorded hand-calculated design effect in question 3 | Inputs interpreted as shares within their respective variance components | Documentation or formula changes; rerun the hand calculation and covariate cases |
| powertools: returned df, critical value and noncentrality | Source inspection; backend does not return these fields | Reporting limitation: no invented details are displayed | Backend starts returning details; compare each with the reported power |
| bfpwr: t-test Bayes factors at small N | Known difference 6; comparison with simulated t statistics | Normal approximation used and disclosed | Exact/t-based implementation or changed design-prior handling; repeat small-N comparisons |
| bfpwr: power with an informed prior at small N | Comparison with simulated t statistics and bfpwr's own `tbf01()` (bfpwr question 2) | Bypassed (21 November 2026): powerkit works out the chance exactly from `tbf01()` (`bayes-informed-t.R`, Departure 37) | A corrected `powertbf01()`; compare it with the exact calculation at n = 3 to 80 before using it |
| BayesRepDesign: the meaning of `level` in `porsTOST()` and `ssdTOST()` | BayesRepDesign question 1; closed-form TOST check in `test-replication-planning.R` | Called with `level = 2 * alpha`, so TOST is at alpha | Help or code changes in a new version; rerun the closed-form check |
| BayesRepDesign: `porsMeta()` with an estimate below zero and several standard errors | BayesRepDesign question 2; `porsMeta()`'s source, and a check in `test-replication-planning.R` that a ratio below 1 is planned like its inverse | Workaround: the planner calls `porsMeta()` one standard error at a time | A new version; recheck `porsMeta()` on a vector `sr` with `to < 0` against the same values one at a time |
| BayesRepDesign: `ssdMeta()` and the other `ssd*()` searches stop short | BayesRepDesign question 3; whole-total enumeration in `test-replication-planning.R` | Bypassed: the planner searches every whole total with the `pors*()` chances and no longer calls `ssd*()` | A new version; compare `ssdMeta()` with the enumeration for a one-sample original with z = 3.3 |
| pmvalsampsize: the anticipated calibration slope doesn't change the sample size | pmvalsampsize question 2 | Said on E77's form | A new version; compare criterion 2's size for slopes of 0.8 and 1.2 |
| kappaSize: two categories and three or more assume different models of agreement | kappaSize question 1; `test-backend-reliability.R` | Followed: the check run simulates the model of the function called | A new version; compare `PowerBinary()` and `Power3Cats()`'s chance that 3 raters all agree |
| pwrss: `power.z.mediation()`'s default R-squared of Y | pwrss 1.3.3: with `r.squared.outcome` left out, R-squared of Y is computed as (b^2 var(M) + c'^2 var(X)) / var(Y), leaving out 2 a b c' var(X), the part due to M and X being correlated; with a direct path the standard error of b is then a little off | powerkit passes R-squared of Y explicitly, b^2 + c'^2 + 2 a b c' for standardised paths (`backend-mediation-joint.R`; size in `test-backend-mediation-joint.R`) | Ask the authors whether the default is intended |
| presize: `prec_prop()` Clopper-Pearson upper limit | presize 0.3.11 sets `upr[x == 1] <- 1` where the convention is `x == n`, so p = 0.01 at n = 100 gives [0.000253, 1] instead of `binom.test()`'s [0.000253, 0.0545] | Workaround: the limits are worked out with that line corrected and width plans walk to the smallest whole n (`backend-precision.R`; `test-backend-precision.R`) | presize update; compare its limits at n p = 1 with `binom.test()` |
| presize: `prec_kappa()` plans a narrower confidence level than asked | presize 0.3.11: for a width, `prec_kappa()` calls kappaSize's `CIBinary()` to `CI5Cats()` with `alpha = alpha * 2`, so a 95% interval is planned as a 90% one (kappa 0.4, width 0.1, 30% in the second category, 2 raters: 1,089 subjects where `CIBinary(alpha = 0.05)` gives 1,547; simulated estimates at 1,089 give a 95% width of about 0.118). Its fixed-n path passes `alpha` undoubled, so the two directions disagree | Bypassed (29 November 2026): the kappa precision plan calls kappaSize's CI functions directly with alpha = 1 - the confidence level (`backend-precision.R`; `test-backend-precision.R`, `test-validation-precision.R`) | Ask the authors; compare `prec_kappa(kappa = 0.4, conf.width = 0.1, props = c(0.3, 0.7))` with `kappaSize::CIBinary(0.4, 0.35, 0.45, 0.3, alpha = 0.05)` |
| pwrss: `power.t.contrasts()` ignores `alpha` without covariates | pwrss 1.3.3: with `k.covariates = 0` the internal `power.t.contrast()` calls `power.t.test(ncp, df)` without `alpha`, so the power is at 0.05 whatever `alpha` is given (four groups of 5, means 1.5, 2, 3, 4, SD 2, weights -3, -1, 1, 3: 0.51 at alpha 0.01, where the noncentral t gives 0.25) | Bypassed (22 November 2026): powerkit passes the same noncentrality and df to `power.t.test()` with the alpha (`backend-pwrss.R`; `test-backend-formula-tests.R`) | A new version; compare `power.t.contrasts()` at alpha 0.01 with `stats::pt()` |
| pwrss: group 1 rounded up from `n.ratio` | pwrss 1.3.3: `power.z.twocors()` computes `ceiling(n2 * n.ratio)` even with `ceil.n = FALSE`, and `power.z.twoprops()` does so by default, so 27 / 21 * 21 (a hair above 27) is scored as 28 | Workaround: `ceil.n = FALSE` for the z test, and a ratio of `(n1 - 1e-9) / n2` for Fisher's z (`backend-pwr.R`, `backend-pwrss.R`; `test-backend-pwr.R`) | pwrss update; rerun 27 + 21 and 7 + 25 |
| pwrss: `power.z.twoprops()` at equal proportions | pwrss 1.3.3 refuses a difference within 1e-6 of the margin, where the power is alpha | Workaround: the proportions are passed 2e-6 apart (power within 1e-5 of alpha) | pwrss update; rerun with equal proportions and unequal groups |
| PUMP: `pump_power()` with effects of 0 or below | PUMP drops an outcome whose MDES is 0 or negative (`drop.zero.outcomes`) and then reports no complete power | Workaround: each outcome's test is turned to face its effect, with its correlations' signs reversed to match, and effects of 0 passed as 1e-8 (`joint-power.R`; `test-joint-power.R`) | PUMP accepts signed effects; compare with the sign-flipped call |
| pwrss: `power.exact.onecor()` one-sided at a correlation of exactly 0 | pwrss 1.3.3: `power.exact.onecor(rho = 0, n = 50, alternative = "one.sided")` stops with "object 'pwr' not found"; two-sided returns alpha | Workaround: the smallest positive number is passed in place of 0, where the power is alpha (`backend-pwr.R`) | pwrss update; rerun the call |
| pwrss: `joint.probs.2x2()`'s lowest correlation | pwrss 1.3.3 takes the lowest feasible phi as the larger of -sqrt(p1 p2 / (q1 q2)) and -sqrt(q1 q2 / (p2 p2)); the second should have p1 p2 below, since the share saying yes in both can fall to max(0, p1 + p2 - 1). With shares 0.1 and 0.9 it refuses any correlation below -0.333, where -1 is possible | Not bypassed: McNemar's screen passes the researcher's correlation to it (`mcnemar-marginal.R`), so only a negative correlation between two very different shares is refused when it needn't be; paired yes/no answers are rarely negatively related | Ask the authors; rerun `joint.probs.2x2(0.1, 0.9, rho = -0.5)` |
| metapower: random-effects heterogeneity power | `upstream/metapower-homogeneity.R`; independent simulated Q tests | Bypassed: Powerkit simulates Q with metafor instead of `homogen_power()` | Upstream correction; retain the three discrepant cases before considering a route change |
| metapower: correlation effect rounded on Fisher's z scale | Known difference 9; recorded rounded/unrounded comparison | `mpower()` convention retained and disclosed | Rounding changes or author clarification; rerun the same correlations |
| power4mome: models 58/59 population products | `test-path-product-moments.R`; full polynomial moments and independently generated/OLS checks in the validation journal | Workaround: explicit residual variances and `standardized = FALSE`; separate fitted model | Standardisation/product-update changes; recover the population and repeat scoped simulations before removing the workaround |
| power4mome: seeded product-term standardisation | Same-seed checks with different preceding RNG states | Workaround: explicitly seed before `power4test()` | RNG/seeding changes; compare repeated calls and core settings |
| longpower: `diggle.linear.power()` power for a given n | Question below; `test-backend-growth.R` compares the solved power with the package's own where that works | Bypassed: Powerkit solves the package's sample size for the power, so the same formula gives the power | Upstream correction; rerun the small- and large-group cases before calling the power directly |
| irtpwr: DIF preset with one differing parameter | Question below; `test-backend-irt.R` compares the corrected preset with the package's own where both run | Workaround: Powerkit passes the preset with its `res()` corrected (`drop = FALSE`) through `setup.hypothesis(type = <list>)` | Upstream correction; compare the package's preset with the corrected one for one and two differing parameters before removing the workaround |
| power4mome: X with three or more categories in mediation | Backend-support question; no independent supported implementation recorded | Unsupported, rather than approximated by a continuous X | A documented generator, effect coding and target test, followed by validation |
| manymome/power4mome: model 8 moderated-mediation index | Recorded refusal of `index_of_mome()` and conditional-effect comparison | Bypassed by offering the explicitly labelled difference of conditional indirect effects; it is a different target | Index implementation changes; compare estimands and retain both target-specific tests |
| power4mome: correlated binary X and W | Backend restriction and historical questions; no validated generator recorded | Unsupported where the generator requires zero covariance | A supported joint generator and independent checks at nonzero associations |
| power4mome: binary-X Monte Carlo interval calibration | `test-validation-modmed-binary.R`, independent OLS interval comparison; 20,000-study null check (5.38%, consistent with 5%; `validation-log.md`, 14 November 2026) | Active limitation, disclosed; not treated as validated merely because the simulation runs | Recommended fitting/interval settings or a package change; repeat null and alternative checks |
| power4mome: models 58/59 fitted residual covariance | Recorded failed standard errors with `M ~~ W` | Bypassed: fitted model supplied without the non-estimable covariance | Fitted-model construction changes; compare standard errors, failures and target decisions |
| Spower: directional one-/two-variance tests | `upstream/spower-var-test.R`, manual examples 26.3/15.3 | Direction passed explicitly; analytic variance routes avoid this default issue | Changes to `alternative`/`two.tailed`; rerun both directions, including effects opposite to the prediction |
| Spower: unequal groups in simulated two-variance tests | `gen_var.test()` unequal-length reproduction | Restricted for the simulation route; analytic unequal-allocation F-test route is separate | Generator fixed; compare generated counts and null/alternative rejection before enabling it |
| Spower: explicit `alternative = NULL` in variance experiments | Reproduction in the variance-test script | Avoided by Powerkit's explicit direction handling | Argument validation changes; rerun explicit NULL and both supported directions |
| Spower: one-sided correlation test with nonzero null rho | Source inspection quoted below; no independent numerical check recorded here | Not exposed: Powerkit does not offer that nonzero-null simulated correlation target | Such a target is added, or Spower's p-value code changes; validate the actual directional test |
| Spower 0.6.4: halved two-sided p-values with a zero null | Historical reproduction `upstream/spower-one-sided-tests.R`; retired Departure 4 | Upstream resolution recorded for 0.7; this historical fault is separate from the nonzero-null question above | Direction handling changes; retain null and opposite-direction regression checks on upgrade |
| semPower: simulated configural measurement-invariance comparison | `test-validation-sem-latent.R`; recorded internal dimension error | Analytic route unaffected; independent lavaan simulation used for the cross-check | Simulation output changes; repeat configural and saturated comparisons before changing the cross-check |
| TOSTER 0.8.6: `power_z_cor(alternative = "equivalence")` | Question below; `test-backend-toster.R`, "Departure 33" | Bypassed: powerkit plans `z_cor_test()` with `pwrss::power.z.test()` on Fisher's z (Departure 33) | Upstream correction; compare with powerkit's power at a nonzero expected correlation before using it again |
| TOSTER 0.8.6: `power_twoprop(alternative = "equivalence")` | Question below; `test-backend-toster.R`, "Departure 33" | Bypassed: powerkit plans `twoprop_test()` with `pwrss::power.z.twoprops()`, unpooled SE (Departure 33) | Upstream change to the exact two-sided TOST power; compare at unequal proportions |
| pmsampsize 1.1.3: continuous criterion 4 and survival criterion 3 | Question below; `test-backend-prediction-model.R`, "the precision of the mean or the risk is checked" | Disclosed: powerkit reports the package's n, checks the precision at it, and says on the result and in the methods text when it is not met (with the n that meets the continuous criterion) | Upstream correction; rerun the 8-parameter example (243 against 7,206) and a survival case that misses 0.05 |
| powerSurvEpi 0.1.5: `powerEpiCont.default()` two-sided power | Question below; `test-backend-survival.R`, "Departure 35" | Corrected: powerkit adds the other tail of the two-sided z test to the package's power (Departure 35) | A powerSurvEpi release that counts both tails, or documents one |
| PMCMRplus: list-form Jonckheere direction/continuity | `test-backend-trend.R`; list versus score/group calls | Bypassed: scores and group labels passed separately | New version or list-method fix; retain directional and two-sided comparisons |

On a dependency update, inspect the affected rows and run their named checks
before removing a workaround or widening a supported population. Record the
version and outcome here and in the validation journal. Do not mark a row
resolved from a green workflow whose relevant tests were skipped. Questions
may be prepared as reproducible upstream reports; this register does not
mean a report has been submitted or answered.

## InteractionPoweR

Questions about InteractionPoweR 0.2.4, from its source (opened 30 October 2026).

1. **`power_interaction_r2()`'s effect size and degrees of freedom.** It
   computes f^2 = (R2_full - R2_reduced) / (1 - R2_reduced) and lambda =
   f^2 (N - 3) on N - 3 denominator df. Cohen's f^2 for an R-squared
   increase divides by 1 - R2_full, G*Power uses lambda = f^2 N, and a model
   Y ~ X + W + XW leaves N - 4 df. The result is slightly less power than
   G*Power's for the same interaction (Known difference 7 in
   `docs/conventions.md`: 58.3% against 59.9% at N = 200). Are these
   choices intended (for example, to approximate the random-predictor
   case), and is N - 3 meant to be N - 4? powerkit uses the function as it
   is for the smallest detectable effect (Known difference 1) and states
   the difference.

## powertools

Questions about powertools 1.0.0, from its source (opened 28 October
2026).

1. **The factor 1.2 for yes/no outcomes.** `crt.parallel.bin()` and
   `multisite.bin()` multiply the variance of the log odds ratio by 1.2.
   The help pages do not say where this comes from. What is its source,
   and does it depend on the size of `sigma.u`? powerkit uses the
   functions as they are and says the method is an approximation.
2. **Varying group sizes for a yes/no outcome.** In `re.clustsize.bin()`,
   the denominator uses `lamc^2 * (1 - lamt)`, where the matching
   numerator term and the continuous-outcome version suggest
   `(1 - lamc)`. If this is a typo, the adjustment is wrong whenever
   group sizes vary. Until this is answered, powerkit offers yes/no
   outcomes for groups of the same size only (`cluster_size_sd` 0).
3. **What `RsqB` and `RsqW` are shares of.** `crt.parallel.cont()`'s help
   page describes `RsqB` and `RsqW` as the "proportion of total variance
   explained" by cluster-level and individual-level covariates. Its
   design effect, 1 + (m (1 - RsqB) - 1) ICC - m RsqW (1 - 2 ICC) /
   (m - 1), multiplies `RsqB` by the ICC, which is what a share of the
   between-cluster variance (not of the total) would need; worked by hand,
   reading `RsqB` and `RsqW` as shares of the between- and within-cluster
   variance gives the expected design effect (for m = 20, ICC 0.05 and
   RsqW 0.5, 1.476 against 1.475). Is that the intended reading? powerkit
   asks for them that way.
4. **Returning the test's details.** `crt.parallel.cont()`,
   `multisite.cont()` and the other functions powerkit calls compute the
   test's degrees of freedom, critical value and noncentrality (for
   example `df <- J - 2 - ncov`, `ncp <- d/sqrt(detot/N/RE)` and
   `crit <- stats::qt(1 - alpha, df)` in `crt.parallel.cont()`), but
   return only power and the inputs. Could they be returned, as pwrss
   does? Researchers checking a result against another tool ask for them,
   and powerkit shows them only where a package reports them.
5. **The degrees of freedom in `irgtt.cont()`.** Its df are (Ue² (J + 1)
   / (J − 1) + Uc² (n + 1) / (n − 1)) / (Ue² (J + 1) / (J − 1)² + Uc²
   (n + 1) / (n − 1)²), a weighted average of J − 1 and n − 1. The
   Welch-Satterthwaite df for the same two variances, (Uc + Ue)² /
   (Uc² / (n − 1) + Ue² / (J − 1)), are about twice as many (21.8
   against 11.2 at 10 groups of 8 and 80 individuals, ICC 0.1), and
   trials simulated and analysed by Welch's test agree with them (power
   .546 against irgtt.cont()'s .512 and Satterthwaite's .548). What is
   the source of the formula? Until this is answered, powerkit uses
   Satterthwaite's df (`docs/conventions.md`, Departure 38).

## bfpwr

Questions about bfpwr 0.1.6, from its source (opened 28 October 2026).

1. **The normal approximation for t-test Bayes factors.** `ptbf01()`
   finds the critical effect estimates with `tbf01()` and then takes their
   probability from a normal distribution with SD sqrt(1 / effective n +
   `dpsd`^2), so the t statistic's degrees of freedom don't enter. Against
   Bayes factors computed on simulated t statistics this gives slightly
   lower power at small samples (Known difference 6 in
   `docs/conventions.md`). Is an exact version (the noncentral t, or a
   t-based design prior) planned, or is the approximation the intended
   method? powerkit uses the function as it is and states the difference.
2. **Power with an informed prior at small samples.** With `plocation`
   away from 0 (for example `plocation = 0.3, pscale = 0.15, pdf = 1`,
   one-sample, two-sided, design prior N(0.4, 0.1)), `powertbf01()` gives
   power 1 at n = 3 and 5 and 0 at n = 10, where Bayes factors computed
   with bfpwr's own `tbf01()` on simulated t statistics give about 0, 0.7%
   and 5%; from about n = 30 the two agree (36.5% against 38%, 78.1%
   against 77.7% at n = 80). `tbf01()` itself matches a numerical
   integration of the t likelihood over the t prior to every digit shown,
   so the difference is in the power calculation: at small n the
   threshold can't be reached on one side (an informed prior's Bayes
   factor is not symmetric in t), and the critical values seem to be
   taken as if it could. Found 5 November 2026; powerkit now offers
   informed priors with its own exact calculation around `tbf01()`
   (Departure 37, 21 November 2026).

## BayesRepDesign

Questions about BayesRepDesign 0.42, from its help and source (opened 8
November 2026).

1. **The level of `porsTOST()` and `ssdTOST()`.** The help calls `level`
   the "Significance level for the TOST p-value", but the code uses
   `qnorm(1 - level / 2)`, so `level = 0.05` gives two one-sided tests at
   0.025 each (a 95% interval inside the margins), not the usual TOST at
   0.05 (a 90% interval). `ssdEqu()` documents its `level` as "1 -
   confidence level", which matches the same code. powerkit passes
   `level = 2 * alpha` to both, and `test-replication-planning.R` checks the
   TOST sample size against the closed form for two one-sided tests at
   alpha. Is the help or the code the intended meaning?

2. **`porsMeta()` with an estimate below zero.** In the branch for
   `sign(dprior$to) < 0`, the upper limit is computed from `sr`, the whole
   vector of standard errors, where the other branch uses `sr1`, the
   element in hand. A vector `sr` then fails ("intervals must be
   disjoint") or gives chances for the wrong standard error; one standard
   error at a time is correct. powerkit calls `porsMeta()` one standard
   error at a time. Should `sr` there be `sr1`?
3. **`ssdMeta()` stops on a chance that rises steadily.** For a
   one-sample original with estimate 0.33 and standard error 0.1 (z = 3.3),
   `porsMeta(level = 0.025^2)` with the conditional design prior rises
   past 0.8 at a replication of 14 and stays above it, but
   `ssdMeta(level = 0.025^2, power = 0.8)` warns "Numerical problems, try
   adjusting searchInt", with the default and with
   `searchInt = c(1e-6, 10)`. The `ssd*()` searches also assume one
   crossing, while `porsMeta()`'s chance can fall and rise again (met at
   3 to 9, missed at 10 to 84, met from 85, for z = 3.4 with the
   empirical Bayes prior and tau = 0.1), and their root's tolerance can
   put the size a few people above the smallest that meets the power
   (26,086 against 26,072 for `ssdBFr()` in one case). powerkit now
   searches whole totals with the `pors*()` chances. `porsBFs()` also
   stops with an error (in `successRegion()`) for very small
   replications, 4 to 35 people for a correlation of 0.31 with standard
   error 0.11, where the sceptical Bayes factor has no success region;
   powerkit counts such a size as not meeting the goal. Would the package
   accept a search over integer sample sizes, a warning when the chance
   is not monotone, and a chance of 0 where there is no success region?

## metapower

Questions about metapower 0.2.2, from its source (opened 31 October
2026); reproducible example in `docs/upstream/metapower-homogeneity.R`.

1. **Power for the test of heterogeneity.** `homogen_power()`'s
   random-effects power disagrees with simulated Q tests in both
   directions (58.2% against 48.5%, 19.6% against 25.8%, 27.5% against
   31.3%). In `compute_homogen_power()` the variance of Q uses one study's
   weight where the line before it sums over the studies, and its second
   term is always 0. powerkit doesn't use `homogen_power()`: since 1
   November 2026 it simulates the Q test with metafor instead.
2. **Fisher's z rounded to two decimals.** `mpower()` with `es_type = "r"`
   rounds z before computing power, which moves power by up to about 1.3
   points (Known difference 9 in `docs/conventions.md`). Is the rounding
   intended? powerkit uses `mpower()` as it is and states the difference.

## power4mome

**OLS/bootstrap route (10 November 2026; not sent).** Powerkit now offers
`fit_model_args = list(fit_function = "lm")`, `ci_type = "boot"` and the
CI-excludes-zero rule for displayed mediation models. Same-data equation
fits and intervals agree in nine example families. Some conditional-model
checks emit manymome warnings about an additional `X:W` moderator set to
zero; the explicitly checked estimates/intervals still match the separate
OLS reference. Ask whether this is expected path-discovery behaviour and
which fitted-model syntax avoids ambiguous warnings. A direct PROCESS
software comparison remains required. The selected null chunk is now
archived: 2,000 studies and 1,000 resamples at N=250 gave .0495 for simple
mediation and .0585 for the balanced-binary-X model-7 index. Both passed
the unchanged [.04,.06] rule; this does not validate the 5,000-resample
default, every null/model or the separate ML/Monte-Carlo route. Ask about
recommended resample counts and endpoint conventions before claiming
PROCESS equivalence; no author endorsement or blanket compatibility is claimed.
[Scope and checklist](process-style-planning.md).

**Population standardisation with a mediator in a later product (0.2.1).**
`psi_std_monte_carlo()` calls `update_p_terms()` before replacing the
mediator's error values with its generated values. In models 58 and 59,
the following outcome equation can therefore use an outdated MW during
standardisation. Powerkit now supplies residual variances from the full
product moments and uses `standardized = FALSE` for these models, with a
separate fitted model. The actual generator updates products after each
equation. See Departure 19 and `test-path-product-moments.R`. Recheck this
workaround when updating power4mome; no upstream resolution is assumed.

1. **Reproducibility with a product term.** For a model with a product
   term (for example `m ~ x + w + x:w`), the population standardisation
   (`psi_std_monte_carlo()`, with `n_std` draws) appears to use the
   random-number state from before `iseed` is applied. Two calls with the
   same `iseed` can then give slightly different results, depending on
   what ran before them in the session. powerkit calls `set.seed()` with
   the same seed just before each `power4test()` call. Is there an
   intended way to get reproducible results?
2. **Multi-category X.** Does power4mome support an X with three or more
   groups in mediation and moderated mediation? If so, how should it be
   specified (`model`, `pop_es` and `x_fun`), and which test function
   applies?
3. **The index of moderated mediation for PROCESS model 8.** In model 8,
   W moderates X -> M and the direct path X -> Y; the indirect effect
   (a1 + a3 W) b is linear in W, so its index a3 b is defined, as for
   model 7. `manymome::index_of_mome()` (0.3.7), which
   `test_index_of_mome()` calls, refuses it ("The index cannot be computed
   when there are more than one moderators"), for a lavaan fit and for
   `lm2list()` alike, while `cond_indirect_effects()` on the same fit
   gives the right formula, (b.M~X + b.X:W W) b.Y~M. Is the refusal
   intended when X:W also appears in Y's equation? powerkit offers model 8
   (E38) by testing the difference between the conditional indirect
   effects at two values of W instead (`cond_indirect_diff()`).
4. Two earlier questions are in `docs/decisions.md` (15 October 2026,
   "Published values: InteractionPoweR notes"): whether a binary X can be
   correlated with W, and whether the Monte Carlo CI test has been checked
   with a binary X.
5. **A residual covariance that can't be estimated, with W on the M -> Y
   link.** For a model with M ~ X + W + X:W and Y ~ ... + M:W (PROCESS
   model 58 or 59), power4test()'s fitted model adds `M ~~ W`, a residual
   covariance of M with one of its own predictors, which lavaan cannot
   estimate ("Could not compute standard errors"), so every test fails.
   powerkit gives the fitted model through `fit_model_args`, without that
   line (1 November 2026). Is `M ~~ W` added on purpose for some models?
6. **The Monte Carlo interval's Type I error with a yes/no X.** In PROCESS
   model 7 with X drawn by `rbinary_rs()` (p = 0.5), W continuous, n = 250
   and no moderation (X:W -> M = 0, M -> Y = 0.35), `test_index_of_mome()`
   rejected in 7.5% of 1,000 and 6.3% of 2,000 simulated studies (about
   6.7% together), against 4.9% and 5.8% (about 5.3%) for an interval
   computed separately from OLS fits of the same model
   (`test-validation-modmed-binary.R`). Is a slightly liberal test
   expected here, for example from the normal-theory standard errors of
   the lavaan fit when X is binary, and is there a recommended setting?
   Update, 14 November 2026: in 20,000 studies drawn by power4mome's own
   generator and tested by the same lavaan Monte Carlo interval, the
   rejection rate was 5.38% (MCSE .16%; 99.9% interval 4.87% to 5.92%).
   That is inside a 99.9% interval around 5% but about 2.4 MCSEs above it, so a slight excess is likely. The OLS t-test gave 4.87% and the OLS
   Monte Carlo interval 5.17% on the same studies. The nightly 7.5%
   comes from its fixed seed: a 1,000-study rate above the test's .0707
   limit has about a 1.2% chance at a true rate of 5.38%, and the same
   seed draws the same studies every night (`validation-log.md`,
   14 November 2026). Not to be sent: no package fault is shown.
7. **Time spent formatting labels in manymome's Monte Carlo intervals.**
   With power4mome 0.2.1 and manymome, testing one simulated study for
   PROCESS model 7 (n = 300, 1,000 Monte Carlo draws) took about 1.6
   seconds, 93% of it in `manymome::index_of_mome()`, and most of that in
   `mapply()`, `paste0()` and `formatC()` building labels for each draw
   (R's profiler, 13 November 2026); fitting the model took about 0.05
   seconds. Computing the same statistic from the same draws (each path's
   coefficient at the moderator's value, multiplied along the path) and
   the same `boot::boot.ci(type = "perc")` interval gives identical
   results 3 to 7 times faster, so a required-N search goes from hours to
   minutes. powerkit does this for Monte Carlo intervals of lavaan fits
   (`engine/R/fast-mediation-test.R`). Could manymome skip the per-draw
   labels when only the interval is needed, so every power4mome user
   benefits?

## Spower

1. **`p_var.test()`: one-sided tests, unequal groups, and
   `alternative = NULL`.** Three points about the variance tests, found
   while reproducing the G*Power 3.1 manual's examples 26.3 and 15.3.
   Reproducible example: `docs/upstream/spower-var-test.R`.
   1. `two.tailed = FALSE` becomes `alternative <- "greater"` whichever way
      the variances point. The manual's example 26.3 tests whether a
      variance is *lower* than the fixed value, so "greater" has no power,
      and the version of that example in Spower's own vignette
      (`vignettes/gpower_examples.Rmd`) cannot reach the manual's N = 81.
      powerkit always passes `alternative` and is unaffected.
   2. `gen_var.test()` fails for unequal groups: `sapply()` over groups of
      different sizes returns a list, so the data frame is built from
      columns of different lengths ("arguments imply differing number of
      rows"). `unlist(Map(...))` would fix it. Until then the allocation
      ratio in example 15.3 (N = 443, 148 and 295) can't be simulated, and
      powerkit refuses unequal allocation for its simulated two-variance test
      (`docs/conventions.md`, variance tests).
   3. Passing `alternative = NULL` explicitly, which is `p_var.test()`'s own
      default, stops `Spower()` with "Exactly *one* argument must be set to
      'NA'", so a caller that always supplies the argument has to drop it
      when it is NULL.
2. **`p_r()`: one-sided tests when `rho` isn't 0.** In Spower 0.7, when
   `rho != 0` the p-value is replaced with the Fisher's z test against
   `rho`:

   ```r
   out$p.value <- pnorm(abs(t), lower.tail=FALSE)*2
   ```

   (`R/p_r.R`, line 75). This appears to be two-sided whatever
   `two.tailed` or `alternative` says, so `p_r(50, .5, rho = .3,
   two.tailed = FALSE)` would give the two-sided p-value. With `rho = 0`
   the p-value comes from `cor.test()` and follows `alternative`. A
   possible fix is `pnorm(t, lower.tail = FALSE)` for "greater" and
   `pnorm(t)` for "less". powerkit doesn't use a non-zero null
   correlation, so nothing in powerkit is affected today. Recorded in
   `docs/decisions.md` (17 October 2026, "Spower: one-sided tests against
   a non-zero null correlation") and `docs/coverage-roadmap.md` (flags).

## semPower

1. **Simulated power for a multigroup comparison with the configural
   model.** `semPower.powerMI(type = "post-hoc", comparison =
   "configural", nullEffect = "metric", ..., simulatedPower = TRUE)`
   (semPower 2.2.0) stops with "length of 'dimnames' [2] not equal to
   array extent" in its internal `simulate()`, where the column names for
   the fitted H0 and difference statistics are set (`c("fmin", "chisq",
   "df", "p", paste0("fminGroup", seq(length(N))))`), whether `N` is a
   list or a vector. The same call with `comparison = "saturated"` runs.
   powerkit's analytic route is unaffected; the validation cross-check for
   measurement invariance simulates the same chi-square difference test
   with lavaan directly instead (`test-validation-sem-latent.R`).

## PMCMRplus

Questions about PMCMRplus 1.9.12, from its source (opened 1 November
2026).

1. **`jonckheereTest()` given a list of groups ignores `alternative`.**
   With `x` a list, the default method reads the direction from
   `x$alternative` (an element of the list) rather than from its
   `alternative` argument, so `jonckheereTest(groups, alternative =
   "greater")` returns the two-sided p-value; `continuity` is read the same
   way. Given the scores and their groups (`jonckheereTest(x, g,
   alternative = )`), the argument is used. powerkit's experiment
   (`p_jonckheere()`) passes the scores and groups, and a test checks that
   the list form is still two-sided (`test-backend-trend.R`). Is reading
   these from the list intended?

## longpower

Questions about longpower 1.0.27, from running it (5 November 2026).

1. **`diggle.linear.power()` given `n` returns a wrong power, or fails.**
   With `n` given and `power = NULL`, the function finds the power by root
   finding; for small groups it stops with "no sign change found in 1000
   iterations" (n = 2, 4 and 10 per group with times 0 to 3, random
   intercept SD 6, slope SD 2, correlation -0.2, residual SD 4, delta 1),
   and for large ones it returns about 0 (5.6e-17 at n = 2,000 per group,
   where the power is about 1). With `power` given it returns the sample
   size by the formula itself, correctly. powerkit's adapter
   (`backend-longpower.R`, `growth_power()`) finds the power as the one
   whose required group size is the n asked about, and
   `test-backend-growth.R` checks that it equals the package's own power
   where that works (n = 100 per group). Is the root-finding's interval or
   tolerance the cause?

## irtpwr

Questions about irtpwr 1.0.3, from running it (5 November 2026).

1. **The `"DIF2PL"` preset stops when only one parameter differs.** With
   one item whose difficulty differs between the groups (one row in the
   hypothesis matrix), `setup.hypothesis(type = "DIF2PL", altpars = ...)`
   itself stops, before `irtpwr()` is reached, with "'x' must be an array
   of at least two dimensions" (4 items, the first 0.4 harder; rerun with
   irtpwr 1.0.3 on 13 November 2026): the preset's `res()`
   computes `colSums(Amat[, 1:(2 * n.items)])`, and with one row the
   subset drops to a vector, so `colSums()` fails. With two or more
   differing parameters it runs. A single item with uniform DIF is the
   most common planning case. powerkit's adapter (`backend-irtpwr.R`,
   `irt_preset()`) passes the preset with `drop = FALSE` added, and
   `test-backend-irt.R` checks that it gives the package's own power
   where both run (two differing parameters). Is `drop = FALSE` the
   intended fix?
2. **Which parameters the DIF preset tests.** The preset's hypothesis
   names the parameters that differ in the population given, so a change
   in difficulty alone is tested with 1 df. mirt's `DIF()` help calls the
   test of both parameters (`which.par = c('a1', 'd')`) the omnibus test,
   with tests of one parameter as follow-ups. powerkit tests both of each
   DIF item's parameters by default and offers the preset's choice
   (docs/conventions.md). Would an argument naming the parameters to test
   suit the package?

## PITS

Questions about PITS 0.1.0, from running it (6 November 2026).

1. **The test rejects too often when there is no effect, in short
   series.** `calculate_power()` fits `nlme::gls()` with AR(1) errors by
   maximum likelihood (`fit_its_model()`) and counts p < alpha. With no
   intervention effect (`level_change = 0`, `slope_change = 0`, baseline
   10, sigma 2, 1,000 simulations, alpha .05), the share of significant
   results was 15.5% for the level change and 18.2% for the slope change
   with 12 points before and 12 after and rho 0.4; 11.5% and 12.6% with
   24 and 24; 6.1% and 8.5% with 48 and 48; and 8.4% and 9.0% with 24 and
   24 and rho 0. Its power for short series therefore includes false
   positives. Fitting the same model by REML (nlme's default) gave 9.3%
   and 11.1% (12 and 12, rho 0.4), 6.3% and 7.4% (24 and 24) and 6.0% and
   5.9% (24 and 24, rho 0). Would REML, or a small-sample correction to the
   test's degrees of freedom, suit the package, or a note on the Type I
   error at the planned length?


## kappaSize

Questions about kappaSize 1.2, from its source (21 November 2026).

1. **Two categories and three or more use different models of
   agreement.** `PowerBinary()`'s cell probabilities come from a mixture:
   with probability kappa every rater gives the same category, and
   otherwise each rates independently (for 3 raters, all give the
   category with share p with probability kappa p + (1 - kappa) p^3).
   `Power3Cats()` to `Power5Cats()` use a Dirichlet-multinomial with
   intraclass correlation kappa (the same chance is
   p (p + theta)(p + 2 theta) / ((1 + theta)(1 + 2 theta)), theta =
   kappa / (1 - kappa)). Both give any two raters a kappa of kappa, and
   they agree for 2 raters, but for 3 to 6 raters they differ: 0.0656
   against 0.0501 for p = 0.2 and kappa = 0.3 with 3 raters, and 0.0600
   against 0.0171 with 6. Is the difference intended (a published
   source for each), or should the two use one model? powerkit's check
   run simulates whichever model the function it calls assumes
   (`reliability_kappa_ratings()`).

## pmvalsampsize

Questions about pmvalsampsize 0.1.0, from reading its source (15 November
2026).

1. **Criterion 1's standard error is found on a grid.** The binary
   criterion for the O/E ratio steps the standard error of log(O/E) up
   by `oeseincrement` (default 0.0001) until the interval's width reaches
   the target, then takes n = (1 - phi) / (phi SE^2). The step overshoots
   the exact SE, so n is a little below the closed form: 1,538 against
   1,542 (1,541.75 rounded up) at phi = 0.2 and a width of 0.2, so the
   interval is very slightly wider than the target. Would solving for the
   SE exactly (it has the closed form asinh(width / (2 O/E)) / 1.96) suit
   the package? powerkit passes the default and reports pmvalsampsize's
   answer; its validation checks this criterion to within 1%
   (engine/tests/testthat/test-validation-prediction-model.R).
2. **The anticipated calibration slope doesn't change the sample size.**
   `cslope` is shown in criterion 2's row of the results table, but the
   criterion's sample size is the same for any value (4,692 for slopes of
   0.8, 1 and 1.2, with prevalence 0.2, C statistic 0.75, a normal linear
   predictor with mean -1.4 and SD 0.8 and widths of 0.2, checked on
   21 November 2026): the slope's precision is worked out with the
   model's predictions calibrated (intercept 0, slope 1). Is that the
   intended criterion, or should a miscalibrated model's slope enter the
   simulation? powerkit says on the form that the value doesn't change
   the sample size.

## TOSTER

Questions about TOSTER 0.8.6, from reading its source (20 November 2026).

1. **`power_z_cor(alternative = "equivalence")` never uses `rho`.** The
   internal `pow_corr_tost()` computes the power from the Fisher-z bounds
   and the SE alone, so the answer is the power when the true correlation
   is 0: for `rho = 0.1`, `null = 0.2` and `n = 500` it gives 0.996, the
   same as for `rho = 0`, where the two one-sided z tests `z_cor_test()`
   runs have power 0.738. Would the package use atanh(rho) as the
   statistic's mean?
2. **`power_twoprop(alternative = "equivalence")` applies the nearer
   bound's distance to both sides.** `pow_prop_tost()` takes
   2 Φ((bound − |p1 − p2|) / SE − z) − 1, a conservative approximation; the
   power of `twoprop_test()`'s two one-sided Wald tests is
   Φ((bound − d) / SE − z) + Φ((bound + d) / SE − z) − 1. For 0.5 and
   0.55, bound 0.1, 500 per group, it gives 0 where the test's power is
   0.475 (checked by simulation). Would the exact form suit the package?

powerkit plans both tests with pwrss instead (docs/conventions.md,
Departure 33).

## pmsampsize

Questions about pmsampsize 1.1.3, from reading its source (20 November
2026).

1. **Continuous outcomes, criterion 4: the search uses the wrong
   quantile.** `pmsampsize_cont()` checks the interval for the mean at
   the largest of criteria 1 to 3 with `-qt(0.025, df)`, but its search
   beyond uses `qt(0.025, df)`, which is negative, so the "upper" limit
   falls below the mean and the loop stops at the next n. For 8
   parameters, R-squared 0.25, mean 1, SD 5 and the default margin 1.1 it
   returns 243 (with an upper limit of 0.45 reported for a mean of 1);
   the margin needs 7,206. Would `-qt(0.025, df)` in the loop be right?
2. **Time-to-event outcomes, criterion 3 is reported but not required.**
   `pmsampsize_surv()` computes the interval for the risk at the time
   point at max(n1, n2) and reports it, but no n is chosen to bring it
   within 0.05. Is that intended? Riley et al. present it as a criterion.

powerkit reports the package's sample size, checks both precisions at it
and says on the result when one is not met
(`engine/R/backend-prediction-model.R`, `prediction_precision()`).

## powerSurvEpi

Questions about powerSurvEpi 0.1.5, from reading its source (20 November
2026).

1. **`powerEpiCont.default()` counts one tail of a two-sided test.** It
   takes `alpha` as two-sided (`qnorm(1 - alpha/2)`) but returns
   `pnorm(sqrt(part2) - ua2)`, the tail in the effect's direction only.
   At a hazard ratio of 1 it gives alpha / 2 (0.025 at alpha 0.05), and
   for small effects it understates power: a hazard ratio of 1.05, 100
   people, 30% events and no other covariates gives 0.045 where the
   two-sided z test's power is 0.058. For large effects the difference
   vanishes (0.6029 against 0.6029 at a hazard ratio of 1.5). Would the
   package add `pnorm(-sqrt(part2) - ua2)`, or say in its help that the
   power is one tail's?

powerkit adds the other tail (docs/conventions.md, Departure 35).

## Superpower: corrected mixed-design approximation

**Open investigation; no contact or author endorsement recorded.**
[Reproduction](upstream/superpower-gg.R), [summary](validation/2026-11-10-gg-investigation.json)
and the 10 November validation-log entry describe Superpower 0.2.4.1,
a two-group by three-occasion interaction at N=40, unequal cell SDs and
non-spherical within-person covariance. ANOVA_exact(correction="GG")
gives .231305; independently generated studies analysed by the same GG
procedure give .21805 in 20,000 (MCSE .00292). Reference p-values match
afex on identical data. Fixing the population epsilon gives .21960, so
estimating epsilon alone does not explain the gap.

Update, 14 November 2026: the gap is the approximation itself.
`ANOVA_exact()` multiplies the noncentrality and both degrees of freedom by
epsilon. Across fifteen designs ([grid](upstream/superpower-gg-grid.R)),
that calculation minus the corrected test's simulated power ranged from
-3.2 to +3.3 points. Its sign depends on the sample size and on how the
effect lines up with the covariance. powerkit now simulates such tests by
default (`conventions.md`, Departure 28). The questions below stay open
for Superpower's documentation: whether the help should call the
corrected result an approximation.

1. For this covariance/SD configuration and finite N, what assumptions
   justify the exact-data noncentral-F power calculation? Is the result
   intended as an approximation to the fitted GG test?
2. Does unequal covariance across the groups, the noncentrality convention,
   or another finite-sample approximation account for the residual gap?
   Is there a recommended restriction or planning route for this case?

Before sending, reproduce against the current public package separately
and search existing issues. Do not change the original expected values to
obtain agreement. Package documentation calls this an exact **dataset**
([reference](https://aaroncaldwell.us/Superpower/reference/ANOVA_exact.html));
that name alone does not establish exact rejection power for every covariance.
