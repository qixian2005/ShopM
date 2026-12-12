-- ShopM initial multi-vendor marketplace schema.
-- Apply through Supabase migrations after reviewing the project environment.

create extension if not exists pgcrypto;

create type public.app_role as enum ('customer', 'seller', 'admin');
create type public.shop_status as enum ('pending', 'active', 'suspended');
create type public.product_status as enum ('draft', 'active', 'archived');
create type public.order_status as enum ('pending_payment', 'payment_submitted', 'paid', 'processing', 'shipped', 'completed', 'cancelled', 'refunded');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  phone text,
  created_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table public.shops (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  name text not null,
  slug text not null unique,
  description text not null default '',
  logo_url text,
  banner_url text,
  location text,
  status public.shop_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  name text not null,
  description text not null default '',
  category text not null,
  price_amount bigint not null check (price_amount >= 0),
  currency char(3) not null default 'MMK',
  stock_quantity integer not null default 0 check (stock_quantity >= 0),
  image_urls text[] not null default '{}',
  status public.product_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  buyer_id uuid not null references auth.users(id) on delete restrict,
  shop_id uuid not null references public.shops(id) on delete restrict,
  status public.order_status not null default 'pending_payment',
  subtotal_amount bigint not null check (subtotal_amount >= 0),
  shipping_amount bigint not null default 0 check (shipping_amount >= 0),
  total_amount bigint not null check (total_amount >= 0),
  currency char(3) not null default 'MMK',
  shipping_name text not null,
  shipping_phone text not null,
  shipping_address text not null,
  payment_reference text,
  payment_proof_url text,
  seller_paid_at timestamptz,
  shipped_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders(id) on delete cascade,
  product_id uuid references public.products(id) on delete set null,
  product_name_snapshot text not null,
  unit_price_amount bigint not null check (unit_price_amount >= 0),
  quantity integer not null check (quantity > 0),
  created_at timestamptz not null default now()
);

create table public.shop_payment_methods (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops(id) on delete cascade,
  provider text not null,
  account_name text not null,
  account_identifier text not null,
  instructions text not null default '',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create index products_shop_status_idx on public.products(shop_id, status);
create index orders_buyer_created_idx on public.orders(buyer_id, created_at desc);
create index orders_shop_created_idx on public.orders(shop_id, created_at desc);
create index order_items_order_idx on public.order_items(order_id);

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.shops enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.shop_payment_methods enable row level security;

-- Profiles: users can read/update only their own profile.
create policy "profiles_select_own" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "profiles_update_own" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- Roles are intentionally not client-writable. Provision seller/admin roles through trusted server-side operations.
create policy "roles_read_own" on public.user_roles for select to authenticated using (user_id = (select auth.uid()));

create policy "shops_read_active" on public.shops for select using (status = 'active' or owner_id = (select auth.uid()));
create policy "shops_insert_owner" on public.shops for insert to authenticated with check (owner_id = (select auth.uid()));
create policy "shops_update_owner" on public.shops for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

create policy "products_read_active" on public.products for select using (
  status = 'active' and exists (select 1 from public.shops s where s.id = shop_id and s.status = 'active')
  or exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);
create policy "products_insert_shop_owner" on public.products for insert to authenticated with check (
  exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);
create policy "products_update_shop_owner" on public.products for update to authenticated using (
  exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
) with check (
  exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);

create policy "orders_read_buyer_or_seller" on public.orders for select to authenticated using (
  buyer_id = (select auth.uid()) or exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);
create policy "orders_create_as_buyer" on public.orders for insert to authenticated with check (buyer_id = (select auth.uid()));
-- Order status/payment fields should be transitioned by trusted server-side functions after validation.
create policy "order_items_read_participants" on public.order_items for select to authenticated using (
  exists (select 1 from public.orders o where o.id = order_id and (
    o.buyer_id = (select auth.uid()) or exists (select 1 from public.shops s where s.id = o.shop_id and s.owner_id = (select auth.uid()))
  ))
);
create policy "payment_methods_read_active" on public.shop_payment_methods for select using (
  is_active and exists (select 1 from public.shops s where s.id = shop_id and s.status = 'active')
  or exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);
create policy "payment_methods_manage_owner" on public.shop_payment_methods for all to authenticated using (
  exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
) with check (
  exists (select 1 from public.shops s where s.id = shop_id and s.owner_id = (select auth.uid()))
);
