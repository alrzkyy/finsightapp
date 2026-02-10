class AutoCategorizer {
  static String categorize(String title) {
    final t = title.toLowerCase();

    // Food
    if (t.contains('mcd') ||
        t.contains('kfc') ||
        t.contains('burger') ||
        t.contains('pizza') ||
        t.contains('starbucks') ||
        t.contains('coffee') ||
        t.contains('cafe') ||
        t.contains('warung') ||
        t.contains('resto') ||
        t.contains('food') ||
        t.contains('grabfood') ||
        t.contains('gofood')) {
      return 'Food';
    }

    // Transport
    if (t.contains('uber') ||
        t.contains('grab') ||
        t.contains('gojek') ||
        t.contains('taxi') ||
        t.contains('train') ||
        t.contains('bus') ||
        t.contains('tiket') ||
        t.contains('bensin') ||
        t.contains('pertamina') ||
        t.contains('shell') ||
        t.contains('parkir') ||
        t.contains('tol')) {
      return 'Transport';
    }

    // Shopping
    if (t.contains('amazon') ||
        t.contains('tokopedia') ||
        t.contains('shopee') ||
        t.contains('lazada') ||
        t.contains('bukalapak') ||
        t.contains('mart') ||
        t.contains('mall') ||
        t.contains('superindo') ||
        t.contains('alfamart') ||
        t.contains('indomaret')) {
      return 'Shopping';
    }

    // Entertainment
    if (t.contains('netflix') ||
        t.contains('spotify') ||
        t.contains('youtube') ||
        t.contains('cinema') ||
        t.contains('bioskop') ||
        t.contains('steam') ||
        t.contains('game')) {
      return 'Entertainment';
    }

    // Bills
    if (t.contains('pln') ||
        t.contains('listrik') ||
        t.contains('air') ||
        t.contains('pdam') ||
        t.contains('internet') ||
        t.contains('wifi') ||
        t.contains('telkom') ||
        t.contains('indihome') ||
        t.contains('pulsa')) {
      return 'Bills';
    }

    // Health
    if (t.contains('apotek') ||
        t.contains('dokter') ||
        t.contains('rs') ||
        t.contains('sakit') ||
        t.contains('obat') ||
        t.contains('klinik') ||
        t.contains('gym') ||
        t.contains('fitness')) {
      return 'Health';
    }

    // Education
    if (t.contains('book') ||
        t.contains('buku') ||
        t.contains('kursus') ||
        t.contains('sekolah') ||
        t.contains('kuliah') ||
        t.contains('udemy') ||
        t.contains('course')) {
      return 'Education';
    }

    return 'Other';
  }
}
