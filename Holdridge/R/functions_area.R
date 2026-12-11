#--------INFO-------------------------------------------------------------------
#functions for calculating area for Holdridge Life Zones (HLZs)
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(exactextractr)
library(purrr)
#summarize area by zones function 
summarize_zone_area <- function(data, summary, name, area_sqkm, suffix) {
  summary$zone_name <- name
  summary$zone_area <- area_sqkm
  
  out <- exact_extract(
    data, summary,
    function(df) {
      df |>
        filter(!is.na(value)) |>
        group_by(zone_name, zone_area, value) |>
        summarise(area = sum(coverage_area) / 1e6, .groups = "drop") |>
        mutate(pct_zone = 100 * area / zone_area)
    },
    coverage_area = TRUE,
    include_cols  = c("zone_name", "zone_area"),
    summarize_df  = TRUE,
    progress      = FALSE
  )
  
  out |>
    rename(Name = zone_name,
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
      area_sq_km = hawaii$area_sq_km,
      pct_state  = 100 * area / area_sq_km
    ) |>
    select(value, area, pct_state)
  
  rename(out,
         "area_{suffix}" := area,
         "pct_state_{suffix}" := pct_state)}

#function to calculate area by polygon 
calc_class_areas_by_poly <- function(shp, ID_column, ID_of_interest, raster){
  poly <- shp %>% 
    dplyr::filter(!!rlang::sym(ID_column) == ID_of_interest)  
  mask <- terra::mask(raster, poly)
  areas <- calc_class_areas(mask)
  out <- areas %>%
    select(class_code, area_km_2, percent)
  
  out 
}

# calculate area of each hold class (statewide)
calc_class_areas <- function(hold) { 
  areas <- terra::expanse(hold, unit = "km", byValue = TRUE)
  
  key <- hold_key
  
  out <- data.frame(
    class_code = areas$value, 
    class_name = key$label[match(areas$value, key$ID)],
    area_km_2 = round(areas$area)
  )
  
  out$percent <- round(100 * out$area_km_2 / sum(out$area_km_2), 2)
  
  out
  
}