#!/bin/bash

# =============================================================================
# PHPMYADMIN UBUNTU SETUP SCRIPT
# =============================================================================
# Script ini akan setup phpMyAdmin di Ubuntu 22.04
# =============================================================================

# Update system
echo "🔄 Updating system..."
apt update && apt upgrade -y

# Install required packages
echo "📦 Installing required packages..."
apt install -y apache2 php8.1 php8.1-mysql php8.1-mbstring php8.1-json php8.1-xml php8.1-curl php8.1-gd php8.1-zip php8.1-bcmath php8.1-intl php8.1-xmlrpc php8.1-soap php8.1-ldap php8.1-imap php8.1-fpm unzip wget curl mysql-client

# Enable Apache modules
echo "⚙️  Enabling Apache modules..."
a2enmod rewrite
a2enmod ssl
systemctl restart apache2

# Download and install phpMyAdmin
echo "📁 Installing phpMyAdmin..."
cd /tmp
wget https://files.phpmyadmin.net/phpMyAdmin/5.2.1/phpMyAdmin-5.2.1-all-languages.tar.gz
tar -xzf phpMyAdmin-5.2.1-all-languages.tar.gz
mv phpMyAdmin-5.2.1-all-languages /var/www/html/phpmyadmin
rm phpMyAdmin-5.2.1-all-languages.tar.gz

# Set permissions
echo "🔐 Setting permissions..."
chown -R www-data:www-data /var/www/html/phpmyadmin
chmod -R 755 /var/www/html/phpmyadmin

# Create phpMyAdmin configuration
echo "📝 Creating phpMyAdmin configuration..."
cat > /var/www/html/phpmyadmin/config.inc.php << 'CONFIG_EOF'
<?php
// Blowfish secret untuk enkripsi cookie dan session
$cfg['blowfish_secret'] = 'BLOWFISH_SECRET_PLACEHOLDER';

// Konfigurasi server RDS MySQL
$cfg['Servers'][$i]['auth_type'] = 'cookie';
$cfg['Servers'][$i]['host'] = 'RDS_ENDPOINT_PLACEHOLDER';
$cfg['Servers'][$i]['port'] = '3306';
$cfg['Servers'][$i]['compress'] = false;
$cfg['Servers'][$i]['AllowNoPassword'] = false;

// Konfigurasi umum
$cfg['UploadDir'] = '';
$cfg['SaveDir'] = '';
$cfg['TempDir'] = '/tmp';
$cfg['PmaAbsoluteUri'] = '/phpmyadmin/';
$cfg['LoginCookieValidity'] = 1440;
$cfg['LoginCookieStore'] = 0;
$cfg['LoginCookieDeleteAll'] = true;

// Keamanan tambahan
$cfg['ForceSSL'] = false;
$cfg['AllowArbitraryServer'] = false;
$cfg['LoginCookieRecall'] = false;

// Enable login form dan server info
$cfg['ShowLoginForm'] = true;
$cfg['ShowServerInfo'] = true;
$cfg['ShowPhpInfo'] = true;
$cfg['ShowChgPassword'] = true;
$cfg['ShowCreateDb'] = true;

// Debug mode untuk troubleshooting
$cfg['Debug'] = true;
$cfg['Error_Handler'] = array();
?>
CONFIG_EOF

# Replace placeholders with actual values
sed -i "s/RDS_ENDPOINT_PLACEHOLDER/${rds_endpoint}/g" /var/www/html/phpmyadmin/config.inc.php

# Generate blowfish secret
BLOWFISH_SECRET=$(openssl rand -base64 32)
sed -i "s/BLOWFISH_SECRET_PLACEHOLDER/'$BLOWFISH_SECRET'/" /var/www/html/phpmyadmin/config.inc.php

# Set final permissions
chmod 644 /var/www/html/phpmyadmin/config.inc.php

# Create Apache virtual host
echo "🌐 Creating Apache virtual host..."
cat > /etc/apache2/sites-available/phpmyadmin.conf << 'APACHE_EOF'
<VirtualHost *:80>
    ServerName phpmyadmin.local
    DocumentRoot /var/www/html/phpmyadmin
    
    <Directory /var/www/html/phpmyadmin>
        Options Indexes FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>
    
    ErrorLog /var/log/apache2/phpmyadmin_error.log
    CustomLog /var/log/apache2/phpmyadmin_access.log combined
</VirtualHost>
APACHE_EOF

# Enable site
a2ensite phpmyadmin.conf
a2dissite 000-default.conf

# Restart Apache
systemctl restart apache2

# Test phpMyAdmin
echo "🧪 Testing phpMyAdmin..."
sleep 5
if curl -s -o /dev/null -w "%%{http_code}" http://localhost/phpmyadmin | grep -q "200\|302"; then
    echo "✅ phpMyAdmin is accessible"
else
    echo "❌ phpMyAdmin is not accessible"
fi

# Test RDS connection
echo "🗄️  Testing RDS connection..."
if mysql -h "${rds_endpoint}" -u "${db_username}" -p"${db_password}" -e "SELECT 1;" 2>/dev/null; then
    echo "✅ RDS connection successful"
else
    echo "❌ RDS connection failed"
fi

# Create info file
echo "📄 Creating info file..."
cat > /var/www/html/info.html << 'INFO_EOF'
<!DOCTYPE html>
<html>
<head>
    <title>phpMyAdmin Server Info</title>
</head>
<body>
    <h1>phpMyAdmin Server Information</h1>
    <p><strong>Server:</strong> Ubuntu 22.04</p>
    <p><strong>Instance Type:</strong> t3.small</p>
    <p><strong>phpMyAdmin URL:</strong> <a href="/phpmyadmin">/phpmyadmin</a></p>
    <p><strong>RDS Endpoint:</strong> RDS_ENDPOINT_PLACEHOLDER</p>
    <p><strong>Database:</strong> DB_NAME_PLACEHOLDER</p>
    <p><strong>Username:</strong> DB_USERNAME_PLACEHOLDER</p>
    <p><strong>Setup Time:</strong> $(date)</p>
</body>
</html>
INFO_EOF

# Replace placeholders in info file
sed -i "s/RDS_ENDPOINT_PLACEHOLDER/${rds_endpoint}/g" /var/www/html/info.html
sed -i "s/DB_NAME_PLACEHOLDER/${db_name}/g" /var/www/html/info.html
sed -i "s/DB_USERNAME_PLACEHOLDER/${db_username}/g" /var/www/html/info.html

echo "🎉 phpMyAdmin setup completed!"
echo "🌐 Access phpMyAdmin at: http://$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4)/phpmyadmin"
echo "🔑 Login credentials:"
echo "   Username: ${db_username}"
echo "   Password: ${db_password}"
