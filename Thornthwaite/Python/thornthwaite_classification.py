import rasterio
import numpy as np
import itertools
import pandas as pd
from rasterio.stack import stack
from pathlib import Path


# Thornthwaite potential evapotranspiration method
def thornthwaite_pet(temp_stack_path):
    with rasterio.open(temp_stack_path) as src:
        temp_stack = src.read(masked=True)


        #Calculate Thornthwaite PET estimation
        len_month = (31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)  #days
        len_day = (10.93, 11.35, 11.866, 12.45, 12.93, 13.18, 13.08, 12.686, 12.11, 11.54, 11.05, 10.82)  #hours for Hawaii
        I=0
        pet_months = []
        I = np.sum((temp_stack / 5.0) ** 1.514, axis=0)
            
        alpha = 6.75E-7 * I**3 - 7.71E-5 * I**2 + 1.79E-2*I + 0.49
        for mon in range(temp_stack.shape[0]):
            month_temp = temp_stack[mon]
            pe_prime = np.where(
                        month_temp < 0,
                        0,
                        np.where(
                            month_temp < 26.5,
                            16 * (10 * month_temp / I) ** alpha,
                            -415.85 + 32.24 * month_temp - 0.43 * month_temp**2
                        )
                    )
            
            pet_month = pe_prime * (len_day[mon]/12) * (len_month[mon]/30)
            pet_months.append(pet_month)
        pet_stack = np.ma.stack(pet_months, axis=0)
    return pet_stack

# moisture and thermal indices and corresponding names
def class_name(m, t):
    moisture_label = {
        1: 'Saturated',
        2: 'Wet',
        3: 'Moist',
        4: 'Dry',
        5: 'Semiarid',
        6: 'Arid'
    }[m]

    thermal_label = {
        1: 'Torrid',
        2: 'Hot',
        3: 'Warm',
        4: 'Cool',
        5: 'Cold',
        6: 'Frigid'
    }[t]

    return f"{moisture_label} {thermal_label}"


