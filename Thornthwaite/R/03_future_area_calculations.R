#-------------------INFO--------------------------------------------------------
#calculates area for future predictions for Thornthwaite climate classes 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
#load required packages
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)
#source for functions for area 
source("Thornthwaite/R/functions_area.R")

#DATA ==========================================================================
#read in islands
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")
st_transform(islands, "EPSG:4326")

#read in future climatologies
ssp126_mid_thorn <- rast("Data/Thornthwaite/MID_ssp126_thornthwaite_classification.tif")

ssp245_mid_thorn <- rast("Data/Thornthwaite/MID_ssp245_thornthwaite_classification.tif")

ssp370_mid_thorn <- rast("Data/Thornthwaite/MID_ssp370_thornthwaite_classification.tif")

ssp585_mid_thorn <- rast("Data/Thornthwaite/MID_ssp585_thornthwaite_classification.tif")

ssp126_end_thorn <- rast("Data/Thornthwaite/END_ssp126_thornthwaite_classification.tif")

ssp245_end_thorn <- rast("Data/Thornthwaite/END_ssp245_thornthwaite_classification.tif")

ssp370_end_thorn <- rast("Data/Thornthwaite/END_ssp370_thornthwaite_classification.tif")

ssp585_end_thorn <- rast("Data/Thornthwaite/END_ssp585_thornthwaite_classification.tif")

# create thornthwaite key 
thorn_key <- read.csv("Data/Thornthwaite/classes_lookup.csv")

# reproject 
all_ssp <- list(ssp126_mid_thorn,
                ssp245_mid_thorn, 
                ssp370_mid_thorn, 
                ssp585_mid_thorn,
                ssp126_end_thorn, 
                ssp245_end_thorn, 
                ssp370_end_thorn, 
                ssp585_end_thorn)
lapply(all_ssp, project, "EPSG:4326", method = "near")

#CALCULATE STATS ===============================================================
all_ssp_stats_statewide <- lapply(all_ssp, calc_class_areas)

#EXPORT ======================================================================
openxlsx::write.xlsx(all_ssp_stats_statewide, file = 
                       "Holdridge/results/thorn_statewide_stats_future.xlsx", overwrite = TRUE)