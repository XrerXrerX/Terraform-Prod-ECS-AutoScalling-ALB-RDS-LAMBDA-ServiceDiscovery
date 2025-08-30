#!/bin/bash

# Update system
yum update -y

# Install essential packages
yum install -y \
    openssh-server \
    openssh-clients \
    htop \
    vim \
    wget \
    curl \
    unzip \
    git \
    jq \
    aws-cli \
    httpd \
    php \
    php-mysql \
    php-mbstring \
    php-json \
    php-xml \
    php-curl \
    mariadb-client

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

# Configure Apache for phpMyAdmin
cat > /etc/httpd/conf.d/phpmyadmin.conf << 'EOF'
Alias /phpmyadmin /var/www/html/phpmyadmin

<Directory /var/www/html/phpmyadmin>
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
EOF

# Download and install phpMyAdmin
cd /tmp
wget https://files.phpmyadmin.net/phpMyAdmin/5.2.1/phpMyAdmin-5.2.1-all-languages.tar.gz
tar -xzf phpMyAdmin-5.2.1-all-languages.tar.gz
mv phpMyAdmin-5.2.1-all-languages /var/www/html/phpmyadmin
rm phpMyAdmin-5.2.1-all-languages.tar.gz

# Create phpMyAdmin configuration with RDS settings
cat > /var/www/html/phpmyadmin/config.inc.php << 'EOF'
<?php
// Blowfish secret untuk enkripsi cookie dan session
// bisa gunakan random string dengan openssl rand -base64 32 
$cfg['blowfish_secret'] = 'f8eda9979f6069ba4d3ee5b4e08c5ab0d58a47ac078368435268deaa54dd9b58';

// Konfigurasi server RDS MySQL
$cfg['Servers'][$i]['auth_type'] = 'config';
$cfg['Servers'][$i]['host'] = 'RDS_ENDPOINT_PLACEHOLDER';  // Akan diganti dengan RDS endpoint
$cfg['Servers'][$i]['port'] = '3306';
$cfg['Servers'][$i]['user'] = 'ld_hijau_user';
$cfg['Servers'][$i]['password'] = 'secret123';
$cfg['Servers'][$i]['compress'] = false;
$cfg['Servers'][$i]['AllowNoPassword'] = false;

// Konfigurasi umum
$cfg['UploadDir'] = '';
$cfg['SaveDir'] = '';
$cfg['TempDir'] = '/tmp';
$cfg['PmaAbsoluteUri'] = '/phpmyadmin/';
$cfg['LoginCookieValidity'] = 1440;  // 24 menit
$cfg['LoginCookieStore'] = 0;
$cfg['LoginCookieDeleteAll'] = true;

// Keamanan tambahan
$cfg['ForceSSL'] = false;  // Set true jika menggunakan HTTPS
$cfg['AllowArbitraryServer'] = false;
$cfg['LoginCookieRecall'] = false;
?>
EOF

# Set proper permissions
chown -R apache:apache /var/www/html/phpmyadmin
chmod -R 755 /var/www/html/phpmyadmin

# Restart Apache
systemctl restart httpd

# Configure SSH for better security
cat > /etc/ssh/sshd_config << 'EOF'
Port 22
Protocol 2
HostKey /etc/ssh/ssh_host_rsa_key
HostKey /etc/ssh/ssh_host_ecdsa_key
HostKey /etc/ssh/ssh_host_ed25519_key
UsePrivilegeSeparation yes
KeyRegenerationInterval 3600
ServerKeyBits 1024
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 120
PermitRootLogin no
StrictModes yes
RSAAuthentication yes
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
IgnoreRhosts yes
RhostsRSAAuthentication no
HostbasedAuthentication no
PermitEmptyPasswords no
ChallengeResponseAuthentication no
PasswordAuthentication no
X11Forwarding yes
X11DisplayOffset 10
PrintMotd no
PrintLastLog yes
TCPKeepAlive yes
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
UsePAM yes
ClientAliveInterval 300
ClientAliveCountMax 2
EOF

# Restart SSH service
systemctl restart sshd
systemctl enable sshd

# Set hostname
hostnamectl set-hostname ${hostname}

# Create SSH directory for ec2-user
mkdir -p /home/ec2-user/.ssh
chown ec2-user:ec2-user /home/ec2-user/.ssh
chmod 700 /home/ec2-user/.ssh

