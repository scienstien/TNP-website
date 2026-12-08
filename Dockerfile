FROM node:24-bookworm-slim

WORKDIR /app

RUN npm install --global npm@11.16.0

COPY package*.json ./
RUN npm ci

COPY . .

RUN DATABASE_URL=postgresql://build:build@127.0.0.1:1/build npm run build

ENV NODE_ENV=production
EXPOSE 3000
CMD ["npm", "start"]
