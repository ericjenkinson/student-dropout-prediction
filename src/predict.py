import pickle
import pandas as pd
from flask import Flask, request, jsonify

# Configuration: Use the XGBoost model artifact
MODEL_FILE = 'model_xgb.bin'

# Load the model once when the service starts
try:
    with open(MODEL_FILE, 'rb') as f_in:
        MODEL = pickle.load(f_in)
    print(f"Successfully loaded model: {MODEL_FILE}")
except FileNotFoundError:
    # Handle the case where the model file is missing
    print(f"ERROR: Model file {MODEL_FILE} not found. Run train.py first.")
    MODEL = None 

# Initialize the Flask application
app = Flask('dropout-prediction-service')

@app.route('/predict', methods=['POST'])
def predict():
    """
    API endpoint to receive student data via POST request and return predictions.
    """
    if MODEL is None:
        return jsonify({"error": "Model not loaded. Service is unavailable."}), 503

    # 1. Get student data from the JSON body
    student_data = request.get_json()
    
    # 2. Convert the list of features (JSON) into a Pandas DataFrame
    # Note: We wrap the data in a list to ensure the DataFrame handles a single row correctly.
    try:
        df = pd.DataFrame([student_data])
    except ValueError as e:
        return jsonify({"error": f"Invalid input format: {e}"}), 400

    # 3. Make Prediction
    # We get the probability for the positive class (1, which is "Dropout")
    y_pred_proba = MODEL.predict_proba(df)[0, 1]
    
    # 4. Determine the binary prediction (Dropout if probability >= 0.5)
    dropout_prediction = (y_pred_proba >= 0.5).item()
    
    # 5. Format and return the result
    result = {
        'dropout_probability': float(y_pred_proba),
        'dropout_prediction': bool(dropout_prediction)
    }
    
    return jsonify(result)

if __name__ == "__main__":
    # Use host '0.0.0.0' so it's accessible inside the Docker container
    # Use Gunicorn in the Dockerfile for production deployment
    print("Starting Flask server for local testing on port 9696...")
    app.run(debug=True, host='0.0.0.0', port=9696)