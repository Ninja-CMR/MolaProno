-- Connect to your Supabase project and run this script in the SQL Editor.

-- 1. Profiles (extends Supabase Auth)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users NOT NULL PRIMARY KEY,
  username TEXT UNIQUE,
  whatsapp_number TEXT,
  total_points INTEGER DEFAULT 0,
  avatar_url TEXT,
  is_guest BOOLEAN DEFAULT FALSE, -- Basic Guest Mode support
  fcm_token TEXT, -- For future notifications
  updated_at TIMESTAMP WITH TIME ZONE,
  CONSTRAINT username_length CHECK (char_length(username) >= 3)
);

-- 2. Matches
DROP TYPE IF EXISTS match_status CASCADE;
CREATE TYPE match_status AS ENUM ('pending', 'live', 'finished');
DROP TYPE IF EXISTS match_phase CASCADE;
CREATE TYPE match_phase AS ENUM ('poules', 'huitièmes', 'quarts', 'demies', 'finale');

CREATE TABLE IF NOT EXISTS public.matches (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  team_a TEXT NOT NULL,
  team_b TEXT NOT NULL,
  start_at TIMESTAMP WITH TIME ZONE NOT NULL,
  score_a INTEGER DEFAULT NULL,
  score_b INTEGER DEFAULT NULL,
  status match_status DEFAULT 'pending',
  phase match_phase DEFAULT 'poules',
  flag_a_url TEXT,
  flag_b_url TEXT,
  venue TEXT, -- New: Stadium name
  tv_channel TEXT, -- New: Where to watch
  CONSTRAINT unique_match_schedule UNIQUE (team_a, team_b, start_at)
);

-- 3. Predictions
CREATE TABLE IF NOT EXISTS public.predictions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) NOT NULL,
  match_id UUID REFERENCES public.matches(id) NOT NULL,
  predicted_winner TEXT CHECK (predicted_winner IN ('team_a', 'draw', 'team_b')),
  is_correct BOOLEAN DEFAULT NULL, 
  points_won INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  UNIQUE(user_id, match_id)
);

-- 4. Leagues
CREATE TABLE IF NOT EXISTS public.leagues (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name TEXT NOT NULL,
  creator_id UUID REFERENCES public.profiles(id) NOT NULL,
  invite_code TEXT UNIQUE NOT NULL DEFAULT substring(md5(random()::text) from 0 for 7),
  config JSONB DEFAULT '{}'::jsonb, -- New: Flexible config for rules
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- 5. League Members
CREATE TABLE IF NOT EXISTS public.league_members (
  league_id UUID REFERENCES public.leagues(id) NOT NULL,
  user_id UUID REFERENCES public.profiles(id) NOT NULL,
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
  PRIMARY KEY (league_id, user_id)
);

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.predictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leagues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.league_members ENABLE ROW LEVEL SECURITY;

-- Policies (Re-applying or creating if not exist - drop first to be safe for re-runs during dev)
DROP POLICY IF EXISTS "Public profiles are viewable by everyone" ON public.profiles;
CREATE POLICY "Public profiles are viewable by everyone" ON public.profiles FOR SELECT USING (true);
DROP POLICY IF EXISTS "Users can update own profile" ON public.profiles;
CREATE POLICY "Users can update own profile" ON public.profiles FOR UPDATE USING (auth.uid() = id);

DROP POLICY IF EXISTS "Matches are viewable by everyone" ON public.matches;
CREATE POLICY "Matches are viewable by everyone" ON public.matches FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can view own predictions" ON public.predictions;
CREATE POLICY "Users can view own predictions" ON public.predictions FOR SELECT USING (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users can insert own predictions" ON public.predictions;
CREATE POLICY "Users can insert own predictions" ON public.predictions FOR INSERT WITH CHECK (auth.uid() = user_id);
DROP POLICY IF EXISTS "Users can update own predictions" ON public.predictions;
CREATE POLICY "Users can update own predictions" ON public.predictions FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Leagues viewable by everyone" ON public.leagues;
CREATE POLICY "Leagues viewable by everyone" ON public.leagues FOR SELECT USING (true);
DROP POLICY IF EXISTS "Authenticated can create leagues" ON public.leagues;
CREATE POLICY "Authenticated can create leagues" ON public.leagues FOR INSERT WITH CHECK (auth.role() = 'authenticated');

DROP POLICY IF EXISTS "League members viewable by everyone" ON public.league_members;
CREATE POLICY "League members viewable by everyone" ON public.league_members FOR SELECT USING (true);
DROP POLICY IF EXISTS "Users can join leagues" ON public.league_members;
CREATE POLICY "Users can join leagues" ON public.league_members FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Trigger for new user handling
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, username, whatsapp_number, avatar_url, is_guest)
  VALUES (
    NEW.id, 
    NEW.raw_user_meta_data->>'username', 
    NEW.raw_user_meta_data->>'whatsapp_number', 
    NEW.raw_user_meta_data->>'avatar_url',
    COALESCE((NEW.raw_user_meta_data->>'is_guest')::boolean, false)
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Ensure trigger exists
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();
