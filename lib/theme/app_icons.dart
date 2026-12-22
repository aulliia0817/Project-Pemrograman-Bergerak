import 'package:flutter/material.dart';

/// Desain Figma memakai ikon Lucide. Di sini dipetakan ke Material Icons
/// (bawaan Flutter) supaya tanpa dependensi tambahan. Semua ikon ada di satu
/// tempat: kalau ingin ikon Lucide asli, tambahkan paket `lucide_icons_flutter`
/// lalu ganti nilai di bawah, mis. `LucideIcons.receiptText`.
class AppIcons {
  AppIcons._();

  static const split = Icons.call_split_rounded;
  static const heartHandshake = Icons.volunteer_activism_outlined;
  static const receiptText = Icons.receipt_long_outlined;
  static const wallet = Icons.account_balance_wallet_outlined;
  static const chevronRight = Icons.chevron_right_rounded;
  static const chevronDown = Icons.keyboard_arrow_down_rounded;
  static const house = Icons.home_outlined;
  static const history = Icons.history_rounded;
  static const arrowLeft = Icons.arrow_back_rounded;
  static const info = Icons.info_outline_rounded;
  static const check = Icons.check_rounded;
  static const close = Icons.close_rounded;
  static const plus = Icons.add_rounded;
  static const camera = Icons.photo_camera_outlined;
  static const image = Icons.image_outlined;
  static const pencil = Icons.edit_outlined;
  static const trash = Icons.delete_outline_rounded;
  static const scanLine = Icons.document_scanner_outlined;
  static const squarePen = Icons.edit_note_rounded;
  static const circleCheck = Icons.check_circle_outline_rounded;

  // Kategori pengeluaran perjalanan
  static const carFront = Icons.directions_car_outlined;
  static const bedDouble = Icons.bed_outlined;
  static const utensils = Icons.restaurant_outlined;
  static const ticket = Icons.confirmation_number_outlined;
  static const squareParking = Icons.local_parking_rounded;
  static const backpack = Icons.backpack_outlined;
  static const shoppingBag = Icons.shopping_bag_outlined;
}
