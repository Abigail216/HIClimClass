#-------------------INFO--------------------------------------------------------
#calculates area for future predictions for Holdridge Life Zones (HLZs)
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)
#source for functions for area
source("R/functions_area.R")

#DATA ==========================================================================
#read in islands
hawaii <- st_read("Data/HI_Statebounds_WGS84/hawaii_statebounds.shp")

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

#read in holdridge lookup key
hold_lookup <- read_csv("Data/Holdridge/holdridge_lookup.csv")

#CALCULATE STATS ===============================================================
#mid-century
ssp126_mid_hold <- summarize_state_area(ssp126_mid_hold, hawaii, "mid_ssp126")
ssp126_mid_hold <- left_join(ssp126_mid_hold, hold_lookup, by = c("value" = "ID"))

ssp245_mid_hold <- summarize_state_area(ssp245_mid_hold, hawaii, "mid_ssp245")
ssp245_mid_hold <- left_join(ssp245_mid_hold, hold_lookup, by = c("value" = "ID"))

ssp370_mid_hold <- summarize_state_area(ssp370_mid_hold, hawaii, "mid_ssp370")
ssp370_mid_hold <- left_join(ssp370_mid_hold, hold_lookup, by = c("value" = "ID"))

ssp585_mid_hold <- summarize_state_area(ssp585_mid_hold, hawaii, "mid_ssp585")
ssp585_mid_hold <- left_join(ssp585_mid_hold, hold_lookup, by = c("value" = "ID"))

#end-of-century
ssp126_end_hold <- summarize_state_area(ssp126_end_hold, hawaii, "end_ssp126")
ssp126_end_hold <- left_join(ssp126_end_hold, hold_lookup, by = c("value" = "ID"))

ssp245_end_hold <- summarize_state_area(ssp245_end_hold, hawaii, "end_ssp245")
ssp245_end_hold <- left_join(ssp245_end_hold, hold_lookup, by = c("value" = "ID"))

ssp370_end_hold <- summarize_state_area(ssp370_end_hold, hawaii, "end_ssp370")
ssp370_end_hold <- left_join(ssp370_end_hold, hold_lookup, by = c("value" = "ID"))

ssp585_end_hold <- summarize_state_area(ssp585_end_hold, hawaii, "end_ssp585")
ssp585_end_hold <- left_join(ssp585_end_hold, hold_lookup, by = c("value" = "ID"))

all_ssp <- list(ssp126_mid_hold,
                ssp245_mid_hold, 
                ssp370_mid_hold, 
                ssp585_mid_hold,
                ssp126_end_hold, 
                ssp245_end_hold, 
                ssp370_end_hold, 
                ssp585_end_hold)

#EXPORT ========================================================================
openxlsx::write.xlsx(all_ssp_stats_statewide, 
                     file = "results/hold_statewide_stats_future.xlsx", 
                     overwrite = TRUE)