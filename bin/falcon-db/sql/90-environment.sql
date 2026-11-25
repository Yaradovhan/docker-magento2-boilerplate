-- Falcon DB build, step 90: per-environment settings (URLs, search index).
-- Session variables (set by build.sh):
--   @base_url        e.g. https://falcon.m2.loc/  |  https://falcon.magelab.dev/  |  https://falconbrakes.com/
--   @search_engine   opensearch (local) | elasticsearch7 (server)
--   @search_prefix   falcon_cdr_local | falcon_dev | falcon_prod  (NEVER cdr_prod: the server ES is shared with CDR)
--   @search_host     opensearch (docker service) | localhost (server)
-- Idempotent.

DELETE FROM core_config_data WHERE scope <> 'default' AND (
     path LIKE 'web/unsecure/base%' OR path LIKE 'web/secure/base%' OR path LIKE 'web/cookie/cookie_domain'
  OR path LIKE 'catalog/search/%');
DELETE FROM core_config_data WHERE path IN (
  'web/unsecure/base_link_url', 'web/secure/base_link_url',
  'web/unsecure/base_media_url', 'web/secure/base_media_url',
  'web/unsecure/base_static_url', 'web/secure/base_static_url');

INSERT INTO core_config_data (scope, scope_id, path, value) VALUES
  ('default', 0, 'web/unsecure/base_url', @base_url),
  ('default', 0, 'web/secure/base_url', @base_url),
  ('default', 0, 'web/secure/use_in_frontend', '1'),
  ('default', 0, 'web/secure/use_in_adminhtml', '1'),
  ('default', 0, 'web/cookie/cookie_domain', NULL),
  ('default', 0, 'catalog/search/engine', @search_engine),
  ('default', 0, 'catalog/search/elasticsearch7_index_prefix', @search_prefix),
  ('default', 0, 'catalog/search/opensearch_index_prefix', @search_prefix),
  ('default', 0, 'catalog/search/elasticsearch7_server_hostname', @search_host),
  ('default', 0, 'catalog/search/elasticsearch7_server_port', '9200'),
  ('default', 0, 'catalog/search/opensearch_server_hostname', @search_host),
  ('default', 0, 'catalog/search/opensearch_server_port', '9200')
ON DUPLICATE KEY UPDATE value = VALUES(value);

-- robots.txt sitemap line pointed at crossdrilledrotors.ca
UPDATE core_config_data
SET value = REPLACE(value, 'https://www.crossdrilledrotors.ca/', @base_url)
WHERE path = 'design/search_engine_robots/custom_instructions';
