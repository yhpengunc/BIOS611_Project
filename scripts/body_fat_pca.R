library(readxl)

source_columns <- c("Gallstone Status", "Body Mass Index (BMI)",
                    "Total Body Fat Ratio (TBFR) (%)", "Total Fat Content (TFC)",
                    "Visceral Fat Area (VFA)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("status", "BMI", "TBFR", "TFC", "VFA")
stopifnot(all(d$status %in% c(0, 1)),
          all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))

x <- d[c("BMI", "TBFR", "TFC", "VFA")]
spearman <- cor(x, method = "spearman")
pca <- prcomp(x, center = TRUE, scale. = TRUE)
variance <- pca$sdev^2 / sum(pca$sdev^2)
cumulative_variance <- cumsum(variance)
variance_threshold <- .95
n_components <- which(cumulative_variance >= variance_threshold)[1]

results <- list(spearman = spearman, pca = pca, variance = variance,
                cumulative_variance = cumulative_variance,
                variance_threshold = variance_threshold,
                n_components = n_components, status = d$status)
dir.create("derived_data", showWarnings = FALSE)
saveRDS(results, "derived_data/body_fat_pca.rds")
cat("Saved Spearman correlations and standardized PCA; retained", n_components,
    "components using the cumulative variance threshold.\n")
