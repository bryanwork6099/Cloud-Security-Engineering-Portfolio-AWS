data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_iam_role" "ec2_ssm" {
  name = "${var.project_name}-${var.environment}-ec2-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-ec2-ssm-role"
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2_ssm" {
  name = "${var.project_name}-${var.environment}-ec2-ssm-profile"
  role = aws_iam_role.ec2_ssm.name

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-ec2-ssm-profile"
  })
}

resource "aws_instance" "app" {
  for_each = var.instances

  ami                         = data.aws_ssm_parameter.al2023_ami.value
  instance_type               = var.instance_type
  subnet_id                   = each.value
  vpc_security_group_ids      = [var.app_security_group_id]
  associate_public_ip_address = false
  iam_instance_profile        = aws_iam_instance_profile.ec2_ssm.name

  user_data_replace_on_change = true

  user_data = <<-USERDATA
    #!/bin/bash
    set -euxo pipefail

    dnf install -y nginx

    systemctl enable --now amazon-ssm-agent

    cat > /etc/nginx/conf.d/portfolio-app.conf <<'NGINX'
    server {
        listen 8080;
        server_name _;

        location / {
            default_type text/plain;
            return 200 "Cloud Security Portfolio application endpoint\n";
        }

        location /health {
            default_type text/plain;
            return 200 "healthy\n";
        }
    }
    NGINX

    systemctl enable --now nginx
    nginx -t
    systemctl reload nginx
  USERDATA

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  credit_specification {
    cpu_credits = "standard"
  }

  monitoring = false

  tags = merge(var.common_tags, {
    Name        = "${var.project_name}-${var.environment}-${each.key}"
    Role        = "application"
    Environment = var.environment
  })

  depends_on = [
    aws_iam_role_policy_attachment.ssm_core
  ]
}