# shell-roboshop-v1

Shell scripts to provision and configure the RoboShop e-commerce application on AWS EC2 instances running RHEL/AlmaLinux.

## Overview

Each script installs and configures one RoboShop service. All scripts must be run as root (`sudo`). Logs are written to `/var/log/roboshop/`.

## Services

| Script | Service | Description |
|--------|---------|-------------|
| `01-mongodb.sh` | MongoDB | NoSQL database for catalogue and user data |
| `02-redis.sh` | Redis | In-memory cache for session management |
| `03-mysql.sh` | MySQL | Relational database for shipping data |
| `04-rabbitmq.sh` | RabbitMQ | Message broker for payment service |
| `05-catalogue.sh` | Catalogue | Product catalogue microservice (Node.js) |
| `06-user.sh` | User | User management microservice (Node.js) |
| `07-cart.sh` | Cart | Shopping cart microservice (Node.js) |
| `08-shipping.sh` | Shipping | Shipping cost microservice (Java) |
| `09-payment.sh` | Payment | Payment processing microservice (Python) |
| `10-frontend.sh` | Frontend | Nginx-based web frontend |

## Infrastructure Automation

`roboshop-v1.sh` launches EC2 instances and updates Route53 DNS records for all services.

```bash
# Launch specific services
bash roboshop-v1.sh mongodb redis mysql rabbitmq catalogue user cart shipping payment frontend
```

It uses `t3.micro` instances with a predefined AMI and assigns each service to its own security group (`roboshop-<service>`). Backend services get a private IP DNS record; the frontend gets a public IP record.

## Usage

### Run individual service scripts

```bash
sudo bash 01-mongodb.sh
sudo bash 02-redis.sh
# ... and so on
```

### Prerequisites

- AWS CLI configured with appropriate permissions (for `roboshop-v1.sh`)
- RHEL/AlmaLinux EC2 instances
- Security groups named `roboshop-common` and `roboshop-<service>` pre-created
- Route53 hosted zone configured for your domain

## Repository Files

- `mongo.repo` — YUM repo definition for MongoDB
- `rabbitmq.repo` — YUM repo definition for RabbitMQ
- `roboshop.conf` — Nginx reverse proxy configuration for the frontend
- `*.service` — systemd unit files for Node.js and other services
