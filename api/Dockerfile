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
CMD ["python", "-m", "pytest", "-q"]

# ---- runtime (minimal, non-root)
FROM deps AS runtime

# create non-root user
RUN useradd -u 10001 -m appuser
USER appuser

COPY . .

ENV PORT=8080
EXPOSE 8080

# Cloud Run: respects $PORT
CMD ["sh", "-lc", "python -m uvicorn app.main:app --host 0.0.0.0 --port ${PORT} --proxy-headers"]
