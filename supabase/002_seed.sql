-- ---------------------------------------------------------------------------
-- 002_seed.sql — the minimum a fresh project needs to be usable.
--
-- Run this once in the Supabase dashboard (SQL editor) against project
-- zxnjtupggcilavoixptn. It is NOT run by the app: creating auth users needs
-- the service role key, which the app never holds.
--
-- Sign-in rule the app uses (lib/app/supabase_config.dart):
--   email    = <pin>@basar.local
--   password = <pin>basar        (Supabase requires at least 6 characters)
-- So the PIN below is both the identity and the secret. Change the PINs before
-- the shop goes live, and treat them as kiosk codes, not real passwords.
--
-- Safe to re-run: every insert is guarded.
-- ---------------------------------------------------------------------------

-- 1. Branch ----------------------------------------------------------------
insert into public.branches (name, address)
select 'فرع سموحة', 'سموحة، الإسكندرية'
where not exists (select 1 from public.branches);

-- 2. Staff: one auth user per person, then the staff row that mirrors it ----
do $$
declare
  r record;
  v_user_id uuid;
  v_branch uuid;
begin
  select id into v_branch from public.branches order by created_at limit 1;

  for r in
    select * from (values
      ('1111', 'أحمد منصور', 'supervisor', 'مدير الفرع',        '09:00-17:00', 12000.00),
      ('2222', 'محمد السيد', 'employee',   'موظف مبيعات',       '17:00-01:00',  7500.00),
      ('3333', 'نورا خالد',  'employee',   'موظفة مبيعات',      '17:00-01:00',  7500.00)
    ) as t(pin, name, role, job_title, shift, salary)
  loop
    select id into v_user_id from auth.users where email = r.pin || '@basar.local';

    if v_user_id is null then
      v_user_id := gen_random_uuid();

      -- GoTrue reads these four token columns as text and errors with
      -- "Database error querying schema" on a password grant when they are
      -- NULL, so they are written as empty strings, not left to the default.
      insert into auth.users (
        instance_id, id, aud, role, email, encrypted_password,
        email_confirmed_at, created_at, updated_at,
        confirmation_token, recovery_token, email_change,
        email_change_token_new,
        raw_app_meta_data, raw_user_meta_data
      ) values (
        '00000000-0000-0000-0000-000000000000',
        v_user_id, 'authenticated', 'authenticated',
        r.pin || '@basar.local',
        crypt(r.pin || 'basar', gen_salt('bf')),
        now(), now(), now(),
        '', '', '', '',
        jsonb_build_object('provider', 'email', 'providers', array['email']),
        jsonb_build_object('name', r.name)
      );

      insert into auth.identities (
        id, user_id, identity_data, provider, provider_id,
        last_sign_in_at, created_at, updated_at
      ) values (
        gen_random_uuid(), v_user_id,
        jsonb_build_object('sub', v_user_id::text, 'email', r.pin || '@basar.local'),
        'email', v_user_id::text, now(), now(), now()
      );
    end if;

    insert into public.staff (id, branch_id, name, role, shift, salary, status)
    values (
      v_user_id, v_branch, r.name, r.role::public.staff_role,
      r.shift, r.salary, 'active'
    )
    on conflict (id) do update
      set name = excluded.name,
          role = excluded.role,
          shift = excluded.shift,
          salary = excluded.salary,
          branch_id = coalesce(public.staff.branch_id, excluded.branch_id);
  end loop;
end $$;

-- 2b. Repair: existing accounts created before the fix above --------------
-- Rows seeded by an older copy of this file can have NULL in the token
-- columns, which makes every password grant fail. Setting them to '' is the
-- fix, and it is safe to re-run.
update auth.users
set confirmation_token = coalesce(confirmation_token, ''),
    recovery_token = coalesce(recovery_token, ''),
    email_change = coalesce(email_change, ''),
    email_change_token_new = coalesce(email_change_token_new, '')
where email like '%@basar.local'
  and (confirmation_token is null
       or recovery_token is null
       or email_change is null
       or email_change_token_new is null);

-- 3. Stock: a handful of frames, lenses, services and an accessory ----------
insert into public.stock_items
  (code, name, kind, category, quantity, unit_cost, sale_price, reorder_level)
values
  ('FR-1001', 'إطار رجالي كلاسيك',      'frame',     'رجالي',   12,  450.00,  900.00, 5),
  ('FR-1002', 'إطار حريمي خفيف',        'frame',     'حريمي',    8,  520.00, 1100.00, 5),
  ('FR-1003', 'إطار أطفال مرن',         'frame',     'أطفال',    4,  300.00,  650.00, 5),
  ('LN-2001', 'عدسة سنجل فيجن',         'lens',      'عدسات',   40,  120.00,  350.00, 10),
  ('LN-2002', 'عدسة بلو كت',            'lens',      'عدسات',   25,  260.00,  650.00, 10),
  ('SV-3001', 'تركيب عدسات',            'other',     'خدمات',    0,    0.00,  100.00, 0),
  ('SV-3002', 'إصلاح إطار',             'other',     'خدمات',    0,    0.00,  150.00, 0),
  ('AC-4001', 'جراب نظارة',             'accessory', 'إكسسوارات', 30,  40.00,  120.00, 10)
on conflict (code) do nothing;

insert into public.frames (stock_item_id, brand, model, color, size, material)
select s.id, v.brand, v.model, v.color, v.size, v.material
from (values
  ('FR-1001', 'Ray-Ban', 'RB2140', 'أسود',   '50-22-145', 'أسيتات'),
  ('FR-1002', 'Titan',   'T-8821', 'بني',    '52-18-140', 'معدن'),
  ('FR-1003', 'Kids',    'K-100',  'أزرق',   '46-16-125', 'سيليكون')
) as v(code, brand, model, color, size, material)
join public.stock_items s on s.code = v.code
on conflict (stock_item_id) do nothing;

-- 4. An opening price record for everything that has a price ---------------
insert into public.price_records (stock_item_id, unit_cost, sale_price, note)
select s.id, s.unit_cost, s.sale_price, 'سعر افتتاحي'
from public.stock_items s
where s.sale_price > 0
  and not exists (
    select 1 from public.price_records p where p.stock_item_id = s.id
  );
