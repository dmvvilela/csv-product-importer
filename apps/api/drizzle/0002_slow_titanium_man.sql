-- Remove duplicate products keeping only the latest per name before adding unique constraint
DELETE FROM "products" WHERE id NOT IN (
  SELECT MAX(id) FROM "products" GROUP BY name
);--> statement-breakpoint
DROP INDEX "idx_products_name";--> statement-breakpoint
CREATE UNIQUE INDEX "idx_products_name" ON "products" USING btree ("name");