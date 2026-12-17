-- ---------------------------------------------------------------------------
-- 003_order_workflow.sql — order tracking, lens specification, stock movements.
--
-- Additive only: no column is dropped, no policy is loosened, anon still has
-- no grants. Run it in the Supabase dashboard (SQL editor) after 001/002.
-- Safe to re-run.
-- ---------------------------------------------------------------------------

-- 1. Order status: the workshop needs two states between "working on it" and
--    "ready". pending -> in_progress -> lab_ordered -> lab_received -> ready
--    -> delivered, with cancelled reachable at any point.
alter type public.order_status add value if not exists 'lab_ordered';
alter type public.order_status add value if not exists 'lab_received';

-- 2. The date the customer was promised.
alter table public.orders add column if not exists promised_at date;

-- 3. Lens specification, per order line (the lab works from the line, not
--    from a note on the order).
alter table public.order_items
  add column if not exists lens_type text,
  add column if not exists lens_index text,
  add column if not exists coating text,
  add column if not exists tint text;

-- 4. Stock movements: every change to a quantity leaves a row, so a sale can
--    be reversed by a return and the history stays auditable.
do $$
begin
  if not exists (
    select 1 from pg_type where typname = 'stock_movement_reason'
  ) then
    create type public.stock_movement_reason as enum (
      'sale', 'return', 'intake', 'adjustment'
    );
  end if;
end $$;

create table if not exists public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  stock_item_id uuid not null
    references public.stock_items (id) on delete cascade,
  delta integer not null check (delta <> 0),
  reason public.stock_movement_reason not null,
  order_id uuid references public.orders (id) on delete set null,
  note text,
  created_by uuid default auth.uid()
    references public.staff (id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists stock_movements_item_idx
  on public.stock_movements (stock_item_id, created_at desc);
create index if not exists stock_movements_order_idx
  on public.stock_movements (order_id);

-- 5. stock_items.quantity is the net of its movements. The function is
--    security definer because the person selling is an employee, and only a
--    supervisor may write stock_items directly: the trigger, not the user,
--    moves the quantity.
create or replace function public.apply_stock_movement()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.stock_items
     set quantity = greatest(0, quantity + new.delta)
   where id = new.stock_item_id;
  return new;
end $$;

drop trigger if exists stock_movements_apply on public.stock_movements;
create trigger stock_movements_apply
  after insert on public.stock_movements
  for each row execute function public.apply_stock_movement();

-- 6. RLS: any signed-in staff member reads the movements, and writes only
--    their own. Nobody deletes a movement; a mistake is corrected by another
--    movement with reason 'adjustment'.
alter table public.stock_movements enable row level security;

drop policy if exists stock_movements_select_staff on public.stock_movements;
create policy stock_movements_select_staff on public.stock_movements
  for select using (
    exists (select 1 from public.staff s where s.id = auth.uid())
  );

drop policy if exists stock_movements_insert_own on public.stock_movements;
create policy stock_movements_insert_own on public.stock_movements
  for insert with check (created_by = auth.uid());

-- 7. Grants, matching the other tables: nothing for anon.
revoke all on public.stock_movements from anon;
grant select, insert on public.stock_movements to authenticated;
