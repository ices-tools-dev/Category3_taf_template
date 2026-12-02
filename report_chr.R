## Prepare plots and tables for report

## Before: model.RData (model/), chr_advice.csv (output/)
## After: i.png, b.png, f.png, lmean.png, hr.png, HR_target.png,
##        chr_advice.csv, advice_chr.docx, advice_chr.md (report/)

library(TAF)
library(cat3advice)
library(officer)
library(flextable)

source("utilities.R")



mkdir("report")

load("model/model_chr.RData")

### ----------------------------------------------------------------------
### Diagnostic plots
### ----------------------------------------------------------------------

### biomass index — most recent value used by chr
taf.png("i_chr")
print(plot(i))
dev.off()

### biomass safeguard (chr has no r component to combine this with)
taf.png("b_chr")
print(plot(b))
dev.off()

taf.png("f_chr")
print(plot(f))
dev.off()

taf.png("lmean_chr")
print(plot(f@Lmean))
dev.off()

### harvest rate history (catches, index, and derived harvest rate)
taf.png("hr_chr")
print(plot(hr))
dev.off()

### target harvest rate HRMSYproxy, with reference years highlighted
taf.png("HR_target_chr")
print(plot(HR_target))
dev.off()

### ----------------------------------------------------------------------
### Advice table
### ----------------------------------------------------------------------

chr_advice_table <- read.taf("output/chr_advice_table.csv")
write.taf(chr_advice_table, dir = "report")

### ----------------------------------------------------------------------
### Reports: Word document, and Markdown rendered on GitHub
### ----------------------------------------------------------------------

### stock and section are set in config.R
data_figures <- c("Catch time series" = "data/catch.png")
figures <- c(
  "Biomass index (I)" = "report/i_chr.png",
  "Biomass safeguard (b)" = "report/b_chr.png",
  "Fishing pressure proxy (f)" = "report/f_chr.png",
  "Mean catch length (Lmean)" = "report/lmean_chr.png",
  "Harvest rate history" = "report/hr_chr.png",
  "Target harvest rate (HR target)" = "report/HR_target_chr.png"
)

write.report.docx("report/advice_chr.docx", stock, section, "chr",
                  chr_advice_table, figures, data_figures)
write.report.md("report/advice_chr.md", stock, section, "chr",
                chr_advice_table, figures, data_figures)
