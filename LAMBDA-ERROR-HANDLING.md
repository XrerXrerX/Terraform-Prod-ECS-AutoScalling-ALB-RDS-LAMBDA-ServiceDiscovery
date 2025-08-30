<!-- @format -->

# 🔧 LAMBDA ERROR HANDLING & RETRY LOGIC

## 📋 **OVERVIEW**

Lambda function untuk monitoring ECS lifecycle hooks telah ditingkatkan dengan **comprehensive error handling** dan **retry logic** untuk memastikan reliability dan robustness.

## 🚀 **ENHANCEMENTS**

### **✅ RETRY LOGIC:**

- **Max Retries**: 3 attempts per operation
- **Exponential Backoff**: 1s, 2s, 4s delays
- **ThrottlingException Handling**: Automatic retry with backoff
- **Specific Error Handling**: Different strategies for different errors

### **✅ ERROR HANDLING:**

- **ClientError Detection**: AWS API specific errors
- **ValidationError Handling**: Instance not found scenarios
- **ResourceNotFoundException**: Lifecycle hook not found
- **ThrottlingException**: Rate limiting protection
- **General Exception**: Fallback error handling

### **✅ CONFIGURATION VALIDATION:**

- **Environment Variables**: Required variables validation
- **Missing Config**: Early failure with clear error messages
- **Configuration Logging**: Clear visibility of settings

## 🔍 **DETAILED ERROR HANDLING**

### **1. CONFIGURATION VALIDATION:**

```python
def validate_config():
    """Validate Lambda configuration"""
    missing_vars = []
    if not ASG_NAME:
        missing_vars.append('ASG_NAME')
    if not CLUSTER_NAME:
        missing_vars.append('CLUSTER_NAME')
    if not REGION:
        missing_vars.append('REGION')
    if not HOOK_NAME:
        missing_vars.append('HOOK_NAME')

    if missing_vars:
        raise ValueError(f"Missing required environment variables: {', '.join(missing_vars)}")
```

### **2. GET TERMINATING INSTANCES:**

```python
def get_terminating_instances():
    """Get instances in Terminating:Wait state with retry logic"""
    max_retries = 3
    retry_delay = 1

    for attempt in range(max_retries):
        try:
            response = autoscaling.describe_auto_scaling_groups(
                AutoScalingGroupNames=[ASG_NAME]
            )
            # ... success logic
        except ClientError as e:
            error_code = e.response['Error']['Code']
            if error_code == 'ThrottlingException':
                if attempt < max_retries - 1:
                    log_message(f"ThrottlingException, retrying in {retry_delay}s", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2  # Exponential backoff
                    continue
            # ... error handling
```

### **3. GET INSTANCE ARN:**

```python
def get_instance_arn(instance_id):
    """Get ECS container instance ARN with retry logic"""
    max_retries = 3
    retry_delay = 1

    for attempt in range(max_retries):
        try:
            response = ecs.list_container_instances(cluster=CLUSTER_NAME)
            # ... success logic
        except ClientError as e:
            error_code = e.response['Error']['Code']
            if error_code == 'ThrottlingException':
                # ... retry logic
            # ... error handling
```

### **4. GET TASK COUNT:**

```python
def get_task_count(instance_arn):
    """Get number of tasks on instance with retry logic"""
    max_retries = 3
    retry_delay = 1

    for attempt in range(max_retries):
        try:
            response = ecs.list_tasks(
                cluster=CLUSTER_NAME,
                containerInstance=instance_arn
            )
            return len(response['taskArns'])
        except ClientError as e:
            # ... retry logic
```

### **5. COMPLETE LIFECYCLE ACTION:**

```python
def complete_lifecycle_action(instance_id):
    """Complete lifecycle action for instance with retry logic"""
    max_retries = 3
    retry_delay = 1

    for attempt in range(max_retries):
        try:
            response = autoscaling.complete_lifecycle_action(
                LifecycleHookName=HOOK_NAME,
                AutoScalingGroupName=ASG_NAME,
                InstanceId=instance_id,
                LifecycleActionResult='CONTINUE'
            )
            return True
        except ClientError as e:
            error_code = e.response['Error']['Code']
            error_message = e.response['Error']['Message']

            # Handle specific error cases
            if error_code == 'ValidationError' and 'not found' in error_message.lower():
                log_message(f"Instance {instance_id} not found, may have been already completed", 'WARNING')
                return True  # Consider this a success
            elif error_code == 'ThrottlingException':
                # ... retry logic
            elif error_code == 'ResourceNotFoundException':
                log_message(f"Lifecycle hook '{HOOK_NAME}' not found", 'ERROR')
                return False
            # ... other error handling
```

## 📊 **ERROR CATEGORIES**

### **1. THROTTLING EXCEPTIONS:**

- **Cause**: AWS API rate limiting
- **Action**: Retry with exponential backoff
- **Max Retries**: 3 attempts
- **Delay**: 1s, 2s, 4s

### **2. VALIDATION ERRORS:**

