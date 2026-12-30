import { corsHeaders, jsonError, jsonSuccess } from '../_shared/cors.ts';
import {
  authenticateAndLoadContext,
  callGeminiJson,
  normalizeTransactionItems,
} from '../_shared/supabase_context.ts';

const MAX_BASE64_LENGTH = 10 * 1024 * 1024; // ~7.5MB binary image

const receiptResponseSchema = {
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

  const imageBase64 =
    typeof body.image_base64 === 'string' ? body.image_base64.trim() : '';
  const mimeType =
    typeof body.mime_type === 'string' && body.mime_type.trim().length > 0
      ? body.mime_type.trim()
      : 'image/jpeg';

  if (!imageBase64) {
    return jsonError(
      'VALIDATION_ERROR',
      'Gambar struk tidak boleh kosong.',
      400,
    );
  }
  if (imageBase64.length > MAX_BASE64_LENGTH) {
    return jsonError(
      'PAYLOAD_TOO_LARGE',
      'Ukuran gambar struk terlalu besar (maksimal ~7.5 MB).',
      413,
    );
  }

  const categoriesJson = JSON.stringify(auth.context.categories);
  const walletsJson = JSON.stringify(auth.context.wallets);

  const prompt = `Analisis foto struk belanja/pembayaran berikut untuk aplikasi keuangan pribadi Indonesia (Duwitku).
Ekstrak setiap item transaksi (atau total akhir jika hanya satu transaksi jelas).
Aturan:
1. "description": nama singkat barang/jasa/merchant dalam Bahasa Indonesia.
2. "amount": nominal angka positif dalam Rupiah (tanpa titik/koma ribuan).
3. "type": "expense" atau "income".
4. "category_id": pilih id yang paling cocok dari daftar kategori berikut (atau null jika tidak yakin): ${categoriesJson}
5. "wallet_id": jika metode pembayaran terlihat pada struk (mis. QRIS, Gopay, OVO, BCA, Tunai/Cash), cocokkan dengan id dari daftar dompet berikut (atau null jika tidak terlihat): ${walletsJson}
Kembalikan HANYA array JSON sesuai skema.`;

  const geminiResult = await callGeminiJson({
    parts: [
      { text: prompt },
      {
        inline_data: {
          mime_type: mimeType,
          data: imageBase64,
        },
      },
    ],
    responseSchema: receiptResponseSchema,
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
