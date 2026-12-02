## Prepare plots and tables for report

## Before: model.RData (model/), rfb_advice.csv (output/)
## After: r_b.png, f.png, lmean.png, rfb_advice.csv,
##        advice_rfb.docx, advice_rfb.md (report/)

library(TAF)
library(cat3advice)
library(officer)
library(flextable)

source("utilities.R")



mkdir("report")

load("model/model_rfb.RData")

### ----------------------------------------------------------------------
### Diagnostic plots
### ----------------------------------------------------------------------

taf.png("r_b_rfb")
print(plot(r, b))
dev.off()

taf.png("f_rfb")
print(plot(f))
dev.off()

taf.png("lmean_rfb")
print(plot(f@Lmean))
dev.off()

### ----------------------------------------------------------------------
### Advice table
### ----------------------------------------------------------------------

rfb_advice_table <- read.taf("output/rfb_advice_table.csv")
write.taf(rfb_advice_table, dir = "report")

### ----------------------------------------------------------------------
### Reports: Word document, and Markdown rendered on GitHub
### ----------------------------------------------------------------------

### stock and section are set in config.R
data_figures <- c("Catch time series" = "data/catch.png")
figures <- c(
  "Biomass index trend (r) and biomass safeguard (b)" = "report/r_b_rfb.png",
  "Fishing pressure proxy (f)" = "report/f_rfb.png",
  "Mean catch length (Lmean)" = "report/lmean_rfb.png"
)

write.report.docx("report/advice_rfb.docx", stock, section, "rfb",
                  rfb_advice_table, figures, data_figures)
write.report.md("report/advice_rfb.md", stock, section, "rfb",
                rfb_advice_table, figures, data_figures)
