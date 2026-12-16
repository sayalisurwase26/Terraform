resource "aws_instance" "ec2"{
          ami = "ami-088eb9d59b000755d"
          instance_type = "t3-micro"
          key_name = "aws"
          vpc_security_group-ids = ["sg-0b0fca2b92a823446"]
          tags = {
               Name = "my-server"
          }
}



resouce "aws_s3_bucket" "s3" {
        bucket = "sayaliclood.space"
        tag {
            Name = "sayaliclood.space"
        }
}