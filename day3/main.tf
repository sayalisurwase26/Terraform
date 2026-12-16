data "aws_security_group" "default_sg"{
       name = "default"
}

resource "aws_instance" "ec2" {
      ami = "var.ami"
      instance_type = "var.aws_instance_type"
      key_name = "aws"
      vpc_security_group_ids = ["data.aws_security_group.default_sg.id"]
      tag {
        Name = "my-server"
      }

      root_block_device {

        volume_size = 10
        volume_type = "gp3"
      }
}