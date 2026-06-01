-- =============================================
-- Database: pharmacy_system
-- Pharmacy Management System
-- Complete Database Schema
-- =============================================

-- Drop database if exists (BE CAREFUL - this deletes existing database)
-- DROP DATABASE IF EXISTS pharmacy_system;

-- Create database
CREATE DATABASE IF NOT EXISTS pharmacy_system;
USE pharmacy_system;

-- =============================================
-- 1. USERS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    role ENUM('admin', 'pharmacist', 'cashier') DEFAULT 'cashier',
    is_active BOOLEAN DEFAULT TRUE,
    last_login DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 2. MEDICINES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS medicines (
    id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_code VARCHAR(50) UNIQUE NOT NULL,
    barcode VARCHAR(100) UNIQUE,
    name VARCHAR(200) NOT NULL,
    generic_name VARCHAR(200),
    category VARCHAR(100),
    sub_category VARCHAR(100),
    manufacturer VARCHAR(200),
    batch_number VARCHAR(50),
    expiry_date DATE NOT NULL,
    quantity INT DEFAULT 0,
    reorder_level INT DEFAULT 10,
    unit_price DECIMAL(10,2) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL,
    prescription_required BOOLEAN DEFAULT FALSE,
    requires_refrigeration BOOLEAN DEFAULT FALSE,
    storage_instructions TEXT,
    description TEXT,
    status ENUM('active', 'discontinued', 'out_of_stock') DEFAULT 'active',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_code (medicine_code),
    INDEX idx_barcode (barcode),
    INDEX idx_name (name),
    INDEX idx_category (category),
    INDEX idx_expiry (expiry_date),
    INDEX idx_status (status),
    INDEX idx_stock (quantity, reorder_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 3. SUPPLIERS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS suppliers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    alternate_phone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(200),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'Rwanda',
    tax_number VARCHAR(100),
    payment_terms VARCHAR(100),
    credit_limit DECIMAL(10,2) DEFAULT 0,
    opening_balance DECIMAL(10,2) DEFAULT 0,
    notes TEXT,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_code (supplier_code),
    INDEX idx_name (name),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 4. PURCHASES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS purchases (
    id INT PRIMARY KEY AUTO_INCREMENT,
    purchase_invoice VARCHAR(50) UNIQUE NOT NULL,
    supplier_id INT,
    user_id INT,
    purchase_date DATE NOT NULL,
    invoice_date DATE,
    subtotal DECIMAL(10,2) DEFAULT 0,
    discount_type ENUM('percentage', 'fixed') DEFAULT 'fixed',
    discount_value DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_rate DECIMAL(5,2) DEFAULT 0,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    shipping_cost DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) DEFAULT 0,
    payment_status ENUM('paid', 'partial', 'pending') DEFAULT 'pending',
    payment_method VARCHAR(50),
    status ENUM('pending', 'completed', 'cancelled') DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_invoice (purchase_invoice),
    INDEX idx_date (purchase_date),
    INDEX idx_status (status),
    INDEX idx_supplier (supplier_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 5. PURCHASE ITEMS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS purchase_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    purchase_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    purchase_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    expiry_date DATE,
    batch_number VARCHAR(50),
    discount_amount DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
    INDEX idx_purchase (purchase_id),
    INDEX idx_medicine (medicine_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 6. SALES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS sales (
    id INT PRIMARY KEY AUTO_INCREMENT,
    invoice_number VARCHAR(50) UNIQUE NOT NULL,
    user_id INT,
    customer_id INT,
    customer_name VARCHAR(200),
    customer_phone VARCHAR(20),
    customer_email VARCHAR(100),
    customer_address TEXT,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    discount_type ENUM('percentage', 'fixed') DEFAULT 'fixed',
    discount_value DECIMAL(10,2) DEFAULT 0,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    tax_rate DECIMAL(5,2) DEFAULT 0,
    tax_amount DECIMAL(10,2) DEFAULT 0,
    shipping_cost DECIMAL(10,2) DEFAULT 0,
    total_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    amount_paid DECIMAL(10,2) DEFAULT 0,
    change_amount DECIMAL(10,2) DEFAULT 0,
    payment_method ENUM('cash', 'card', 'insurance', 'mobile_money', 'bank_transfer') NOT NULL,
    payment_status ENUM('paid', 'pending', 'partial', 'refunded') DEFAULT 'paid',
    prescription_id INT,
    insurance_id INT,
    insurance_claim_amount DECIMAL(10,2) DEFAULT 0,
    notes TEXT,
    sale_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_invoice (invoice_number),
    INDEX idx_sale_date (sale_date),
    INDEX idx_customer (customer_name, customer_phone),
    INDEX idx_payment (payment_method, payment_status),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 7. SALE ITEMS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS sale_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    sale_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    total_price DECIMAL(10,2) NOT NULL,
    batch_number VARCHAR(50),
    expiry_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
    INDEX idx_sale (sale_id),
    INDEX idx_medicine (medicine_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 8. PRESCRIPTIONS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS prescriptions (
    id INT PRIMARY KEY AUTO_INCREMENT,
    prescription_number VARCHAR(50) UNIQUE NOT NULL,
    patient_name VARCHAR(200) NOT NULL,
    patient_age INT,
    patient_gender ENUM('M', 'F', 'Other'),
    patient_phone VARCHAR(20),
    patient_address TEXT,
    doctor_name VARCHAR(200),
    doctor_license VARCHAR(100),
    doctor_phone VARCHAR(20),
    prescription_date DATE NOT NULL,
    expiry_date DATE,
    sale_id INT,
    image_path VARCHAR(500),
    image_name VARCHAR(200),
    notes TEXT,
    diagnosis TEXT,
    status ENUM('pending', 'dispensed', 'expired', 'cancelled', 'partial') DEFAULT 'pending',
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE SET NULL,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_number (prescription_number),
    INDEX idx_patient (patient_name),
    INDEX idx_doctor (doctor_name),
    INDEX idx_status (status),
    INDEX idx_date (prescription_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 9. PRESCRIPTION ITEMS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS prescription_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    prescription_id INT NOT NULL,
    medicine_id INT NOT NULL,
    dosage VARCHAR(100),
    frequency VARCHAR(100),
    duration VARCHAR(100),
    quantity INT NOT NULL,
    instructions TEXT,
    dispensed_quantity INT DEFAULT 0,
    status ENUM('pending', 'dispensed', 'cancelled') DEFAULT 'pending',
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
    INDEX idx_prescription (prescription_id),
    INDEX idx_medicine (medicine_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 10. STOCK MOVEMENTS TABLE (AUDIT LOG)
-- =============================================
CREATE TABLE IF NOT EXISTS stock_movements (
    id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT NOT NULL,
    quantity_change INT NOT NULL,
    previous_quantity INT NOT NULL,
    new_quantity INT NOT NULL,
    movement_type ENUM('purchase', 'sale', 'return', 'adjustment', 'expired', 'damaged', 'transfer') NOT NULL,
    reference_id INT,
    reference_type VARCHAR(50),
    unit_cost DECIMAL(10,2),
    notes TEXT,
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_medicine (medicine_id),
    INDEX idx_type (movement_type),
    INDEX idx_date (created_at),
    INDEX idx_reference (reference_type, reference_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 11. CUSTOMERS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS customers (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    phone VARCHAR(20),
    alternate_phone VARCHAR(20),
    email VARCHAR(100),
    address TEXT,
    city VARCHAR(100),
    date_of_birth DATE,
    gender ENUM('M', 'F', 'Other'),
    loyalty_points INT DEFAULT 0,
    total_purchases DECIMAL(10,2) DEFAULT 0,
    last_purchase_date DATE,
    notes TEXT,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_code (customer_code),
    INDEX idx_name (name),
    INDEX idx_phone (phone),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 12. INSURANCE COMPANIES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS insurance_companies (
    id INT PRIMARY KEY AUTO_INCREMENT,
    company_code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(200) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100),
    address TEXT,
    discount_percentage DECIMAL(5,2) DEFAULT 0,
    coverage_percentage DECIMAL(5,2) DEFAULT 100,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_code (company_code),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 13. EXPENSES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS expenses (
    id INT PRIMARY KEY AUTO_INCREMENT,
    expense_number VARCHAR(50) UNIQUE NOT NULL,
    category VARCHAR(100) NOT NULL,
    description TEXT,
    amount DECIMAL(10,2) NOT NULL,
    expense_date DATE NOT NULL,
    payment_method VARCHAR(50),
    receipt_image VARCHAR(500),
    user_id INT,
    status ENUM('approved', 'pending', 'rejected') DEFAULT 'approved',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_category (category),
    INDEX idx_date (expense_date),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 14. RETURNS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS returns (
    id INT PRIMARY KEY AUTO_INCREMENT,
    return_number VARCHAR(50) UNIQUE NOT NULL,
    sale_id INT,
    purchase_id INT,
    return_type ENUM('customer', 'supplier') NOT NULL,
    return_date DATE NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    reason TEXT,
    status ENUM('pending', 'approved', 'completed', 'rejected') DEFAULT 'pending',
    user_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE SET NULL,
    FOREIGN KEY (purchase_id) REFERENCES purchases(id) ON DELETE SET NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_number (return_number),
    INDEX idx_date (return_date),
    INDEX idx_type (return_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 15. RETURN ITEMS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS return_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    return_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    total_price DECIMAL(10,2) NOT NULL,
    reason TEXT,
    FOREIGN KEY (return_id) REFERENCES returns(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id) ON DELETE CASCADE,
    INDEX idx_return (return_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 16. CATEGORIES TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    category_code VARCHAR(50) UNIQUE,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    parent_id INT,
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_name (name),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- 17. COMPANY SETTINGS TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS company_settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    company_name VARCHAR(200) NOT NULL,
    company_logo VARCHAR(500),
    phone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(200),
    address TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100),
    tax_number VARCHAR(100),
    registration_number VARCHAR(100),
    currency_symbol VARCHAR(10) DEFAULT '$',
    currency_code VARCHAR(3) DEFAULT 'USD',
    receipt_footer TEXT,
    invoice_prefix VARCHAR(20) DEFAULT 'INV',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================
-- STORED PROCEDURES
-- =============================================

-- Procedure to update medicine stock
DELIMITER //
CREATE PROCEDURE UpdateMedicineStock(
    IN p_medicine_id INT,
    IN p_quantity_change INT,
    IN p_movement_type VARCHAR(20),
    IN p_reference_id INT,
    IN p_reference_type VARCHAR(50),
    IN p_user_id INT
)
BEGIN
    DECLARE v_previous_quantity INT;
    DECLARE v_new_quantity INT;
    
    -- Get current quantity
    SELECT quantity INTO v_previous_quantity 
    FROM medicines WHERE id = p_medicine_id;
    
    -- Calculate new quantity
    SET v_new_quantity = v_previous_quantity + p_quantity_change;
    
    -- Update medicine stock
    UPDATE medicines 
    SET quantity = v_new_quantity 
    WHERE id = p_medicine_id;
    
    -- Log stock movement
    INSERT INTO stock_movements (
        medicine_id, quantity_change, previous_quantity, new_quantity,
        movement_type, reference_id, reference_type, user_id
    ) VALUES (
        p_medicine_id, p_quantity_change, v_previous_quantity, v_new_quantity,
        p_movement_type, p_reference_id, p_reference_type, p_user_id
    );
END//
DELIMITER ;

-- Procedure to generate invoice number
DELIMITER //
CREATE PROCEDURE GenerateInvoiceNumber(
    OUT p_invoice_number VARCHAR(50)
)
BEGIN
    DECLARE v_count INT;
    DECLARE v_date VARCHAR(20);
    
    SET v_date = DATE_FORMAT(NOW(), '%Y%m%d');
    
    SELECT COUNT(*) + 1 INTO v_count 
    FROM sales 
    WHERE DATE(sale_date) = CURDATE();
    
    SET p_invoice_number = CONCAT('INV-', v_date, '-', LPAD(v_count, 4, '0'));
END//
DELIMITER ;

-- Procedure to get low stock alerts
DELIMITER //
CREATE PROCEDURE GetLowStockAlerts()
BEGIN
    SELECT 
        id, medicine_code, name, quantity, reorder_level,
        CASE 
            WHEN quantity = 0 THEN 'Out of Stock'
            WHEN quantity <= reorder_level/2 THEN 'Critical'
            ELSE 'Low Stock'
        END AS alert_level
    FROM medicines
    WHERE quantity <= reorder_level AND status = 'active'
    ORDER BY quantity ASC;
END//
DELIMITER ;

-- Procedure to get expiring medicines
DELIMITER //
CREATE PROCEDURE GetExpiringMedicines(
    IN p_days INT
)
BEGIN
    SELECT 
        id, medicine_code, name, batch_number, expiry_date, quantity,
        DATEDIFF(expiry_date, CURDATE()) AS days_until_expiry,
        CASE 
            WHEN DATEDIFF(expiry_date, CURDATE()) <= 30 THEN 'Critical'
            WHEN DATEDIFF(expiry_date, CURDATE()) <= 90 THEN 'Warning'
            ELSE 'Normal'
        END AS expiry_status
    FROM medicines
    WHERE expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL p_days DAY)
    AND status = 'active'
    ORDER BY expiry_date ASC;
END//
DELIMITER ;

-- Procedure to calculate daily sales summary
DELIMITER //
CREATE PROCEDURE GetDailySalesSummary(
    IN p_date DATE
)
BEGIN
    SELECT 
        COUNT(*) AS total_transactions,
        COUNT(DISTINCT user_id) AS active_cashiers,
        SUM(total_amount) AS total_revenue,
        SUM(discount_amount) AS total_discounts,
        AVG(total_amount) AS average_transaction,
        SUM(CASE WHEN payment_method = 'cash' THEN total_amount ELSE 0 END) AS cash_sales,
        SUM(CASE WHEN payment_method = 'card' THEN total_amount ELSE 0 END) AS card_sales,
        SUM(CASE WHEN payment_method = 'mobile_money' THEN total_amount ELSE 0 END) AS mobile_sales,
        SUM(CASE WHEN payment_method = 'insurance' THEN total_amount ELSE 0 END) AS insurance_sales
    FROM sales
    WHERE DATE(sale_date) = p_date
    AND payment_status = 'paid';
END//
DELIMITER ;

-- =============================================
-- TRIGGERS
-- =============================================

-- Trigger to update customer total purchases
DELIMITER //
CREATE TRIGGER update_customer_purchases
AFTER INSERT ON sales
FOR EACH ROW
BEGIN
    IF NEW.customer_id IS NOT NULL THEN
        UPDATE customers 
        SET 
            total_purchases = total_purchases + NEW.total_amount,
            last_purchase_date = NEW.sale_date,
            loyalty_points = loyalty_points + FLOOR(NEW.total_amount / 10)
        WHERE id = NEW.customer_id;
    END IF;
END//
DELIMITER ;

-- Trigger to check stock before sale
DELIMITER //
CREATE TRIGGER check_stock_before_sale
BEFORE INSERT ON sale_items
FOR EACH ROW
BEGIN
    DECLARE v_available_quantity INT;
    
    SELECT quantity INTO v_available_quantity 
    FROM medicines WHERE id = NEW.medicine_id;
    
    IF v_available_quantity < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Insufficient stock for this medicine';
    END IF;
END//
DELIMITER ;

-- Trigger to auto-update medicine status based on stock
DELIMITER //
CREATE TRIGGER update_medicine_status
AFTER UPDATE ON medicines
FOR EACH ROW
BEGIN
    IF NEW.quantity = 0 AND OLD.status = 'active' THEN
        UPDATE medicines SET status = 'out_of_stock' WHERE id = NEW.id;
    ELSEIF NEW.quantity > 0 AND OLD.status = 'out_of_stock' THEN
        UPDATE medicines SET status = 'active' WHERE id = NEW.id;
    END IF;
END//
DELIMITER ;

-- =============================================
-- INDEXES FOR PERFORMANCE
-- =============================================

CREATE INDEX idx_sales_date_status ON sales(sale_date, payment_status);
CREATE INDEX idx_sales_customer_date ON sales(customer_id, sale_date);
CREATE INDEX idx_sale_items_sale_medicine ON sale_items(sale_id, medicine_id);
CREATE INDEX idx_purchases_supplier_date ON purchases(supplier_id, purchase_date);
CREATE INDEX idx_medicines_name_category ON medicines(name, category);
CREATE INDEX idx_stock_movements_medicine_date ON stock_movements(medicine_id, created_at);

-- =============================================
-- INSERT SAMPLE DATA
-- =============================================

-- Insert company settings
INSERT INTO company_settings (
    company_name, phone, email, address, city, country, 
    tax_number, currency_symbol, currency_code, invoice_prefix
) VALUES (
    'PharmacySystem2026', '+250 788 123 456', 'info@pharmacysystem2026.com',
    'KG 123 St, Kigali', 'Kigali', 'Rwanda', '1000123456',
    'RWF', 'RWF', 'INV'
);

-- Insert categories
INSERT INTO categories (category_code, name, description) VALUES
('CAT001', 'Pain Relief', 'Medicines for pain relief and inflammation'),
('CAT002', 'Antibiotics', 'Antibacterial medications'),
('CAT003', 'Vitamins', 'Vitamin and mineral supplements'),
('CAT004', 'Cold & Flu', 'Medicines for cold and flu symptoms'),
('CAT005', 'First Aid', 'First aid supplies and equipment'),
('CAT006', 'Chronic Care', 'Medications for chronic conditions');

-- Insert sample medicines
INSERT INTO medicines (
    medicine_code, name, generic_name, category, manufacturer, 
    batch_number, expiry_date, quantity, reorder_level, 
    unit_price, selling_price, prescription_required, status
) VALUES
('MED001', 'Paracetamol 500mg', 'Acetaminophen', 'Pain Relief', 'ABC Pharma', 
 'BATCH001', DATE_ADD(CURDATE(), INTERVAL 2 YEAR), 500, 50, 500, 800, FALSE, 'active'),
('MED002', 'Ibuprofen 400mg', 'Ibuprofen', 'Pain Relief', 'XYZ Labs', 
 'BATCH002', DATE_ADD(CURDATE(), INTERVAL 18 MONTH), 300, 30, 800, 1200, FALSE, 'active'),
('MED003', 'Amoxicillin 500mg', 'Amoxicillin', 'Antibiotics', 'MediCure', 
 'BATCH003', DATE_ADD(CURDATE(), INTERVAL 1 YEAR), 200, 20, 1500, 2500, TRUE, 'active'),
('MED004', 'Vitamin C 1000mg', 'Ascorbic Acid', 'Vitamins', 'HealthPlus', 
 'BATCH004', DATE_ADD(CURDATE(), INTERVAL 3 YEAR), 400, 40, 1000, 1800, FALSE, 'active'),
('MED005', 'Multivitamin', 'Multivitamin Complex', 'Vitamins', 'Wellness Ltd', 
 'BATCH005', DATE_ADD(CURDATE(), INTERVAL 2 YEAR), 250, 25, 2000, 3500, FALSE, 'active'),
('MED006', 'Omeprazole 20mg', 'Omeprazole', 'Gastric', 'GastroCare', 
 'BATCH006', DATE_ADD(CURDATE(), INTERVAL 2 YEAR), 150, 15, 1200, 2000, FALSE, 'active'),
('MED007', 'Cetirizine 10mg', 'Cetirizine', 'Allergy', 'AllerFree', 
 'BATCH007', DATE_ADD(CURDATE(), INTERVAL 20 MONTH), 300, 30, 600, 1000, FALSE, 'active'),
('MED008', 'Metformin 500mg', 'Metformin', 'Diabetes', 'DiabeCare', 
 'BATCH008', DATE_ADD(CURDATE(), INTERVAL 18 MONTH), 180, 20, 900, 1500, TRUE, 'active');

-- Insert sample suppliers
INSERT INTO suppliers (
    supplier_code, name, contact_person, phone, email, address, status
) VALUES
('SUP001', 'ABC Pharma Ltd', 'John Doe', '+250788111222', 'john@abcpharma.com', 'Kigali, Rwanda', 'active'),
('SUP002', 'XYZ Laboratories', 'Jane Smith', '+250788333444', 'jane@xyzlabs.com', 'Kigali, Rwanda', 'active'),
('SUP003', 'MediCure International', 'Bob Johnson', '+250788555666', 'bob@medicure.com', 'Kigali, Rwanda', 'active');

-- Insert sample customers
INSERT INTO customers (
    customer_code, name, phone, email, address, loyalty_points
) VALUES
('CUST001', 'Alice Mukamana', '+250788777888', 'alice@gmail.com', 'Kigali, Rwanda', 150),
('CUST002', 'Bob Hakizimana', '+250788999000', 'bob@gmail.com', 'Kigali, Rwanda', 75),
('CUST003', 'Claire Uwase', '+250788111222', 'claire@gmail.com', 'Kigali, Rwanda', 200);

-- Insert insurance companies
INSERT INTO insurance_companies (
    company_code, name, contact_person, phone, email, discount_percentage
) VALUES
('INS001', 'Rwanda Social Security Board', 'RSSB Contact', '+250788123456', 'rssb@rssb.rw', 10),
('INS002', 'Prime Insurance', 'John Kalisa', '+250788789012', 'info@prime.rw', 15);

-- =============================================
-- VIEWS FOR REPORTS
-- =============================================

-- View for daily sales report
CREATE OR REPLACE VIEW daily_sales_report AS
SELECT 
    DATE(sale_date) as sale_date,
    COUNT(*) as total_transactions,
    SUM(total_amount) as total_revenue,
    SUM(discount_amount) as total_discounts,
    AVG(total_amount) as average_transaction,
    SUM(CASE WHEN payment_method = 'cash' THEN total_amount ELSE 0 END) as cash_sales,
    SUM(CASE WHEN payment_method = 'card' THEN total_amount ELSE 0 END) as card_sales
FROM sales
WHERE payment_status = 'paid'
GROUP BY DATE(sale_date)
ORDER BY sale_date DESC;

-- View for top selling medicines
CREATE OR REPLACE VIEW top_selling_medicines AS
SELECT 
    m.id,
    m.medicine_code,
    m.name,
    m.category,
    SUM(si.quantity) as total_quantity_sold,
    SUM(si.total_price) as total_revenue,
    COUNT(DISTINCT s.id) as number_of_transactions
FROM medicines m
JOIN sale_items si ON m.id = si.medicine_id
JOIN sales s ON si.sale_id = s.id
WHERE s.payment_status = 'paid'
GROUP BY m.id, m.medicine_code, m.name, m.category
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- View for inventory status
CREATE OR REPLACE VIEW inventory_status AS
SELECT 
    id,
    medicine_code,
    name,
    category,
    quantity,
    reorder_level,
    expiry_date,
    CASE 
        WHEN quantity = 0 THEN 'Out of Stock'
        WHEN quantity <= reorder_level THEN 'Low Stock'
        WHEN expiry_date <= DATE_ADD(CURDATE(), INTERVAL 90 DAY) THEN 'Expiring Soon'
        ELSE 'Good'
    END as status,
    DATEDIFF(expiry_date, CURDATE()) as days_until_expiry
FROM medicines
WHERE status = 'active';

-- =============================================
-- FINAL NOTES
-- =============================================
SELECT 'Database setup completed successfully!' as status;
SELECT COUNT(*) as total_tables FROM information_schema.tables WHERE table_schema = 'pharmacy_system';

-- =============================================
-- HOW TO CREATE ADMIN USER (Run separately in Node.js)
-- =============================================
-- Note: Password should be hashed using bcrypt in Node.js
-- Example admin user SQL (password will be 'Admin@123' after hashing):
-- INSERT INTO users (username, email, password_hash, full_name, role, is_active)
-- VALUES ('admin', 'admin@pharmacy.com', '$2a$10$NQQhtsboO2huFVRhFnACIOYOzGaAi1KFrIXo23wFxxNyhlA9y3uz2', 'System Administrator', 'admin', TRUE);