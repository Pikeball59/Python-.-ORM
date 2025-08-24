import json
import sqlalchemy
import os
from sqlalchemy import Column, Integer, String, ForeignKey, DateTime, Numeric
from sqlalchemy.orm import relationship, declarative_base, sessionmaker

# Создаем базовый класс для моделей
Base = declarative_base()

# Определяем модели
class Publisher(Base):
    __tablename__ = 'publisher'
    id = Column(Integer, primary_key=True)
    name = Column(String, nullable=False)
    
    books = relationship("Book", back_populates="publisher")

class Shop(Base):
    __tablename__ = 'shop'
    id = Column(Integer, primary_key=True)
    name = Column(String, nullable=False)
    
    stocks = relationship("Stock", back_populates="shop")

class Book(Base):
    __tablename__ = 'book'
    id = Column(Integer, primary_key=True)
    title = Column(String, nullable=False)
    id_publisher = Column(Integer, ForeignKey('publisher.id'))
    
    publisher = relationship("Publisher", back_populates="books")
    stocks = relationship("Stock", back_populates="book")

class Stock(Base):
    __tablename__ = 'stock'
    id = Column(Integer, primary_key=True)
    id_book = Column(Integer, ForeignKey('book.id'))
    id_shop = Column(Integer, ForeignKey('shop.id'))
    count = Column(Integer)
    
    book = relationship("Book", back_populates="stocks")
    shop = relationship("Shop", back_populates="stocks")
    sales = relationship("Sale", back_populates="stock")

class Sale(Base):
    __tablename__ = 'sale'
    id = Column(Integer, primary_key=True)
    price = Column(Numeric(10, 2))
    date_sale = Column(DateTime)
    id_stock = Column(Integer, ForeignKey('stock.id'))
    count = Column(Integer)
    
    stock = relationship("Stock", back_populates="sales")

def create_tables(engine):
    """Создание таблиц в базе данных"""
    Base.metadata.create_all(engine)

def create_test_data():
    """Создание тестовых данных если файл не существует"""
    test_data = [
        {
            "model": "publisher",
            "pk": 1,
            "fields": {"name": "Питер"}
        },
        {
            "model": "publisher",
            "pk": 2,
            "fields": {"name": "Эксмо"}
        },
        {
            "model": "publisher",
            "pk": 3,
            "fields": {"name": "Дрофа"}
        },
        {
            "model": "shop",
            "pk": 1,
            "fields": {"name": "Буквоед"}
        },
        {
            "model": "shop",
            "pk": 2,
            "fields": {"name": "Лабиринт"}
        },
        {
            "model": "shop",
            "pk": 3,
            "fields": {"name": "Книжный мир"}
        },
        {
            "model": "book",
            "pk": 1,
            "fields": {"title": "Python для начинающих", "id_publisher": 1}
        },
        {
            "model": "book",
            "pk": 2,
            "fields": {"title": "Гарри Поттер и философский камень", "id_publisher": 2}
        },
        {
            "model": "book",
            "pk": 3,
            "fields": {"title": "Изучаем SQL", "id_publisher": 1}
        },
        {
            "model": "book",
            "pk": 4,
            "fields": {"title": "Властелин колец", "id_publisher": 3}
        },
        {
            "model": "stock",
            "pk": 1,
            "fields": {"id_book": 1, "id_shop": 1, "count": 10}
        },
        {
            "model": "stock",
            "pk": 2,
            "fields": {"id_book": 2, "id_shop": 1, "count": 5}
        },
        {
            "model": "stock",
            "pk": 3,
            "fields": {"id_book": 3, "id_shop": 2, "count": 8}
        },
        {
            "model": "stock",
            "pk": 4,
            "fields": {"id_book": 4, "id_shop": 3, "count": 3}
        },
        {
            "model": "stock",
            "pk": 5,
            "fields": {"id_book": 1, "id_shop": 2, "count": 7}
        },
        {
            "model": "sale",
            "pk": 1,
            "fields": {
                "price": "599.99",
                "date_sale": "2023-12-01T10:30:00",
                "id_stock": 1,
                "count": 2
            }
        },
        {
            "model": "sale",
            "pk": 2,
            "fields": {
                "price": "899.50",
                "date_sale": "2023-12-02T15:45:00",
                "id_stock": 2,
                "count": 1
            }
        },
        {
            "model": "sale",
            "pk": 3,
            "fields": {
                "price": "450.00",
                "date_sale": "2023-12-03T12:15:00",
                "id_stock": 3,
                "count": 3
            }
        },
        {
            "model": "sale",
            "pk": 4,
            "fields": {
                "price": "1200.00",
                "date_sale": "2023-12-04T16:20:00",
                "id_stock": 4,
                "count": 1
            }
        }
    ]
    
    # Создаем папку если не существует
    os.makedirs('fixtures', exist_ok=True)
    
    # Сохраняем данные в файл
    with open('fixtures/tests_data.json', 'w', encoding='utf-8') as f:
        json.dump(test_data, f, ensure_ascii=False, indent=2)
    
    print("✅ Тестовые данные созданы в fixtures/tests_data.json")
    return test_data

