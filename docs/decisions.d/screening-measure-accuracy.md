## 2026-11-29 · A screening measure's accuracy: precision first, and both AUC methods

The first part of diagnostic accuracy (`next.md` item 13 (b); roadmap B63)
is a card of its own, "Check how well a measure picks out people with a
condition" (E79), reached from the aim question. It plans for the width
of confidence intervals, not for power: a validation study of a
questionnaire against a clinical interview usually reports its
sensitivity, specificity and AUC with intervals, rather than testing them
against a set value. Tests of a sensitivity against a set value, and
comparisons of two measures in different or the same people (Machin,
Campbell, Tan and Tan, 2009, Equations 13.15 to 13.18), follow in a
second pull request; the one- and two-proportion and McNemar's tests the
engine already has reproduce the book's examples on the people with the
condition (the exact one-proportion test gives 73 with the condition, the
book's exact 133 in all at a prevalence of 0.55).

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
