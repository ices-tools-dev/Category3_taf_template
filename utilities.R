## Utility functions used by the report scripts

## Write a Markdown report, which GitHub renders with the plots
##   file:    path of the Markdown file, e.g. "report/advice_rfb.md"
##   title:   report title
##   advice:  advice object, printed with cat3advice::advice()
##   table:   advice table, a data frame with columns parameter and value
##   figures: named vector of PNG file names in the same folder as file,
##            where the names are the captions

write.report.md <- function(file, title, advice, table, figures)
{
  summary <- capture.output(cat3advice::advice(advice))
  table_md <- c("| Parameter | Value |",
                "|---|---|",
                paste0("| ", table$parameter, " | ", table$value, " |"))
  figures_md <- paste0("### ", names(figures), "\n\n",
                       "![", names(figures), "](", figures, ")\n")

  lines <- c(paste("#", title),
             "",
             "## Advice",
             "",
             "```",
             summary,
             "```",
             "",
             "## Advice table",
             "",
             table_md,
             "",
             "## Diagnostic plots",
             "",
             figures_md)
  writeLines(lines, file)
}
