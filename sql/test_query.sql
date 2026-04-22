-- ============================================================
-- Gravity Books Data Warehouse — Test Queries
-- ============================================================


-- ============================================================
-- SECTION 1: SHIPPING METHOD (SOURCE TABLE)
-- ============================================================

-- [TEST 1.1] عرض أول 1000 صف من جدول الـ Source
SELECT TOP (1000)
    [method_id],
    [method_name],
    [cost]
FROM [gravity_books].[dbo].[shipping_method];


-- [TEST 1.2] عد كل الصفوف في جدول الـ Source
SELECT COUNT(*) AS TotalRows
FROM shipping_method;


-- [TEST 1.3] عرض كل بيانات جدول الـ Source
SELECT * FROM shipping_method;


-- ============================================================
-- SECTION 2: DimShippingMethod — فحص البيانات
-- ============================================================

-- [TEST 2.1] عرض كل بيانات الـ Dimension
SELECT * FROM DimShippingMethod;


-- [TEST 2.2] عد كل الصفوف في الـ Dimension (لو رجع 0 → الـ Package مش شغال)
SELECT COUNT(*) AS TotalRows
FROM [dbo].[DimShippingMethod];


-- [TEST 2.3] التحقق من وجود الـ Unknown Member (methodSK = -1)
-- لو مرجعش حاجة → Unknown Member مش موجود، ده ممكن يسبب مشاكل في الـ FK
SELECT * FROM [dbo].[DimShippingMethod]
WHERE methodSK = -1;


-- [TEST 2.4] التحقق من الـ IDENTITY على الجدول
-- لو رجع NULL → الـ IDENTITY مش متعرف صح
SELECT IDENT_CURRENT('DimShippingMethod') AS CurrentIdentity;


-- ============================================================
-- SECTION 3: DimShippingMethod — اختبار الـ SCD Type 2
-- ============================================================

-- [TEST 3.1] البحث عن record معين بالـ Business Key
SELECT * FROM DimShippingMethod
WHERE method_id_BK = 1000;


-- [TEST 3.2] عرض تاريخ التغييرات لـ record معين (SCD Type 2 History)
SELECT method_name, cost, is_current, start_date, end_date
FROM DimShippingMethod
WHERE method_id_BK = 1000
ORDER BY methodSK;


-- [TEST 3.3] التحقق من وجود records متكررة لنفس الـ Business Key
-- لو رجع results → في مشكلة في الـ SCD Logic
SELECT method_id_BK, COUNT(*) AS RecordCount
FROM DimShippingMethod
GROUP BY method_id_BK
HAVING COUNT(*) > 1;


-- ============================================================
-- SECTION 4: اختبار الـ INSERT اليدوي في الـ Dimension
-- ============================================================

-- [TEST 4.1] INSERT يدوي من الـ Source للـ Dimension (بيشيل الموجودين)
-- لو نجح → المشكلة في الـ SSIS مش في الجدول
-- لو رمى Error → في مشكلة في الـ Schema أو الـ Constraints
INSERT INTO DimShippingMethod (
    method_id_BK,
    method_name,
    cost,
    source_system_code,
    start_date,
    end_date,
    is_current
)
SELECT
    method_id,
    method_name,
    cost,
    'Gravity_Books',
    CAST(GETDATE() AS DATE),
    NULL,
    1
FROM [dbo].[shipping_method] AS src
WHERE NOT EXISTS (
    SELECT 1 FROM DimShippingMethod AS dest
    WHERE dest.method_id_BK = src.method_id
);


-- ============================================================
-- SECTION 5: اختبار الـ SCD Type 2 كامل (Insert + Update)
-- ============================================================

-- [STEP 5.1] إضافة record جديد في الـ Source للاختبار
INSERT INTO shipping_method (method_id, method_name, cost)
VALUES (9999, 'Test Method', 30);


-- [STEP 5.2] التحقق إن الـ SSIS حط الـ record الجديد في الـ Dimension
-- (شغّل الـ Package الأول قبل ما تعمل الـ SELECT ده)
SELECT * FROM DimShippingMethod
WHERE method_id_BK = 9999;


-- [STEP 5.3] تعديل بيانات الـ record في الـ Source (تغيير الـ cost)
UPDATE shipping_method
SET cost = 80
WHERE method_id = 9999;


-- [STEP 5.4] التحقق من الـ SCD Type 2 بعد التعديل
-- المفروض يبان صفين:
--   الأول: is_current = 0, end_date = تاريخ التعديل, cost = 30
--   الثاني: is_current = 1, end_date = NULL, cost = 80
-- (شغّل الـ Package تاني مرة قبل ما تعمل الـ SELECT ده)
SELECT methodSK, method_name, cost, is_current, start_date, end_date
FROM DimShippingMethod
WHERE method_id_BK = 9999
ORDER BY methodSK;


-- ============================================================
-- SECTION 6: إضافة بيانات تجريبية للـ Source (Bulk Insert)
-- ============================================================

