# ---------- Builder ----------
FROM debian:bookworm-slim AS builder

RUN apt-get update && apt-get install -y \
    git cmake build-essential pkg-config \
    libjson-c-dev zlib1g-dev libwebsockets-dev libuv1-dev \
    && rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/tsl0922/ttyd.git /tmp/ttyd && \
    cd /tmp/ttyd && \
    mkdir build && cd build && \
    cmake .. -DCMAKE_BUILD_TYPE=Release && \
    make -j"$(nproc)" && \
    make install


FROM hackinglab/debian-base-hl:3.2
LABEL maintainer="Ivan Buetler <ivan.buetler@hacking-lab.com>"

RUN apt-get update && apt-get install -y \
    bash \
    libjson-c5 \
    zlib1g \
    libuv1 \
    libwebsockets17 \
    libwebsockets-evlib-uv \
    hydra \
    nmap \
    curl \
    dnsutils \
    ca-certificates \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# Metasploit installieren (Rapid7 Omnibus)
RUN curl https://raw.githubusercontent.com/rapid7/metasploit-omnibus/master/config/templates/metasploit-framework-wrappers/msfupdate.erb \
      -o /tmp/msfinstall && \
    chmod 755 /tmp/msfinstall && \
    /tmp/msfinstall && \
    rm /tmp/msfinstall


COPY --from=builder /usr/local/bin/ttyd /usr/local/bin/ttyd

ADD root /

EXPOSE 7681


