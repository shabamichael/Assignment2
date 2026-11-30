
# =====================================
# STAGE 1: BUILD
# =====================================

FROM gcc:14 AS builder

WORKDIR /usr/src/app

COPY src/. ./

RUN g++ -std=c++23 -Wall -Wextra main.cpp -o my_app

# =====================================
# STAGE 2: PRODUCTION
# =====================================
# Stage 2: Runtime image using the same Debian release as gcc:14.
FROM debian:trixie-slim AS production

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/src/app/my_app ./my_app
COPY src/clients_info.dat ./clients_info.dat

CMD ["./my_app"]