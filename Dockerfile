FROM python:3.12-slim

LABEL maintainer="Stefan"
LABEL description="Automatisches Musik-Tagging mit Fingerprint-Erkennung"
LABEL version="1.0"

# System-Abhängigkeiten
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    libchromaprint-tools \
    && rm -rf /var/lib/apt/lists/*

# Python-Pakete
RUN pip install --no-cache-dir \
    beets \
    pyacoustid \
    requests \
    pylast

WORKDIR /app
COPY entrypoint.sh /app/
RUN chmod +x /app/entrypoint.sh

# Volumes
VOLUME ["/musik-input", "/musik-output", "/config"]

# ============ ENVIRONMENT VARIABLES ============

# API Keys
ENV ACOUSTID_API_KEY=""
ENV LASTFM_API_KEY=""

# Parallelisierung
ENV PARALLEL_JOBS="8"
ENV FFMPEG_THREADS="2"

# Konvertierung
ENV AUDIO_BITRATE="320k"
ENV AUDIO_CODEC="libmp3lame"
ENV CONVERT_FORMATS="m4a,flac,wav,ogg,wma,aac"

# Import-Verhalten
ENV DELETE_SKIPPED="true"
ENV DELETE_CORRUPTED="true"
ENV SKIP_DUPLICATES="true"
ENV MOVE_FILES="true"

# Matching
ENV MATCH_THRESHOLD="0.04"
ENV QUIET_FALLBACK="skip"

# Pfade
ENV INPUT_DIR="/musik-input"
ENV OUTPUT_DIR="/musik-output"
ENV TRASH_DIR="/musik-input/.trash"

# Logging
ENV LOG_LEVEL="info"
ENV VERBOSE="false"

ENTRYPOINT ["/app/entrypoint.sh"]
