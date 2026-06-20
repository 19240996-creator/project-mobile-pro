class ApplicantRecord {
  ApplicantRecord({
    required this.id,
    required this.name,
    required this.email,
    required this.vacancyId,
    required this.vacancyTitle,
    required this.district,
    required this.status,
    this.nik = '',
    this.alamatLengkap = '',
    this.noTelepon = '',
  });

  final int id;
  final String name;
  final String email;
  final int vacancyId;
  final String vacancyTitle;
  final String district;
  String status;
  final String nik;
  final String alamatLengkap;
  final String noTelepon;

  ApplicantRecord copyWith({
    String? status,
    String? nik,
    String? alamatLengkap,
    String? noTelepon,
  }) {
    return ApplicantRecord(
      id: id,
      name: name,
      email: email,
      vacancyId: vacancyId,
      vacancyTitle: vacancyTitle,
      district: district,
      status: status ?? this.status,
      nik: nik ?? this.nik,
      alamatLengkap: alamatLengkap ?? this.alamatLengkap,
      noTelepon: noTelepon ?? this.noTelepon,
    );
  }
}

