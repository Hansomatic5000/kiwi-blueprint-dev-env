# syntax=docker/dockerfile:1.6

FROM python:3.10-slim AS base
WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# ---- deps (runtime)
FROM base AS deps
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --upgrade pip \
 && python -m pip install --no-cache-dir -r requirements.txt

# ---- test stage (includes dev deps)
FROM deps AS test
COPY requirements-dev.txt .
RUN python -m pip install --no-cache-dir -r requirements-dev.txt
COPY . .
# Important: run tests from /app where package is importable
CMD ["python", "-m", "pytest", "-q"]

# ---- runtime (minimal)
FROM deps AS runtime
COPY . .
EXPOSE 8080
CMD ["python", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080"]
