export const corsHeaders: Record<string, string> = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

export function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      'Content-Type': 'application/json',
    },
  });
}

export function jsonSuccess(
  payload: Record<string, unknown>,
  status = 200,
): Response {
  return jsonResponse({ success: true, ...payload }, status);
}

export function jsonError(
  code: string,
  message: string,
  status = 400,
  errors: string[] = [],
): Response {
  return jsonResponse(
    {
      success: false,
      code,
      message,
      errors,
    },
    status,
  );
}
