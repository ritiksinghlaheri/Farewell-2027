# Farewell 2027 — Booking System Starter

This package updates the visual page and provides a **backend database starting point**.

## Event settings currently shown
- Date: 4 January 2027
- Time: 1:00 PM onwards
- Venue: Lemon Tree Premier, Patna
- Price: ₹3,200 per pass
- Overall capacity: 100 passes
- Organisers: RITIK SINGH LAHERI AND VARYA

## Important: not live booking yet
The `index.html` file is a public information page only. It does not collect or store bookings, accept payments, reserve capacity, issue real QR tickets, or verify entry. The form deliberately tells visitors booking is not activated.

The SQL file is a starter schema, not a complete production backend. It deliberately has no public database permissions. Do not publish bank details, UPI QR images, payment references, phone numbers, or student records in this public GitHub repository.

## Adult-supervised launch checklist
1. The adult account holder creates and manages the Supabase project.
2. A developer implements server-side Edge Functions for:
   - atomic booking creation and 100-pass capacity enforcement;
   - admin-only payment approval;
   - unique ticket token generation only after approval;
   - server-side QR ticket verification and one-time check-in.
3. Enable admin authentication and test role permissions.
4. Keep Supabase service-role secrets only in server-side environment secrets. Never put them in `index.html`, GitHub, or a browser.
5. The adult organiser independently verifies incoming payments in their own UPI/bank app. Never request or store UPI PINs, OTPs, passwords or bank login details.
6. Add a privacy notice, organiser contact, cancellation/refund policy, and confirm venue approval/capacity.
7. Test duplicate submissions, simultaneous bookings near capacity, rejected payments, QR reuse, and check-in before announcing sales.

## Publish the updated page
Replace the repository's root `index.html` with this package's `index.html`, then commit the change. GitHub Pages will redeploy the static page. The SQL file should not be uploaded to the public website repository; keep it with the adult-managed backend setup.
