# Гайд: Создание собственного pip репозитория

## Введение

Собственный pip репозиторий позволяет:
- Контролировать версии пакетов
- Использовать приватные пакеты
- Работать в изолированной среде
- Ускорить установку пакетов (локальная сеть)

## Метод 1: Простой HTTP сервер (рекомендуется для начала)

### Шаг 1: Создание структуры репозитория

```bash
mkdir -p /opt/pip-repo/simple
cd /opt/pip-repo
```

### Шаг 2: Настройка веб-сервера

#### Вариант A: Python HTTP сервер (для тестирования)
```bash
cd /opt/pip-repo
python3 -m http.server 8080
```

#### Вариант B: Nginx (для продакшена)
```nginx
server {
    listen 80;
    server_name your-pip-repo.local;
    root /opt/pip-repo;
    
    location / {
        autoindex on;
        autoindex_exact_size off;
        autoindex_localtime on;
    }
}
```

### Шаг 3: Добавление пакетов в репозиторий

```bash
# Скачиваем пакеты из PyPI
pip download requests numpy -d /opt/pip-repo/simple/

# Или копируем уже установленные пакеты
cp -r /usr/local/lib/python3.*/site-packages/requests* /opt/pip-repo/simple/
```

### Шаг 4: Настройка pip для использования локального репозитория

#### Вариант A: Глобальная настройка
```bash
# Создаем конфигурационный файл
mkdir -p ~/.pip
cat > ~/.pip/pip.conf << EOF
[global]
index-url = http://localhost:8080/simple/
trusted-host = localhost
EOF
```

#### Вариант B: Настройка для конкретного проекта
```bash
# В директории проекта создаем pip.conf
mkdir -p .pip
cat > .pip/pip.conf << EOF
[global]
index-url = http://localhost:8080/simple/
trusted-host = localhost
EOF
```

#### Вариант C: Использование переменных окружения
```bash
export PIP_INDEX_URL=http://localhost:8080/simple/
export PIP_TRUSTED_HOST=localhost
```

## Метод 2: Использование devpi (продвинутый)

### Установка devpi
```bash
pip install devpi-server devpi-client
```

### Настройка devpi сервера
```bash
# Инициализация сервера
devpi-server --start --host 0.0.0.0 --port 3141

# В другом терминале настраиваем клиент
devpi use http://localhost:3141
devpi login root --password=
devpi index -c dev bases=root/pypi
```

### Загрузка пакетов
```bash
# Загружаем пакет в репозиторий
devpi upload /path/to/your/package.whl

# Или импортируем из PyPI
devpi install requests
```

### Настройка pip для devpi
```bash
pip install -i http://localhost:3141/root/dev/+simple/ requests
```

## Метод 3: Использование bandersnatch (зеркало PyPI)

### Установка bandersnatch
```bash
pip install bandersnatch
```

### Настройка
```bash
# Создаем конфигурацию
bandersnatch mirror --config /etc/bandersnatch.conf

# Запускаем синхронизацию
bandersnatch mirror
```

## Практические примеры

### Пример 1: Создание простого репозитория

```bash
#!/bin/bash
# setup-pip-repo.sh

REPO_DIR="/opt/pip-repo"
PORT=8080

# Создаем директорию
mkdir -p $REPO_DIR/simple

# Скачиваем популярные пакеты
pip download -d $REPO_DIR/simple/ \
    requests \
    numpy \
    pandas \
    flask \
    django

# Запускаем сервер
cd $REPO_DIR
echo "Запуск сервера на порту $PORT"
echo "URL: http://localhost:$PORT/simple/"
python3 -m http.server $PORT
```

### Пример 2: Автоматическое обновление репозитория

```bash
#!/bin/bash
# update-repo.sh

REPO_DIR="/opt/pip-repo/simple"
PACKAGES="requests numpy pandas"

for package in $PACKAGES; do
    echo "Обновление $package..."
    pip download -d $REPO_DIR/ $package --upgrade
done

echo "Репозиторий обновлен!"
```

