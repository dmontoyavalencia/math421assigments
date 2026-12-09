# Same calculations and separately labeled plots shown in final_project.qmd.

# Question 13

annual_summary <- topic %>%
  group_by(year) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  arrange(year)
total_estimate <- sum(topic$Weight)
average_annual_estimate <- total_estimate / 7


# Question 14

sex_summary <- topic %>%
  group_by(sex) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  mutate(percent = 100 * estimate / sum(estimate)) %>%
  arrange(desc(estimate))
male_percent <- sex_summary$percent[sex_summary$sex %in% "Male"]
female_percent <- sex_summary$percent[sex_summary$sex %in% "Female"]


# Question 15

diagnosis_summary <- topic %>%
  group_by(diagnosis) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  mutate(percent = 100 * estimate / sum(estimate)) %>%
  arrange(desc(estimate))
top_diagnoses <- diagnosis_summary %>% slice_head(n = 5)


# Question 16

# Keep the NA group so the percentages include visits with no recorded place.
location_summary <- topic %>%
  group_by(location) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  mutate(percent = 100 * estimate / sum(estimate)) %>%
  arrange(desc(estimate))


# Question 17

month_summary <- topic %>%
  group_by(month) %>%
  summarise(estimate = sum(Weight),
            average_per_year = sum(Weight) / 7, .groups = "drop")
peak_month <- month_summary %>% slice_max(average_per_year, n = 1, with_ties = FALSE)


# Question 18

# Only codes 1, 2, 4, and 5 belong in this denominator.
admission_df <- topic %>% filter(!is.na(admitted))
admission_percent <- 100 * sum(admission_df$Weight[admission_df$admitted == "yes"]) /
  sum(admission_df$Weight)
admission_outcomes <- admission_df %>%
  group_by(admitted) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  mutate(percent = 100 * estimate / sum(estimate))
excluded_outcomes <- topic %>%
  filter(is.na(admitted)) %>%
  group_by(Disposition, disposition) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop")

# Question 20

# Plot 20: Sum the case weights before drawing the yearly trend.
highest_year <- annual_summary %>% slice_max(estimate, n = 1, with_ties = FALSE)
p20 <- ggplot(annual_summary, aes(x = year, y = estimate)) +
  geom_line(linewidth = 1, color = "#21618C") +
  geom_point(size = 3, color = "#21618C") +
  scale_x_continuous(breaks = 2019:2025) +
  scale_y_continuous(labels = scales::label_comma(), limits = c(0, NA),
                     expand = expansion(mult = c(0, .12))) +
  labs(title = paste0(highest_year$year, " has the highest estimated soccer ER visits"),
       x = "Year", y = "Estimated ER visits",
       caption = caption_text)

p20 <- p20 + labs(
  title = str_wrap(p20$labels$title, 85),
  caption = str_wrap(p20$labels$caption, 125))


# Question 21

# Plot 21: Divide the seven-year total for each month by seven.
p21 <- ggplot(month_summary, aes(x = month, y = average_per_year)) +
  geom_col(fill = "#21618C", width = .75) +
  scale_y_continuous(labels = scales::label_comma(), expand = expansion(mult = c(0, .1))) +
  labs(title = paste0(as.character(peak_month$month),
                      " has the highest average estimated soccer ER visits"),
       x = "Month", y = "Average estimated ER visits per year",
       caption = paste(caption_text, "Each month total is divided by 7."))

p21 <- p21 + labs(
  title = str_wrap(p21$labels$title, 85),
  caption = str_wrap(p21$labels$caption, 125))


# Question 22

# Plot 22: The histogram counts each visit by its survey weight.
age_sex <- topic %>% filter(!is.na(age), sex %in% c("Male", "Female"))
age_sex_bins <- age_sex %>%
  mutate(age_bin = floor(age / 5) * 5) %>%
  group_by(age_bin) %>% summarise(estimate = sum(Weight), .groups = "drop")
leading_age_bin <- age_sex_bins %>% slice_max(estimate, n = 1, with_ties = FALSE)
p22 <- ggplot(age_sex, aes(x = age, weight = Weight, fill = sex)) +
  geom_histogram(binwidth = 5, boundary = 0, closed = "left", color = "white") +
  facet_wrap(~ sex, ncol = 1) +
  scale_fill_manual(values = sex_colors) +
  scale_y_continuous(labels = scales::label_comma()) +
  scale_x_continuous(breaks = seq(0, 100, 10)) +
  labs(title = paste0("Ages ", leading_age_bin$age_bin, "-",
                      leading_age_bin$age_bin + 4,
                      " account for the largest estimated soccer ER total"),
       x = "Age (years)", y = "Estimated ER visits", fill = "Recorded sex",
       caption = paste(caption_text, "Known age and Male/Female records only.")) +
  theme(legend.position = "none")

