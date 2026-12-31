-- 001_init.sql: Skema awal KosFinder (profiles, kos, kamar, v_kos_publik) + RLS
-- Catatan: Dijalankan oleh SE di Supabase SQL Editor. Jangan jalankan dari agen.

-- 1. Tabel profiles (data pemilik kos)
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  nama_lengkap text not null,
  no_whatsapp text not null,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "Pemilik dapat melihat profil sendiri"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Pemilik dapat membuat profil sendiri"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Pemilik dapat mengubah profil sendiri"
  on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Trigger otomatis buat profil saat user mendaftar lewat Supabase Auth
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, nama_lengkap, no_whatsapp)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'nama_lengkap', ''),
    coalesce(new.raw_user_meta_data ->> 'no_whatsapp', '')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Tabel kos
create table if not exists public.kos (
  id uuid primary key default gen_random_uuid(),
  pemilik_id uuid not null references public.profiles (id) on delete cascade,
  nama text not null,
  alamat text not null,
  area text not null,
  tipe text not null check (tipe in ('putra', 'putri', 'campur')),
  harga_dasar integer not null check (harga_dasar > 0),
  fasilitas text[] not null default '{}',
  deskripsi text not null default '',
  aktif boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.kos enable row level security;

create policy "Publik lihat kos aktif dan pemilik lihat semua miliknya"
  on public.kos for select
  using (aktif = true or auth.uid() = pemilik_id);

create policy "Pemilik dapat menambah kos miliknya"
  on public.kos for insert
  with check (auth.uid() = pemilik_id);

create policy "Pemilik dapat mengubah kos miliknya"
  on public.kos for update
  using (auth.uid() = pemilik_id)
  with check (auth.uid() = pemilik_id);

create policy "Pemilik dapat menghapus kos miliknya"
  on public.kos for delete
  using (auth.uid() = pemilik_id);

-- 3. Tabel kamar
create table if not exists public.kamar (
  id uuid primary key default gen_random_uuid(),
  kos_id uuid not null references public.kos (id) on delete cascade,
  nomor text not null,
  harga integer null check (harga is null or harga > 0),
  status text not null default 'tersedia' check (status in ('tersedia', 'terisi', 'perawatan')),
  created_at timestamptz not null default now(),
  unique (kos_id, nomor)
);

alter table public.kamar enable row level security;

create policy "Publik lihat kamar kos aktif dan pemilik lihat kamar miliknya"
  on public.kamar for select
  using (
    exists (
      select 1 from public.kos k
      where k.id = kos_id
        and (k.aktif = true or k.pemilik_id = auth.uid())
    )
  );

create policy "Pemilik dapat menambah kamar di kos miliknya"
  on public.kamar for insert
  with check (
    exists (
      select 1 from public.kos k
      where k.id = kos_id and k.pemilik_id = auth.uid()
    )
  );

create policy "Pemilik dapat mengubah kamar di kos miliknya"
  on public.kamar for update
  using (
    exists (
      select 1 from public.kos k
      where k.id = kos_id and k.pemilik_id = auth.uid()
    )
  )
  with check (
    exists (
      select 1 from public.kos k
      where k.id = kos_id and k.pemilik_id = auth.uid()
    )
  );

create policy "Pemilik dapat menghapus kamar di kos miliknya"
  on public.kamar for delete
  using (
    exists (
      select 1 from public.kos k
      where k.id = kos_id and k.pemilik_id = auth.uid()
    )
  );

-- 4. View publik: hanya kos aktif yang memiliki minimal 1 kamar
create or replace view public.v_kos_publik as
select
  k.id,
  k.pemilik_id,
  k.nama,
  k.alamat,
  k.area,
  k.tipe,
  k.harga_dasar,
  k.fasilitas,
  k.deskripsi,
  k.created_at,
  p.nama_lengkap as nama_pemilik,
  p.no_whatsapp,
  count(km.id)::integer as jumlah_kamar,
  count(km.id) filter (where km.status = 'tersedia')::integer as kamar_tersedia
from public.kos k
join public.profiles p on p.id = k.pemilik_id
join public.kamar km on km.kos_id = k.id
where k.aktif = true
group by k.id, p.nama_lengkap, p.no_whatsapp
having count(km.id) > 0;
