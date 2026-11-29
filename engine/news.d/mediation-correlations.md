* Engine: simple, parallel and serial mediation (`process_4`, `process_6`)
  can take a correlation table of X, the mediators and Y
  (`population > correlations`, keyed 'A<->B') in place of standardised
  paths, as papers report them. `validate_spec()` works out the paths, each
  variable's standardised regression coefficients on those before it in
  the model, with psych's `lmCor()`, and for parallel mediators the
  residual correlations, their partial correlations given X, with
  `partial.r()`. A table that is incomplete or can't hold in one set of
  people is refused in plain words. The result's new
  `paths_from_correlations` records the paths, psych is cited for them,
  and `implied_effect_size()` returns them with the indirect effects
  (`mediation-correlations.R`, `test-mediation-correlations.R`).
* App: the simple, parallel and serial mediation screens ask how the
  effects are given, with nothing chosen: standardised paths, or a table
  of correlations between X, the mediators and Y (not for the smallest
  detectable effect). The input screen, the result and the write-up show
  the paths worked out. An analysis saved earlier opens on the paths
  (`test-mediation-table.R`).
