\set ON_ERROR_STOP on
BEGIN;

UPDATE blogs
SET cover_image_url = replace(cover_image_url, :'r2_base', :'public_base' || '/v1/resources/public')
WHERE cover_image_url LIKE :'r2_base' || '%';

UPDATE blogs
SET content = replace(content::text, :'r2_base', :'public_base' || '/v1/resources/public')::jsonb
WHERE content::text LIKE '%' || :'r2_base' || '%';

COMMIT;
