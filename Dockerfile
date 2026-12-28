# Étape 1 : installer les dépendances
FROM python:3.12-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN python -m venv --without-pip /venv && pip --python /venv/bin/python install --no-cache-dir -r requirements.txt

# Étape 2 : image finale, sans les outils d'installation
FROM python:3.12-slim
WORKDIR /app
COPY --from=builder /venv /venv
ENV PATH="/venv/bin:$PATH"
RUN useradd --system --uid 10001 appuser

COPY app/ ./app/

ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION

USER appuser
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health')"]
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]