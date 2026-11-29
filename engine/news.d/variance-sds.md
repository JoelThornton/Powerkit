* Engine: the variance tests (`one_variance`, `two_variances`,
  `paired_variances`) take the SDs as researchers know them
  (`population > from_sds`: `sd` and `sd0`, or `sd1` and `sd2`).
  `validate_spec()` squares them into the variance fields the backends
  read, so every tool that reads the spec agrees; `implied_effect_size()`
  returns the variances and their ratio, and the exported scripts name the
  SDs they square (`variance-sds.R`, `test-variance-sds.R`).
* App: the one-variance, two-variance and paired-variance screens ask for
  SDs instead of variances, and the result and write-up show the
  variances they give. An analysis saved earlier opens with its variances
  as SDs (`test-variance-sds.R`).
