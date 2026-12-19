# Stage 1: build React
FROM node:24-alpine AS frontend-builder
WORKDIR /app
COPY ./Frontend/package*.json ./
RUN npm install --loglevel=http
COPY ./Frontend ./
RUN npm run build

# Stage 2: backend
FROM node:24-alpine
WORKDIR /app
COPY ./Backend/package*.json ./
RUN npm install
COPY ./Backend ./
COPY --from=frontend-builder /app/dist ./public
CMD ["node", "server.js"]