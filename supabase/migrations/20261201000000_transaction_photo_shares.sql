ALTER TABLE public.transactions
  ADD COLUMN IF NOT EXISTS photo_path text,
  ADD COLUMN IF NOT EXISTS photo_mime text;

ALTER TABLE public.project_shares
  ADD COLUMN IF NOT EXISTS can_view_photos boolean NOT NULL DEFAULT false;

INSERT INTO storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
VALUES (
  'dnr-tx-photo-ciphertext',
  'dnr-tx-photo-ciphertext',
  false,
  10485788,
  ARRAY['application/octet-stream']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "dnr photo upload by superuser" ON storage.objects;
CREATE POLICY "dnr photo upload by superuser"
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'dnr-tx-photo-ciphertext'
    AND public.is_superuser()
  );

DROP POLICY IF EXISTS "dnr photo read by superuser" ON storage.objects;
CREATE POLICY "dnr photo read by superuser"
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'dnr-tx-photo-ciphertext'
    AND public.is_superuser()
  );

DROP POLICY IF EXISTS "dnr photo update by superuser" ON storage.objects;
CREATE POLICY "dnr photo update by superuser"
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'dnr-tx-photo-ciphertext'
    AND public.is_superuser()
  )
  WITH CHECK (
    bucket_id = 'dnr-tx-photo-ciphertext'
    AND public.is_superuser()
  );

DROP POLICY IF EXISTS "dnr photo delete by superuser" ON storage.objects;
CREATE POLICY "dnr photo delete by superuser"
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'dnr-tx-photo-ciphertext'
    AND public.is_superuser()
  );

CREATE OR REPLACE FUNCTION public.create_project_share_v2(
  p_project_id uuid,
  p_token text,
  p_label text DEFAULT NULL::text,
  p_can_view_photos boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_user_id uuid;
  v_hash text;
BEGIN
  v_user_id := auth.uid();

  IF v_user_id IS NULL OR NOT public.is_superuser() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  IF p_token IS NULL OR length(p_token) < 32 THEN
    RAISE EXCEPTION 'Invalid share token';
  END IF;

  v_hash := encode(
    extensions.digest(convert_to(p_token, 'UTF8'), 'sha256'),
    'hex'
  );

  INSERT INTO public.project_shares (
    project_id,
    token_hash,
    label,
    created_by,
    can_view_photos
  )
  VALUES (
    p_project_id,
    v_hash,
    p_label,
    v_user_id,
    COALESCE(p_can_view_photos, false)
  );

  RETURN jsonb_build_object('success', true, 'token', p_token);
END;
$function$;

CREATE OR REPLACE FUNCTION public.get_shared_project_v2(p_token text)
RETURNS jsonb
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_project public.projects%ROWTYPE;
  v_can_view_photos boolean := false;
  v_result jsonb;
BEGIN
  SELECT pr.*
    INTO v_project
  FROM public.project_shares sh
  JOIN public.projects pr ON pr.id = sh.project_id
  WHERE sh.token_hash = encode(
    extensions.digest(convert_to(COALESCE(p_token, ''), 'UTF8'), 'sha256'),
    'hex'
  )
    AND sh.active = true
  LIMIT 1;

  IF v_project.id IS NULL THEN
    RETURN jsonb_build_object(
      'project', NULL,
      'transactions', '[]'::jsonb,
      'can_view_photos', false
    );
  END IF;

  SELECT COALESCE(sh.can_view_photos, false)
    INTO v_can_view_photos
  FROM public.project_shares sh
  WHERE sh.token_hash = encode(
    extensions.digest(convert_to(COALESCE(p_token, ''), 'UTF8'), 'sha256'),
    'hex'
  )
    AND sh.active = true
  LIMIT 1;

  SELECT jsonb_build_object(
    'project',
    jsonb_build_object(
      'id', v_project.id,
      'name', v_project.name,
      'code', v_project.code
    ),
    'can_view_photos', v_can_view_photos,
    'transactions',
    COALESCE(
      (
        SELECT jsonb_agg(
          jsonb_build_object(
            'id', t.id,
            'transaction_date', t.transaction_date,
            'type', t.type,
            'amount', t.amount,
            'description', t.description,
            'quantity', t.quantity,
            'unit', t.unit,
            'party', t.party,
            'reference_no', t.reference_no,
            'note', t.note,
            'photo_status', CASE
              WHEN t.photo_path IS NULL THEN 'Kosong'
              ELSE 'Foto'
            END,
            'photo_mime', CASE
              WHEN v_can_view_photos THEN t.photo_mime
              ELSE NULL
            END
          )
          ORDER BY t.transaction_date DESC, t.created_at DESC
        )
        FROM public.transactions t
        WHERE t.project_id = v_project.id
      ),
      '[]'::jsonb
    )
  )
  INTO v_result;

  RETURN v_result;
END;
$function$;

REVOKE ALL ON FUNCTION public.create_project_share_v2(uuid, text, text, boolean) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_project_share_v2(uuid, text, text, boolean) TO authenticated;

REVOKE ALL ON FUNCTION public.get_shared_project_v2(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_shared_project_v2(text) TO anon, authenticated;

NOTIFY pgrst, 'reload schema';
