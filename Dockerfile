FROM nginx:alpine

# Install OpenSSL for certificate generation
RUN apk add --no-cache openssl

# Copy all static files to nginx document root
COPY *.html /usr/share/nginx/html/
COPY *.css /usr/share/nginx/html/
COPY *.js /usr/share/nginx/html/
COPY *.txt /usr/share/nginx/html/
COPY *.png /usr/share/nginx/html/
COPY *.xml /usr/share/nginx/html/
COPY *.json /usr/share/nginx/html/
COPY *.jsonld /usr/share/nginx/html/

# Copy images directory
COPY images /usr/share/nginx/html/images

# Copy js directory
COPY js /usr/share/nginx/html/js

# Ensure all files have proper read permissions and directories are accessible
RUN find /usr/share/nginx/html -type f -exec chmod 644 {} \; && \
    find /usr/share/nginx/html -type d -exec chmod 755 {} \;

# Copy nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy and run certificate generation script
COPY generate-certs.sh /tmp/generate-certs.sh
RUN chmod +x /tmp/generate-certs.sh && \
    /tmp/generate-certs.sh && \
    rm /tmp/generate-certs.sh

# Copy entrypoint script that will copy CA cert to shared volume at runtime
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Expose both HTTP and HTTPS ports
EXPOSE 80 443

ENTRYPOINT ["/entrypoint.sh"]