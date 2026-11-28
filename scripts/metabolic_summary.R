library(readxl)

source_columns <- c("Gallstone Status", "Glucose", "Triglyceride",
                    "High Density Lipoprotein (HDL)", "Total Cholesterol (TC)",
                    "Low Density Lipoprotein (LDL)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("status", "Glucose", "Triglyceride", "HDL", "TC", "LDL")
stopifnot(all(d$status %in% c(0, 1)),
          all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))

variables <- c("Glucose", "Triglyceride", "HDL", "TC", "LDL")
group_labels <- c("No gallstones", "Gallstones")
summary_rows <- lapply(variables, function(variable) {
  do.call(rbind, lapply(c(0, 1), function(code) {
    x <- d[d$status == code, variable]
    quartiles <- quantile(x, probs = c(.25, .5, .75), type = 7, names = FALSE)
    data.frame(variable = variable, status = code,
      group = group_labels[code + 1], n = length(x),
      median = quartiles[2], q1 = quartiles[1], q3 = quartiles[3])
  }))
})
summary_table <- do.call(rbind, summary_rows)
dir.create("derived_data", showWarnings = FALSE)
write.csv(summary_table, "derived_data/metabolic_summary.csv", row.names = FALSE)
cat("Saved medians and quartiles for the five glucose and lipid measurements.\n")
