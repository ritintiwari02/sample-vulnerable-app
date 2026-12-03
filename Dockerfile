# Secure Dockerfile with security best practices implemented
FROM python:3.9-slim

# Create non-root user for security (Fix: Container Security)
RUN groupadd -r appgroup && useradd -r -g appgroup -s /bin/false appuser

WORKDIR /app

# Copy requirements lockfile first for better layer caching
COPY requirements.lock /app/

# Secure package installation with no cache and lockfile (Fix: Dependency Management Risk)
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.lock

# Copy application code
COPY . /app

# Change ownership to non-root user
RUN chown -R appuser:appgroup /app

# Switch to non-root user (Fix: Container Security)
USER appuser

# Document port exposure purpose (Fix: Network Exposure)
# Port 5000: Flask application HTTP server
EXPOSE 5000

# Add health check for better container monitoring
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:5000/health', timeout=2)" || exit 1

# AWS credentials should be provided at runtime via:
# - Docker secrets: docker run --secret aws_access_key_id --secret aws_secret_access_key
# - Environment variables: docker run -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY
# - AWS IAM roles (recommended for production)
# - AWS Secrets Manager or Parameter Store

CMD ["python", "main.py"]
# - Environment variables: docker run -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY
# - AWS IAM roles (recommended for production)
# - AWS Secrets Manager or Parameter Store

CMD ["python", "main.py"]