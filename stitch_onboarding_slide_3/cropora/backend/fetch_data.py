import urllib.request
import os

url = "https://raw.githubusercontent.com/atharvaingle/crop-recommendation-dataset/master/Crop_recommendation.csv"
output_path = "Crop_recommendation.csv"

try:
    urllib.request.urlretrieve(url, output_path)
    print(f"Successfully downloaded to {output_path}")
except Exception as e:
    print(f"Failed to download: {e}")
