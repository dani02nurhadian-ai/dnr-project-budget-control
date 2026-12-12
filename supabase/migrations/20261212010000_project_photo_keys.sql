CREATE TABLE IF NOT EXISTS public.project_photo_keys (
  project_id uuid PRIMARY KEY REFERENCES public.projects(id) ON DELETE CASCADE,
  key_base64url text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now()
);

ALTER TABLE public.project_photo_keys ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.project_photo_keys FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_or_create_project_photo_key_v1(
  p_project_id uuid,
  p_key_base64url text DEFAULT NULL
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
DECLARE
  v_key text;
BEGIN
  IF auth.uid() IS NULL OR public.is_superuser() IS DISTINCT FROM true THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  IF p_project_id IS NULL THEN
    RAISE EXCEPTION 'Project is required';
  END IF;

  IF p_key_base64url IS NOT NULL
    AND p_key_base64url !~ '^[A-Za-z0-9_-]{43}$' THEN
    RAISE EXCEPTION 'Invalid photo key';
  END IF;

  IF p_key_base64url IS NOT NULL THEN
    INSERT INTO public.project_photo_keys (project_id, key_base64url)
    VALUES (p_project_id, p_key_base64url)
    ON CONFLICT (project_id) DO NOTHING;
  END IF;

  SELECT key_base64url
    INTO v_key
  FROM public.project_photo_keys
  WHERE project_id = p_project_id;

  RETURN v_key;
END;
$function$;

REVOKE ALL ON FUNCTION public.get_or_create_project_photo_key_v1(uuid, text) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.get_or_create_project_photo_key_v1(uuid, text) TO authenticated;

NOTIFY pgrst, 'reload schema';
