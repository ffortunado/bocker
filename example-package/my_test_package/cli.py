"""
Командная строка для тестового пакета
"""

import argparse
from .hello_world import say_hello, get_package_info


def main():
    """Главная функция CLI"""
    parser = argparse.ArgumentParser(
        description="Тестовый пакет для демонстрации pip репозитория"
    )
    
    parser.add_argument(
        "--name", 
        default="World",
        help="Имя для приветствия (по умолчанию: World)"
    )
    
    parser.add_argument(
        "--info",
        action="store_true",
        help="Показать информацию о пакете"
    )
    
    args = parser.parse_args()
    
    if args.info:
        info = get_package_info()
        print("📦 Информация о пакете:")
        for key, value in info.items():
            print(f"   {key}: {value}")
    else:
        say_hello(args.name)


if __name__ == "__main__":
    main()