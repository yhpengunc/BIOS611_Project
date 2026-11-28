library(readxl)

source_columns <- c("Glucose", "Triglyceride", "High Density Lipoprotein (HDL)",
                    "Total Cholesterol (TC)", "Low Density Lipoprotein (LDL)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("Glucose", "Triglyceride", "HDL", "TC", "LDL")
stopifnot(all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))

spearman <- cor(d, method = "spearman")
dir.create("derived_data", showWarnings = FALSE)
write.csv(spearman, "derived_data/metabolic_correlations.csv", row.names = TRUE)
cat("Saved Spearman correlations for the five glucose and lipid measurements.\n")
