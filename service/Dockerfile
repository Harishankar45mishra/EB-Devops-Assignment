# ---------- Stage 1: Source prep ----------
FROM node:22.18.0-bookworm-slim AS builder

WORKDIR /app

COPY package.json ./
COPY src ./src

# ---------- Stage 2: Runtime ----------
FROM gcr.io/distroless/nodejs22-debian12:nonroot

WORKDIR /app

COPY --from=builder /app /app

EXPOSE 3000

CMD ["/app/src/index.js"]
