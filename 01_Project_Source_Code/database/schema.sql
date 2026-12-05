-- ============================================================================
-- Restaurant Order Processing Automation — Database Schema (PostgreSQL / Supabase)
-- DEPI Graduation Project | Track: AI Automation Workflow with N8N Professional
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. Core Public Schema Tables (Orders, Menu, Inventory, Bookings, Risk)
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT NOT NULL,
    phone TEXT UNIQUE,
    role TEXT NOT NULL DEFAULT 'staff' CHECK (role IN ('admin', 'manager', 'staff', 'customer')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    category TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    image_url TEXT,
    available BOOLEAN NOT NULL DEFAULT TRUE,
    available_days TEXT[] DEFAULT ARRAY['Sat','Sun','Mon','Tue','Wed','Thu','Fri'],
    raw_stock_qty NUMERIC(10, 2) NOT NULL DEFAULT 0,
    yield_per_unit NUMERIC(10, 2) NOT NULL DEFAULT 1,
    available_units_today NUMERIC(10, 2) GENERATED ALWAYS AS (raw_stock_qty * yield_per_unit) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.menu_item_extras (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_item_id UUID NOT NULL REFERENCES public.menu_items(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (price >= 0),
    available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_no SERIAL UNIQUE,
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    address TEXT DEFAULT 'استلام من المطعم',
    notes TEXT,
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'needs_clarification', 'preparing', 'ready', 'delivered', 'cancelled', 'escalated', 'duplicate')),
    risk_level TEXT DEFAULT 'low'
        CHECK (risk_level IN ('low', 'medium', 'high', 'rejected')),
    total NUMERIC(10, 2) NOT NULL DEFAULT 0 CHECK (total >= 0),
    channel TEXT NOT NULL DEFAULT 'whatsapp'
        CHECK (channel IN ('whatsapp', 'telegram', 'web', 'messenger')),
    raw_ai_response JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    menu_item_id UUID REFERENCES public.menu_items(id) ON DELETE SET NULL,
    item_name TEXT NOT NULL,
    qty INTEGER NOT NULL DEFAULT 1 CHECK (qty > 0),
    unit_price NUMERIC(10, 2) NOT NULL DEFAULT 0,
    line_total NUMERIC(10, 2) GENERATED ALWAYS AS (qty * unit_price) STORED,
    extras JSONB DEFAULT '[]'::jsonb
);

CREATE TABLE IF NOT EXISTS public.order_status_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    old_status TEXT,
    new_status TEXT NOT NULL,
    changed_by TEXT DEFAULT 'n8n-automation',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.bookings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    party_size INTEGER NOT NULL CHECK (party_size > 0),
    booking_time TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL DEFAULT 'confirmed' CHECK (status IN ('pending', 'confirmed', 'cancelled', 'reminded')),
    reminder_sent BOOLEAN NOT NULL DEFAULT FALSE,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.thresholds (
    id SERIAL PRIMARY KEY,
    config_key TEXT UNIQUE NOT NULL,
    config_value NUMERIC(12, 2) NOT NULL,
    description TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.thresholds (config_key, config_value, description) VALUES
    ('low_risk_max_qty', 15, 'Maximum item quantity allowed for instant Low-Risk auto-approval'),
    ('medium_risk_max_total', 1500, 'Order value threshold (EGP) triggering Medium-Risk staff review'),
    ('escalation_wait_minutes', 5, 'Wait Node timeout (minutes) before auto-escalating to branch manager'),
    ('duplicate_window_minutes', 2, 'Time window (minutes) to detect accidental duplicate orders'),
    ('max_delivery_km', 12, 'Maximum delivery radius in kilometers')
ON CONFLICT (config_key) DO NOTHING;

CREATE TABLE IF NOT EXISTS public.n8n_chat_histories (
    id SERIAL PRIMARY KEY,
    session_id TEXT NOT NULL,
    message JSONB NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ----------------------------------------------------------------------------
-- 2. WhatsApp Schema (Evolution API Message & Media Storage Tracking)
-- ----------------------------------------------------------------------------

CREATE SCHEMA IF NOT EXISTS whatsapp;

CREATE TABLE IF NOT EXISTS whatsapp.configurations (
    id SERIAL PRIMARY KEY,
    environment TEXT NOT NULL DEFAULT 'production',
    config_key TEXT NOT NULL,
    config_value TEXT NOT NULL,
    is_secret BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (environment, config_key)
);

CREATE TABLE IF NOT EXISTS whatsapp.whatsapp_contacts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone TEXT UNIQUE NOT NULL,
    push_name TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS whatsapp.whatsapp_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wa_message_id TEXT UNIQUE NOT NULL,
    contact_id UUID REFERENCES whatsapp.whatsapp_contacts(id) ON DELETE SET NULL,
    phone TEXT,
    user_id TEXT,
    direction TEXT NOT NULL CHECK (direction IN ('incoming', 'outgoing')),
    message_type TEXT,
    content TEXT,
    button_reply TEXT,
    button_title TEXT,
    context_wa_message_id TEXT,
    wa_timestamp TIMESTAMPTZ,
    status TEXT,
    status_at TIMESTAMPTZ,
    sent_at TIMESTAMPTZ,
    delivered_at TIMESTAMPTZ,
    read_at TIMESTAMPTZ,
    played_at TIMESTAMPTZ,
    error TEXT,
    media_id TEXT,
    media_mime_type TEXT,
    media_filename TEXT,
    media_sha256 TEXT,
    media_status TEXT,
    media_size_bytes BIGINT,
    media_error TEXT,
    storage_path TEXT,
    payload JSONB,
    raw JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Helper function referenced in Log Incoming Message1 node
CREATE OR REPLACE FUNCTION whatsapp.whatsapp_media_path(
    p_direction TEXT,
    p_wa_message_id TEXT,
    p_mime TEXT,
    p_created_at TIMESTAMPTZ,
    p_filename TEXT
) RETURNS TEXT AS $$
BEGIN
    RETURN p_direction || '/' || TO_CHAR(COALESCE(p_created_at, NOW()), 'YYYY/MM/DD') || '/' || p_wa_message_id || '_' || COALESCE(NULLIF(p_filename, ''), 'media');
END;
$$ LANGUAGE plpgsql IMMUTABLE;

CREATE INDEX IF NOT EXISTS idx_orders_phone_created ON public.orders (phone, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_wa_messages_phone ON whatsapp.whatsapp_messages (phone, created_at DESC);
