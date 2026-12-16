-- ============================================================================
-- basar_pos - Supabase schema, first version
--
-- Run this once, in the Supabase SQL editor, on a fresh project.
-- It creates the tables, the helper functions and the row level security
-- policies. It is not written to be re-run: if you change it, drop the objects
-- first (or use `supabase db reset` locally).
--
-- Roles in this schema:
--   employee    sees their own orders and shifts, creates orders, reads stock
--   supervisor  sees and manages everything
-- The role lives in public.staff.role and is read by security definer helpers,
-- so a client cannot promote itself by sending a different role.
-- ============================================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- 1. Types
-- ---------------------------------------------------------------------------
create type public.staff_role as enum ('employee', 'supervisor');
create type public.staff_status as enum ('active', 'inactive');
create type public.order_type as enum ('prescription', 'frames', 'repair');
create type public.order_status as enum (
  'pending', 'in_progress', 'ready', 'delivered', 'cancelled'
);
create type public.payment_state as enum ('unpaid', 'partial', 'paid', 'refunded');
create type public.eye_side as enum ('right', 'left');
create type public.stock_kind as enum ('frame', 'lens', 'accessory', 'other');
create type public.order_item_kind as enum ('frame', 'lens', 'service', 'other');

-- ---------------------------------------------------------------------------
-- 2. Branches, staff, shifts
-- ---------------------------------------------------------------------------
create table public.branches (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text,
  phone text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- One row per Supabase auth user who works in the store.
create table public.staff (
  id uuid primary key references auth.users (id) on delete cascade,
  branch_id uuid references public.branches (id) on delete set null,
  name text not null,
  phone text,
  role public.staff_role not null default 'employee',
  salary numeric(12, 2) check (salary is null or salary >= 0),
  shift text,                                  -- free text, e.g. '17:00-05:00'
  status public.staff_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index staff_branch_idx on public.staff (branch_id);

create table public.shifts (
  id uuid primary key default gen_random_uuid(),
  employee_id uuid not null references public.staff (id) on delete cascade,
  branch_id uuid references public.branches (id) on delete set null,
  start_time timestamptz not null default now(),
  end_time timestamptz,
  starting_cash numeric(12, 2) not null default 0 check (starting_cash >= 0),
  closing_balance numeric(12, 2)
    check (closing_balance is null or closing_balance >= 0),
  notes text,
  created_at timestamptz not null default now(),
  check (end_time is null or end_time >= start_time)
);
create index shifts_employee_idx on public.shifts (employee_id, start_time desc);

-- ---------------------------------------------------------------------------
-- 3. Stock: items, frame details, batches, price history
-- ---------------------------------------------------------------------------
-- Frames, lenses and accessories share one table so stock is counted in one
-- place; the frame-specific fields live in public.frames.
create table public.stock_items (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  kind public.stock_kind not null default 'frame',
  category text,
  quantity integer not null default 0 check (quantity >= 0),
  unit_cost numeric(12, 2) not null default 0 check (unit_cost >= 0),
  sale_price numeric(12, 2) not null default 0 check (sale_price >= 0),
  reorder_level integer not null default 0 check (reorder_level >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index stock_items_kind_idx on public.stock_items (kind, category);

create table public.frames (
  stock_item_id uuid primary key
    references public.stock_items (id) on delete cascade,
  brand text,
  model text,
  color text,
  size text,                                   -- e.g. '52-18-140'
  material text
);

create table public.stock_batches (
  id uuid primary key default gen_random_uuid(),
  stock_item_id uuid not null
    references public.stock_items (id) on delete cascade,
  batch_code text,
  quantity_received integer not null check (quantity_received > 0),
  quantity_remaining integer not null check (quantity_remaining >= 0),
  unit_cost numeric(12, 2) not null default 0 check (unit_cost >= 0),
  supplier text,
  received_at date not null default current_date,
  notes text,
  created_at timestamptz not null default now(),
  check (quantity_remaining <= quantity_received)
);
create index stock_batches_item_idx on public.stock_batches (stock_item_id);

-- Append-only price history. The app also writes the current price back to
-- public.stock_items; this table keeps the trail.
create table public.price_records (
  id uuid primary key default gen_random_uuid(),
  stock_item_id uuid not null
    references public.stock_items (id) on delete cascade,
  unit_cost numeric(12, 2) check (unit_cost is null or unit_cost >= 0),
  sale_price numeric(12, 2) not null check (sale_price >= 0),
  effective_from date not null default current_date,
  note text,
  created_by uuid references public.staff (id) on delete set null,
  created_at timestamptz not null default now()
);
create index price_records_item_idx
  on public.price_records (stock_item_id, effective_from desc);

-- ---------------------------------------------------------------------------
-- 4. Orders
-- ---------------------------------------------------------------------------
create table public.orders (
  id uuid primary key default gen_random_uuid(),
  order_no bigint generated always as identity unique,
  branch_id uuid references public.branches (id) on delete set null,
  customer_name text not null,
  customer_phone text,
  type public.order_type not null default 'prescription',
  notes text,
  status public.order_status not null default 'pending',
  subtotal numeric(12, 2) not null default 0 check (subtotal >= 0),
  discount numeric(12, 2) not null default 0 check (discount >= 0),
  total numeric(12, 2) not null default 0 check (total >= 0),
  payment_state public.payment_state not null default 'unpaid',
  amount_paid numeric(12, 2) not null default 0 check (amount_paid >= 0),
  created_by uuid not null default auth.uid() references public.staff (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index orders_created_by_idx
  on public.orders (created_by, created_at desc);
create index orders_status_idx on public.orders (status);

create table public.order_items (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  kind public.order_item_kind not null default 'other',
  stock_item_id uuid references public.stock_items (id) on delete set null,
  description text,
  quantity integer not null default 1 check (quantity > 0),
  unit_price numeric(12, 2) not null default 0 check (unit_price >= 0),
  line_total numeric(12, 2) generated always as (quantity * unit_price) stored,
  created_at timestamptz not null default now()
);
create index order_items_order_idx on public.order_items (order_id);

-- One row per eye. The reading addition ("ADD" on a prescription) is stored as
-- add_power because ADD is a SQL keyword.
create table public.lens_prescriptions (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null references public.orders (id) on delete cascade,
  eye public.eye_side not null,
  sph numeric(5, 2),
  cyl numeric(5, 2),
  axis smallint check (axis is null or (axis >= 0 and axis <= 180)),
  add_power numeric(5, 2),
  pd numeric(5, 2) check (pd is null or pd > 0),
  created_at timestamptz not null default now(),
  unique (order_id, eye)
);

create table public.repairs (
  id uuid primary key default gen_random_uuid(),
  order_id uuid not null unique
    references public.orders (id) on delete cascade,
  glasses_type text not null,
  delivery_date date,
  fault text,
  notes text,
  created_at timestamptz not null default now()
);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  branch_id uuid references public.branches (id) on delete set null,
  category text not null,
  description text,
  amount numeric(12, 2) not null check (amount > 0),
  expense_date date not null default current_date,
  entered_by uuid not null default auth.uid() references public.staff (id),
  created_at timestamptz not null default now()
);
create index expenses_date_idx on public.expenses (expense_date desc);

-- ---------------------------------------------------------------------------
-- 5. Triggers: updated_at, and keeping order money consistent
-- ---------------------------------------------------------------------------
create or replace function public.touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger staff_touch
  before update on public.staff
  for each row execute function public.touch_updated_at();

create trigger orders_touch
  before update on public.orders
  for each row execute function public.touch_updated_at();

create trigger stock_items_touch
  before update on public.stock_items
  for each row execute function public.touch_updated_at();

-- total = subtotal - discount, never below zero.
create or replace function public.set_order_total()
returns trigger
language plpgsql
as $$
begin
  new.total := greatest(new.subtotal - new.discount, 0);
  return new;
end;
$$;

create trigger orders_set_total
  before insert or update of subtotal, discount on public.orders
  for each row execute function public.set_order_total();

-- Recalculate the order subtotal whenever its items change. Security definer
-- so the write lands even though the employee's policy covers the order row
-- they own rather than these columns directly.
create or replace function public.recalc_order_subtotal()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  target_order uuid;
  new_subtotal numeric(12, 2);
begin
  if tg_op = 'DELETE' then
    target_order := old.order_id;
  else
    target_order := new.order_id;
  end if;

  select coalesce(sum(line_total), 0)
    into new_subtotal
    from public.order_items
   where order_id = target_order;

  update public.orders
     set subtotal = new_subtotal
   where id = target_order;

  return null;
end;
$$;

create trigger order_items_recalc
  after insert or update or delete on public.order_items
  for each row execute function public.recalc_order_subtotal();

-- ---------------------------------------------------------------------------
-- 6. Role helpers (security definer so they read staff without recursing
--    through the staff policies)
-- ---------------------------------------------------------------------------
create or replace function public.is_active_staff()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
      from public.staff s
     where s.id = auth.uid()
       and s.status = 'active'
  );
$$;

create or replace function public.is_supervisor()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
      from public.staff s
     where s.id = auth.uid()
       and s.status = 'active'
       and s.role = 'supervisor'
  );
$$;

-- True when the caller may see this order: their own, or any as supervisor.
create or replace function public.can_access_order(target_order uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
      from public.orders o
     where o.id = target_order
       and (o.created_by = auth.uid() or public.is_supervisor())
  );
$$;

-- ---------------------------------------------------------------------------
-- 7. Row level security
-- ---------------------------------------------------------------------------
alter table public.branches enable row level security;
alter table public.staff enable row level security;
alter table public.shifts enable row level security;
alter table public.stock_items enable row level security;
alter table public.frames enable row level security;
alter table public.stock_batches enable row level security;
alter table public.price_records enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.lens_prescriptions enable row level security;
alter table public.repairs enable row level security;
alter table public.expenses enable row level security;

-- branches: every active staff member reads, a supervisor writes
create policy branches_select_staff on public.branches
  for select to authenticated
  using (public.is_active_staff());

create policy branches_write_supervisor on public.branches
  for all to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

-- staff: you see yourself; a supervisor sees and manages everyone
create policy staff_select_self_or_supervisor on public.staff
  for select to authenticated
  using (id = auth.uid() or public.is_supervisor());

create policy staff_insert_supervisor on public.staff
  for insert to authenticated
  with check (public.is_supervisor());

create policy staff_update_supervisor on public.staff
  for update to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

create policy staff_delete_supervisor on public.staff
  for delete to authenticated
  using (public.is_supervisor());

-- shifts: your own, or all as supervisor
create policy shifts_select_own_or_supervisor on public.shifts
  for select to authenticated
  using (employee_id = auth.uid() or public.is_supervisor());

create policy shifts_insert_own_or_supervisor on public.shifts
  for insert to authenticated
  with check (employee_id = auth.uid() or public.is_supervisor());

create policy shifts_update_own_or_supervisor on public.shifts
  for update to authenticated
  using (employee_id = auth.uid() or public.is_supervisor())
  with check (employee_id = auth.uid() or public.is_supervisor());

create policy shifts_delete_supervisor on public.shifts
  for delete to authenticated
  using (public.is_supervisor());

-- stock: every active staff member reads, a supervisor writes
create policy stock_items_select_staff on public.stock_items
  for select to authenticated
  using (public.is_active_staff());

create policy stock_items_write_supervisor on public.stock_items
  for all to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

create policy frames_select_staff on public.frames
  for select to authenticated
  using (public.is_active_staff());

create policy frames_write_supervisor on public.frames
  for all to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

create policy stock_batches_select_staff on public.stock_batches
  for select to authenticated
  using (public.is_active_staff());

create policy stock_batches_write_supervisor on public.stock_batches
  for all to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

create policy price_records_select_staff on public.price_records
  for select to authenticated
  using (public.is_active_staff());

create policy price_records_write_supervisor on public.price_records
  for all to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

-- orders: an employee sees and updates their own; a supervisor sees all
create policy orders_select_own_or_supervisor on public.orders
  for select to authenticated
  using (created_by = auth.uid() or public.is_supervisor());

create policy orders_insert_as_self on public.orders
  for insert to authenticated
  with check (created_by = auth.uid());

create policy orders_update_own_or_supervisor on public.orders
  for update to authenticated
  using (created_by = auth.uid() or public.is_supervisor())
  with check (created_by = auth.uid() or public.is_supervisor());

create policy orders_delete_supervisor on public.orders
  for delete to authenticated
  using (public.is_supervisor());

-- order children follow the parent order's visibility
create policy order_items_select on public.order_items
  for select to authenticated
  using (public.can_access_order(order_id));

create policy order_items_insert on public.order_items
  for insert to authenticated
  with check (public.can_access_order(order_id));

create policy order_items_update on public.order_items
  for update to authenticated
  using (public.can_access_order(order_id))
  with check (public.can_access_order(order_id));

create policy order_items_delete on public.order_items
  for delete to authenticated
  using (public.can_access_order(order_id));

create policy lens_prescriptions_select on public.lens_prescriptions
  for select to authenticated
  using (public.can_access_order(order_id));

create policy lens_prescriptions_insert on public.lens_prescriptions
  for insert to authenticated
  with check (public.can_access_order(order_id));

create policy lens_prescriptions_update on public.lens_prescriptions
  for update to authenticated
  using (public.can_access_order(order_id))
  with check (public.can_access_order(order_id));

create policy lens_prescriptions_delete on public.lens_prescriptions
  for delete to authenticated
  using (public.can_access_order(order_id));

create policy repairs_select on public.repairs
  for select to authenticated
  using (public.can_access_order(order_id));

create policy repairs_insert on public.repairs
  for insert to authenticated
  with check (public.can_access_order(order_id));

create policy repairs_update on public.repairs
  for update to authenticated
  using (public.can_access_order(order_id))
  with check (public.can_access_order(order_id));

create policy repairs_delete on public.repairs
  for delete to authenticated
  using (public.can_access_order(order_id));

-- expenses: an employee sees and records their own; a supervisor sees all
create policy expenses_select_own_or_supervisor on public.expenses
  for select to authenticated
  using (entered_by = auth.uid() or public.is_supervisor());

create policy expenses_insert_as_self on public.expenses
  for insert to authenticated
  with check (entered_by = auth.uid());

create policy expenses_update_supervisor on public.expenses
  for update to authenticated
  using (public.is_supervisor())
  with check (public.is_supervisor());

create policy expenses_delete_supervisor on public.expenses
  for delete to authenticated
  using (public.is_supervisor());

-- ---------------------------------------------------------------------------
-- 8. Grants. Supabase's API roles reach these tables only through RLS.
--    The anon role gets nothing: the app always requires a signed-in staff
--    account.
-- ---------------------------------------------------------------------------
revoke all on public.branches, public.staff, public.shifts,
  public.stock_items, public.frames, public.stock_batches,
  public.price_records, public.orders, public.order_items,
  public.lens_prescriptions, public.repairs, public.expenses
  from anon;

grant select, insert, update, delete on
  public.branches, public.staff, public.shifts,
  public.stock_items, public.frames, public.stock_batches,
  public.price_records, public.orders, public.order_items,
  public.lens_prescriptions, public.repairs, public.expenses
  to authenticated;

grant usage, select on all sequences in schema public to authenticated;

-- ---------------------------------------------------------------------------
-- 9. Bootstrap (run by hand, once per person, in the SQL editor)
--
--   insert into public.branches (name) values ('Main branch');
--
--   -- after creating the user in Authentication > Users:
--   insert into public.staff (id, name, role, shift, salary)
--   values ('<auth user uuid>', 'Owner', 'supervisor', '09:00-17:00', 0);
--
-- A staff row is required: the policies check it, and orders.created_by
-- points at it. Without one the app signs in but sees nothing.
-- ---------------------------------------------------------------------------
