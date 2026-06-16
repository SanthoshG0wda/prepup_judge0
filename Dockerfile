ARG JUDGE0_VERSION=1.13.1

FROM judge0/judge0:${JUDGE0_VERSION}

LABEL org.opencontainers.image.title="Edvolve Judge0 Service"
LABEL org.opencontainers.image.description="Judge0 runtime image for Edvolve code execution"
LABEL org.opencontainers.image.source="https://github.com/judge0/judge0"

# Runtime configuration is injected by docker-compose through judge0.conf.
# Keep secrets out of the image so the same image can be reused safely.
