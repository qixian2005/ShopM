-- ShopM secure order creation and seller fulfillment RPCs.
-- These functions are SECURITY DEFINER so all authorization and validation is explicit here.

drop policy if exists "orders_create_as_buyer" on public.orders;

create or replace function public.create_shop_order(
  p_shop_id uuid,
  p_items jsonb,
  p_shipping_name text,
  p_shipping_phone text,
  p_shipping_address text
)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_buyer uuid := auth.uid();
  v_order_id uuid := gen_random_uuid();
  v_order_number text := 'SM-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 10));
  v_subtotal bigint := 0;
  v_item record;
  v_product public.products%rowtype;
begin
  if v_buyer is null then raise exception 'Authentication required'; end if;
  if not exists (select 1 from public.shops where id = p_shop_id and status = 'active') then
    raise exception 'Shop is not available';
  end if;
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'At least one order item is required';
  end if;
  if length(trim(coalesce(p_shipping_name, ''))) < 2
     or length(trim(coalesce(p_shipping_phone, ''))) < 5
     or length(trim(coalesce(p_shipping_address, ''))) < 8 then
    raise exception 'Complete shipping details are required';
  end if;

  -- Lock each product while checking price and stock to prevent overselling.
  for v_item in
    select (x->>'product_id')::uuid as product_id, sum((x->>'quantity')::integer)::integer as quantity
    from jsonb_array_elements(p_items) x
    group by (x->>'product_id')::uuid
  loop
    if v_item.quantity is null or v_item.quantity < 1 or v_item.quantity > 100 then
      raise exception 'Invalid item quantity';
    end if;
    select * into v_product from public.products
      where id = v_item.product_id and shop_id = p_shop_id and status = 'active'
      for update;
    if not found then raise exception 'Product is unavailable'; end if;
    if v_product.stock_quantity < v_item.quantity then raise exception 'Insufficient stock for %', v_product.name; end if;
    v_subtotal := v_subtotal + (v_product.price_amount * v_item.quantity);
  end loop;

  insert into public.orders (
    id, order_number, buyer_id, shop_id, status, subtotal_amount, shipping_amount,
    total_amount, currency, shipping_name, shipping_phone, shipping_address
  ) values (
    v_order_id, v_order_number, v_buyer, p_shop_id, 'pending_payment', v_subtotal, 0,
    v_subtotal, 'MMK', trim(p_shipping_name), trim(p_shipping_phone), trim(p_shipping_address)
  );

  for v_item in
    select (x->>'product_id')::uuid as product_id, sum((x->>'quantity')::integer)::integer as quantity
    from jsonb_array_elements(p_items) x
    group by (x->>'product_id')::uuid
  loop
    select * into v_product from public.products where id = v_item.product_id and shop_id = p_shop_id for update;
    insert into public.order_items (order_id, product_id, product_name_snapshot, unit_price_amount, quantity)
    values (v_order_id, v_product.id, v_product.name, v_product.price_amount, v_item.quantity);
    update public.products set stock_quantity = stock_quantity - v_item.quantity, updated_at = now()
      where id = v_product.id;
  end loop;

  return v_order_id;
end;
$$;

create or replace function public.seller_confirm_order_payment(p_order_id uuid, p_payment_reference text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  update public.orders o
    set status = 'paid',
        payment_reference = nullif(trim(coalesce(p_payment_reference, '')), ''),
        seller_paid_at = now(),
        updated_at = now()
  where o.id = p_order_id
    and o.status in ('pending_payment', 'payment_submitted')
    and exists (select 1 from public.shops s where s.id = o.shop_id and s.owner_id = auth.uid());
  if not found then raise exception 'Order not found or cannot be confirmed'; end if;
end;
$$;

create or replace function public.seller_mark_order_shipped(p_order_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  update public.orders o
    set status = 'shipped', shipped_at = now(), updated_at = now()
  where o.id = p_order_id
    and o.status in ('paid', 'processing')
    and exists (select 1 from public.shops s where s.id = o.shop_id and s.owner_id = auth.uid());
  if not found then raise exception 'Order not found or cannot be shipped'; end if;
end;
$$;

create or replace function public.buyer_confirm_order_received(p_order_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  update public.orders
    set status = 'completed', completed_at = now(), updated_at = now()
  where id = p_order_id and buyer_id = auth.uid() and status = 'shipped';
  if not found then raise exception 'Order not found or cannot be completed'; end if;
end;
$$;

revoke all on function public.create_shop_order(uuid, jsonb, text, text, text) from public;
revoke all on function public.seller_confirm_order_payment(uuid, text) from public;
revoke all on function public.seller_mark_order_shipped(uuid) from public;
revoke all on function public.buyer_confirm_order_received(uuid) from public;
grant execute on function public.create_shop_order(uuid, jsonb, text, text, text) to authenticated;
grant execute on function public.seller_confirm_order_payment(uuid, text) to authenticated;
grant execute on function public.seller_mark_order_shipped(uuid) to authenticated;
grant execute on function public.buyer_confirm_order_received(uuid) to authenticated;
