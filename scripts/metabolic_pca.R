library(readxl)

source_columns <- c("Gallstone Status", "Glucose", "Triglyceride",
                    "High Density Lipoprotein (HDL)", "Total Cholesterol (TC)",
                    "Low Density Lipoprotein (LDL)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("status", "Glucose", "Triglyceride", "HDL", "TC", "LDL")
stopifnot(all(d$status %in% c(0, 1)),
          all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))

x <- d[c("Glucose", "Triglyceride", "HDL", "TC", "LDL")]
pca <- prcomp(x, center = TRUE, scale. = TRUE)
variance <- pca$sdev^2 / sum(pca$sdev^2)
cumulative_variance <- cumsum(variance)
variance_threshold <- .95
n_components <- which(cumulative_variance >= variance_threshold)[1]

results <- list(pca = pca, variance = variance,
                cumulative_variance = cumulative_variance,
                variance_threshold = variance_threshold,
                n_components = n_components, status = d$status)
dir.create("derived_data", showWarnings = FALSE)
saveRDS(results, "derived_data/metabolic_pca.rds")
cat("Saved standardized PCA for the glucose and lipid measurements; retained",
    n_components, "components.\n")
