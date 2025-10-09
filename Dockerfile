# NOTE: Security-hardened Dockerfile with best practices applied
FROM python:3.9-slim@sha256:f2ee145f3bc4e061f8dfe7e6ebd427a410121495a0bd26e7622136db060c59e4

# Create non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser appuser

WORKDIR /app

# Copy requirements first for better layer caching
COPY requirements.txt /app/

# Secure pip installation with best practices
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY . /app

# Change ownership to non-root user
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Expose port (consider using network policies for additional security)
EXPOSE 5000

# Use non-root user to run the application
CMD ["python", "main.py"]

# Security Notes:
# 1. AWS credentials should be provided via:
#    - Docker secrets: docker run --env-file .env
#    - AWS IAM roles for containers
#    - Environment variables at runtime: docker run -e AWS_ACCESS_KEY_ID=xxx
#    - AWS Secrets Manager or Parameter Store
# 2. Base image pinned to specific SHA for reproducible builds
# 3. Running as non-root user reduces attack surface
# 4. Pip cache disabled to reduce image size and security risks
CMD ["python", "main.py"]