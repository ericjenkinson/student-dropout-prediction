FROM python:3.12-slim

# Don't buffer stdout/stderr (helps with logs)
ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Put model and app in /app
COPY model_xgb.bin .
COPY src/predict.py .

# Cloud Run will set PORT at runtime; default to 8080 for local
ENV PORT=8080
EXPOSE 8080

# Use *shell-form* CMD so $PORT is expanded by /bin/sh
CMD gunicorn --bind 0.0.0.0:$PORT predict:app