# Terraform Infrastructure - Lesson 5

Цей проєкт містить Terraform-конфігурацію для розгортання інфраструктури на AWS, включаючи налаштування стейт-файлів, мережевої інфраструктури та контейнерного реєстру.

## 📁 Структура проєкту

```
lesson-5/
│
├── main.tf                  # Головний файл для підключення модулів
├── backend.tf               # Налаштування бекенду для стейтів (S3 + DynamoDB)
├── outputs.tf               # Загальне виведення ресурсів
│
├── modules/                 # Каталог з усіма модулями
│   │
│   ├── s3-backend/          # Модуль для S3 та DynamoDB
│   │   ├── s3.tf            # Створення S3-бакета
│   │   ├── dynamodb.tf      # Створення DynamoDB
│   │   ├── variables.tf     # Змінні для S3
│   │   └── outputs.tf       # Виведення інформації про S3 та DynamoDB
│   │
│   ├── vpc/                 # Модуль для VPC
│   │   ├── vpc.tf           # Створення VPC, підмереж, Internet Gateway
│   │   ├── routes.tf        # Налаштування маршрутизації
│   │   ├── variables.tf     # Змінні для VPC
│   │   └── outputs.tf       # Виведення інформації про VPC
│   │
│   └── ecr/                 # Модуль для ECR
│       ├── ecr.tf           # Створення ECR репозиторію
│       ├── variables.tf     # Змінні для ECR
│       └── outputs.tf       # Виведення URL репозиторію ECR
│
└── README.md                # Документація проєкту
```

## 🚀 Команди для використання

### Ініціалізація проєкту
```bash
terraform init
```

### Перегляд плану змін
```bash
terraform plan
```

### Застосування змін
```bash
terraform apply
```

### Видалення інфраструктури
```bash
terraform destroy
```

## 📦 Опис модулів

### 1. S3-Backend (`modules/s3-backend`)

Модуль для налаштування віддаленого зберігання стейт-файлів Terraform.

**Ресурси:**
- **S3 Bucket** — бакет для зберігання файлів стейту з увімкненим версіюванням
- **DynamoDB Table** — таблиця для блокування стейтів (запобігає одночасним змінам)

**Змінні:**
| Змінна | Опис |
|--------|------|
| `bucket_name` | Назва S3-бакета для стейтів |
| `table_name` | Назва DynamoDB таблиці для блокування |

**Виходи:**
| Вихід | Опис |
|-------|------|
| `s3_bucket_name` | Назва створеного S3-бакета |
| `dynamodb_table_name` | Назва створеної DynamoDB таблиці |

---

### 2. VPC (`modules/vpc`)

Модуль для створення мережевої інфраструктури.

**Ресурси:**
- **VPC** — віртуальна приватна мережа з підтримкою DNS
- **Public Subnets (3)** — публічні підмережі з автоматичним призначенням публічних IP
- **Private Subnets (3)** — приватні підмережі
- **Internet Gateway** — для виходу публічних підмереж в інтернет
- **NAT Gateway** — для виходу приватних підмереж в інтернет
- **Elastic IP** — статична IP-адреса для NAT Gateway
- **Route Tables** — таблиці маршрутизації для публічних та приватних підмереж

**Змінні:**
| Змінна | Опис |
|--------|------|
| `vpc_cidr_block` | CIDR блок для VPC (напр. 10.0.0.0/16) |
| `public_subnets` | Список CIDR блоків для публічних підмереж |
| `private_subnets` | Список CIDR блоків для приватних підмереж |
| `availability_zones` | Список зон доступності |
| `vpc_name` | Ім'я VPC |

**Виходи:**
| Вихід | Опис |
|-------|------|
| `vpc_id` | ID створеної VPC |
| `public_subnets` | Список ID публічних підмереж |
| `private_subnets` | Список ID приватних підмереж |
| `internet_gateway_id` | ID Internet Gateway |
| `aws_eip_id` | ID Elastic IP |
| `aws_nat_gateway_id` | ID NAT Gateway |

---

### 3. ECR (`modules/ecr`)

Модуль для створення контейнерного реєстру.

**Ресурси:**
- **ECR Repository** — репозиторій для зберігання Docker-образів
- **Image Scanning** — автоматичне сканування образів при пуші
- **Repository Policy** — політика доступу до репозиторію

**Змінні:**
| Змінна | Опис |
|--------|------|
| `ecr_name` | Назва ECR-репозиторію |
| `scan_on_push` | Чи сканувати образи при пуші (за замовчуванням: true) |

**Виходи:**
| Вихід | Опис |
|-------|------|
| `repository_url` | URL ECR-репозиторію для пушу образів |
| `repository_arn` | ARN ECR-репозиторію |

## 🔧 Конфігурація бекенду

Стейт-файли зберігаються у S3 з блокуванням через DynamoDB:

```hcl
terraform {
  backend "s3" {
    bucket         = "terraform-state-bucket-455462"
    key            = "lesson-5/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
```

## 📋 Передумови

1. Встановлений [Terraform](https://www.terraform.io/downloads.html) версії >= 1.0
2. Налаштований AWS CLI з відповідними credentials
3. Доступ до AWS акаунту з правами на створення ресурсів

## 👤 Автор

GoIT DevOps Course - Lesson 5
