# NOTE: Security-hardened Dockerfile with best practices applied
FROM python:3.9-slim

# Create a non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

# Copy requirements first for better layer caching
COPY requirements.txt /app/

# Secure package installation with cache control and dependency management
# Use --no-cache-dir to prevent cache-based attacks and reduce image size
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . /app

# Change ownership of app directory to non-root user
RUN chown -R appuser:appuser /app

# Switch to non-root user for security
USER appuser

# SECURITY NOTE: AWS credentials should be provided at runtime via:
# - Docker secrets: docker run --env-file .env
# - Kubernetes secrets: kubectl create secret
# - AWS IAM roles for containers
# - Environment variables: docker run -e AWS_ACCESS_KEY_ID=xxx -e AWS_SECRET_ACCESS_KEY=xxx
# DO NOT hardcode credentials in the Dockerfile

# Add health check for container monitoring
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:5000/health')" || exit 1

# NETWORK SECURITY NOTE: Port 5000 is exposed for application access
# Ensure proper network security controls are implemented:
# - Use reverse proxy (nginx/traefik) with SSL/TLS
# - Implement firewall rules to restrict access
# - Use container orchestration network policies
# - Consider using non-standard ports and port mapping
EXPOSE 5000

CMD ["python", "main.py"]
CMD ["python", "main.py"]