p22 <- p22 + labs(
  title = str_wrap(p22$labels$title, 85),
  caption = str_wrap(p22$labels$caption, 125))


# Question 23

# Plot 23: Every age group's percentages add to 100, including unknown body part.
body_heat <- topic %>% filter(!is.na(age_group)) %>%
  mutate(age_display = age_group,
         body_display = replace_na(body_part, "Not recorded")) %>%
  group_by(age_display, body_display) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  group_by(age_display) %>%
  mutate(percent = 100 * estimate / sum(estimate)) %>% ungroup()
body_order <- body_heat %>% group_by(body_display) %>%
  summarise(estimate = sum(estimate), .groups = "drop") %>%
  arrange(estimate) %>% pull(body_display)
body_heat <- body_heat %>% mutate(body_display = factor(body_display, levels = body_order))
leading_body <- topic %>% filter(!is.na(body_part)) %>%
  group_by(body_part) %>% summarise(estimate = sum(Weight), .groups = "drop") %>%
  slice_max(estimate, n = 1, with_ties = FALSE)
youngest_body <- body_heat %>% filter(age_display == "0-4") %>%
  slice_max(percent, n = 1, with_ties = FALSE)
p23 <- ggplot(body_heat, aes(x = age_display, y = body_display, fill = percent)) +
  geom_tile(color = "white", linewidth = .3) +
  scale_fill_gradient(low = "#F0F6FA", high = "#154360",
                      labels = function(x) paste0(x, "%")) +
  scale_y_discrete(labels = function(x) stringr::str_wrap(x, 22)) +
  labs(title = paste0(as.character(youngest_body$body_display),
                      " has the largest body-part share for ages 0-4"),
       x = "Age group (years)", y = "Primary body part", fill = "Within age group",
       caption = paste(caption_text, "Known age groups only. Each age column sums to 100%.",
                       "White cells have no observed cases.")) +
  theme(panel.grid = element_blank())

p23 <- p23 + labs(
  title = str_wrap(p23$labels$title, 85),
  caption = str_wrap(p23$labels$caption, 125))


# Question 24

# Plot 24: Choose the top five diagnoses using weights, then combine the rest.
diagnosis_age <- topic %>%
  mutate(age_display = factor(replace_na(as.character(age_group), "Not recorded"),
                              levels = c(age_levels, "Not recorded")),
         diagnosis_group = fct_lump_n(factor(replace_na(diagnosis, "Not recorded")),
                                      n = 5, w = Weight,
                                      other_level = "Other diagnoses",
                                      ties.method = "first")) %>%
  filter(!is.na(age_group)) %>%
  group_by(age_display, diagnosis_group) %>%
  summarise(estimate = sum(Weight), .groups = "drop")
p24 <- ggplot(diagnosis_age, aes(x = age_display, y = estimate, fill = diagnosis_group)) +
  geom_col(position = "fill", width = .75) +
  scale_y_continuous(labels = scales::label_percent()) +
  scale_fill_brewer(palette = "Set2") +
  labs(title = paste0(top_diagnoses$diagnosis[1],
                      " is the leading diagnosis overall, with a different mix by age"),
       x = "Age group (years)", y = "Share of estimated ER visits", fill = "Primary diagnosis",
       caption = paste(caption_text, "Top five diagnoses selected across all ages.",
                       "Known age groups only. Each bar sums to 100%.")) +
  theme(legend.position = "bottom") +
  guides(fill = guide_legend(nrow = 2, byrow = TRUE))

p24 <- p24 + labs(
  title = str_wrap(p24$labels$title, 85),
  caption = str_wrap(p24$labels$caption, 125))


# Question 25

# Plot 25: Calculate a separate weighted admission percentage for each age/sex group.
admission_age_sex <- admission_df %>%
  filter(!is.na(age_group), sex %in% c("Male", "Female")) %>%
  group_by(age_group, sex) %>%
  summarise(cases = n(), admitted_cases = sum(admitted == "yes"),
            estimate = sum(Weight),
            admission_percent = 100 * sum(Weight[admitted == "yes"]) / sum(Weight),
            .groups = "drop")
pooled_admission_age <- admission_df %>%
  filter(!is.na(age_group), sex %in% c("Male", "Female")) %>%
  group_by(age_group) %>%
  summarise(cases = n(),
            admission_percent = 100 * sum(Weight[admitted == "yes"]) / sum(Weight),
            .groups = "drop")
