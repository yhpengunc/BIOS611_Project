library(readxl)
library(ggplot2)

source_columns <- c("Gallstone Status", "Body Mass Index (BMI)",
                    "Total Body Fat Ratio (TBFR) (%)", "Total Fat Content (TFC)",
                    "Visceral Fat Area (VFA)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("status", "BMI", "TBFR", "TFC", "VFA")
stopifnot(all(d$status %in% c(0, 1)),
          all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))
d$group <- factor(d$status, levels = c(0, 1),
                   labels = c("No gallstones", "Gallstones"))

variables <- c("BMI", "TBFR", "TFC", "VFA")
plot_data <- do.call(rbind, lapply(variables, function(variable) {
  data.frame(group = d$group, variable = variable, value = d[[variable]])
}))
plot_data$variable <- factor(plot_data$variable, levels = variables,
  labels = c("Body mass index (BMI)", "Body fat percentage (TBFR, %)",
             "Total fat content (TFC)", "Visceral fat area (VFA)"))
group_n <- table(d$group)
group_labels <- setNames(paste0(names(group_n), "\n(n = ", group_n, ")"), names(group_n))
colors <- c("No gallstones" = "#28768C", "Gallstones" = "#BE653F")

figure1 <- ggplot(plot_data, aes(group, value, color = group, fill = group)) +
  geom_boxplot(width = .45, alpha = .16, outlier.shape = NA, linewidth = .6) +
  geom_point(position = position_jitter(width = .14, height = 0, seed = 611),
             alpha = .38, size = 1.3) +
  facet_wrap(~variable, ncol = 2, scales = "free_y") +
  scale_x_discrete(labels = group_labels) +
  scale_color_manual(values = colors) +
  scale_fill_manual(values = colors) +
  labs(x = NULL, y = "Recorded value") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none", panel.grid.minor = element_blank(),
        panel.grid.major.x = element_blank(),
        strip.text = element_text(face = "bold", hjust = 0, size = 11),
        panel.spacing = grid::unit(1.3, "lines"),
        plot.margin = margin(12, 15, 12, 12))
dir.create("figures", showWarnings = FALSE)
ggsave("figures/01_body_fat_distributions.png", figure1,
       width = 10.5, height = 8, dpi = 200, bg = "white")
cat("Saved Figure 1 with four panels and all source observations.\n")
