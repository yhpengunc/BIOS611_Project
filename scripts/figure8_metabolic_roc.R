library(ggplot2)

results <- readRDS("derived_data/metabolic_logistic.rds")
auc_label <- sprintf("Cross-validated AUC = %.3f", results$metrics["auc"])

figure8 <- ggplot(results$roc, aes(false_positive_rate, sensitivity)) +
  geom_abline(intercept = 0, slope = 1, color = "grey60",
               linewidth = .6, linetype = "dashed") +
  geom_path(color = "#28768C", linewidth = 1) +
  annotate("text", x = .97, y = .09, label = auc_label, hjust = 1, size = 4) +
  scale_x_continuous(breaks = seq(0, 1, .2), limits = c(0, 1)) +
  scale_y_continuous(breaks = seq(0, 1, .2), limits = c(0, 1)) +
  coord_equal() +
  labs(x = "False positive rate (1 - specificity)", y = "Sensitivity") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(),
        plot.margin = margin(12, 15, 12, 12))

dir.create("figures", showWarnings = FALSE)
ggsave("figures/08_metabolic_logistic_roc.png", figure8,
       width = 6.5, height = 6, dpi = 200, bg = "white")
cat("Saved Figure 8 using pooled out-of-fold predicted probabilities.\n")
