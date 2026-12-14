# Stage 1: build wheels with full toolchain
FROM python:3.15-slim AS build
WORKDIR /src
COPY requirements.txt .
RUN pip wheel --no-cache-dir --wheel-dir /wheels -r requirements.txt

# Stage 2: minimal non-root runtime image
FROM python:3.15-slim AS runtime
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1
LABEL org.opencontainers.image.source="https://github.com/Saifat09/ledgerly-api" \
      org.opencontainers.image.version="${APP_VERSION}"

# Apply OS security fixes published since the base image was built, so the
# vulnerability scan judges our image rather than the base image's age.
RUN apt-get update \
 && apt-get upgrade -y --no-install-recommends \
 && rm -rf /var/lib/apt/lists/* \
 && useradd --system --uid 10001 --no-create-home app
WORKDIR /srv
COPY --from=build /wheels /wheels
# Install the app's wheels, then remove pip: nothing at runtime needs a package manager.
RUN pip install --no-cache-dir /wheels/* \
 && rm -rf /wheels \
 && python -m pip uninstall -y pip
COPY app ./app

USER 10001
EXPOSE 8000
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD ["python", "-c", "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2)"]
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:create_app()"]
