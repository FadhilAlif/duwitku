import { corsHeaders, jsonError, jsonSuccess } from '../_shared/cors.ts';
import {
  authenticateAndLoadContext,
  callGeminiJson,
  normalizeTransactionItems,
} from '../_shared/supabase_context.ts';

const voiceResponseSchema = {
  type: 'ARRAY',
  items: {
    type: 'OBJECT',
    properties: {
      description: { type: 'STRING' },
      amount: { type: 'NUMBER' },
      type: { type: 'STRING', enum: ['expense', 'income'] },
      category_id: { type: 'INTEGER', nullable: true },
      wallet_id: { type: 'STRING', nullable: true },
    },
    required: ['description', 'amount', 'type'],
  },
};

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonError('METHOD_NOT_ALLOWED', 'Metode HTTP tidak didukung.', 405);
  }

  const auth = await authenticateAndLoadContext(req);
  if (!auth.ok) {
    return jsonError(
      auth.error.code,
      auth.error.message,
      auth.error.status,
      auth.error.errors,
    );
  }

  let body: Record<string, unknown>;
  try {
    body = await req.json();
  } catch {
    return jsonError('INVALID_JSON', 'Payload JSON tidak valid.', 400);
  }

  const transcript =
    typeof body.transcript === 'string' ? body.transcript.trim() : '';
  if (!transcript) {
    return jsonError(
      'VALIDATION_ERROR',
      'Transkrip suara tidak boleh kosong.',
      400,
    );
  }

  const categoriesJson = JSON.stringify(auth.context.categories);
  const walletsJson = JSON.stringify(auth.context.wallets);

  const prompt = `Ekstrak satu atau lebih transaksi keuangan dari teks Bahasa Indonesia berikut:
"${transcript}"

Aturan:
1. "description": deskripsi singkat transaksi.
2. "amount": nominal angka positif dalam Rupiah (mis. "18 ribu" -> 18000, "1,5 juta" -> 1500000).
3. "type": "expense" untuk pengeluaran, "income" untuk pemasukan.
4. "category_id": pilih id paling relevan dari daftar kategori berikut (atau null jika tidak yakin): ${categoriesJson}
5. "wallet_id": pilih id paling relevan dari daftar dompet berikut jika disebutkan (atau null jika tidak disebutkan): ${walletsJson}
Jika teks tidak mengandung transaksi valid, kembalikan array kosong [].`;

  const geminiResult = await callGeminiJson({
    parts: [{ text: prompt }],
    responseSchema: voiceResponseSchema,
  });

  if (!geminiResult.ok) {
    return jsonError(
      geminiResult.error.code,
      geminiResult.error.message,
      geminiResult.error.status,
      geminiResult.error.errors,
    );
  }

  const items = normalizeTransactionItems(geminiResult.data, auth.context);
  return jsonSuccess({ items });
});
