* Engine: moderation with a yes/no X or W (`regression_interaction`,
  `two_way`) can be given by the interaction's R-squared change
  (`population > metric = "r2_change"`), which was refused before. The
  fixed-model F test of the product term (pwrss's `power.f.regression()`,
  Known difference 7) treats the predictors as given, so its power
  depends on the R-squared values and N only: a yes/no X gives the same
  power as a score for the same R-squared change. Reliabilities still need
  the correlations (`test-interaction-r2-binary.R`).
* App: the moderation screen with a yes/no variable asks how the
  interaction's size is given, with nothing chosen: the R-squared it adds
  (with the main effects' R-squared), or the correlations. An analysis
  saved earlier opens on the correlations (`test-moderation-r2-binary.R`).