### Пример 3: Скрипт для настройки клиента

```bash
#!/bin/bash
# setup-client.sh

REPO_URL="http://your-server:8080/simple/"

# Создаем конфигурацию pip
mkdir -p ~/.pip
cat > ~/.pip/pip.conf << EOF
[global]
index-url = $REPO_URL
trusted-host = $(echo $REPO_URL | sed 's|http://||' | sed 's|:.*||')
EOF

echo "Pip настроен для использования репозитория: $REPO_URL"
echo "Теперь можно использовать: pip install package_name"
```

## Настройка для команды/компании

### 1. Корпоративная настройка
```bash
# На всех машинах разработчиков
sudo mkdir -p /etc/pip
sudo tee /etc/pip/pip.conf << EOF
[global]
index-url = http://your-corporate-pip-server:8080/simple/
trusted-host = your-corporate-pip-server
timeout = 60
retries = 3
EOF
```

### 2. Docker контейнеры
```dockerfile
# Dockerfile
FROM python:3.9

# Настраиваем pip для использования корпоративного репозитория
RUN mkdir -p /root/.pip && \
    echo "[global]" > /root/.pip/pip.conf && \
    echo "index-url = http://your-pip-server:8080/simple/" >> /root/.pip/pip.conf && \
    echo "trusted-host = your-pip-server" >> /root/.pip/pip.conf

COPY requirements.txt .
RUN pip install -r requirements.txt
```

### 3. CI/CD интеграция
```yaml
# .github/workflows/ci.yml
name: CI
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v2
    - name: Setup pip repository
      run: |
        mkdir -p ~/.pip
        echo "[global]" > ~/.pip/pip.conf
        echo "index-url = http://your-pip-server:8080/simple/" >> ~/.pip/pip.conf
        echo "trusted-host = your-pip-server" >> ~/.pip/pip.conf
    - name: Install dependencies
      run: pip install -r requirements.txt
```

## Безопасность и лучшие практики

### 1. Аутентификация
```bash
# Для devpi с аутентификацией
devpi login username --password=secret
```

### 2. HTTPS
```nginx
server {
    listen 443 ssl;
    server_name your-pip-repo.local;
    
    ssl_certificate /path/to/cert.pem;
    ssl_certificate_key /path/to/key.pem;
    
    root /opt/pip-repo;
    location / {
        autoindex on;
    }
}
```

### 3. Резервное копирование
```bash
#!/bin/bash
# backup-repo.sh
tar -czf pip-repo-backup-$(date +%Y%m%d).tar.gz /opt/pip-repo/
```

## Мониторинг и логирование

### 1. Логирование доступа
```nginx
server {
    access_log /var/log/nginx/pip-repo-access.log;
    error_log /var/log/nginx/pip-repo-error.log;
    
    location / {
        autoindex on;
    }
}
```

### 2. Мониторинг использования
```bash
#!/bin/bash
# monitor-usage.sh
tail -f /var/log/nginx/pip-repo-access.log | grep "GET /simple/"
```

## Устранение неполадок

### Проблема: pip не может найти пакеты
```bash
# Проверяем доступность репозитория
curl -I http://localhost:8080/simple/

# Проверяем конфигурацию pip
pip config list
```

### Проблема: SSL ошибки
```bash
# Добавляем trusted-host
pip install --trusted-host your-server package_name
```

### Проблема: Медленная загрузка
```bash
# Увеличиваем timeout
pip install --timeout 300 package_name
```

## Заключение

Собственный pip репозиторий дает полный контроль над зависимостями проекта. Начните с простого HTTP сервера для тестирования, затем переходите к более продвинутым решениям как devpi для продакшена.

### Полезные команды для проверки:
```bash
# Проверить текущую конфигурацию pip
pip config list

# Проверить доступность репозитория
pip search --index http://localhost:8080/simple/ requests

# Установить пакет из конкретного репозитория
pip install -i http://localhost:8080/simple/ requests
```