-- Roommate Match database. Run once in Supabase: SQL Editor > New query > paste > Run.
-- The class code is fixed. The page sends it for every new entry.

create extension if not exists pgcrypto with schema extensions;

create table public.settings (class_code text not null);
insert into public.settings values ('SPJ-023');

create table public.profiles (
  roll         text primary key check (roll ~ '^[0-9]{3}$'),
  gender       text not null check (gender in ('M','F')),
  pin_hash     text not null,
  passcode     text,                             -- readable copy for the admin; never returned by any function
  data         jsonb not null,
  wants        text,            -- roll number this person asked to room with
  leave_pair   boolean not null default false,   -- paired, and asked to undo it
  declined     text[] not null default '{}',     -- roll numbers whose requests this person declined
  fails        int not null default 0,           -- wrong passcodes in a row
  locked_until timestamptz,
  updated_date date not null default ((now() at time zone 'Asia/Kolkata')::date),     -- last save, India date
  updated_time time(0) not null default ((now() at time zone 'Asia/Kolkata')::time(0)), -- last save, India time
  login_count  int not null default 0,           -- times this person signed in (a sign-in, not a page refresh)
  update_count int not null default 0,           -- times they saved their details after the first submit
  is_admin     boolean not null default false    -- true = sees the Admin tab. Set it in Table Editor > profiles
);

-- No policies on purpose: the website cannot read or write the tables directly.
alter table public.settings enable row level security;
alter table public.profiles enable row level security;

-- Checks a passcode; 5 wrong tries lock that roll number for 15 minutes. While locked,
-- even the right passcode is refused and anyone signed in is signed out by the page.
create function public.rm_check(p_roll text, p_pin text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare r profiles; wait constant text := 'Too many wrong tries. This Roll No is locked for 15 minutes.';
begin
  select * into r from profiles where roll = upper(trim(p_roll)) for update;
  if not found then return 'No entry for that roll number and passcode.'; end if;
  if r.locked_until > now() then return wait; end if;
  if r.pin_hash = crypt(p_pin, r.pin_hash) then
    update profiles set fails = 0, locked_until = null, passcode = p_pin where roll = r.roll;
    return null;
  end if;
  update profiles set
    fails = case when fails >= 4 then 0 else fails + 1 end,
    locked_until = case when fails >= 4 then now() + interval '15 minutes' end
  where roll = r.roll;
  return case when r.fails >= 4 then wait else 'No entry for that roll number and passcode.' end;
end $$;

-- Out of the pool means: ticked "I already have a roommate", two people who chose each other,
-- or named as the roommate of someone who ticked it.
create function public.rm_is_locked(p_roll text) returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from profiles p where p.roll = p_roll and (
    coalesce(p.data->>'taken', '') = 'true'
    or exists(select 1 from profiles o where o.roll = p.wants and o.wants = p.roll)
    or exists(select 1 from profiles t where t.roll <> p.roll and coalesce(t.data->>'taken', '') = 'true'
              and t.data->'mate'->>'roll' = p.roll)));
$$;

-- Checks the roommate named by someone who ticked "I already have a roommate". Null means fine.
create function public.rm_mate_error(p_roll text, p_gender text, p_data jsonb) returns text
language sql stable security definer set search_path = public as $$
  select case
    when coalesce(p_data->>'taken', '') <> 'true' then null
    when length(trim(coalesce(p_data->'mate'->>'n', ''))) = 0
         or coalesce(p_data->'mate'->>'roll', '') !~ '^[0-9]{3}$'
         or p_data->'mate'->>'roll' = p_roll then 'Enter your roommate''s name and a different 3-digit Roll No.'
    when exists(select 1 from profiles o where o.roll = p_data->'mate'->>'roll' and o.gender <> p_gender) then 'Rooms are same-gender.'
    when exists(select 1 from profiles o where o.roll = p_data->'mate'->>'roll' and (
           exists(select 1 from profiles w where w.roll = o.wants and w.wants = o.roll and w.roll <> p_roll)
           or exists(select 1 from profiles t where t.roll <> p_roll and t.data->>'taken' = 'true' and t.data->'mate'->>'roll' = o.roll)))
         then 'That person already has a roommate.'
  end
