-- ---------------------------------------------------------------------------
-- 004_price_edit_delete.sql — editing and deleting a price record safely.
--
-- Editing a price is an UPDATE on stock_items plus a new price_records row, so
-- the old price stays in the history. Deleting needs two guarantees:
--   1. a supervisor is allowed to update and delete stock_items / price_records
--      (the policies from schema.sql already say so; this re-states them so a
--      project that drifted is put right),
--   2. an item that was ever sold or received cannot be deleted, because its
--      stock movements would be erased with it (their foreign key cascades).
--      The app blocks it first with an Arabic message; this is the backstop.
--
-- Additive, no policy loosened for anon, safe to re-run.
-- ---------------------------------------------------------------------------

-- 1. Policies: supervisor-only writes, exactly as schema.sql has them.
drop policy if exists stock_items_write_supervisor on public.stock_items;
create policy stock_items_write_supervisor on public.stock_items
  for all using (public.is_supervisor())
  with check (public.is_supervisor());

drop policy if exists price_records_write_supervisor on public.price_records;
create policy price_records_write_supervisor on public.price_records
  for all using (public.is_supervisor())
  with check (public.is_supervisor());

-- 2. Stock movements must survive their item: restrict instead of cascade.
do $$
declare
  v_constraint text;
begin
  select c.conname into v_constraint
  from pg_constraint c
  where c.conrelid = 'public.stock_movements'::regclass
    and c.contype = 'f'
    and pg_get_constraintdef(c.oid) like '%stock_item_id%';

  if v_constraint is not null then
    execute format(
      'alter table public.stock_movements drop constraint %I', v_constraint
    );
  end if;

  alter table public.stock_movements
    add constraint stock_movements_stock_item_id_fkey
    foreign key (stock_item_id) references public.stock_items (id)
    on delete restrict;
end $$;
