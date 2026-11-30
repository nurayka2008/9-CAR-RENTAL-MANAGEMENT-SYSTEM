DROP TABLE IF EXISTS fines, repairs, maintenance, payments, insurance, rental_details, rentals,
    customers, cars, car_models, car_brands, car_categories, employees, branches CASCADE;

CREATE TABLE branches (
    branch_id     SERIAL PRIMARY KEY,
    branch_name   VARCHAR(100) NOT NULL UNIQUE,
    city          VARCHAR(60)  NOT NULL,
    address       VARCHAR(200) NOT NULL,
    phone         VARCHAR(20)  NOT NULL UNIQUE,
    branch_type   VARCHAR(20)  NOT NULL CHECK (branch_type IN ('Airport', 'City', 'Railway')),
    opened_at     DATE         NOT NULL
);

CREATE TABLE employees (
    employee_id   SERIAL PRIMARY KEY,
    branch_id     INT           NOT NULL REFERENCES branches(branch_id),
    full_name     VARCHAR(120)  NOT NULL,
    email         VARCHAR(120)  NOT NULL UNIQUE,
    phone         VARCHAR(20)   NOT NULL UNIQUE,
    position      VARCHAR(30)   NOT NULL CHECK (position IN ('Manager', 'Rental Agent', 'Mechanic', 'Inspector')),
    salary        NUMERIC(12,2) NOT NULL CHECK (salary > 0),
    hired_at      DATE          NOT NULL,
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE
);

CREATE TABLE car_categories (
    category_id           SERIAL PRIMARY KEY,
    category_name         VARCHAR(40)   NOT NULL UNIQUE,
    deposit_amount        NUMERIC(10,2) NOT NULL CHECK (deposit_amount >= 0),
    min_driver_age        SMALLINT      NOT NULL DEFAULT 21 CHECK (min_driver_age BETWEEN 18 AND 30),
    min_experience_years  SMALLINT      NOT NULL DEFAULT 1 CHECK (min_experience_years BETWEEN 0 AND 10),
    description           TEXT
);

CREATE TABLE car_brands (
    brand_id      SERIAL PRIMARY KEY,
    brand_name    VARCHAR(60) NOT NULL UNIQUE,
    country       VARCHAR(60) NOT NULL
);

CREATE TABLE car_models (
    model_id      SERIAL PRIMARY KEY,
    brand_id      INT           NOT NULL REFERENCES car_brands(brand_id),
    category_id   INT           NOT NULL REFERENCES car_categories(category_id),
    model_name    VARCHAR(60)   NOT NULL,
    seats         SMALLINT      NOT NULL CHECK (seats BETWEEN 2 AND 9),
    fuel_type     VARCHAR(20)   NOT NULL CHECK (fuel_type IN ('Petrol', 'Diesel', 'Hybrid', 'Electric', 'Gas')),
    transmission  VARCHAR(20)   NOT NULL CHECK (transmission IN ('Automatic', 'Manual')),
    daily_rate    NUMERIC(10,2) NOT NULL CHECK (daily_rate > 0),
    UNIQUE (brand_id, model_name)
);

CREATE TABLE cars (
    car_id            SERIAL PRIMARY KEY,
    model_id          INT           NOT NULL REFERENCES car_models(model_id),
    branch_id         INT           NOT NULL REFERENCES branches(branch_id),
    plate_number      VARCHAR(12)   NOT NULL UNIQUE,
    vin               CHAR(17)      NOT NULL UNIQUE,
    manufacture_year  SMALLINT      NOT NULL CHECK (manufacture_year BETWEEN 2015 AND 2027),
    color             VARCHAR(30)   NOT NULL,
    mileage_km        INT           NOT NULL CHECK (mileage_km >= 0),
    purchase_date     DATE          NOT NULL,
    purchase_price    NUMERIC(12,2) NOT NULL CHECK (purchase_price > 0),
    status            VARCHAR(20)   NOT NULL DEFAULT 'Available'
                      CHECK (status IN ('Available', 'Rented', 'Maintenance', 'Repair', 'Retired'))
);

CREATE TABLE customers (
    customer_id     SERIAL PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    iin             CHAR(12)     NOT NULL UNIQUE CHECK (iin ~ '^[0-9]{12}$'),
    email           VARCHAR(120) NOT NULL UNIQUE,
    phone           VARCHAR(20)  NOT NULL UNIQUE,
    birth_date      DATE         NOT NULL,
    license_number  VARCHAR(12)  NOT NULL UNIQUE,
    license_issued  DATE         NOT NULL,
    city            VARCHAR(60)  NOT NULL,
    registered_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (license_issued >= birth_date + INTERVAL '18 years')
);

CREATE TABLE rentals (
    rental_id         SERIAL PRIMARY KEY,
    customer_id       INT         NOT NULL REFERENCES customers(customer_id),
    car_id            INT         NOT NULL REFERENCES cars(car_id),
    employee_id       INT         NOT NULL REFERENCES employees(employee_id),
    pickup_branch_id  INT         NOT NULL REFERENCES branches(branch_id),
    return_branch_id  INT         NOT NULL REFERENCES branches(branch_id),
    booked_at         TIMESTAMP   NOT NULL,
    start_at          TIMESTAMP   NOT NULL,
    planned_end_at    TIMESTAMP   NOT NULL,
    actual_end_at     TIMESTAMP,
    start_mileage     INT         NOT NULL CHECK (start_mileage >= 0),
    end_mileage       INT,
    status            VARCHAR(20) NOT NULL DEFAULT 'Booked'
                      CHECK (status IN ('Booked', 'Active', 'Completed', 'Cancelled')),
    CHECK (booked_at <= start_at),
    CHECK (planned_end_at > start_at),
    CHECK (actual_end_at IS NULL OR actual_end_at > start_at),
    CHECK (end_mileage IS NULL OR end_mileage >= start_mileage),
    CHECK (status <> 'Completed' OR (actual_end_at IS NOT NULL AND end_mileage IS NOT NULL))
);