# Thornthwaite climate classification
def thornthwaite_class(pet, pr, period): 

    #Use PET and preciptation to calculate moisture index
    with rasterio.open(pr) as src:
        rf_stack = src.read(masked=True)
        ann_rf = np.sum(rf_stack, axis=0)
        ann_pet = np.sum(pet, axis=0)
        moisture_index = np.ma.where(
                                (ann_rf == 0) & (ann_pet == 0),
                                0,
                                np.ma.where(
                                        ann_rf > ann_pet,
                                        1 - ann_pet / ann_rf,
                                        ann_rf / ann_pet - 1  
                                        )
                                )

    #Classify moisture type
    moisture_class = np.ma.where(
                            (0.66 < moisture_index) & (moisture_index <= 1.0),
                            1,
                            np.ma.where(
                                    (0.33 < moisture_index) & (moisture_index <= 0.66),
                                    2,
                                    np.ma.where(
                                            (0.0 < moisture_index) & (moisture_index <= 0.33),
                                            3,
                                            np.ma.where(
                                                    (-0.33 < moisture_index) & (moisture_index <= 0),
                                                    4,
                                                    np.ma.where(
                                                            (-0.66 < moisture_index) & (moisture_index <= -0.33),
                                                            5,
                                                            6
                                                    )
                                            )
                                    )
                            )
    )

    #Classify Thermal type
    thermal_class = np.ma.where(
                            ann_rf > 1500,
                            1,
                            np.ma.where(
                                    (1200 < ann_rf) & (ann_rf <= 1500),
                                    2,
                                    np.ma.where(
                                            (900 < ann_rf) & (ann_rf <= 1200),
                                            3,
                                            np.ma.where(
                                                    (600 < ann_rf) & (ann_rf <= 900),
                                                    4,
                                                    np.ma.where(
                                                            (300 < ann_rf) & (ann_rf <= 600),
                                                            5,
                                                            6
                                                    )
                                            )
                                    )
                            )
    )

    # create geotiff profile for output
    with rasterio.open(pr) as src:
        profile = src.profile.copy()

        profile.update(
        driver='GTiff',
        dtype='float32',
        nodata=-9999,
        compress='lzw',
        count=1,
        )

    # save moisture class into its own tif file
    with rasterio.open(f'{base_dir}/results/{period}_moisture_class.tif', 'w', **profile) as dst:
            dst.write(np.asarray(moisture_class, dtype='float32'), 1)

    #  save thermal class into its own tif file
    with rasterio.open(f'{base_dir}/results/{period}_thermal_class.tif', 'w', **profile) as dst:
            dst.write(np.asarray(thermal_class, dtype='float32'), 1)

    # Create a named combined classification map using the class_name definition
    moisture = np.ma.asarray(moisture_class, dtype=int)
    thermal = np.ma.asarray(thermal_class, dtype=int)

    assert moisture.shape == thermal.shape

    nodata_value = -9999
    moisture_mask = np.ma.getmaskarray(moisture) | np.ma.getmaskarray(thermal)
    valid_mask = ~moisture_mask

    # Define moisture and thermal indices
    moisture_labels = ["Saturate ", "Wet ", "Moist ", "Dry ", "Semiarid ", "Arid "]
    thermal_labels = ["Torrid", "Hot", "Warm", "Cool", "Cold", "Frigid"]
    all_classes = list(itertools.product(moisture_labels, thermal_labels))
    
    moisture_index = [1, 2, 3, 4, 5, 6]
    thermal_index = [1, 2, 3, 4, 5, 6]
    all_pairs = list(itertools.product(moisture_index, thermal_index))

    # create lookup table for classes and indices
    classes_df = pd.DataFrame({})
    for i in np.arange(len(all_classes)):
        id = i
        label = all_classes[i][0] + all_classes[i][1]
        pair = all_pairs[i]
        new_row = pd.DataFrame([{'color_id':id,'pair_id':pair, 'class_label':label}])
        classes_df = pd.concat([classes_df, new_row], ignore_index=True)
    classes_df.to_csv('classes_lookup.csv')

    # Only want lookup values for valid pixels; nodata stays nodata
    valid_moisture = np.asarray(moisture[valid_mask], dtype=int)
    valid_thermal = np.asarray(thermal[valid_mask], dtype=int)

    unique_pairs = np.unique(np.column_stack([valid_moisture, valid_thermal]), axis=0)

    # Create a lookup table with readable names
    lookup_df = pd.DataFrame(unique_pairs, columns=['moisture_class', 'thermal_class'])
    lookup_df['class_name'] = [class_name(m, t) for m, t in unique_pairs]
    lookup_df['combined_id'] = np.arange(len(unique_pairs))

    # Build a numeric class ID for each valid pair, this is helpful for visualization
    pair_to_id = {tuple(pair): int(i) for i, pair in enumerate(unique_pairs)}
    combined = np.full(moisture.shape, nodata_value, dtype=np.int32)
    combined[valid_mask] = [pair_to_id[(int(m), int(t))] for m, t in zip(valid_moisture, valid_thermal)]

    # Export the combined map using the original raster grid
    with rasterio.open(pr) as src:
        profile = src.profile.copy()

        profile.update(
        driver='GTiff',
        dtype='int32',
        count=1,
        nodata=nodata_value,
        compress='lzw'
        )
  
    combo_tif = f'{base_dir}/results/{period}_thornthwaite_classification.tif'
    with rasterio.open(combo_tif, 'w', **profile) as dst:
        dst.write(combined, 1)

script_dir = Path(__file__).resolve().parent
base_dir = script_dir.parent

#CHANGE FILE INPUTS AND PERIOD FOR EACH TIME PERIOD
#create PET using temperature monthly means
pet_stack = thornthwaite_pet(f'{base_dir}/data/contemp_temp_output.tif')

# use pet_stack and monthly precipitation totals to create Thornthwaite classes
thornthwaite_class(pet=pet_stack, pr=f'{base_dir}/data/contemp_rain_output.tif', period='Contemporary') 
