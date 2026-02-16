#!/bin/sh
set -e

# Copy CA certificate to shared volume at runtime
# (volumes are not mounted during build, so this must happen at container start)
if [ -f /etc/nginx/ssl/ca.crt ]; then
    echo "Copying CA certificate to shared volume..."
    cp /etc/nginx/ssl/ca.crt /shared-ca/ca.crt
    chmod 644 /shared-ca/ca.crt
    echo "CA certificate available at /shared-ca/ca.crt"
else
    echo "WARNING: CA certificate not found at /etc/nginx/ssl/ca.crt"
fi

# Start nginx
exec nginx -g "daemon off;"