- **Cause**: Instance not found in lifecycle hook
- **Action**: Consider as success (already completed)
- **Logging**: Warning level

### **3. RESOURCE NOT FOUND:**

- **Cause**: Lifecycle hook doesn't exist
- **Action**: Fail immediately
- **Logging**: Error level

### **4. GENERAL EXCEPTIONS:**

- **Cause**: Unexpected errors
- **Action**: Retry with exponential backoff
- **Max Retries**: 3 attempts

## 🔍 **HANDLER ERROR HANDLING**

### **1. CONFIGURATION VALIDATION:**

```python
try:
    validate_config()
except ValueError as e:
    error_msg = str(e)
    log_message(error_msg, 'ERROR')
    return {
        'statusCode': 500,
        'body': json.dumps({'error': error_msg})
    }
```

### **2. INSTANCE PROCESSING:**

```python
for instance_id in terminating_instances:
    try:
        # Process instance
        if complete_lifecycle_action(instance_id):
            completed_count += 1
            log_message(f"✅ Successfully completed lifecycle action for instance {instance_id}")
        else:
            error_count += 1
            log_message(f"❌ Failed to complete lifecycle action for instance {instance_id}", 'ERROR')
    except Exception as e:
        error_count += 1
        log_message(f"❌ Error processing instance {instance_id}: {str(e)}", 'ERROR')
        continue
```

### **3. RESPONSE HANDLING:**

```python
return {
    'statusCode': 200 if error_count == 0 else 207,  # 207 = Multi-Status
    'body': json.dumps({
        'processed_instances': processed_count,
        'completed_actions': completed_count,
        'error_count': error_count,
        'message': 'Lifecycle hook monitoring completed',
        'success': error_count == 0
    })
}
```

## 📈 **MONITORING & LOGGING**

### **1. LOG LEVELS:**

- **INFO**: Normal operations, success messages
- **WARNING**: Retry attempts, non-critical issues
- **ERROR**: Failures, missing resources

### **2. LOG FORMAT:**

```
2024-01-15 10:30:00 - Starting ECS Lifecycle Hook Auto-Cleanup...
2024-01-15 10:30:01 - Configuration validated - ASG: ld-hijau-cluster-asg, Cluster: ld-hijau-cluster
2024-01-15 10:30:02 - Found 1 instances in Terminating:Wait state
2024-01-15 10:30:03 - Processing instance: i-0b9362123dbdf43b7 (1/1)
2024-01-15 10:30:04 - Instance i-0b9362123dbdf43b7 has 0 tasks
2024-01-15 10:30:05 - ✅ Successfully completed lifecycle action for instance i-0b9362123dbdf43b7
2024-01-15 10:30:06 - 📊 Summary - Processed: 1, Completed: 1, Errors: 0
```

### **3. ERROR LOGS:**

```
2024-01-15 10:30:00 - ThrottlingException, retrying in 1s (attempt 1/3)
2024-01-15 10:30:01 - Instance i-0b9362123dbdf43b7 not found, may have been already completed
2024-01-15 10:30:02 - ❌ Failed to complete lifecycle action for instance i-0b9362123dbdf43b7
2024-01-15 10:30:03 - 📊 Summary - Processed: 1, Completed: 0, Errors: 1
```

## 🎯 **BENEFITS**

### **1. RELIABILITY:**

- **Automatic Retry**: Handles transient failures
- **Exponential Backoff**: Prevents overwhelming AWS APIs
- **Graceful Degradation**: Continues processing other instances

### **2. MONITORING:**

- **Detailed Logging**: Clear visibility into operations
- **Error Tracking**: Count and categorize errors
- **Success Metrics**: Track completion rates

### **3. DEBUGGING:**

- **Specific Error Messages**: Clear identification of issues
- **Configuration Validation**: Early detection of setup problems
- **Step-by-step Logging**: Easy troubleshooting

### **4. OPERATIONAL:**

- **Non-blocking**: One instance failure doesn't stop others
- **Status Reporting**: Clear success/failure indicators
- **Resource Protection**: Prevents API throttling

## 🔧 **CONFIGURATION**

### **Environment Variables:**

```bash
ASG_NAME=ld-hijau-cluster-asg
CLUSTER_NAME=ld-hijau-cluster
REGION=ap-southeast-1
HOOK_NAME=ecs-managed-draining-termination-hook
```

### **Retry Configuration:**

```python
max_retries = 3        # Number of retry attempts
retry_delay = 1        # Initial delay in seconds
# Exponential backoff: 1s, 2s, 4s
```

## 🎉 **CONCLUSION**

**Enhanced error handling memberikan:**

- ✅ **Reliability** - Automatic retry dengan exponential backoff
- ✅ **Robustness** - Handles berbagai jenis AWS errors
- ✅ **Monitoring** - Detailed logging dan error tracking
- ✅ **Debugging** - Clear error messages dan step-by-step logging
- ✅ **Operational** - Non-blocking processing dan status reporting

**Lambda function sekarang lebih robust dan reliable untuk production use!** 🚀
