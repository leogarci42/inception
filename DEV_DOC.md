# Developer Documentation - Inception

This guide provides technical information for developers working on the Inception project.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Project Structure](#project-structure)
3. [Setup Instructions](#setup-instructions)
4. [Makefile Usage](#makefile-usage)
5. [Docker Compose Commands](#docker-compose-commands)
6. [Data Persistence](#data-persistence)
7. [Container Details](#container-details)
8. [Development Workflow](#development-workflow)
9. [Debugging](#debugging)

## Prerequisites

### Required Software
- **Docker**: Version 20.10+ (with Docker Compose V2)
- **Make**: GNU Make utility
- **OpenSSL**: For SSL certificate generation
- **Git**: For version control

### System Requirements
- Linux or macOS (recommended)
- Minimum 2GB RAM
- 10GB free disk space

### Installation

#### Docker
```bash
# Ubuntu/Debian
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Verify installation
docker --version
docker compose version
```

#### Make
```bash
# Ubuntu/Debian
sudo apt-get install make

# macOS (via Homebrew)
brew install make
```

## Project Structure

```
inception/
├── Makefile                    # Build automation
├── README.md                   # Project overview
├── USER_DOC.md                 # End-user documentation
├── DEV_DOC.md                  # Developer documentation
├── ssl/                        # SSL certificates (generated)
│   ├── server.key
│   └── server.crt
└── srcs/
    ├── docker-compose.yml      # Service orchestration
    └── requirements/
        ├── mariadb/
        │   ├── Dockerfile      # MariaDB container definition
        │   └── tools/
        │       └── init.sh     # Database initialization script
        ├── nginx/
        │   ├── Dockerfile      # NGINX container definition
        │   └── conf/
        │       └── nginx.conf  # NGINX configuration
        └── wordpress/
            ├── Dockerfile      # WordPress container definition
            └── tools/
                └── wp-setup.sh # WordPress setup script
```

## Setup Instructions

### Initial Setup

1. **Clone the repository**:
```bash
git clone <repository-url>
cd inception
```

2. **Review configuration files**:
   - Check `srcs/docker-compose.yml` for service definitions
   - Review environment variables and volume configurations
   - Verify network settings

3. **Generate SSL certificates and build**:
```bash
make
```

This performs:
- SSL certificate generation
- Docker image building
- Container startup

### Environment Configuration

Create or modify environment variables as needed:

```bash
# Example environment variables (if using .env)
MYSQL_ROOT_PASSWORD=root_password
MYSQL_DATABASE=wordpress_db
MYSQL_USER=wp_user
MYSQL_PASSWORD=wp_password

WP_ADMIN_USER=admin
WP_ADMIN_PASSWORD=admin_password
WP_ADMIN_EMAIL=admin@example.com
```

## Makefile Usage

### Available Targets

| Command | Description |
|---------|-------------|
| `make` or `make generate-build-up` | Complete setup: SSL + build + start |
| `make generate-ssl` | Generate SSL certificates only |
| `make build` | Build Docker images |
| `make up` | Start services |
| `make down` | Stop and remove containers |
| `make restart` | Restart services (down + up) |
| `make logs` | View container logs (follow mode) |
| `make wpshell` | Access WordPress container shell |
| `make dbshell` | Access MariaDB container shell |
| `make clean` | Stop and remove containers |
| `make fclean` | Clean + remove SSL certificates |
| `make re` | Full rebuild (fclean + build) |

### Makefile Variables

```makefile
COMPOSE_FILE = ./srcs/docker-compose.yml
DOCKER_COMPOSE = docker compose -f $(COMPOSE_FILE)
SSL_DIR = ./ssl
SSL_KEY = $(SSL_DIR)/server.key
SSL_CERT = $(SSL_DIR)/server.crt
```

### Customizing Makefile

To add custom targets:
```makefile
# Example: backup target
backup:
	@docker run --rm -v srcs_wordpress:/data \
		-v $(PWD)/backup:/backup alpine \
		tar czf /backup/wordpress-$(shell date +%Y%m%d).tar.gz -C /data .
```

## Docker Compose Commands

### Basic Commands

```bash
# View current configuration
docker compose -f srcs/docker-compose.yml config

# Start services
docker compose -f srcs/docker-compose.yml up -d

# Stop services
docker compose -f srcs/docker-compose.yml down

# View logs
docker compose -f srcs/docker-compose.yml logs -f

# Scale services (if applicable)
docker compose -f srcs/docker-compose.yml up -d --scale wordpress=2
```

### Service-Specific Commands

```bash
# Restart specific service
docker compose -f srcs/docker-compose.yml restart nginx

# View logs for specific service
docker compose -f srcs/docker-compose.yml logs wordpress

# Execute command in service
docker compose -f srcs/docker-compose.yml exec wordpress bash
```

### Image Management

```bash
# Build specific service
docker compose -f srcs/docker-compose.yml build nginx

# Build without cache
docker compose -f srcs/docker-compose.yml build --no-cache

# Pull images
docker compose -f srcs/docker-compose.yml pull
```

## Data Persistence

### Volume Architecture

The project uses Docker volumes for persistent data storage:

```yaml
volumes:
  wordpress:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /path/to/wordpress/data
  
  mariadb:
    driver: local
    driver_opts:
      type: none
      o: bind
      device: /path/to/mariadb/data
```

### Volume Locations

```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect srcs_wordpress
docker volume inspect srcs_mariadb

# View volume contents
docker run --rm -v srcs_wordpress:/data alpine ls -la /data
```

### Data Backup

**Backup WordPress data**:
```bash
docker run --rm \
  -v srcs_wordpress:/data \
  -v $(pwd)/backup:/backup \
  alpine tar czf /backup/wordpress-backup.tar.gz -C /data .
```

**Backup MariaDB data**:
```bash
docker run --rm \
  -v srcs_mariadb:/data \
  -v $(pwd)/backup:/backup \
  alpine tar czf /backup/mariadb-backup.tar.gz -C /data .
```

### Data Restoration

**Restore WordPress data**:
```bash
docker run --rm \
  -v srcs_wordpress:/data \
  -v $(pwd)/backup:/backup \
  alpine sh -c "cd /data && tar xzf /backup/wordpress-backup.tar.gz"
```

**Restore MariaDB data**:
```bash
docker run --rm \
  -v srcs_mariadb:/data \
  -v $(pwd)/backup:/backup \
  alpine sh -c "cd /data && tar xzf /backup/mariadb-backup.tar.gz"
```

### Volume Cleanup

```bash
# Remove all volumes (WARNING: deletes data)
docker volume rm srcs_wordpress srcs_mariadb

# Prune unused volumes
docker volume prune
```

## Container Details

### NGINX Container

**Purpose**: Web server and reverse proxy with SSL/TLS

**Key files**:
- `Dockerfile`: Based on Alpine Linux
- `conf/nginx.conf`: Server configuration with SSL settings

**Ports**:
- 443 (HTTPS)

**Dependencies**:
- WordPress container (fastcgi backend)

### WordPress Container

**Purpose**: PHP-FPM and WordPress application

**Key files**:
- `Dockerfile`: PHP-FPM setup
- `tools/wp-setup.sh`: WordPress installation and configuration

**Ports**:
- 9000 (PHP-FPM, internal)

**Dependencies**:
- MariaDB container

**Environment Variables**:
- `DB_HOST`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- `WP_ADMIN_USER`, `WP_ADMIN_PASSWORD`, `WP_ADMIN_EMAIL`

### MariaDB Container

**Purpose**: Database server

**Key files**:
- `Dockerfile`: MariaDB setup
- `tools/init.sh`: Database initialization

**Ports**:
- 3306 (MySQL protocol, internal)

**Environment Variables**:
- `MYSQL_ROOT_PASSWORD`, `MYSQL_DATABASE`
- `MYSQL_USER`, `MYSQL_PASSWORD`

## Development Workflow

### Making Changes

1. **Edit configuration files**:
```bash
nano srcs/requirements/nginx/conf/nginx.conf
```

2. **Rebuild affected service**:
```bash
docker compose -f srcs/docker-compose.yml build nginx
docker compose -f srcs/docker-compose.yml up -d nginx
```

3. **Test changes**:
```bash
curl -k https://localhost
make logs
```

### Testing Dockerfiles

```bash
# Build single service
docker compose -f srcs/docker-compose.yml build --no-cache mariadb

# Test interactively
docker run -it srcs-mariadb sh
```

### Network Testing

```bash
# Inspect network
docker network inspect srcs_inception

# Test connectivity between containers
docker exec srcs-wordpress-1 ping srcs-mariadb-1
```

## Debugging

### Container Shell Access

```bash
# WordPress
make wpshell
# or
docker exec -it srcs-wordpress-1 bash

# MariaDB
make dbshell
# or
docker exec -it srcs-mariadb-1 bash

# NGINX
docker exec -it srcs-nginx-1 sh
```

### Log Analysis

```bash
# All logs
make logs

# Specific service logs
docker logs srcs-nginx-1
docker logs srcs-wordpress-1 --tail 50
docker logs srcs-mariadb-1 -f

# Save logs to file
docker logs srcs-nginx-1 > nginx.log 2>&1
```

### Database Debugging

```bash
# Access MariaDB shell
make dbshell

# Inside container
mysql -u root -p
```

```sql
-- Show databases
SHOW DATABASES;

-- Use WordPress database
USE wordpress_db;

-- Show tables
SHOW TABLES;

-- Check users
SELECT * FROM wp_users;
```

### Network Debugging

```bash
# List networks
docker network ls

# Inspect network
docker network inspect srcs_inception

# Test DNS resolution
docker exec srcs-wordpress-1 nslookup mariadb

# Test connectivity
docker exec srcs-wordpress-1 nc -zv mariadb 3306
```

### Performance Monitoring

```bash
# Container resource usage
docker stats

# Detailed container info
docker inspect srcs-wordpress-1
```

### Common Issues

**Port conflicts**:
```bash
# Check what's using port 443
sudo lsof -i :443
sudo netstat -tlnp | grep 443
```

**Permission issues**:
```bash
# Fix ownership
sudo chown -R $USER:$USER .

# Check volume permissions
docker run --rm -v srcs_wordpress:/data alpine ls -la /data
```

**Image build failures**:
```bash
# Clean build cache
docker builder prune

# Build with verbose output
docker compose -f srcs/docker-compose.yml build --no-cache --progress=plain
```

## Best Practices

1. **Always use version control**: Commit changes frequently
2. **Test locally**: Build and test before committing
3. **Document changes**: Update comments and documentation
4. **Use .dockerignore**: Exclude unnecessary files from build context
5. **Keep images small**: Use Alpine-based images and multi-stage builds
6. **Security**: Never commit sensitive credentials
7. **Logs**: Monitor logs regularly during development
8. **Cleanup**: Remove unused images and volumes periodically

## Additional Resources

- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [Docker Compose Specification](https://docs.docker.com/compose/compose-file/)
- [Dockerfile Reference](https://docs.docker.com/engine/reference/builder/)
- [NGINX Configuration Guide](https://nginx.org/en/docs/)
