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
