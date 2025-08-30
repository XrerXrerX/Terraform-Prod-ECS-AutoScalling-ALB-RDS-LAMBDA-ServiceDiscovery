<!-- @format -->

# 🐘 phpMyAdmin Ubuntu Instance Guide

## 📋 Overview

phpMyAdmin sekarang berjalan di instance Ubuntu terpisah dengan spesifikasi:

- **Instance Type**: t3.small
- **OS**: Ubuntu 22.04 LTS
- **Tag Name**: phpmyadmin-ecs
- **PHP Version**: 8.1
- **Apache**: 2.4

## 🏗️ Infrastructure

### **Instance Details:**

- ✅ **Ubuntu 22.04 LTS** - Latest stable version
- ✅ **t3.small** - 2 vCPU, 2 GB RAM
- ✅ **20 GB GP2** - Encrypted root volume
- ✅ **Elastic IP** - Static public IP
- ✅ **Security Group** - Port 22 (SSH), 80 (HTTP), 443 (HTTPS)

### **Network Configuration:**

- ✅ **Public Subnet** - Internet access
- ✅ **Security Group** - Controlled access
- ✅ **RDS Access** - Connect ke MySQL database

## 🚀 Deployment

### **Step 1: Deploy Infrastructure**

```bash
# Deploy dengan Terraform
terraform plan
terraform apply
```

### **Step 2: Get Instance Information**

```bash
# Get public IP
terraform output phpmyadmin_instance_public_ip

# Get phpMyAdmin URL
terraform output phpmyadmin_instance_url

# Get SSH command
terraform output phpmyadmin_ssh_command
```

### **Step 3: Access phpMyAdmin**

```bash
# Open browser dan akses:
http://<public-ip>/phpmyadmin

# Login credentials:
Username: ld_hijau_user
Password: secret123
```

## 🔧 SSH Access

### **Connect ke Instance:**

```bash
# SSH command (dari terraform output)
ssh -i your-key-sever-pem.pem ubuntu@<public-ip>

# Atau manual:
ssh -i your-key-sever-pem.pem ubuntu@<public-ip>
```

### **Check Services:**

```bash
# Check Apache status
sudo systemctl status apache2

# Check PHP version
php -v

# Check phpMyAdmin
ls -la /var/www/html/phpmyadmin/

# Check Apache logs
sudo tail -f /var/log/apache2/phpmyadmin_error.log
```

## 📊 Monitoring

### **System Resources:**

```bash
# Check CPU and Memory
htop

# Check disk usage
df -h

# Check Apache processes
ps aux | grep apache
```

### **Application Logs:**

```bash
# Apache access logs
sudo tail -f /var/log/apache2/phpmyadmin_access.log

# Apache error logs
sudo tail -f /var/log/apache2/phpmyadmin_error.log

# PHP error logs
sudo tail -f /var/log/php8.1-fpm.log
```

## 🔧 Troubleshooting

### **Jika phpMyAdmin Tidak Bisa Diakses:**

1. **Check Apache Status:**

   ```bash
   sudo systemctl status apache2
   sudo systemctl restart apache2
   ```

2. **Check PHP Modules:**

   ```bash
   php -m | grep mysql
   sudo apt install php8.1-mysql
   ```

3. **Check RDS Connection:**

   ```bash
   mysql -h <rds-endpoint> -u ld_hijau_user -psecret123 -e "SELECT 1;"
   ```

4. **Check Security Group:**
   - Port 80 harus open
   - RDS security group harus allow dari instance

### **Jika Login Form Tidak Muncul:**

1. **Check phpMyAdmin Config:**

   ```bash
   sudo nano /var/www/html/phpmyadmin/config.inc.php
   ```

2. **Verify Configuration:**

   ```bash
   # Check auth_type
   grep "auth_type" /var/www/html/phpmyadmin/config.inc.php
   # Should be: $cfg['Servers'][$i]['auth_type'] = 'cookie';
   ```

3. **Restart Apache:**
   ```bash
   sudo systemctl restart apache2
   ```

## 🔒 Security

### **Security Features:**

- ✅ **Encrypted Volume** - Root volume encrypted
- ✅ **Security Groups** - Controlled network access
- ✅ **Blowfish Secret** - Secure cookie encryption
- ✅ **HTTPS Ready** - SSL certificate can be added

### **Best Practices:**

- 🔒 **Change Default Password** - Update database password
- 🔒 **Restrict SSH Access** - Use key-based authentication only
- 🔒 **Regular Updates** - Keep Ubuntu and packages updated
- 🔒 **Backup Configuration** - Backup phpMyAdmin config

## 📈 Scaling

### **Vertical Scaling:**

```bash
# Upgrade instance type (via Terraform)
instance_type = "t3.medium"  # 2 vCPU, 4 GB RAM
instance_type = "t3.large"   # 2 vCPU, 8 GB RAM
```

### **Horizontal Scaling:**

- Multiple phpMyAdmin instances
- Load balancer for distribution
- Auto scaling group

## 💰 Cost Optimization

### **Current Costs (t3.small):**

- **EC2 Instance**: ~$15/month
- **EBS Volume**: ~$2/month
- **Elastic IP**: Free (when attached)
- **Data Transfer**: ~$1-5/month

### **Cost Reduction:**

- **t3.micro**: ~$8/month (1 vCPU, 1 GB RAM)
- **Spot Instance**: ~50% savings
- **Reserved Instance**: ~30% savings

## 📝 Summary

**phpMyAdmin Ubuntu Instance:**

- ✅ **Separate from Bastion** - Dedicated instance
- ✅ **Ubuntu 22.04** - Latest LTS version
- ✅ **t3.small** - Adequate resources
- ✅ **Auto Setup** - User data script
- ✅ **RDS Integration** - Connect ke MySQL
- ✅ **Monitoring Ready** - Logs and metrics
- ✅ **Security Hardened** - Best practices applied

**Access:**

- 🌐 **Web**: http://<public-ip>/phpmyadmin
- 🔑 **SSH**: ssh -i your-key-sever-pem.pem ubuntu@<public-ip>
- 📊 **Login**: ld_hijau_user / secret123
