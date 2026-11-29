* Engine: the log-rank test (`survival`, `log_rank`) can be given by group
  1's proportion with the event and the hazard ratio of group 2 against
  group 1 (`population > from_hazard_ratio`), as trials report it.
  `validate_spec()` works out group 2's proportion under proportional
  hazards, 1 - (1 - p1)^HR (Machin, Campbell, Tan and Tan, 2009, Equation
  8.4, added to refs.bib; the relation Hmisc's `cpower()` itself assumes),
  checked against their Example 8.2. The result's new
  `hazard_ratio_conversion` records it, the citations cite the book, the
  exported script says how group 2's proportion was found, and
  `implied_effect_size()` returns it (`survival-hazard-ratio.R`,
  `test-log-rank-hazard-ratio.R`).
* App: the two-group survival screen asks how the difference between the
  groups is given, with nothing chosen: each group's proportion with the
  event, or group 1's proportion and the hazard ratio (not for the
  smallest detectable effect). The result and the write-up show group 2's
  proportion. An analysis saved earlier opens on the two proportions
  (`test-survival-hazard-ratio.R`).
