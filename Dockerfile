# Use Node.js 20 Alpine as base image
FROM node:20-alpine

# Set working directory
WORKDIR /app

# Copy package files
COPY strapi-app/package*.json ./

# Install build dependencies required for native modules like better-sqlite3 AND sharp
RUN apk add --no-cache \
    python3 \
    make \
    g++ \
    vips-dev \
    pkgconfig

# Install dependencies (use install instead of ci because package-lock may be absent)
RUN npm install --production

# Install sharp specifically for Alpine Linux
RUN npm install --os=linux --libc=musl --cpu=x64 sharp

# Copy Strapi app source code
COPY strapi-app/ .

# Create necessary directories
RUN mkdir -p .tmp

# Expose port 1337
EXPOSE 1337

# Set environment variables
ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=1337

# Start Strapi in development mode (as per requirements)
CMD ["npm", "run", "develop"]