ARG BASEIMAGE="library/alpine:3.22.1"
FROM ${BASEIMAGE}

ARG IMAGE_VERSION="dev"
ARG LFTP_UID="100"
ARG LFTP_GID="101"
ARG APK_UPGRADE="false"

LABEL org.opencontainers.image.authors="nmeyer"
LABEL org.opencontainers.image.title="lftp"
LABEL org.opencontainers.image.version=$IMAGE_VERSION
LABEL org.opencontainers.image.description="Application lftp"
LABEL org.opencontainers.image.source="https://gitlab.com/container6552434/lftp"

# Pre-create apache user/group with desired UID/GID before package install
RUN addgroup -g ${LFTP_GID} -S lftp && \
    adduser -u ${LFTP_UID} -G lftp -S -D -H lftp

RUN set -eux; \
    if [ "$APK_UPGRADE" = "true" ]; then \
        apk update && apk --no-cache upgrade; \
    fi; \
    apk add --no-cache lftp openssh-client sshpass


# Write image version for runtime inspection
RUN printf "%s\n" "$IMAGE_VERSION" > /etc/image-version

RUN mkdir -p "/app" && chown -R lftp:lftp "/app"

VOLUME /app
USER lftp
WORKDIR /app
ENTRYPOINT ["/usr/bin/lftp"]
CMD []
