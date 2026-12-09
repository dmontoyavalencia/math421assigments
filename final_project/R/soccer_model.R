library(caret)
library(rpart.plot)

# Keep known outcomes. Only the predictive model drops unknown age.
model_df <- topic %>% filter(!is.na(admitted), !is.na(age)) %>%
  select(admitted, age, sex, body_part, diagnosis, location) %>%
  mutate(admitted = factor(admitted, levels = c("no", "yes")))
categorical <- c("sex", "body_part", "diagnosis", "location")
for (column in categorical) {
  model_df[[column]] <- factor(replace_na(model_df[[column]], "Not recorded"))
}

set.seed(421)
split_index <- createDataPartition(model_df$admitted, p = .70, list = FALSE)
train_data <- model_df[split_index, ]
test_data <- model_df[-split_index, ]

# Learn common category levels from training data only.
# Send rare or previously unseen testing labels to the same Other category.
kept_levels <- list()
for (column in categorical) {
  frequency <- sort(table(train_data[[column]]), decreasing = TRUE)
  keep <- names(frequency)[frequency >= 20]
  keep <- utils::head(keep, 10)
  kept_levels[[column]] <- keep
  train_labels <- as.character(train_data[[column]])
  test_labels <- as.character(test_data[[column]])
  train_data[[column]] <- factor(ifelse(train_labels %in% keep, train_labels, "Other"),
                                 levels = unique(c(keep, "Other")))
  test_data[[column]] <- factor(ifelse(test_labels %in% keep, test_labels, "Other"),
                                levels = unique(c(keep, "Other")))
}

set.seed(421)
ctrl <- trainControl(method = "cv", number = 5, sampling = "down",
                     allowParallel = FALSE)
tree <- train(x = dplyr::select(train_data, -admitted), y = train_data$admitted,
              method = "rpart2", trControl = ctrl,
              tuneGrid = data.frame(maxdepth = 1:6), metric = "Accuracy")

# One final evaluation on the untouched test set.
test_prediction <- predict(tree, newdata = dplyr::select(test_data, -admitted))
tree_cm <- confusionMatrix(test_prediction, test_data$admitted, positive = "yes")
test_baseline <- mean(test_data$admitted == "no")
model_metrics <- tibble(
  measure = c("Always-no test accuracy", "Tree test accuracy", "Sensitivity for yes",
              "Specificity for no", "Precision for yes", "Balanced accuracy"),
  value = c(test_baseline, tree_cm$overall["Accuracy"],
            tree_cm$byClass[c("Sensitivity", "Specificity", "Pos Pred Value", "Balanced Accuracy")])
)
model_results <- list(tree = tree, confusion = tree_cm, metrics = model_metrics,
                      training_n = nrow(train_data), testing_n = nrow(test_data),
                      model_n = nrow(model_df),
                      unknown_age_removed = sum(!is.na(topic$admitted) & is.na(topic$age)),
                      admitted_found = unname(tree_cm$table["yes", "yes"]),
                      admitted_test = sum(test_data$admitted == "yes"),
                      kept_levels = kept_levels)
