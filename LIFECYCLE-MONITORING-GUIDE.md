<!-- @format -->

# 🔧 ECS LIFECYCLE HOOK AUTO-CLEANUP GUIDE

## 📋 **OVERVIEW**

Script otomatis untuk monitoring dan auto-cleanup ECS lifecycle hooks yang stuck di `terminate:wait` state. Script ini akan mengecek setiap 5-10 menit dan auto-complete lifecycle action jika instance tidak ada tasks.

## 🚀 **QUICK START**

### **Linux/Ubuntu/Amazon Linux:**

```bash
# 1. Download scripts
chmod +x monitor-lifecycle-hooks.sh
chmod +x setup-lifecycle-monitor.sh

# 2. Setup otomatis (run as root)
sudo ./setup-lifecycle-monitor.sh

# 3. Test manual
./monitor-lifecycle-hooks.sh
```

### **Windows:**

```powershell
# 1. Run PowerShell as Administrator
# 2. Set execution policy
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 3. Run script
.\monitor-lifecycle-hooks.ps1

# 4. Setup scheduled task (optional)
# Create scheduled task to run every 5 minutes
```

## 📁 **FILES**

| File                            | Description                      |
| ------------------------------- | -------------------------------- |
| `monitor-lifecycle-hooks.sh`    | Main monitoring script (Linux)   |
| `monitor-lifecycle-hooks.ps1`   | Main monitoring script (Windows) |
| `setup-lifecycle-monitor.sh`    | Setup script untuk Linux         |
| `LIFECYCLE-MONITORING-GUIDE.md` | This documentation               |

## ⚙️ **CONFIGURATION**

### **Environment Variables:**

```bash
# AWS Configuration
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="ap-southeast-1"

# Or use AWS CLI
aws configure
```

### **Script Parameters:**

```bash
# Linux
./monitor-lifecycle-hooks.sh

# Windows
.\monitor-lifecycle-hooks.ps1 -Region "ap-southeast-1" -AsgName "ld-hijau-cluster-asg"
```

## 🔍 **HOW IT WORKS**

### **1. Detection:**

- Mengecek instance di `Terminating:Wait` state
- Menggunakan AWS CLI untuk query Auto Scaling Group

### **2. Analysis:**

- Mengecek apakah instance masih ada di ECS
- Menghitung jumlah tasks di instance
- Mengecek status tasks (running, draining, stopped)

### **3. Action:**

- Jika tidak ada tasks → Auto-complete lifecycle action
- Jika masih ada tasks → Log status dan tunggu
- Jika instance tidak ada di ECS → Force complete

### **4. Logging:**

- Semua aktivitas di-log ke file
- Colored output untuk easy monitoring
- Timestamp untuk tracking

## 📊 **MONITORING**

### **Check Status:**

```bash
# Linux - Check systemd timer
systemctl status ecs-lifecycle-monitor.timer

# Linux - Check logs
tail -f /var/log/ecs-lifecycle-cleanup.log

# Windows - Check logs
Get-Content C:\logs\ecs-lifecycle-cleanup.log -Wait
```

### **Manual Run:**

```bash
# Linux
./monitor-lifecycle-hooks.sh

# Windows
.\monitor-lifecycle-hooks.ps1
```

### **Check AWS Resources:**

```bash
# Check Auto Scaling Group
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names ld-hijau-cluster-asg \
  --region ap-southeast-1

# Check ECS Cluster
aws ecs describe-clusters \
  --clusters ld-hijau-cluster \
  --region ap-southeast-1

# Check Lifecycle Hooks
aws autoscaling describe-lifecycle-hooks \
  --auto-scaling-group-name ld-hijau-cluster-asg \
  --region ap-southeast-1
```

## 🛠️ **TROUBLESHOOTING**

### **Common Issues:**

**1. AWS CLI not found:**

```bash
# Ubuntu/Debian
sudo apt-get update && sudo apt-get install -y awscli

# Amazon Linux/CentOS
sudo yum install -y awscli

# Windows
# Download from AWS website
```

**2. AWS credentials not configured:**

```bash
aws configure
# Enter your Access Key ID, Secret Access Key, Region
```

**3. Permission denied:**

```bash
# Linux
chmod +x monitor-lifecycle-hooks.sh
sudo ./setup-lifecycle-monitor.sh

# Windows
# Run PowerShell as Administrator
```

