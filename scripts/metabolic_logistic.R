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
x <- as.matrix(d[variables])
predictor_mean <- colMeans(x)
predictor_sd <- apply(x, 2, sd)
stopifnot(all(predictor_sd > 0))
model_data <- data.frame(status = d$status,
                         scale(x, center = predictor_mean, scale = predictor_sd))
model_formula <- status ~ Glucose + Triglyceride + HDL + TC + LDL
model <- glm(model_formula, data = model_data, family = binomial())
stopifnot(model$converged, model$rank == 6, all(is.finite(coef(model))))

estimates <- summary(model)$coefficients[variables, , drop = FALSE]
intervals <- confint.default(model, parm = variables)
coefficient_table <- data.frame(
  variable = variables, sd = unname(predictor_sd),
  beta = estimates[, "Estimate"], se = estimates[, "Std. Error"],
  odds_ratio = exp(estimates[, "Estimate"]),
  lower = exp(intervals[, 1]), upper = exp(intervals[, 2]),
  p_value = estimates[, "Pr(>|z|)"], row.names = NULL)

body_results <- readRDS("derived_data/body_fat_logistic.rds")
stopifnot(identical(body_results$predictions$row, seq_len(nrow(d))),
          identical(body_results$predictions$status, d$status))
folds <- body_results$predictions$fold
n_folds <- body_results$n_folds
seed <- body_results$seed
probabilities <- rep(NA_real_, nrow(d))
for (fold in seq_len(n_folds)) {
  training_rows <- folds != fold
  training_mean <- colMeans(x[training_rows, , drop = FALSE])
  training_sd <- apply(x[training_rows, , drop = FALSE], 2, sd)
  training_data <- data.frame(status = d$status[training_rows],
    scale(x[training_rows, , drop = FALSE], center = training_mean, scale = training_sd))
  testing_data <- as.data.frame(scale(x[!training_rows, , drop = FALSE],
                                      center = training_mean, scale = training_sd))
  fold_model <- glm(model_formula, data = training_data, family = binomial())
  stopifnot(fold_model$converged, fold_model$rank == 6,
            all(is.finite(coef(fold_model))))
  probabilities[!training_rows] <- predict(fold_model, newdata = testing_data,
                                          type = "response")
}
stopifnot(all(is.finite(probabilities)), all(probabilities >= 0 & probabilities <= 1))

thresholds <- c(Inf, sort(unique(probabilities), decreasing = TRUE))
roc <- data.frame(
  threshold = thresholds,
  false_positive_rate = vapply(thresholds, function(t) {
    mean(probabilities[d$status == 0] >= t)
  }, numeric(1)),
  sensitivity = vapply(thresholds, function(t) {
    mean(probabilities[d$status == 1] >= t)
  }, numeric(1)))
auc <- sum(diff(roc$false_positive_rate) *
            (head(roc$sensitivity, -1) + tail(roc$sensitivity, -1)) / 2)

classification_threshold <- .5
predicted <- as.integer(probabilities >= classification_threshold)
metrics <- c(auc = auc, accuracy = mean(predicted == d$status),
             sensitivity = mean(predicted[d$status == 1] == 1),
             specificity = mean(predicted[d$status == 0] == 0))
predictions <- data.frame(row = seq_len(nrow(d)), status = d$status, fold = folds,
                          probability = probabilities, predicted = predicted)

results <- list(model = model, coefficients = coefficient_table,
                center = predictor_mean, scale = predictor_sd,
                vif = diag(solve(cor(x))), predictions = predictions,
                roc = roc, metrics = metrics, n_folds = n_folds, seed = seed,
                classification_threshold = classification_threshold)
dir.create("derived_data", showWarnings = FALSE)
saveRDS(results, "derived_data/metabolic_logistic.rds")
cat(sprintf("Saved the five-variable logistic model; five-fold cross-validated AUC = %.3f.\n", auc))
