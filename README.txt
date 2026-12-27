FAREWELL 2027 — PROJECT STARTER

Files:
- index.html: public event page + booking request form
- admin.html: private admin login, booking list, approval, ticket-code check-in
- supabase_setup.sql: database tables, policies and RPC functions

IMPORTANT:
This is a deployable starter, not a live payment system. It does not collect money or verify UPI automatically. Do not announce bookings as confirmed until an organiser verifies payment. A trusted adult should supervise any real payments and handling of attendee personal data.

1) Supabase SQL
- First inspect your existing public tables. This script reuses the existing public.bookings and public.admin_users names, so DO NOT run it blindly on a database with old incompatible columns.
- It creates separate farewell_event_v2 and farewell_tickets_v2 tables and v2 RPC functions.
- If existing public.bookings has different columns, stop and ask for a migration tailored to the exact schema. Never drop existing tables.

2) Configure both HTML files
Replace PASTE_YOUR_SUPABASE_PROJECT_URL with your project URL.
Replace PASTE_YOUR_PUBLISHABLE_KEY with the publishable key (sb_publishable_...).
Never put a secret/service-role key in HTML, GitHub, screenshots, or chat.

3) Admin setup
- Create the organiser's Supabase Auth user.
- After confirming the exact auth user UUID in Supabase Auth > Users, insert that UUID into public.admin_users:
  INSERT INTO public.admin_users(user_id,role) VALUES ('YOUR_AUTH_USER_UUID','admin')
  ON CONFLICT(user_id) DO UPDATE SET role='admin';
- Use a unique strong password; do not share admin login.

4) GitHub Pages
- Upload index.html to the repository root.
- Upload admin.html to the repository root. Admin page URL becomes /admin.html.
- Do not upload this README or SQL as a public webpage if you do not want them visible; SQL can remain local.

5) Before real use
- Test booking capacity and admin approval with dummy data.
- Confirm RLS and admin-only access.
- Add a proper payment provider and server-side verified webhooks before accepting online payments.
- Consider a QR code generator and camera scanner UI after the ticket issuance flow is tested. Current check-in accepts a ticket code typed into admin.html; it is not a camera QR scanner.
- GitHub Pages is public. Do not put personal attendee records there.
