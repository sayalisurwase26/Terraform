
data "aws_vpc" "default" {
  default = true
}

# Target Group
resource "aws_lb_target_group" "tg" {
  name     = "tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id

  health_check {
    path = "/"
  }
}

# Security Group
resource "aws_security_group" "my_sg" {
  name        = "my_sg"
  description = "my_sg"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["YOUR_PUBLIC_IP/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Application Load Balancer
resource "aws_lb" "alb" {
  name               = "alb"
  load_balancer_type = "application"
  internal           = false

  security_groups = [aws_security_group.my_sg.id]

  subnets = [
    "subnet-034c07aeed30e0581",
    "subnet-0c904078bf0803d10"
  ]

  tags = {
    Name = "alb"
  }
}

# Listener
resource "aws_lb_listener" "lb_listener" {
  port              = 80
  protocol          = "HTTP"
  load_balancer_arn = aws_lb.alb.arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn
  }
}

# Launch Template
resource "aws_launch_template" "lt" {
  name_prefix   = "webtemplate"
  image_id      = "ami-0b536f690ea18620e"
  key_name      = "aws"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.my_sg.id
  ]

  user_data = filebase64("./user_data.sh")
}

# Auto Scaling Group
resource "aws_autoscaling_group" "asg" {
  name             = "asg"
  desired_capacity = 2
  min_size         = 1
  max_size         = 5

  health_check_type = "ELB"

  target_group_arns = [
    aws_lb_target_group.tg.arn
  ]

  vpc_zone_identifier = [
    "subnet-034c07aeed30e0581",
    "subnet-0c904078bf0803d10"
  ]

  launch_template {
    id      = aws_launch_template.lt.id
    version = "$Latest"
  }
}
