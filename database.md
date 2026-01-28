# Database structure

We use Supabase as our backend database solution. Below are the details of our database structure.

> [!NOTE]
> For AI Agents: Do not modify this file unless EXPLICITLY instructed to do so in the task description.
> This file is useful for understanding the backend API.
> If you want to change any of these tables, please directly tell me to do so, instead of modifying this file
> (which will not have any effect to our backend) and specify the changes needed.
> In general, it's recommended to only add columns or tables, not remove or modify existing structures, to
> avoid breaking existing functionality. If you need to make breaking changes, please specify them clearly.
> Thanks!

## Table: profiles

```sql
create table public.profiles (
  id uuid not null,
  email text null,
  username text null,
  avatar_url text null,
  bio text null,
  gender text null,
  level integer null default 1,
  settings jsonb null default '{}'::jsonb,
  active_pet_id uuid null,
  stats_post_count integer null default 0,
  stats_friend_count integer null default 0,
  stats_group_count integer null default 0,
  stats_bottle_thrown integer null default 0,
  consult_count integer null default 0,
  last_consult_at timestamp with time zone null,
  last_sign_in_at timestamp with time zone null,
  recent_crazy_stats jsonb null default '[]'::jsonb,
  today_fortune jsonb null default '{}'::jsonb,
  created_at timestamp with time zone null default now(),
  updated_at timestamp with time zone null default now(),
  constraint profiles_pkey primary key (id),
  constraint fk_active_pet foreign KEY (active_pet_id) references user_pets (id) on delete set null,
  constraint profiles_id_fkey foreign KEY (id) references auth.users (id) on delete CASCADE
) TABLESPACE pg_default;

create trigger update_profiles_updated_at BEFORE
update on profiles for EACH row
execute FUNCTION update_updated_at_column ();
```

## Table: quiz_definitions

```sql
create table public.quiz_definitions (
  id serial not null,
  title text not null,
  question_count integer null default 0,
  content_json jsonb not null,
  is_active boolean null default true,
  created_at timestamp with time zone null default now(),
  constraint quiz_definitions_pkey primary key (id)
) TABLESPACE pg_default;
```

## Table: ququ_posts

