# User Documentation - Inception

This guide provides instructions for end users and administrators to operate the Inception infrastructure.

## Table of Contents
1. [Starting the Stack](#starting-the-stack)
2. [Stopping the Stack](#stopping-the-stack)
3. [Accessing Services](#accessing-services)
4. [Managing Credentials](#managing-credentials)
5. [Basic Health Checks](#basic-health-checks)
6. [Troubleshooting](#troubleshooting)

## Starting the Stack

### First Time Setup

1. Navigate to the project directory:
```bash
cd inception
```

2. Start all services:
```bash
make
```

This command will automatically:
- Generate SSL certificates (if not already present)
- Build Docker images
- Start all containers (NGINX, WordPress, MariaDB)

The startup process may take 1-2 minutes on first run.

### Starting After Initial Setup

If the stack has already been built, simply run:
```bash
make up
```

## Stopping the Stack

To stop all running services:
```bash
make down
```

This command will:
- Stop all containers
- Remove containers
- Preserve volumes (your data remains intact)

## Accessing Services

### WordPress Website

**URL**: https://localhost

- Open your browser and navigate to `https://localhost`
- You may see a security warning about the self-signed SSL certificate
- Click "Advanced" and "Proceed to localhost" (or equivalent in your browser)
- The WordPress site should load

### WordPress Admin Panel

**URL**: https://localhost/wp-admin

Default login credentials:
- **Username**: admin
- **Password**: admin_password

> **Note**: These are example credentials. Check your `.env` file or configuration for actual credentials.

### Accepting SSL Certificate

Since the project uses a self-signed certificate:
1. When visiting https://localhost, your browser will show a warning
2. Click "Advanced" or "Show details"
3. Click "Proceed to localhost" or "Accept the risk"

## Managing Credentials

### WordPress Credentials

WordPress user credentials are configured during container initialization. To change them:

1. Stop the stack:
```bash
make down
```

2. Edit the configuration file:
```bash
# Edit the WordPress setup script or environment variables
nano srcs/requirements/wordpress/tools/wp-setup.sh
```

3. Remove existing volumes and restart:
```bash
docker volume rm srcs_wordpress srcs_mariadb
make
```

### Database Credentials

MariaDB credentials are set in:
- Environment variables
- `srcs/requirements/mariadb/tools/init.sh`

To change database credentials:
1. Stop the stack
2. Edit the initialization script
3. Remove the database volume: `docker volume rm srcs_mariadb`
4. Restart the stack

## Basic Health Checks

### Check Running Containers

```bash
docker ps
```

You should see 3 containers running:
- `srcs-nginx-1`
- `srcs-wordpress-1`
- `srcs-mariadb-1`

### Check Container Logs

View all logs:
```bash
make logs
```

View logs for a specific service:
```bash
docker logs srcs-nginx-1
docker logs srcs-wordpress-1
docker logs srcs-mariadb-1
```

### Check Service Status

Verify NGINX is responding:
```bash
curl -k https://localhost
```

### Check Data Persistence

1. Create a test post in WordPress admin panel
2. Stop the stack: `make down`
3. Start the stack again: `make up`
4. Verify your test post still exists

## Troubleshooting

### Services Won't Start

1. Check if ports are already in use:
```bash
sudo netstat -tlnp | grep -E '443|9000|3306'
```

2. Ensure Docker is running:
```bash
sudo systemctl status docker
```

3. Check for errors in logs:
```bash
make logs
```

### Cannot Access WordPress

1. Verify all containers are running:
```bash
docker ps
```

2. Check NGINX logs:
```bash
docker logs srcs-nginx-1
```

3. Ensure SSL certificate exists:
```bash
ls -la ssl/
```

If missing, regenerate:
```bash
make fclean
make generate-ssl
```

### Database Connection Errors

1. Check MariaDB container is running:
```bash
docker ps | grep mariadb
```

2. Access MariaDB shell:
```bash
make dbshell
```

3. Verify database exists:
```sql
SHOW DATABASES;
```

### Permission Issues

If you encounter permission errors:
```bash
sudo chown -R $USER:$USER .
```

### Complete Reset

If all else fails, perform a complete reset:
```bash
make fclean
docker system prune -a --volumes
make
```

> **Warning**: This will delete all data including WordPress posts and database content.

## Maintenance

### Viewing Container Resource Usage

```bash
docker stats
```

### Cleaning Up Old Images

```bash
docker image prune
```

### Backing Up Data

Volumes are stored in Docker's volume directory. To back up:
```bash
docker run --rm -v srcs_wordpress:/data -v $(pwd)/backup:/backup alpine tar czf /backup/wordpress_backup.tar.gz -C /data .
docker run --rm -v srcs_mariadb:/data -v $(pwd)/backup:/backup alpine tar czf /backup/mariadb_backup.tar.gz -C /data .
```

## Support

For issues or questions:
1. Check the logs: `make logs`
2. Review the [DEV_DOC.md](DEV_DOC.md) for technical details
3. Consult the main [README.md](README.md) for project overview
