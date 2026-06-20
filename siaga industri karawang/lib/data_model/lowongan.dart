class Vacancy {
  Vacancy({
    required this.id,
    required this.title,
    required this.company,
    required this.district,
    required this.status,
    required this.totalSlots,
  });

  final int id;
  String title;
  String company;
  String district;
  String status;
  int totalSlots;

  String get logoPath {
    final name = company.toLowerCase().trim();
    if (name.contains('toyota')) {
      return 'assets/img/PT TOYOTA MOTOR MANUFACTURING INDONESIA.png';
    } else if (name.contains('honda')) {
      return 'assets/img/PT-Honda-Prospect-Motor.jpg';
    } else if (name.contains('pupuk kujang')) {
      return 'assets/img/PT Pupuk Kujang.jpg';
    } else if (name.contains('sharp')) {
      return 'assets/img/PT Sharp Electronics Indonesia.png';
    } else if (name.contains('ajinomoto')) {
      return 'assets/img/PT Ajinomoto Indonesia.jpg';
    } else if (name.contains('nestle') || name.contains('nestlé')) {
      return 'assets/img/PT Nestle Indonesia.jpg';
    } else if (name.contains('sungwon')) {
      return 'assets/img/PT Sungwon Indojaya.png';
    } else if (name.contains('bumdes') || name.contains('rawamerta')) {
      return 'assets/img/BUMdes Rawamerta Sejahtera.png';
    }
    return '';
  }

  Vacancy copyWith({String? title, String? company, String? district, String? status, int? totalSlots}) {
    return Vacancy(
      id: id,
      title: title ?? this.title,
      company: company ?? this.company,
      district: district ?? this.district,
      status: status ?? this.status,
      totalSlots: totalSlots ?? this.totalSlots,
    );
  }
}
