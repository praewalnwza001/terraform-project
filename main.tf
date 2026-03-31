# กำหนด Provider
provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# 1. สร้าง VPC Network
resource "google_compute_network" "vpc_network" {
  name = "sport-rental-vpc"
}

# 2. เปิด Firewall (SSH, HTTP, MySQL)
resource "google_compute_firewall" "allow_traffic" {
  name    = "allow-web-ssh-mysql"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22", "80", "3306"]
  }

  source_ranges = ["0.0.0.0/0"]
}

# 3. สร้าง Cloud SQL (MySQL 8.0)
resource "random_id" "db_suffix" {
  byte_length = 2
}

resource "google_sql_database_instance" "mysql_instance" {
  name                = "sport-db-${random_id.db_suffix.hex}"
  database_version    = "MYSQL_8_0"
  region              = var.region
  deletion_protection = false

  settings {
    tier = "db-f1-micro"
    ip_configuration {
      ipv4_enabled = true
      authorized_networks {
        name  = "public-access"
        value = "0.0.0.0/0"
      }
    }
  }
}

resource "google_sql_user" "admin_user" {
  name     = "root"
  instance = google_sql_database_instance.mysql_instance.name
  password = var.db_password
}

# 4. สร้าง Web Server (VM) และติดตั้งระบบ
resource "google_compute_instance" "web_server" {
  name         = "sport-rental-server"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.name
    access_config {} 
  }

  metadata = {
    # ดึงไฟล์กุญแจ gcp_key.pub ที่สร้างไว้ในเครื่อง
    ssh-keys = "admin:${file("gcp_key.pub")}"
  }

  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2 php php-mysql git default-mysql-client libapache2-mod-php

    cd /var/www/html
    rm -rf *
    git clone ${var.git_repo} .

    # แก้ไขไฟล์ PHP เชื่อมต่อ DB อัตโนมัติ
    DB_IP="${google_sql_database_instance.mysql_instance.public_ip_address}"
    find . -type f -name "*.php" -exec sed -i "s/localhost/$DB_IP/g" {} +
    find . -type f -name "*.php" -exec sed -i "s/\"\"/\"${var.db_password}\"/g" {} +

    # Import SQL (ถ้ามี)
    SQL_FILE=$(find . -name "*.sql" | head -n 1)
    if [ -n "$SQL_FILE" ]; then
      mysql -h "$DB_IP" -u "root" -p"${var.db_password}" -e "CREATE DATABASE IF NOT EXISTS sports_rental_system;"
      mysql -h "$DB_IP" -u "root" -p"${var.db_password}" sports_rental_system < "$SQL_FILE"
    fi

    chown -R www-data:www-data /var/www/html
    systemctl restart apache2
  EOF
}