#-------------------INFO--------------------------------------------------------
#This is the pipeline for the Thornthwaite classififications
#1 loads necessary packages and 
#NEED TO ADD CLASSIFICATION 
#3 Calculates area statistics for the state, each island, climate divisions, 
#and elevation bands for the contemporary data 
#4 The same area statistics are calculated for the future scenarios 
#OTHER ELISABETH STUFF? 
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
library(terra)
library(sf)
library(tidyverse)
library(openxlsx)

#FOLDER SETUP ==================================================================
#create thornthwaire results folder if it does not exist
if (!dir.exists("Thornthwaite/results")){
  dir.create("Thornthwaite/results")}

#THORNTHWAITE PIPELINE =========================================================
source("Thornthwaite/R/02_area_calculation.R")
source("Thornthwaite/R/03_future_area_calculations.R")