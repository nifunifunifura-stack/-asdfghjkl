# syntax=docker/dockerfile:1.7

ARG CHROME_IMAGE=ghcr.io/linuxserver/chrome:latest

FROM node:24-bookworm-slim AS selkies-build

ARG SELKIES_RELEASE=2.3.1

RUN apt-get update \
    && apt-get install --no-install-recommends -y ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch "${SELKIES_RELEASE}" \
    https://github.com/selkies-project/selkies.git /src

# タッチパッドスクロール感度を 0.5 倍に調整（sed で直接書き換え）
RUN cd /src/web/selkies-web-core \
    && sed -i '/const FINGER_SCROLL_END_MS = 200;/a const FINGER_SCROLL_SENSITIVITY = 0.5;' lib/input.ts \
    && sed -i 's/const dx = event.deltaX \* scale.x \* axis;/const dx = event.deltaX * scale.x * axis * FINGER_SCROLL_SENSITIVITY;/' lib/input.ts \
    && sed -i 's/const dy = event.deltaY \* scale.y \* axis;/const dy = event.deltaY * scale.y * axis * FINGER_SCROLL_SENSITIVITY;/' lib/input.ts \
    && npm install \
    && npm run build --ignore-scripts

# gendb.ts を実行（TypeScriptファイルなので --experimental-strip-types を使用）
RUN --mount=type=secret,id=github_token,target=/run/secrets/github_token,required=false \
    cd /src/web/selkies-web-core \
    && node --experimental-strip-types gendb.ts

RUN cd /src/web/selkies-dashboard \
    && npm install \
    && npm run build

FROM ${CHROME_IMAGE}

COPY --from=selkies-build /src/web/selkies-dashboard/dist/ /usr/share/selkies/selkies-dashboard/
COPY Google_Classroom_Logo.png /usr/share/selkies/selkies-dashboard/icon.png
COPY Google_Classroom_Logo.png /usr/share/selkies/selkies-dashboard/icon-512.png