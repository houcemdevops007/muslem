# Construit depuis la racine du dépôt : docker build -f services/api/Dockerfile .
FROM node:22-alpine AS build
WORKDIR /app/services/api
COPY services/api/package.json services/api/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY services/api/tsconfig.json services/api/tsconfig.build.json ./
COPY services/api/src ./src
RUN npm run build && npm prune --omit=dev

FROM node:22-alpine
# Correctifs Alpine publiés depuis l'image de base, et retrait de npm/corepack :
# l'API tourne avec `node` seul, npm ne ferait qu'élargir la surface d'attaque.
RUN apk upgrade --no-cache \
 && rm -rf /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
           /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack
ENV NODE_ENV=production PORT=3000 CONTENT_DIR=/app/content
WORKDIR /app
COPY --from=build /app/services/api/node_modules ./node_modules
COPY --from=build /app/services/api/dist ./dist
COPY content/dist ./content
USER node
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:3000/health || exit 1
CMD ["node", "dist/main.js"]
