enum AudienceFilter { all, smk, mahasiswa }

enum WorkMode { all, onsite, hybrid, remote }

class InternshipOpportunity {
  const InternshipOpportunity({
    required this.title,
    required this.company,
    required this.location,
    required this.district,
    required this.audience,
    required this.workMode,
    required this.compensation,
    required this.distanceKm,
    required this.rating,
    required this.skills,
    required this.highlights,
    required this.isFeatured,
    required this.deadline,
  });

  final String title;
  final String company;
  final String location;
  final String district;
  final String audience;
  final WorkMode workMode;
  final String compensation;
  final double distanceKm;
  final double rating;
  final List<String> skills;
  final List<String> highlights;
  final bool isFeatured;
  final String deadline;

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
}
