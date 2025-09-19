#!/bin/bash

# Скрипт для тестирования pip репозитория
# Использование: ./test-pip-repo.sh [URL_репозитория]

set -e

REPO_URL=${1:-http://localhost:8080/simple/}

echo "🧪 Тестирование pip репозитория: $REPO_URL"
echo ""

# Проверяем доступность репозитория
echo "1️⃣ Проверка доступности репозитория..."
if curl -s -I "$REPO_URL" | grep -q "200 OK"; then
    echo "✅ Репозиторий доступен"
else
    echo "❌ Репозиторий недоступен. Убедитесь, что сервер запущен."
    exit 1
fi

# Проверяем список пакетов
echo ""
echo "2️⃣ Проверка списка пакетов..."
PACKAGES=$(curl -s "$REPO_URL" | grep -o 'href="[^"]*\.whl"' | sed 's/href="//g' | sed 's/"//g' | head -5)
if [ -n "$PACKAGES" ]; then
    echo "✅ Найдены пакеты:"
    echo "$PACKAGES" | while read pkg; do
        echo "   - $pkg"
    done
else
    echo "❌ Пакеты не найдены"
fi

# Тестируем установку пакета
echo ""
echo "3️⃣ Тестирование установки пакета..."
echo "Устанавливаем requests из локального репозитория..."

# Создаем временную виртуальную среду для тестирования
TEMP_DIR=$(mktemp -d)
cd "$TEMP_DIR"
python3 -m venv test_env
source test_env/bin/activate

# Пытаемся установить пакет
if pip install -i "$REPO_URL" requests --trusted-host localhost; then
    echo "✅ Пакет успешно установлен из локального репозитория"
    
    # Проверяем, что пакет работает
    if python -c "import requests; print('requests version:', requests.__version__)"; then
        echo "✅ Пакет работает корректно"
    else
        echo "❌ Пакет установлен, но не работает"
    fi
else
    echo "❌ Не удалось установить пакет"
fi

# Очистка
deactivate
cd /
rm -rf "$TEMP_DIR"

echo ""
echo "4️⃣ Проверка конфигурации pip..."
if [ -f ~/.pip/pip.conf ]; then
    echo "✅ Конфигурация pip найдена:"
    cat ~/.pip/pip.conf
else
    echo "⚠️  Конфигурация pip не найдена"
    echo "Создайте ~/.pip/pip.conf с настройками репозитория"
fi

echo ""
echo "🎉 Тестирование завершено!"
echo ""
echo "💡 Полезные команды:"
echo "   pip config list                    # Показать текущую конфигурацию"
echo "   pip install -i $REPO_URL <package> # Установить из конкретного репозитория"
echo "   pip search --index $REPO_URL <package> # Поиск в репозитории"