leading_admission_age <- pooled_admission_age %>% filter(cases >= 20) %>%
  slice_max(admission_percent, n = 1, with_ties = FALSE)
p25 <- ggplot(admission_age_sex, aes(x = age_group, y = admission_percent, fill = sex)) +
  geom_col(position = position_dodge(width = .8), width = .7) +
  scale_fill_manual(values = sex_colors) +
  scale_y_continuous(labels = function(x) paste0(x, "%"),
                     expand = expansion(mult = c(0, .1))) +
  labs(title = paste0("The ", leading_admission_age$age_group,
                      " age group has the highest pooled admission share"),
       x = "Age group (years)", y = "Estimated visits admitted (%)", fill = "Recorded sex",
       caption = paste(caption_text, "Admission includes transfer/observation. Known outcomes only.",
                       "Small groups are imprecise; see case counts in the notebook.")) +
  theme(legend.position = "bottom")

p25 <- p25 + labs(
  title = str_wrap(p25$labels$title, 85),
  caption = str_wrap(p25$labels$caption, 125))


# Question 26

# Plot 26: Retain the missing-place category and compare weighted totals.
location_sex <- topic %>% filter(sex %in% c("Male", "Female")) %>%
  mutate(location_display = replace_na(location, "Not recorded")) %>%
  group_by(sex, location_display) %>%
  summarise(estimate = sum(Weight), .groups = "drop")
location_order <- location_sex %>% group_by(location_display) %>%
  summarise(estimate = sum(estimate), .groups = "drop") %>%
  arrange(estimate) %>% pull(location_display)
location_sex <- location_sex %>%
  mutate(location_display = factor(location_display, levels = location_order))
leading_location <- location_summary %>% filter(!is.na(location)) %>%
  slice_max(estimate, n = 1, with_ties = FALSE)
p26 <- ggplot(location_sex, aes(x = location_display, y = estimate, fill = sex)) +
  geom_col() + coord_flip() + facet_wrap(~ sex) +
  scale_fill_manual(values = sex_colors) +
  scale_y_continuous(labels = scales::label_comma()) +
  scale_x_discrete(labels = function(x) stringr::str_wrap(x, 22)) +
  labs(title = paste0(leading_location$location,
                      " is the most common recorded place for soccer visits"),
       x = "Location", y = "Estimated ER visits", fill = "Recorded sex",
       caption = paste(caption_text, "Missing place is retained. Male/Female records only.")) +
  theme(legend.position = "none")

p26 <- p26 + labs(
  title = str_wrap(p26$labels$title, 85),
  caption = str_wrap(p26$labels$caption, 125))


# Question 27

# Plot 27: A visit can involve soccer and other products.
topic_long <- topic %>%
  pivot_longer(c(Product_1, Product_2, Product_3),
               names_to = "slot", values_to = "Product") %>%
  filter(!is.na(Product), Product != "0", !Product %in% codes) %>%
  distinct(year, CPSC_Case_Number, Product, .keep_all = TRUE) %>%
  left_join(products, by = "Product") %>%
  mutate(product = coalesce(product, paste0("Unmapped code ", Product)))
other_products <- topic_long %>%
  group_by(Product, product) %>%
  summarise(cases = n(), estimate = sum(Weight), .groups = "drop") %>%
  arrange(desc(estimate)) %>% slice_head(n = 10)
other_product_labels <- other_products %>%
  mutate(short_label = case_when(
    str_detect(product, "^Exercise") ~ "Exercise without equipment",
    str_detect(product, "^Ceilings and walls") ~ "Interior ceilings and walls",
    str_detect(product, "^Poles") ~ "Other poles",
    str_detect(product, "^Basketball") ~ "Basketball",
    str_detect(product, "^Football") ~ "Football",
    str_detect(product, "^Stairs") ~ "Stairs or steps",
    TRUE ~ product))
p27 <- ggplot(other_product_labels,
               aes(x = reorder(short_label, estimate), y = estimate)) +
  geom_col(fill = "#148F77") + coord_flip() +
  scale_x_discrete(labels = function(x) stringr::str_wrap(x, 36)) +
  scale_y_continuous(labels = scales::label_comma(), expand = expansion(mult = c(0, .1))) +
  labs(title = paste0("Leading other product: ", other_products$product[1]),
       x = "Other product", y = "Estimated soccer ER visits involving the product",
       caption = paste(caption_text, "A visit can involve several other products, counted once per visit/product.",
                       "Abbreviated labels; full product names appear in the table."))

p27 <- p27 + labs(
  title = str_wrap(p27$labels$title, 85),
  caption = str_wrap(p27$labels$caption, 125))
