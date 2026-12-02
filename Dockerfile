# NOTE: Security-hardened Dockerfile with fixes for common vulnerabilities
# Pin base image to specific version for supply chain security
FROM python:3.9-slim@sha256:f2ee145f3bc4e061f8dfe7e6ebd427a410121495a0bd26e7622136db060b7745

# Create non-root user for container security
RUN useradd -r -s /bin/false appuser

WORKDIR /app

# Copy requirements first for better layer caching
COPY requirements.txt /app/

# Secure pip installation with cache disabled
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . /app

# Change ownership to non-root user
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# AWS credentials should be provided via environment variables at runtime
# or through AWS IAM roles/service accounts - NOT hardcoded in the image
# Example: docker run -e AWS_ACCESS_KEY_ID=xxx -e AWS_SECRET_ACCESS_KEY=yyy ...

EXPOSE 5000
CMD ["python", "main.py"]