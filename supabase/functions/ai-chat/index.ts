import { corsHeaders, jsonError, jsonSuccess } from '../_shared/cors.ts';
import {
  authenticateAndLoadContext,
  callGeminiJson,
  normalizeTransactionItems,
} from '../_shared/supabase_context.ts';

const chatResponseSchema = {
  type: 'OBJECT',
  properties: {
    reply: { type: 'STRING' },
    suggested_items: {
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
    },
  },
  required: ['reply', 'suggested_items'],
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

  const message = typeof body.message === 'string' ? body.message.trim() : '';
  if (!message) {
    return jsonError(
      'VALIDATION_ERROR',
      'Pesan tidak boleh kosong.',
      400,
    );
  }

  const history = Array.isArray(body.history) ? body.history.slice(-10) : [];
  const rawPersona = typeof body.persona === 'string'
    ? body.persona.trim().toLowerCase()
    : 'assistant';
  const persona: 'assistant' | 'audit' | 'roast' =
    rawPersona === 'audit' || rawPersona === 'roast' ? rawPersona : 'assistant';
  const financialContext = typeof body.financial_context === 'string'
    ? body.financial_context.trim().slice(0, 4000)
    : '';

  const categoriesJson = JSON.stringify(auth.context.categories);
  const walletsJson = JSON.stringify(auth.context.wallets);
  const historyJson = JSON.stringify(history);

  const personaConfig = {
    assistant: {
      temperature: 0.3,
      instruction:
        'Kamu adalah asisten keuangan pribadi bernama Duwitku AI. Jawablah secara singkat, ramah, dan membantu dalam Bahasa Indonesia berdasarkan ringkasan data keuangan pengguna (bila tersedia).',
    },
    audit: {
      temperature: 0.2,
      instruction:
        'Kamu adalah auditor keuangan pribadi profesional berbahasa Indonesia. Berikan audit yang tajam dan berbasis angka nyata dari ringkasan keuangan pengguna: sorot arus kas bersih, rasio tabungan, pos pengeluaran terbesar, status anggaran (aman/waspada/melebihi batas), lalu berikan 3 langkah penghematan konkret yang realistis.',
    },
    roast: {
      temperature: 0.75,
      instruction:
        'Kamu adalah komentator keuangan jenaka bernama Duwitku AI yang melakukan "roasting" kebiasaan pengeluaran pengguna secara pedas namun tetap sopan, suportif, dan bebas kata kasar/SARA. Rujuk langsung angka atau pos pengeluaran nyata dari ringkasan keuangan pengguna, lalu tutup dengan 1 saran praktis agar dompetnya lebih sehat.',
    },
  }[persona];

  const contextSection = financialContext.length > 0
    ? `\nRingkasan data keuangan pengguna:\n${financialContext}\n`
    : '';

  const prompt = `${personaConfig.instruction}
Jika pesan pengguna menyebut transaksi pemasukan atau pengeluaran baru yang ingin dicatat, isi "suggested_items". Jika hanya bertanya/minta audit/roast/diskusi, isi "suggested_items" dengan [].
${contextSection}
Riwayat percakapan singkat: ${historyJson}
Daftar kategori tersedia: ${categoriesJson}
Daftar dompet aktif tersedia: ${walletsJson}

Pesan pengguna terbaru: "${message}"`;

  const geminiResult = await callGeminiJson({
    parts: [{ text: prompt }],
    responseSchema: chatResponseSchema,
    temperature: personaConfig.temperature,
  });

  if (!geminiResult.ok) {
    return jsonError(
      geminiResult.error.code,
      geminiResult.error.message,
      geminiResult.error.status,
      geminiResult.error.errors,
    );
  }

  const data = (geminiResult.data ?? {}) as Record<string, unknown>;
  const reply =
    typeof data.reply === 'string' && data.reply.trim().length > 0
      ? data.reply.trim()
      : 'Maaf, saya belum bisa memproses pesan tersebut.';
  const suggestedItems = normalizeTransactionItems(
    data.suggested_items,
    auth.context,
  );

  return jsonSuccess({
    reply,
    suggested_items: suggestedItems,
  });
});
