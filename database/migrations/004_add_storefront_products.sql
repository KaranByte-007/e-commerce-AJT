INSERT INTO products(category_id,name,description,price,stock,image_url,featured)
SELECT c.id, p.name, p.description, p.price, p.stock, p.image_url, p.featured
FROM (
    SELECT 'Kitchen' AS category, 'Insulated Steel Water Bottle' AS name,
           'A reusable insulated bottle designed to keep drinks close at hand throughout the day.' AS description,
           549.00 AS price, 26 AS stock,
           'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=900&q=85' AS image_url,
           FALSE AS featured
    UNION ALL SELECT 'Work Essentials','Adjustable Desk Lamp',
           'A clean-lined desk lamp with an adjustable head for focused reading and work.',
           1299.00,11,'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Work Essentials','Undated Weekly Planner',
           'An undated planner with space for priorities, notes and a flexible weekly plan.',
           399.00,35,'https://images.unsplash.com/photo-1517842645767-c639042777db?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Portable Bluetooth Speaker',
           'A compact wireless speaker for clear everyday listening at home or on the go.',
           1799.00,9,'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Accessories','Everyday Travel Backpack',
           'A practical carry-all backpack with a roomy main compartment and simple profile.',
           2199.00,14,'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Classic Frame Sunglasses',
           'Lightweight everyday sunglasses with a timeless frame and comfortable fit.',
           999.00,18,'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Home & Living','Terracotta Table Planter',
           'A simple planter to bring a little greenery to a shelf, desk or windowsill.',
           749.00,16,'https://images.unsplash.com/photo-1485955900006-10f4d324d411?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Home & Living','Soft Cotton Throw',
           'A soft, easy-layer throw for a sofa, reading chair or the end of a bed.',
           1599.00,10,'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace?auto=format&fit=crop&w=900&q=85',TRUE
    UNION ALL SELECT 'Kitchen','Glass Storage Jar Set',
           'A set of reusable glass jars that keeps pantry staples neat and easy to reach.',
           699.00,22,'https://images.unsplash.com/photo-1603199506016-b9a594b593c0?auto=format&fit=crop&w=900&q=85',FALSE
    UNION ALL SELECT 'Accessories','Leather Card Holder',
           'A slim everyday card holder that keeps essential cards together without bulk.',
           799.00,20,'https://images.unsplash.com/photo-1627123424574-724758594e93?auto=format&fit=crop&w=900&q=85',FALSE
) AS p
JOIN categories c ON c.name=p.category
WHERE NOT EXISTS (SELECT 1 FROM products existing WHERE existing.name=p.name);
