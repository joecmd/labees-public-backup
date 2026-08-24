# Environment Variables Setup for Lightsail
# Copy this template and replace with your actual values

# Database Configuration
$env:DB_URL = "mongodb://your-mongodb-connection-string"

# JWT Configuration  
$env:JWT_SECRET = "your-super-secret-jwt-key-minimum-32-characters"
$env:SALT_ROUNDS = "10"

# Application Configuration
$env:NODE_ENV = "production"
$env:PORT = "3001"

# Optional: File Upload Configuration
$env:MAX_FILE_SIZE = "10485760"  # 10MB in bytes
$env:ALLOWED_FILE_TYPES = "image/jpeg,image/png,image/gif"

# Optional: Logging Configuration
$env:LOG_LEVEL = "info"

Write-Host "Environment variables configured for local testing:"
Write-Host "DB_URL: $($env:DB_URL ? '[SET]' : '[NOT SET]')"
Write-Host "JWT_SECRET: $($env:JWT_SECRET ? '[SET]' : '[NOT SET]')"
Write-Host "NODE_ENV: $env:NODE_ENV"
Write-Host "PORT: $env:PORT"

Write-Host "`nTo use these in Lightsail, update lightsail-config.json with:"
Write-Host '{
  "environment": {
    "NODE_ENV": "production",
    "PORT": "3001",
    "DB_URL": "' + $env:DB_URL + '",
    "JWT_SECRET": "' + $env:JWT_SECRET + '",
    "SALT_ROUNDS": "' + $env:SALT_ROUNDS + '"
  }
}'
