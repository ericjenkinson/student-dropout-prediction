# Dockerfile

# Use a lean Python 3.12 base image
FROM python:3.12-slim  

# Set working directory inside the container
WORKDIR /app

# 1. Copy dependencies and install them
COPY requirements.txt .
# Use --no-cache-dir to keep the image smaller
RUN pip install --no-cache-dir -r requirements.txt

# 2. Copy the model artifact and the serving script
# NOTE: Using the XGBoost model name established earlier
COPY model_xgb.bin .
COPY src/predict.py .

# 3. Expose the port that the service will run on
EXPOSE 9696

# 4. Production startup command using Gunicorn
# The command starts the Flask app defined in the 'predict' module as 'app'.
CMD ["gunicorn", "--bind", "0.0.0.0:9696", "predict:app"]