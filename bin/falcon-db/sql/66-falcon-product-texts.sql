-- Falcon DB build, step 66: generated product texts (description + short_description, all 190,943 products)
-- end with CDR's "Shipped from our Mississauga warehouse, with duties and taxes included." -> Falcon's US line,
-- the same one the generator now writes (Wording closingLine in the virtual-catalog module di.xml).
-- Idempotent.

UPDATE catalog_product_entity_text t
JOIN eav_attribute a ON a.attribute_id = t.attribute_id
    AND a.entity_type_id = 4 AND a.attribute_code IN ('description', 'short_description')
SET t.value = REPLACE(t.value,
    'Shipped from our Mississauga warehouse, with duties and taxes included.',
    'Free shipping across the USA on orders over $100.')
WHERE t.value LIKE '%Mississauga warehouse%';
