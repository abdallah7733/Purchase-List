-- Buying guide (Beta): Hyper One receipt of 8 Dec 2026 (Sheikh Zayed, 15:05), checked line by line with Abdallah.
-- Merges the guide's own Sugar and Nuggets into the main-list items, counts Mastic by the box, adds Frozen fries and BBQ sauce. Safe to run again.

-- 1. Sugar and Nuggets: one item each (the main-list ones). Old receipt lines, counts and cart ticks move over.
update public.purchases_receipt_lines set item_key = 'sugar', status = 'OK', note = 'Counted under your main-list Sugar (you confirmed, 8 Dec 2026)' where item_key = 'beta-sugar';
update public.purchases_receipt_lines set item_key = 'nuggets', app_unit = 'bag', status = 'OK', note = 'Counted under your main-list Nuggets (you confirmed, 8 Dec 2026)' where item_key = 'beta-nuggets';
insert into public.purchases_beta_stock (item_key, qty, unit, counted_by, counted_at) select 'sugar', s.qty, s.unit, s.counted_by, s.counted_at from public.purchases_beta_stock s where s.item_key = 'beta-sugar' on conflict (item_key) do update set qty = excluded.qty, unit = excluded.unit, counted_by = excluded.counted_by, counted_at = excluded.counted_at where public.purchases_beta_stock.counted_at < excluded.counted_at;
insert into public.purchases_beta_ticks (item_key, month, ticked_by, ticked_at) select 'sugar', t.month, t.ticked_by, t.ticked_at from public.purchases_beta_ticks t where t.item_key = 'beta-sugar' on conflict (item_key) do nothing;
insert into public.purchases_usual (item_key, qty, unit, updated_by, updated_at) select 'sugar', x.qty, x.unit, x.updated_by, x.updated_at from public.purchases_usual x where x.item_key = 'beta-sugar' on conflict (item_key) do nothing;
insert into public.purchases_beta_stock (item_key, qty, unit, counted_by, counted_at) select 'nuggets', s.qty, case when s.unit = 'pack' then 'bag' else s.unit end, s.counted_by, s.counted_at from public.purchases_beta_stock s where s.item_key = 'beta-nuggets' on conflict (item_key) do update set qty = excluded.qty, unit = excluded.unit, counted_by = excluded.counted_by, counted_at = excluded.counted_at where public.purchases_beta_stock.counted_at < excluded.counted_at;
insert into public.purchases_beta_ticks (item_key, month, ticked_by, ticked_at) select 'nuggets', t.month, t.ticked_by, t.ticked_at from public.purchases_beta_ticks t where t.item_key = 'beta-nuggets' on conflict (item_key) do nothing;
insert into public.purchases_usual (item_key, qty, unit, updated_by, updated_at) select 'nuggets', x.qty, case when x.unit = 'pack' then 'bag' else x.unit end, x.updated_by, x.updated_at from public.purchases_usual x where x.item_key = 'beta-nuggets' on conflict (item_key) do nothing;
delete from public.purchases_beta_stock where item_key in ('beta-sugar', 'beta-nuggets');
delete from public.purchases_beta_ticks where item_key in ('beta-sugar', 'beta-nuggets');
delete from public.purchases_usual where item_key in ('beta-sugar', 'beta-nuggets');
delete from public.purchases_beta_items where id in ('beta-sugar', 'beta-nuggets');

-- Olivita bolive and European-taste onions are pickles; the 6 Sep receipt had both too.
update public.purchases_receipt_lines set item_key = 'beta-pickles', app_qty = qty, app_unit = 'kg', status = 'OK', note = 'Pickles (you confirmed, 8 Dec 2026)' where receipt_id = 2 and line_no in (12, 13) and barcode in ('2398162000005', '2398384000005');

