CREATE TABLE public.app_user_connections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  connector_id text NOT NULL,
  connection_key_ciphertext text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, connector_id)
);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.app_user_connections TO service_role;
ALTER TABLE public.app_user_connections ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.calendar_sync_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  connector_id text NOT NULL CHECK (connector_id IN ('google_calendar', 'microsoft_outlook')),
  plan_block_id uuid NOT NULL,
  provider_event_id text NOT NULL,
  provider_event_url text,
  synced_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, connector_id, plan_block_id)
);
CREATE INDEX calendar_sync_events_user_provider_idx ON public.calendar_sync_events (user_id, connector_id);
CREATE INDEX calendar_sync_events_plan_block_idx ON public.calendar_sync_events (plan_block_id);
GRANT SELECT, INSERT, UPDATE, DELETE ON public.calendar_sync_events TO authenticated;
GRANT ALL ON public.calendar_sync_events TO service_role;
ALTER TABLE public.calendar_sync_events ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users manage their own calendar event links" ON public.calendar_sync_events
  FOR ALL TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);