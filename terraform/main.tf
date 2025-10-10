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
  # SECURITY: S3 bucket access control - HIGH priority - removed public-read ACL to prevent data exposure
  # Default ACL is private, use bucket policies for granular access control if needed
}

# SECURITY: S3 bucket encryption - HIGH priority - enables server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "app_bucket_encryption" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# SECURITY: S3 bucket versioning - MEDIUM priority - enables object versioning for data protection
resource "aws_s3_bucket_versioning" "app_bucket_versioning" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# SECURITY: S3 bucket public access block - HIGH priority - prevents accidental public access
resource "aws_s3_bucket_public_access_block" "app_bucket_pab" {
  bucket = aws_s3_bucket.app_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_policy" "app_policy" {
  name        = "app-full-access"
  description = "Policy used by instances"

  # NOTE: IAM policy with wildcards - marked as not auto-fixable
  # This requires manual review to determine specific permissions needed
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "*",                                    # Issue 2: wildcard actions
      "Resource": "*"                                  # Issue 3: wildcard resources
    }
  ]
}
EOF
}

resource "aws_security_group" "restricted_sg" {
  name        = "restricted-sg"
  description = "Security group with restricted access"

  # SECURITY: Security group ingress rules - HIGH priority - restricted to specific ports and protocols
  # HTTP access (port 80)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Consider restricting to specific IP ranges in production
  }

  # HTTPS access (port 443)
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Consider restricting to specific IP ranges in production
  }

  # SSH access (port 22) - restricted to specific IP range
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]  # Restricted to private network range
  }

  # Default egress rule
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "restricted-security-group"
    Environment = "production"
    Purpose     = "secure-access"
  }
}