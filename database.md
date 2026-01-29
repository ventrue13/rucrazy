# Supabase Database Schema

-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.blind_box_rewards (
  id integer NOT NULL DEFAULT nextval('blind_box_rewards_id_seq'::regclass),
  name text NOT NULL,
  type text NOT NULL,
  probability real NOT NULL,
  content text,
  image_url text,
  CONSTRAINT blind_box_rewards_pkey PRIMARY KEY (id)
);
CREATE TABLE public.conversation_participants (
  conversation_id uuid NOT NULL,
  user_id uuid NOT NULL,
  role text DEFAULT 'member'::text,
  unread_count integer DEFAULT 0,
  joined_at timestamp with time zone DEFAULT now(),
  is_pinned boolean DEFAULT false,
  is_muted boolean DEFAULT false,
  alias text,
  last_read_at timestamp with time zone,
  CONSTRAINT conversation_participants_pkey PRIMARY KEY (conversation_id, user_id),
  CONSTRAINT conversation_participants_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id),
  CONSTRAINT conversation_participants_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.conversations (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  type text NOT NULL,
  name text,
  avatar_url text,
  last_message text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT conversations_pkey PRIMARY KEY (id)
);
CREATE TABLE public.daily_fortunes (
  user_id uuid NOT NULL,
  date date NOT NULL DEFAULT CURRENT_DATE,
  fortune_score integer,
  lucky_item text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT daily_fortunes_pkey PRIMARY KEY (user_id, date),
  CONSTRAINT daily_fortunes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.drift_bottles (
  id bigint NOT NULL DEFAULT nextval('drift_bottles_id_seq'::regclass),
  sender_id uuid,
  content text NOT NULL,
  status text DEFAULT 'floating'::text,
  picked_by uuid,
  picked_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT drift_bottles_pkey PRIMARY KEY (id),
  CONSTRAINT drift_bottles_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.profiles(id),
  CONSTRAINT drift_bottles_picked_by_fkey FOREIGN KEY (picked_by) REFERENCES public.profiles(id)
);
CREATE TABLE public.friend_requests (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  sender_id uuid DEFAULT gen_random_uuid(),
  receiver_id uuid DEFAULT gen_random_uuid(),
  status text DEFAULT 'pending'::text,
  CONSTRAINT friend_requests_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.profiles(id),
  CONSTRAINT friend_requests_receiver_id_fkey FOREIGN KEY (receiver_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.messages (
  id bigint NOT NULL DEFAULT nextval('messages_id_seq'::regclass),
  conversation_id uuid,
  sender_id uuid,
  content text,
  message_type text DEFAULT 'text'::text,
  created_at timestamp with time zone DEFAULT now(),
  metadata jsonb,
  CONSTRAINT messages_pkey PRIMARY KEY (id),
  CONSTRAINT messages_conversation_id_fkey FOREIGN KEY (conversation_id) REFERENCES public.conversations(id),
  CONSTRAINT messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.pet_config (
  id text NOT NULL,
  name text NOT NULL,
  base_image text,
  description text,
  emoji text,
  CONSTRAINT pet_config_pkey PRIMARY KEY (id)
);
CREATE TABLE public.post_comments (
  id bigint NOT NULL DEFAULT nextval('post_comments_id_seq'::regclass),
  post_id bigint,
  user_id uuid,
  content text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT post_comments_pkey PRIMARY KEY (id),
  CONSTRAINT post_comments_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.ququ_posts(id),
  CONSTRAINT post_comments_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.post_likes (
  post_id bigint NOT NULL,
  user_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT post_likes_pkey PRIMARY KEY (post_id, user_id),
  CONSTRAINT post_likes_post_id_fkey FOREIGN KEY (post_id) REFERENCES public.ququ_posts(id),
  CONSTRAINT post_likes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.profiles (
  id uuid NOT NULL,
  email text,
  username text,
  avatar_url text,
  bio text,
  gender text,
  level integer DEFAULT 1,
  settings jsonb DEFAULT '{}'::jsonb,
  active_pet_id uuid,
  stats_post_count integer DEFAULT 0,
  stats_friend_count integer DEFAULT 0,
  stats_group_count integer DEFAULT 0,
  stats_bottle_thrown integer DEFAULT 0,
  consult_count integer DEFAULT 0,
  last_consult_at timestamp with time zone,
  last_sign_in_at timestamp with time zone,
  recent_crazy_stats jsonb DEFAULT '[]'::jsonb,
  today_fortune jsonb DEFAULT '{}'::jsonb,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  birthday date,
  zodiac text,
  province text,
  city text,
  profile_completed boolean DEFAULT false,
  CONSTRAINT profiles_pkey PRIMARY KEY (id),
  CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id),
  CONSTRAINT fk_active_pet FOREIGN KEY (active_pet_id) REFERENCES public.user_pets(id)
);
CREATE TABLE public.quiz_definitions (
  id integer NOT NULL DEFAULT nextval('quiz_definitions_id_seq'::regclass),
  title text NOT NULL,
  question_count integer DEFAULT 0,
  content_json jsonb NOT NULL,
  is_active boolean DEFAULT true,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT quiz_definitions_pkey PRIMARY KEY (id)
);
CREATE TABLE public.ququ_posts (
  id bigint NOT NULL DEFAULT nextval('ququ_posts_id_seq'::regclass),
  user_id uuid,
  content text NOT NULL,
  images ARRAY DEFAULT '{}'::text[],
  is_anonymous boolean DEFAULT false,
  like_count integer DEFAULT 0,
  view_count integer DEFAULT 0,
  comment_count integer DEFAULT 0,
  expires_at timestamp with time zone,
  created_at timestamp with time zone DEFAULT now(),
  tag text,
  CONSTRAINT ququ_posts_pkey PRIMARY KEY (id),
  CONSTRAINT ququ_posts_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.reports (
  id uuid NOT NULL DEFAULT gen_random_uuid(),
  reporter_id uuid NOT NULL,
  target_type text NOT NULL,
  target_id text NOT NULL,
  reason text NOT NULL,
  details text,
  status text NOT NULL DEFAULT 'open'::text,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  updated_at timestamp with time zone,
  CONSTRAINT reports_pkey PRIMARY KEY (id)
);
CREATE TABLE public.user_blocks (
  blocker_id uuid NOT NULL,
  blocked_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT user_blocks_pkey PRIMARY KEY (blocker_id, blocked_id),
  CONSTRAINT user_blocks_blocker_id_fkey FOREIGN KEY (blocker_id) REFERENCES auth.users(id),
  CONSTRAINT user_blocks_blocked_id_fkey FOREIGN KEY (blocked_id) REFERENCES public.profiles(id)
);
CREATE TABLE public.user_pets (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid,
  pet_type_id text,
  nickname text,
  hunger integer DEFAULT 80,
  happiness integer DEFAULT 80,
  level integer DEFAULT 1,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT user_pets_pkey PRIMARY KEY (id),
  CONSTRAINT user_pets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT user_pets_pet_type_id_fkey FOREIGN KEY (pet_type_id) REFERENCES public.pet_config(id)
);
CREATE TABLE public.user_quiz_logs (
  id bigint NOT NULL DEFAULT nextval('user_quiz_logs_id_seq'::regclass),
  user_id uuid,
  quiz_id integer,
  score integer NOT NULL,
  analysis_result text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT user_quiz_logs_pkey PRIMARY KEY (id),
  CONSTRAINT user_quiz_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT user_quiz_logs_quiz_id_fkey FOREIGN KEY (quiz_id) REFERENCES public.quiz_definitions(id)
);
CREATE TABLE public.user_rewards_log (
  id bigint NOT NULL DEFAULT nextval('user_rewards_log_id_seq'::regclass),
  user_id uuid,
  reward_id integer,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT user_rewards_log_pkey PRIMARY KEY (id),
  CONSTRAINT user_rewards_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.profiles(id),
  CONSTRAINT user_rewards_log_reward_id_fkey FOREIGN KEY (reward_id) REFERENCES public.blind_box_rewards(id)
);
