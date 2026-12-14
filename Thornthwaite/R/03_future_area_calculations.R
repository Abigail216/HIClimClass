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
source("R/functions_area.R")

#DATA ==========================================================================
#read in islands
state <- st_read("Data/HI_Statebounds_WGS84/hawaii_statebounds.shp")

#read in future climatologies
ssp126_mid_thorn <- rast("Thornthwaite/results/future/mid/MID_ssp126_thornthwaite_classification.tif")
ssp126_mid_thorn <- terra::rotate(ssp126_mid_thorn) 
ssp245_mid_thorn <- rast("Thornthwaite/results/future/mid/MID_ssp245_thornthwaite_classification.tif")
ssp245_mid_thorn <- terra::rotate(ssp245_mid_thorn) 
ssp370_mid_thorn <- rast("Thornthwaite/results/future/mid/MID_ssp370_thornthwaite_classification.tif")
ssp370_mid_thorn <- terra::rotate(ssp370_mid_thorn) 
ssp585_mid_thorn <- rast("Thornthwaite/results/future/mid/MID_ssp585_thornthwaite_classification.tif")
ssp585_mid_thorn <- terra::rotate(ssp585_mid_thorn) 
ssp126_end_thorn <- rast("Thornthwaite/results/future/end/END_ssp126_thornthwaite_classification.tif")
ssp126_end_thorn <- terra::rotate(ssp126_end_thorn) 
ssp245_end_thorn <- rast("Thornthwaite/results/future/end/END_ssp245_thornthwaite_classification.tif")
ssp245_end_thorn <- terra::rotate(ssp245_end_thorn)
ssp370_end_thorn <- rast("Thornthwaite/results/future/end/END_ssp370_thornthwaite_classification.tif")
ssp370_end_thorn <- terra::rotate(ssp370_end_thorn)
ssp585_end_thorn <- rast("Thornthwaite/results/future/end/END_ssp585_thornthwaite_classification.tif")
ssp585_end_thorn <- terra::rotate(ssp585_end_thorn) 

# create thornthwaite lookup table 
thorn_lookup <- read.csv("Data/Thornthwaite/classes_lookup.csv")

#CALCULATE STATS ===============================================================
#mid-century ssp126
ssp126_mid_thorn_statewide_stats <- summarize_state_area(ssp126_mid_thorn, state, "")
ssp126_mid_thorn_statewide_stats <- left_join(ssp126_mid_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                             select("class_label", "color_id"),
                                           by = join_by("value" == "color_id"))
#mid-century ssp245
ssp245_mid_thorn_statewide_stats <- summarize_state_area(ssp245_mid_thorn, state, "")
ssp245_mid_thorn_statewide_stats <- left_join(ssp245_mid_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#mid-century ssp370
ssp370_mid_thorn_statewide_stats <- summarize_state_area(ssp370_mid_thorn, state, "")
ssp370_mid_thorn_statewide_stats <- left_join(ssp370_mid_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#mid-century ssp585 
ssp585_mid_thorn_statewide_stats <- summarize_state_area(ssp585_mid_thorn, state, "")
ssp585_mid_thorn_statewide_stats <- left_join(ssp585_mid_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#end-of-century ssp126
ssp126_end_thorn_statewide_stats <- summarize_state_area(ssp126_end_thorn, state, "")
ssp126_end_thorn_statewide_stats <- left_join(ssp126_end_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#end-of-century ssp245
ssp245_end_thorn_statewide_stats <- summarize_state_area(ssp245_end_thorn, state, "")
ssp245_end_thorn_statewide_stats <- left_join(ssp245_end_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#end-of-century ssp370
ssp370_end_thorn_statewide_stats <- summarize_state_area(ssp370_end_thorn, state, "")
ssp370_end_thorn_statewide_stats <- left_join(ssp370_end_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#end-of-century ssp585
ssp585_end_thorn_statewide_stats <- summarize_state_area(ssp585_end_thorn, state, "")
ssp585_end_thorn_statewide_stats <- left_join(ssp585_end_thorn_statewide_stats, 
                                              thorn_lookup %>% 
                                                select("class_label", "color_id"),
                                              by = join_by("value" == "color_id"))
#all future ssp statewide stats 
all_ssp_stats <- list(ssp126_mid_thorn_statewide_stats,
                ssp245_mid_thorn_statewide_stats, 
                ssp370_mid_thorn_statewide_stats, 
                ssp585_mid_thorn_statewide_stats,
                ssp126_end_thorn_statewide_stats, 
                ssp245_end_thorn_statewide_stats, 
                ssp370_end_thorn_statewide_stats, 
                ssp585_end_thorn_statewide_stats)

#EXPORT ======================================================================
openxlsx::write.xlsx(all_ssp_stats, file = 
                       "Thornthwaite/results/thorn_statewide_stats_future.xlsx", overwrite = TRUE)
