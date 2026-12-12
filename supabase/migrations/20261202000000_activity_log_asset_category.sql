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

REVOKE ALL ON FUNCTION public.get_shared_project_v2(text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_shared_project_v2(text) TO anon, authenticated;

NOTIFY pgrst, 'reload schema';
