# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      # SECURITY: Provider version pinning - MEDIUM priority - prevents unexpected behavior from version drift
      version = "4.67.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "app_bucket" {
  bucket = "sample-app-terraform-bucket-12345"
  # SECURITY: S3 bucket access control - HIGH priority - prevents unauthorized public access to sensitive data
  # Removed public-read ACL to secure bucket access
}

# SECURITY: S3 bucket public access block - HIGH priority - ensures bucket cannot be made public
resource "aws_s3_bucket_public_access_block" "app_bucket_pab" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# SECURITY: S3 bucket versioning - MEDIUM priority - enables data recovery and audit trails
resource "aws_s3_bucket_versioning" "app_bucket_versioning" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# SECURITY: S3 bucket encryption - MEDIUM priority - protects data at rest
resource "aws_s3_bucket_server_side_encryption_configuration" "app_bucket_encryption" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_iam_policy" "app_policy" {
  name        = "app-full-access"
  description = "Policy used by instances"

  # NOTE: IAM policy with wildcard permissions left unchanged (marked as not auto-fixable)
  # SECURITY RISK: Overly permissive IAM policy - HIGH priority - grants excessive privileges
  # Manual review required to determine specific permissions needed
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "*",                               # Issue 2: wildcard actions
      "Resource": "*"                              # Issue 3: wildcard resources
    }
  ]
}
EOF
}

resource "aws_security_group" "open_sg" {
  name        = "open-sg"
  # SECURITY: Security group description updated - MEDIUM priority - improves security documentation
  description = "Security group with restricted access for web applications"

  # SECURITY: Security group ingress rules - HIGH priority - restricts access to specific ports and trusted sources
  # Replaced overly permissive rule with specific HTTP/HTTPS access
  ingress {
    description = "HTTP access from trusted networks"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]  # Private networks only
  }

  ingress {
    description = "HTTPS access from trusted networks"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]  # Private networks only
  }

  ingress {
    description = "SSH access from management network"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]  # Restrict to specific management subnet
  }

  # SECURITY: Explicit egress rules - MEDIUM priority - follows principle of least privilege
  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "secure-web-sg"
    Environment = "production"
    Purpose     = "web-application-access"
  }
}