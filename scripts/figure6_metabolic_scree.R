library(ggplot2)

results <- readRDS("derived_data/metabolic_pca.rds")
n_pcs <- length(results$variance)
plot_data <- data.frame(
  component = rep(seq_len(n_pcs), 2),
  variance = 100 * c(results$variance, results$cumulative_variance),
  series = rep(c("Individual PC", "Cumulative"), each = n_pcs))
plot_data$series <- factor(plot_data$series, levels = c("Individual PC", "Cumulative"))
label_data <- plot_data[plot_data$series == "Individual PC" | plot_data$component > 1, ]
threshold_label <- sprintf("%.0f%% cumulative target", 100 * results$variance_threshold)

figure6 <- ggplot(plot_data, aes(component, variance, color = series, shape = series)) +
  geom_hline(yintercept = 100 * results$variance_threshold,
             color = "grey60", linetype = "dotted", linewidth = .5) +
  geom_vline(xintercept = results$n_components,
             color = "grey65", linetype = "dashed", linewidth = .5) +
  geom_line(linewidth = .8) +
  geom_point(size = 3) +
  geom_text(data = label_data, aes(label = sprintf("%.1f%%", variance)),
            vjust = -1, size = 3.5, show.legend = FALSE) +
  annotate("text", x = 1.05, y = 98.5, label = threshold_label,
           hjust = 0, size = 3.2, color = "grey40") +
  scale_color_manual(values = c("Individual PC" = "#28768C", "Cumulative" = "#BE653F")) +
  scale_shape_manual(values = c("Individual PC" = 16, "Cumulative" = 17)) +
  scale_x_continuous(breaks = seq_len(n_pcs), labels = paste0("PC", seq_len(n_pcs)),
                     limits = c(.8, n_pcs + .2)) +
  scale_y_continuous(breaks = seq(0, 100, 20), limits = c(0, 109)) +
  labs(x = "Principal component", y = "Variance explained (%)", color = NULL, shape = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        plot.margin = margin(12, 15, 12, 12))

dir.create("figures", showWarnings = FALSE)
ggsave("figures/06_metabolic_pca_scree.png", figure6,
       width = 8, height = 5.5, dpi = 200, bg = "white")
cat("Saved Figure 6 with individual and cumulative PCA variance.\n")
