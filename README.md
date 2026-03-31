🛠 สิ่งที่ต้องเตรียม (Prerequisites)
ก่อนเริ่มรันโค้ด โปรดตรวจสอบว่าในเครื่องมีสิ่งเหล่านี้ติดตั้งอยู่:

Terraform CLI

Google Cloud SDK (gcloud CLI)

SSH Key: ไฟล์ gcp_key และ gcp_key.pub (ต้องวางไว้ในโฟลเดอร์เดียวกับโค้ด)

🚀 ขั้นตอนการใช้งานอย่างละเอียด (Step-by-Step)
1. การเตรียม SSH Key (กรณีที่ยังไม่มี)
เปิด Terminal/PowerShell ในโฟลเดอร์โปรเจกต์แล้วรันคำสั่ง:

Bash
ssh-keygen -t rsa -f gcp_key -C "admin"
# กด Enter ผ่าน Passphrase 2 ครั้งจนเสร็จ
2. การยืนยันตัวตน (Authentication)
รันคำสั่งเพื่อให้ Terraform มีสิทธิ์จัดการโปรเจกต์บน GCP:

Bash
gcloud auth application-default login
3. การกำหนดค่าตัวแปร (Configuration)
แก้ไขไฟล์ terraform.tfvars เพื่อระบุข้อมูลจริง:

project_id: ID ของ Google Cloud Project

db_password: รหัสผ่านสำหรับ MySQL (Root)

git_repo: URL ของ GitHub ที่เก็บโค้ด PHP (เช่น https://github.com/xxx/sport-rental.git)

4. การรัน Terraform (Infrastructure as Code)
รันคำสั่งตามลำดับดังนี้:

ขั้นเตรียมการ:
    terraform init
ตรวจสอบแผนการสร้าง Resource ว่าถูกต้องหรือไม่
    terraform plan
สร้าง Resource ทั้งหมดลง GCP

terraform apply -auto-approve
(รอประมาณ 5-10 นาทีเพื่อให้ Cloud SQL และ VM พร้อมใช้งาน)

5. การทดสอบเข้าใช้งาน
เมื่อรันเสร็จ ระบบจะแสดง Website_URL บนหน้าจอ:

ก๊อปปี้ URL (IP Address) ไปวางใน Web Browser

ระบบจะทำการติดตั้ง PHP, ดึงโค้ดจาก Git และ Import Database ให้อัตโนมัติ

ทดสอบเข้าหน้าเว็บเพื่อตรวจสอบการเชื่อมต่อฐานข้อมูล

🧹 การลบทรัพยากร (Cleanup)
เพื่อป้องกันค่าใช้จ่ายส่วนเกิน และทดสอบความสมบูรณ์ของโค้ด (5 คะแนน):
    terraform destroy -auto-approve
    
📂 รายชื่อไฟล์ในโปรเจกต์ (File Structure)
main.tf: โค้ดหลักสำหรับสร้าง Network, SQL, และ VM

variables.tf: ประกาศตัวแปรทั้งหมดที่ใช้ในโปรเจกต์

outputs.tf: กำหนดค่าแสดงผล (Website IP / SQL IP)

terraform.tfvars: ไฟล์ใส่ค่าเฉพาะส่วนบุคคล (Project ID / Password)

gcp_key & gcp_key.pub: กุญแจ SSH สำหรับเข้าถึงเครื่อง