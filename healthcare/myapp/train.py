import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from joblib import dump
import os

# 1. Load the dataset
# Ensure the path is correct for your system
data_path = r"C:\healthcare\dataset\Training.csv"
df = pd.read_csv(data_path)

# 2. Preprocessing
# The dataset usually contains a column "Unnamed: 133" due to trailing commas; we drop it.
if 'Unnamed: 133' in df.columns:
    df = df.drop('Unnamed: 133', axis=1)

# X contains the 132 symptoms (features)
# y contains the disease name (target)
X = df.drop('prognosis', axis=1)
y = df['prognosis']

# 3. Initialize and Train the Model
# We use Random Forest for high accuracy with multi-class disease data
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X, y)

print(f"Model trained successfully on {len(X)} records.")

# 4. Save the Model
# Create the directory if it doesn't exist
save_path = r"C:\healthcare\myapp\saved_model"
if not os.path.exists(save_path):
    os.makedirs(save_path)

model_file = os.path.join(save_path, "random_forest.joblib")
dump(model, model_file)

print(f"Model saved to: {model_file}")