import rasterio
import numpy as np
from pathlib import Path

# create change maps between two classification maps, show wetter/drier and warmer/colder transitions
def coarse_class_change(moisture_class, thermal_class, 
                        ref_moisture_class, ref_thermal_class,
                        period, ref_period):

    # read in moisture class rasters and compute change direction 1:drier 2:wetter
    with rasterio.open(moisture_class) as src1, rasterio.open(ref_moisture_class) as src2:
        mc1 = src1.read(1)
        mc2 = src2.read(1)
        mc2 = np.flipud(mc2)
        profile = src1.profile.copy()

        mc_diff = mc1 - mc2
        moist_transition = np.ma.where(mc_diff > 0, 1,                 
                                       np.ma.where(mc_diff < 0, 2, 0) ) 

    # read in therm class rasters and compute change direction 1:warmer 2:colder
    with rasterio.open(thermal_class) as src1, rasterio.open(ref_thermal_class) as src2:
        tc1 = src1.read(1)
        tc2 = src2.read(1)
        tc2 = np.flipud(tc2)

        tc_diff = tc1 - tc2
        therm_transition = np.ma.where(tc_diff > 0, 1,                  # warmer
                                       np.ma.where(tc_diff < 0, 2, 0)) # colder

    # combine the moisture and thermal transitions into unique identifiers
    multiplier = 100
    combined = (moist_transition * multiplier) + therm_transition  

    # update metadata description
    custom_metadata = {
        "description": "Thornthwaite Categorical Transitions. 10*: drier, 20*: wetter, *01:warmer, *02:colder"
    }

    profile.update(count=1)
    with rasterio.open(f'{base_dir}/results/classchange_{ref_period}_to_{period}.tif', 'w', **profile) as dst:
        dst.write(combined,  1)  
        dst.update_tags(**custom_metadata)


script_dir = Path(__file__).resolve().parent
base_dir = script_dir.parent

# Files created by running thornthwaite_classification.py
# CHANGE FOR DESIRED CHANGE TIME PERIODS
contemp_mc = f"{base_dir}/results/Contemporary_moisture_class.tif"
contemp_tc = f"{base_dir}/results/Contemporary_thermal_class.tif"

ssp126_mc = f"{base_dir}/results/END_ssp126_moisture_class.tif"
ssp126_tc = f"{base_dir}/results/END_ssp126_thermal_class.tif"

coarse_class_change(ssp126_mc, ssp126_tc, contemp_mc, contemp_tc,'END_ssp126', 'contemporary')