# Create the SSH private key file
cat > /home/ec2-user/.ssh/your-key-sever-pem.pem << 'EOF'
-----BEGIN RSA PRIVATE KEY-----
MIIEpQIBAAKCAQEAwmtQvSc9AhOYBu9KwZgy52YH3ybPJkLWvNtMydYhxzskcqnY
Pe/bVmxcZAwzNGkglTYaTYGRhtV/RBYcW+0ELmODNpyHRaWrXJWxF5sl9Us3WhJB
0JIlZKJnzdodfWpp7SBsfCxkXMfbDC9Kd4g0mGIG6l+9pq8PlC/ChWpxtE7olS88
7j7nyyGw7/xFZ5pMm71OKo89F6pEekbnUbW56UYm419aANAaZ79XPmnorYjcYX6C
vK+HYetTCUdQzxpu6d0iDupnHwu5k9iiyEfv9pCn+/YwxEH01k21ipjLhe3mSu3n
Ls9ZjQ4PPFtWslhTETvWnR18jzGRRwapWXUnkwIDAQABAoIBAQCm61I/hE/J156/
3XTWb+DMcPozKfPSCrKpJLNx2snXbrylQZNp4ePz+Eb+ksbnqZaS5QeCIcsa83Q3
tbAVcJIVbdS673roXguZCuAnv0nApxpX17Lv6nn2Q8VRpIGLKvDU6PCbT9W/Hsu/
U17g720Qo6ECWr7OPCDo/nRI7ZG/1jw3EWvucwFVBcN8I603VbzPJ4m+A629nV9j
2Eru3x1k56Fzx3ds8SB8vqexRcUTIETxMnerUkHsKAddXmqepXSy8QgAtGJrdyBU
/J1DWYp+5X5DcHjdYHG874i/a/Jj6ODLxjr4w/YBOQFL7Gj8BRaWcbdaFR3TYtAn
I6wPVHxJAoGBAOmTrAoWxUGa00uFklCzN8VIMRIqdGUMu2GnNw3UVVlndp7n7CDR
jGoS5qZSLAenHqnCauEoHc0YocWw3NhGGBdtikOiy1NCbE0HYJbt+FMIlkUDmn6i
z+IcmRsjicKE7cdBzYoqWLpaeTURGW2mZzIUa1T13Gmu5mHW+4AiuuqFAoGBANUV
UImL7oFuZo2Ny+RSK4DiaZfZFHGMqe9MgUHeegp0CdtvqOn0I1jp07BfZLfxAJDy
7lZsmaN41jpD8EPV1xcjDM2bk/NdHSlUlIkdxCoPd/63jrhAL89ttJhxHEjsflwL
ba/w4bEdFXrhLz5BtwRRNxqbdrTZWQ8+c8gBDUE3AoGBALGoL0dxMFGI6ENd8f7N
gZLdKO2vOt6NA4zv+VDceppItpGAxznjCFC51ZMVlwWvGAR4qoBc2eXgYVMTBba+
AZ74Ixz0mn/WWrdv8Ah8Mc8+DcWqSv0c6s8Jf26D5kj8gDp5E1OOh/Qd0mkJe3TK
B12w6D4zzpTXgcVTFfHM+KxdAoGBAKKPhkfJN4YLAbYQbXKctY+4K7Kq7AvMsoBb
r2jfH+AFstd0EjuaA7V7fgJaZG5oMHRkwSux4mxybY0583ztEREXrlbV0EOjz/GO
E1ugF922u2baBsnOPitTmKmL8XY45hW2qlHFxYjnlVGPpgkq/UMP6qgj3qYOAwG8
NXxqQQB1AoGAL0nvxQu4JECIFfZCqZVlT/JgD9QVoNKYlgyyKlBPWlRvXbLaH2a4
c4M+u7rz0nIjvglT12p+Ub3HTrDT0PPgMyLAz0lhr9PouHN6Mx4yihch19KcC8qD
ReV0nE5/MDTieLgjLlduYYq+jLJZwSnnyR5IwcDmcFgavEfC90F2Ogk=
-----END RSA PRIVATE KEY-----
EOF

# Set proper permissions for the key file
chown ec2-user:ec2-user /home/ec2-user/.ssh/your-key-sever-pem.pem
chmod 600 /home/ec2-user/.ssh/your-key-sever-pem.pem

# Create SSH config for easier access to private instances
cat > /home/ec2-user/.ssh/config << 'EOF'
# SSH Config for Private Instances
# This file contains configurations for connecting to private instances

# Default settings for all hosts
Host *
    StrictHostKeyChecking no
    UserKnownHostsFile /dev/null
    ServerAliveInterval 60
    ServerAliveCountMax 3

# Example configurations for private instances
# Uncomment and modify as needed

# Host private-app
#     HostName <PRIVATE-IP>
#     User ec2-user
#     IdentityFile ~/.ssh/your-key-sever-pem.pem
#     IdentitiesOnly yes

