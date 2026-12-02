## Prepare plots and tables for report

## Before: model.RData (model/), rb_advice.csv (output/)
## After: r_b.png, rb_advice.csv, advice_rb.docx, advice_rb.md (report/)

library(TAF)
library(cat3advice)
library(officer)
library(flextable)

source("utilities.R")



mkdir("report")

load("model/model_rb.RData")

### ----------------------------------------------------------------------
### Diagnostic plots
### ----------------------------------------------------------------------

taf.png("r_b_rb")
print(plot(r, b))
dev.off()

### ----------------------------------------------------------------------
### Advice table
### ----------------------------------------------------------------------

rb_advice_table <- read.taf("output/rb_advice_table.csv")
write.taf(rb_advice_table, dir = "report")

### ----------------------------------------------------------------------
### Reports: Word document, and Markdown rendered on GitHub
### ----------------------------------------------------------------------

### stock and section are set in config.R
data_figures <- c("Catch time series" = "data/catch.png")
figures <- c(
  "Biomass index trend (r) and biomass safeguard (b)" = "report/r_b_rb.png"
)

write.report.docx("report/advice_rb.docx", stock, section, "rb",
                  rb_advice_table, figures, data_figures)
write.report.md("report/advice_rb.md", stock, section, "rb",
                rb_advice_table, figures, data_figures)
