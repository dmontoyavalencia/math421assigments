age_levels <- c("0-4", "5-14", "15-24", "25-44", "45-64", "65+")
codes <- "1267"
sex_colors <- c("Male" = "#21618C", "Female" = "#C76D24")
caption_text <- paste("Source: CPSC NEISS, 2019-2025. Soccer code 1267 in any product slot.",
                       "Weighted point estimates; no exposure denominator or design-based intervals.")
theme_set(theme_minimal(base_size = 12))
theme_update(plot.title = element_text(face = "bold", color = "#17354D", size = 15),
             plot.title.position = "plot",
             plot.caption = element_text(size = 9, hjust = 0),
             plot.caption.position = "plot",
             panel.grid.minor = element_blank(),
             plot.margin = margin(12, 18, 12, 12))
fmt_n <- function(x) scales::comma(round(x), accuracy = 1)
fmt_pct <- function(x) paste0(formatC(x, format = "f", digits = 1), "%")
