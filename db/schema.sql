-- ============================================
-- HISAAB — Phase 1 Database Schema
-- Supabase (PostgreSQL)
-- Created: 2026-02-20
-- ============================================

-- 1. Shops table
-- One row per shopkeeper. Identified by their WhatsApp phone number.
CREATE TABLE shops (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    owner_name TEXT NOT NULL,
    shop_name TEXT NOT NULL,
    phone TEXT UNIQUE NOT NULL,  -- shopkeeper's WhatsApp number (e.g., +923001234567)
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Customers table
-- Each customer belongs to one shop. name_normalized enables fuzzy matching.
CREATE TABLE customers (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    shop_id UUID REFERENCES shops(id) ON DELETE CASCADE,
    name TEXT NOT NULL,                  -- display name as spoken by shopkeeper
    name_normalized TEXT NOT NULL,       -- lowercase, trimmed, for matching
    phone TEXT,                          -- customer's WhatsApp (for auto-reminders)
    total_udhaar NUMERIC DEFAULT 0,     -- running total: udhaar given
    total_paid NUMERIC DEFAULT 0,       -- running total: payments received
    reminder_enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(shop_id, name_normalized)
);

-- 3. Udhaar records (individual transactions)
-- Every udhaar and every payment is a separate row.
CREATE TABLE udhaar_records (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    shop_id UUID REFERENCES shops(id) ON DELETE CASCADE,
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE,
    type TEXT NOT NULL CHECK (type IN ('udhaar', 'payment')),
    amount NUMERIC NOT NULL CHECK (amount > 0),
    items JSONB DEFAULT '[]',           -- [{name, qty, price}] — item-level detail
    notes TEXT DEFAULT '',              -- free text context (e.g. "Eid ki shopping")
    date_recorded TIMESTAMPTZ DEFAULT NOW(),
    confirmed BOOLEAN DEFAULT FALSE     -- only insert after shopkeeper says "haan"
);

-- 4. Reminders log
-- Track every reminder sent to a customer. (Sending paused for now, but schema ready.)
CREATE TABLE reminders (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    customer_id UUID REFERENCES customers(id) ON DELETE CASCADE,
    shop_id UUID REFERENCES shops(id) ON DELETE CASCADE,
    amount_pending NUMERIC NOT NULL,
    sent_at TIMESTAMPTZ DEFAULT NOW(),
    reminder_number INT DEFAULT 1,       -- 1st, 2nd, 3rd reminder
    customer_response TEXT,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'sent', 'delivered', 'read', 'replied'))
);

-- 5. Conversation state
-- Tracks where each shopkeeper is in a multi-step flow (e.g., confirming udhaar).
CREATE TABLE conversation_state (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    shop_id UUID REFERENCES shops(id) ON DELETE CASCADE,
    phone TEXT NOT NULL,
    current_state TEXT DEFAULT 'idle',   -- idle, awaiting_confirmation, awaiting_customer_name, etc.
    pending_data JSONB,                  -- store partial data: {"customer_name":"Ahmed","amount":500}
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(phone)
);

-- ============================================
-- INDEXES (for query performance)
-- ============================================
CREATE INDEX idx_customers_shop ON customers(shop_id);
CREATE INDEX idx_customers_name ON customers(shop_id, name_normalized);
CREATE INDEX idx_udhaar_customer ON udhaar_records(customer_id);
CREATE INDEX idx_udhaar_shop ON udhaar_records(shop_id);
CREATE INDEX idx_udhaar_date ON udhaar_records(date_recorded);
CREATE INDEX idx_reminders_customer ON reminders(customer_id);
CREATE INDEX idx_conv_state_phone ON conversation_state(phone);

-- ============================================
-- HELPER FUNCTIONS
-- ============================================

-- Function to get a customer's current balance (udhaar - payments)
CREATE OR REPLACE FUNCTION get_customer_balance(p_customer_id UUID)
RETURNS NUMERIC AS $$
    SELECT COALESCE(total_udhaar, 0) - COALESCE(total_paid, 0)
    FROM customers
    WHERE id = p_customer_id;
$$ LANGUAGE sql STABLE;

-- Function to get all pending udhaar for a shop
CREATE OR REPLACE FUNCTION get_shop_pending_udhaar(p_shop_id UUID)
RETURNS TABLE(
    customer_name TEXT,
    customer_phone TEXT,
    balance NUMERIC,
    days_pending INT
) AS $$
    SELECT
        c.name,
        c.phone,
        (c.total_udhaar - c.total_paid) AS balance,
        EXTRACT(DAY FROM NOW() - MIN(ur.date_recorded))::INT AS days_pending
    FROM customers c
    JOIN udhaar_records ur ON ur.customer_id = c.id
    WHERE c.shop_id = p_shop_id
      AND (c.total_udhaar - c.total_paid) > 0
    GROUP BY c.id, c.name, c.phone, c.total_udhaar, c.total_paid
    ORDER BY balance DESC;
$$ LANGUAGE sql STABLE;

-- ============================================
-- ROW LEVEL SECURITY (data isolation per shop)
-- ============================================
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE udhaar_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE conversation_state ENABLE ROW LEVEL SECURITY;

-- Note: RLS policies will use service_role key in N8N (bypasses RLS).
-- If we ever add a customer-facing portal, we'll add proper RLS policies then.
-- For now, data isolation is enforced at the application layer via shop_id filtering.
