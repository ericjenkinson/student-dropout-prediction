# 🎓 College Dropout Prediction Project

## 1. Description of the Problem

This project develops a machine learning model to predict student dropout risk in higher education institutions. Early prediction allows academic advisors to intervene with targeted support programs, significantly improving student retention rates.

### Goal
The primary objective is to build a high-performance **binary classification model** (using XGBoost) that predicts the likelihood of a student **Dropping Out (1)** versus **Remaining Enrolled or Graduating (0)** based on their demographic, academic, and socio-economic features.

### Dataset
The model is trained on the **"Predict Students' Dropout and Academic Success"** dataset, sourced from the UCI Machine Learning Repository.

## 2. Project Architecture and Workflow

The project follows a standard MLOps pipeline structure:

1.  **Data Preparation:** Raw data is cleaned, features are engineered, and the target variable is converted to binary.
2.  **Model Training (`train.py`):** The final XGBoost model is trained on the prepared data.
3.  **Model Serialization:** The trained model object is saved as a binary artifact (`model_xgb.bin`).
4.  **Model Serving (`predict.py`):** A Flask web service loads the model and exposes a `/predict` endpoint.
5.  **Containerization:** A Docker image packages the entire service for deployment.



## 3. Instructions on How to Run the Project

### Prerequisites

* **Conda/Miniconda** (Recommended for environment management)
* **Docker** (Required for deployment/serving the service)
* **Python 3.12**

### 3.1. Setup and Training

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/ericjenkinson/student-dropout-prediction
    cd student-dropout-prediction/
    ```

2.  **Create and Activate the Conda Environment:**
    ```bash
    conda create -n college_dropout_ml python=3.12
    conda activate college_dropout_ml
    ```

3.  **Install Dependencies:**
    ```bash
    pip install -r requirements.txt
    ```

4.  **Data Preparation and Training:**
    * **Download the Data:** Download the data set from [UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/697/predict+students+dropout+and+academic+success) and place it into the `data/` directory.
    * **Run the Training Script:** This cleans the data, trains the XGBoost model, and saves the artifact to the root directory as `model_xgb.bin`.
    ```bash
    python src/train.py
    ```
    *Note: The `train.py` script automatically handles cleaning and processing the features.*

### 3.2. Running the Prediction Service (Local/Docker)

To run the production-ready service, we use Docker.

1.  **Build the Docker Image:**
    (Ensure the `model_xgb.bin` file and the `Dockerfile` are in the project root.)
    ```bash
    docker build -t dropout-prediction-service:v1 .
    ```

2.  **Run the Container:**
    ```bash
    docker run -it --rm -p 9696:9696 dropout-prediction-service:v1
    ```

### 3.3. Testing the API

Once the container is running on port 9696, you can send a prediction request using `curl`.

**⚠️ Important:** You must send a JSON object containing **all 36 features** that the model was trained on.

```bash
curl -X POST http://localhost:9696/predict \
-H "Content-Type: application/json" \
-d '{
    "marital_status": 1, 
    "application_mode": 1, 
    "application_order": 1, 
    "course": 9254, 
    "daytime/evening_attendance": 1, 
    "previous_qualification": 1, 
    "previous_qualification_grade": 125,
    "nacionality": 1, 
    "mother\u0027s_qualification": 1, 
    "father\u0027s_qualification": 1, 
    "mother\u0027s_occupation": 1, 
    "father\u0027s_occupation": 1, 
    "admission_grade": 120, 
    "displaced": 1, 
    "educational_special_needs": 0, 
    "debtor": 0, 
    "tuition_fees_up_to_date": 1, 
    "gender": 1, 
    "scholarship_holder": 0, 
    "age_at_enrollment": 18, 
    "international": 0, 
    "curricular_units_1st_sem_credited": 0, 
    "curricular_units_1st_sem_enrolled": 6, 
    "curricular_units_1st_sem_evaluations": 7, 
    "curricular_units_1st_sem_approved": 6, 
    "curricular_units_1st_sem_grade": 14.5, 
    "curricular_units_1st_sem_without_evaluations": 0, 
    "curricular_units_2nd_sem_credited": 0, 
    "curricular_units_2nd_sem_enrolled": 6, 
    "curricular_units_2nd_sem_evaluations": 7, 
    "curricular_units_2nd_sem_approved": 6, 
    "curricular_units_2nd_sem_grade": 15.0, 
    "curricular_units_2nd_sem_without_evaluations": 0, 
    "unemployment_rate": 10.8, 
    "inflation_rate": 1.4, 
    "gdp": 1.74
}'
```
Expected Response
```JSON
{
    "dropout_prediction":false,
    "dropout_probability":0.060756865888834
}
```

## 4. Dependencies
See the requirements.txt file for a full list of Python packages. Key dependencies include:

* `pandas`
* `scikit-learn`
* `xgboost`
* `flask`
* `gunicorn`

## 5. Deployment Proof and Live Service
### 5.1. Cloud Environment  
The prediction service is hosted on Google Cloud Run, utilizing a containerized environment (Docker/Python 3.12) that scales down to zero instances when idle to maintain cost efficiency.

### 5.2. Live Service URL  
You can interact with the live deployed service using the following URL.

Service URL: [https://dropout-api-j43y2z6hkq-ue.a.run.app/predict](https://dropout-api-j43y2z6hkq-ue.a.run.app/predict) 

### 5.3. Verification via curl
To prove the service is running, you can execute the same curl command using the public URL.

Bash

# Example curl command hitting the deployed service
```Bash
curl -X POST https://dropout-api-j43y2z6hkq-ue.a.run.app/predict \
-H "Content-Type: application/json" \
-d '{
    "marital_status": 1, 
    "application_mode": 1, 
    "application_order": 1, 
    "course": 9254, 
    "daytime/evening_attendance": 1, 
    "previous_qualification": 1, 
    "previous_qualification_grade": 125,
    "nacionality": 1, 
    "mother\u0027s_qualification": 1, 
    "father\u0027s_qualification": 1, 
    "mother\u0027s_occupation": 1, 
    "father\u0027s_occupation": 1, 
    "admission_grade": 120, 
    "displaced": 1, 
    "educational_special_needs": 0, 
    "debtor": 0, 
    "tuition_fees_up_to_date": 1, 
    "gender": 1, 
    "scholarship_holder": 0, 
    "age_at_enrollment": 18, 
    "international": 0, 
    "curricular_units_1st_sem_credited": 0, 
    "curricular_units_1st_sem_enrolled": 6, 
    "curricular_units_1st_sem_evaluations": 7, 
    "curricular_units_1st_sem_approved": 6, 
    "curricular_units_1st_sem_grade": 14.5, 
    "curricular_units_1st_sem_without_evaluations": 0, 
    "curricular_units_2nd_sem_credited": 0, 
    "curricular_units_2nd_sem_enrolled": 6, 
    "curricular_units_2nd_sem_evaluations": 7, 
    "curricular_units_2nd_sem_approved": 6, 
    "curricular_units_2nd_sem_grade": 15.0, 
    "curricular_units_2nd_sem_without_evaluations": 0, 
    "unemployment_rate": 10.8, 
    "inflation_rate": 1.4, 
    "gdp": 1.74
}'
```
Expected Response
```JSON
{
    "dropout_prediction":false,
    "dropout_probability":0.060756865888834
}
```
