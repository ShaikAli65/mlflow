FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN pip install --upgrade pip && \
    pip install \
      boto3==1.40.49 \
      mlflow==2.22.4 \
      prometheus-flask-exporter==0.23.2 \
      psycopg2-binary==2.9.10

EXPOSE 5000
