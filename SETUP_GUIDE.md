# Hisaab — Step-by-Step Setup Guide

> Follow these steps in order. Each step builds on the previous one.

---

## Step 1: Create Supabase Project

1. Go to [supabase.com](https://supabase.com) → Sign in (or create account)
2. Click **"New Project"**
3. Fill in:
   - **Name:** `hisaab`
   - **Database Password:** (save this somewhere safe!)
   - **Region:** Pick closest to Pakistan → `South Asia (Mumbai)` or `Central EU`
4. Wait ~2 minutes for project to be created
5. Once created, go to **Project Settings → API**
6. Copy and save these values:
   - **Project URL** (e.g., `https://xxxxx.supabase.co`)
   - **anon (public) key**
   - **service_role key** (⚠️ keep secret — this bypasses RLS)

### Run the Schema
7. Go to **SQL Editor** (left sidebar)
8. Click **"New query"**
9. Open `db/schema.sql` from this project → Copy ALL content → Paste into SQL Editor
10. Click **"Run"** → Should see "Success. No rows returned"
11. Go to **Table Editor** (left sidebar) → Verify 5 tables exist:
    - `shops`, `customers`, `udhaar_records`, `reminders`, `conversation_state`

### Run DB Functions
12. New query in SQL Editor
13. Open `db/functions.sql` → Copy ALL content → Paste → Run
14. This creates `execute_udhaar_action` and `get_customer_detail` RPC functions

### Run Seed Data
15. New query in SQL Editor
16. Open `db/seed.sql` → **Replace the phone number with YOUR WhatsApp number**
17. Run it → Copy the UUID returned (this is your test `shop_id`)

---

## Step 2: Set Up Meta WhatsApp Cloud API

### Prerequisites
- Facebook account
- A phone number NOT already linked to any WhatsApp account

### Steps
1. Go to [developers.facebook.com](https://developers.facebook.com) → Log in
2. Click **"My Apps"** → **"Create App"**
3. Select **"Other"** → **"Business"** → Name it `Hisaab`
4. In the App Dashboard, find **"WhatsApp"** → Click **"Set up"**
5. You'll see the WhatsApp "Getting Started" page with:
   - **Temporary access token** (expires in 24h — make a permanent one below)
   - **Phone Number ID**
   - **WhatsApp Business Account ID**

### Get Permanent Access Token
6. Go to [business.facebook.com](https://business.facebook.com) → **Business Settings**
7. **System Users** → **Add** → Name: `hisaab-bot` → Role: Admin
8. **Generate Token** for this system user:
   - Select your `Hisaab` app
   - Permissions: `whatsapp_business_messaging`, `whatsapp_business_management`
   - Generate → **SAVE THIS TOKEN** (you won't see it again!)

### Configure Webhook (after N8N is ready)
9. In Meta Developer Portal → WhatsApp → Configuration
10. **Callback URL:** Your N8N webhook URL (from Step 3)
11. Subscribe to: `messages`

---

## Step 3: Configure N8N Credentials

### 3a. Supabase Credential
1. In N8N → **Credentials** → **Add Credential** → Search "Supabase"
2. Enter:
   - **Host:** Your Supabase Project URL (`https://xxxxx.supabase.co`)
   - **Service Role Key:** The `service_role` key from Step 1

### 3b. WhatsApp Trigger Credential
1. **Add Credential** → Search "WhatsApp Trigger"
2. Enter your App ID, App Secret, and the Verify Token you choose

### 3c. WhatsApp API Credential (for sending messages)
1. **Add Credential** → Search "WhatsApp Business Cloud"
2. Enter:
   - **Access Token:** The permanent token from Step 2
   - **Business Account ID:** From Step 2

### 3d. Gemini API Credentials
1. Go to [aistudio.google.com](https://aistudio.google.com) → Get API Key(s)
2. In N8N → **Add Credential** → Search "Google Gemini(PaLm) Api"
3. Add at least 2 credentials (one for primary LLM, one for fallback):
   - Attach `flash 2.5` node → primary key
   - Attach `gemini 2.5 R` node → fallback key
4. Add a 3rd credential for the `Transcribe a recording` node (audio transcription)

### 3e. Postgres Memory Credential
1. **Add Credential** → Search "Postgres"
2. Enter your Supabase **Postgres connection string** (found in Supabase → Settings → Database → Connection string → URI)
3. This powers the `Chat Memory` node for per-shopkeeper conversation history

### 3f. Bearer Auth Credential (for audio download)
1. **Add Credential** → Search "Header Auth" or "Bearer Token"
2. Enter your WhatsApp permanent access token
3. Attach to the `Download Audio File` HTTP Request node

---

## Step 4: Import N8N Workflows

### Import Main Workflow
1. In N8N → **Workflows** → **Import from file**
2. Select `n8n/hisaab_agent_workflow.json`
3. Update all credential references to point to the credentials you created in Step 3
4. Update `YOUR_PHONE_NUMBER_ID` placeholder in the two **Send message** nodes

### Import Tools Sub-Workflow
1. **Import from file** → Select `n8n/hisaab_tools_subworkflow.json`
2. Replace `YOUR_PROJECT_ID` and `YOUR_SUPABASE_SERVICE_ROLE_KEY` placeholders in all HTTP Request nodes
3. **Note the Workflow ID** of this sub-workflow (visible in the URL)
4. Go back to the main workflow → find all 4 `toolWorkflow` nodes → update `workflowId` to point to your sub-workflow

### Activate Both Workflows
5. Activate the **Tools Sub-Workflow** first
6. Then activate the **Main Workflow**
7. The WhatsApp Trigger will give you the webhook URL → paste this into Meta (Step 2, point 10)

---

## Architecture Overview

```
WhatsApp Message
      ↓
If1: Filter (text or audio only — drop reactions/stickers)
      ↓
Extract Message (parse sender, type, content)
      ↓
Lookup Shop (Supabase: does this phone exist?)
      ↓
If registered?
  ├── NO  → Not Registered Reply → Send message
  └── YES → Build Agent Context
                ↓
           Is Audio?
           ├── YES → Download media → Download Audio File → Transcribe (Gemini) → Set Transcribed Text
           └── NO  ──────────────────────────────────────────────────────────────┘
                ↓
           Hisaab Agent (Gemini 2.5 Flash + Postgres Memory + 4 tools)
                ↓
           Send message1 (reply to shopkeeper)

Tools Sub-Workflow (called by Agent):
  Switch on action type
  ├── log_udhaar  → Build Udhaar Body → POST /rpc/execute_udhaar_action
  ├── log_payment → Build Payment Body → POST /rpc/execute_udhaar_action
  ├── query_balance → POST /rpc/get_customer_detail
  └── list_all_customers → GET /customers
  → Format Response
```

---

## Credentials You'll Need (Summary)

| Credential | Where to Get | Used In |
|------------|-------------|---------|
| Supabase URL | Supabase → Settings → API | Lookup Shop node |
| Supabase service_role key | Supabase → Settings → API | Sub-workflow HTTP requests |
| Supabase Postgres URI | Supabase → Settings → Database | Chat Memory node |
| WhatsApp App ID + Secret | Meta Developers → App Dashboard | WA Trigger credential |
| WhatsApp permanent access token | Meta Business → System Users | WA API credentials |
| WhatsApp Phone Number ID | Meta Developers → WhatsApp | Send message nodes |
| Gemini API Key(s) | aistudio.google.com | LLM + transcription nodes |
