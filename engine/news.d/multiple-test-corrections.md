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
* refs.bib: Benjamini and Hochberg (1995), for what the false discovery
  rate controls.
