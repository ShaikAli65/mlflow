FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

COPY requirements-train.txt ./requirements-train.txt
RUN pip install --upgrade pip && \
    pip install -r requirements-train.txt

COPY train/train.py ./train.py

CMD ["python", "train.py"]
