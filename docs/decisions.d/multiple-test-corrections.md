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
