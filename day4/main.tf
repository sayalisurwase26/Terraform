resource "aws_vpc" "my_vpc" {
    cidr_block = "10.0.0.0/16"
    tags = {
        Name = "my_vpc"
    }
  
}

resource "aws_subnet" "public_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.0.0/20"
    map_public_ip_on_launch = true
    availability_zone = "us-west-2"
    tags = {
      Name = "public_subnet"
    }
  
}

resource "aws_subnet" "private_subnet" {
    vpc_id = aws_vpc.my_vpc.id
    cidr_block = "10.0.16.0/20"
    map_public_ip_on_launch = false
    availability_zone = "us-west-2"
    tags = {
      Name = "private_subnet"
    }
  
}

resource "aws_internet_gateway" "IGW" {
    vpc_id = aws_vpc.my_vpc.id
    tags = {
      Name = "my_igw"
    }
  
}

resource "aws_eip" "nat_eip" {
    domain = "vpc"
    tags = {
      Name = "nat_eip"
    }
  
}

resource "aws_nat_gateway" "nat_gateway" {
    subnet_id = aws_subnet.public_subnet
    allocation_id = aws.aws_eip.nat_eip.id
    tags = {
      Name = "nat_gateway"
    }
  
}


resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.my_vpc.id
    route = {
        gateway_id = aws_internet_gateway.IGW.id
        cidr_block = "0.0.0.0/0"
    }
    tags = {
      Name = "public_rt"
    }
  
}


resource "aws_route_table_association" "public_rt_ass" {
    subnet_id = aws_subnet.public_subnet.id
    route_table_id = aws_route_table.public_rt.id
  
}

resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.my_vpc.id
    route = {
        gateway_id = aws_internet_gateway.IGW.id
        cidr_block = "0.0.0.0/0"
    }
    tags = {
      Name = "private_rt"
    }
  
}

resource "aws_route_table_association" "priavte_rt_ass" {
    subnet_id = aws_subnet.private_subnet.id
    route_table_id = aws_route_table.priavte_rt.id
  
}


resource "aws_security_group" "sg" {
    name = "my_sg"
    description = "my_sg"
    vpc_id = aws_vpc.my_vpc.id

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
    cidr_blocks = ["0.0.0.0/0"]
  }

   egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

   tags = {
     name = "my_sg"
   }


}

  

resource "aws_instance" "public_instance" {
    ami = var.ami
    instance_type = var.aws_instance_type
    key_name = "aws"
    subnet_id = aws_subnet.public_subnet.id
    associate_public_ip_address = "true"
    vpc_security_group_ids = [aws_security_group.sg.id]
    user_data = file("./user_data.sh")
    tags = {
      name ="public_instance"
    }
    root_block_device {
      volume_size = 8
      volume_type = "gp3"
    }



  
}

resource "aws_instance" "private_instance" {
    ami = var.ami
    instance_type = var.aws_instance_type
    key_name = "aws"
    subnet_id = aws_subnet.private_subnet.id
    associate_public_ip_address = "false"
    vpc_security_group_ids = [aws_security_group.sg.id]
    depends_on = [ aws_instance.public_instance.id ]
    user_data = file("./user_data.sh")
    tags = {
      name ="private_instance"
    }
    root_block_device {
      volume_size = 8
      volume_type = "gp3"
    }



  
}
