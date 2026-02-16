#!/bin/sh

# Generate CA-signed SSL certificates for test domains
# Creates a local CA that can be shared with all containers on the network

CERT_DIR="/etc/nginx/ssl"
DOMAINS="shiny-fenglisu-229808.netlify.app mock.test rebelboost.test testsiteorigin.test"

# Create certificate directory
mkdir -p ${CERT_DIR}

echo "Creating Certificate Authority..."

# Generate CA private key
openssl genrsa -out ${CERT_DIR}/ca.key 4096

# Generate CA certificate (valid for 10 years)
openssl req -x509 -new -nodes -key ${CERT_DIR}/ca.key \
    -sha256 -days 3650 \
    -out ${CERT_DIR}/ca.crt \
    -subj "/C=US/ST=Test/L=Test/O=RebelBoost/OU=Testing/CN=RebelBoost Test CA"

# Set proper permissions
chmod 644 ${CERT_DIR}/ca.crt
chmod 600 ${CERT_DIR}/ca.key

echo "CA certificate created: ${CERT_DIR}/ca.crt"
echo "Will be copied to shared volume at container startup"
echo ""

# Generate certificates for each domain
for DOMAIN in ${DOMAINS}; do
    echo "Generating certificate for ${DOMAIN}..."

    # Generate domain private key
    openssl genrsa -out ${CERT_DIR}/${DOMAIN}.key 2048

    # Generate certificate signing request (CSR)
    openssl req -new -key ${CERT_DIR}/${DOMAIN}.key \
        -out ${CERT_DIR}/${DOMAIN}.csr \
        -subj "/C=US/ST=Test/L=Test/O=RebelBoost/OU=Testing/CN=${DOMAIN}"

    # Create extensions file for SAN (Subject Alternative Name)
    cat > ${CERT_DIR}/${DOMAIN}.ext << EOF
authorityKeyIdentifier=keyid,issuer
basicConstraints=CA:FALSE
keyUsage = digitalSignature, nonRepudiation, keyEncipherment, dataEncipherment
subjectAltName = @alt_names

[alt_names]
DNS.1 = ${DOMAIN}
EOF

    # Sign the certificate with CA (valid for 1 year)
    openssl x509 -req -in ${CERT_DIR}/${DOMAIN}.csr \
        -CA ${CERT_DIR}/ca.crt \
        -CAkey ${CERT_DIR}/ca.key \
        -CAcreateserial \
        -out ${CERT_DIR}/${DOMAIN}.crt \
        -days 365 \
        -sha256 \
        -extfile ${CERT_DIR}/${DOMAIN}.ext

    # Clean up CSR and extensions file
    rm ${CERT_DIR}/${DOMAIN}.csr ${CERT_DIR}/${DOMAIN}.ext

    # Set proper permissions
    chmod 644 ${CERT_DIR}/${DOMAIN}.crt
    chmod 600 ${CERT_DIR}/${DOMAIN}.key

    echo "Certificate created: ${CERT_DIR}/${DOMAIN}.crt"
    echo ""
done

echo "All certificates generated successfully!"
echo "CA certificate at: ${CERT_DIR}/ca.crt"
echo "Will be copied to shared volume at container startup"