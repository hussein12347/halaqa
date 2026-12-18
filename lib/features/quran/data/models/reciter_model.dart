/// Model representing a Quran reciter in the Talqeen-style audio system.
class ReciterModel {
  final String id;
  final String nameAr;
  final String nameEn;
  final String rewayaAr;
  final String rewayaEn;
  final String musshafTypeAr;
  final String musshafTypeEn;
  final String? audioUrlBitRate32;
  final String? audioUrlBitRate64;
  final String? audioUrlBitRate128;

  const ReciterModel({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.rewayaAr,
    required this.rewayaEn,
    required this.musshafTypeAr,
    required this.musshafTypeEn,
    this.audioUrlBitRate32,
    this.audioUrlBitRate64,
    this.audioUrlBitRate128,
  });

  factory ReciterModel.fromMap(Map<String, dynamic> map) {
    return ReciterModel(
      id: map['id']?.toString() ?? '0',
      nameAr: map['name_ar']?.toString() ?? '',
      nameEn: map['name_en']?.toString() ?? '',
      rewayaAr: map['rewaya_ar']?.toString() ?? '',
      rewayaEn: map['rewaya_en']?.toString() ?? '',
      musshafTypeAr: map['musshaf_type_ar']?.toString() ?? '',
      musshafTypeEn: map['musshaf_type_en']?.toString() ?? '',
      audioUrlBitRate32: map['audio_url_bit_rate_32']?.toString(),
      audioUrlBitRate64: map['audio_url_bit_rate_64']?.toString(),
      audioUrlBitRate128: map['audio_url_bit_rate_128']?.toString(),
    );
  }

  /// Local asset path for the reciter's portrait image.
  String get imageAsset => 'assets/images/reciters/$id.jpg';

  /// Returns localized reciter display name.
  String localizedName(bool isArabic) => isArabic ? nameAr : nameEn;

  /// Returns localized mushaf type (Murattal / Mujawwad / Muallim).
  String localizedMushafType(bool isArabic) =>
      isArabic ? musshafTypeAr : musshafTypeEn;
}