-- [TEST 6.1] إدخال طريقة شحن واحدة للاختبار السريع
INSERT INTO shipping_method (method_id, method_name, cost)
VALUES (2000, 'testing', 25000);


-- [TEST 6.2] إدخال 94 طريقة شحن جديدة للاختبار الشامل
INSERT INTO shipping_method (method_id, method_name, cost)
VALUES
(7,  'Overnight', 18.75),
(8,  'Weekend Delivery', 12.00),
(9,  'Bulk Shipping', 9.99),
(10, 'Economy Plus', 6.25),
(11, 'Fast Track', 13.40),
(12, 'Global Express', 28.90),
(13, 'Local Pickup', 2.00),
(14, 'Door Delivery', 7.80),
(15, 'Super Saver', 4.50),
(16, 'Premium Express', 20.00),
(17, 'Ultra Fast', 25.30),
(18, 'Night Delivery', 16.60),
(19, 'Morning Delivery', 14.20),
(20, 'Smart Shipping', 10.10),
(21, 'Standard Plus', 6.90),
(22, 'Eco Shipping', 3.00),
(23, 'Heavy Cargo', 30.00),
(24, 'Light Cargo', 8.00),
(25, 'Fragile Handling', 17.50),
(26, 'Priority Plus', 9.50),
(27, 'Express Plus', 12.75),
(28, 'International Saver', 22.00),
(29, 'Weekend Express', 11.20),
(30, 'City Delivery', 5.00),
(31, 'Suburban Delivery', 6.50),
(32, 'Rural Delivery', 10.00),
(33, 'Warehouse Pickup', 1.50),
(34, 'Drone Delivery', 35.00),
(35, 'AI Smart Route', 8.80),
(36, 'Green Delivery', 4.40),
(37, 'Zero Waste Shipping', 7.70),
(38, 'Priority Cargo', 14.90),
(39, 'Express Cargo', 19.99),
(40, 'International Cargo', 27.50),
(41, 'Super Economy', 3.30),
(42, 'Fast Economy', 5.60),
(43, 'Ultra Economy', 2.90),
(44, 'Global Economy', 9.10),
(45, 'Secure Shipping', 13.00),
(46, 'Insurance Shipping', 18.00),
(47, 'Fragile Express', 21.00),
(48, 'Heavy Express', 26.00),
(49, 'Light Express', 11.00),
(50, 'Night Cargo', 15.50),
(51, 'Morning Cargo', 13.50),
(52, 'Weekend Cargo', 12.20),
(53, 'Same Day Plus', 16.00),
(54, 'Ultra Priority', 23.00),
(55, 'Hyper Express', 29.00),
(56, 'Standard Cargo', 7.00),
(57, 'Smart Cargo', 10.50),
(58, 'Eco Cargo', 4.80),
(59, 'Fast Track Plus', 14.00),
(60, 'Global Saver', 20.50),
(61, 'Door Step', 6.00),
(62, 'Warehouse Express', 17.00),
(63, 'Cold Chain', 25.00),
(64, 'Medical Delivery', 30.50),
(65, 'Pharma Shipping', 28.00),
(66, 'Food Delivery', 8.20),
(67, 'Grocery Delivery', 5.30),
(68, 'Retail Shipping', 9.70),
(69, 'E-Commerce Express', 12.30),
(70, 'Drop Shipping', 3.80),
(71, 'Bulk Express', 15.90),
(72, 'Bulk Economy', 6.10),
(73, 'Heavy Duty', 27.00),
(74, 'Light Duty', 4.90),
(75, 'Premium Cargo', 22.50),
(76, 'Express Saver', 11.30),
(77, 'Standard Saver', 5.20),
(78, 'Fast Saver', 7.40),
(79, 'Ultra Saver', 3.60),
(80, 'Global Priority', 24.00),
(81, 'Local Express', 6.80),
(82, 'Regional Shipping', 10.80),
(83, 'National Shipping', 13.80),
(84, 'International Priority', 26.50),
(85, 'Express Worldwide', 29.90),
(86, 'Super Global', 31.00),
(87, 'Economy Worldwide', 9.60),
(88, 'Saver Worldwide', 6.70),
(89, 'Fast Worldwide', 18.30),
(90, 'Premium Worldwide', 27.80),
(91, 'Smart Worldwide', 12.90),
(92, 'Eco Worldwide', 4.20),
(93, 'AI Express', 19.40),
(94, 'AI Economy', 5.10),
(95, 'AI Premium', 23.50),
(96, 'Next Day', 14.70),
(97, 'Next Hour', 40.00),
(98, 'Instant Delivery', 50.00),
(99, 'Drone Express', 33.00),
(100,'Ultimate Shipping', 60.00);


-- ============================================================
-- SECTION 7: ALTER TABLE — تعديل نوع العمود
-- ============================================================

-- [TEST 7.1] تغيير نوع source_system_code في DimShippingMethod
ALTER TABLE DimShippingMethod
ALTER COLUMN source_system_code VARCHAR(50);

