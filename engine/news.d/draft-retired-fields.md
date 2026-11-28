* App: an unfinished draft of a mediation screen that offers only two
  mediators, saved before the screen stopped asking for the number of
  mediators, opened with "This draft cannot be reopened". `restore_draft()`
  now drops an answer to a question listed in `retired_draft_fields` that
  the screen no longer asks; any other unknown answer still refuses the
  draft (`drafts.R`, `test-drafts.R`).
