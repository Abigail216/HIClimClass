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
contemp_koppen <- rast("KoppenGeigerClassifications/results/classifications/all/contemporary_kgc.tif")
#read in holdridge lookup table 
koppen_lookup <- read_csv("KoppenGeigerClassifications/results/classifications/all/kgc_lookup.csv")

#CALCULATE STATS ==============================================================
#area calculation island zones contemporary
contemp_islands <- summarize_zone_area(contemp_koppen, islands, islands$Name, 
                                            islands$area_sq_km, "contemp", "island")
#area calculation climate divisions contemporary
contemp_clim_divs <- summarize_zone_area(contemp_koppen, climate_divisions, 
                                              climate_divisions$Id, 
                                              climate_divisions$area_sqkm, "contemp", 
                                              "climate division")
#area calculation climate divisions contemporary
contemp_elev_bands <- summarize_zone_area(contemp_koppen, elev_bands, 
                                               elev_bands$band, 
                                               elev_bands$area_km2, "contemp", 
                                               "elevation band")
#area calculation statewide 
contemp_state <- summarize_state_area(contemp_koppen, hi_statebounds, "contemp")

#join HLZs to island zones area 
contemp_islands <- left_join(contemp_islands, koppen_lookup, 
                                  by = c("value" = "class_code"))
#join HLZs to climate division zones area 
contemp_clim_divs <- left_join(contemp_clim_divs, koppen_lookup, 
                                    by = c("value" = "class_code"))
#join HLZs to statewide area 
contemp_state <- left_join(contemp_state, koppen_lookup, 
                                by = c("value" = "class_code"))
#join HLZs to statewide area 
contemp_elev_bands <- left_join(contemp_elev_bands, koppen_lookup, 
                                     by = c("value" = "class_code"))

# EXPORT =======================================================================
write.csv(contemp_islands, 
          "KoppenGeigerClassifications/results/island_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_clim_divs, 
          "KoppenGeigerClassifications/results/climdiv_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_state, 
          "KoppenGeigerClassifications/results/state_stats_contemporary.csv",
          row.names = FALSE)
write.csv(contemp_elev_bands, 
          "KoppenGeigerClassifications/results/elevation_stats_contemporary.csv",
          row.names = FALSE)
