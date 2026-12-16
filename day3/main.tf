data "aws_vpc" "default"{
       default = "true"
}

resource "aws_security_group" "sg"{
     name = "my_sg"
     description = "my_sg"
     vpc_id = data.aws_vpc.default.id
     ingress {
       from_port = 80
       to_port  = 80
       protocol = "tcp"
       cidr_blocks = ["0.0.0.0/0"]
     }

       ingress {
       from_port = 22
       to_port  = 22
       protocol = "tcp"
       cidr_blocks = ["0.0.0.0/0"]
     }

     egress {
           from_port = 0
           to_port = 0
           protocol = -1
           cidr_blocks = ["0.0.0.0/0"]

     }

     tags = {
        Name ="my_sg"
     }
 

}

resource "aws_instance" "ec2" {
      ami = "var.ami"
      instance_type = "var.aws_instance_type"
      key_name = "aws"
      vpc_security_group_ids = [data.aws_vpc.default.id]
      tags = {
        Name = "my-server"
      }

      root_block_device {

        volume_size = 10
        volume_type = "gp3"
      }
}