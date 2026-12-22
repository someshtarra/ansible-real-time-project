provider "aws" {
    region = "us-east-1"
}

resource "aws_key_pair" "key_pair" {
    key_name = "MYKEY"
    public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQCjJqvYqT8reStaZSAzeUViNkH9qDkXeY8hFAkj+CwEI5FcMMkggIaFrWfcIyzffpc2JsoYAJlp8zud4SU10AJOFstaLuYLD1p/uBt7D1FCkofG3CBTntQv0ulycZ12/VI3/JTnrSUNxVAD2gVTfZaJ9oAFqWE1ioFro7Nv+xtkiCxCR/9NV1b3InYsV/0dimjNQgmeS6JkVuvwoKkAMEcUsNb5cx1LIbEfxgr3UkNV2AGQ78seQ4LkZrkFu8OtR2dkbwtXO0tpIVI2GfelIVk5ERjo9NSdsb7lfLHNEPDr+qP0kRMKwOa/HPgrIlESkMQaCW0PoK4Zx94mBakvmaLUeyB70C5z3+LHkKuqCB/tNao0veRkci4V82f6Ai6+cDhiolNVhDDTKgAJ9mXwd4IN9OoTzqlQwgK8rU0fjsY3vp5qr4EToap2NHTcmb0ylRGNAq2VdTWdmndmNP/FI/8BeFwEhqMQMMAhbvfYqsXrX7XabgiPUP6NcvvioA+vEMs= someswararaotarra@someswararaos-MacBook-Pro.local"
  
}

resource "aws_vpc" "network" {
    cidr_block = "10.10.0.0/16"
    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
      Name = "production_vpc"
    }
  
}

resource "aws_subnet" "public_subnet" {
    vpc_id = aws_vpc.network.id
    cidr_block = "10.10.2.0/24"
    map_public_ip_on_launch = true

    tags = {
      Name = "public_subnet",
      AZ = "us-east-1a"
    }
  
}

resource "aws_internet_gateway" "igw" {
    vpc_id = aws_vpc.network.id
    
    tags = {
      Name = "prod-igw"
    }
  
}

resource "aws_route_table" "public_route" {
    vpc_id = aws_vpc.network.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
      Name = "public_route"
    }
  
}

resource "aws_route_table_association" "public" {
    subnet_id = aws_subnet.public_subnet.id
    route_table_id = aws_route_table.public_route.id
  
}

resource "aws_security_group" "jenkins_sg" {
    name = "jenkins_sg"
    description = "this is jenkins security group"
    vpc_id = aws_vpc.network.id

    ingress {
        description = "SSH"
        to_port = 22
        from_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        description = "jenkins"
        to_port = 8080
        from_port = 8080
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        description = "Sonarqube"
        to_port = 9000
        from_port = 9000
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        description = "ping"
        to_port = -1
        from_port = -1
        protocol = "icmp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        to_port = 0
        from_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
      Name = "jenkins_sg"
    }
  
}

resource "aws_security_group" "app_sg" {
    name = "app_sg"
    description = "this is jenkins security group"
    vpc_id = aws_vpc.network.id

    ingress {
        to_port = 0
        from_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        to_port = 0
        from_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
      Name = "app_sg"
    }
  
}

resource "aws_instance" "jenkins_server" {
    ami = "ami-00f520ee0512d18fc"
    instance_type = "t2.large"
    key_name = aws_key_pair.key_pair.key_name
    subnet_id = aws_subnet.public_subnet.id
    vpc_security_group_ids = [aws_security_group.jenkins_sg.id]

    root_block_device {
      volume_size = 30
      volume_type = "gp3"
    }

    connection {
      type        = "ssh"
      host        = self.public_ip
      user        = "ec2-user"
      private_key = file("~/.ssh/id_rsa")
    }

    provisioner "remote-exec" {
    inline = [
      "sudo yum update -y",
      "sudo yum install java-21-amazon-corretto -y",
      "sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo",
      "sudo rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key",
      "sudo yum install jenkins -y",
      "sudo systemctl enable jenkins && sudo systemctl start jenkins",
      "sudo yum install wget -y",
      "sudo yum install git -y",
      "sudo yum install maven -y",
      "sudo yum install ansible -y",
      "sudo yum install docker -y",
      "sudo systemctl enable docker && sudo systemctl start docker",
      "sudo usermod -aG docker ec2-user",
      "sudo usermod -aG docker jenkins",
      "sudo chmod 666 /var/run/docker.sock",
      "sudo docker run -d --name sonarct -p 9000:9000 sonarqube",
      "sudo rpm -ivh https://github.com/aquasecurity/trivy/releases/download/v0.18.3/trivy_0.18.3_Linux-64bit.rpm"
    ]
  }

    tags = {
      Name = "jenkins_server"
    }
  
}

output "jenkins_public_ip" {
    value = aws_instance.jenkins_server.public_ip
  
}

output "jenkins_private_ip" {
    value = aws_instance.jenkins_server.private_ip
  
}

resource "aws_instance" "app_server" {
    ami = "ami-00f520ee0512d18fc"
    instance_type = "t2.micro"
    subnet_id = aws_subnet.public_subnet.id
    key_name = aws_key_pair.key_pair.key_name
    vpc_security_group_ids = [aws_security_group.app_sg.id]

    connection {
      type        = "ssh"
      host        = self.public_ip
      user        = "ec2-user"
      private_key = file("~/.ssh/id_rsa")
    }

    provisioner "remote-exec" {
      inline = [
        "set -e",
        "sudo yum install -y tar gzip",
        "KUBECTL_VERSION=$(curl -fsSL https://dl.k8s.io/release/stable.txt)",
        "curl -fsSLO \"https://dl.k8s.io/release/$${KUBECTL_VERSION}/bin/linux/amd64/kubectl\"",
        "curl -fsSLO \"https://dl.k8s.io/release/$${KUBECTL_VERSION}/bin/linux/amd64/kubectl.sha256\"",
        "echo \"$(cat kubectl.sha256)  kubectl\" | sha256sum --check",
        "sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl",
        "sudo ln -sf /usr/local/bin/kubectl /usr/bin/kubectl",
        "rm -f kubectl kubectl.sha256",
        "curl -fsSL \"https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz\" | tar xz -C /tmp",
        "sudo install -o root -g root -m 0755 /tmp/eksctl /usr/local/bin/eksctl",
        "sudo ln -sf /usr/local/bin/eksctl /usr/bin/eksctl",
        "rm -f /tmp/eksctl",
        "kubectl version --client",
        "eksctl version"
      ]
    }

    tags = {
      Name = "uitil-server"
    }
 
}

output "app_server_public_ip" {
    value = aws_instance.app_server.public_ip
  
}

output "app_server_private_ip" {
    value = aws_instance.app_server.private_ip
  
}