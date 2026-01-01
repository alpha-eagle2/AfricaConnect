-- ============================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================

-- ============================================
-- PROFILES TABLE RLS
-- ============================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Everyone can read public profile data
CREATE POLICY "Public profiles are viewable by everyone"
  ON public.profiles
  FOR SELECT
  USING (true);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON public.profiles
  FOR UPDATE
  USING (auth.uid() = id);

-- Users can insert their own profile (handled by trigger, but allow for manual creation)
CREATE POLICY "Users can insert own profile"
  ON public.profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Admins can update any profile
CREATE POLICY "Admins can update any profile"
  ON public.profiles
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- STARTUPS TABLE RLS
-- ============================================

ALTER TABLE public.startups ENABLE ROW LEVEL SECURITY;

-- Public startups are viewable by everyone
CREATE POLICY "Public startups are viewable by everyone"
  ON public.startups
  FOR SELECT
  USING (is_public = true);

-- Founders can view their own startups (even if private)
CREATE POLICY "Founders can view own startups"
  ON public.startups
  FOR SELECT
  USING (founder_id = auth.uid());

-- Investors can view all public startups
CREATE POLICY "Investors can view public startups"
  ON public.startups
  FOR SELECT
  USING (
    is_public = true AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'investor'
    )
  );

-- Admins can view all startups
CREATE POLICY "Admins can view all startups"
  ON public.startups
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Founders can insert their own startups
CREATE POLICY "Founders can insert own startups"
  ON public.startups
  FOR INSERT
  WITH CHECK (
    founder_id = auth.uid() AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'founder'
    )
  );

-- Founders can update their own startups
CREATE POLICY "Founders can update own startups"
  ON public.startups
  FOR UPDATE
  USING (founder_id = auth.uid())
  WITH CHECK (founder_id = auth.uid());

-- Founders can delete their own startups
CREATE POLICY "Founders can delete own startups"
  ON public.startups
  FOR DELETE
  USING (founder_id = auth.uid());

-- Admins can update any startup
CREATE POLICY "Admins can update any startup"
  ON public.startups
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Admins can delete any startup
CREATE POLICY "Admins can delete any startup"
  ON public.startups
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- STARTUP METRICS TABLE RLS
-- ============================================

ALTER TABLE public.startup_metrics ENABLE ROW LEVEL SECURITY;

-- Founders can view metrics for their own startups
CREATE POLICY "Founders can view own startup metrics"
  ON public.startup_metrics
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.startups
      WHERE id = startup_metrics.startup_id AND founder_id = auth.uid()
    )
  );

-- Investors can view metrics for public startups
CREATE POLICY "Investors can view public startup metrics"
  ON public.startup_metrics
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.startups
      WHERE id = startup_metrics.startup_id AND is_public = true
    ) AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'investor'
    )
  );

-- Admins can view all metrics
CREATE POLICY "Admins can view all startup metrics"
  ON public.startup_metrics
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Founders can insert/update metrics for their own startups
CREATE POLICY "Founders can manage own startup metrics"
  ON public.startup_metrics
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.startups
      WHERE id = startup_metrics.startup_id AND founder_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.startups
      WHERE id = startup_metrics.startup_id AND founder_id = auth.uid()
    )
  );

-- Admins can manage all metrics
CREATE POLICY "Admins can manage all startup metrics"
  ON public.startup_metrics
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- INVESTORS TABLE RLS
-- ============================================

ALTER TABLE public.investors ENABLE ROW LEVEL SECURITY;

-- Everyone can view investor profiles
CREATE POLICY "Investor profiles are viewable by everyone"
  ON public.investors
  FOR SELECT
  USING (true);

-- Investors can update their own profile
CREATE POLICY "Investors can update own profile"
  ON public.investors
  FOR UPDATE
  USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

-- Investors can insert their own profile
CREATE POLICY "Investors can insert own profile"
  ON public.investors
  FOR INSERT
  WITH CHECK (
    id = auth.uid() AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'investor'
    )
  );

-- Admins can update any investor profile
CREATE POLICY "Admins can update any investor profile"
  ON public.investors
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- MESSAGES TABLE RLS
-- ============================================

ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Users can view messages they sent or received
CREATE POLICY "Users can view own messages"
  ON public.messages
  FOR SELECT
  USING (
    sender_id = auth.uid() OR recipient_id = auth.uid()
  );

-- Investors can send messages to founders
CREATE POLICY "Investors can send messages"
  ON public.messages
  FOR INSERT
  WITH CHECK (
    sender_id = auth.uid() AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'investor'
    ) AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = recipient_id AND role = 'founder'
    )
  );

-- Founders can reply to messages (only to investors who have messaged them)
CREATE POLICY "Founders can reply to messages"
  ON public.messages
  FOR INSERT
  WITH CHECK (
    sender_id = auth.uid() AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'founder'
    ) AND
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = recipient_id AND role = 'investor'
    ) AND
    EXISTS (
      SELECT 1 FROM public.messages
      WHERE sender_id = recipient_id AND recipient_id = auth.uid()
    )
  );

-- Users can update their own sent messages (mark as read, etc.)
CREATE POLICY "Users can update own messages"
  ON public.messages
  FOR UPDATE
  USING (sender_id = auth.uid() OR recipient_id = auth.uid())
  WITH CHECK (sender_id = auth.uid() OR recipient_id = auth.uid());

-- Admins can view all messages
CREATE POLICY "Admins can view all messages"
  ON public.messages
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- VERIFICATIONS TABLE RLS
-- ============================================

ALTER TABLE public.verifications ENABLE ROW LEVEL SECURITY;

-- Users can view their own verification requests
CREATE POLICY "Users can view own verifications"
  ON public.verifications
  FOR SELECT
  USING (user_id = auth.uid());

-- Users can create verification requests for themselves
CREATE POLICY "Users can create own verification requests"
  ON public.verifications
  FOR INSERT
  WITH CHECK (user_id = auth.uid());

-- Admins can view all verifications
CREATE POLICY "Admins can view all verifications"
  ON public.verifications
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- Admins can update verifications
CREATE POLICY "Admins can update verifications"
  ON public.verifications
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.profiles
      WHERE id = auth.uid() AND role = 'admin'
    )
  );

-- ============================================
-- HELPER FUNCTIONS FOR RLS
-- ============================================

-- Function to check if user is admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is founder
CREATE OR REPLACE FUNCTION public.is_founder()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'founder'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is investor
CREATE OR REPLACE FUNCTION public.is_investor()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'investor'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

