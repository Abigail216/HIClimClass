#--------INFO-------------------------------------------------------------------
# Functions for calculating area for all types of classification .tifs
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(exactextractr)
library(purrr)
library(dplyr)

#summarize area by zones function 
#name refers to the name of the zones (island names, elevation band, etc.)
#area_sqkm refers to the area field for the zones 
#suffix referes to if it is contemporary, or a future scenario 
#group refers to what type of of zone it is 
summarize_zone_area <- function(data, summary, name, area_sqkm, suffix, group) {
  summary$zone_name <- name
  summary$zone_area <- area_sqkm
  
  out <- exact_extract(
    data, summary,
    function(df) {
      df |>
        filter(!is.na(value)) |>
        group_by(zone_name, zone_area, value) |>
        summarise(area = round((sum(coverage_area) / 1e6), 4), .groups = "drop") |>
        mutate(pct_zone = round((100 * area / zone_area), 4))
    },
    coverage_area = TRUE,
    include_cols  = c("zone_name", "zone_area"),
    summarize_df  = TRUE,
    progress      = FALSE
  )
  
  out |>
    rename(!!paste0("", group) := zone_name,
           area_sq_km = zone_area,
           !!paste0("area_", suffix) := area,
           !!paste0("pct_",  suffix) := pct_zone)}

#function to summarize area 
summarize_state_area <- function(data, state, suffix) {
  out <- exact_extract( 
    data, state,
    coverage_area = TRUE
  )[[1]] |>
    filter(!is.na(value)) |>
    group_by(value) |>
    summarise(area = sum(coverage_area) / 1e6, .groups = "drop") |>
    mutate(
      area_sq_km = state$area_sq_km,
      pct_state  = 100 * area / area_sq_km
    ) |>
    select(value, area, pct_state)
  
  rename(out,
         "area_{suffix}" := area,
         "pct_state_{suffix}" := pct_state)}