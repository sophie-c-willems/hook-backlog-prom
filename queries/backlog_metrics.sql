WITH ordered AS (
  SELECT job_id, state, retries,
         LAG(state) OVER (PARTITION BY job_id ORDER BY seq) AS prev_state
  FROM tar_yaml_webhooks
)
SELECT 'webhook_retry_backlog{job="' || job_id || '",state="' || state || '"} ' || retries AS metric
FROM ordered
WHERE prev_state IS NULL OR prev_state <> state
ORDER BY job_id;