$$;

-- Creates an entry (needs the class code) or updates your own (needs your passcode).
create function public.rm_submit(p_roll text, p_pin text, p_class text, p_data jsonb) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare k text := upper(trim(p_roll)); g text; err text;
begin
  perform pg_advisory_xact_lock(727272);   -- same lock as rm_match
  if coalesce(k, '') !~ '^[0-9]{3}$' or p_data is null or length(p_data::text) > 8000 then
    return jsonb_build_object('error', 'That entry is not valid.');
  end if;
  if exists(select 1 from jsonb_each_text(p_data) e where e.key in ('n','age','town','lang','work','exp','co') and length(e.value) > 1000)
     or length(p_data->'x'->>'note') > 1000
     or exists(select 1 from jsonb_path_query(p_data, '$.x.teams.*') t where length(t #>> '{}') > 1000) then
    return jsonb_build_object('error', 'Keep each answer under 1,000 characters.');
  end if;
  -- text fields must be text, so a hand-made request cannot store an object where a name belongs
  if exists(select 1 from jsonb_each(p_data) e where e.key in ('n','g','age','dob','town','lang','work','exp','co','div','roll')
              and jsonb_typeof(e.value) not in ('string', 'null'))
     or jsonb_typeof(p_data->'x'->'note') not in ('string', 'null')
     or jsonb_typeof(p_data->'mate'->'n') not in ('string', 'null')
     or jsonb_typeof(p_data->'mate'->'roll') not in ('string', 'null')
     or exists(select 1 from jsonb_path_query(p_data, '$.x.teams.*') t where jsonb_typeof(t) <> 'string') then
    return jsonb_build_object('error', 'That entry is not valid.');
  end if;
  select gender into g from profiles where roll = k;
  if found then
    err := rm_check(k, p_pin);
    if err is not null then
      return jsonb_build_object('error', case when err like 'Too many%' then err
        else 'This roll number is already registered. Sign in with its passcode to edit it.' end);
    end if;
    err := rm_mate_error(k, g, p_data);
    if err is not null then return jsonb_build_object('error', err); end if;
    -- gender is fixed after the first submission
    update profiles set data = p_data || jsonb_build_object('roll', k, 'g', g), updated_date = (now() at time zone 'Asia/Kolkata')::date, updated_time = (now() at time zone 'Asia/Kolkata')::time(0), update_count = update_count + 1 where roll = k;
  else
    if p_class is distinct from (select class_code from settings limit 1) then
      return jsonb_build_object('error', 'Wrong class code.');
    end if;
    g := p_data->>'g';
    if g is null or g not in ('M','F') then return jsonb_build_object('error', 'Choose your gender.'); end if;
    if length(coalesce(p_pin, '')) < 6 then return jsonb_build_object('error', 'Use a passcode of 6 or more characters.'); end if;
    err := rm_mate_error(k, g, p_data);
    if err is not null then return jsonb_build_object('error', err); end if;
    -- Roll No 167 is the first organiser. Later organisers are made by ticking is_admin in the Table Editor.
    insert into profiles (roll, gender, pin_hash, passcode, data, is_admin)
    values (k, g, crypt(p_pin, gen_salt('bf')), p_pin, p_data || jsonb_build_object('roll', k, 'g', g), k = '167');
  end if;
  -- ticking "I already have a roommate" drops open requests to and from you (a recorded pair stays)
  if coalesce(p_data->>'taken', '') = 'true'
     and not exists(select 1 from profiles a join profiles b on b.roll = a.wants and b.wants = a.roll where a.roll = k) then
    update profiles set wants = null where roll = k or wants = k;
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- Your own entry, your requests, your roomie, and people of the same gender still in the pool.
-- p_login is true only for a real sign-in, so tab switches and background refreshes are not counted.
create function public.rm_load(p_roll text, p_pin text, p_login boolean default false) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare k text := upper(trim(p_roll)); err text;
begin
  err := rm_check(k, p_pin);
  if err is not null then return jsonb_build_object('error', err); end if;
  if p_login then update profiles set login_count = login_count + 1 where roll = k; end if;
  return jsonb_build_object(
    'me',      (select data from profiles where roll = k),
    'admin',   coalesce((select is_admin from profiles where roll = k), false),
    'wants',   (select wants from profiles where roll = k),
    'partner', (select jsonb_build_object('n', o.data->>'n', 'roll', o.roll, 'data', o.data, 'asked', m.leave_pair, 'theirs', o.leave_pair)
                from profiles m join profiles o on o.roll = m.wants and o.wants = m.roll where m.roll = k),
    'incoming', coalesce((select jsonb_agg(roll) from profiles where wants = k and not rm_is_locked(roll)), '[]'::jsonb),
    'declinedby', coalesce((select jsonb_agg(roll) from profiles where k = any(declined)), '[]'::jsonb),
    'claimedby', coalesce((select jsonb_agg(jsonb_build_object('n', t.data->>'n', 'roll', t.roll)) from profiles t
                where t.roll <> k and coalesce(t.data->>'taken', '') = 'true' and t.data->'mate'->>'roll' = k), '[]'::jsonb),
    'pool',    coalesce((select jsonb_agg(o.data) from profiles o, profiles m
                where m.roll = k and o.roll <> k and o.gender = m.gender and not rm_is_locked(o.roll)), '[]'::jsonb));
end $$;

-- Pick someone (sends a request; picking them back accepts), withdraw your request, decline one,
-- or ask to undo a pairing. One request at a time, and nobody can ask again after being declined.
-- A pairing ends only once BOTH partners have asked.
create function public.rm_match(p_roll text, p_pin text, p_other text, p_action text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare k text := upper(trim(p_roll)); o text := trim(p_other); w text; err text;
begin
  perform pg_advisory_xact_lock(727272);   -- one change at a time, so nobody gets two roomies
  err := rm_check(k, p_pin);
  if err is not null then return jsonb_build_object('error', err); end if;
  select b.roll into w from profiles a join profiles b on b.roll = a.wants and b.wants = a.roll where a.roll = k;
  if p_action = 'withdraw' then
    if w is not null then
      return jsonb_build_object('error', 'They have already accepted. You are now roomies.');
    end if;
    update profiles set wants = null where roll = k;
  elsif p_action = 'cancel' then
    if w is null then
      return jsonb_build_object('error', 'You are not paired.');
    else
      update profiles set leave_pair = true where roll = k;
      if (select leave_pair from profiles where roll = w) then
        update profiles set wants = null, leave_pair = false where roll in (k, w);
      end if;
    end if;
  elsif p_action = 'deny' then              -- "that is not right": undo someone's claim that you are their roommate
    update profiles set data = data - 'taken' - 'mate'
    where roll = o and coalesce(data->>'taken', '') = 'true' and data->'mate'->>'roll' = k;
  elsif p_action = 'stay' then              -- take back your request to undo
    update profiles set leave_pair = false where roll = k;
  elsif p_action = 'decline' then
    update profiles set wants = null where roll = o and wants = k and not rm_is_locked(k);
    if found then
      update profiles set declined = array_append(array_remove(declined, o), o) where roll = k;
    end if;
  elsif p_action = 'pick' then
    if not exists(select 1 from profiles a, profiles b
                  where a.roll = k and b.roll = o and k <> o and a.gender = b.gender) then
      return jsonb_build_object('error', 'That person is not available.');
    end if;
    if rm_is_locked(k) or rm_is_locked(o) then
      return jsonb_build_object('error', 'One of you already has a roomie.');
    end if;
    if exists(select 1 from profiles where roll = k and wants <> o) then
      return jsonb_build_object('error', 'You already have a request out. You cannot pick anyone else.');
    end if;
    if exists(select 1 from profiles where roll = o and k = any(declined) and wants is distinct from k) then
      return jsonb_build_object('error', 'They declined your request, so you cannot ask again.');
    end if;
    update profiles set wants = o, leave_pair = false, declined = array_remove(declined, o) where roll = k;
    if exists(select 1 from profiles where roll = o and wants = k) then   -- accepted
      update profiles set leave_pair = false where roll in (k, o);
      update profiles set wants = null where wants in (k, o) and roll not in (k, o);
    end if;
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- Deleting an entry drops requests and pairings that point to it, so whoever
-- registers that roll number next cannot inherit them.
create function public.rm_forget() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  update profiles set wants = null, leave_pair = false where wants = old.roll;
  update profiles set declined = array_remove(declined, old.roll) where old.roll = any(declined);
  return old;
end $$;
create trigger profiles_forget after delete on public.profiles
  for each row execute function public.rm_forget();

-- The public Roomies page: names, roll numbers and gender of each pair. No answers or reasons.
-- Pairs come from two people who chose each other, or from someone who named their roommate; each pair shows once.
create function public.rm_board() returns jsonb
language sql stable security definer set search_path = public as $$
  with raw as (
    select a.roll ar, a.gender g, b.roll br
      from profiles a join profiles b on b.roll = a.wants and b.wants = a.roll where a.roll < b.roll
    union
    select a.roll, a.gender, a.data->'mate'->>'roll' from profiles a
      where a.data->>'taken' = 'true' and a.data->'mate'->>'roll' ~ '^[0-9]{3}$'
    union
    select a.roll, a.gender, null::text from profiles a
      where a.data->>'taken' = 'true' and coalesce(a.data->'mate'->>'roll', '') !~ '^[0-9]{3}$'
  ), one as (
    select distinct on (least(ar, coalesce(br, ar)), greatest(ar, coalesce(br, ar))) ar, g, br from raw
    order by least(ar, coalesce(br, ar)), greatest(ar, coalesce(br, ar)), ar
  )
  select coalesce(jsonb_agg(jsonb_build_object(
           'n', coalesce(a.data->>'n', ''), 'roll', one.ar, 'g', one.g,
           'mate', case when one.br is not null then jsonb_build_object(
                     'n', coalesce((select p.data->>'n' from profiles p where p.roll = one.br), a.data->'mate'->>'n', ''),
                     'roll', one.br) end)
         order by one.ar), '[]'::jsonb)
  from one join profiles a on a.roll = one.ar;
$$;

-- Organisers only: the About you answers of everyone (no habits, no passcodes, no dates of birth).
-- Refuses any Roll No whose is_admin is not true, and an organiser still needs the passcode.
create function public.rm_admin(p_roll text, p_pin text) returns jsonb
language plpgsql security definer set search_path = public, extensions as $$
declare k text := upper(trim(p_roll)); err text;
begin
  if not exists(select 1 from profiles where roll = k and is_admin) then
    return jsonb_build_object('error', 'Not allowed.');
  end if;
  err := rm_check(k, p_pin);
  if err is not null then return jsonb_build_object('error', err); end if;
  return coalesce((select jsonb_agg(jsonb_build_object(
      'n', data->>'n', 'g', gender, 'div', data->>'div', 'roll', roll,
      'taken', coalesce(data->>'taken', '') = 'true',
      'x', jsonb_build_object('hob', data->'x'->'hob', 'free', data->'x'->'free', 'during', data->'x'->'during',
                              'leagues', data->'x'->'leagues', 'teams', data->'x'->'teams', 'post', data->'x'->'post'))
      order by roll) from profiles), '[]'::jsonb);
end $$;

revoke execute on function public.rm_mate_error(text,text,jsonb) from public, anon, authenticated;
revoke execute on function public.rm_forget() from public, anon, authenticated;
revoke execute on function public.rm_check(text,text) from public, anon, authenticated;
revoke execute on function public.rm_is_locked(text) from public, anon, authenticated;
grant execute on function public.rm_submit(text,text,text,jsonb) to anon;
revoke execute on function public.rm_load(text,text,boolean) from public, authenticated;
grant execute on function public.rm_load(text,text,boolean) to anon;
grant execute on function public.rm_match(text,text,text,text) to anon;
grant execute on function public.rm_board() to anon;
revoke execute on function public.rm_admin(text,text) from public, authenticated;
grant execute on function public.rm_admin(text,text) to anon;
