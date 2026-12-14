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
source("R/functions_area.R")
# DATA =========================================================================
#read in shps
hi_statebounds <- st_read("GIS_Layers/HI_Statebounds_WGS84/hawaii_statebounds.shp")
islands <- st_read("GIS_Layers/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
climate_divisions <- st_read("GIS_Layers/HI_Clim_Divs/Hawaii_Climate_Divs.shp")
elev_bands <- st_read("GIS_Layers/elevation_polygons/elev_bands.shp")

#import contemporary holdridge classification
contemp_hold <- rast("Holdridge/data/holdridge_contemporary.tif")
#read in holdridge lookup table 
hold_lookup <- read_csv("Holdridge/data/holdridge_contemporary_lookup.csv")

#CALCULATE STATS ==============================================================
#area calculation island zones contemporary
contemp_hold_islands <- summarize_zone_area(contemp_hold, islands, islands$Name, 
                                            islands$area_sq_km, "contemp", "island")
#area calculation climate divisions contemporary
contemp_hold_clim_divs <- summarize_zone_area(contemp_hold, climate_divisions, 
                                              climate_divisions$Id, 
                                              climate_divisions$area_sqkm, "contemp", 
                                              "climate division")
#area calculation elevation bands contemporary
contemp_hold_elev_bands <- summarize_zone_area(contemp_hold, elev_bands, 
                                              elev_bands$band, 
                                              elev_bands$area_km2, "contemp", 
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
write.csv(contemp_hold_elev_bands, 
          "Holdridge/results/hold_stats_elevation_contemporary.csv",
          row.names = FALSE)
