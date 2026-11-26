USE karan_shop;

-- Apply once to databases created before the admin/customer account controls.
ALTER TABLE users
    ADD COLUMN active BOOLEAN NOT NULL DEFAULT TRUE AFTER role;
