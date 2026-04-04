-- Categories
INSERT INTO categories (name, icon) VALUES
  ('Burgers',  'https://img.icons8.com/emoji/96/hamburger-emoji.png'),
  ('Pizza',    'https://img.icons8.com/emoji/96/pizza.png'),
  ('Biryani',  'https://img.icons8.com/emoji/96/pot-of-food.png'),
  ('Chinese',  'https://img.icons8.com/emoji/96/takeout-box.png'),
  ('Desserts', 'https://img.icons8.com/emoji/96/ice-cream.png'),
  ('Drinks',   'https://img.icons8.com/emoji/96/beverage.png')
ON CONFLICT DO NOTHING;

-- Restaurants
INSERT INTO restaurants (name, category_id, rating, image_url, lat, lng, is_open) VALUES
  ('Burger Barn',        1, 4.5, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400', 12.9716, 77.5946, true),
  ('Pizza Palace',       2, 4.3, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400', 12.9750, 77.5990, true),
  ('Biryani House',      3, 4.7, 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=400', 12.9680, 77.5900, true),
  ('Dragon Wok',         4, 4.2, 'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=400', 12.9800, 77.6000, true),
  ('Sweet Cravings',     5, 4.6, 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=400', 12.9700, 77.5860, true),
  ('The Burger Co.',     1, 4.4, 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=400', 12.9660, 77.5920, true),
  ('Spice Garden',       3, 4.8, 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=400', 12.9720, 77.6010, true),
  ('Cheese & Crust',     2, 4.1, 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400', 12.9740, 77.5870, true)
ON CONFLICT DO NOTHING;

-- Menu items for Burger Barn (id=1)
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, is_available) VALUES
  (1, 'Classic Burger',     'Beef patty with lettuce, tomato and cheese',         149.0, 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=300', true),
  (1, 'Double Smash',       'Double smashed beef patty with special sauce',        199.0, 'https://images.unsplash.com/photo-1553979459-d2229ba7433b?w=300', true),
  (1, 'Crispy Chicken',     'Crispy fried chicken burger with coleslaw',           169.0, 'https://images.unsplash.com/photo-1606755962773-d324e0a13086?w=300', true),
  (1, 'Veggie Delight',     'Grilled veggie patty with fresh veggies',             129.0, 'https://images.unsplash.com/photo-1520072959219-c595dc870360?w=300', true),
  (1, 'Loaded Fries',       'Crispy fries topped with cheese sauce and jalapeños', 99.0,  'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=300', true);

-- Menu items for Pizza Palace (id=2)
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, is_available) VALUES
  (2, 'Margherita',         'Classic tomato sauce with fresh mozzarella',          199.0, 'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=300', true),
  (2, 'Pepperoni Feast',    'Loaded with premium pepperoni slices',                249.0, 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=300', true),
  (2, 'BBQ Chicken',        'Smoky BBQ sauce with grilled chicken',                239.0, 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=300', true),
  (2, 'Paneer Tikka Pizza', 'Indian spiced paneer with capsicum and onion',        229.0, 'https://images.unsplash.com/photo-1571407970349-bc81e7e96d47?w=300', true);

-- Menu items for Biryani House (id=3)
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, is_available) VALUES
  (3, 'Chicken Biryani',    'Aromatic basmati rice with tender chicken',           219.0, 'https://images.unsplash.com/photo-1563379091339-03b21ab4a4f8?w=300', true),
  (3, 'Mutton Biryani',     'Slow-cooked mutton with saffron rice',                279.0, 'https://images.unsplash.com/photo-1589302168068-964664d93dc0?w=300', true),
  (3, 'Veg Biryani',        'Fresh vegetables with spiced basmati rice',           179.0, 'https://images.unsplash.com/photo-1596797038530-2c107229654b?w=300', true),
  (3, 'Raita',              'Fresh yogurt with cucumber and spices',                49.0, 'https://images.unsplash.com/photo-1567337710282-00832b415979?w=300', true);

-- Menu items for Dragon Wok (id=4)
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, is_available) VALUES
  (4, 'Fried Rice',         'Wok-tossed rice with veggies and egg',                149.0, 'https://images.unsplash.com/photo-1603133872878-684f208fb84b?w=300', true),
  (4, 'Chilli Chicken',     'Crispy chicken tossed in spicy chilli sauce',         189.0, 'https://images.unsplash.com/photo-1563245372-f21724e3856d?w=300', true),
  (4, 'Hakka Noodles',      'Stir-fried noodles with vegetables',                  159.0, 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=300', true),
  (4, 'Manchurian',         'Deep-fried balls in spicy Manchurian sauce',          169.0, 'https://images.unsplash.com/photo-1585325701956-60dd9c8553bc?w=300', true);

-- Menu items for Sweet Cravings (id=5)
INSERT INTO menu_items (restaurant_id, name, description, price, image_url, is_available) VALUES
  (5, 'Chocolate Lava Cake','Warm chocolate cake with molten center',              149.0, 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=300', true),
  (5, 'Mango Cheesecake',   'Creamy cheesecake with fresh mango topping',          159.0, 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?w=300', true),
  (5, 'Gulab Jamun',        'Soft milk dumplings soaked in rose syrup',             89.0, 'https://images.unsplash.com/photo-1601303516534-bf5b2c5a2b6a?w=300', true),
  (5, 'Ice Cream Sundae',   'Three scoops with hot fudge and whipped cream',       129.0, 'https://images.unsplash.com/photo-1551024506-0bccd828d307?w=300', true);
