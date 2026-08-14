FROM ghcr.io/linuxserver/baseimage-kasmvnc:ubuntunoble AS runtime-build

ARG DEBIAN_FRONTEND=noninteractive
ARG WINEHQ_VERSION=11.15~noble-1
ARG WINEHQ_MIRROR=https://mirrors.tuna.tsinghua.edu.cn/wine-builds/ubuntu

ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    START_DOCKER=false \
    WINEARCH=win64 \
    WINEDEBUG=-all \
    WINEDLLOVERRIDES=mscoree,mshtml=

RUN dpkg --add-architecture i386 \
    && rm -f /etc/apt/sources.list.d/nodesource.list \
    && install -d -m 0755 /etc/apt/keyrings \
    && curl -fsSL --retry 8 --retry-all-errors --retry-delay 2 --connect-timeout 10 --max-time 120 \
        https://dl.winehq.org/wine-builds/winehq.key -o /etc/apt/keyrings/winehq-archive.key \
    && printf 'Types: deb\nURIs: %s\nSuites: noble\nComponents: main\nArchitectures: amd64 i386\nSigned-By: /etc/apt/keyrings/winehq-archive.key\n' "${WINEHQ_MIRROR}" > /etc/apt/sources.list.d/winehq.sources \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates cabextract curl fonts-noto-cjk locales procps \
        python3 python3-websocket rsync unzip winehq-staging="${WINEHQ_VERSION}" \
        winetricks winbind wmctrl xdotool xterm xvfb \
    && locale-gen en_US.UTF-8 zh_CN.UTF-8 \
    && update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update \
    && apt-get install -y --no-install-recommends wmctrl \
    && apt-get purge -y containerd.io docker-ce docker-ce-cli docker-compose-plugin locales-all \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /workspace

# Optional generic launcher for an executable mounted at /apps.
RUN mkdir -p /etc/services.d/wine-app \
    && printf '%s\n' '#!/bin/sh' 'set -eu' 'if [ -z "${APP_EXE:-}" ]; then exit 0; fi' 'cd "${APP_WORKDIR:-/apps}"' 'exec wine "${APP_EXE}" ${APP_ARGS:-}' > /etc/services.d/wine-app/run \
    && chmod +x /etc/services.d/wine-app/run

# Flatten upgraded Ubuntu/Kasm files so the final image does not retain the
# base image's superseded package files in separate layers.
FROM scratch
COPY --from=runtime-build / /

ENV PATH=/lsiopy/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin \
    HOME=/config TERM=xterm DISPLAY=:1 PERL5LIB=/usr/local/bin \
    LANGUAGE=en_US:en LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 \
    S6_CMD_WAIT_FOR_SERVICES_MAXTIME=0 S6_VERBOSITY=1 S6_STAGE2_HOOK=/docker-mods \
    VIRTUAL_ENV=/lsiopy OMP_WAIT_POLICY=PASSIVE GOMP_SPINCOUNT=0 \
    START_DOCKER=false PULSE_RUNTIME_PATH=/defaults \
    NVIDIA_DRIVER_CAPABILITIES=all WINEARCH=win64 WINEDEBUG=-all \
    WINEDLLOVERRIDES=mscoree,mshtml=

LABEL com.kasmweb.image=true org.opencontainers.image.title="Wine KasmVNC base"
ENTRYPOINT ["/init"]
VOLUME ["/config"]
EXPOSE 3000 3001
