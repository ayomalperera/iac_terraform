resource "aws_vpc" "main" {

  cidr_block = "10.0.0.0/16"

  enable_dns_hostnames = true
  enable_dns_support   = true


  tags = {
    Name = "nginx-vpc"
  }
}


resource "aws_internet_gateway" "igw" {

  vpc_id = aws_vpc.main.id


  tags = {
    Name = "nginx-igw"
  }
}



resource "aws_subnet" "public1" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.1.0/24"

  availability_zone = "ap-southeast-1a"

  map_public_ip_on_launch = true


  tags = {
    Name = "public-subnet-1"
  }

}



resource "aws_subnet" "public2" {

  vpc_id = aws_vpc.main.id

  cidr_block = "10.0.2.0/24"

  availability_zone = "ap-southeast-1b"

  map_public_ip_on_launch = true


  tags = {
    Name = "public-subnet-2"
  }

}
