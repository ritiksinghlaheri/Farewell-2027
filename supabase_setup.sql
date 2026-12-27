-- Farewell 2027 schema. Run once in Supabase SQL Editor.
-- Review existing tables before running. This script uses new v2 table/function names.
create extension if not exists pgcrypto;

create table if not exists public.farewell_event_v2 (
  id boolean primary key default true check (id),
  event_name text not null default 'Farewell 2027',
  event_date date not null default '2027-01-04',
  ticket_price_paise integer not null default 320000 check(ticket_price_paise > 0),
  capacity integer not null default 100 check(capacity > 0)
);
insert into public.farewell_event_v2(id) values(true) on conflict(id) do nothing;

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  guest_name text not null,
  guest_phone text not null,
  guest_email text,
  quantity integer not null check(quantity between 1 and 4),
  payment_reference text,
  status text not null default 'pending' check(status in ('pending','approved','rejected')),
  created_at timestamptz not null default now()
);
create table if not exists public.farewell_tickets_v2 (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  ticket_code text not null unique default upper(encode(gen_random_bytes(8),'hex')),
  checked_in_at timestamptz,
  created_at timestamptz not null default now()
);
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'admin' check(role='admin')
);

alter table public.bookings enable row level security;
alter table public.farewell_tickets_v2 enable row level security;
alter table public.admin_users enable row level security;
alter table public.farewell_event_v2 enable row level security;

drop policy if exists "Admins read bookings" on public.bookings;
create policy "Admins read bookings" on public.bookings for select to authenticated
using (exists(select 1 from public.admin_users a where a.user_id=auth.uid() and a.role='admin'));
drop policy if exists "Admins read tickets" on public.farewell_tickets_v2;
create policy "Admins read tickets" on public.farewell_tickets_v2 for select to authenticated
using (exists(select 1 from public.admin_users a where a.user_id=auth.uid() and a.role='admin'));
drop policy if exists "Admins read own admin row" on public.admin_users;
create policy "Admins read own admin row" on public.admin_users for select to authenticated using(user_id=auth.uid());
drop policy if exists "Public reads event settings" on public.farewell_event_v2;
create policy "Public reads event settings" on public.farewell_event_v2 for select to anon,authenticated using(true);

create or replace function public.create_farewell_booking_v2(
 p_guest_name text,p_guest_phone text,p_guest_email text,p_quantity integer,p_payment_reference text default null
) returns uuid language plpgsql security definer set search_path=public as $$
declare v_id uuid; v_used integer; v_capacity integer;
begin
 if length(trim(coalesce(p_guest_name,''))) not between 2 and 100 then raise exception 'Enter a valid guest name'; end if;
 if length(trim(coalesce(p_guest_phone,''))) not between 8 and 20 then raise exception 'Enter a valid phone number'; end if;
 if p_quantity not between 1 and 4 then raise exception 'Quantity must be between 1 and 4'; end if;
 select capacity into v_capacity from farewell_event_v2 where id=true for update;
 select coalesce(sum(quantity),0) into v_used from bookings where status in ('pending','approved');
 if v_used+p_quantity>v_capacity then raise exception 'Not enough passes remaining'; end if;
 insert into bookings(guest_name,guest_phone,guest_email,quantity,payment_reference)
 values(trim(p_guest_name),trim(p_guest_phone),nullif(trim(p_guest_email),''),p_quantity,nullif(trim(p_payment_reference),'')) returning id into v_id;
 return v_id;
end $$;
revoke all on function public.create_farewell_booking_v2(text,text,text,integer,text) from public;
grant execute on function public.create_farewell_booking_v2(text,text,text,integer,text) to anon,authenticated;

create or replace function public.admin_approve_farewell_booking_v2(p_booking_id uuid)
returns text language plpgsql security definer set search_path=public as $$
declare v_qty integer; v_status text; v_code text;
begin
 if not exists(select 1 from admin_users where user_id=auth.uid() and role='admin') then raise exception 'Admin access required'; end if;
 select quantity,status into v_qty,v_status from bookings where id=p_booking_id for update;
 if not found then raise exception 'Booking not found'; end if;
 if v_status<>'pending' then raise exception 'Booking is not pending'; end if;
 update bookings set status='approved' where id=p_booking_id;
 for i in 1..v_qty loop insert into farewell_tickets_v2(booking_id) values(p_booking_id) returning ticket_code into v_code; end loop;
 return 'Approved; tickets created';
end $$;
revoke all on function public.admin_approve_farewell_booking_v2(uuid) from public;
grant execute on function public.admin_approve_farewell_booking_v2(uuid) to authenticated;

create or replace function public.check_in_farewell_ticket_v2(p_ticket_code text)
returns text language plpgsql security definer set search_path=public as $$
declare v_id uuid;
begin
 if not exists(select 1 from admin_users where user_id=auth.uid() and role='admin') then raise exception 'Admin access required'; end if;
 update farewell_tickets_v2 set checked_in_at=now() where ticket_code=upper(trim(p_ticket_code)) and checked_in_at is null returning id into v_id;
 if v_id is null then raise exception 'Ticket not found or already checked in'; end if;
 return 'Valid ticket — checked in';
end $$;
revoke all on function public.check_in_farewell_ticket_v2(text) from public;
grant execute on function public.check_in_farewell_ticket_v2(text) to authenticated;
