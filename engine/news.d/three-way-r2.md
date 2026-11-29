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
