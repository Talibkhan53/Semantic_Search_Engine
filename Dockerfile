FROM python:3.12-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE = 1\ 
    PYTHONBUFFERED = 1\ 
    HF_HOME = /app/model/cache

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY app/ ./app/

EXPOSE 8000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

RUN useradd --create-home appuser \
    && mkdir -p /app/chroma_data /app/model_cache \
    && chown -R appuser /app
USER appuser