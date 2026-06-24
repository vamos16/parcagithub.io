-- ============================================================
-- OTO PARÇA BUL - SUPABASE DATABASE KURULUMU
-- Bu dosyayı Supabase > SQL Editor > New query içine yapıştırıp Run bas.
-- Admin e-posta: vamos0443@gmail.com
-- Admin Auth User ID: d4ac2a2d-55ec-4d4d-aec9-062913f6484f
-- ============================================================

create extension if not exists pgcrypto;

-- =========================
-- TABLOLAR
-- =========================

create table if not exists public.admin_users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
set search_path = public
as $$
  select exists (
    select 1 from public.admin_users where id = auth.uid()
  );
$$;

grant execute on function public.is_admin() to anon, authenticated;

create table if not exists public.site_settings (
  id int primary key default 1 check (id = 1),
  site_name text not null default 'Oto Parça Bul',
  slogan text default 'Aradığınız oto yedek parça güvenle kapınızda',
  phone text default '0534 666 6942',
  whatsapp text default '05346666942',
  email text default '',
  city text default '',
  address text default '',
  instagram text default '',
  facebook text default '',
  hero_title text default 'Oto Yedek Parçada Güvenilir Adres',
  hero_subtitle text default 'Far, tampon, motor, filtre, fren ve kaporta parçalarında doğru ürünü hızlıca bulun. Uyum teyidi için WhatsApp üzerinden destek alın.',
  about_title text default 'Oto Parça Bul Hakkında',
  about_text text default 'Oto Parça Bul; araç sahiplerine ve oto servislerine doğru parçayı hızlı, güvenilir ve şeffaf şekilde ulaştırmak için hazırlanmış profesyonel bir yedek parça platformudur. Ürün uyumluluğu, stok durumu ve ödeme bilgileri sipariş öncesinde net şekilde sunulur.',
  logo_url text default 'assets/img/logo.png',
  banner_url text default 'assets/img/banner.png',
  updated_at timestamptz not null default now()
);

insert into public.site_settings (
  id, site_name, slogan, phone, whatsapp, email, city, address, instagram, facebook,
  hero_title, hero_subtitle, about_title, about_text, logo_url, banner_url
)
values (
  1,
  'Oto Parça Bul',
  'Aradığınız oto yedek parça güvenle kapınızda',
  '0534 666 6942',
  '05346666942',
  '',
  '',
  '',
  '',
  '',
  'Oto Yedek Parçada Güvenilir Adres',
  'Far, tampon, motor, filtre, fren ve kaporta parçalarında doğru ürünü hızlıca bulun. Uyum teyidi için WhatsApp üzerinden destek alın.',
  'Oto Parça Bul Hakkında',
  'Oto Parça Bul; araç sahiplerine ve oto servislerine doğru parçayı hızlı, güvenilir ve şeffaf şekilde ulaştırmak için hazırlanmış profesyonel bir yedek parça platformudur. Ürün uyumluluğu, stok durumu ve ödeme bilgileri sipariş öncesinde net şekilde sunulur.',
  'assets/img/logo.png',
  'assets/img/banner.png'
)
on conflict (id) do update set
  site_name = excluded.site_name,
  slogan = excluded.slogan,
  phone = excluded.phone,
  whatsapp = excluded.whatsapp,
  hero_title = excluded.hero_title,
  hero_subtitle = excluded.hero_subtitle,
  about_title = excluded.about_title,
  about_text = excluded.about_text,
  logo_url = excluded.logo_url,
  banner_url = excluded.banner_url;

