class SoalModel {
  final String pertanyaan;
  final List<String> opsi;
  final int jawabanBenar; // indeks pada list opsi (0-3)
  final String pembahasan;

  const SoalModel({
    required this.pertanyaan,
    required this.opsi,
    required this.jawabanBenar,
    required this.pembahasan,
  });

  Map<String, dynamic> toJson() => {
        'pertanyaan': pertanyaan,
        'opsi': opsi,
        'jawabanBenar': jawabanBenar,
        'pembahasan': pembahasan,
      };

  factory SoalModel.fromJson(Map<String, dynamic> json) => SoalModel(
        pertanyaan: json['pertanyaan'] as String,
        opsi: List<String>.from(json['opsi'] as List),
        jawabanBenar: json['jawabanBenar'] as int,
        pembahasan: json['pembahasan'] as String,
      );
}
