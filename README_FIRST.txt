FAREWELL 2027 - FINAL WORKFLOW UPDATE

FILES
- index.html: public website, booking, payment instructions, Find My Booking/Pass, UTR submission, approved-pass PDF download, WhatsApp group link.
- admin.html: existing admin dashboard plus cash booking creation.
- farewell_2027_final_addon.sql: additive Supabase functions required by the new features.

IMPORTANT INSTALL ORDER
1. Open the existing Farewell Supabase project -> SQL Editor.
2. Review and run farewell_2027_final_addon.sql. It creates three additive functions and does not drop tables or bookings.
3. Upload/replace index.html and admin.html in the ROOT of the existing GitHub Pages repository (same folder as current index.html).
4. Wait for GitHub Pages deployment, then test with a dummy booking before sharing publicly.

NEW WORKFLOWS
- Online guest creates booking; payment stays pending until the organiser checks the actual bank transaction and approves it.
- Guest can later use Find My Booking / Pass with booking reference + full registered phone number.
- Guest may submit UTR after booking. UTR submission does NOT verify payment.
- Admin creates cash booking only after receiving cash; booking appears pending and must be approved to issue tickets.
- Approved guest can retrieve their ticket QR codes and generate a PDF from Find My Booking / Pass.
- Admin can still approve/reject, download PDFs and check in tickets.
- WhatsApp group link is available on the public page. Guests join voluntarily; approval should be confirmed before joining.

TEST BEFORE LAUNCH
- Test a dummy online booking and verify it appears in admin.
- Test lookup with correct and incorrect booking reference/phone.
- Test UTR submission and confirm it appears in admin payment reference column.
- Create a cash test booking, approve it, then test guest lookup and PDF.
- Scan the generated QR with admin check-in and confirm one-time check-in.
- Delete/reject all test bookings before real launch.

LIMITATIONS / SAFETY
- UPI payments are not automatically verified. The organiser must verify the transaction in the receiving bank account before approving.
- Do not approve based only on screenshots or a typed UTR.
- The public lookup requires the exact booking reference and full registered phone number. Do not share either publicly.
- This update does not send automated WhatsApp messages or add people to groups; it provides an opt-in invite link.
- The cash form is admin-only and requires the admin to confirm cash was physically received.