create table if not exists public.payment_settings (
  id int primary key default 1 check (id = 1),
  bank_name text default 'Admin panelden banka adını ekleyin',
  iban text default 'Admin panelden IBAN bilgisini ekleyin',
  account_holder text default 'Admin panelden alıcı adını ekleyin',
  payment_note text default 'Ödeme açıklamasına sipariş numaranızı yazınız.',
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

insert into public.payment_settings (id, bank_name, iban, account_holder, payment_note, is_active)
values (1, 'Admin panelden banka adını ekleyin', 'Admin panelden IBAN bilgisini ekleyin', 'Admin panelden alıcı adını ekleyin', 'Ödeme açıklamasına sipariş numaranızı yazınız.', true)
on conflict (id) do nothing;

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text default '',
  image_url text default '',
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

insert into public.categories (name, slug, description, sort_order, is_active)
values
('Far & Aydınlatma', 'far-aydinlatma', 'Far, stop, sinyal, sis farı ve aydınlatma ürünleri.', 1, true),
('Tampon & Kaporta', 'tampon-kaporta', 'Tampon, kaput, çamurluk, panjur ve kaporta parçaları.', 2, true),
('Motor Parçaları', 'motor-parcalari', 'Motor aksamı, mekanik parçalar ve motor ekipmanları.', 3, true),
('Filtreler', 'filtreler', 'Yağ filtresi, hava filtresi, polen filtresi ve yakıt filtresi.', 4, true),
('Fren Sistemi', 'fren-sistemi', 'Balata, disk, kampana ve fren sistemi parçaları.', 5, true),
('Süspansiyon', 'suspansiyon', 'Amortisör, salıncak, rot, rotil ve süspansiyon parçaları.', 6, true),
('Elektrik & Sensörler', 'elektrik-sensorler', 'Sensörler, beyin, elektrik tesisatı ve elektronik parçalar.', 7, true),
('Ayna & Cam Mekanizması', 'ayna-cam-mekanizmasi', 'Yan ayna, cam krikosu, cam motoru ve bağlantılı ürünler.', 8, true),
('İç Aksam', 'ic-aksam', 'Torpido, konsol, düğmeler, döşeme ve iç trim parçaları.', 9, true),
('Dış Aksesuar', 'dis-aksesuar', 'Araç dış aksesuarları ve tamamlayıcı parçalar.', 10, true),
('Yağ & Bakım Ürünleri', 'yag-bakim-urunleri', 'Yağ, bakım setleri ve periyodik bakım ürünleri.', 11, true)
on conflict (slug) do update set
  name = excluded.name,
  description = excluded.description,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active;

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  sku text default '',
  price numeric(12,2) not null default 0,
  old_price numeric(12,2),
  currency text not null default 'TL',
  stock_status text not null default 'in_stock' check (stock_status in ('in_stock', 'out_of_stock', 'pre_order')),
  stock_quantity int not null default 1,
  vehicle_brand text default '',
  vehicle_model text default '',
  vehicle_years text default '',
  oem_code text default '',
  part_condition text not null default 'used' check (part_condition in ('new', 'used', 'original', 'aftermarket', 'refurbished')),
  short_description text default '',
  description text default '',
  main_image_url text default '',
  gallery_urls text[] not null default '{}',
  is_featured boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists products_category_id_idx on public.products(category_id);
create index if not exists products_is_active_idx on public.products(is_active);
create index if not exists products_is_featured_idx on public.products(is_featured);
create index if not exists products_vehicle_brand_idx on public.products(vehicle_brand);
create index if not exists products_vehicle_model_idx on public.products(vehicle_model);

-- Demo ürünler: admin panelden silebilir/değiştirebilirsin.
with c as (select id, slug from public.categories)
insert into public.products (category_id, name, slug, sku, price, old_price, currency, stock_status, stock_quantity, vehicle_brand, vehicle_model, vehicle_years, oem_code, part_condition, short_description, description, is_featured, is_active)
values
((select id from c where slug='far-aydinlatma'), 'Renault Clio 4 Sağ Far', 'renault-clio-4-sag-far', 'OPB-001', 2450, 2850, 'TL', 'in_stock', 2, 'Renault', 'Clio 4', '2013-2019', '', 'used', 'Temiz çıkma sağ far, bağlantı ayakları sağlamdır.', 'Renault Clio 4 2013-2019 model araçlarla uyumlu sağ far. Sipariş öncesi WhatsApp üzerinden uyumluluk teyidi önerilir.', true, true),
((select id from c where slug='tampon-kaporta'), 'Fiat Egea Ön Tampon', 'fiat-egea-on-tampon', 'OPB-002', 3200, null, 'TL', 'in_stock', 1, 'Fiat', 'Egea', '2015-2023', '', 'original', 'Orijinal ön tampon, boyaya hazır durumdadır.', 'Fiat Egea uyumlu orijinal ön tampon. Kargo öncesi ürün görsel teyidi yapılır.', true, true),
((select id from c where slug='fren-sistemi'), 'Toyota Corolla Ön Fren Disk Takımı', 'toyota-corolla-on-fren-disk-takimi', 'OPB-003', 1850, 2100, 'TL', 'in_stock', 4, 'Toyota', 'Corolla', '2014-2019', '', 'new', 'Sıfır fren disk takımı, çift adet fiyatıdır.', 'Toyota Corolla için ön fren disk takımı. Güvenli fren performansı için kaliteli üretim.', false, true),
((select id from c where slug='motor-parcalari'), 'Volkswagen 1.6 TDI Turbo Hortumu', 'volkswagen-16-tdi-turbo-hortumu', 'OPB-004', 950, null, 'TL', 'pre_order', 0, 'Volkswagen', 'Golf / Jetta / Passat', '2010-2018', '', 'aftermarket', '1.6 TDI motorlar için uyumlu turbo hortumu.', 'Volkswagen 1.6 TDI motor seçenekleriyle uyumlu turbo hortumu. Uyum için şasi veya eski parça görseli istenebilir.', false, true),
((select id from c where slug='filtreler'), 'Ford Focus Bakım Filtre Seti', 'ford-focus-bakim-filtre-seti', 'OPB-005', 1250, 1500, 'TL', 'in_stock', 6, 'Ford', 'Focus', '2012-2018', '', 'new', 'Yağ, hava, polen ve yakıt filtresi seti.', 'Ford Focus için periyodik bakım filtre seti. Set içerikleri araç motor tipine göre teyit edilir.', true, true),
((select id from c where slug='elektrik-sensorler'), 'Opel Astra J Park Sensörü', 'opel-astra-j-park-sensoru', 'OPB-006', 675, null, 'TL', 'in_stock', 5, 'Opel', 'Astra J', '2010-2015', '', 'aftermarket', 'Astra J uyumlu park sensörü.', 'Opel Astra J kasa için park sensörü. Renk ve soket uyumu sipariş öncesi kontrol edilmelidir.', false, true)
on conflict (slug) do nothing;

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  order_no text unique not null,
  customer_name text not null,
  customer_phone text not null,
  customer_email text default '',
  customer_city text default '',
  customer_address text default '',
  total_amount numeric(12,2) not null default 0,
  status text not null default 'new' check (status in ('new','waiting_payment','payment_sent','confirmed','shipped','completed','cancelled')),
  payment_receipt_path text default '',
  customer_note text default '',
  admin_note text default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name text not null,
  unit_price numeric(12,2) not null default 0,
  quantity int not null default 1,
  total_price numeric(12,2) generated always as (unit_price * quantity) stored,
  created_at timestamptz not null default now()
);