CREATE TABLE rental_details (
    detail_id     SERIAL PRIMARY KEY,
    rental_id     INT           NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
    item_type     VARCHAR(30)   NOT NULL CHECK (item_type IN ('Base Rent', 'Child Seat', 'GPS', 'Additional Driver',
                                                              'Delivery', 'Fuel Refill', 'Cleaning', 'Extra Mileage')),
    quantity      INT           NOT NULL CHECK (quantity > 0),
    unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    UNIQUE (rental_id, item_type)
);

CREATE TABLE insurance (
    insurance_id   SERIAL PRIMARY KEY,
    rental_id      INT           NOT NULL UNIQUE REFERENCES rentals(rental_id) ON DELETE CASCADE,
    policy_number  VARCHAR(20)   NOT NULL UNIQUE,
    provider       VARCHAR(80)   NOT NULL,
    coverage_type  VARCHAR(20)   NOT NULL CHECK (coverage_type IN ('Basic', 'Standard', 'Full')),
    premium        NUMERIC(10,2) NOT NULL CHECK (premium >= 0),
    deductible     NUMERIC(10,2) NOT NULL CHECK (deductible >= 0),
    valid_from     TIMESTAMP     NOT NULL,
    valid_to       TIMESTAMP     NOT NULL,
    CHECK (valid_to > valid_from)
);

CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    rental_id       INT           NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
    payment_type    VARCHAR(20)   NOT NULL CHECK (payment_type IN ('Rent', 'Fine', 'Damage')),
    amount          NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    payment_method  VARCHAR(20)   NOT NULL CHECK (payment_method IN ('Card', 'Kaspi', 'Cash', 'Bank Transfer')),
    status          VARCHAR(20)   NOT NULL DEFAULT 'Paid' CHECK (status IN ('Paid', 'Refunded')),
    paid_at         TIMESTAMP     NOT NULL
);

CREATE TABLE maintenance (
    maintenance_id   SERIAL PRIMARY KEY,
    car_id           INT           NOT NULL REFERENCES cars(car_id) ON DELETE CASCADE,
    employee_id      INT           NOT NULL REFERENCES employees(employee_id),
    service_date     DATE          NOT NULL,
    service_type     VARCHAR(30)   NOT NULL CHECK (service_type IN ('Scheduled Service', 'Oil Change', 'Tire Change',
                                                                    'Brake Service', 'Battery Replacement', 'Diagnostics')),
    mileage_km       INT           NOT NULL CHECK (mileage_km >= 0),
    cost             NUMERIC(10,2) NOT NULL CHECK (cost >= 0),
    next_service_km  INT,
    notes            TEXT,
    CHECK (next_service_km IS NULL OR next_service_km > mileage_km)
);

CREATE TABLE repairs (
    repair_id     SERIAL PRIMARY KEY,
    car_id        INT           NOT NULL REFERENCES cars(car_id) ON DELETE CASCADE,
    rental_id     INT           REFERENCES rentals(rental_id) ON DELETE SET NULL,
    inspected_by  INT           NOT NULL REFERENCES employees(employee_id),
    reported_at   TIMESTAMP     NOT NULL,
    damage_type   VARCHAR(20)   NOT NULL CHECK (damage_type IN ('Scratch', 'Dent', 'Bumper', 'Windshield', 'Tire',
                                                                'Interior', 'Mechanical', 'Electrical', 'Accident')),
    severity      VARCHAR(20)   NOT NULL CHECK (severity IN ('Minor', 'Moderate', 'Major')),
    repair_cost   NUMERIC(12,2) NOT NULL CHECK (repair_cost >= 0),
    paid_by       VARCHAR(20)   NOT NULL CHECK (paid_by IN ('Customer', 'Insurance', 'Company')),
    status        VARCHAR(20)   NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending', 'In Progress', 'Completed')),
    completed_at  TIMESTAMP,
    description   TEXT,
    CHECK (completed_at IS NULL OR completed_at >= reported_at),
    CHECK (status <> 'Completed' OR completed_at IS NOT NULL)
);

CREATE TABLE fines (
    fine_id      SERIAL PRIMARY KEY,
    rental_id    INT           NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
    fine_type    VARCHAR(20)   NOT NULL CHECK (fine_type IN ('Speeding', 'Parking', 'Red Light', 'Late Return', 'Smoking', 'Toll Road')),
    issued_at    TIMESTAMP     NOT NULL,
    amount       NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    is_paid      BOOLEAN       NOT NULL DEFAULT FALSE,
    paid_at      TIMESTAMP,
    description  TEXT,
    CHECK ((is_paid AND paid_at IS NOT NULL) OR (NOT is_paid AND paid_at IS NULL))
);

CREATE INDEX idx_employees_branch   ON employees (branch_id);
CREATE INDEX idx_models_brand       ON car_models (brand_id);
CREATE INDEX idx_models_category    ON car_models (category_id);
CREATE INDEX idx_cars_model         ON cars (model_id);
CREATE INDEX idx_rentals_customer   ON rentals (customer_id);
CREATE INDEX idx_rentals_car        ON rentals (car_id);
CREATE INDEX idx_rentals_start      ON rentals (start_at);
CREATE INDEX idx_details_rental     ON rental_details (rental_id);
CREATE INDEX idx_payments_rental    ON payments (rental_id);
CREATE INDEX idx_maintenance_car    ON maintenance (car_id);
CREATE INDEX idx_repairs_car        ON repairs (car_id);
CREATE INDEX idx_fines_rental       ON fines (rental_id);
