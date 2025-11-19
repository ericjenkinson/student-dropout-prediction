import pandas as pd
import pickle
import os
from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score
from xgboost import XGBClassifier # 

# --- Configuration ---
DATA_PATH = 'data/data.csv'
MODEL_OUTPUT_FILE = 'model_xgb.bin' 
os.makedirs('data', exist_ok=True) 

def preprocess_data(df):
    """Clean and transform the raw data into features and target."""
    
    # Apply the cleaning steps (lowercase, removing parentheses/tabs)
    df.columns = (
        df.columns.str.lower()
        .str.replace(r'[\(\)]', '', regex=True)
        .str.replace('\t', ' ', regex=False)
        .str.strip()
        .str.replace(' ', '_', regex=False)
    )
    
    # Map Target: Dropout -> 1, Others -> 0
    df['target'] = (df['target'] == 'Dropout').astype(int)
    
    # Define features (X) and target (y)
    X = df.drop(columns=['target'])
    y = df['target']
    
    return X, y

def train_and_save_model(X, y):
    """Trains the final XGBoost model and saves it."""
    
    # Determine split criteria
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )
    
    # Calculate scale_pos_weight to handle class imbalance
    # This is key for robust training with imbalanced data
    ratio = y_train.value_counts()[0] / y_train.value_counts()[1]
    
    print("Training XGBoost model...")
    model = XGBClassifier(
        objective='binary:logistic',
        n_estimators=300, 
        max_depth=5, 
        learning_rate=0.1, 
        random_state=42,
        scale_pos_weight=ratio, # 👈 Added parameter for imbalance
        use_label_encoder=False, # Recommended setting for newer XGBoost
        eval_metric='logloss'    # Recommended setting for newer XGBoost
    )
    
    model.fit(X_train, y_train)
    
    # Validate the final model
    y_pred = model.predict_proba(X_test)[:, 1]
    auc = roc_auc_score(y_test, y_pred)
    print(f"Final XGBoost Validation AUC: {auc:.4f}")
    
    # Save the model using pickle
    with open(MODEL_OUTPUT_FILE, 'wb') as f_out:
        pickle.dump(model, f_out)
    
    print(f"Model successfully saved to {MODEL_OUTPUT_FILE}")

if __name__ == '__main__':
    try:
        df = pd.read_csv(DATA_PATH, sep=';')
        X, y = preprocess_data(df)
        train_and_save_model(X, y)
    except FileNotFoundError:
        print(f"Error: Data file not found at {DATA_PATH}. Please download the CSV.")