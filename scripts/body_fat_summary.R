library(readxl)

source_columns <- c("Gallstone Status", "Body Mass Index (BMI)",
                    "Total Body Fat Ratio (TBFR) (%)", "Total Fat Content (TFC)",
                    "Visceral Fat Area (VFA)")
raw <- read_excel("source_data/gallstone.xlsx")
d <- as.data.frame(raw[source_columns])
names(d) <- c("status", "BMI", "TBFR", "TFC", "VFA")
stopifnot(all(d$status %in% c(0, 1)),
          all(vapply(d, function(x) is.numeric(x) && all(is.finite(x)), logical(1))))

group_labels <- c("No gallstones", "Gallstones")
summary_rows <- lapply(c("BMI", "TBFR", "TFC", "VFA"), function(variable) {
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
write.csv(summary_table, "derived_data/body_fat_summary.csv", row.names = FALSE)
cat("Saved medians and quartiles for the four body-fat measurements.\n")
