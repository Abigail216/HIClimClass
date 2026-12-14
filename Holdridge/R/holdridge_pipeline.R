#-------------------INFO--------------------------------------------------------
#This is the pipeline for the Holdridge Life Zones (HLZs) classififications
#1 loads necessary packages and 
#2 It runs the classifications for the HLZs
#3 Calculates area statistics for the state, each island, climate divisions, 
#and elevation bands for the contemporary data 
#4 The same area statistics are calculated for the future scenarios 
#ABBIE STUFF 
#NEED TO PROVIDE LOOKUP TABLES IN DOWNLOADS
#-------------------------------------------------------------------------------
#PACKAGES ======================================================================
#load necessary packages 
library(terra)
library(macroBiome)
library(sf)
library(tidyverse)
library(openxlsx)
library(tmap)

#FOLDER SETUP ==================================================================
#create holdridge results folder if it does not exist
if (!dir.exists("Holdridge/results")){
  dir.create("Holdridge/results")}

#HOLDRIDGE PIPELINE ============================================================
source("Holdridge/R/01_classify.R")
source("Holdridge/R/02_difference.R")
source("Holdridge/R/03_future_area_calculation.R")
source("Holdridge/R/04_area_calculation.R")
  