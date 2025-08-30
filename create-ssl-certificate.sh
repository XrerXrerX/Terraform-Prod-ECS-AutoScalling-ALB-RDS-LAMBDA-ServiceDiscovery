#!/bin/bash

# Script untuk membuat SSL certificate yang mencakup subdomain
# Pastikan AWS CLI sudah terinstall dan dikonfigurasi

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🔐 Membuat SSL Certificate untuk Subdomain${NC}"
echo "=============================================="

# Input variables
read -p "Masukkan domain utama (contoh: bostoni.com): " DOMAIN
read -p "Masukkan subdomain yang akan digunakan (contoh: ecsfirst): " SUBDOMAIN

if [ -z "$DOMAIN" ] || [ -z "$SUBDOMAIN" ]; then
    echo -e "${RED}❌ Domain dan subdomain harus diisi!${NC}"
    exit 1
fi

FULL_DOMAIN="${SUBDOMAIN}.${DOMAIN}"
WILDCARD_DOMAIN="*.${DOMAIN}"

echo -e "${YELLOW}📝 Domain yang akan dibuat certificate:${NC}"
echo "  - Domain utama: ${DOMAIN}"
echo "  - Wildcard: ${WILDCARD_DOMAIN}"
echo "  - Subdomain: ${FULL_DOMAIN}"
echo ""

# Request certificate
echo -e "${YELLOW}🔐 Requesting SSL certificate...${NC}"
CERT_ARN=$(aws acm request-certificate \
    --domain-name "${WILDCARD_DOMAIN}" \
    --subject-alternative-names "${DOMAIN}" \
    --validation-method DNS \
    --region ap-southeast-1 \
    --query 'CertificateArn' \
    --output text)

echo -e "${GREEN}✅ Certificate berhasil dibuat!${NC}"
echo "Certificate ARN: ${CERT_ARN}"
echo ""

# Get validation records
echo -e "${YELLOW}📋 Validation records untuk DNS:${NC}"
aws acm describe-certificate \
    --certificate-arn "${CERT_ARN}" \
    --region ap-southeast-1 \
    --query 'Certificate.DomainValidationOptions[].ResourceRecord' \
    --output table

echo ""
echo -e "${YELLOW}📝 Langkah selanjutnya:${NC}"
echo "1. Tambahkan validation records di Cloudflare DNS"
echo "2. Tunggu validasi certificate (bisa 5-30 menit)"
echo "3. Update terraform.tfvars dengan ARN baru:"
echo "   ssl_certificate_arn = \"${CERT_ARN}\""
echo "4. Deploy infrastructure dengan terraform apply"
echo ""
echo -e "${GREEN}🎉 Setup certificate selesai!${NC}"
