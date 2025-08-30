import json
import boto3
import os
import logging
import time
from datetime import datetime
from botocore.exceptions import ClientError, WaiterError

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Initialize AWS clients
autoscaling = boto3.client('autoscaling', region_name=os.environ['REGION'])
ecs = boto3.client('ecs', region_name=os.environ['REGION'])

# Configuration from environment variables
ASG_NAME = os.environ.get('ASG_NAME', '')
CLUSTER_NAME = os.environ.get('CLUSTER_NAME', '')
REGION = os.environ.get('REGION', '')
HOOK_NAME = os.environ.get('HOOK_NAME', '')

# Validate configuration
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
    
    log_message(f"Configuration validated - ASG: {ASG_NAME}, Cluster: {CLUSTER_NAME}, Region: {REGION}, Hook: {HOOK_NAME}")

def log_message(message, level='INFO'):
    """Log message with timestamp"""
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    log_entry = f"{timestamp} - {message}"
    
    if level == 'ERROR':
        logger.error(log_entry)
    elif level == 'WARNING':
        logger.warning(log_entry)
    else:
        logger.info(log_entry)

def get_terminating_instances():
    """Get instances in Terminating:Wait state with retry logic"""
    max_retries = 3
    retry_delay = 1
    
    for attempt in range(max_retries):
        try:
            response = autoscaling.describe_auto_scaling_groups(
                AutoScalingGroupNames=[ASG_NAME]
            )
            
            if not response['AutoScalingGroups']:
                log_message(f"Auto Scaling Group '{ASG_NAME}' not found", 'WARNING')
                return []
            
            asg = response['AutoScalingGroups'][0]
            terminating_instances = []
            
            for instance in asg['Instances']:
                if instance['LifecycleState'] == 'Terminating:Wait':
                    terminating_instances.append(instance['InstanceId'])
            
            if terminating_instances:
                log_message(f"Found {len(terminating_instances)} instances in Terminating:Wait state")
            
            return terminating_instances
            
        except ClientError as e:
            error_code = e.response['Error']['Code']
            if error_code == 'ThrottlingException':
                if attempt < max_retries - 1:
                    log_message(f"ThrottlingException, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries})", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2  # Exponential backoff
                    continue
            log_message(f"ClientError getting terminating instances: {error_code} - {str(e)}", 'ERROR')
            return []
        except Exception as e:
            if attempt < max_retries - 1:
                log_message(f"Error getting terminating instances, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries}): {str(e)}", 'WARNING')
                time.sleep(retry_delay)
                retry_delay *= 2
                continue
            log_message(f"Error getting terminating instances after {max_retries} attempts: {str(e)}", 'ERROR')
            return []
    
    return []

def get_instance_arn(instance_id):
    """Get ECS container instance ARN with retry logic"""
    max_retries = 3
    retry_delay = 1
    
    for attempt in range(max_retries):
        try:
            response = ecs.list_container_instances(
                cluster=CLUSTER_NAME
            )
            
            for instance_arn in response['containerInstanceArns']:
                if instance_id in instance_arn:
                    return instance_arn
            
            log_message(f"Instance {instance_id} not found in ECS cluster '{CLUSTER_NAME}'", 'WARNING')
            return None
            
        except ClientError as e:
            error_code = e.response['Error']['Code']
            if error_code == 'ThrottlingException':
                if attempt < max_retries - 1:
                    log_message(f"ThrottlingException getting instance ARN, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries})", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2
                    continue
            log_message(f"ClientError getting instance ARN for {instance_id}: {error_code} - {str(e)}", 'ERROR')
            return None
        except Exception as e:
            if attempt < max_retries - 1:
                log_message(f"Error getting instance ARN for {instance_id}, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries}): {str(e)}", 'WARNING')
                time.sleep(retry_delay)
                retry_delay *= 2
                continue
            log_message(f"Error getting instance ARN for {instance_id} after {max_retries} attempts: {str(e)}", 'ERROR')
            return None
    
    return None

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
            
            task_count = len(response['taskArns'])
            return task_count
            
        except ClientError as e:
            error_code = e.response['Error']['Code']
            if error_code == 'ThrottlingException':
                if attempt < max_retries - 1:
                    log_message(f"ThrottlingException getting task count, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries})", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2
                    continue
            log_message(f"ClientError getting task count: {error_code} - {str(e)}", 'ERROR')
            return 0
        except Exception as e:
            if attempt < max_retries - 1:
                log_message(f"Error getting task count, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries}): {str(e)}", 'WARNING')
                time.sleep(retry_delay)
                retry_delay *= 2
                continue
            log_message(f"Error getting task count after {max_retries} attempts: {str(e)}", 'ERROR')
            return 0
    
    return 0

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
            
            log_message(f"Successfully completed lifecycle action for instance {instance_id}")
            return True
            
        except ClientError as e:
            error_code = e.response['Error']['Code']
            error_message = e.response['Error']['Message']
            
            # Handle specific error cases
            if error_code == 'ValidationError' and 'not found' in error_message.lower():
                log_message(f"Instance {instance_id} not found in lifecycle hook, may have been already completed", 'WARNING')
                return True  # Consider this a success
            elif error_code == 'ThrottlingException':
                if attempt < max_retries - 1:
                    log_message(f"ThrottlingException completing lifecycle action, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries})", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2
                    continue
            elif error_code == 'ResourceNotFoundException':
                log_message(f"Lifecycle hook '{HOOK_NAME}' not found for instance {instance_id}", 'ERROR')
                return False
            else:
                log_message(f"ClientError completing lifecycle action for {instance_id}: {error_code} - {error_message}", 'ERROR')
                if attempt < max_retries - 1:
                    log_message(f"Retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries})", 'WARNING')
                    time.sleep(retry_delay)
                    retry_delay *= 2
                    continue
                return False
                
        except Exception as e:
            if attempt < max_retries - 1:
                log_message(f"Error completing lifecycle action for {instance_id}, retrying in {retry_delay}s (attempt {attempt + 1}/{max_retries}): {str(e)}", 'WARNING')
                time.sleep(retry_delay)
                retry_delay *= 2
                continue
            log_message(f"Error completing lifecycle action for {instance_id} after {max_retries} attempts: {str(e)}", 'ERROR')
            return False
    
    return False

def handler(event, context):
    """Main Lambda handler function with comprehensive error handling"""
    try:
        log_message("Starting ECS Lifecycle Hook Auto-Cleanup...")
        
        # Validate configuration
        try:
            validate_config()
        except ValueError as e:
            error_msg = str(e)
            log_message(error_msg, 'ERROR')
            return {
                'statusCode': 500,
                'body': json.dumps({'error': error_msg})
            }
        
        # Get instances in Terminating:Wait state
        terminating_instances = get_terminating_instances()
        
        if not terminating_instances:
            log_message("No instances in Terminating:Wait state. All good!")
            return {
                'statusCode': 200,
                'body': json.dumps({
                    'processed_instances': 0,
                    'completed_actions': 0,
                    'message': 'No instances to process'
                })
            }
        
        log_message(f"Found instances in Terminating:Wait: {', '.join(terminating_instances)}")
        
        processed_count = 0
        completed_count = 0
        error_count = 0
        
        # Process each terminating instance
        for instance_id in terminating_instances:
            try:
                processed_count += 1
                log_message(f"Processing instance: {instance_id} ({processed_count}/{len(terminating_instances)})")
                
                # Check if instance still exists in ECS
                instance_arn = get_instance_arn(instance_id)
                
                if not instance_arn:
                    log_message(f"Instance {instance_id} not found in ECS, completing lifecycle action...")
                    if complete_lifecycle_action(instance_id):
                        completed_count += 1
                        log_message(f"✅ Successfully completed lifecycle action for instance {instance_id}")
                    else:
                        error_count += 1
                        log_message(f"❌ Failed to complete lifecycle action for instance {instance_id}", 'ERROR')
                    continue
                
                # Check number of tasks on the instance
                task_count = get_task_count(instance_arn)
                log_message(f"Instance {instance_id} has {task_count} tasks")
                
                if task_count == 0:
                    log_message(f"Instance {instance_id} has no tasks, completing lifecycle action...")
                    if complete_lifecycle_action(instance_id):
                        completed_count += 1
                        log_message(f"✅ Successfully completed lifecycle action for instance {instance_id}")
                    else:
                        error_count += 1
                        log_message(f"❌ Failed to complete lifecycle action for instance {instance_id}", 'ERROR')
                else:
                    log_message(f"Instance {instance_id} still has {task_count} tasks, waiting for draining...")
                    
                    # Log task status for monitoring
                    try:
                        tasks_response = ecs.list_tasks(
                            cluster=CLUSTER_NAME,
                            containerInstance=instance_arn
                        )
                        
                        if tasks_response['taskArns']:
                            tasks_detail = ecs.describe_tasks(
                                cluster=CLUSTER_NAME,
                                tasks=tasks_response['taskArns']
                            )
                            
                            for task in tasks_detail['tasks']:
                                task_status = task.get('lastStatus', 'UNKNOWN')
                                task_arn = task.get('taskArn', 'UNKNOWN')
                                log_message(f"Task {task_arn} status: {task_status}")
                    except Exception as e:
                        log_message(f"Error getting task details for instance {instance_id}: {str(e)}", 'WARNING')
                        
            except Exception as e:
                error_count += 1
                log_message(f"❌ Error processing instance {instance_id}: {str(e)}", 'ERROR')
                continue
        
        # Final summary
        log_message(f"ECS Lifecycle Hook Auto-Cleanup completed!")
        log_message(f"📊 Summary - Processed: {processed_count}, Completed: {completed_count}, Errors: {error_count}")
        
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
        
    except Exception as e:
        error_msg = f"Critical error in Lambda handler: {str(e)}"
        log_message(error_msg, 'ERROR')
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': error_msg,
                'processed_instances': 0,
                'completed_actions': 0,
                'error_count': 1
            })
        }
