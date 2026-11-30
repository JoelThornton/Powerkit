* `export_citations()` no longer shows a "[Placeholder: ...]" note to the
  maintainer where refs.bib has no method paper or powerkit paper: the
  text export tells the researcher to cite the package (or, for a formula
  powerkit computes with base R, that the R script names its source), and
  the BibTeX export keeps the missing key in a comment.
* Exported scripts for formulas powerkit computes with base R's
  distributions credit the formula's source beside R, rather than saying
  base R did the calculation.
