## Launch Template ##
resource "aws_launch_template" "api_server" {
  name_prefix   = "${local.project_name}-LT-"
  image_id      = "ami-0fa3fe0fa7920f68e" 
  instance_type = "t3.micro"

  # EC2 Instances
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.ec2.id]
  }

  # Associate IAM Role
  iam_instance_profile {
    arn = aws_iam_instance_profile.instance.arn
  }

  # User Data script to install and start the API
  user_data = base64encode(templatefile("${path.module}/user-data.sh", {
    api_port = local.api_port
  }))

  tags = {
    Name = "${local.project_name}-Instance"
  }
}

## Application Load Balancer (ALB) ##
resource "aws_lb" "alb" {
  name               = "${local.project_name}-ALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = [for s in aws_subnet.public : s.id]

  tags = { Name = "${local.project_name}-ALB" }
}

## Target Group (TG) ##
resource "aws_lb_target_group" "tg" {
  name        = "${local.project_name}-TG"
  port        = local.api_port # Instances are running the API on 8080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id

  # Health Check Configuration
  health_check {
    path                = "/health" # API requirement: /health returns ok
    port                = local.api_port
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }
}

## ALB Listener ##
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

## Auto Scaling Group (ASG) ##
resource "aws_autoscaling_group" "asg" {
  name                      = "${local.project_name}-ASG"
  max_size                  = 3
  min_size                  = 1
  desired_capacity          = 1
  vpc_zone_identifier       = [for s in aws_subnet.private : s.id] # ASG is in PRIVATE subnets
  target_group_arns         = [aws_lb_target_group.tg.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.api_server.id
    version = "$$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${local.project_name}-ASG-Instance"
    propagate_at_launch = true
  }
}
