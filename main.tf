# 1. Configuración del Proveedor
provider "aws" {
  region = "us-east-1" # Cambia la región si es necesario
}

# Rango de IPs con acceso SSH (ej. "203.0.113.10/32" = solo tu IP)
variable "ssh_allowed_cidr" {
  description = "CIDR permitido para SSH (usa tu IP publica con /32)"
  type        = string
}

# 2. Grupo de Seguridad (Networking)
resource "aws_security_group" "web_sg" {
  name        = "permitir_ssh_http"
  description = "Permitir trafico SSH y HTTP"

  # Permitir SSH (Puerto 22) para Ansible
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr] # Solo tu IP, no todo Internet
  }

  # Permitir HTTP (Puerto 80) para ver Nginx
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Permitir todo el tráfico de salida
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 3. Instancia EC2 (Máquina Virtual)
resource "aws_instance" "mi_servidor_web" {
  ami           = "ami-0c7217cdde317cfec" # AMI de Ubuntu 22.04 LTS en us-east-1 (verifica que sea válida)
  instance_type = "t2.micro"              # Capa gratuita

  # Asignar IP pública automáticamente
  associate_public_ip_address = true

  # Asociar el Grupo de Seguridad
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # Etiqueta / Nombre de host
  tags = {
    Name = "Servidor-Terraform-Ansible"
  }
}

# Output para ver la IP pública al finalizar
output "ip_publica" {
  value = aws_instance.mi_servidor_web.public_ip
}