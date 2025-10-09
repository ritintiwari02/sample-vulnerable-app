# NOTE: Security-hardened Dockerfile following best practices
# Use specific digest for supply chain security
FROM python:3.9-slim@sha256:f2ee145f3bc4e061f8dfe7e6ebd427a410121495a0bd26e7622136db060b7745

# Create non-root user for security
RUN useradd -r -u 1001 -m appuser

WORKDIR /app

# Copy requirements first for better layer caching
COPY requirements.txt /app/

# Install dependencies with security flags
# --no-cache-dir prevents cache-related attacks
# --no-deps ensures only specified dependencies are installed
RUN pip install --no-cache-dir --no-deps -r requirements.txt

# Copy application code
COPY . /app

# Change ownership to non-root user
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Expose port (running as non-root user)
EXPOSE 5000

# Use non-root user to run the application
CMD ["python", "main.py"]

# Security Notes:
# 1. AWS credentials should be provided via:
#    - Docker secrets: docker run --secret aws_access_key_id --secret aws_secret_access_key
#    - Environment variables at runtime: docker run -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY
#    - AWS IAM roles when running on AWS infrastructure
#    - Kubernetes secrets when running on K8s
# 2. Consider using multi-stage builds to further reduce attack surface
# 3. Regularly update base image digest for security patches