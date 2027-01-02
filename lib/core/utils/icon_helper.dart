import 'package:flutter/material.dart';

/// Nada warna semantik kategori yang dipetakan ke token [DuwitkuColors] di UI.
enum CategoryColorTone {
  emerald,
  coral,
  amber,
  teal,
  blue,
  orange,
  violet,
  pink,
  gold,
}

/// Spesifikasi visual lengkap untuk satu ikon kategori Duwitku.
class CategoryIconSpec {
  const CategoryIconSpec({
    required this.key,
    required this.label,
    required this.group,
    required this.emoji,
    required this.icon,
    required this.tone,
    this.keywords = const [],
    this.showInPicker = true,
  });

  final String key;
  final String label;
  final String group;
  final String emoji;
  final IconData icon;
  final CategoryColorTone tone;
  final List<String> keywords;
  final bool showInPicker;
}

/// Katalog ikon kategori kaya visual (emoji berdimensi + fallback IconData)
/// beserta resolver saran pintar berdasarkan nama kategori Bahasa Indonesia.
class IconHelper {
  const IconHelper._();

  static const List<String> pickerGroups = [
    'Makan & Jajan',
    'Transportasi',
    'Belanja',
    'Rumah & Tagihan',
    'Keuangan',
    'Gaya Hidup',
    'Lainnya',
  ];

