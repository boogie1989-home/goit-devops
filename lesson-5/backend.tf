terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-475462"# Назва S3-бакета
    key            = "lesson-6/terraform.tfstate"   # Шлях до файлу стейту
    region         = "us-east-1"                    # Регіон AWS
    dynamodb_table = "terraform-locks"              # Назва таблиці DynamoDB
    encrypt        = true                           # Шифрування файлу стейту
  }
}

