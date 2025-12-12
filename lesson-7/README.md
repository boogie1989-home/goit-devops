# Terraform Infrastructure - Lesson 7

Цей проєкт містить Terraform-конфігурацію для розгортання Kubernetes-кластера (EKS) на AWS з Helm-чартами для Django-застосунку.

## 📋 Опис завдання

1. ✅ Створення кластера Kubernetes через Terraform у існуючій VPC
2. ✅ Налаштування ECR для зберігання Docker-образу Django
3. ✅ Завантаження Docker-образу до ECR
4. ✅ Створення Helm chart (deployment, service, hpa, configmap)
5. ✅ Перенесення змінних середовища в ConfigMap

---

## 📁 Структура проєкту

```
lesson-7/
│
├── main.tf                  # Головний файл для підключення модулів
├── backend.tf               # Налаштування бекенду (S3 + DynamoDB)
├── outputs.tf               # Виводи ресурсів
│
├── modules/
│   ├── s3-backend/          # S3 та DynamoDB для стейтів
│   │   ├── s3.tf
│   │   ├── dynamodb.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── vpc/                 # VPC, підмережі, IGW, NAT
│   │   ├── vpc.tf
│   │   ├── routes.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── ecr/                 # ECR репозиторій
│   │   ├── ecr.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── eks/                 # EKS кластер
│       ├── eks.tf
│       ├── node.tf
│       ├── variables.tf
│       └── outputs.tf
│
└── charts/
    └── django-app/
        ├── templates/
        │   ├── deployment.yaml
        │   ├── service.yaml
        │   ├── configmap.yaml
        │   └── hpa.yaml
        ├── Chart.yaml
        └── values.yaml
```

---

## 🚀 Розгортання інфраструктури

### 1. Ініціалізація Terraform

```bash
cd lesson-7
terraform init
terraform plan
terraform apply
```

### 2. Налаштування kubectl

```bash
aws eks --region us-east-1 update-kubeconfig --name goit-eks-cluster-demo
kubectl get nodes
```

### 3. Завантаження Docker-образу до ECR

```bash
# Логін до ECR
aws ecr get-login-password --region us-east-1 | \
  docker login --username AWS --password-stdin 316096517379.dkr.ecr.us-east-1.amazonaws.com

# Тегування образу
docker tag django-app:latest 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr:latest

# Пуш до ECR
docker push 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr:latest
```

### 4. Розгортання Helm-чарту

```bash
# Встановлення
helm install django ./charts/django-app

# Перевірка
kubectl get pods
kubectl get svc
kubectl get hpa

# Оновлення (після змін)
helm upgrade django ./charts/django-app

# Видалення
helm uninstall django
```

---

## 📦 Опис модулів

### S3-Backend (`modules/s3-backend`)
- S3 бакет для зберігання terraform.tfstate
- DynamoDB таблиця для блокування стейтів

### VPC (`modules/vpc`)
- VPC з CIDR 10.0.0.0/16
- 3 публічні підмережі (10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24)
- 3 приватні підмережі (10.0.4.0/24, 10.0.5.0/24, 10.0.6.0/24)
- Internet Gateway та NAT Gateway
- Route Tables для публічних та приватних підмереж

### ECR (`modules/ecr`)
- Репозиторій для Docker-образів
- Автоматичне сканування на вразливості

### EKS (`modules/eks`)
- EKS кластер з API автентифікацією
- Node Group з EC2 інстансами
- IAM ролі для кластера та нодів

---

## 🎯 Helm Chart (`charts/django-app`)

### Компоненти:

| Файл | Опис |
|------|------|
| `deployment.yaml` | Deployment Django з образом з ECR, envFrom для ConfigMap |
| `service.yaml` | Service типу LoadBalancer для зовнішнього доступу |
| `configmap.yaml` | ConfigMap зі змінними середовища з values.yaml |
| `hpa.yaml` | HPA: масштабування 2-6 подів при CPU > 70% |

### Конфігурація `values.yaml`:

```yaml
image:
  repository: 316096517379.dkr.ecr.us-east-1.amazonaws.com/lesson-6-ecr
  tag: latest
  pullPolicy: IfNotPresent

service:
  type: LoadBalancer
  port: 8000

config:
  POSTGRES_PORT: 5432
  POSTGRES_HOST: db
  POSTGRES_USER: django_user
  POSTGRES_DB: django_db
  POSTGRES_PASSWORD: pass9764gd
```

### Особливості Helm-чарту:

- **Deployment**: використовує `envFrom` для підключення всіх змінних з ConfigMap
- **Service**: тип `LoadBalancer` створює AWS ELB для зовнішнього доступу
- **HPA**: автомасштабування подів на основі CPU utilization (target: 70%)
- **ConfigMap**: динамічно генерується з секції `config` у values.yaml

---

## 🔧 Конфігурація бекенду

```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-475462"
    key            = "lesson-7/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

---

## 📋 Передумови

- Terraform >= 1.0
- AWS CLI з налаштованими credentials
- kubectl
- Helm 3.x
- Docker

---

## 🔍 Перевірка роботи

```bash
# Стан подів
kubectl get pods -w

# Стан сервісів (отримати EXTERNAL-IP)
kubectl get svc

# Стан HPA
kubectl get hpa

# Логи поду
kubectl logs -f deployment/django-django

# Опис поду
kubectl describe pod <pod-name>
```

---

## 📊 Критерії виконання

| Критерій | Статус |
|----------|--------|
| Кластер Kubernetes створений через Terraform | ✅ |
| ECR створений і містить Docker-образ | ✅ |
| Deployment, Service, HPA працюють у кластері | ✅ |
| ConfigMap створено та використовується | ✅ |