  static const List<CategoryIconSpec> _specs = [
    // --- Makan & Jajan ---
    CategoryIconSpec(
      key: 'restaurant',
      label: 'Makan',
      group: 'Makan & Jajan',
      emoji: '🍽️',
      icon: Icons.restaurant,
      tone: CategoryColorTone.orange,
      keywords: [
        'makan',
        'minum',
        'kuliner',
        'resto',
        'restoran',
        'warteg',
        'nasi',
        'sarapan',
        'makan siang',
        'makan malam',
        'food',
        'dining',
      ],
    ),
    CategoryIconSpec(
      key: 'ice_cream',
      label: 'Jajan',
      group: 'Makan & Jajan',
      emoji: '🍦',
      icon: Icons.icecream_rounded,
      tone: CategoryColorTone.pink,
      keywords: [
        'jajan',
        'jajanan',
        'es krim',
        'ice cream',
        'gelato',
        'cemilan',
        'camilan',
        'snack',
        'dessert',
        'manis',
      ],
    ),
    CategoryIconSpec(
      key: 'local_cafe',
      label: 'Kopi',
      group: 'Makan & Jajan',
      emoji: '☕',
      icon: Icons.local_cafe,
      tone: CategoryColorTone.amber,
      keywords: ['kopi', 'ngopi', 'coffee', 'cafe', 'kafe', 'teh', 'latte'],
    ),
    CategoryIconSpec(
      key: 'boba',
      label: 'Minuman',
      group: 'Makan & Jajan',
      emoji: '🧋',
      icon: Icons.local_drink_rounded,
      tone: CategoryColorTone.violet,
      keywords: ['boba', 'jus', 'juice', 'minuman', 'milk tea', 'drink'],
    ),
    CategoryIconSpec(
      key: 'fastfood',
      label: 'Fast Food',
      group: 'Makan & Jajan',
      emoji: '🍔',
      icon: Icons.fastfood,
      tone: CategoryColorTone.orange,
      keywords: ['burger', 'fast food', 'mcd', 'kfc', 'gorengan', 'kentang'],
    ),
    CategoryIconSpec(
      key: 'ramen',
      label: 'Mie & Bakso',
      group: 'Makan & Jajan',
      emoji: '🍜',
      icon: Icons.ramen_dining_rounded,
      tone: CategoryColorTone.coral,
      keywords: ['mie', 'ramen', 'bakso', 'soto', 'bubur', 'seblak'],
    ),
    CategoryIconSpec(
      key: 'local_pizza',
      label: 'Pizza',
      group: 'Makan & Jajan',
      emoji: '🍕',
      icon: Icons.local_pizza,
      tone: CategoryColorTone.coral,
      keywords: ['pizza', 'martabak'],
    ),
    CategoryIconSpec(
      key: 'cake',
      label: 'Kue & Roti',
      group: 'Makan & Jajan',
      emoji: '🍰',
      icon: Icons.cake_rounded,
      tone: CategoryColorTone.pink,
      keywords: ['kue', 'roti', 'bakery', 'donut', 'donat', 'cake'],
    ),
    CategoryIconSpec(
      key: 'lunch_dining',
      label: 'Bekal',
      group: 'Makan & Jajan',
      emoji: '🍱',
      icon: Icons.lunch_dining,
      tone: CategoryColorTone.amber,
      keywords: ['bekal', 'catering', 'katering', 'bento', 'lunch'],
    ),

    // --- Transportasi ---
    CategoryIconSpec(
      key: 'parking',
      label: 'Parkir',
      group: 'Transportasi',
      emoji: '🅿️',
      icon: Icons.local_parking_rounded,
      tone: CategoryColorTone.blue,
      keywords: ['parkir', 'parking', 'valet'],
    ),
    CategoryIconSpec(
      key: 'local_gas_station',
      label: 'Bensin',
      group: 'Transportasi',
      emoji: '⛽',
      icon: Icons.local_gas_station,
      tone: CategoryColorTone.coral,
      keywords: [
        'bensin',
        'bbm',
        'pertamax',
        'pertalite',
        'solar',
        'spbu',
        'shell',
        'fuel',
        'gas',
      ],
    ),
    CategoryIconSpec(
      key: 'two_wheeler',
      label: 'Motor/Ojol',
      group: 'Transportasi',
      emoji: '🛵',
      icon: Icons.two_wheeler,
      tone: CategoryColorTone.emerald,
      keywords: ['motor', 'ojol', 'ojek', 'gojek', 'grab', 'goride', 'servis'],
    ),
    CategoryIconSpec(
      key: 'directions_car',
      label: 'Mobil',
      group: 'Transportasi',
      emoji: '🚗',
      icon: Icons.directions_car,
      tone: CategoryColorTone.blue,
      keywords: ['mobil', 'transport', 'transportasi', 'gocar', 'grabcar'],
    ),
    CategoryIconSpec(
      key: 'toll',
      label: 'Tol',
      group: 'Transportasi',
      emoji: '🛣️',
      icon: Icons.toll_rounded,
      tone: CategoryColorTone.gold,
      keywords: ['tol', 'etoll', 'e-toll', 'toll', 'flazz'],
    ),
    CategoryIconSpec(
      key: 'directions_bus',
      label: 'Bus',
      group: 'Transportasi',
      emoji: '🚌',
      icon: Icons.directions_bus,
      tone: CategoryColorTone.teal,
      keywords: ['bus', 'transjakarta', 'angkot', 'travel', 'shuttle'],
    ),
    CategoryIconSpec(
      key: 'train',
      label: 'Kereta',
      group: 'Transportasi',
      emoji: '🚆',
      icon: Icons.train,
      tone: CategoryColorTone.blue,
      keywords: ['kereta', 'krl', 'mrt', 'lrt', 'whoosh', 'kai', 'commuter'],
    ),
    CategoryIconSpec(
      key: 'local_taxi',
      label: 'Taksi',
      group: 'Transportasi',
      emoji: '🚕',
      icon: Icons.local_taxi,
      tone: CategoryColorTone.amber,
      keywords: ['taksi', 'taxi', 'bluebird'],
    ),
    CategoryIconSpec(
      key: 'flight',
      label: 'Pesawat',
      group: 'Transportasi',
      emoji: '✈️',
      icon: Icons.flight,
      tone: CategoryColorTone.teal,
      keywords: ['pesawat', 'flight', 'tiket', 'liburan', 'hotel', 'trip'],
    ),

    // --- Belanja ---
    CategoryIconSpec(
      key: 'shopping_cart',
      label: 'Belanja',
      group: 'Belanja',
      emoji: '🛒',
      icon: Icons.shopping_cart,
      tone: CategoryColorTone.teal,
      keywords: [
        'belanja',
        'belanja harian',
        'belanja bulanan',
        'supermarket',
        'indomaret',
        'alfamart',
        'pasar',
        'sembako',
        'grocery',
      ],
    ),
    CategoryIconSpec(
      key: 'shopping_bag',
      label: 'Online Shop',
      group: 'Belanja',
      emoji: '🛍️',
      icon: Icons.shopping_bag,
      tone: CategoryColorTone.pink,
      keywords: [
        'shopee',
        'tokopedia',
        'lazada',
        'tiktok shop',
        'online',
        'mall',
        'shopping',
      ],
    ),
    CategoryIconSpec(
      key: 'checkroom',
      label: 'Fashion',
      group: 'Belanja',
      emoji: '👕',
      icon: Icons.checkroom,
      tone: CategoryColorTone.violet,
      keywords: ['baju', 'pakaian', 'sepatu', 'tas', 'fashion', 'outfit'],
    ),
    CategoryIconSpec(
      key: 'gift',
      label: 'Hadiah',
      group: 'Belanja',
      emoji: '🎁',
      icon: Icons.card_giftcard_rounded,
      tone: CategoryColorTone.coral,
      keywords: ['hadiah', 'kado', 'gift', 'amplop', 'kondangan', 'ultah'],
    ),
    CategoryIconSpec(
      key: 'electronics',
      label: 'Gadget',
      group: 'Belanja',
      emoji: '🎧',
      icon: Icons.headphones_rounded,
      tone: CategoryColorTone.blue,
      keywords: ['gadget', 'hp', 'laptop', 'elektronik', 'aksesori', 'charger'],
    ),

    // --- Rumah & Tagihan ---
    CategoryIconSpec(
      key: 'home',
      label: 'Rumah/Kos',
      group: 'Rumah & Tagihan',
      emoji: '🏠',
      icon: Icons.home,
      tone: CategoryColorTone.teal,
      keywords: ['rumah', 'tangga', 'kos', 'kost', 'sewa', 'kontrakan', 'kpr'],
    ),
    CategoryIconSpec(
      key: 'lightbulb',
      label: 'Listrik',
      group: 'Rumah & Tagihan',
      emoji: '💡',
      icon: Icons.lightbulb,
      tone: CategoryColorTone.gold,
      keywords: ['listrik', 'pln', 'token', 'lampu', 'utilitas'],
    ),
    CategoryIconSpec(
      key: 'water_drop',
      label: 'Air/PDAM',
      group: 'Rumah & Tagihan',
      emoji: '💧',
      icon: Icons.water_drop,
      tone: CategoryColorTone.blue,
      keywords: ['air', 'pdam', 'galon', 'aqua'],
    ),
    CategoryIconSpec(
      key: 'wifi',
      label: 'Internet',
      group: 'Rumah & Tagihan',
      emoji: '📶',
      icon: Icons.wifi,
      tone: CategoryColorTone.blue,
      keywords: ['wifi', 'internet', 'indihome', 'biznet', 'kuota', 'data'],
    ),
    CategoryIconSpec(
      key: 'phone',
      label: 'Pulsa',
      group: 'Rumah & Tagihan',
      emoji: '📱',
      icon: Icons.phone,
      tone: CategoryColorTone.teal,
      keywords: ['pulsa', 'paket', 'telkomsel', 'xl', 'indosat', 'telepon'],
    ),
    CategoryIconSpec(
      key: 'local_laundry_service',
      label: 'Laundry',
      group: 'Rumah & Tagihan',
      emoji: '🧺',
      icon: Icons.local_laundry_service,
      tone: CategoryColorTone.blue,
      keywords: ['laundry', 'cuci', 'setrika', 'sabun', 'detergen'],
    ),
    CategoryIconSpec(
      key: 'receipt',
      label: 'Tagihan',
      group: 'Rumah & Tagihan',
      emoji: '🧾',
      icon: Icons.receipt_long_rounded,
      tone: CategoryColorTone.amber,
      keywords: [
        'tagihan',
        'bill',
        'langganan',
        'subscription',
        'iuran',
        'pajak',
        'cicilan',
        'angsuran',
        'netflix',
        'spotify',
      ],
    ),

    // --- Keuangan ---
    CategoryIconSpec(
      key: 'work',
      label: 'Gaji',
      group: 'Keuangan',
      emoji: '💼',
      icon: Icons.work,
      tone: CategoryColorTone.emerald,
      keywords: ['gaji', 'salary', 'upah', 'payroll'],
    ),
    CategoryIconSpec(
      key: 'paid',
      label: 'Bonus',
      group: 'Keuangan',
      emoji: '🎉',
      icon: Icons.paid,
      tone: CategoryColorTone.gold,
      keywords: ['bonus', 'thr', 'insentif', 'komisi', 'dividen'],
    ),
    CategoryIconSpec(
      key: 'savings',
      label: 'Investasi',
      group: 'Keuangan',
      emoji: '📈',
      icon: Icons.savings,
      tone: CategoryColorTone.emerald,
      keywords: [
        'investasi',
        'saham',
        'reksadana',
        'tabungan',
        'emas',
        'bunga',
      ],
    ),
    CategoryIconSpec(
      key: 'business_center',
      label: 'Freelance',
      group: 'Keuangan',
      emoji: '💻',
      icon: Icons.business_center,
      tone: CategoryColorTone.blue,
      keywords: ['freelance', 'usaha', 'bisnis', 'proyek', 'project', 'jualan'],
    ),
    CategoryIconSpec(
      key: 'attach_money',
      label: 'Pemasukan',
      group: 'Keuangan',
      emoji: '💰',
      icon: Icons.attach_money,
      tone: CategoryColorTone.emerald,
      keywords: ['pemasukan', 'income', 'uang', 'saldo', 'profit'],
    ),
    CategoryIconSpec(
      key: 'account_balance',
      label: 'Bank',
      group: 'Keuangan',
      emoji: '🏦',
      icon: Icons.account_balance,
      tone: CategoryColorTone.teal,
      keywords: ['bank', 'admin', 'biaya transfer', 'atm'],
    ),
    CategoryIconSpec(
      key: 'account_balance_wallet',
      label: 'Dompet',
      group: 'Keuangan',
      emoji: '👛',
      icon: Icons.account_balance_wallet,
      tone: CategoryColorTone.emerald,
      keywords: ['dompet', 'wallet', 'topup', 'top up', 'gopay', 'ovo', 'dana'],
    ),
    CategoryIconSpec(
      key: 'credit_card',
      label: 'Kartu Kredit',
      group: 'Keuangan',
      emoji: '💳',
      icon: Icons.credit_card,
      tone: CategoryColorTone.violet,
      keywords: ['kartu kredit', 'credit card', 'paylater', 'debit'],
    ),
    CategoryIconSpec(
      key: 'currency_exchange',
      label: 'Cashback',
      group: 'Keuangan',
      emoji: '💱',
      icon: Icons.currency_exchange,
      tone: CategoryColorTone.teal,
      keywords: ['cashback', 'refund', 'reimburse', 'valas', 'kurs'],
    ),
    CategoryIconSpec(
      key: 'handshake',
      label: 'Piutang',
      group: 'Keuangan',
      emoji: '🤝',
      icon: Icons.handshake,
      tone: CategoryColorTone.amber,
      keywords: ['hutang', 'utang', 'piutang', 'pinjam', 'patungan'],
    ),

    // --- Gaya Hidup ---
    CategoryIconSpec(
      key: 'local_hospital',
      label: 'Kesehatan',
      group: 'Gaya Hidup',
      emoji: '🏥',
      icon: Icons.local_hospital,
      tone: CategoryColorTone.coral,
      keywords: [
        'kesehatan',
        'dokter',
        'rumah sakit',
        'klinik',
        'bpjs',
        'medical',
      ],
    ),
    CategoryIconSpec(
      key: 'medication',
      label: 'Obat',
      group: 'Gaya Hidup',
      emoji: '💊',
      icon: Icons.medication,
      tone: CategoryColorTone.coral,
      keywords: ['obat', 'apotek', 'vitamin', 'farmasi', 'suplemen'],
    ),
    CategoryIconSpec(
      key: 'fitness_center',
      label: 'Olahraga',
      group: 'Gaya Hidup',
      emoji: '🏋️',
      icon: Icons.fitness_center,
      tone: CategoryColorTone.orange,
      keywords: ['olahraga', 'gym', 'fitness', 'futsal', 'lari', 'badminton'],
    ),
    CategoryIconSpec(
      key: 'beauty',
      label: 'Skincare',
      group: 'Gaya Hidup',
      emoji: '💄',
      icon: Icons.auto_awesome_rounded,
      tone: CategoryColorTone.pink,
      keywords: ['skincare', 'kosmetik', 'makeup', 'beauty', 'parfum'],
    ),
    CategoryIconSpec(
      key: 'spa',
      label: 'Perawatan',
      group: 'Gaya Hidup',
      emoji: '💆',
      icon: Icons.spa,
      tone: CategoryColorTone.pink,
      keywords: ['spa', 'pijat', 'massage', 'facial', 'perawatan'],
    ),
    CategoryIconSpec(
      key: 'content_cut',
      label: 'Cukur',
      group: 'Gaya Hidup',
      emoji: '✂️',
      icon: Icons.content_cut,
      tone: CategoryColorTone.amber,
      keywords: ['cukur', 'potong rambut', 'barber', 'salon'],
    ),
    CategoryIconSpec(
      key: 'movie',
      label: 'Hiburan',
      group: 'Gaya Hidup',
      emoji: '🎬',
      icon: Icons.movie,
      tone: CategoryColorTone.violet,
      keywords: ['hiburan', 'bioskop', 'nonton', 'film', 'movie', 'konser'],
    ),
    CategoryIconSpec(
      key: 'sports_esports',
      label: 'Game',
      group: 'Gaya Hidup',
      emoji: '🎮',
      icon: Icons.sports_esports,
      tone: CategoryColorTone.violet,
      keywords: ['game', 'gaming', 'steam', 'playstation', 'voucher'],
    ),
    CategoryIconSpec(
      key: 'music_note',
      label: 'Musik',
      group: 'Gaya Hidup',
      emoji: '🎵',
      icon: Icons.music_note,
      tone: CategoryColorTone.pink,
      keywords: ['musik', 'music', 'lagu', 'karaoke'],
    ),

    // --- Lainnya ---
    CategoryIconSpec(
      key: 'school',
      label: 'Pendidikan',
      group: 'Lainnya',
      emoji: '🎓',
      icon: Icons.school,
      tone: CategoryColorTone.blue,
      keywords: ['pendidikan', 'kuliah', 'sekolah', 'kursus', 'les', 'spp'],
    ),
    CategoryIconSpec(
      key: 'menu_book',
      label: 'Buku',
      group: 'Lainnya',
      emoji: '📚',
      icon: Icons.menu_book,
      tone: CategoryColorTone.amber,
      keywords: ['buku', 'book', 'alat tulis', 'atk'],
    ),
    CategoryIconSpec(
      key: 'charity',
      label: 'Sedekah',
      group: 'Lainnya',
      emoji: '🤲',
      icon: Icons.volunteer_activism_rounded,
      tone: CategoryColorTone.emerald,
      keywords: ['sedekah', 'zakat', 'infaq', 'infak', 'donasi', 'amal'],
    ),
    CategoryIconSpec(
      key: 'child_care',
      label: 'Keluarga',
      group: 'Lainnya',
      emoji: '👶',
      icon: Icons.child_care,
      tone: CategoryColorTone.orange,
      keywords: ['anak', 'bayi', 'keluarga', 'ortu', 'orang tua', 'popok'],
    ),
    CategoryIconSpec(
      key: 'pets',
      label: 'Peliharaan',
      group: 'Lainnya',
      emoji: '🐾',
      icon: Icons.pets,
      tone: CategoryColorTone.amber,
      keywords: ['kucing', 'anjing', 'pet', 'peliharaan', 'vet'],
    ),
    CategoryIconSpec(
      key: 'celebration',
      label: 'Acara',
      group: 'Lainnya',
      emoji: '🥳',
      icon: Icons.celebration,
      tone: CategoryColorTone.gold,
      keywords: ['acara', 'pesta', 'event', 'nongkrong', 'hangout'],
    ),
    CategoryIconSpec(
      key: 'category',
      label: 'Umum',
      group: 'Lainnya',
      emoji: '🏷️',
      icon: Icons.category,
      tone: CategoryColorTone.teal,
      keywords: ['umum', 'lainnya', 'other'],
    ),

    // --- Legacy keys (backward compatible, hidden from picker) ---
    CategoryIconSpec(
      key: 'money',
      label: 'Uang',
      group: 'Keuangan',
      emoji: '💵',
      icon: Icons.money,
      tone: CategoryColorTone.emerald,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'payment',
      label: 'Pembayaran',
      group: 'Keuangan',
      emoji: '💳',
      icon: Icons.payment,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'local_grocery_store',
      label: 'Belanja',
      group: 'Belanja',
      emoji: '🛒',
      icon: Icons.local_grocery_store,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'local_dining',
      label: 'Makan',
      group: 'Makan & Jajan',
      emoji: '🍽️',
      icon: Icons.local_dining,
      tone: CategoryColorTone.orange,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'house',
      label: 'Rumah',
      group: 'Rumah & Tagihan',
      emoji: '🏠',
      icon: Icons.house,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'network_cell',
      label: 'Sinyal',
      group: 'Rumah & Tagihan',
      emoji: '📶',
      icon: Icons.network_cell,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'router',
      label: 'Router',
      group: 'Rumah & Tagihan',
      emoji: '📡',
      icon: Icons.router,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'power',
      label: 'Listrik',
      group: 'Rumah & Tagihan',
      emoji: '⚡',
      icon: Icons.power,
      tone: CategoryColorTone.gold,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'real_estate_agent',
      label: 'Properti',
      group: 'Rumah & Tagihan',
      emoji: '🏡',
      icon: Icons.real_estate_agent,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'medical_services',
      label: 'Medis',
      group: 'Gaya Hidup',
      emoji: '🩺',
      icon: Icons.medical_services,
      tone: CategoryColorTone.coral,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'sports',
      label: 'Olahraga',
      group: 'Gaya Hidup',
      emoji: '⚽',
      icon: Icons.sports,
      tone: CategoryColorTone.orange,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'theaters',
      label: 'Bioskop',
      group: 'Gaya Hidup',
      emoji: '🎭',
      icon: Icons.theaters,
      tone: CategoryColorTone.violet,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'casino',
      label: 'Hiburan',
      group: 'Gaya Hidup',
      emoji: '🎲',
      icon: Icons.casino,
      tone: CategoryColorTone.violet,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'auto_stories',
      label: 'Bacaan',
      group: 'Lainnya',
      emoji: '📖',
      icon: Icons.auto_stories,
      tone: CategoryColorTone.amber,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'computer',
      label: 'Komputer',
      group: 'Belanja',
      emoji: '🖥️',
      icon: Icons.computer,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'face',
      label: 'Pribadi',
      group: 'Gaya Hidup',
      emoji: '🧴',
      icon: Icons.face,
      tone: CategoryColorTone.pink,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'business',
      label: 'Bisnis',
      group: 'Keuangan',
      emoji: '🏢',
      icon: Icons.business,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'laptop',
      label: 'Laptop',
      group: 'Belanja',
      emoji: '💻',
      icon: Icons.laptop,
      tone: CategoryColorTone.blue,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'robot',
      label: 'AI',
      group: 'Lainnya',
      emoji: '🤖',
      icon: Icons.smart_toy,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'trending_up',
      label: 'Naik',
      group: 'Keuangan',
      emoji: '📈',
      icon: Icons.trending_up,
      tone: CategoryColorTone.emerald,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'arrow_upward',
      label: 'Pemasukan',
      group: 'Keuangan',
      emoji: '⬆️',
      icon: Icons.arrow_upward,
      tone: CategoryColorTone.emerald,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'thumb_up',
      label: 'Bagus',
      group: 'Lainnya',
      emoji: '👍',
      icon: Icons.thumb_up,
      tone: CategoryColorTone.emerald,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'star',
      label: 'Favorit',
      group: 'Lainnya',
      emoji: '⭐',
      icon: Icons.star,
      tone: CategoryColorTone.gold,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'workspace_premium',
      label: 'Bonus',
      group: 'Keuangan',
      emoji: '🏆',
      icon: Icons.workspace_premium,
      tone: CategoryColorTone.gold,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'trending_down',
      label: 'Pengeluaran',
      group: 'Lainnya',
      emoji: '📉',
      icon: Icons.trending_down,
      tone: CategoryColorTone.coral,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'arrow_downward',
      label: 'Keluar',
      group: 'Lainnya',
      emoji: '⬇️',
      icon: Icons.arrow_downward,
      tone: CategoryColorTone.coral,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'remove_circle',
      label: 'Potongan',
      group: 'Lainnya',
      emoji: '➖',
      icon: Icons.remove_circle,
      tone: CategoryColorTone.coral,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'more_horiz',
      label: 'Lainnya',
      group: 'Lainnya',
      emoji: '🏷️',
      icon: Icons.more_horiz,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'help_outline',
      label: 'Umum',
      group: 'Lainnya',
      emoji: '🏷️',
      icon: Icons.help_outline,
      tone: CategoryColorTone.teal,
      showInPicker: false,
    ),
    CategoryIconSpec(
      key: 'toys',
      label: 'Mainan',
      group: 'Lainnya',
      emoji: '🧸',
      icon: Icons.toys,
      tone: CategoryColorTone.orange,
      showInPicker: false,
    ),
  ];

