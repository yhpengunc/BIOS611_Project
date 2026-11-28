results <- readRDS("derived_data/metabolic_pca.rds")
pc_scores <- results$pca$x[, seq_len(results$n_components), drop = FALSE]
parameters <- list(n_neighbors = 15L, min_dist = .1, n_components = 2L,
                   metric = "euclidean", n_epochs = 500L, scale = FALSE,
                   init = "spectral", n_threads = 1L, n_sgd_threads = 1L,
                   fast_sgd = FALSE, seed = 611L, verbose = FALSE)
embedding <- do.call(uwot::umap, c(list(X = pc_scores), parameters))
stopifnot(nrow(embedding) == length(results$status), ncol(embedding) == 2,
          all(is.finite(embedding)))
scores <- data.frame(UMAP1 = embedding[, 1], UMAP2 = embedding[, 2],
                     status = results$status)
umap_results <- list(scores = scores, n_pcs = results$n_components,
                     parameters = parameters, uwot_version = as.character(packageVersion("uwot")))
dir.create("derived_data", showWarnings = FALSE)
saveRDS(umap_results, "derived_data/metabolic_umap.rds")
cat("Saved two-dimensional UMAP coordinates from", results$n_components,
    "retained glucose and lipid PCs.\n")
