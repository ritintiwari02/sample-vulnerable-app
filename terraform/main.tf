# NOTE: contains intentional security test patterns for SAST/SCA/IaC scanning.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "4.67.0"  # FIXED: Pinned to specific version instead of "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# FIXED: Changed from public-read to private ACL
resource "aws_s3_bucket" "app_bucket" {
  bucket = "sample-app-terraform-bucket-12345"
  
  tags = {
    Name        = "Sample App Bucket"
    Environment = "Development"
    Purpose     = "Application Storage"
  }
}

# FIXED: Added separate ACL resource with private access
resource "aws_s3_bucket_acl" "app_bucket_acl" {
  bucket = aws_s3_bucket.app_bucket.id
  acl    = "private"  # Changed from "public-read" to "private"
}

# FIXED: Added bucket versioning for better data protection
resource "aws_s3_bucket_versioning" "app_bucket_versioning" {
  bucket = aws_s3_bucket.app_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# FIXED: Added server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "app_bucket_encryption" {
  bucket = aws_s3_bucket.app_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# MANUAL REVIEW REQUIRED: This IAM policy uses wildcard permissions (*)
# TODO: Replace with specific permissions based on actual application requirements
# Example: s3:GetObject, s3:PutObject for specific bucket resources
resource "aws_iam_policy" "app_policy" {
  name        = "app-full-access"
  description = "Policy used by instances - REQUIRES MANUAL REVIEW FOR SECURITY"

  # WARNING: This policy grants full access to all AWS services and resources
  # This violates the principle of least privilege and should be restricted
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "*",                            # Issue 2: wildcard actions - MANUAL FIX REQUIRED
      "Resource": "*"                           # Issue 3: wildcard resources - MANUAL FIX REQUIRED
    }
  ]
}
EOF

  tags = {
    Name        = "App Policy"
    Environment = "Development"
    ReviewStatus = "REQUIRES_MANUAL_SECURITY_REVIEW"
  }
}

# FIXED: Restricted security group to specific ports and trusted IP ranges
resource "aws_security_group" "open_sg" {
  name        = "restricted-sg"  # Renamed to reflect new restricted nature
  description = "Security group with restricted access"

  # Allow HTTP traffic from trusted networks only
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]  # Private IP ranges only
    description = "HTTP access from private networks"
  }

  # Allow HTTPS traffic from trusted networks only
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]  # Private IP ranges only
    description = "HTTPS access from private networks"
  }

  # Allow SSH access from specific management IP (replace with actual management IP)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.1.0/24"]  # Replace with actual management subnet
    description = "SSH access from management subnet"
  }

  # Default egress rule (allow all outbound)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = {
    Name        = "Restricted Security Group"
    Environment = "Development"
    Purpose     = "Application Access Control"
  }
}