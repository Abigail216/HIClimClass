#NEED TO CHANGE FILE PATHS FOR REPRODUCABILITY
#-------------------INFO--------------------------------------------------------
## This script uses the packages terra and macroBiome to classify Hawaii Holdridge 
## Life Zones (HLZs) using contemporary and future predictions (8 mulit-model 
## ensemble climate projections: 4 SSP scenarios to 2 different projection dates
## (mid-century and end-of-centruy)) 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
#load necessary packages 
library(terra)
library(macroBiome)

#DATA ==========================================================================
#loading in list of contemporary tiffs 
temps_12_con <- list.files("Data/contemporary_mean_monthly_air_temperature", 
                           pattern = "\\.tif$", full.names = TRUE)
precips_12_con <- list.files("Data/contemporary_mean_monthly_rainfall", 
                             pattern = "\\.tif$", full.names = TRUE)
#stacking monthly tiffs into annual contemporary raster stack
temp_con <- rast(temps_12_con)
precip_con <- rast(precips_12_con) 
"Data/Thrasher_etal_Projections/temp/MME_END_ssp126_MONTHLY_tas_mean_multiband.tif"
#loading in future predictions 
temp_end_126 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_END_ssp126_MONTHLY_tas_mean_multiband.tif")
temp_end_245 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_END_ssp245_MONTHLY_tas_mean_multiband.tif")
temp_end_370 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_END_ssp370_MONTHLY_tas_mean_multiband.tif")
temp_end_585 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_END_ssp585_MONTHLY_tas_mean_multiband.tif")
temp_mid_126 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_MID_ssp126_MONTHLY_tas_mean_multiband.tif")
temp_mid_245 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_MID_ssp245_MONTHLY_tas_mean_multiband.tif")
temp_mid_370 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_MID_ssp370_MONTHLY_tas_mean_multiband.tif")
temp_mid_585 <- rast(
  "Data/Thrasher_etal_Projections/temp/MME_MID_ssp585_MONTHLY_tas_mean_multiband.tif")

prec_end_126 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_END_ssp126_MONTHLY_pr_mean_multiband.tif")
prec_end_245 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_END_ssp245_MONTHLY_pr_mean_multiband.tif")
prec_end_370 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_END_ssp370_MONTHLY_pr_mean_multiband.tif")
prec_end_585 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_END_ssp585_MONTHLY_pr_mean_multiband.tif")
prec_mid_126 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_MID_ssp126_MONTHLY_pr_mean_multiband.tif")
prec_mid_245 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_MID_ssp245_MONTHLY_pr_mean_multiband.tif")
prec_mid_370 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_MID_ssp370_MONTHLY_pr_mean_multiband.tif")
prec_mid_585 <- rast(
  "Data/Thrasher_etal_Projections/rainfall/MME_MID_ssp585_MONTHLY_pr_mean_multiband.tif")

#CLASSIFY ======================================================================
#contemporary
result1_con <- cliHoldridgeGrid(rs.temp = temp_con, rs.prec = precip_con)
plot(result1_con) # result without named classes

#Mid, SSP126
MID_SSP126 <- cliHoldridgeGrid(rs.temp = temp_mid_126, rs.prec = prec_mid_126)
plot(MID_SSP126)

#Mid, SSP245
MID_SSP245 <- cliHoldridgeGrid(rs.temp = temp_mid_245, rs.prec = prec_mid_245)
plot(MID_SSP245)

#Mid, SSP370
MID_SSP370 <- cliHoldridgeGrid(rs.temp = temp_mid_370, rs.prec = prec_mid_370)
plot(MID_SSP370)

#Mid, SSP585
MID_SSP585 <- cliHoldridgeGrid(rs.temp = temp_mid_585, rs.prec = prec_mid_585)
plot(MID_SSP585)

#End, SSP126
END_SSP126 <- cliHoldridgeGrid(rs.temp = temp_end_126, rs.prec = prec_end_126)
plot(END_SSP126)

#End, SSP245
END_SSP245 <- cliHoldridgeGrid(rs.temp = temp_end_245, rs.prec = prec_end_245)
plot(END_SSP245)

#End, SSP370
END_SSP370 <- cliHoldridgeGrid(rs.temp = temp_end_370, rs.prec = prec_end_370)
plot(END_SSP370)

#End, SSP585
END_SSP585 <- cliHoldridgeGrid(rs.temp = temp_end_585, rs.prec = prec_end_585)
plot(END_SSP585)

#EXPORT =======================================================================
#contemporary
writeRaster(result1_con, "Holdridge/results/holdridge_contemporary.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP126
writeRaster(MID_SSP126, "Holdridge/results/holdridge_mid_SSP126.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP245
writeRaster(MID_SSP245, "Data/Holdridge/holdridge_mid_SSP245.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP370
writeRaster(MID_SSP370, "Holdridge/results/holdridge_mid_SSP370.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP585
writeRaster(MID_SSP585, "Holdridge/results/holdridge_mid_SSP585.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP126
writeRaster(END_SSP126, "Holdridge/results/holdridge_end_SSP126.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP 245
writeRaster(END_SSP245, "Holdridge/results/holdridge_end_SSP245.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP370
writeRaster(END_SSP370, "Holdridge/results/holdridge_end_SSP370.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
#Mid SSP585
writeRaster(END_SSP585, "Holdridge/results/holdridge_end_SSP585.tif",
            datatype = "INT1U", NAflag = 255, overwrite = TRUE)
