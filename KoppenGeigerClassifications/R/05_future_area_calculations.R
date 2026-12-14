#-------------------INFO--------------------------------------------------------
#calculates area for future predictions for Koppen-Gieger classes 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)
library(dpylr)
#source for functions for area
source("R/functions_area.R")

#DATA ==========================================================================
#read in islands
hawaii <- st_read("Data/HI_Statebounds_WGS84/hawaii_statebounds.shp")

#read in future HLZs 
#mid-century
ssp126_mid_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp126_mid_kgc.tif")
ssp245_mid_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp245_mid_kgc.tif")
ssp370_mid_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp370_mid_kgc.tif")
ssp585_mid_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp585_mid_kgc.tif")
#end-of-century
ssp126_end_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp126_end_kgc.tif")
ssp245_end_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp245_end_kgc.tif")
ssp370_end_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp370_end_kgc.tif")
ssp585_end_kg <- rast("KoppenGeigerClassifications/results/classifications/all/ssp585_end_kgc.tif")

#read in holdridge lookup key
kg_lookup <- read_csv("KoppenGeigerClassifications/results/classifications/all/kgc_lookup.csv")

#CALCULATE STATS ===============================================================
#mid-century 
ssp126_mid_kg_stats <- summarize_state_area(ssp126_mid_kg, hawaii, "")
ssp126_mid_kg_stats <- left_join(ssp126_mid_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp245_mid_kg_stats <- summarize_state_area(ssp245_mid_kg, hawaii, "")
ssp245_mid_kg_stats <- left_join(ssp245_mid_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp370_mid_kg_stats <- summarize_state_area(ssp370_mid_kg, hawaii, "")
ssp370_mid_kg_stats <- left_join(ssp370_mid_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp585_mid_kg_stats <- summarize_state_area(ssp585_mid_kg, hawaii, "")
ssp585_mid_kg_stats <- left_join(ssp585_mid_kg_stats, kg_lookup, by = c("value" = "class_code"))

#end-of-century
ssp126_end_kg_stats <- summarize_state_area(ssp126_end_kg, hawaii, "")
ssp126_end_kg_stats <- left_join(ssp126_end_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp245_end_kg_stats <- summarize_state_area(ssp245_end_kg, hawaii, "")
ssp245_end_kg_stats <- left_join(ssp245_end_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp370_end_kg_stats <- summarize_state_area(ssp370_end_kg, hawaii, "")
ssp370_end_kg_stats <- left_join(ssp370_end_kg_stats, kg_lookup, by = c("value" = "class_code"))

ssp585_end_kg_stats <- summarize_state_area(ssp585_end_kg, hawaii, "")
ssp585_end_kg_stats <- left_join(ssp585_end_kg_stats, kg_lookup, by = c("value" = "class_code"))

all_ssp_stats_statewide_kg <- list(ssp126_mid_kg_stats,
                ssp245_mid_kg_stats, 
                ssp370_mid_kg_stats, 
                ssp585_mid_kg_stats,
                ssp126_end_kg_stats, 
                ssp245_end_kg_stats, 
                ssp370_end_kg_stats, 
                ssp585_end_kg_stats)

#EXPORT ========================================================================
openxlsx::write.xlsx(all_ssp_stats_statewide_kg, 
                     file = "KoppenGeigerClassifications/results/kg_statewide_stats_future.xlsx", 
                     overwrite = TRUE)
