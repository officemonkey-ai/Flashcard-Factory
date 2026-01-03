# Use a lightweight Node.js base image
FROM node:alpine

# Install http-server globally
RUN npm install -g http-server

# Set the working directory inside the container
WORKDIR /app

# Copy your static files (index.html) into the container
COPY . .

# Expose port 8080 (default for http-server)
EXPOSE 8080

# Start the server
# -p 8080: Port 8080
# -c-1: Disable caching (useful for dev tools like this)
CMD ["http-server", ".", "-p", "8080", "-c-1"]