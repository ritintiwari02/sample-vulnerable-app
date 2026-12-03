# NOTE: Security-hardened Dockerfile with vulnerability fixes applied
FROM python:3.9-slim

# Security labels for vulnerability scanning
LABEL maintainer="security-team"
LABEL security.scan="enabled"
LABEL security.non-root="true"

# SECURITY FIX 1: Remove hardcoded credentials
# AWS credentials should be provided via:
# - AWS IAM roles (recommended for ECS/EKS)
# - Environment variables at runtime (docker run -e)
# - AWS Secrets Manager or similar secret management solutions
# - Kubernetes secrets
# Example runtime usage: docker run -e AWS_ACCESS_KEY_ID=xxx -e AWS_SECRET_ACCESS_KEY=yyy

WORKDIR /app

# SECURITY FIX 2: Improved dependency management
# Copy requirements first for better Docker layer caching
COPY requirements.txt /app/
# Use --no-cache-dir to prevent cache-related security issues and reduce image size
# Consider using requirements.lock or pip-tools for reproducible builds
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . /app

# SECURITY FIX 3: Create and use non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser
RUN chown -R appuser:appuser /app
USER appuser

# NETWORK SECURITY NOTE: Port 5000 exposure
# Ensure proper network security controls are in place:
# - Use reverse proxy (nginx/traefik) in production
# - Implement proper firewall rules
# - Consider using non-standard ports
# - Enable TLS/SSL termination at load balancer level
EXPOSE 5000

# Add health check for container monitoring
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:5000/health', timeout=2)" || exit 1

CMD ["python", "main.py"]