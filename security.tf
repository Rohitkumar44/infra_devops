## Security Groups ##

# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "${local.project_name}-ALB-SG"
  vpc_id      = aws_vpc.main.id
  description = "Allows HTTP/HTTPS from Internet to ALB"

  ingress {
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    protocol    = "tcp"
    from_port   = 443
    to_port     = 443
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Security Group
resource "aws_security_group" "ec2" {
  name        = "${local.project_name}-EC2-SG"
  vpc_id      = aws_vpc.main.id
  description = "Allows traffic from ALB to EC2 on API port"

  # Ingress rule
  ingress {
    protocol        = "tcp"
    from_port       = local.api_port
    to_port         = local.api_port
    security_groups = [aws_security_group.alb.id]
    description     = "Allow ALB traffic to API port"
  }

  # Egress rule
  egress {
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}


# IAM Policy Document 
data "aws_iam_policy_document" "instance_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# IAM Role
resource "aws_iam_role" "instance" {
  name               = "${local.project_name}-EC2-Role"
  assume_role_policy = data.aws_iam_policy_document.instance_assume_role.json
}

# Attach Managed Policies
resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "logs" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Instance Profile
resource "aws_iam_instance_profile" "instance" {
  name = "${local.project_name}-Instance-Profile"
  role = aws_iam_role.instance.name
}
