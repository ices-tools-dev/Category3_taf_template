## Utility functions used by the data and report scripts

## Plot the catch time series: landings and discards as stacked bars, and the
## catch advice as a line
##   catch: data frame with columns year, landings, discards, and advice
##   units: catch units, for the axis label

plot.catch <- function(catch, units = "tonnes")
{
  bars <- rbind(data.frame(year = catch$year, value = catch$landings,
                           component = "Landings"),
                data.frame(year = catch$year, value = catch$discards,
                           component = "Discards"))
  bars <- bars[!is.na(bars$value), ]
  bars$component <- factor(bars$component, levels = c("Discards", "Landings"))
  advice <- catch[!is.na(catch$advice), c("year", "advice")]
  ## repeat the last value, so the step covers the whole of the last year
  advice <- rbind(advice, data.frame(year = max(advice$year) + 1,
                                     advice = advice$advice[nrow(advice)]))

  ggplot2::ggplot() +
    ggplot2::geom_col(data = bars,
                      ggplot2::aes(year, value, fill = component)) +
    ggplot2::geom_step(data = advice,
                       ggplot2::aes(year - 0.5, advice, colour = "Advice"),
                       direction = "hv", linewidth = 0.8) +
    ggplot2::scale_fill_manual(values = c(Landings = "#1f4e79",
                                          Discards = "#8ab6d6")) +
    ggplot2::scale_colour_manual(values = c(Advice = "#d1495b")) +
    ggplot2::labs(x = "Year", y = paste0("Catch (", units, ")"),
                  fill = NULL, colour = NULL) +
    ggplot2::theme_bw() +
    ggplot2::theme(legend.position = "bottom")
}

## Reports contain only plots (PNG files made by the R scripts) and the
## advice table, in three sections: Data, Advice table, and Diagnostic plots
##   file:         path of the report file
##   title:        report title
##   table:        advice table, a data frame with columns parameter and value
##   figures:      named vector of PNG file paths, relative to the analysis
##                 folder (e.g. "report/f_rfb.png"), where the names are the
##                 captions
##   data_figures: as figures, for plots of the input data

## Write a Word report
write.report.docx <- function(file, title, table, figures, data_figures)
{
  add.figures <- function(doc, x)
  {
    for(i in seq_along(x))
    {
      doc <- officer::body_add_img(doc, x[i], width = 6, height = 4.5)
      doc <- officer::body_add_par(doc, names(x)[i], style = "Normal")
    }
    doc
  }
  ft <- flextable::flextable(table)
  ft <- flextable::set_table_properties(ft, layout = "autofit", width = 1)

  doc <- officer::read_docx()
  doc <- officer::body_add_par(doc, title, style = "heading 1")
  doc <- officer::body_add_par(doc, "Data", style = "heading 2")
  doc <- add.figures(doc, data_figures)
  doc <- officer::body_add_par(doc, "Advice table", style = "heading 2")
  doc <- flextable::body_add_flextable(doc, ft)
  doc <- officer::body_add_par(doc, "Diagnostic plots", style = "heading 2")
  doc <- add.figures(doc, figures)
  print(doc, target = file)
}

## Write a Markdown report, which GitHub renders with the plots
write.report.md <- function(file, title, table, figures, data_figures)
{
  ## image links are relative to the folder containing the Markdown file
  relative <- function(x)
    ifelse(dirname(x) == dirname(file), basename(x), file.path("..", x))
  figures.md <- function(x)
    paste0("### ", names(x), "\n\n", "![", names(x), "](", relative(x),
           ")\n")
  table_md <- c("| Parameter | Value |",
                "|---|---|",
                paste0("| ", table$parameter, " | ", table$value, " |"))

  lines <- c(paste("#", title),
             "",
             "## Data",
             "",
             figures.md(data_figures),
             "## Advice table",
             "",
             table_md,
             "",
             "## Diagnostic plots",
             "",
             figures.md(figures))
  writeLines(lines, file)
}
