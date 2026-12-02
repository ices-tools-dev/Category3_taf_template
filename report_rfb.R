## Prepare plots and tables for report

## Before: model.RData (model/), rfb_advice.csv (output/)
## After: r_b.png, f.png, lmean.png, rfb_advice.csv, advice_rfb.md (report/)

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

ft <- flextable(rfb_advice_table)
ft <- set_table_properties(ft, layout = "autofit", width = 1)

doc <- read_docx()
doc <- body_add_flextable(doc, ft)
print(doc, target = "report/advice_rfb.docx")

### ----------------------------------------------------------------------
### Markdown report, rendered on GitHub
### ----------------------------------------------------------------------

write.report.md("report/advice_rfb.md",
                title = "Category 3 advice: rfb rule",
                advice = rfb_advice,
                table = rfb_advice_table,
                figures = c(
                  "Biomass index trend (r) and biomass safeguard (b)" = "r_b_rfb.png",
                  "Fishing pressure proxy (f)" = "f_rfb.png",
                  "Mean catch length (Lmean)" = "lmean_rfb.png"
                ))
