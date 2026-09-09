FROM node:20-bookworm-slim AS build
WORKDIR /app

# the web build resolves react-router-dom and tailwind from the workspace root
COPY package.json package-lock.json ./
RUN npm ci

COPY shared/ ./shared/

COPY server/package.json server/package-lock.json ./server/
RUN npm ci --prefix server

COPY server/ ./server/
RUN npm run build --prefix server

COPY web/package.json web/package-lock.json ./web/
RUN npm ci --prefix web

COPY web/ ./web/
RUN npm run build --prefix web

FROM node:20-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production

COPY server/package.json server/package-lock.json ./server/
RUN npm ci --omit=dev --prefix server && npm cache clean --force

COPY --from=build /app/server/dist ./server/dist
COPY --from=build /app/web/dist ./web/dist

USER node
EXPOSE 8080
CMD ["node", "server/dist/src/index.js"]
