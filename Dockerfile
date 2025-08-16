# ---------- build stage ----------
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
# Build Angular into a known folder so we don't care about project name in angular.json
RUN npm run build -- --configuration production --output-path=dist/web

# ---------- runtime stage ----------
FROM nginx:alpine
# We need envsubst to inject $PORT into nginx.conf from our template
RUN apk add --no-cache gettext
# Copy our config template
COPY nginx.conf.template /etc/nginx/nginx.conf.template
# Copy built files from the previous stage
COPY --from=build /app/dist/web /usr/share/nginx/html

# Cloud Run will inject PORT; keep a default for local testing
ENV PORT=8080
EXPOSE 8080

# Replace ${PORT} in the template, then start Nginx in the foreground
CMD ["/bin/sh","-c","envsubst '$PORT $BACKEND_URL' </etc/nginx/nginx.conf.template >/etc/nginx/nginx.conf && nginx -g 'daemon off;'"]
