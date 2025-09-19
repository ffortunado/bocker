"""
Модуль для демонстрации функциональности пакета
"""

import requests
from colorama import init, Fore, Style

# Инициализация colorama для Windows
init(autoreset=True)


def say_hello(name="World"):
    """
    Выводит приветствие с цветным текстом
    
    Args:
        name (str): Имя для приветствия
    """
    message = f"Hello, {name}! 👋"
    print(f"{Fore.GREEN}{Style.BRIGHT}{message}{Style.RESET_ALL}")
    
    # Демонстрация использования requests
    try:
        response = requests.get("https://httpbin.org/json", timeout=5)
        if response.status_code == 200:
            print(f"{Fore.BLUE}✅ Успешно подключились к интернету!{Style.RESET_ALL}")
        else:
            print(f"{Fore.YELLOW}⚠️  Проблемы с подключением{Style.RESET_ALL}")
    except requests.RequestException:
        print(f"{Fore.RED}❌ Нет подключения к интернету{Style.RESET_ALL}")


def get_package_info():
    """
    Возвращает информацию о пакете
    
    Returns:
        dict: Информация о пакете
    """
    return {
        "name": "my-test-package",
        "version": "1.0.0",
        "description": "Тестовый пакет для демонстрации pip репозитория",
        "author": "Your Name"
    }