create index if not exists order_items_order_id_idx on public.order_items(order_id);

create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text not null,
  email text default '',
  subject text default '',
  message text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- =========================
-- UPDATED_AT TRIGGER
-- =========================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists set_site_settings_updated_at on public.site_settings;
create trigger set_site_settings_updated_at before update on public.site_settings for each row execute function public.set_updated_at();

drop trigger if exists set_payment_settings_updated_at on public.payment_settings;
create trigger set_payment_settings_updated_at before update on public.payment_settings for each row execute function public.set_updated_at();

drop trigger if exists set_categories_updated_at on public.categories;
create trigger set_categories_updated_at before update on public.categories for each row execute function public.set_updated_at();

drop trigger if exists set_products_updated_at on public.products;
create trigger set_products_updated_at before update on public.products for each row execute function public.set_updated_at();

drop trigger if exists set_orders_updated_at on public.orders;
create trigger set_orders_updated_at before update on public.orders for each row execute function public.set_updated_at();

-- =========================
-- STORAGE BUCKETS
-- =========================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
('product-images', 'product-images', true, 10485760, array['image/jpeg', 'image/png', 'image/webp', 'image/gif']),
('site-assets', 'site-assets', true, 10485760, array['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/svg+xml']),
('payment-receipts', 'payment-receipts', false, 10485760, array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'])
on conflict (id) do nothing;

-- =========================
-- ROW LEVEL SECURITY
-- =========================

alter table public.admin_users enable row level security;
alter table public.site_settings enable row level security;
alter table public.payment_settings enable row level security;
alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.contact_messages enable row level security;

-- Eski policy'leri temizle

drop policy if exists "admin_users_admin_select" on public.admin_users;
drop policy if exists "site_settings_public_select" on public.site_settings;
drop policy if exists "site_settings_admin_all" on public.site_settings;
drop policy if exists "payment_settings_public_select" on public.payment_settings;
drop policy if exists "payment_settings_admin_all" on public.payment_settings;
drop policy if exists "categories_public_select" on public.categories;
drop policy if exists "categories_admin_all" on public.categories;
drop policy if exists "products_public_select" on public.products;
drop policy if exists "products_admin_all" on public.products;
drop policy if exists "orders_public_insert" on public.orders;
drop policy if exists "orders_admin_all" on public.orders;
drop policy if exists "order_items_public_insert" on public.order_items;
drop policy if exists "order_items_admin_all" on public.order_items;
drop policy if exists "contact_messages_public_insert" on public.contact_messages;
drop policy if exists "contact_messages_admin_all" on public.contact_messages;

create policy "admin_users_admin_select" on public.admin_users for select to authenticated using (public.is_admin());

create policy "site_settings_public_select" on public.site_settings for select to anon, authenticated using (true);
create policy "site_settings_admin_all" on public.site_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "payment_settings_public_select" on public.payment_settings for select to anon, authenticated using (is_active = true);
create policy "payment_settings_admin_all" on public.payment_settings for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "categories_public_select" on public.categories for select to anon, authenticated using (is_active = true);
create policy "categories_admin_all" on public.categories for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "products_public_select" on public.products for select to anon, authenticated using (is_active = true);
create policy "products_admin_all" on public.products for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "orders_public_insert" on public.orders for insert to anon, authenticated with check (true);
create policy "orders_admin_all" on public.orders for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "order_items_public_insert" on public.order_items for insert to anon, authenticated with check (true);
create policy "order_items_admin_all" on public.order_items for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy "contact_messages_public_insert" on public.contact_messages for insert to anon, authenticated with check (true);
create policy "contact_messages_admin_all" on public.contact_messages for all to authenticated using (public.is_admin()) with check (public.is_admin());

-- =========================
-- STORAGE POLICIES
-- =========================

drop policy if exists "product_images_public_read" on storage.objects;
drop policy if exists "product_images_admin_insert" on storage.objects;
drop policy if exists "product_images_admin_update" on storage.objects;
drop policy if exists "product_images_admin_delete" on storage.objects;
drop policy if exists "site_assets_public_read" on storage.objects;
drop policy if exists "site_assets_admin_insert" on storage.objects;
drop policy if exists "site_assets_admin_update" on storage.objects;
drop policy if exists "site_assets_admin_delete" on storage.objects;
drop policy if exists "payment_receipts_customer_insert" on storage.objects;
drop policy if exists "payment_receipts_admin_select" on storage.objects;
drop policy if exists "payment_receipts_admin_delete" on storage.objects;

create policy "product_images_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'product-images');
create policy "product_images_admin_insert" on storage.objects for insert to authenticated with check (bucket_id = 'product-images' and public.is_admin());
create policy "product_images_admin_update" on storage.objects for update to authenticated using (bucket_id = 'product-images' and public.is_admin()) with check (bucket_id = 'product-images' and public.is_admin());
create policy "product_images_admin_delete" on storage.objects for delete to authenticated using (bucket_id = 'product-images' and public.is_admin());

create policy "site_assets_public_read" on storage.objects for select to anon, authenticated using (bucket_id = 'site-assets');
create policy "site_assets_admin_insert" on storage.objects for insert to authenticated with check (bucket_id = 'site-assets' and public.is_admin());
create policy "site_assets_admin_update" on storage.objects for update to authenticated using (bucket_id = 'site-assets' and public.is_admin()) with check (bucket_id = 'site-assets' and public.is_admin());
create policy "site_assets_admin_delete" on storage.objects for delete to authenticated using (bucket_id = 'site-assets' and public.is_admin());

create policy "payment_receipts_customer_insert" on storage.objects for insert to anon, authenticated with check (bucket_id = 'payment-receipts');
create policy "payment_receipts_admin_select" on storage.objects for select to authenticated using (bucket_id = 'payment-receipts' and public.is_admin());
create policy "payment_receipts_admin_delete" on storage.objects for delete to authenticated using (bucket_id = 'payment-receipts' and public.is_admin());

-- =========================
-- GRANTS
-- =========================

grant usage on schema public to anon, authenticated;

grant select on public.site_settings to anon, authenticated;
grant select on public.payment_settings to anon, authenticated;
grant select on public.categories to anon, authenticated;
grant select on public.products to anon, authenticated;
grant insert on public.orders to anon, authenticated;
grant insert on public.order_items to anon, authenticated;
grant insert on public.contact_messages to anon, authenticated;

grant select, insert, update, delete on public.admin_users to authenticated;
grant select, insert, update, delete on public.site_settings to authenticated;
grant select, insert, update, delete on public.payment_settings to authenticated;
grant select, insert, update, delete on public.categories to authenticated;
grant select, insert, update, delete on public.products to authenticated;
grant select, insert, update, delete on public.orders to authenticated;
grant select, insert, update, delete on public.order_items to authenticated;
grant select, insert, update, delete on public.contact_messages to authenticated;

-- =========================
-- ADMIN YETKİSİ
-- Bu kayıt, Auth Users içinde bu ID varsa eklenir. Yoksa hata vermez, sadece eklemez.
-- =========================

insert into public.admin_users (id, email)
select id, email
from auth.users
where id = 'd4ac2a2d-55ec-4d4d-aec9-062913f6484f'
on conflict (id) do update set email = excluded.email;

-- Kontrol için Run sonrası ayrıca şunu çalıştırabilirsin:
-- select * from public.admin_users;
