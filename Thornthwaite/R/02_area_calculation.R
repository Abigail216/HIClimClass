#-------------------INFO--------------------------------------------------------
#calculates % area of each Thornthwaite class for contemporary raster. 
#calculates % area statewide, by island, by climate division, and 
#by elevation band 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
#load required packages 
library(terra)
library(sf)
library(tidyverse)
#source for functions for area 
source("Thornthwaite/R/functions_area.R")

#DATA ==========================================================================
#read in shps
hi_statebounds <- st_read("Data/HI_Statebounds_WGS84/hawaii_statebounds.shp")
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
climate_divisions <- st_read("Data/HI_Clim_Divs/Hawaii_Climate_Divs.shp")
elev_bands <- st_read("Data/elevation_polygons/elev_bands.shp")

#read in contemporary thornthwaite classifications  
contemporary_thorn <- rast("data/Thornthwaite/Contemporary_thornthwaite_classification.tif")
#read in lookup table 
thorn_lookup <- read.csv("data/Thornthwaite/classes_lookup.csv")

#CALCULATE STATS ==============================================================
#calculate area of each thornthwaite class (entire state)
thorn_class_areas <- summarize_state_area(contemporary_thorn, hi_statebounds, 
                                          "contemp")
thorn_class_areas <- left_join(thorn_class_areas, thorn_lookup %>% 
                            select("class_label", "color_id"),
                          by = join_by("value" == "color_id"))

#calculate area of each thornthwaite class by island 
island_stats <- summarize_zone_area(contemporary_thorn, islands, islands$Name, 
                                    islands$area_sq_km, "contemp", "island")
island_stats <- left_join(island_stats, thorn_lookup %>% 
                            select("class_label", "color_id"),
                          by = join_by("value" == "color_id"))

#calculate area of each thornthwaite class by climate division 
clim_div_stats <- summarize_zone_area(contemporary_thorn, climate_divisions, 
                                      climate_divisions$Id, 
                                      climate_divisions$area_sqkm, "contemp", 
                                      "climate division")
clim_div_stats <- left_join(clim_div_stats, thorn_lookup %>% 
                              select("class_label", "color_id"), 
                            by = join_by("value" == "color_id"))

#calculate area of each thornthwaite class by elevation band 
elev_stats <- summarize_zone_area(contemporary_thorn, elev_bands, elev_bands$band,
                                  elev_bands$area_km2, "contemp", "elevation band")
elev_stats <- left_join(elev_stats, thorn_lookup %>% 
                              select("class_label", "color_id"), 
                            by = join_by("value" == "color_id"))

#EXPORT =======================================================================
write.csv(island_stats, 
          "Thornthwaite/results/thorn_island_stats_contemporary.csv",
          row.names = FALSE)
write.csv(climdiv_stats, 
          "Thornthwaite/results/thorn_climdiv_stats_contemporary.csv",
          row.names = FALSE)
write.csv(elev_stats, 
          "Thornthwaite/results/thorn_elev_stats_contemporary.csv",
          row.names = FALSE)
write.csv(thorn_class_areas, 
          "Thornthwaite/results/thorn_stats_contemporary.csv",
          row.names = FALSE)
