*This project has been created as part of the 42 curriculum by leogarci*

# Inception

A Docker-based infrastructure project that sets up a complete web application stack using Docker Compose with nginx, WordPress, and MariaDB.

## Description

Inception is a system administration exercise that focuses on containerization using Docker. The project involves creating a small infrastructure composed of different services under specific rules:
- Each service runs in a dedicated Docker container
- Containers are built from custom Dockerfiles (no ready-made images allowed)
- Services communicate through a Docker network
- SSL/TLS encryption is enabled for HTTPS connections
- Data persistence is implemented through Docker volumes

The infrastructure consists of:
- **NGINX**: Web server with TLSv1.2 or TLSv1.3 support
- **WordPress**: Content management system with php-fpm
- **MariaDB**: Database server

## Instructions

### Prerequisites
- Docker and Docker Compose installed
- Make utility
- OpenSSL (for SSL certificate generation)

### Quick Start

1. Clone the repository:
```bash
git clone <repository-url>
cd inception
```

2. Build and start all services:
```bash
make
```

This command will:
- Generate SSL certificates
- Build Docker images
- Start all containers

3. Access the services:
- WordPress site: https://localhost
- WordPress admin: https://localhost/wp-admin

### Available Make Commands

- `make` or `make all`: Full setup (SSL generation + build + start)
- `make up`: Start services
- `make down`: Stop services
- `make build`: Build Docker images
- `make restart`: Restart all services
- `make logs`: View container logs
- `make wpshell`: Access WordPress container shell
- `make dbshell`: Access MariaDB container shell
- `make clean`: Stop and remove containers
- `make fclean`: Clean everything including SSL certificates
- `make re`: Full rebuild

### Configuration

Environment variables and configuration files are located in:
- Docker Compose configuration: `srcs/docker-compose.yml`
- NGINX configuration: `srcs/requirements/nginx/conf/nginx.conf`
- MariaDB initialization: `srcs/requirements/mariadb/tools/init.sh`
- WordPress setup: `srcs/requirements/wordpress/tools/wp-setup.sh`

## Resources

### Documentation
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [NGINX Documentation](https://nginx.org/en/docs/)
- [WordPress Developer Resources](https://developer.wordpress.org/)
- [MariaDB Knowledge Base](https://mariadb.com/kb/en/)

### AI Usage

AI assistance was utilized in this project for:

1. **MARKDOWN**: helped me for all the docs.

## License

This is an educational project created for 42 School.
