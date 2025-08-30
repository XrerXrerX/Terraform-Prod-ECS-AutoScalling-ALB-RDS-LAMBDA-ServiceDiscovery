resource "aws_launch_template" "this" {
  name_prefix   = "${var.cluster_name}-lt-"
  image_id = "your-ami-template"
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = var.security_group_ids

  iam_instance_profile {
    name = var.instance_profile_name
  }

  user_data = base64encode(<<EOF
#!/bin/bash
echo ECS_CLUSTER=${var.cluster_name} >> /etc/ecs/ecs.config

# ✅ Siapkan folder Laravel & file log untuk Supervisor
# mkdir -p /ecs/ld-hijau/app_code/storage/logs
# touch /ecs/ld-hijau/app_code/storage/logs/reverb-supervisor.log
# chmod -R 775 /ecs/ld-hijau/app_code
# chown -R 33:33 /ecs/ld-hijau/app_code
EOF
  )

  lifecycle {
    create_before_destroy = true
  }

  tag_specifications {
    resource_type = "instance"
    tags = var.tags
  }
}
