-- The event trigger remains installed; client roles must not invoke its SECURITY DEFINER function through the Data API.
REVOKE EXECUTE ON FUNCTION public.rls_auto_enable() FROM PUBLIC, anon, authenticated;
