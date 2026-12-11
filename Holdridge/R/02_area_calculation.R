#-------------------INFO--------------------------------------------------------
#calculates % area of each Holdridge Life Zone for contemporary raster. 
#calculates % area statewide, by island, by climate division, and 
#by elevation band 
#-------------------------------------------------------------------------------
# PACAKGES =====================================================================
#load required packages 
library(terra)
library(sf)
library(tidyverse)
#source for functions for area 
source("Holdridge/R/functions_area.R")

# DATA =========================================================================
#read in shps
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
climate_divisions <- st_read("Data/HI_ClimateDivisions/ClimDiv12_polygon_clip.shp")
elev_bands <- st_read("Data/elev_contours/elev_bands.shp")

#transform crs 
st_transform(elev_bands, "EPSG:4326")

#import contemporary holdridge classification
contemp_hold <- rast("output_data/holdridge_contemporary.tif")
#read in holdridge lookup key
hold_lookup <- read_csv("Data/Holdridge/holdridge_lookup.csv")

#CALCULATE STATS ==============================================================
#area calculation island zones contemporary
contemp_hold_islands <- summarize_zone_area(contemp_hold, islands, islands$Name, 
                                            islands$area_sq_km, "contemp")
#area calculation climate divisions contemporary
contemp_hold_clim_divs <- summarize_zone_area(contemp_hold, hi_clim_divs, 
                                              hi_clim_divs$Id, 
                                              hi_clim_divs$area_sqkm, "contemp")
#area calculation statewide 
contemp_hold_state <- summarize_state_area(contemp_hold, hawaii, "contemp")

#join HLZs to island zones 
contemp_hold_islands <- left_join(contemp_hold_islands, hold_lookup, 
                                  by = c("value" = "ID"))
#join HLZs to climate division zones
contemp_hold_clim_divs <- left_join(contemp_hold_clim_divs, hold_lookup, 
                                    by = c("value" = "ID"))
#join HLZs to statewide
contemp_hold_state <- left_join(contemp_hold_state, hold_lookup, 
                                by = c("value" = "ID"))

# area of HLZs by elevation group 
elev_0_300 <- calc_class_areas_by_poly(shp = elev_bands, 
                                       ID_column = "band", 
                                       ID_of_interest = "0-300", 
                                       raster = contemp_hold)
elev_300_1000 <- calc_class_areas_by_poly(shp = elev_bands, 
                                          ID_column = "band", 
                                          ID_of_interest = "300-1000", 
                                          raster = contemp_hold)
elev_1000_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                           ID_column = "band", 
                                           ID_of_interest = "1000-2200", 
                                           raster = contemp_hold)
elev_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                      ID_column = "band", 
                                      ID_of_interest = "2200", 
                                      raster = contemp_hold)
#all contemporary elevation stats 
contemp_elev_stats <- list(
  "0-300" = elev_0_300, 
  "300-1000" = elev_300_1000, 
  "1000-2200" = elev_1000_2200, 
  "2200" = elev_2200
)

# EXPORT =======================================================================
write.csv(contemp_hold_islands, 
          "Holdridge/results/hold_island_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_hold_clim_divs, 
          "Holdridge/results/hold_climdiv_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_hold_state, 
          "Holdridge/results/hold_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_elev_stats, 
          "Holdridge/results/hold_stats_elevation_contemporary.csv",
          row.names = FALSE)
