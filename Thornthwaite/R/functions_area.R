#--------INFO-------------------------------------------------------------------
#functions for calculating area for Thornthwaite climate classes 
#-------------------------------------------------------------------------------
# PACAKGES =====================================================================
library(terra)

#function to calculate area for 1 group 
calc_class_areas <- function(thorn) { 
  areas <- terra::expanse(thorn, unit = "km", byValue = TRUE)
  
  key <- thorn_key
  
  out <- data.frame(
    class_code = areas$value, 
    class_name = key$class_label[match(areas$value, key$color_id)],
    area_km_2 = round(areas$area)
  )
  
  
  out$percent <- round(100 * out$area_km_2 / sum(out$area_km_2), 2)
  
  out
  
}

##function to calculate area by polygon
calc_class_areas_by_poly <- function(shp, ID_column, ID_of_interest, raster){
  poly <- shp %>% 
    dplyr::filter(!!rlang::sym(ID_column) == ID_of_interest)  
  mask <- terra::mask(raster, poly)
  areas <- calc_class_areas(mask)
  out <- areas %>%
    select(class_code, area_km_2, percent)
  
  out 
}