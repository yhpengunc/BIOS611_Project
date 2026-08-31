FROM rocker/rstudio

RUN apt-get update \
    && apt-get install -y --no-install-recommends man-db \
    && yes | unminimize \
    && rm -rf /var/lib/apt/lists/*