def setup_database():
    """Настройка базы данных и загрузка данных"""
    # Настройка подключения к базе данных
    DSN = 'postgresql://postgres:password@localhost:5432/bookstore_db'
    engine = sqlalchemy.create_engine(DSN)
    
    # Создание таблиц
    create_tables(engine)
    print("✅ Таблицы созданы успешно")
    
    # Создание сессии
    Session = sessionmaker(bind=engine)
    session = Session()
    
    try:
        # Проверяем существование файла с данными
        if not os.path.exists('fixtures/tests_data.json'):
            print("📝 Создаем тестовые данные...")
            test_data = create_test_data()
        else:
            # Загрузка данных из JSON файла
            with open('fixtures/tests_data.json', 'r', encoding='utf-8') as fd:
                test_data = json.load(fd)
        
        # Заполнение базы данных
        for record in test_data:
            model_class = {
                'publisher': Publisher,
                'shop': Shop,
                'book': Book,
                'stock': Stock,
                'sale': Sale,
            }[record.get('model')]
            
            # Создание объекта модели
            obj = model_class(id=record.get('pk'), **record.get('fields'))
            session.add(obj)
        
        # Сохранение изменений
        session.commit()
        print("✅ Данные успешно загружены в базу данных!")
        
    except Exception as e:
        session.rollback()
        print(f"❌ Ошибка при загрузке данных: {e}")
        return None
    finally:
        session.close()
    
    return engine

def find_shops_by_publisher(engine, publisher_input):
    """
    Функция для поиска магазинов, продающих книги определенного издателя
    """
    Session = sessionmaker(bind=engine)
    session = Session()
    
    try:
        # Определяем, является ли ввод числом (ID) или строкой (имя)
        if isinstance(publisher_input, int) or (isinstance(publisher_input, str) and publisher_input.isdigit()):
            # Поиск по ID
            publisher_id = int(publisher_input)
            publisher = session.query(Publisher).filter(Publisher.id == publisher_id).first()
            search_type = f"ID {publisher_id}"
        else:
            # Поиск по имени
            publisher_name = publisher_input
            publisher = session.query(Publisher).filter(Publisher.name.ilike(f'%{publisher_name}%')).first()
            search_type = f"имени '{publisher_name}'"
        
        if not publisher:
            print(f"❌ Издатель с {search_type} не найден")
            return
        
        # Запрос для поиска магазинов и книг этого издателя
        query = (
            session.query(
                Shop.name.label('shop_name'),
                Book.title.label('book_title')
            )
            .select_from(Shop)
            .join(Stock, Shop.id == Stock.id_shop)
            .join(Book, Stock.id_book == Book.id)
            .join(Publisher, Book.id_publisher == Publisher.id)
            .filter(Publisher.id == publisher.id)
            .distinct()
            .order_by(Shop.name, Book.title)
        )
        
        results = query.all()
        
        if results:
            print(f"\n📚 Магазины, продающие книги издателя '{publisher.name}':")
            print("=" * 60)
            
            current_shop = None
            for result in results:
                if result.shop_name != current_shop:
                    current_shop = result.shop_name
                    print(f"\n🏪 Магазин: {current_shop}")
                    print("  📚 Книги:")
                
                print(f"     📖 {result.book_title}")
            
            print(f"\n✅ Найдено {len(results)} книг в {len(set(r.shop_name for r in results))} магазинах")
        else:
            print(f"❌ Книги издателя '{publisher.name}' не найдены в магазинах")
            
    except Exception as e:
        print(f"❌ Ошибка при выполнении запроса: {e}")
    finally:
        session.close()

