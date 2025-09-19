#!/bin/bash

# Скрипт для сборки и загрузки пакета в pip репозиторий
# Использование: ./build-and-upload-package.sh [путь_к_пакету] [URL_репозитория]

set -e

PACKAGE_DIR=${1:-./example-package}
REPO_URL=${2:-http://localhost:8080/simple/}
REPO_DIR=${3:-/opt/pip-repo/simple}

echo "🔨 Сборка и загрузка пакета в pip репозиторий"
echo "📁 Директория пакета: $PACKAGE_DIR"
echo "🌐 URL репозитория: $REPO_URL"
echo ""

# Проверяем существование директории пакета
if [ ! -d "$PACKAGE_DIR" ]; then
    echo "❌ Директория пакета не найдена: $PACKAGE_DIR"
    exit 1
fi

cd "$PACKAGE_DIR"

# Проверяем наличие setup.py
if [ ! -f "setup.py" ]; then
    echo "❌ setup.py не найден в директории пакета"
    exit 1
fi

echo "1️⃣ Очистка предыдущих сборок..."
rm -rf build/ dist/ *.egg-info/

echo "2️⃣ Сборка пакета..."
python3 setup.py sdist bdist_wheel

echo "3️⃣ Проверка собранных файлов..."
ls -la dist/

echo "4️⃣ Загрузка в репозиторий..."
if [ -d "$REPO_DIR" ]; then
    # Копируем файлы в локальный репозиторий
    cp dist/* "$REPO_DIR/"
    echo "✅ Пакет загружен в локальный репозиторий: $REPO_DIR"
else
    echo "⚠️  Локальная директория репозитория не найдена: $REPO_DIR"
    echo "📦 Собранные файлы находятся в: $(pwd)/dist/"
    echo "   Скопируйте их вручную в ваш репозиторий"
fi

echo ""
echo "5️⃣ Информация о пакете:"
python3 setup.py --name --version

echo ""
echo "✅ Сборка завершена!"
echo ""
echo "📋 Следующие шаги:"
echo "1. Убедитесь, что сервер репозитория запущен"
echo "2. Протестируйте установку: pip install $(python3 setup.py --name)"
echo "3. Проверьте работу: python -c \"import $(python3 setup.py --name | tr '-' '_'); print('Пакет работает!')\""