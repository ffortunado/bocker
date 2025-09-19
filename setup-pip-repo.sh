#!/bin/bash

# Скрипт для быстрой настройки pip репозитория
# Использование: ./setup-pip-repo.sh [порт] [директория]

set -e

# Параметры по умолчанию
PORT=${1:-8080}
REPO_DIR=${2:-/opt/pip-repo}
PACKAGES="requests numpy pandas flask django"

echo "🚀 Настройка pip репозитория..."
echo "📁 Директория: $REPO_DIR"
echo "🌐 Порт: $PORT"

# Создаем директорию репозитория
echo "📂 Создание директории репозитория..."
sudo mkdir -p "$REPO_DIR/simple"
sudo chown -R $USER:$USER "$REPO_DIR"

# Скачиваем популярные пакеты
echo "📦 Скачивание пакетов..."
cd "$REPO_DIR"
pip download -d simple/ $PACKAGES

# Создаем конфигурацию pip
echo "⚙️  Настройка pip клиента..."
mkdir -p ~/.pip
cat > ~/.pip/pip.conf << EOF
[global]
index-url = http://localhost:$PORT/simple/
trusted-host = localhost
timeout = 60
retries = 3
EOF

# Создаем скрипт для запуска сервера
cat > "$REPO_DIR/start-server.sh" << EOF
#!/bin/bash
echo "🌐 Запуск pip репозитория на http://localhost:$PORT"
echo "📦 Доступные пакеты:"
ls -la simple/
echo ""
echo "Для остановки нажмите Ctrl+C"
cd "$REPO_DIR"
python3 -m http.server $PORT
EOF

chmod +x "$REPO_DIR/start-server.sh"

# Создаем скрипт для добавления пакетов
cat > "$REPO_DIR/add-package.sh" << EOF
#!/bin/bash
if [ \$# -eq 0 ]; then
    echo "Использование: \$0 <package_name> [package_name2] ..."
    exit 1
fi

echo "📦 Добавление пакетов: \$@"
cd "$REPO_DIR"
pip download -d simple/ "\$@"
echo "✅ Пакеты добавлены в репозиторий"
EOF

chmod +x "$REPO_DIR/add-package.sh"

echo ""
echo "✅ Настройка завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Запустите сервер: $REPO_DIR/start-server.sh"
echo "2. В другом терминале протестируйте: pip install requests"
echo "3. Добавьте новые пакеты: $REPO_DIR/add-package.sh <package_name>"
echo ""
echo "🔧 Конфигурация pip сохранена в ~/.pip/pip.conf"
echo "🌐 URL репозитория: http://localhost:$PORT/simple/"