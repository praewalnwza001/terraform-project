output "Website_URL" {
  description = "URL สำหรับเข้าหน้าเว็บเช่าอุปกรณ์กีฬา"
  value       = "http://${google_compute_instance.web_server.network_interface[0].access_config[0].nat_ip}"
}

output "Cloud_SQL_IP" {
  description = "ไอพีของฐานข้อมูล Cloud SQL"
  value       = google_sql_database_instance.mysql_instance.public_ip_address
}