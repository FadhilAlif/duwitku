import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

export interface CategoryContext {
  id: number;
  name: string;
  type: 'income' | 'expense';
}

export interface WalletContext {
  id: string;
  name: string;
  type: string;
}

export interface AuthenticatedContext {
  userId: string;
  categories: CategoryContext[];
  wallets: WalletContext[];
}

export interface ContextFailure {
  code: string;
  message: string;
  status: number;
  errors?: string[];
}

export async function authenticateAndLoadContext(
  req: Request,
): Promise<
  { ok: true; context: AuthenticatedContext } | { ok: false; error: ContextFailure }
> {
  const authHeader = req.headers.get('Authorization');
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return {
      ok: false,
      error: {
        code: 'UNAUTHORIZED',
        message: 'Sesi login tidak ditemukan. Silakan login kembali.',
        status: 401,
      },
    };
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL');
  const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY');
  if (!supabaseUrl || !supabaseAnonKey) {
    return {
      ok: false,
      error: {
        code: 'SERVER_CONFIG_ERROR',
        message: 'Konfigurasi server Supabase belum lengkap.',
        status: 500,
      },
    };
  }

  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    global: {
      headers: { Authorization: authHeader },
    },
  });

  const {
    data: { user },
    error: authError,
  } = await supabase.auth.getUser();

  if (authError || !user) {
    return {
      ok: false,
      error: {
        code: 'UNAUTHORIZED',
        message: 'Token sesi tidak valid atau sudah kedaluwarsa.',
        status: 401,
      },
    };
  }

  const [categoriesResult, walletsResult] = await Promise.all([
    supabase
      .from('categories')
      .select('id, name, type')
      .neq('name', 'Duwitku Bot')
      .order('name', { ascending: true }),
    supabase
      .from('wallets')
      .select('id, name, type')
      .eq('is_active', true)
      .order('name', { ascending: true }),
  ]);

  if (categoriesResult.error) {
    return {
      ok: false,
      error: {
        code: 'CONTEXT_LOAD_ERROR',
        message: 'Gagal memuat daftar kategori pengguna.',
        status: 500,
        errors: [categoriesResult.error.message],
      },
    };
  }

  if (walletsResult.error) {
    return {
      ok: false,
      error: {
        code: 'CONTEXT_LOAD_ERROR',
        message: 'Gagal memuat daftar dompet pengguna.',
        status: 500,
        errors: [walletsResult.error.message],
      },
    };
  }

  return {
    ok: true,
    context: {
      userId: user.id,
      categories: (categoriesResult.data ?? []) as CategoryContext[],
      wallets: (walletsResult.data ?? []) as WalletContext[],
    },
  };
}

export async function callGeminiJson(params: {
  parts: Array<Record<string, unknown>>;
  responseSchema: Record<string, unknown>;
}): Promise<
  { ok: true; data: unknown } | { ok: false; error: ContextFailure }
> {
  const apiKey = Deno.env.get('GEMINI_API_KEY');
  if (!apiKey) {
    return {
      ok: false,
      error: {
        code: 'AI_CONFIG_ERROR',
        message: 'Layanan AI belum dikonfigurasi pada server.',
        status: 500,
      },
    };
  }

  const model = Deno.env.get('GEMINI_MODEL') ?? 'gemini-3.5-flash-lite';
  const endpoint =
    `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent`;

  let response: Response;
  try {
    response = await fetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': apiKey,
      },
      body: JSON.stringify({
        contents: [{ parts: params.parts }],
        generationConfig: {
          responseMimeType: 'application/json',
          responseSchema: params.responseSchema,
        },
      }),
    });
  } catch (err) {
    return {
      ok: false,
      error: {
        code: 'AI_NETWORK_ERROR',
        message: 'Tidak dapat terhubung ke layanan AI. Coba beberapa saat lagi.',
        status: 502,
        errors: [err instanceof Error ? err.message : String(err)],
      },
    };
  }

  if (!response.ok) {
    const errText = await response.text();
    const isQuota = response.status === 429;
    return {
      ok: false,
      error: {
        code: isQuota ? 'AI_QUOTA_EXCEEDED' : 'AI_UPSTREAM_ERROR',
        message: isQuota
          ? 'Batas penggunaan AI sementara tercapai. Silakan coba lagi nanti.'
          : 'Layanan AI gagal memproses permintaan.',
        status: isQuota ? 429 : 502,
        errors: [errText.slice(0, 300)],
      },
    };
  }

  const payload = await response.json();
  const parts = payload?.candidates?.[0]?.content?.parts;
  let rawText = '';
  if (Array.isArray(parts)) {
    const nonThoughtTexts = parts
      .filter((part) => part && typeof part === 'object' && part.thought !== true)
      .map((part) => (typeof part.text === 'string' ? part.text : ''))
      .filter((text) => text.trim().length > 0);
    if (nonThoughtTexts.length > 0) {
      rawText = nonThoughtTexts.join('\n');
    } else {
      const firstText = parts.find(
        (part) =>
          part &&
          typeof part === 'object' &&
          typeof part.text === 'string' &&
          part.text.trim().length > 0,
      );
      if (firstText) rawText = firstText.text;
    }
  }
  if (rawText.trim().length === 0) {
    return {
      ok: false,
      error: {
        code: 'AI_EMPTY_RESPONSE',
        message: 'AI tidak mengembalikan hasil yang dapat diproses.',
        status: 502,
      },
    };
  }

  try {
    return { ok: true, data: JSON.parse(rawText) };
  } catch (err) {
    return {
      ok: false,
      error: {
        code: 'AI_PARSE_ERROR',
        message: 'Format respons AI tidak valid.',
        status: 502,
        errors: [err instanceof Error ? err.message : String(err)],
      },
    };
  }
}

export function normalizeTransactionItems(
  rawItems: unknown,
  context: AuthenticatedContext,
): Array<{
  description: string;
  amount: number;
  type: 'income' | 'expense';
  category_id: number | null;
  wallet_id: string | null;
}> {
  if (!Array.isArray(rawItems)) return [];

  const validCategoryIds = new Set(context.categories.map((c) => c.id));
  const validWalletIds = new Set(context.wallets.map((w) => w.id));

  const normalized = [];
  for (const item of rawItems) {
    if (!item || typeof item !== 'object') continue;
    const record = item as Record<string, unknown>;
    const amount = Number(record.amount);
    if (!Number.isFinite(amount) || amount <= 0) continue;

    const description = String(record.description ?? '').trim();
    if (!description) continue;

    const type: 'income' | 'expense' =
      record.type === 'income' ? 'income' : 'expense';

    const rawCategoryId =
      record.category_id === null || record.category_id === undefined
        ? null
        : Number(record.category_id);
    const categoryId =
      rawCategoryId !== null && validCategoryIds.has(rawCategoryId)
        ? rawCategoryId
        : null;

    const rawWalletId =
      typeof record.wallet_id === 'string' && record.wallet_id.trim().length > 0
        ? record.wallet_id.trim()
        : null;
    const walletId =
      rawWalletId !== null && validWalletIds.has(rawWalletId)
        ? rawWalletId
        : null;

    normalized.push({
      description,
      amount,
      type,
      category_id: categoryId,
      wallet_id: walletId,
    });
  }

  return normalized;
}
