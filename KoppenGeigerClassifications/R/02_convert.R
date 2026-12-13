#--------INFO-------------------------------------------------------------------
# This script converts each 3-letter Koppen-Geiger class (codes 1-30) into the 
# major class codes (codes 1-5, names A-E) and saves a .tif and .png for each to
# KoppenGeigerClassifications/results/classifications/major
#
# Only run after 01_classify.R, which saves the 3-letter .tif read here. Run
# before 03_difference.R, which reads the major class code .tifs saved here.
#-------------------------------------------------------------------------------
# PACKAGES =====================================================================
library(tmap)
library(terra)
library(macroBiome)

#functions source 
source("KoppenGeigerClassifications/R/functions_classify.R")

major_dir <- "KoppenGeigerClassifications/results/classifications/major"
dir.create(major_dir, recursive = TRUE, showWarnings = FALSE)

all_files <- list.files(
  "KoppenGeigerClassifications/results/classifications/all", 
  pattern = "_kgc\\.tif$", 
  full.names = TRUE)

for (f in all_files) {
  name <- sub("_kgc$", "", tools::file_path_sans_ext(basename(f)))
  run_major(rast(f), file.path(major_dir, paste0(name, "_major")), name)
}