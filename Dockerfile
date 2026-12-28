FROM python:3.12-slim
WORKDIR /app

# Dépendances d'abord : elles restent en cache si seul le code change
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
RUN useradd --system --uid 10001 appuser

COPY app/ ./app/

# Version donnée au moment de la construction
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION

USER appuser
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"]
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]