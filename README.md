# ShopM — Multi-vendor Marketplace

ShopM is a multi-vendor marketplace where independent sellers register shops, manage their own products and orders, and receive payments directly from buyers.

## Product roles
- **Customer:** discover shops and products, place orders, pay the selected shop, and track delivery.
- **Seller:** create and manage a shop, publish products, verify incoming payments, and fulfill orders.
- **Administrator:** review shops, moderate listings, manage users, and oversee marketplace operations.

## Core order lifecycle
1. Customer places an order for products from one shop.
2. The order is created with a pending-payment status.
3. Customer pays the shop using its configured payment instructions.
4. Seller verifies payment and marks the order paid.
5. Seller processes and ships the order.
6. Customer confirms receipt; the order is completed.

Payment screenshots are evidence only; they must not automatically mark an order as paid. Payment confirmation is performed by the seller or a verified payment-provider integration.

## Planned technology
- Frontend: React, TypeScript, Vite
- Backend: Supabase (PostgreSQL, Auth, Row Level Security)
- Product media: Cloudinary
- Source control: GitHub

## Security principles
- Enforce shop ownership and role permissions in database policies, not only in the UI.
- Keep service-role and provider secrets on trusted server-side code.
- Validate stock, price, seller ownership, and order state transitions on the server.
- Keep payment verification separate from customer-submitted proof.

## Development status
Initial repository setup. Implementation will be delivered incrementally with database migrations, RLS policies, application screens, and tests.
