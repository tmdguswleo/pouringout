-- 8단계: 의견함(opinions) — 의견은 쓴 사람과 사장만 읽고, 쓰기는 본인만. 공통 전달사항은 모두 읽고 사장만 씀
-- (Supabase SQL Editor에 통째로 붙여 넣고 Run). 기존 규칙은 그대로 두고 opinions에만 제한을 더함
-- 문서 id = '<양식>:<직원키>' (의견) · '<양식>:common' (전달사항) · '<양식>:on' (이 규칙이 켜졌다는 표시. 앱은 이게 있어야 양식을 보여 줌)
begin;
drop policy if exists opinions_read on public.store;
drop policy if exists opinions_insert on public.store;
drop policy if exists opinions_update on public.store;
drop policy if exists opinions_delete on public.store;
create policy opinions_read on public.store as restrictive for select to authenticated
  using (col <> 'opinions' or public.is_boss() or split_part(id, ':', 2) in ('common', 'on', public.my_key()));
create policy opinions_insert on public.store as restrictive for insert to authenticated
  with check (col <> 'opinions' or split_part(id, ':', 2) = public.my_key() or (public.is_boss() and split_part(id, ':', 2) = 'common'));
create policy opinions_update on public.store as restrictive for update to authenticated
  using (col <> 'opinions' or split_part(id, ':', 2) = public.my_key() or (public.is_boss() and split_part(id, ':', 2) = 'common'))
  with check (col <> 'opinions' or split_part(id, ':', 2) = public.my_key() or (public.is_boss() and split_part(id, ':', 2) = 'common'));
create policy opinions_delete on public.store as restrictive for delete to authenticated
  using (col <> 'opinions' or split_part(id, ':', 2) = public.my_key() or (public.is_boss() and split_part(id, ':', 2) = 'common'));
insert into public.store (col, id, data) values ('opinions', 'identity_single:on', '{"on": true}'::jsonb)
  on conflict (col, id) do nothing;
commit;
select policyname, permissive, cmd from pg_policies where schemaname = 'public' and tablename = 'store' order by policyname;
