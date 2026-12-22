/// Nama route semua layar. Nomor di komentar = nomor frame di Figma.
class Routes {
  Routes._();

  static const home = '/'; // 01 Beranda + 02 Riwayat (tab)

  // Split Bill
  static const splitBill = '/split-bill'; // 03 Split Bill
  static const scanReceipt = '/split-bill/scan'; // 04 Scan struk
  static const reviewItems = '/split-bill/review'; // 05 Periksa item
  static const pickFriends = '/split-bill/friends'; // 06 Pilih teman
  static const assignItems = '/split-bill/assign'; // 07 Bagi item
  static const billSummary = '/split-bill/summary'; // 08 Ringkasan
  static const paymentStatus = '/split-bill/status'; // 09 Status pembayaran
  static const billHistory = '/split-bill/history'; // 10 Riwayat tagihan
  static const manualInput = '/split-bill/manual'; // 11 Input manual

  // Budgeting / Perjalanan
  static const trips = '/trips'; // 12 Perjalananmu
  static const createTrip = '/trips/create'; // 13 Buat perjalanan
  static const tripDetail = '/trips/detail'; // 14 Liburan Bali · Kategori
  static const categoryDetail = '/trips/category'; // 15 Konsumsi
  static const addExpense = '/trips/add-expense'; // 16a/b/c Catat item
  static const balances = '/trips/balances'; // 17 Saldo
  static const endTrip = '/trips/end'; // 18a Akhiri perjalanan
  static const endTripDone = '/trips/end-done'; // 18b Semua beres
}
