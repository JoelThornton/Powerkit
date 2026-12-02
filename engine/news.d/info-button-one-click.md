* App: a field's input guide (example, where to look, if unknown) is now a
  plain block inside the field's info panel, not a second closed
  `<details>` fold within it; with explanations on, the info button had
  opened only that closed fold. `test-forms.R` checks that no input
  screen's info panel holds a fold.
* App: a names box lays out one row per factor with its levels, and one
  row for the names of single variables (`names_rows_ui()`), in place of
  a two-column grid that the fields filled in turn.
* App: the input screen's sources and alternatives panel
  (`scenario_library_ui()`) is split into "Where a number comes from" and
  "Compare other plausible values", with plain labels for how a value is
  known, notes and saved sets listed as they are added, and plainer
  messages. The stored record is unchanged.
