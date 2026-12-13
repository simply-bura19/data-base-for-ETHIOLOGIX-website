# EthioLogix database (PostgreSQL + Prisma)

Files
- `prisma/schema.prisma` – all tables, enums and relations
- `constraints.sql` – partial unique indexes and CHECK rules Prisma cannot express

Setup
1. Put `schema.prisma` in the backend at `prisma/schema.prisma`.
2. Set `DATABASE_URL="postgresql://USER:PASSWORD@localhost:5432/ethiologix"` in `.env`.
3. `npx prisma migrate dev --name init`
4. Create an empty migration (`--create-only --name extra_constraints`), paste in `constraints.sql`, then run `npx prisma migrate dev`.
5. `npx prisma studio` to browse the tables.

Rules that must also be enforced in service code (inside a transaction)
- Booking status transitions (BR-04, BR-10) and shipment dispatch checks (BR-05)
- Storage capacity: check and update `Warehouse.availableCapacity` together when a StorageBooking is confirmed, amended or completed (FR-94, BR-11)
- Subscription plan limits (BR-16)
