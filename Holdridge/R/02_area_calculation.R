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
hi_statebounds <- st_read("Data/HI_Statebounds_WGS84/hawaii_statebounds.shp")
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
climate_divisions <- st_read("Data/HI_ClimateDivisions/ClimDiv12_polygon_clip.shp")
elev_bands <- st_read("Data/elevation_polygons/elev_bands.shp")

#import contemporary holdridge classification
contemp_hold <- rast("Data/holdridge_contemporary.tif")
#read in holdridge lookup table 
hold_lookup <- read_csv("Data/Holdridge/holdridge_lookup.csv")

#CALCULATE STATS ==============================================================
#area calculation island zones contemporary
contemp_hold_islands <- summarize_zone_area(contemp_hold, islands, islands$Name, 
                                            islands$area_sq_km, "contemp", "island")
#area calculation climate divisions contemporary
contemp_hold_clim_divs <- summarize_zone_area(contemp_hold, hi_clim_divs, 
                                              hi_clim_divs$Id, 
                                              hi_clim_divs$area_sqkm, "contemp", 
                                              "climate division")
#area calculation climate divisions contemporary
contemp_hold_elev_bands <- summarize_zone_area(contemp_hold, elev_bands, 
                                              hi_clim_divs$Id, 
                                              hi_clim_divs$area_sqkm, "contemp", 
                                              "elevation band")
#area calculation statewide 
contemp_hold_state <- summarize_state_area(contemp_hold, hi_statebounds, "contemp")

#join HLZs to island zones area 
contemp_hold_islands <- left_join(contemp_hold_islands, hold_lookup, 
                                  by = c("value" = "ID"))
#join HLZs to climate division zones area 
contemp_hold_clim_divs <- left_join(contemp_hold_clim_divs, hold_lookup, 
                                    by = c("value" = "ID"))
#join HLZs to statewide area 
contemp_hold_state <- left_join(contemp_hold_state, hold_lookup, 
                                by = c("value" = "ID"))
#join HLZs to statewide area 
contemp_hold_elev_bands <- left_join(contemp_hold_elev_bands, hold_lookup, 
                                by = c("value" = "ID"))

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
