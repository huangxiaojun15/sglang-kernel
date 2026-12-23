FROM docker.m.daocloud.io/ubuntu:22.04

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        wget \
        tar \
        gzip \
        zip \
        unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /data

RUN set -eux; \
    obs_arch="$(dpkg --print-architecture)"; \
    case "$obs_arch" in \
        amd64|arm64) ;; \
        *) echo "Unsupported architecture: $obs_arch" >&2; exit 1 ;; \
    esac; \
    mkdir -p /usr/local/obsutil; \
    wget -q -O /tmp/obsutil.tar.gz \
        "https://obs-community.obs.cn-north-1.myhuaweicloud.com/obsutil/current//obsutil_linux_${obs_arch}.tar.gz"; \
    tar -xzf /tmp/obsutil.tar.gz -C /usr/local/obsutil; \
    obsutil_bin="$(find /usr/local/obsutil -type f -name obsutil -print -quit)"; \
    test -x "$obsutil_bin"; \
    ln -sf "$obsutil_bin" /usr/local/bin/obsutil; \
    rm -f /tmp/obsutil.tar.gz; \
    test -x /usr/local/bin/obsutil
