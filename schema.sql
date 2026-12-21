-- Sổ tiền trọ: chạy 1 lần trong Supabase > SQL Editor > New query > Run
-- Trước khi chạy: sửa 2 email ở cuối file thành email của mẹ và của bạn.

-- 1. Danh sách email được phép dùng sổ
create table if not exists public.members (
  email text primary key
);

-- 2. Cài đặt chung (chỉ 1 dòng): tên nhà trọ, giá điện, giá nước, tiền phòng, tên người thuê...
create table if not exists public.settings (
  id int primary key default 1 check (id = 1),
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 3. Số điện nước và tiền từng phòng mỗi tháng (mỗi phòng 1 dòng / tháng)
create table if not exists public.readings (
  month text not null check (month ~ '^\d{4}-\d{2}$'),   -- vd 2026-12
  room int not null check (room between 1 and 9),
  e_old numeric,            -- số điện tháng trước (chỉ lưu khi nhập tay hoặc đã chốt)
  e_new numeric,            -- số điện tháng này
  w_old numeric,
  w_new numeric,
  rent bigint,              -- tiền phòng tháng đó
  trash bigint,             -- tiền rác tháng đó
  e_price bigint,           -- giá điện tháng đó
  w_price bigint,           -- giá nước tháng đó
  paid boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (month, room)
);

-- Database tạo từ bản cũ (chưa có cột tiền rác): thêm cột
alter table public.readings add column if not exists trash bigint;

-- Người đang đăng nhập có trong danh sách members không
create or replace function public.is_member()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.members
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

-- Bật khóa theo dòng: không đăng nhập hoặc không có trong members thì không đọc, không sửa được gì
alter table public.members  enable row level security;
alter table public.settings enable row level security;
alter table public.readings enable row level security;

drop policy if exists "doc email cua minh" on public.members;
create policy "doc email cua minh" on public.members
  for select to authenticated
  using (lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));

drop policy if exists "thanh vien doc sua cai dat" on public.settings;
create policy "thanh vien doc sua cai dat" on public.settings
  for all to authenticated
  using (public.is_member()) with check (public.is_member());

drop policy if exists "thanh vien doc sua so lieu" on public.readings;
create policy "thanh vien doc sua so lieu" on public.readings
  for all to authenticated
  using (public.is_member()) with check (public.is_member());

-- Cấp quyền cho Data API: chỉ người đã đăng nhập (authenticated) mới chạm tới bảng,
-- khách chưa đăng nhập (anon) không có quyền gì. RLS ở trên vẫn lọc tiếp theo email.
-- (Cần khi tắt "Grant API access to new tables automatically" lúc tạo project.)
grant usage on schema public to authenticated;
grant select on public.members to authenticated;
grant select, insert, update on public.settings to authenticated;
grant select, insert, update on public.readings to authenticated;
revoke all on public.members, public.settings, public.readings from anon;
revoke execute on function public.is_member() from public, anon;
grant execute on function public.is_member() to authenticated;

-- 4. SỬA 2 EMAIL NÀY rồi mới bấm Run
insert into public.members (email) values
  ('email-cua-me@gmail.com'),
  ('email-cua-ban@gmail.com')
on conflict do nothing;