  static final Map<String, CategoryIconSpec> _specMap = {
    for (final spec in _specs) spec.key: spec,
  };

  static final CategoryIconSpec _fallbackSpec = _specMap['category']!;

  static const Set<String> _genericKeys = {
    '',
    'category',
    'help_outline',
    'more_horiz',
  };

  /// Mengambil [IconData] dari nama ikon (tetap kompatibel dengan kode lama).
  static IconData getIcon(String? iconName) => getSpec(iconName).icon;

  /// Mengambil [CategoryIconSpec] persis berdasarkan [iconName].
  static CategoryIconSpec getSpec(String? iconName) {
    final normalized = iconName?.trim().toLowerCase() ?? '';
    return _specMap[normalized] ?? _fallbackSpec;
  }

  /// Menyarankan ikon terbaik secara otomatis dari nama kategori pengguna.
  static CategoryIconSpec? suggestForName(String? categoryName) {
    final raw = categoryName?.trim().toLowerCase() ?? '';
    if (raw.isEmpty) return null;

    for (final spec in _specs) {
      if (!spec.showInPicker || spec.key == 'category') continue;
      for (final keyword in spec.keywords) {
        final matched = keyword.length <= 3
            ? RegExp(
                '(^|[^a-z0-9])${RegExp.escape(keyword)}([^a-z0-9]|\$)',
              ).hasMatch(raw)
            : raw.contains(keyword);
        if (matched) return spec;
      }
    }
    return null;
  }