**4. Script not running:**

```bash
# Check systemd timer
systemctl status ecs-lifecycle-monitor.timer

# Check cron job
crontab -l

# Check logs
tail -f /var/log/ecs-lifecycle-cleanup.log
```

### **Manual Lifecycle Action:**

```bash
# Complete lifecycle action manually
aws autoscaling complete-lifecycle-action \
  --region ap-southeast-1 \
  --lifecycle-hook-name ecs-managed-draining-termination-hook \
  --auto-scaling-group-name ld-hijau-cluster-asg \
  --instance-id i-xxxxxxxxx \
  --lifecycle-action-result CONTINUE
```

## 📈 **PERFORMANCE**

### **Resource Usage:**

- **CPU**: Minimal (hanya saat run)
- **Memory**: < 10MB
- **Network**: AWS API calls setiap 5 menit
- **Storage**: Log file (~1MB per day)

### **Frequency:**

- **Default**: Setiap 5 menit
- **Configurable**: Edit timer/cron schedule
- **Manual**: Run anytime

## 🔒 **SECURITY**

### **Best Practices:**

1. **IAM Roles**: Gunakan IAM roles untuk EC2 instances
2. **Least Privilege**: Minimal permissions untuk monitoring
3. **Log Rotation**: Rotate log files regularly
4. **Access Control**: Restrict access to monitoring scripts

### **Required Permissions:**

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "autoscaling:DescribeAutoScalingGroups",
        "autoscaling:CompleteLifecycleAction",
        "ecs:ListContainerInstances",
        "ecs:ListTasks",
        "ecs:DescribeTasks"
      ],
      "Resource": "*"
    }
  ]
}
```

## 📝 **LOGS**

### **Log Format:**

```
2024-01-15 10:30:00 - Starting ECS Lifecycle Hook Auto-Cleanup...
2024-01-15 10:30:01 - Checking for instances in Terminating:Wait state...
2024-01-15 10:30:02 - Found instances in Terminating:Wait: i-0b9362123dbdf43b7
2024-01-15 10:30:03 - Processing instance: i-0b9362123dbdf43b7
2024-01-15 10:30:04 - Instance i-0b9362123dbdf43b7 has 0 tasks
2024-01-15 10:30:05 - Instance i-0b9362123dbdf43b7 has no tasks, completing lifecycle action...
2024-01-15 10:30:06 - Successfully completed lifecycle action for instance i-0b9362123dbdf43b7
2024-01-15 10:30:07 - ECS Lifecycle Hook Auto-Cleanup completed!
```

### **Log Locations:**

- **Linux**: `/var/log/ecs-lifecycle-cleanup.log`
- **Windows**: `C:\logs\ecs-lifecycle-cleanup.log`
- **Systemd**: `journalctl -u ecs-lifecycle-monitor.service`

## 🎯 **BENEFITS**

### **1. Automation:**

- Tidak perlu manual intervention
- 24/7 monitoring
- Immediate response

### **2. Cost Optimization:**

- Mencegah instance stuck (biaya)
- Optimal resource utilization
- Faster scaling operations

### **3. Reliability:**

- Mencegah autoscaling failures
- Consistent behavior
- Better user experience

### **4. Monitoring:**

- Comprehensive logging
- Easy troubleshooting
- Performance tracking

## 🔄 **MAINTENANCE**

### **Regular Tasks:**

1. **Log Rotation**: Rotate logs weekly
2. **Script Updates**: Update scripts as needed
3. **Permission Review**: Review IAM permissions
4. **Performance Monitoring**: Monitor script performance

### **Updates:**

```bash
# Update scripts
git pull origin main

# Restart monitoring
sudo systemctl restart ecs-lifecycle-monitor.timer

# Check status
sudo systemctl status ecs-lifecycle-monitor.timer
```

## 📞 **SUPPORT**

### **Debug Mode:**

```bash
# Enable debug logging
export DEBUG=1
./monitor-lifecycle-hooks.sh

# Windows
$env:DEBUG=1
.\monitor-lifecycle-hooks.ps1
```

### **Contact:**

- Check logs first
- Review AWS CloudWatch metrics
- Check ECS service events
- Verify Auto Scaling Group events

---

**🎉 Script ini akan mengatasi masalah lifecycle hooks yang stuck secara otomatis!**
