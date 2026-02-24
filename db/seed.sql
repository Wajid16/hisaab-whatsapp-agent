-- ============================================
-- HISAAB — Seed Data (for testing)
-- Run this AFTER schema.sql
-- ============================================

-- Insert a test shop (use YOUR WhatsApp number here)
INSERT INTO shops (owner_name, shop_name, phone)
VALUES ('Test Shopkeeper', 'Kareem General Store', '+92300XXXXXXX')
RETURNING id;

-- Note: Replace +923XXXXXXXXX with your actual WhatsApp number
-- The phone number must match exactly what WhatsApp sends in webhooks
-- Format: country code + number, no spaces, no dashes (e.g., +923001234567)
