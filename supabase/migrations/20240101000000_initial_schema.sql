-- ============================================
-- PHASE 1: DATABASE SCHEMA & SECURITY
-- Africa Startup-Investor Matchmaking Platform
-- ============================================

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- ENUMS
-- ============================================

-- User roles enum
CREATE TYPE user_role AS ENUM ('founder', 'investor', 'admin');

-- Startup stage enum
CREATE TYPE startup_stage AS ENUM (
  'idea',
  'mvp',
  'early_stage',
  'growth',
  'scale',
  'mature'
);

-- Verification status enum
CREATE TYPE verification_status AS ENUM (
  'pending',
  'approved',
  'rejected'
);

-- Message status enum
CREATE TYPE message_status AS ENUM (
  'sent',
  'delivered',
  'read'
);

-- ============================================
-- PROFILES TABLE
-- Extends Supabase auth.users with role and profile data
-- ============================================

CREATE TABLE public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role user_role NOT NULL DEFAULT 'founder',
  full_name TEXT,
  avatar_url TEXT,
  bio TEXT,
  country TEXT,
  city TEXT,
  phone TEXT,
  linkedin_url TEXT,
  website_url TEXT,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- STARTUPS TABLE
-- Startup profiles created by founders
-- ============================================

CREATE TABLE public.startups (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  founder_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  tagline TEXT,
  description TEXT,
  industry TEXT NOT NULL,
  stage startup_stage NOT NULL DEFAULT 'idea',
  country TEXT NOT NULL,
  city TEXT,
  website_url TEXT,
  logo_url TEXT,
  pitch_deck_url TEXT,
  funding_ask_min DECIMAL(12, 2),
  funding_ask_max DECIMAL(12, 2),
  currency TEXT DEFAULT 'USD',
  is_public BOOLEAN DEFAULT TRUE,
  is_verified BOOLEAN DEFAULT FALSE,
  is_featured BOOLEAN DEFAULT FALSE,
  view_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT valid_funding_range CHECK (funding_ask_max IS NULL OR funding_ask_min IS NULL OR funding_ask_max >= funding_ask_min)
);

-- ============================================
-- STARTUP METRICS TABLE
-- Financial and growth metrics for startups
-- ============================================

CREATE TABLE public.startup_metrics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  startup_id UUID NOT NULL REFERENCES public.startups(id) ON DELETE CASCADE,
  revenue DECIMAL(12, 2),
  revenue_currency TEXT DEFAULT 'USD',
  monthly_recurring_revenue DECIMAL(12, 2),
  annual_recurring_revenue DECIMAL(12, 2),
  user_count INTEGER,
  customer_count INTEGER,
  employee_count INTEGER,
  growth_rate DECIMAL(5, 2),
  churn_rate DECIMAL(5, 2),
  year_founded INTEGER,
  last_funding_amount DECIMAL(12, 2),
  last_funding_date DATE,
  total_funding_raised DECIMAL(12, 2),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(startup_id)
);

-- ============================================
-- INVESTORS TABLE
-- Investor profiles and preferences
-- ============================================

CREATE TABLE public.investors (
  id UUID PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
  company_name TEXT,
  investment_focus TEXT[],
  preferred_stages startup_stage[],
  preferred_countries TEXT[],
  min_investment DECIMAL(12, 2),
  max_investment DECIMAL(12, 2),
  investment_currency TEXT DEFAULT 'USD',
  portfolio_size INTEGER,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- MESSAGES TABLE
-- Direct messaging between investors and founders
-- ============================================

CREATE TABLE public.messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  startup_id UUID REFERENCES public.startups(id) ON DELETE SET NULL,
  subject TEXT,
  content TEXT NOT NULL,
  status message_status DEFAULT 'sent',
  is_read BOOLEAN DEFAULT FALSE,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT different_sender_recipient CHECK (sender_id != recipient_id)
);

-- ============================================
-- VERIFICATIONS TABLE
-- Tracks verification requests and status
-- ============================================

CREATE TABLE public.verifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL CHECK (entity_type IN ('user', 'startup')),
  entity_id UUID,
  status verification_status DEFAULT 'pending',
  admin_notes TEXT,
  verified_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- INDEXES
-- ============================================

-- Profiles indexes
CREATE INDEX idx_profiles_role ON public.profiles(role);
CREATE INDEX idx_profiles_country ON public.profiles(country);

-- Startups indexes
CREATE INDEX idx_startups_founder_id ON public.startups(founder_id);
CREATE INDEX idx_startups_industry ON public.startups(industry);
CREATE INDEX idx_startups_stage ON public.startups(stage);
CREATE INDEX idx_startups_country ON public.startups(country);
CREATE INDEX idx_startups_is_public ON public.startups(is_public);
CREATE INDEX idx_startups_is_verified ON public.startups(is_verified);
CREATE INDEX idx_startups_is_featured ON public.startups(is_featured);

-- Startup metrics indexes
CREATE INDEX idx_startup_metrics_startup_id ON public.startup_metrics(startup_id);

-- Investors indexes
CREATE INDEX idx_investors_is_verified ON public.investors(is_verified);

-- Messages indexes
CREATE INDEX idx_messages_sender_id ON public.messages(sender_id);
CREATE INDEX idx_messages_recipient_id ON public.messages(recipient_id);
CREATE INDEX idx_messages_startup_id ON public.messages(startup_id);
CREATE INDEX idx_messages_created_at ON public.messages(created_at DESC);

-- Verifications indexes
CREATE INDEX idx_verifications_user_id ON public.verifications(user_id);
CREATE INDEX idx_verifications_status ON public.verifications(status);
CREATE INDEX idx_verifications_entity_type ON public.verifications(entity_type);

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at triggers
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_startups_updated_at
  BEFORE UPDATE ON public.startups
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_startup_metrics_updated_at
  BEFORE UPDATE ON public.startup_metrics
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_investors_updated_at
  BEFORE UPDATE ON public.investors
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_verifications_updated_at
  BEFORE UPDATE ON public.verifications
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Function to automatically create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, role)
  VALUES (NEW.id, 'founder');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create profile when user signs up
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

