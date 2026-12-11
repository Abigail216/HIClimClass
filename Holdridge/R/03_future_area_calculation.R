#-------------------INFO--------------------------------------------------------
#calculates area for future predictions for Holdridge Life Zones (HLZs)
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)
#source for functions for area
source("Holdridge/R/functions_area.R")

#DATA ==========================================================================
#read in islands
islands <- st_read("Data/hawaii_coastline_WGS84_shp/coastline_hawaii_WGS84.shp")

#read in future HLZs 
#mid-century
ssp126_mid_hold <- rast("Data/Holdridge/holdridge_mid_SSP126.tif")
ssp245_mid_hold <- rast("Data/Holdridge/holdridge_mid_SSP245.tif")
ssp370_mid_hold <- rast("Data/Holdridge/holdridge_mid_SSP370.tif")
ssp585_mid_hold <- rast("Data/Holdridge/holdridge_mid_SSP585.tif")
#end-of-century
ssp126_end_hold <- rast("Data/Holdridge/holdridge_end_SSP126.tif")
ssp245_end_hold <- rast("Data/Holdridge/holdridge_end_SSP245.tif")
ssp370_end_hold <- rast("Data/Holdridge/holdridge_end_SSP370.tif")
ssp585_end_hold <- rast("Data/Holdridge/holdridge_end_SSP585.tif")

all_ssp <- list(ssp126_mid_hold,
                ssp245_mid_hold, 
                ssp370_mid_hold, 
                ssp585_mid_hold,
                ssp126_end_hold, 
                ssp245_end_hold, 
                ssp370_end_hold, 
                ssp585_end_hold)
#read in holdridge lookup key
hold_lookup <- read_csv("Data/Holdridge/holdridge_lookup.csv")

#CALCULATE STATS ===============================================================
all_ssp_stats_statewide <- lapply(all_ssp, calc_class_areas)

#EXPORT ========================================================================
openxlsx::write.xlsx(all_ssp_stats_statewide, 
                     file = "results/hold_statewide_stats_future.xlsx", 
                     overwrite = TRUE)