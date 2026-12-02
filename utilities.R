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

## Reports
##
## The Word and Markdown reports have the same content, laid out like a
## working group report chapter: the stock as the heading, then sections for
## the catch data, the advice, and the diagnostic plots. Each section starts
## with a sentence referring to its figures or table, and figures and tables
## are numbered within the report section, with captions that start with the
## stock name. The reports contain only text, the advice table, and PNG plots
## made by the R scripts.
##
##   stock:        stock name, e.g. "Plaice in Division 7.e"
##   section:      report section number, used to number figures and tables
##   method:       advice rule, e.g. "rfb"
##   table:        advice table, a data frame with columns parameter and value
##   figures:      named vector of PNG file paths of the diagnostic plots,
##                 relative to the analysis folder (e.g. "report/f_rfb.png"),
##                 where the names are the captions
##   data_figures: as figures, for plots of the input data

## Report content, as a list of blocks: headings, text, figures, and tables
report.blocks <- function(stock, section, method, table, figures, data_figures)
{
  number <- function(i) paste0(section, ".", i)
  refs <- function(i)
    if(length(i) == 1) paste("Figure", number(i))
    else paste0("Figures ", number(i[1]), " to ", number(i[length(i)]))
  figure.blocks <- function(x, start)
  {
    unlist(lapply(seq_along(x), function(i)
      list(list(type = "figure", file = x[[i]],
                caption = paste0("Figure ", number(start + i - 1), ". ",
                                 stock, ". ", sub("([^.])$", "\\1.",
                                                  names(x)[i]))))),
      recursive = FALSE)
  }
  n_data <- length(data_figures)
  diag <- n_data + seq_along(figures)

  c(list(list(type = "heading1", text = stock),
         list(type = "text",
              text = paste0("Category 3 advice, calculated with the ", method,
                            " rule from the cat3advice package.")),
         list(type = "heading2", text = "Catch data"),
         list(type = "text",
              text = paste0("Catches by year, as landings and discards, ",
                            "and the catch advice are shown in ",
                            refs(seq_len(n_data)), "."))),
    figure.blocks(data_figures, 1),
    list(list(type = "heading2", text = "Advice"),
         list(type = "text",
              text = paste0("The calculation of the catch advice with the ",
                            method, " rule is given in Table ", number(1),
                            ".")),
         list(type = "table", data = table,
              caption = paste0("Table ", number(1), ". ", stock, ". ",
                               "Calculation of the catch advice with the ",
                               method, " rule."))),
    list(list(type = "heading2", text = "Diagnostic plots"),
         list(type = "text",
              text = paste0("The components of the ", method,
                            " rule are shown in ", refs(diag), "."))),
    figure.blocks(figures, n_data + 1))
}

## Write a Word report
write.report.docx <- function(file, ...)
{
  doc <- read_docx()
  for(b in report.blocks(...))
  {
    if(b$type == "table")
    {
      ft <- flextable(b$data)
      ft <- set_table_properties(ft, layout = "autofit", width = 1)
      doc <- body_add_par(doc, b$caption, style = "Table Caption")
      doc <- body_add_flextable(doc, ft)
    }
    else if(b$type == "figure")
    {
      doc <- body_add_img(doc, b$file, width = 6, height = 4.5)
      doc <- body_add_par(doc, b$caption, style = "Image Caption")
    }
    else
    {
      style <- c(heading1 = "heading 1", heading2 = "heading 2",
                 text = "Normal")[[b$type]]
      doc <- body_add_par(doc, b$text, style = style)
    }
  }
  print(doc, target = file)
}

## Write a Markdown report, which GitHub renders with the plots
write.report.md <- function(file, ...)
{
  ## image links are relative to the folder containing the Markdown file
  relative <- function(x)
    ifelse(dirname(x) == dirname(file), basename(x), file.path("..", x))
  lines <- unlist(lapply(report.blocks(...), function(b)
    switch(b$type,
      heading1 = c(paste("#", b$text), ""),
      heading2 = c(paste("##", b$text), ""),
      text = c(b$text, ""),
      figure = c(paste0("![", b$caption, "](", relative(b$file), ")"), "",
                 paste0("*", b$caption, "*"), ""),
      table = c(paste0("*", b$caption, "*"), "",
                "| Parameter | Value |", "|---|---|",
                paste0("| ", b$data$parameter, " | ", b$data$value, " |"),
                ""))))
  writeLines(lines, file)
}
