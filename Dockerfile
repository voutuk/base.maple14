# syntax=docker/dockerfile:1.6
FROM debian:buster AS builder

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /opt

# Base tools for fetching sources; the main build dependencies are installed by the script itself
RUN echo "deb http://archive.debian.org/debian buster main contrib non-free" > /etc/apt/sources.list \
    && echo "deb http://archive.debian.org/debian-security buster/updates main contrib non-free" >> /etc/apt/sources.list \
    && echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until \
    && apt-get update \
    && apt-get install -y git

COPY . /opt/linux.base
RUN mkdir -p /opt/sysroot

# Run the existing build script to assemble the sysroot
RUN bash /opt/linux.base/create.sh

FROM scratch AS artifact
COPY --from=builder /opt/sysroot/ /
