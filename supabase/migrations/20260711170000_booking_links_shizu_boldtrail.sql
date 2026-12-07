-- Client request:
--   - Remove "Book with Gurpreet" from the Support booking links.
--   - Fold "Boldtrail 1-on-1" into Shizu's note (alongside Business & Marketing Consultation).
-- Rebuilds the links array: drops Gurpreet, updates Shizu's note, preserves order + the rest.
UPDATE public.portal_settings
SET value = jsonb_set(
  value,
  '{links}',
  (
    SELECT COALESCE(jsonb_agg(
      CASE WHEN elem->>'label' = 'Book with Shizu'
           THEN jsonb_set(elem, '{note}', '"Business & Marketing Consultation · Boldtrail 1-on-1"')
           ELSE elem END
      ORDER BY ord
    ), '[]'::jsonb)
    FROM jsonb_array_elements(value->'links') WITH ORDINALITY AS t(elem, ord)
    WHERE elem->>'label' <> 'Book with Gurpreet'
  )
)
WHERE key = 'booking_links';