  /// Memilih [CategoryIconSpec] final: menghormati ikon eksplisit pengguna,
  /// namun otomatis menyarankan ikon dari [categoryName] bila ikon masih generik.
  static CategoryIconSpec resolveSpec({
    String? iconName,
    String? categoryName,
  }) {
    final normalized = iconName?.trim().toLowerCase() ?? '';
    if (!_genericKeys.contains(normalized) &&
        _specMap.containsKey(normalized)) {
      return _specMap[normalized]!;
    }
    return suggestForName(categoryName) ?? _fallbackSpec;
  }

  /// Mengambil daftar ikon yang ditampilkan pada picker kategori.
  static List<CategoryIconSpec> getPickerSpecs({String? group}) {
    return _specs
        .where((s) => s.showInPicker && (group == null || s.group == group))
        .toList();
  }

  /// Backward-compatible grouped map.
  static Map<String, List<MapEntry<String, IconData>>> getIconsByCategory() {
    return {
      for (final group in pickerGroups)
        group: getPickerSpecs(
          group: group,
        ).map((s) => MapEntry(s.key, s.icon)).toList(),
    };
  }

  /// Backward-compatible flat list.
  static List<MapEntry<String, IconData>> getAllIcons() {
    return _specs.map((s) => MapEntry(s.key, s.icon)).toList();
  }
}
