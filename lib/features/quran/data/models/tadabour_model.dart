/// Model representing a Tadabbur & Action entry from `assets/json/tadabour8.json`.
class TadabourModel {
  final int? id;
  final int? suraNumber;
  final int? pageNumber;
  final int? startAya;
  final int? endAya;
  final String? type;
  final int? typeId;
  final int? number;
  final String? ayahName;
  final String? text;

  const TadabourModel({
    this.id,
    this.suraNumber,
    this.pageNumber,
    this.startAya,
    this.endAya,
    this.type,
    this.typeId,
    this.number,
    this.ayahName,
    this.text,
  });

  factory TadabourModel.fromJson(Map<String, dynamic> json) {
    int? safeIntParse(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      return int.tryParse(value.toString());
    }

    return TadabourModel(
      id: safeIntParse(json['id']),
      suraNumber: safeIntParse(json['sura_number']),
      pageNumber:
          safeIntParse(json['page_number']) ?? safeIntParse(json['pageNumber']),
      startAya: safeIntParse(json['start_aya']),
      endAya: safeIntParse(json['end_aya']),
      type: json['type']?.toString(),
      typeId: safeIntParse(json['type_id']),
      number: safeIntParse(json['number']),
      ayahName: json['ayah_name']?.toString(),
      text: json['text']?.toString(),
    );
  }
}

