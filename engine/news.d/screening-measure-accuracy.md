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
