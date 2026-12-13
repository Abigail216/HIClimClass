#--------INFO-------------------------------------------------------------------
# This script classifies each climate dataset into 3-letter Koppen-Geiger 
# classes and saves a .tif and .png for each to results/classifications/all
# 
# Datasets: 
#   legacy - legacy monthly climatologies (12 single month files for 
#   temperature, and 12 for precipitation)
#   contemporary - contemporary monthly climatologies (12 single month files for 
#   temperature, and 12 for precipitation)
#   future - multi-model ensemble means for SSP1-2.6, SSP2-4.5, SSP3-7.0, and 
#   SSP5-8.5 for mid- and end-of-century (one 12-layer file for temperature and 
#   one 12-layer file for precipitation per scenario)
#
# Run first for the Koppen-Geiger workflow, followed by 02_convert.R, then 
# 03_difference.R, which read the .tif files saved here
#-------------------------------------------------------------------------------
# PACKAGES =====================================================================
library(terra)
library(tmap)
library(macroBiome)
#functions source 
source("KoppenGeigerClassifications/R/functions_classify.R")
dir.create("KoppenGeigerClassifications/results/classifications/all", 
           recursive = TRUE, showWarnings = FALSE)

# 3-LETTER CLASSES =============================================================
# legacy climatologies 
legacy_temp <- load_source("KoppenGeigerClassifications/data/temperature/legacy",
                            "legacy_climatology_mean_air_temperature_mean_monthly_statewide_%s.tif", 
                            "lower", "T")
legacy_prcp <- load_source("KoppenGeigerClassifications/data/rainfall/legacy",
                            "legacy_climatology_rainfall_mean_monthly_statewide_%s.tif", 
                            "lower", "P")
legacy_kgc <- run_kgc(legacy_temp, legacy_prcp, "KoppenGeigerClassifications/results/classifications/all/legacy_kgc", "Legacy Climatologies" )

#contemporary climatologies

contemp_temp <- load_source("KoppenGeigerClassifications/data/temperature/contemporary",
                            "contemporary_climatology_mean_air_temperature_mean_monthly_statewide_%s.tif", 
                            "lower", "T")
contemp_prcp <- load_source("KoppenGeigerClassifications/data/rainfall/contemporary",
                            "contemporary_climatology_rainfall_mean_monthly_statewide_%s.tif", 
                            "lower", "P")
contemp_kgc <- run_kgc(contemp_temp, contemp_prcp, "KoppenGeigerClassifications/results/classifications/all/contemporary_kgc", "Contemporary Climatologies" )

#ssp126 mid
ssp126_mid_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/mid/MME_MID_ssp126_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/mid/MME_MID_ssp126_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp126_mid_kgc", 
        "SSP1-2.6 Mid-Century")


#ssp245 mid
ssp245_mid_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/mid/MME_MID_ssp245_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/mid/MME_MID_ssp245_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp245_mid_kgc", 
        "SSP2-4.5 Mid-Century")

#ssp370 mid
ssp370_mid_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/mid/MME_MID_ssp370_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/mid/MME_MID_ssp370_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp370_mid_kgc", 
        "SSP3-7.0 Mid-Century")

#ssp585 mid
ssp585_mid_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/mid/MME_MID_ssp585_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/mid/MME_MID_ssp585_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp585_mid_kgc", 
        "SSP5-8.5 Mid-Century")

#ssp126 end
ssp126_end_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/end/MME_END_ssp126_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/end/MME_END_ssp126_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp126_end_kgc", 
        "SSP1-2.6 End-of-Century")

#ssp245 end
ssp245_end_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/end/MME_END_ssp245_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/end/MME_END_ssp245_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp245_end_kgc", 
        "SSP2-4.5 End-of-Century")

#ssp370 end
ssp370_end_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/end/MME_END_ssp370_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/end/MME_END_ssp370_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp370_end_kgc", 
        "SSP3-7.0 End-of-Century")

#ssp585 end
ssp585_end_kgc <- run_kgc("KoppenGeigerClassifications/data/temperature/future/end/MME_END_ssp585_MONTHLY_tas_mean.tif", 
        "KoppenGeigerClassifications/data/rainfall/future/end/MME_END_ssp585_MONTHLY_pr_mean.tif", 
        "KoppenGeigerClassifications/results/classifications/all/ssp585_end_kgc", 
        "SSP5-8.5 End-of-Century")