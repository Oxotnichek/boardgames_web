FROM node:20-alpine
WORKDIR /app
COPY package.json ./
COPY mock-server.js ./
COPY seed ./seed
ENV PORT=8080
ENV HOST=0.0.0.0
ENV CORS_ORIGIN=https://oxotnichek.github.io,http://localhost:5555
EXPOSE 8080
CMD ["node", "mock-server.js"]
