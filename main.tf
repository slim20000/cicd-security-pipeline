# main.tf - Sample Terraform with intentional security issues
# Checkov will catch these misconfigurations

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# ============================================================
# VULNERABILITY 1: S3 bucket with public access enabled
# Checkov check: CKV_AWS_20, CKV2_AWS_65
# In production: NEVER make S3 buckets public unless 
# serving a static website AND you know exactly what you're doing
# ============================================================
resource "aws_s3_bucket" "vulnerable_bucket" {
  bucket = "my-demo-vulnerable-bucket-12345"

  tags = {
    Name        = "Vulnerable Demo Bucket"
    Environment = "demo"
  }
}

resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.vulnerable_bucket.id

  # VULNERABLE: All four settings should be TRUE to block public access
  block_public_acls       = false   # Should be true
  block_public_policy     = false   # Should be true
  ignore_public_acls      = false   # Should be true
  restrict_public_buckets = false   # Should be true
}

# ============================================================
# VULNERABILITY 2: Security group open to the entire internet
# Checkov check: CKV_AWS_24, CKV_AWS_25
# 0.0.0.0/0 means ANYONE on the internet can connect.
# For SSH (port 22): extremely dangerous in production.
# ============================================================
resource "aws_security_group" "vulnerable_sg" {
  name        = "vulnerable-security-group"
  description = "DEMO: Overly permissive security group"

  # VULNERABLE: Allows SSH from anywhere
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Should be your specific IP or a VPN CIDR
  }

  # VULNERABLE: Allows all traffic from anywhere
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]  # Should never be used like this
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ============================================================
# VULNERABILITY 3: RDS instance with no encryption
# Checkov check: CKV_AWS_17, CKV_AWS_157
# All databases containing real data must be encrypted at rest.
# ============================================================
resource "aws_db_instance" "vulnerable_db" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  db_name              = "mydb"
  username             = "admin"
  password             = "password123"       # VULNERABLE: hardcoded password  # gitleaks:allow (demo only)  
  storage_encrypted    = false               # VULNERABLE: Should be true
  publicly_accessible  = true               # VULNERABLE: Should be false
  skip_final_snapshot  = true               # OK for demo, not for production
  
  # VULNERABLE: No backup retention
  backup_retention_period = 0               # Should be at least 7 days
}