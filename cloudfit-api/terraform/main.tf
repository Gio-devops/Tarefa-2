# Configura o provedor AWS
provider "aws" {
  region = var.aws_region
}

# Busca a AMI mais recente do Ubuntu
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # ID do proprietário do Ubuntu
}

# Cria um grupo de segurança
resource "aws_security_group" "web_server_sg" {
  name        = "web-server-sg"
  description = "Libera as portas 80 (HTTP) e 22 (SSH)"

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
    cidr_blocks = ["0.0.0.0/0"] # Em produção, restrinja ao seu IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "cloudfit-sg"
  }
}

# Cria a instância EC2
resource "aws_instance" "web_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  security_groups = [aws_security_group.web_server_sg.name]

  # Script para ser executado na inicialização da instância
  user_data = <<-EOF
              #!/bin/bash
              sudo apt-get update
              sudo apt-get install -y python3-pip git
              git clone https://github.com/gio-devops/cloudfit-api.git /home/ubuntu/app
              cd /home/ubuntu/app
              sudo pip3 install -r app/requirements.txt
              sudo python3 app/main.py
              EOF

  tags = {
    Name = "CloudFit-API-Server"
  }
}