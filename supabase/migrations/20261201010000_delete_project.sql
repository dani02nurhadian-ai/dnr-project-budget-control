CREATE OR REPLACE FUNCTION public.delete_project_v1(p_project_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public', 'extensions'
AS $function$
DECLARE
  v_deleted_count integer;
BEGIN
  IF auth.uid() IS NULL OR NOT public.is_superuser() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  DELETE FROM public.project_shares
  WHERE project_id = p_project_id;

  DELETE FROM public.transactions
  WHERE project_id = p_project_id;

  DELETE FROM public.projects
  WHERE id = p_project_id;

  GET DIAGNOSTICS v_deleted_count = ROW_COUNT;
  IF v_deleted_count = 0 THEN
    RAISE EXCEPTION 'Project not found';
  END IF;

  RETURN jsonb_build_object('success', true, 'deleted_project_id', p_project_id);
END;
$function$;

REVOKE ALL ON FUNCTION public.delete_project_v1(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.delete_project_v1(uuid) TO authenticated;

NOTIFY pgrst, 'reload schema';
