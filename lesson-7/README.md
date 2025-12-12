# Terraform Infrastructure - Lesson 5

Цей проєкт містить Terraform-конфігурацію для розгортання інфраструктури на AWS, включаючи налаштування стейт-файлів, мережевої інфраструктури, контейнерного реєстру, Kubernetes-кластера та Helm-чартів для Django-застосунку.

## 📁 Структура проєкту

```
lesson-5/
│
├── main.tf                  # Головний файл для підключення модулів
├── backend.tf               # Налаштування бекенду для стейтів (S3 + DynamoDB)
├── outputs.tf               # Загальне виведення ресурсів
│
├── modules/                 # Каталог з усіма модулями
│   ├── s3-backend/          # Модуль для S3 та DynamoDB
│   ├── vpc/                 # Модуль для VPC
│   ├── ecr/                 # Модуль для ECR
│   └── eks/                 # Модуль для Kubernetes кластера
│
├── charts/                  # Helm-чарти для застосунків
│   └── django-app/
│       ├── templates/
│       │   ├── deployment.yaml
│       │   ├── service.yaml
│       │   ├── configmap.yaml
│       │   └── hpa.yaml
│       ├── Chart.yaml
│       └── values.yaml
│
└── README.md
```

## 🚀 Команди для використання

### Terraform
```bash
terraform init      # Ініціалізація
terraform plan      # Перегляд плану
terraform apply     # Застосування змін
terraform destroy   # Видалення інфраструктури
```

### Налаштування kubectl
```bash
aws eks --region us-east-1 update-kubeconfig --name goit-eks-cluster-demo
```

### Завантаження Docker-образу до ECR
```bash
# Логін до ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 316096517379.dkr.ecr.us-east-1.amazonaws.com

# Тегування та пуш
docker tag <your-image>:latest 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr:latest
docker push 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr:latest
```

### Розгортання Helm-чарту
```bash
helm install django charts/django-app --values charts/django-app/values.yaml
```

## 📦 Опис модулів

### 1. S3-Backend (`modules/s3-backend`)
Модуль для віддаленого зберігання стейт-файлів Terraform (S3 + DynamoDB для блокування).

### 2. VPC (`modules/vpc`)
Мережева інфраструктура: VPC, публічні/приватні підмережі, Internet Gateway, NAT Gateway, Route Tables.

### 3. ECR (`modules/ecr`)
Контейнерний реєстр для зберігання Docker-образів з автоматичним скануванням.

### 4. EKS (`modules/eks`)
Kubernetes-кластер на AWS з Node Group для запуску подів.

---

## 🎯 Helm Chart (`charts/django-app`)

Helm-чарт для розгортання Django-застосунку в Kubernetes.

**Компоненти:**
- **Deployment** — розгортання Django з образом з ECR
- **Service** — LoadBalancer для зовнішнього доступу
- **ConfigMap** — змінні середовища для застосунку
- **HPA** — автомасштабування (2-6 подів при CPU > 70%)

**Параметри `values.yaml`:**
```yaml
image:
  repository: 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr
  tag: latest

service:
  type: LoadBalancer
  port: 8000

config:
  POSTGRES_HOST: db
  POSTGRES_PORT: 5432
  POSTGRES_USER: goit_user
  POSTGRES_DB: goit_db
  POSTGRES_PASSWORD: goitpassword
```

## 🔧 Конфігурація бекенду

```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-475462"
    key            = "lesson-6/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

## 📋 Передумови

1. Terraform >= 1.0
2. AWS CLI з налаштованими credentials
3. kubectl для роботи з Kubernetes
4. Helm для розгортання чартів

