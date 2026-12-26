## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>"
)

## ----setup--------------------------------------------------------------------
library(restaurabee)

## ----composite-id, eval = FALSE-----------------------------------------------
# interaction_data$sample_unit <- paste(
#   interaction_data$date,
#   interaction_data$site,
#   interaction_data$transect,
#   interaction_data$plot,
#   interaction_data$subplot,
#   sep = "_"
# )

## ----clean-identifiers, eval = FALSE------------------------------------------
# interaction_data <- restaurabee:::check_data(
#   interaction_data,
#   clean_names = TRUE
# )

## ----input-data---------------------------------------------------------------
interaction_data <- data.frame(
  plant_species = c(
    "Plant_A", "Plant_A", "Plant_A", "Plant_A", "Plant_A",
    "Plant_B", "Plant_B", "Plant_B",
    "Plant_C", "Plant_C", "Plant_C", "Plant_C", "Plant_C",
    "Plant_D", "Plant_D", "Plant_D", "Plant_D",
    "Plant_E", "Plant_E", "Plant_E", "Plant_E",
    "Plant_F", "Plant_F"
  ),
  bee_species = c(
    "Bee_1", "Bee_1", "Bee_2", "Bee_2", "Bee_3",
    "Bee_1", "Bee_1", "Bee_2",
    "Bee_2", "Bee_2", "Bee_2", "Bee_3", "Bee_4",
    "Bee_3", "Bee_4", "Bee_4", "Bee_5",
    "Bee_1", "Bee_4", "Bee_5", "Bee_5",
    "Bee_2", "Bee_5"
  ),
  sample_unit = c(
    "S1", "S2", "S2", "S3", "S4",
    "S1", "S5", "S5",
    "S2", "S3", "S6", "S6", "S7",
    "S4", "S7", "S8", "S8",
    "S5", "S9", "S9", "S10",
    "S6", "S10"
  )
)

interaction_data

## ----run-workflow-------------------------------------------------------------
result <- restaurabee(interaction_data)

## ----output-names-------------------------------------------------------------
names(result)

## ----display-results, eval = FALSE--------------------------------------------
# print(result)
# summary(result)

## ----metadata-----------------------------------------------------------------
result$metadata

## ----interaction-matrix-------------------------------------------------------
result$interaction_matrix

## ----iip----------------------------------------------------------------------
result$IIP

## ----d-prime------------------------------------------------------------------
result$d_prime$plant_dprime
result$d_prime$bee_dprime

## ----prioritization-----------------------------------------------------------
result$prioritization

## ----custom-weights-----------------------------------------------------------
custom_weights <- c(
  abundance = 0.20,
  specialization = 0.40,
  connectivity = 0.20,
  frequency = 0.20
)

custom_result <- restaurabee(
  interaction_data,
  weights = custom_weights,
  threshold = 0.70,
  ties = "include",
  network_indices = NULL
)

custom_result$settings

## ----selected-species---------------------------------------------------------
result$selected_species

## ----custom-selection---------------------------------------------------------
custom_result$selected_species

## ----accumulation-curve-------------------------------------------------------
result$diagnostics$ipr_accumulation$curve

## ----accumulation-thresholds--------------------------------------------------
result$diagnostics$ipr_accumulation$thresholds

## ----other-thresholds---------------------------------------------------------
accumulation <- ipr_accumulation(
  result$prioritization,
  thresholds = c(0.60, 0.75, 0.95),
  ties = result$settings$ties
)

accumulation$thresholds

## ----component-correlations---------------------------------------------------
associations <- result$diagnostics$component_correlations

associations$correlation_matrix
associations$pairwise

## ----constant-components------------------------------------------------------
associations$constant_components
associations$n_plants

## ----standalone-correlations, eval = FALSE------------------------------------
# associations <- component_correlations(result$prioritization)

## ----omission-weights---------------------------------------------------------
omission <- result$diagnostics$component_omission

omission$scenario_weights

## ----omission-summary---------------------------------------------------------
omission$summary[, c(
  "scenario",
  "spearman_vs_reference",
  "kendall_vs_reference",
  "mean_absolute_rank_change",
  "n_selected",
  "jaccard",
  "status"
)]

## ----omission-full-summary----------------------------------------------------
omission$summary

## ----standalone-omission, eval = FALSE----------------------------------------
# omission <- component_omission(
#   result$prioritization,
#   weights = result$settings$weights,
#   threshold = result$settings$threshold,
#   ties = result$settings$ties,
#   tie_break = "input"
# )

## ----scenario-weights---------------------------------------------------------
result$sensitivity$scenario_weights

## ----custom-scenarios---------------------------------------------------------
custom_result$sensitivity$scenario_weights

## ----sensitivity--------------------------------------------------------------
result$sensitivity$correlation_matrix

## ----skip-diagnostics---------------------------------------------------------
result_without_diagnostics <- restaurabee(
  interaction_data,
  diagnostics = FALSE
)

is.null(result_without_diagnostics$diagnostics)

## ----network-metrics----------------------------------------------------------
result$network_metrics

## ----custom-network-metrics---------------------------------------------------
network_result <- restaurabee(
  interaction_data,
  network_indices = c("connectance", "H2")
)

network_result$network_metrics

## ----broader-network-metrics, eval = FALSE------------------------------------
# broader_result <- restaurabee(
#   interaction_data,
#   network_indices = "ALLBUTDD",
#   seed = 123
# )

## ----bee-coverage-------------------------------------------------------------
if (!is.null(result$selected_species)) {
  coverage <- pollinator_coverage(
    plant_species = result$selected_species$plant_species,
    interaction_matrix = result$interaction_matrix
  )

  coverage
}

## ----bootstrap----------------------------------------------------------------
bootstrap_result <- bootstrap_priority(
  interaction_data,
  n_boot = 50,
  weights = result$settings$weights,
  threshold = result$settings$threshold,
  ties = result$settings$ties,
  seed = 123
)

## ----grouped-bootstrap, eval = FALSE------------------------------------------
# # site_unit identifies the same physical subplot across visits.
# interaction_data$site_unit <- paste(
#   interaction_data$site,
#   interaction_data$plot,
#   interaction_data$subplot,
#   sep = "_"
# )
# 
# grouped_bootstrap <- bootstrap_priority(
#   interaction_data,
#   resample_unit = "site_unit",
#   n_boot = 1000,
#   seed = 123
# )

## ----bootstrap-diagnostics----------------------------------------------------
bootstrap_result$diagnostics

## ----bootstrap-summary--------------------------------------------------------
bootstrap_result$summary

## ----bootstrap-set-size-------------------------------------------------------
bootstrap_result$set_size$summary
bootstrap_result$set_size$frequencies

