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
