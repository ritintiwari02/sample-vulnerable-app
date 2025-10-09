# Multi-stage build for reduced attack surface
FROM python:3.9-slim as builder

# Install dependencies in builder stage
WORKDIR /build
COPY requirements.txt .

# Use --no-cache-dir to reduce image size and avoid cache-related security issues
RUN pip install --no-cache-dir --user -r requirements.txt

# Production stage
FROM python:3.9-slim

# Create non-root user for security
RUN groupadd -r appgroup && useradd -r -g appgroup appuser

# Set up application directory with proper ownership
WORKDIR /app
RUN chown -R appuser:appgroup /app

# Copy Python packages from builder stage
COPY --from=builder /root/.local /home/appuser/.local

# Copy application code
COPY --chown=appuser:appgroup . /app

# Make sure scripts are executable and PATH includes user packages
ENV PATH=/home/appuser/.local/bin:$PATH

# Switch to non-root user
USER appuser

# Document the exposed port - Flask development server
# Note: In production, use a proper WSGI server like gunicorn
# and configure appropriate network security controls
EXPOSE 5000

# Health check for container monitoring
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:5000/health', timeout=2)" || exit 1

# Use exec form for better signal handling
CMD ["python", "main.py"]

# Security notes:
# 1. AWS credentials should be provided via:
#    - Docker secrets: docker run --secret aws_access_key_id --secret aws_secret_access_key
#    - Kubernetes secrets: mounted as environment variables or files
#    - AWS IAM roles for service accounts (recommended for EKS)
#    - AWS Secrets Manager with proper IAM permissions
# 2. Consider using distroless images for even better security
# 3. Regularly update base images and scan for vulnerabilities