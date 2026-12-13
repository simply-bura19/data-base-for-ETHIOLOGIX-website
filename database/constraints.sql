-- EthioLogix: rules Prisma cannot express in schema.prisma.
-- Run AFTER the first migration, e.g.:
--   npx prisma migrate dev --name init
--   npx prisma migrate dev --create-only --name extra_constraints
--   (paste this file into the generated migration.sql, then run `npx prisma migrate dev`)
-- Column names are camelCase, so they must be double-quoted.

-- BR-08 / FR-32 / FR-38 / NFR-11: no conflicting ACTIVE assignments
CREATE UNIQUE INDEX uq_active_assignment_per_driver
  ON driver_assignments ("driverProfileId") WHERE status = 'ACTIVE';
CREATE UNIQUE INDEX uq_active_assignment_per_vehicle
  ON driver_assignments ("vehicleId") WHERE status = 'ACTIVE';
CREATE UNIQUE INDEX uq_active_assignment_per_booking
  ON driver_assignments ("bookingId") WHERE status = 'ACTIVE';

-- UserRole: unique(userId, roleId, organizationId) ignores NULL org, so also guard platform-wide roles
CREATE UNIQUE INDEX uq_user_role_platform
  ON user_roles ("userId", "roleId") WHERE "organizationId" IS NULL;

-- A verification submission is for exactly one subject
ALTER TABLE verification_submissions ADD CONSTRAINT ck_verification_one_subject
  CHECK (("organizationId" IS NOT NULL)::int + ("driverProfileId" IS NOT NULL)::int = 1);

-- A vehicle belongs to exactly one owner (company fleet or independent driver)
ALTER TABLE vehicles ADD CONSTRAINT ck_vehicle_one_owner
  CHECK (("ownerOrganizationId" IS NOT NULL)::int + ("ownerDriverId" IS NOT NULL)::int = 1);

-- A company driver must have an organization; an independent driver must not
ALTER TABLE driver_profiles ADD CONSTRAINT ck_driver_type_org
  CHECK (("driverType" = 'COMPANY' AND "organizationId" IS NOT NULL)
      OR ("driverType" = 'INDEPENDENT' AND "organizationId" IS NULL));

-- NFR-12 / BR-11: warehouse capacity can never go negative or above total
ALTER TABLE warehouses ADD CONSTRAINT ck_warehouse_capacity
  CHECK ("totalCapacity" > 0 AND "availableCapacity" >= 0 AND "availableCapacity" <= "totalCapacity");

-- Money and date sanity
ALTER TABLE transport_offers   ADD CONSTRAINT ck_offer_price_positive    CHECK (price > 0);
ALTER TABLE bookings           ADD CONSTRAINT ck_booking_price_positive  CHECK ("agreedPrice" > 0);
ALTER TABLE storage_requests   ADD CONSTRAINT ck_storage_req_capacity    CHECK ("requiredCapacity" > 0);
ALTER TABLE storage_bookings   ADD CONSTRAINT ck_storage_book_capacity   CHECK ("reservedCapacity" > 0);
ALTER TABLE freight_requests   ADD CONSTRAINT ck_freight_dates           CHECK ("expectedDeliveryDate" >= "pickupDate");
ALTER TABLE storage_requests   ADD CONSTRAINT ck_storage_req_dates       CHECK ("expectedEndDate" >= "expectedArrival");
ALTER TABLE storage_bookings   ADD CONSTRAINT ck_storage_book_dates      CHECK ("endDate" >= "startDate");