```sql
create table public.ququ_posts (
  id bigserial not null,
  user_id uuid null,
  content text not null,
  images text[] null default '{}'::text[],
  is_anonymous boolean null default false,
  like_count integer null default 0,
  view_count integer null default 0,
  comment_count integer null default 0,
  expires_at timestamp with time zone null,
  created_at timestamp with time zone null default now(),
  tag text null,
  constraint ququ_posts_pkey primary key (id),
  constraint ququ_posts_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: user_blocks

```sql
create table public.user_blocks (
  blocker_id uuid not null,
  blocked_id uuid not null,
  created_at timestamp with time zone null default now(),
  constraint user_blocks_pkey primary key (blocker_id, blocked_id),
  constraint user_blocks_blocked_id_fkey foreign KEY (blocked_id) references profiles (id),
  constraint user_blocks_blocker_id_fkey foreign KEY (blocker_id) references auth.users (id)
) TABLESPACE pg_default;
```

## Table: user_pets

```sql
create table public.user_pets (
  id uuid not null default extensions.uuid_generate_v4 (),
  user_id uuid null,
  pet_type_id text null,
  nickname text null,
  hunger integer null default 80,
  happiness integer null default 80,
  level integer null default 1,
  created_at timestamp with time zone null default now(),
  updated_at timestamp with time zone null default now(),
  constraint user_pets_pkey primary key (id),
  constraint user_pets_pet_type_id_fkey foreign KEY (pet_type_id) references pet_config (id),
  constraint user_pets_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;

create trigger update_user_pets_updated_at BEFORE
update on user_pets for EACH row
execute FUNCTION update_updated_at_column ();
```

## Table: user_quiz_logs

```sql
create table public.user_quiz_logs (
  id bigserial not null,
  user_id uuid null,
  quiz_id integer null,
  score integer not null,
  analysis_result text null,
  created_at timestamp with time zone null default now(),
  constraint user_quiz_logs_pkey primary key (id),
  constraint user_quiz_logs_quiz_id_fkey foreign KEY (quiz_id) references quiz_definitions (id),
  constraint user_quiz_logs_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: user_rewards_log

```sql
create table public.user_rewards_log (
  id bigserial not null,
  user_id uuid null,
  reward_id integer null,
  created_at timestamp with time zone null default now(),
  constraint user_rewards_log_pkey primary key (id),
  constraint user_rewards_log_reward_id_fkey foreign KEY (reward_id) references blind_box_rewards (id),
  constraint user_rewards_log_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: blind_box_rewards

```sql
create table public.blind_box_rewards (
  id serial not null,
  name text not null,
  type text not null,
  probability real not null,
  content text null,
  image_url text null,
  constraint blind_box_rewards_pkey primary key (id)
) TABLESPACE pg_default;
```

## Table: conversation_participants

```sql
create table public.conversation_participants (
  conversation_id uuid not null,
  user_id uuid not null,
  role text null default 'member'::text,
  unread_count integer null default 0,
  joined_at timestamp with time zone null default now(),
  is_pinned boolean null default false,
  is_muted boolean null default false,
  alias text null,
  last_read_at timestamp with time zone null,
  constraint conversation_participants_pkey primary key (conversation_id, user_id),
  constraint conversation_participants_conversation_id_fkey foreign KEY (conversation_id) references conversations (id) on delete CASCADE,
  constraint conversation_participants_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: conversations

```sql
create table public.conversations (
  id uuid not null default extensions.uuid_generate_v4 (),
  type text not null,
  name text null,
  avatar_url text null,
  last_message text null,
  created_at timestamp with time zone null default now(),
  updated_at timestamp with time zone null default now(),
  constraint conversations_pkey primary key (id)
) TABLESPACE pg_default;

create trigger update_conversations_updated_at BEFORE
update on conversations for EACH row
execute FUNCTION update_updated_at_column ();
```

## Table: daily_fortunes

```sql
create table public.daily_fortunes (
  user_id uuid not null,
  date date not null default CURRENT_DATE,
  fortune_score integer null,
  lucky_item text null,
  created_at timestamp with time zone null default now(),
  constraint daily_fortunes_pkey primary key (user_id, date),
  constraint daily_fortunes_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: drift_bottles

```sql
create table public.drift_bottles (
  id bigserial not null,
  sender_id uuid null,
  content text not null,
  status text null default 'floating'::text,
  picked_by uuid null,
  picked_at timestamp with time zone null,
  created_at timestamp with time zone null default now(),
  constraint drift_bottles_pkey primary key (id),
  constraint drift_bottles_picked_by_fkey foreign KEY (picked_by) references profiles (id),
  constraint drift_bottles_sender_id_fkey foreign KEY (sender_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: friend_requests

```sql
create table public.friend_requests (
  id bigint generated by default as identity not null,
  created_at timestamp with time zone not null default now(),
  sender_id uuid null default gen_random_uuid (),
  receiver_id uuid null default gen_random_uuid (),
  status text null default 'pending'::text,
  constraint friend_requests_receiver_id_fkey foreign KEY (receiver_id) references profiles (id),
  constraint friend_requests_sender_id_fkey foreign KEY (sender_id) references profiles (id)
) TABLESPACE pg_default;
```

## Table: messages

```sql
create table public.messages (
  id bigserial not null,
  conversation_id uuid null,
  sender_id uuid null,
  content text null,
  message_type text null default 'text'::text,
  created_at timestamp with time zone null default now(),
  metadata jsonb null,
  constraint messages_pkey primary key (id),
  constraint messages_conversation_id_fkey foreign KEY (conversation_id) references conversations (id) on delete CASCADE,
  constraint messages_sender_id_fkey foreign KEY (sender_id) references profiles (id) on delete set null
) TABLESPACE pg_default;
```

## Table: pet_config

```sql
create table public.pet_config (
  id text not null,
  name text not null,
  base_image text null,
  description text null,
  emoji text null,
  constraint pet_config_pkey primary key (id)
) TABLESPACE pg_default;
```

## Table: post_comments

```sql
create table public.post_comments (
  id bigserial not null,
  post_id bigint null,
  user_id uuid null,
  content text not null,
  created_at timestamp with time zone null default now(),
  constraint post_comments_pkey primary key (id),
  constraint post_comments_post_id_fkey foreign KEY (post_id) references ququ_posts (id) on delete CASCADE,
  constraint post_comments_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

## Table: post_likes

```sql
create table public.post_likes (
  post_id bigint not null,
  user_id uuid not null,
  created_at timestamp with time zone null default now(),
  constraint post_likes_pkey primary key (post_id, user_id),
  constraint post_likes_post_id_fkey foreign KEY (post_id) references ququ_posts (id) on delete CASCADE,
  constraint post_likes_user_id_fkey foreign KEY (user_id) references profiles (id) on delete CASCADE
) TABLESPACE pg_default;
```

