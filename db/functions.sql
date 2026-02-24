-- ============================================
-- HISAAB — Database Functions
-- Run this in Supabase SQL Editor AFTER schema.sql
-- ============================================

-- Function: execute_udhaar_action
-- Called by N8N sub-workflow after shopkeeper confirms.
-- Handles: find/create customer + insert record + update totals
-- Supports item-level detail and free-text notes.
CREATE OR REPLACE FUNCTION execute_udhaar_action(
    p_shop_id UUID,
    p_customer_name TEXT,
    p_customer_name_normalized TEXT,
    p_type TEXT,        -- 'udhaar' or 'payment'
    p_amount NUMERIC,
    p_items TEXT DEFAULT '[]',   -- JSON array: [{name, qty, price}]
    p_notes TEXT DEFAULT ''
)
RETURNS JSON AS $$
DECLARE
    v_customer_id UUID;
    v_new_balance NUMERIC;
    v_total_udhaar NUMERIC;
    v_total_paid NUMERIC;
    v_items_json JSONB;
BEGIN
    -- Parse items safely
    BEGIN
        v_items_json := p_items::JSONB;
    EXCEPTION WHEN OTHERS THEN
        v_items_json := '[]'::JSONB;
    END;

    -- 1. Find or create customer
    SELECT id INTO v_customer_id
    FROM customers
    WHERE shop_id = p_shop_id AND name_normalized = p_customer_name_normalized;

    IF v_customer_id IS NULL THEN
        INSERT INTO customers (shop_id, name, name_normalized, total_udhaar, total_paid)
        VALUES (p_shop_id, p_customer_name, p_customer_name_normalized, 0, 0)
        RETURNING id INTO v_customer_id;
    END IF;

    -- 2. Insert the transaction record
    INSERT INTO udhaar_records (shop_id, customer_id, type, amount, items, notes, confirmed)
    VALUES (p_shop_id, v_customer_id, p_type, p_amount, v_items_json, p_notes, TRUE);

    -- 3. Update customer running totals
    IF p_type = 'udhaar' THEN
        UPDATE customers
        SET total_udhaar = total_udhaar + p_amount
        WHERE id = v_customer_id;
    ELSIF p_type = 'payment' THEN
        UPDATE customers
        SET total_paid = total_paid + p_amount
        WHERE id = v_customer_id;
    END IF;

    -- 4. Get updated balance
    SELECT total_udhaar, total_paid
    INTO v_total_udhaar, v_total_paid
    FROM customers
    WHERE id = v_customer_id;

    v_new_balance := v_total_udhaar - v_total_paid;

    -- 5. Return result to agent
    RETURN json_build_object(
        'success', true,
        'customer_id', v_customer_id,
        'customer_name', p_customer_name,
        'action', p_type,
        'amount', p_amount,
        'new_balance', v_new_balance,
        'total_udhaar', v_total_udhaar,
        'total_paid', v_total_paid
    );
END;
$$ LANGUAGE plpgsql;


-- Function: get_customer_detail
-- Returns full transaction history for a customer (fuzzy name match).
-- Called by the query_balance tool in the sub-workflow.
CREATE OR REPLACE FUNCTION get_customer_detail(
    p_shop_id UUID,
    p_customer_name_normalized TEXT
)
RETURNS JSON AS $$
DECLARE
    v_customer_id UUID;
    v_customer_name TEXT;
    v_total_udhaar NUMERIC;
    v_total_paid NUMERIC;
    v_transactions JSON;
BEGIN
    -- Find customer using ILIKE fuzzy match on normalized name
    SELECT id, name, total_udhaar, total_paid
    INTO v_customer_id, v_customer_name, v_total_udhaar, v_total_paid
    FROM customers
    WHERE shop_id = p_shop_id
      AND name_normalized ILIKE '%' || p_customer_name_normalized || '%'
    LIMIT 1;

    IF v_customer_id IS NULL THEN
        RETURN json_build_object(
            'found', false,
            'message', 'Customer not found'
        );
    END IF;

    -- Get last 10 transactions, newest first
    SELECT json_agg(t ORDER BY t.date_recorded DESC)
    INTO v_transactions
    FROM (
        SELECT
            type,
            amount,
            items,
            notes,
            date_recorded
        FROM udhaar_records
        WHERE customer_id = v_customer_id
        ORDER BY date_recorded DESC
        LIMIT 10
    ) t;

    RETURN json_build_object(
        'found', true,
        'customer_name', v_customer_name,
        'total_udhaar', COALESCE(v_total_udhaar, 0),
        'total_paid', COALESCE(v_total_paid, 0),
        'balance', COALESCE(v_total_udhaar, 0) - COALESCE(v_total_paid, 0),
        'transactions', COALESCE(v_transactions, '[]'::JSON)
    );
END;
$$ LANGUAGE plpgsql STABLE;
