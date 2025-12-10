#!/bin/bash

echo "Починається встановлення DevOps інструментів..."


if command -v docker >/dev/null 2>&1; then
    echo "Docker вже встановлено."
else
    echo "Встановлюю Docker..."
    sudo apt update
    sudo apt install -y apt-transport-https ca-certificates curl software-properties-common

    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo apt-key add -
    sudo add-apt-repository \
        "deb [arch=amd64] https://download.docker.com/linux/ubuntu focal stable"

    sudo apt update
    sudo apt install -y docker-ce
    echo "Docker встановлено."
fi


if command -v docker-compose >/dev/null 2>&1; then
    echo "Docker Compose вже встановлено."
else
    echo "Встановлюю Docker Compose..."
    sudo curl -L "https://github.com/docker/compose/releases/download/2.24.0/docker-compose-$(uname -s)-$(uname -m)" \
        -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
    echo "Docker Compose встановлено."
fi


if command -v python3 >/dev/null 2>&1; then
    echo "Python вже встановлено."
else
    echo "Встановлюю Python..."
    sudo apt update
    sudo apt install -y python3 python3-pip
    echo "Python встановлено."
fi


if python3 -m django --version >/dev/null 2>&1; then
    echo "Django вже встановлено."
else
    echo "Встановлюю Django..."
    pip3 install django
    echo "Django встановлено."
fi

echo "Готово! Всі інструменти встановлено."