-- [TEST 7.2] تغييره لـ NVARCHAR لو احتجت Unicode
ALTER TABLE DimShippingMethod
ALTER COLUMN source_system_code NVARCHAR(50);

-- [TEST 7.3] نفس الشيء في FactOrder
ALTER TABLE FactOrder
ALTER COLUMN source_system_code VARCHAR(50);

ALTER TABLE FactOrder
ALTER COLUMN source_system_code NVARCHAR(50);


-- ============================================================
-- SECTION 8: FactOrder — فحص البيانات
-- ============================================================

-- [TEST 8.1] عرض أول 20 صف من الـ FactOrder
SELECT TOP 20 * FROM FactOrder;


-- [TEST 8.2] التحقق من وجود NULL في أي FK (لو رجع rows → في مشكلة في الـ Lookup)
SELECT *
FROM FactOrder
WHERE bookSK IS NULL
   OR customerSK IS NULL
   OR shippingMethodSK IS NULL
   OR DateSK IS NULL;


-- [TEST 8.3] التحقق من الـ customerSK بيرجع صح من الـ DimCustomer
SELECT f.customerSK, d.customer_id_BK
FROM FactOrder f
LEFT JOIN DimCustomer d ON f.customerSK = d.customerSK;


-- [TEST 8.4] التحقق من الـ shippingMethodSK بيرجع صح من الـ DimShippingMethod
SELECT f.shippingMethodSK, d.method_id_BK
FROM FactOrder f
LEFT JOIN DimShippingMethod d ON f.shippingMethodSK = d.methodSK;


-- [TEST 8.5] عرض الـ DateSK والتاريخ (للتأكد إن التحويل لـ YYYYMMDD صح)
SELECT TOP 10 order_date, DateSK
FROM FactOrder;


-- [TEST 8.6] التحقق من عدم تكرار نفس الـ order line أكتر من مرة
-- لو رجع results → في مشكلة في الـ Incremental Load
SELECT orderBK, lineBK, COUNT(*) AS DuplicateCount
FROM FactOrder
GROUP BY orderBK, lineBK
HAVING COUNT(*) > 1;


-- [TEST 8.7] عرض Schema الـ FactOrder (أسماء الأعمدة وأنواعها)
SELECT
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'FactOrder';


-- [TEST 8.8] حساب إجمالي المبيعات والشحن (Sanity Check على الأرقام)
SELECT
    SUM(books_price)   AS TotalBooksSales,
    SUM(shipping_cost) AS TotalShippingCost
FROM FactOrder;


-- ============================================================
-- SECTION 9: FactOrder — اختبار الربط الكامل مع كل الـ Dimensions
-- ============================================================

-- [TEST 9.1] Join خفيف مع DimDate و DimCustomer و DimShippingMethod
SELECT TOP 20
    f.orderBK,
    f.lineBK,
    dc.customerSK,
    ds.methodSK,
    dd.Date,
    dd.MonthName,
    dd.Year,
    f.books_price,
    f.shipping_cost,
    f.source_system_code,
    f.created_at
FROM FactOrder f
LEFT JOIN DimDate           dd ON f.DateSK           = dd.DateSK
LEFT JOIN DimCustomer       dc ON f.customerSK       = dc.customerSK
LEFT JOIN DimShippingMethod ds ON f.shippingMethodSK = ds.methodSK;


-- [TEST 9.2] Join كامل مع كل الـ Dimensions (الاختبار الشامل)
-- لو شغال صح → الـ Data Warehouse كامل ومترابط
SELECT TOP 20
    f.orderBK,
    f.lineBK,
    db.title          AS BookTitle,
    dc.first_name     AS CustomerFirstName,
    ds.method_name    AS ShippingMethod,
    dd.Date           AS OrderDate,
    dd.MonthName,
    dd.Year,
    f.books_price,
    f.shipping_cost,
    f.books_price + f.shipping_cost AS TotalAmount
FROM FactOrder f
JOIN DimBook           db ON f.bookSK           = db.book_id_SK
JOIN DimCustomer       dc ON f.customerSK       = dc.customerSK
JOIN DimShippingMethod ds ON f.shippingMethodSK = ds.methodSK
JOIN DimDate           dd ON f.DateSK           = dd.DateSK;


-- [TEST 9.3] عرض تفاصيل الأوردرات مع كل البيانات الوصفية (Business Report View)
SELECT TOP 20
    db.title          AS BookTitle,
    dc.first_name     AS CustomerName,
    ds.method_name    AS ShippingMethod,
    dd.Date           AS OrderDate,
    f.books_price,
    f.shipping_cost
FROM FactOrder f
JOIN DimBook           db ON f.bookSK           = db.book_id_SK
JOIN DimCustomer       dc ON f.customerSK       = dc.customerSK
JOIN DimShippingMethod ds ON f.shippingMethodSK = ds.methodSK
JOIN DimDate           dd ON f.DateSK           = dd.DateSK;


-- [TEST 9.4] عرض أول 20 صف من DimDate للتأكد إن التحميل صح
SELECT TOP 20 DateSK, Date
FROM DimDate;