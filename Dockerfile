FROM node:24-bookworm-slim AS builder


WORKDIR /app

RUN npm install --global npm@11.16.0

COPY package*.json ./
RUN npm ci

COPY . .

RUN DATABASE_URL=postgresql://build:build@127.0.0.1:1/build npm run build

FROM node:24-bookworm-slim AS migrate

WORKDIR /app

COPY --from=builder /app/docker/migrate/package.json /app/docker/migrate/package-lock.json ./
RUN npm ci

COPY --from=builder /app/drizzle.config.ts ./
COPY --from=builder /app/db/schema.ts ./db/schema.ts
COPY --from=builder /app/drizzle/ ./drizzle/

CMD ["npm", "run", "db:migrate"]

FROM node:24-bookworm-slim AS production
WORKDIR /app
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static
COPY --from=builder /app/public ./public

ENV NODE_ENV=production
ENV HOST_NAME=0.0.0
ENV PORT=3000


EXPOSE 3000

CMD ["node", "server.js"]


