# 🚀 Быстрый старт: Собственный pip репозиторий

## За 5 минут до работающего репозитория

### 1. Запустите автоматическую настройку
```bash
./setup-pip-repo.sh
```

### 2. Запустите сервер репозитория
```bash
/opt/pip-repo/start-server.sh
```

### 3. В новом терминале протестируйте
```bash
./test-pip-repo.sh
```

### 4. Установите пакет из вашего репозитория
```bash
pip install requests
```

## 📦 Добавление собственных пакетов

### Создайте тестовый пакет
```bash
cd example-package
./build-and-upload-package.sh
```

### Добавьте существующие пакеты
```bash
/opt/pip-repo/add-package.sh numpy pandas matplotlib
```

## 🔧 Настройка для команды

### На всех машинах разработчиков выполните:
```bash
# Скачайте и запустите скрипт настройки клиента
curl -sSL https://your-server/setup-client.sh | bash
```

### Или настройте вручную:
```bash
mkdir -p ~/.pip
cat > ~/.pip/pip.conf << EOF
[global]
index-url = http://your-server:8080/simple/
trusted-host = your-server
EOF
```

## 🐳 Docker

```dockerfile
FROM python:3.9
RUN mkdir -p /root/.pip && \
    echo "[global]" > /root/.pip/pip.conf && \
    echo "index-url = http://your-pip-server:8080/simple/" >> /root/.pip/pip.conf && \
    echo "trusted-host = your-pip-server" >> /root/.pip/pip.conf
COPY requirements.txt .
RUN pip install -r requirements.txt
```

## 📋 Полезные команды

```bash
# Проверить конфигурацию pip
pip config list

# Установить из конкретного репозитория
pip install -i http://localhost:8080/simple/ package_name

# Поиск в репозитории
pip search --index http://localhost:8080/simple/ package_name

# Показать информацию о пакете
pip show package_name
```

## 🆘 Решение проблем

### Репозиторий недоступен
```bash
# Проверить, запущен ли сервер
curl -I http://localhost:8080/simple/

# Запустить сервер
/opt/pip-repo/start-server.sh
```

### SSL ошибки
```bash
# Добавить trusted-host
pip install --trusted-host localhost package_name
```

### Медленная загрузка
```bash
# Увеличить timeout
pip install --timeout 300 package_name
```

## 📚 Подробная документация

Смотрите `pip-repository-guide.md` для полного руководства с различными методами настройки.