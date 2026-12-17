-- Chair Drift 온라인 랭킹 (11장) — Supabase SQL Editor에 통째로 붙여넣고 Run
-- 이 파일에는 키나 비밀번호가 없다 (표 모양과 접근 규칙만)

-- 1) 점수 표: 닉네임·점수·트랙 번호만 받는다 (실명·학번·연락처는 받지 않는다)
create table if not exists public.scores (
  id bigint generated always as identity primary key,  -- 줄 번호 (자동)
  created_at timestamptz not null default now(),        -- 등록 시각: 서버가 정한다 (브라우저는 보내지 않는다)
  name text not null,                                   -- 닉네임 1~8자
  score integer not null,                               -- 점수 (정수)
  track smallint not null                               -- 트랙 번호 0 쉬움 / 1 보통 / 2 어려움
);

-- 2) RLS(행 수준 보안) 켜기: 켜면 규칙으로 허락한 것 말고는 전부 막힌다
alter table public.scores enable row level security;

-- 3) 허락하는 규칙은 둘뿐: 읽기와 등록
create policy "랭킹 읽기 허용" on public.scores
  for select to anon
  using (true);

create policy "점수 등록 허용" on public.scores
  for insert to anon
  with check (
    score between 0 and 1000000            -- 점수 범위: 서버에서 막으니 F12로 보내도 못 지나간다
    and char_length(name) between 1 and 8 -- 닉네임 1~8자
    and track between 0 and 2              -- 있는 트랙 번호만
  );
-- 수정(UPDATE)·삭제(DELETE) 규칙은 만들지 않는다 → 규칙이 없으면 차단

-- 4) 열 단위 권한: 공개용 키(anon)는 읽기 + name·score·track 세 칸만 넣을 수 있다
--    → id와 created_at은 브라우저가 정할 수 없다 (등록 시각 조작 방지)
revoke all on public.scores from anon;
grant select on public.scores to anon;
grant insert (name, score, track) on public.scores to anon;
