
# Stage 1: Build the C++ application
FROM gcc:14 AS builder

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && case "$(dpkg --print-architecture)" in \
        amd64) cmake_arch=x86_64; cmake_sha=83b71181fb62b4fe8f26067a9321448572e7a43bd04ff6c7f54a24c33698f16d ;; \
        arm64) cmake_arch=aarch64; cmake_sha=3bec208f11ed96c173032eeaf97937c54dd246acefee22acd7794a6b4e70d536 ;; \
        *) echo "Unsupported architecture for CMake 4.5.1: $(dpkg --print-architecture)" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://cmake.org/files/v4.5/cmake-4.5.1-linux-${cmake_arch}.tar.gz" -o /tmp/cmake.tar.gz \
    && echo "${cmake_sha}  /tmp/cmake.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/cmake.tar.gz --strip-components=1 -C /usr/local \
    && cmake --version \
    && rm /tmp/cmake.tar.gz \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/app

COPY src/. ./

RUN g++ -std=c++23 -Wall -Wextra main.cpp -o my_app

# Stage 2: Runtime image using the same Debian release as gcc:14.
FROM debian:trixie-slim AS runtime

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends libstdc++6 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /usr/src/app/my_app ./my_app
COPY src/clients_info.dat ./clients_info.dat

CMD ["./my_app"]