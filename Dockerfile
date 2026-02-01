FROM python:3.12-slim

WORKDIR /app

COPY lab4/requirements-serving.txt ./requirements-serving.txt
RUN pip install --no-cache-dir -r requirements-serving.txt

COPY lab4/app.py ./lab4/app.py
COPY output ./output

EXPOSE 8000

CMD ["uvicorn", "lab4.app:app", "--host", "0.0.0.0", "--port", "8000"]
