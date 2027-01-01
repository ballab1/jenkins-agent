ARG FROM_BASE="${FROM_BASE:-${DOCKER_REGISTRY:-}docker.io/jenkins/inbound-agent:3396.ve02b_5cde31b_2-5-alpine-jdk25}"
ARG LANGUAGE="${LANGUAGE:-en_US.UTF-8}"
ARG USER="${USER:-jenkins}"
ARG WORK_DIR="${WORK_DIR:-/home/jenkins}"



FROM $FROM_BASE
ARG LANGUAGE
ARG USER
ARG WORK_DIR

LABEL Maintainers="bobb@k8s.home"
LABEL Version="1.0"
LABEL Description="java agent with basic support for creating other containers"

# Set the environments
ENV LANG=$LANGUAGE
ENV LANGUAGE=$LANGUAGE

USER root
COPY usr/ /usr
COPY requirements.txt /tmp/
WORKDIR /tmp

RUN apk add --no-cache ca-certificates gcc git java-common jq kubectl libffi-dev librdkafka-dev musl-dev python3 py3-pip \
    && pip install --no-cache-dir -r /tmp/requirements.txt --break-system-packages \
    && chmod +x /usr/bin/debugBashScript

RUN wget --no-check-certificate https://anonymous@nas.home:5006/GIT/Soho-Ball.certs/Soho-Ball_CA/certs.tar.gz \
    && tar -xzf certs.tar.gz \
    && mkdir -p /usr/local/share/ca-certificates/ \
    && cp *.crt /usr/local/share/ca-certificates/ \
    && update-ca-certificates -f \
    && keytool -noprompt -storepass changeit -cacerts -import -alias SohoBall_CA.crt -file /usr/local/share/ca-certificates/SohoBall_CA.crt \
    && keytool -noprompt -storepass changeit -cacerts -import -alias SohoBall-Server.crt -file /usr/local/share/ca-certificates/SohoBall-Server.crt \
    && rm -rf /tmp/*

RUN set -x \
    && (cat /etc/os-release || true) && echo \
    && (kubectl version || true) && echo  \
    && (pip --version || true) && echo  \
    && (python --version || true) && echo  \ 
    && (java --version || true) && echo  

USER $USER
WORKDIR $WORK_DIR