# Host private-mysql
#     HostName <PRIVATE-IP>
#     User ec2-user
#     IdentityFile ~/.ssh/your-key-sever-pem.pem
#     IdentitiesOnly yes

# Host private-ecs
#     HostName <PRIVATE-IP>
#     User ec2-user
#     IdentityFile ~/.ssh/your-key-sever-pem.pem
#     IdentitiesOnly yes
EOF

# Set proper permissions for SSH config
chown ec2-user:ec2-user /home/ec2-user/.ssh/config
chmod 600 /home/ec2-user/.ssh/config

# Create a welcome message
cat > /etc/motd << 'EOF'
╔══════════════════════════════════════════════════════════════╗
║                    BASTION HOST SERVER                      ║
║                                                              ║
║  This is a secure bastion host for accessing private        ║
║  instances in the VPC.                                       ║
║                                                              ║
║  SSH Key Location: ~/.ssh/your-key-sever-pem.pem                 ║
║                                                              ║
║  To connect to private instances:                            ║
║  ssh -i ~/.ssh/your-key-sever-pem.pem ec2-user@<private-ip>      ║
║                                                              ║
║  Or use SSH config file for easier access.                  ║
╚══════════════════════════════════════════════════════════════╝
EOF

# Create helper scripts
cat > /home/ec2-user/connect-to-private.sh << 'EOF'
#!/bin/bash

echo "Bastion Host - Private Instance Connection Helper"
echo "================================================"
echo ""
echo "Available commands:"
echo "1. List ECS tasks: aws ecs list-tasks --cluster <cluster-name>"
echo "2. Get task details: aws ecs describe-tasks --cluster <cluster-name> --tasks <task-id>"
echo "3. Connect to private instance: ssh -i ~/.ssh/your-key-sever-pem.pem ec2-user@<private-ip>"
echo ""
echo "Example:"
echo "ssh -i ~/.ssh/your-key-sever-pem.pem ec2-user@10.0.1.100"
echo ""
echo "To find private IPs:"
echo "aws ecs list-tasks --cluster ld-hijau-cluster"
echo "aws ecs describe-tasks --cluster ld-hijau-cluster --tasks <task-id>"
echo ""
EOF

chmod +x /home/ec2-user/connect-to-private.sh
chown ec2-user:ec2-user /home/ec2-user/connect-to-private.sh

# Create a script to find and connect to ECS tasks
cat > /home/ec2-user/find-and-connect.sh << 'EOF'
#!/bin/bash

CLUSTER_NAME="ld-hijau-cluster"
REGION="ap-southeast-1"

echo "Finding ECS tasks in cluster: $CLUSTER_NAME"
echo "============================================"

# List all tasks
TASKS=$(aws ecs list-tasks --cluster $CLUSTER_NAME --region $REGION --query 'taskArns' --output text 2>/dev/null)

if [ -z "$TASKS" ]; then
    echo "No tasks found in cluster"
    exit 1
fi

echo "Found tasks:"
for task in $TASKS; do
    TASK_ID=$(echo $task | cut -d'/' -f3)
    TASK_STATUS=$(aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $task --region $REGION --query 'tasks[0].lastStatus' --output text)
    TASK_IP=$(aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $task --region $REGION --query 'tasks[0].attachments[0].details[?name==`privateIPv4Address`].value|[0]' --output text)
    
    echo "Task: $TASK_ID"
    echo "Status: $TASK_STATUS"
    echo "Private IP: $TASK_IP"
    echo "SSH Command: ssh -i ~/.ssh/your-key-sever-pem.pem ec2-user@$TASK_IP"
    echo "---"
done

echo ""
echo "To connect to a specific task, use:"
echo "ssh -i ~/.ssh/your-key-sever-pem.pem ec2-user@<private-ip>"
EOF

chmod +x /home/ec2-user/find-and-connect.sh
chown ec2-user:ec2-user /home/ec2-user/find-and-connect.sh

# Install AWS CLI v2 if not already installed
if ! command -v aws &> /dev/null; then
    curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
    unzip awscliv2.zip
    ./aws/install
    rm -rf aws awscliv2.zip
fi

# Configure AWS CLI for the region
mkdir -p /home/ec2-user/.aws
cat > /home/ec2-user/.aws/config << 'EOF'
[default]
region = ap-southeast-1
output = json
EOF

chown -R ec2-user:ec2-user /home/ec2-user/.aws

echo "Bastion host setup completed successfully!"
echo "SSH key has been installed at: /home/ec2-user/.ssh/your-key-sever-pem.pem"
echo "You can now connect to private instances using this key." 