-- 2. Mastic is counted by the box (the box doesn't print its weight).
update public.purchases_items set default_unit = 'box' where id = 'mastic';

-- 3. New guide items you asked for.
insert into public.purchases_beta_items (id, name, category_id, unit, sort) values
  ('beta-frozen-fries', 'Frozen fries', 11, 'bag', 17),
  ('beta-bbq-sauce', 'BBQ sauce', 2, 'bottle', 18)
on conflict (id) do update set name = excluded.name, category_id = excluded.category_id, unit = excluded.unit, sort = excluded.sort;

-- 4. The receipt.
insert into public.purchases_receipts (id, store, branch, bought_on, bought_time, total, paid, pieces, source) values
  (6, 'Hyper One', 'Sheikh Zayed', '2026-12-08', '15:05', 11498.54, 11498.55, 130, 'photo')
on conflict (id) do update set store = excluded.store, branch = excluded.branch, bought_on = excluded.bought_on, bought_time = excluded.bought_time, total = excluded.total, paid = excluded.paid, pieces = excluded.pieces, source = excluded.source;
select setval(pg_get_serial_sequence('public.purchases_receipts', 'id'), greatest((select max(id) from public.purchases_receipts), 1));
insert into public.purchases_receipt_lines (receipt_id, line_no, barcode, name_ar, name_en, qty, qty_unit, unit_price, line_total, discount, item_key, app_qty, app_unit, status, note) values
  (6, 1, '6222014301605', 'رايب جهينة سوبيا ومانجو 440ج', 'Juhayna sobia & mango rayeb 440 g', 2, 'pcs', 32.95, 65.90, -12.90, null, null, null, 'SKIP', null),
  (6, 2, '5449000176356', 'مشروب غازي شعير شويبس يوسفي', 'Schweppes barley mandarin', 2, 'pcs', 16.95, 33.90, -3.40, null, null, null, 'SKIP', null),
  (6, 3, '6223000662526', 'دقيق الضحى 1كجم', 'Al Doha flour 1 kg', 2, 'pcs', 37.50, 75.00, -8.00, 'flour', 2, 'kg', 'OK', null),
  (6, 4, '6224001074011', 'ارز الساعة 5 كجم', 'Al Saa rice 5 kg', 1, 'pcs', 191.95, 191.95, -16.95, 'white-rice', 5, 'kg', 'OK', null),
  (6, 5, '6223001752837', 'بطاطس بوم فريت فارم فريتس 1ك', 'Farm Frites fries 1 kg', 1, 'pcs', 79.95, 79.95, 0, 'beta-frozen-fries', 1, 'bag', 'NEWITEM', 'New app item (you asked, 8 Dec 2026)'),
  (6, 6, '6224011536592', 'حليب ذا ميلك مان خالي الدسم 1 لتر', 'The Milk Man skimmed milk 1 L', 1, 'pcs', 57.50, 57.50, -3.55, 'skimmed-milk', 1, 'L', 'OK', null),
  (6, 7, '6223000350256', 'حليب بخيرة كامل الدسم كيس 1لت', 'Bekhero full cream milk 1 L bag', 1, 'pcs', 43.95, 43.95, -4.00, 'full-cream-milk', 1, 'L', 'OK', null),
  (6, 8, '6223011431111', 'سنكس بروتين بالباربيكيو العدس', 'Snax lentil protein chips BBQ', 1, 'pcs', 22.95, 22.95, -4.00, null, null, null, 'SKIP', null),
  (6, 9, '6223011433511', 'ناتس بار مكسرات بالبندق', 'Nuts bar hazelnut', 1, 'pcs', 57.95, 57.95, -11.00, null, null, null, 'SKIP', null),
  (6, 10, '6224007768853', 'اصابع موزاريلا تست بيور 400 ج', 'Mozzarella sticks 400 g', 1, 'pcs', 115.95, 115.95, -10.00, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 11, '6224007768457', 'كوردن بلو تست بيور 1 كيلو', 'Tasty Pure cordon bleu 1 kg', 1, 'pcs', 289.95, 289.95, -20.00, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 12, '6224009136179', 'مناديل تواليت بابيا 12بكرة 3طب', 'Papia toilet paper 12 rolls 3-ply', 1, 'pcs', 154.99, 154.99, -30.04, 'toilet-paper', 12, 'roll', 'OK', null),
  (6, 13, '2398067000001', 'لانشون بقري حلواني زيتون', 'Halwani beef luncheon with olives', 0.196, 'kg', 347.80, 68.17, -5.49, 'luncheon', 196, 'g', 'OK', null),
  (6, 14, '6223007652285', 'مناديل فاميليا 3طبقات 500 منديل', 'Familia tissues 3-ply 500', 1, 'pcs', 197.95, 197.95, -33.00, 'table-tissue', 1, 'box', 'OK', null),
  (6, 15, '6210241011220', 'صلصة طماطم درة معجون 650جم', 'Dora tomato paste 650 g', 1, 'pcs', 79.95, 79.95, -11.00, 'tomato-paste', 1, 'can', 'OK', null),
  (6, 16, '6223003943196', 'كريم شانتيه دريم عائلي 180جم', 'Dream chantilly family 180 g', 1, 'pcs', 77.45, 77.45, -8.50, null, null, null, 'SKIP', null),
  (6, 17, '089686120134', 'نودلز بالدجاج بالكاري اندومي', 'Indomie curry chicken noodles', 1, 'pcs', 12.00, 12.00, -2.00, null, null, null, 'SKIP', null),
  (6, 18, '6223001331353', 'بسلة بالجزر جيفركس 400جم', 'Givrex peas & carrots 400 g', 1, 'pcs', 50.95, 50.95, 0, 'frozen-vegetables', 1, 'bag', 'OK', null),
  (6, 19, '6223001331209', 'ملوخية جيفركس مخروطة 400جم', 'Jiffrex minced molokhia 400 g', 2, 'pcs', 25.50, 51.00, 0, 'frozen-vegetables', 2, 'bag', 'OK', null),
  (6, 20, '6221029210865', 'كرانشي حلواني ناجتس 1ك', 'Halwani Crunchy nuggets 1 kg', 1, 'pcs', 244.95, 244.95, 0, 'nuggets', 1, 'bag', 'OK', null),
  (6, 21, '6223000372272', 'قرنبيط نصف مطهي بسمة 400جم', 'Basma half-cooked cauliflower 400 g', 1, 'pcs', 46.50, 46.50, 0, 'frozen-vegetables', 1, 'bag', 'OK', null),
  (6, 22, '6223000372098', 'حمص الشام بسمة 400 جرام', 'Basma frozen chickpeas 400 g', 1, 'pcs', 37.50, 37.50, 0, 'frozen-vegetables', 1, 'bag', 'OK', 'You confirmed, 8 Dec 2026'),
  (6, 23, '2396062000002', 'فليه بلطي عرض', 'Tilapia fillet (offer, by weight)', 0.586, 'kg', 275.00, 161.15, 0, 'beta-fish-seafood', 0.586, 'kg', 'OK', null),
  (6, 24, '6223000757345', 'جبنة بلدي اسطنبولي دومتي 250جم', 'Domty Istanbuli cheese 250 g', 1, 'pcs', 29.95, 29.95, 0, 'beta-white-cheese', 0.25, 'kg', 'OK', 'You confirmed, 8 Dec 2026'),
  (6, 25, '6223001351146', 'زبدة فيرن 1 ك', 'Fern butter 1 kg', 1, 'pcs', 179.95, 179.95, 0, 'butter', 1, 'pack', 'OK', null),
  (6, 26, '2398982000001', 'جبنة افانتي بالكريمة', 'Avanti cream cheese (by weight)', 0.662, 'kg', 255.80, 169.34, 0, 'beta-avanti-cheese', 0.662, 'kg', 'OK', null),
  (6, 27, '2396169000004', 'فيليه قشر بياض وسط', 'Qishr bayad fish fillet, medium (by weight)', 0.522, 'kg', 395.00, 206.19, 0, 'beta-fish-seafood', 0.522, 'kg', 'OK', null),
  (6, 28, '2398694000009', 'طرشي بلدي بالدقة وزن اوليفيتا', 'Olivita baladi pickles (by weight)', 0.390, 'kg', 109.95, 42.88, 0, 'beta-pickles', 0.390, 'kg', 'OK', null),
  (6, 29, '2398384000005', 'بوليف اوليفيتا', 'Olivita bolive (by weight)', 0.305, 'kg', 79.95, 24.38, 0, 'beta-pickles', 0.305, 'kg', 'OK', 'Pickles (you confirmed, 8 Dec 2026)'),
  (6, 30, '2398162000005', 'بصل مذاق اوربي وزن', 'European-taste onions (by weight)', 0.165, 'kg', 229.95, 37.94, 0, 'beta-pickles', 0.165, 'kg', 'OK', 'Pickles (you confirmed, 8 Dec 2026)'),
  (6, 31, '2398447000003', 'زيتون طبيعي منزلي مخلي', 'Pitted homemade olives (by weight)', 0.300, 'kg', 359.95, 107.98, 0, 'olives', 300, 'g', 'OK', null),
  (6, 32, '6223001362258', 'مشروب غازي ماونتن ديو 400 مل', 'Mountain Dew 400 ml', 12, 'pcs', 12.50, 150.00, 0, null, null, null, 'SKIP', null),
  (6, 33, '6223001365921', 'مشروب غازي بيبسي 390مل', 'Pepsi 390 ml can', 12, 'pcs', 12.45, 149.40, 0, 'pepsi', 12, 'can', 'OK', null),
  (6, 34, '6223001361824', 'مشروب غازي بيبسي دايت 390مل', 'Pepsi Diet 390 ml can', 12, 'pcs', 12.45, 149.40, 0, 'pepsi', 12, 'can', 'OK', null),
  (6, 35, '6222014300127', 'كريمة خفق جهينة 500 مل', 'Juhayna whipping cream 500 ml', 2, 'pcs', 154.95, 309.90, 0, 'cooking-cream', 2, 'pack', 'OK', null),
  (6, 36, '6222014335525', 'عصير جهينة بيور تفاح 1 لتر', 'Juhayna pure apple juice 1 L', 1, 'pcs', 74.95, 74.95, 0, 'beta-juice', 1, 'bottle', 'OK', null),
  (6, 37, '2396331000009', 'جمبري 30 - 40 اماراتي', 'Shrimp 30-40, Emirati (by weight)', 1.136, 'kg', 588.95, 669.05, 0, 'beta-fish-seafood', 1.136, 'kg', 'OK', null),
  (6, 38, '2397085000000', 'كبدة بقري', 'Beef liver (by weight)', 1.020, 'kg', 565.00, 576.30, 0, 'beta-beef-liver', 1.020, 'kg', 'OK', null),
  (6, 39, '90162602', 'ريد بول 250', 'Red Bull 250 ml', 2, 'pcs', 59.95, 119.90, 0, 'beta-red-bull', 2, 'can', 'OK', null),
  (6, 40, '5449000352729', 'مشروب شويبس بلوبيري موهيتو', 'Schweppes blueberry mojito', 1, 'pcs', 14.50, 14.50, 0, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 41, '6221007037910', 'خلطة شيش طاووق ماجي 30جم', 'Maggi shish tawook mix 30 g', 1, 'pcs', 12.45, 12.45, 0, 'other-cooking-spices', 1, 'pack', 'OK', null),
  (6, 42, '6221155146632', 'فيجيتار عادي فاين فودز 35جم', 'Fine Foods Vegetar 35 g', 2, 'pcs', 5.26, 10.51, 0, 'other-cooking-spices', 2, 'pack', 'OK', null),
  (6, 43, '6221155146694', 'خلطة حواوشي كنور 30جم', 'Knorr hawawshi mix 30 g', 1, 'pcs', 14.50, 14.50, 0, 'other-cooking-spices', 1, 'pack', 'OK', null),
  (6, 44, '6221007038184', 'خلطة مشاوي ماجي 30جم', 'Maggi grill mix 30 g', 1, 'pcs', 13.95, 13.95, 0, 'other-cooking-spices', 1, 'pack', 'OK', null),
  (6, 45, '6223001031536', 'ملح كوكس 400جم', 'Cox salt 400 g', 3, 'pcs', 3.95, 11.85, 0, 'salt', 3, 'pack', 'OK', null),
  (6, 46, '6221155146540', 'خلطة البشاميل فاين فودز 70جم', 'Fine Foods bechamel mix 70 g', 1, 'pcs', 14.50, 14.50, 0, 'beta-bechamel-mix', 1, 'pack', 'OK', null),
  (6, 47, '6225000815865', 'جبنة موزاريلا طبيعي مفازا 700', 'Mafaza natural mozzarella 700 g', 1, 'pcs', 329.95, 329.95, 0, 'mozzarella', 0.700, 'kg', 'OK', null),
  (6, 48, '2399057000001', 'حبهان خشن الخطيب بالوزن', 'Al Khateeb coarse cardamom (by weight)', 0.125, 'kg', 4400.00, 550.00, 0, 'cardamom', 125, 'g', 'OK', null),
  (6, 49, '2399115000004', 'ذرة فيشار الخطيب بالوزن', 'Al Khateeb popcorn corn (by weight)', 0.500, 'kg', 110.00, 55.00, 0, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 50, '2020900157996', 'مستكة خرز الخطيب علبة', 'Mastic, box', 1, 'pcs', 130.01, 130.01, 0, 'mastic', 1, 'box', 'OK', 'Counted by the box (you confirmed, 8 Dec 2026)'),
  (6, 51, '2397001000008', 'مفروم بقري قليل دسم طبق', 'Low-fat minced beef, tray (by weight)', 0.854, 'kg', 465.00, 397.11, 0, 'minced-meat', 0.854, 'kg', 'OK', null),
  (6, 52, '6223000660003', 'سكر الضحى 1كجم', 'Al Doha sugar 1 kg', 1, 'pcs', 36.95, 36.95, 0, 'sugar', 1, 'kg', 'OK', null),
  (6, 53, '2399015000005', 'عدس أصفر الخطيب بالوزن', 'Al Khateeb yellow lentils (by weight)', 0.500, 'kg', 110.00, 55.00, 0, 'lentil', 0.5, 'kg', 'OK', null),
  (6, 54, '2398296000001', 'جبنة فلمنك فريكو', 'Frico Flemish cheese (by weight)', 0.250, 'kg', 689.50, 172.38, 0, 'cheddar-chesse', 0.250, 'kg', 'OK', 'Flemish cheese counts as Cheddar (you confirmed, 8 Dec 2026)'),
  (6, 55, '6223000433027', 'بقسماط مطحون ريتش بيك 400جم', 'Rich Bake breadcrumbs 400 g', 1, 'pcs', 30.95, 30.95, 0, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 56, '6221007038061', 'خلطة ماجي كفتة الحاتي 35جم', 'Maggi kofta mix 35 g', 1, 'pcs', 12.45, 12.45, 0, 'other-cooking-spices', 1, 'pack', 'OK', null),
  (6, 57, '2398376000006', 'شيدر احمر طبيعي مستورد', 'Imported red cheddar (by weight)', 0.448, 'kg', 380.00, 170.24, 0, 'cheddar-chesse', 0.448, 'kg', 'OK', null),
  (6, 58, '6223001510840', 'مكرونة ايطاليانو شعرية 400جم', 'Italiano vermicelli 400 g', 1, 'pcs', 27.00, 27.00, 0, 'vermicelli', 1, 'pack', 'OK', null),
  (6, 59, '6223000660607', 'ترمس الضحى 500جم', 'Al Doha lupini 500 g', 1, 'pcs', 73.95, 73.95, 0, null, null, null, 'SKIP', 'You confirmed, 8 Dec 2026'),
  (6, 60, '6224000059200', 'عدس أصفر زمزم 500 جم', 'Zamzam yellow lentils 500 g', 1, 'pcs', 46.75, 46.75, 0, 'lentil', 0.5, 'kg', 'OK', null),
  (6, 61, '2398849000007', 'رومي كفيار', 'Roumi (by weight)', 0.442, 'kg', 349.00, 154.26, 0, 'roumi-cheese', 0.442, 'kg', 'OK', null),
  (6, 62, '6294017102978', 'كابتشينو نستلة جولد غير محلى', 'Nescafe Gold cappuccino unsweetened', 2, 'pcs', 153.95, 307.89, 0, 'beta-cappuccino', 2, 'pack', 'OK', null),
  (6, 63, '6221033173217', 'مستردة هاينز 235 جم', 'Heinz mustard 235 g', 1, 'pcs', 46.75, 46.75, 0, 'mustard', 1, 'jar', 'OK', null),
  (6, 64, '6223000717431', 'تونة قطع صن شاين 185جم', 'Sunshine tuna chunks 185 g', 1, 'pcs', 74.50, 74.50, 0, 'beta-tuna', 1, 'can', 'OK', null),
  (6, 65, '6221033108301', 'هاينز باربيكيو صوص 300جم', 'Heinz BBQ sauce 300 g', 1, 'pcs', 71.50, 71.50, 0, 'beta-bbq-sauce', 1, 'bottle', 'NEWITEM', 'New app item (you asked, 8 Dec 2026)'),
  (6, 66, '2398849000007', 'رومي كفيار', 'Roumi (by weight)', 0.468, 'kg', 349.00, 163.33, 0, 'roumi-cheese', 0.468, 'kg', 'OK', null),
  (6, 67, '6221031002137', 'بطاطس شيبسي كباب كبير', 'Chipsy kebab, large', 2, 'pcs', 10.00, 20.00, 0, null, null, null, 'SKIP', null),
  (6, 68, '6221031002120', 'بطاطس شيبسي جبنة كبير', 'Chipsy cheese, large', 1, 'pcs', 10.00, 10.00, 0, null, null, null, 'SKIP', null),
  (6, 69, '6221031003974', 'بطاطس شيبسي طماطم كبير', 'Chipsy tomato, large', 1, 'pcs', 15.00, 15.00, 0, null, null, null, 'SKIP', null),
  (6, 70, '6224009979530', 'سناكس كورن طعم الجبنة', 'Snax corn cheese', 1, 'pcs', 15.00, 15.00, 0, null, null, null, 'SKIP', null),
  (6, 71, '6224008348092', 'اكياس قمامة فور اسود 70*90 2قط', 'Four black bin bags 70x90, 2 rolls', 1, 'pcs', 204.95, 204.95, 0, 'rubbish-bags', 2, 'roll', 'OK', null),
  (6, 72, '2397423000006', 'قشرة لوح بقري', 'Beef stew meat (by weight)', 2.290, 'kg', 560.00, 1282.40, 0, 'stew-meat-for-vegetables', 2.290, 'kg', 'OK', null),
  (6, 73, '2396222000002', 'كابوريا اناث', 'Female crabs (by weight)', 0.838, 'kg', 370.00, 310.06, 0, 'beta-fish-seafood', 0.838, 'kg', 'OK', null),
  (6, 74, '2397010000006', 'انتركوت بقري', 'Beef entrecote', 1.048, 'kg', 560.00, 586.88, 0, 'beef-tenderloin', 1.048, 'kg', 'OK', 'Counts as beef tenderloin (you confirmed, 8 Dec 2026)'),
  (6, 75, '7622202894053', 'شيكولاتة كادبوري بكريمة البندق', 'Cadbury hazelnut cream chocolate', 1, 'pcs', 50.00, 50.00, 0, null, null, null, 'SKIP', null),
  (6, 76, '6224009979172', 'سناكس كورن طعم المسحوق الحار', 'Snax corn hot', 1, 'pcs', 10.00, 10.00, 0, null, null, null, 'SKIP', null),
  (6, 77, '6223001030225', 'فانيليا كوكس ظرف 1جم', 'Cox vanilla sachet 1 g', 2, 'pcs', 1.09, 2.19, 0, null, null, null, 'SKIP', null),
  (6, 78, '6223000430002', 'ريتش بيك توست حليب 500ج', 'Rich Bake milk toast 500 g', 1, 'pcs', 59.95, 59.95, 0, 'toast', 1, 'pack', 'OK', null),
  (6, 79, '7622202894282', 'شيكولاتة كادبوري بستاشيو 36.5', 'Cadbury pistachio 36.5 g', 1, 'pcs', 50.00, 50.00, 0, null, null, null, 'SKIP', null),
  (6, 80, '7622202363771', 'ويفر رول بالكريمة كادبوري 22', 'Cadbury cream wafer roll 22 g', 1, 'pcs', 9.95, 9.95, 0, null, null, null, 'SKIP', null),
  (6, 81, '9634000066226', 'طبق بيض أحمر توب فاليو 30 بيضة', 'Top Value red eggs, tray of 30', 1, 'pcs', 151.95, 151.95, 0, 'eggs', 1, 'tray', 'OK', null),
  (6, 82, '2397010000006', 'انتركوت بقري', 'Beef entrecote', 1.024, 'kg', 560.00, 573.44, 0, 'beef-tenderloin', 1.024, 'kg', 'OK', 'Counts as beef tenderloin (you confirmed, 8 Dec 2026)'),
  (6, 83, '6223005872203', 'صابون ديتول للبكتريا', 'Dettol antibacterial soap', 1, 'pcs', 36.95, 36.95, 0, 'soap-bar', 1, 'pcs', 'OK', null),
  (6, 84, '6221155160249', 'صابون دوف بالرمان 90 جرام', 'Dove pomegranate soap 90 g', 1, 'pcs', 48.95, 48.95, 0, 'soap-bar', 1, 'pcs', 'OK', null),
  (6, 85, '6223003945114', 'شيكولاتة خام للطبخ دريم بني', 'Dream dark cooking chocolate', 1, 'pcs', 31.45, 31.45, 0, null, null, null, 'SKIP', null)
on conflict (receipt_id, line_no) do update set barcode = excluded.barcode, name_ar = excluded.name_ar, name_en = excluded.name_en, qty = excluded.qty, qty_unit = excluded.qty_unit, unit_price = excluded.unit_price, line_total = excluded.line_total, discount = excluded.discount, item_key = excluded.item_key, app_qty = excluded.app_qty, app_unit = excluded.app_unit, status = excluded.status, note = excluded.note;
