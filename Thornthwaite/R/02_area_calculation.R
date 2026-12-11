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
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
climate_divisions <- st_read("Data/HI_ClimateDivisions/ClimDiv12_polygon_clip.shp")
elev_bands <- st_read("Data/elevation_polygons/elev_bands.shp")

#transform crs 
st_transform(elev_bands, "EPSG:4326")

#read in contemporary climatologies for holdridge 
contemporary_thorn <- rast("data/Thornthwaite/Contemporary_thornthwaite_classification.tif")
#read in look up key 
thorn_key <- read.csv("data/Thornthwaite/classes_lookup.csv")

#CALCULATE STATS ==============================================================
#calculate area of each kg class (entire state)
thorn_class_areas <- calc_class_areas(contemporary_thorn)

#calculate area of each kg class by island 
kauai <- calc_class_areas_by_poly(shp = islands, 
                                  ID_column = "Name", 
                                  ID_of_interest = "Kauai", 
                                  raster = contemporary_thorn)
oahu <- calc_class_areas_by_poly(shp = islands, 
                                 ID_column = "Name", 
                                 ID_of_interest = "O'ahu", 
                                 raster = contemporary_thorn)
molokai <- calc_class_areas_by_poly(shp = islands, 
                                    ID_column = "Name", 
                                    ID_of_interest = "Moloka'i", 
                                    raster = contemporary_thorn)
maui <- calc_class_areas_by_poly(shp = islands, 
                                 ID_column = "Name", 
                                 ID_of_interest = "Maui", 
                                 raster = contemporary_thorn)
lanai <- calc_class_areas_by_poly(shp = islands, 
                                  ID_column = "Name", 
                                  ID_of_interest = "Lana'i", 
                                  raster = contemporary_thorn)
hawaii <- calc_class_areas_by_poly(shp = islands, 
                                   ID_column = "Name", 
                                   ID_of_interest = "Hawai'i", 
                                   raster = contemporary_thorn)
island_stats <- list(
  "Kaua'i" = kauai, 
  "O'ahu" = oahu, 
  "Moloka'i" = molokai, 
  "Maui" = maui, 
  "Lana'i" = lanai, 
  "Hawai'i" = hawaii
)

#calculate area of each kg class by climate division 
climdiv_list <- 1:12
climdiv_stats <- lapply(climdiv_list, calc_class_areas_by_poly, 
                        shp = climate_divisions, ID_column = "gridcode", 
                        raster = contemporary_thorn)

#calculate area of each kg class by elevation band 
elev_0_300 <- calc_class_areas_by_poly(shp = elev_bands, 
                                       ID_column = "band", 
                                       ID_of_interest = "0-300", 
                                       raster = contemporary_thorn)
elev_300_1000 <- calc_class_areas_by_poly(shp = elev_bands, 
                                          ID_column = "band", 
                                          ID_of_interest = "300-1000", 
                                          raster = contemporary_thorn)
elev_1000_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                           ID_column = "band", 
                                           ID_of_interest = "1000-2200", 
                                           raster = contemporary_thorn)
elev_2200 <- calc_class_areas_by_poly(shp = elev_bands, 
                                      ID_column = "band", 
                                      ID_of_interest = "2200", 
                                      raster = contemporary_thorn)
elev_stats <- list(
  "0-300" = elev_0_300, 
  "300-1000" = elev_300_1000, 
  "1000-2200" = elev_1000_2200, 
  "2200" = elev_2200
)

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
