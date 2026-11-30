<<<<<<< HEAD
# CASE 09 — Car Rental Management System (Автокөлік жалдау)

SQL және деректер қорын басқару пәні бойынша қорытынды жоба.
ДҚБЖ: PostgreSQL 18. Деректер кезеңі: 01.12.2025 – 27.11.2026, 10 филиал, 44 көлік.

## Жоба құрылымы

```
car-rental-management-system/
├── README.md
├── docs/
│   ├── Technical_Documentation.docx — №1 Техникалық құжаттама
│   ├── ERD_diagram.pdf              — №2 ER-диаграмма (pgAdmin)
│   └── Final_Business_Report.docx   — №7 Қорытынды бизнес-есеп
├── database/
│   ├── 01_create_tables.sql      — №3 Кестелер құрылымы (14 кесте, DDL)
│   └── 02_insert_data.sql        — №4 Тест деректері (INSERT INTO)
├── queries/
│   └── queries.sql               — №5 Аналитикалық сұраулар
├── screenshots/
│   └── Execution_Screenshots.pdf    — №6 Сұраулардың скриншоттары
└── presentation/                 — №8 Презентация
```

## Іске қосу реті (pgAdmin)

1. `CREATE DATABASE car_rental;`
2. `car_rental` базасында Query Tool ашып, `database/01_create_tables.sql` орындау (F5).
3. `database/02_insert_data.sql` орындау (F5).
4. `queries/queries.sql` ішіндегі сұрауларды бір-бірлеп орындау.
   Соңғы бөлім (ALTER, UPDATE, DELETE, DROP) деректерді өзгертеді — оны ең соңында орындау керек.

## Деректер көлемі

branches 10, employees 30, car_categories 10, car_brands 15, car_models 33, cars 44,
customers 250, rentals 547, rental_details 905, insurance 334, payments 674,
maintenance 127, repairs 67, fines 124.
=======
# 9-CAR-RENTAL-MANAGEMENT-SYSTEM
>>>>>>> 303cae810ce0aef0535a5946fc6dbf7fdf653354
