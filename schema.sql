-- Free Chess Online: run this entire file in Supabase SQL Editor.
-- The tables have RLS enabled and no public table policies. Clients use only these RPCs.

create table if not exists public.chess_rooms (
  room_code text primary key,
  player1_name text not null,
  player2_name text,
  player1_token text not null,
  player2_token text,
  fen text not null default 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
  last_move jsonb,
  move_history jsonb not null default '[]'::jsonb,
  next_turn text not null default 'w' check (next_turn in ('w','b')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.chess_rooms enable row level security;
revoke all on public.chess_rooms from anon, authenticated;

create or replace function public.create_chess_room(p_display_name text, p_player_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_code text;
  v_rows integer;
begin
  if length(trim(coalesce(p_display_name,''))) = 0 or length(p_display_name) > 20 then
    raise exception 'Enter a display name up to 20 characters.';
  end if;
  if p_player_token is null or length(p_player_token) < 20 then
    raise exception 'Invalid player session.';
  end if;

  loop
    v_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 6));
    insert into public.chess_rooms(room_code, player1_name, player1_token)
    values (v_code, trim(p_display_name), p_player_token)
    on conflict (room_code) do nothing;
    get diagnostics v_rows = row_count;
    exit when v_rows = 1;
  end loop;

  return jsonb_build_object('room_code', v_code, 'color', 'w');
end;
$$;

create or replace function public.join_chess_room(p_room_code text, p_display_name text, p_player_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.chess_rooms%rowtype;
begin
  if length(trim(coalesce(p_display_name,''))) = 0 or length(p_display_name) > 20 then
    raise exception 'Enter a display name up to 20 characters.';
  end if;
  if p_player_token is null or length(p_player_token) < 20 then
    raise exception 'Invalid player session.';
  end if;

  select * into r from public.chess_rooms
  where room_code = upper(trim(p_room_code)) for update;

  if not found then raise exception 'Room not found. Check the code.'; end if;
  if r.player2_token is not null then raise exception 'This room is already full.'; end if;
  if r.player1_token = p_player_token then raise exception 'Open the room on a different browser or device to join.'; end if;

  update public.chess_rooms
  set player2_name = trim(p_display_name), player2_token = p_player_token, updated_at = now()
  where room_code = r.room_code;

  return jsonb_build_object('room_code', r.room_code, 'color', 'b');
end;
$$;

create or replace function public.get_chess_room(p_room_code text, p_player_token text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare r public.chess_rooms%rowtype;
begin
  select * into r from public.chess_rooms
  where room_code = upper(trim(p_room_code))
    and (player1_token = p_player_token or player2_token = p_player_token);
  if not found then raise exception 'Room not found or this browser is not a player in it.'; end if;

  return jsonb_build_object(
    'room_code', r.room_code,
    'player1_name', r.player1_name,
    'player2_name', r.player2_name,
    'fen', r.fen,
    'last_move', r.last_move,
    'move_history', r.move_history,
    'next_turn', r.next_turn
  );
end;
$$;

create or replace function public.make_chess_move(
  p_room_code text, p_player_token text, p_expected_fen text,
  p_new_fen text, p_move_san text, p_next_turn text
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  r public.chess_rooms%rowtype;
  v_color text;
begin
  if p_next_turn not in ('w','b') then raise exception 'Invalid turn.'; end if;
  select * into r from public.chess_rooms
  where room_code = upper(trim(p_room_code)) for update;
  if not found then raise exception 'Room not found.'; end if;

  if r.player1_token = p_player_token then v_color := 'w';
  elsif r.player2_token = p_player_token then v_color := 'b';
  else raise exception 'You are not a player in this room.';
  end if;

  if r.player2_token is null then raise exception 'Waiting for your opponent.'; end if;
  if r.fen <> p_expected_fen then raise exception 'The board changed. Please try your move again.'; end if;
  if r.next_turn <> v_color then raise exception 'It is not your turn.'; end if;
  if p_move_san is null or length(p_move_san) > 20 or p_new_fen is null or length(p_new_fen) > 200 then
    raise exception 'Invalid move data.';
  end if;

  update public.chess_rooms
  set fen = p_new_fen,
      next_turn = p_next_turn,
      last_move = jsonb_build_object('san', p_move_san),
      move_history = move_history || jsonb_build_array(p_move_san),
      updated_at = now()
  where room_code = r.room_code;

  return jsonb_build_object('ok', true);
end;
$$;

revoke all on function public.create_chess_room(text,text) from public;
revoke all on function public.join_chess_room(text,text,text) from public;
revoke all on function public.get_chess_room(text,text) from public;
revoke all on function public.make_chess_move(text,text,text,text,text,text) from public;

grant execute on function public.create_chess_room(text,text) to anon, authenticated;
grant execute on function public.join_chess_room(text,text,text) to anon, authenticated;
grant execute on function public.get_chess_room(text,text) to anon, authenticated;
grant execute on function public.make_chess_move(text,text,text,text,text,text) to anon, authenticated;
