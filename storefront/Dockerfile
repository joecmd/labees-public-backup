FROM node:22-alpine

WORKDIR /app
ENV NODE_ENV=production

COPY package.json server.mjs index.html ./
COPY assets ./assets

USER node
EXPOSE 8080
CMD ["node", "server.mjs"]
