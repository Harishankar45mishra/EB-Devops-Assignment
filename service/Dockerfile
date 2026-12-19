# ---------- Stage 1: Dependencies ----------
FROM node:22.18.0-alpine3.22 AS builder

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY . .

# ---------- Stage 2: Runtime ----------
FROM node:22.18.0-alpine3.22

WORKDIR /app

COPY --from=builder /app .

RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

USER appuser

EXPOSE 3000

CMD ["node", "src/index.js"]