library(ggplot2)

results <- readRDS("derived_data/body_fat_umap.rds")
scores <- results$scores
scores$group <- factor(scores$status, levels = c(0, 1),
                       labels = c("No gallstones", "Gallstones"))
group_n <- table(scores$group)
group_labels <- setNames(paste0(names(group_n), " (n = ", group_n, ")"), names(group_n))
colors <- c("No gallstones" = "#28768C", "Gallstones" = "#BE653F")

figure3 <- ggplot(scores, aes(UMAP1, UMAP2, color = group)) +
  geom_point(size = 2, alpha = .7) +
  scale_color_manual(values = colors, labels = group_labels) +
  coord_equal() +
  labs(x = "UMAP 1", y = "UMAP 2", color = NULL) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.grid.minor = element_blank(),
        plot.margin = margin(12, 15, 12, 12))

dir.create("figures", showWarnings = FALSE)
ggsave("figures/03_body_fat_umap.png", figure3,
       width = 7.5, height = 5.5, dpi = 200, bg = "white")
cat("Saved Figure 3 with the UMAP embedding colored by gallstone status.\n")