def show_all_publishers(engine):
    """Показать всех издателей"""
    Session = sessionmaker(bind=engine)
    session = Session()
    
    try:
        publishers = session.query(Publisher).order_by(Publisher.id).all()
        
        print("\n📋 СПИСОК ИЗДАТЕЛЕЙ:")
        print("=" * 40)
        for publisher in publishers:
            print(f"ID: {publisher.id:2d} | Name: {publisher.name}")
        print(f"\nВсего издателей: {len(publishers)}")
        
    except Exception as e:
        print(f"❌ Ошибка при получении списка издателей: {e}")
    finally:
        session.close()

def interactive_search(engine):
    """Интерактивный поиск магазинов по издателю"""
    while True:
        print("\n" + "="*60)
        print("🔍 ПОИСК МАГАЗИНОВ ПО ИЗДАТЕЛЮ")
        print("="*60)
        print("1. Поиск по ID издателя")
        print("2. Поиск по имени издателя")
        print("3. Показать всех издателей")
        print("4. Выход")
        print("-"*60)
        
        choice = input("Выберите вариант (1-4): ").strip()
        
        if choice == '1':
            publisher_id = input("Введите ID издателя: ").strip()
            if publisher_id:
                find_shops_by_publisher(engine, publisher_id)
            else:
                print("❌ ID не может быть пустым")
        
        elif choice == '2':
            publisher_name = input("Введите имя издателя: ").strip()
            if publisher_name:
                find_shops_by_publisher(engine, publisher_name)
            else:
                print("❌ Имя не может быть пустым")
        
        elif choice == '3':
            show_all_publishers(engine)
        
        elif choice == '4':
            print("👋 До свидания!")
            break
        
        else:
            print("❌ Неверный выбор. Попробуйте снова.")

def main():
    """Основная функция"""
    print("🎯 СИСТЕМА УПРАВЛЕНИЯ КНИЖНЫМ МАГАЗИНОМ")
    print("="*50)
    
    try:
        # Настройка базы данных и загрузка данных
        engine = setup_database()
        
        if engine:
            # Запуск интерактивного поиска
            interactive_search(engine)
        else:
            print("❌ Не удалось настроить базу данных")
            
    except sqlalchemy.exc.OperationalError:
        print("\n❌ ОШИБКА ПОДКЛЮЧЕНИЯ К БАЗЕ ДАННЫХ")
        print("="*50)
        print("Пожалуйста, убедитесь что:")
        print("1. PostgreSQL установлен и запущен")
        print("2. База данных 'bookstore_db' создана")
        print("3. Правильно настроена DSN строка в коде")
        print("\nТекущая DSN: postgresql://postgres:password@localhost:5432/bookstore_db")
        print("\nИзмените DSN строку в коде под вашу конфигурацию:")
        print("DSN = 'postgresql://username:password@localhost:5432/database_name'")
        
    except Exception as e:
        print(f"❌ Неожиданная ошибка: {e}")

if __name__ == "__main__":
    main()