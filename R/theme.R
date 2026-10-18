# Figure style shared with the other repositories: one categorical order, light and dark chrome.

palettes <- list(
  light = list(surface = "#fcfcfb", ink = "#0b0b0b", ink2 = "#52514e", muted = "#898781",
               grid = "#e1e0d9", axis = "#c3c2b7",
               series = c("#2a78d6", "#eb6834", "#1baf7a", "#eda100"),
               ramp = c("#cde2fb", "#9ec5f4", "#6da7ec", "#3987e5", "#256abf")),
  dark  = list(surface = "#1a1a19", ink = "#f0efec", ink2 = "#c3c2b7", muted = "#898781",
               grid = "#2c2c2a", axis = "#383835",
               series = c("#3987e5", "#d95926", "#199e70", "#c98500"),
               ramp = c("#184f95", "#1c5cab", "#256abf", "#3987e5", "#6da7ec"))
)

font_family <- local({
  have <- tryCatch(systemfonts::system_fonts()$family, error = function(e) character())
  pick <- intersect(c("Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans", "Liberation Sans"), have)
  if (length(pick)) pick[[1]] else "sans"
})

theme_ltl <- function(mode = "light", base_size = 13) {
  p <- palettes[[mode]]
  ggplot2::theme_minimal(base_size = base_size, base_family = font_family) +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = p$surface, colour = NA),
      panel.background = ggplot2::element_rect(fill = p$surface, colour = NA),
      panel.grid.major = ggplot2::element_line(colour = p$grid, linewidth = 0.35),
      panel.grid.minor = ggplot2::element_blank(),
      axis.line.x = ggplot2::element_line(colour = p$axis, linewidth = 0.4),
      axis.ticks = ggplot2::element_blank(),
      axis.text = ggplot2::element_text(colour = p$ink2, size = base_size * 0.85),
      axis.title = ggplot2::element_text(colour = p$ink2, size = base_size * 0.9),
      plot.title = ggplot2::element_text(colour = p$ink, face = "bold", size = base_size * 1.15,
                                         margin = ggplot2::margin(b = 4)),
      plot.subtitle = ggplot2::element_text(colour = p$ink2, size = base_size * 0.88,
                                            margin = ggplot2::margin(b = 10), lineheight = 1.15),
      plot.caption = ggplot2::element_text(colour = p$muted, size = base_size * 0.75, hjust = 0,
                                           margin = ggplot2::margin(t = 8)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      legend.position = "top",
      legend.justification = "left",
      legend.title = ggplot2::element_blank(),
      legend.text = ggplot2::element_text(colour = p$ink2, size = base_size * 0.82),
      legend.key = ggplot2::element_rect(fill = p$surface, colour = NA),
      legend.background = ggplot2::element_rect(fill = p$surface, colour = NA),
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      plot.margin = ggplot2::margin(14, 18, 10, 14)
    )
}

# Build a figure for both modes and write <name>.png and <name>-dark.png (1600 px wide).
save_figure <- function(build, name, dir = config$figures_dir, width = 8, height = 4.6, dpi = 200) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  paths <- character()
  for (mode in c("light", "dark")) {
    plot <- build(mode)
    file <- file.path(dir, paste0(name, if (mode == "dark") "-dark" else "", ".png"))
    ggplot2::ggsave(file, plot, width = width, height = height, dpi = dpi,
                    device = ragg::agg_png, bg = palettes[[mode]]$surface)
    paths <- c(paths, file)
  }
  invisible(paths)
}
