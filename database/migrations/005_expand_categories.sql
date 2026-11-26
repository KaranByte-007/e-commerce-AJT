ALTER TABLE categories
    ADD COLUMN description VARCHAR(500) NOT NULL DEFAULT '' AFTER name,
    ADD COLUMN active BOOLEAN NOT NULL DEFAULT TRUE AFTER description;

UPDATE categories
SET description = CASE name
    WHEN 'Home & Living' THEN 'Thoughtful everyday pieces for a comfortable home.'
    WHEN 'Work Essentials' THEN 'Practical tools and accessories for focused work.'
    WHEN 'Accessories' THEN 'Finishing touches for daily use and personal style.'
    WHEN 'Kitchen' THEN 'Useful essentials for preparing and storing food.'
    ELSE description
END
WHERE description = '';

INSERT IGNORE INTO categories(name,description,active) VALUES
    ('Electronics','Reliable everyday electronics for work and home.',TRUE),
    ('Fashion','Versatile clothing and style essentials for everyday wear.',TRUE),
    ('Footwear','Comfortable footwear for daily routines and special plans.',TRUE),
    ('Bags & Backpacks','Everyday bags and backpacks for work, school and travel.',TRUE),
    ('Beauty & Personal Care','Personal care and beauty essentials for everyday routines.',TRUE),
    ('Sports & Fitness','Equipment and accessories to support active routines.',TRUE),
    ('Books & Stationery','Books, writing tools and stationery for learning and ideas.',TRUE),
    ('Home Decor','Decorative details to make a space feel personal.',TRUE),
    ('Kitchen & Dining','Cookware, serveware and dining pieces for shared meals.',TRUE),
    ('Travel Essentials','Useful travel accessories for easier journeys.',TRUE),
    ('Watches','Timepieces for everyday use and considered occasions.',TRUE),
    ('Toys & Games','Playful toys and games for fun at home and on the go.',TRUE),
    ('Mobile Accessories','Chargers, cases and useful add-ons for mobile devices.',TRUE),
    ('Computer Accessories','Helpful accessories for computers and workstations.',TRUE),
    ('Storage & Organization','Simple solutions for keeping everyday spaces organized.',TRUE);
