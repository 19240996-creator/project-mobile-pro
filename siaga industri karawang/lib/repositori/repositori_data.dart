import '../data_model/lowongan.dart';
import '../data_model/pelamar.dart';

class DataRepository {
  DataRepository._();
  static final DataRepository instance = DataRepository._();

  int _nextVacancyId = 9;
  int _nextApplicantId = 4;

  final List<Vacancy> vacancies = <Vacancy>[
    Vacancy(id: 1, title: 'Technical Maintenance Intern', company: 'PT Toyota Motor Manufacturing Indonesia', district: 'Telukjambe Barat', status: 'Aktif', totalSlots: 5),
    Vacancy(id: 2, title: 'Quality Control Assistant', company: 'PT Honda Prospect Motor', district: 'Karawang Timur', status: 'Aktif', totalSlots: 3),
    Vacancy(id: 3, title: 'Administrasi Operasional Gudang', company: 'PT Pupuk Kujang', district: 'Cikampek', status: 'Aktif', totalSlots: 4),
    Vacancy(id: 4, title: 'IT Support & Network Intern', company: 'PT Sharp Electronics Indonesia', district: 'Telukjambe Timur', status: 'Aktif', totalSlots: 3),
    Vacancy(id: 5, title: 'Lab Analis Kimia Magang', company: 'PT Ajinomoto Indonesia', district: 'Telukjambe Timur', status: 'Aktif', totalSlots: 2),
    Vacancy(id: 6, title: 'Digital Marketing Strategist Intern', company: 'PT Nestlé Indonesia', district: 'Karawang Barat', status: 'Draft', totalSlots: 3),
    Vacancy(id: 7, title: 'Admin PPIC Magang', company: 'PT Sungwon Indojaya', district: 'Rengasdengklok', status: 'Aktif', totalSlots: 4),
    Vacancy(id: 8, title: 'Developer Web Desa & IT Support', company: 'BUMDes Rawamerta Sejahtera', district: 'Rawamerta', status: 'Aktif', totalSlots: 2),
  ];

  final List<ApplicantRecord> applicants = <ApplicantRecord>[
    ApplicantRecord(
      id: 1,
      name: 'Nadia Putri',
      email: 'nadia@mail.com',
      vacancyId: 2,
      vacancyTitle: 'Quality Control Assistant',
      district: 'Karawang Timur',
      status: 'Menunggu',
      nik: '3215012345670001',
      alamatLengkap: 'Jl. Galuh Mas No. 5, Karawang Timur',
      noTelepon: '085712345678',
    ),
    ApplicantRecord(
      id: 2,
      name: 'Rizky Firmansyah',
      email: 'rizky@mail.com',
      vacancyId: 3,
      vacancyTitle: 'Administrasi Operasional Gudang',
      district: 'Cikampek',
      status: 'Menunggu',
      nik: '3215023456780002',
      alamatLengkap: 'Perum Kujang Blok B No. 12, Cikampek',
      noTelepon: '081398765432',
    ),
    ApplicantRecord(
      id: 3,
      name: 'Salsa Ayu',
      email: 'salsa@mail.com',
      vacancyId: 1,
      vacancyTitle: 'Technical Maintenance Intern',
      district: 'Telukjambe Barat',
      status: 'Disetujui',
      nik: '3215034567890003',
      alamatLengkap: 'Dusun Sukaseuri No. 8, Telukjambe Barat',
      noTelepon: '089987654321',
    ),
  ];

  int approvedCount(int vacancyId) => applicants.where((ApplicantRecord a) => a.vacancyId == vacancyId && a.status == 'Disetujui').length;

  int remainingSlots(int vacancyId) {
    final Vacancy v = vacancies.firstWhere((Vacancy v) => v.id == vacancyId);
    return v.totalSlots - approvedCount(vacancyId);
  }

  bool hasApplied(String email, int vacancyId) => applicants.any((ApplicantRecord a) => a.email == email && a.vacancyId == vacancyId);

  String? apply({
    required String name,
    required String email,
    required int vacancyId,
    String nik = '',
    String alamatLengkap = '',
    String noTelepon = '',
  }) {
    if (hasApplied(email, vacancyId)) return 'Kamu sudah mendaftar ke lowongan ini.';
    if (remainingSlots(vacancyId) <= 0) return 'Lowongan sudah penuh.';
    final Vacancy v = vacancies.firstWhere((Vacancy v) => v.id == vacancyId);
    applicants.add(ApplicantRecord(
      id: _nextApplicantId++,
      name: name,
      email: email,
      vacancyId: vacancyId,
      vacancyTitle: v.title,
      district: v.district,
      status: 'Menunggu',
      nik: nik,
      alamatLengkap: alamatLengkap,
      noTelepon: noTelepon,
    ));
    return null;
  }

  void addVacancy({required String title, required String company, required String district, required String status, required int totalSlots}) {
    vacancies.add(Vacancy(id: _nextVacancyId++, title: title, company: company, district: district, status: status, totalSlots: totalSlots));
  }

  void updateVacancy(int id, {String? title, String? company, String? district, String? status, int? totalSlots}) {
    final int idx = vacancies.indexWhere((Vacancy v) => v.id == id);
    if (idx != -1) {
      final Vacancy v = vacancies[idx];
      vacancies[idx] = v.copyWith(title: title, company: company, district: district, status: status, totalSlots: totalSlots);
    }
  }

  void removeVacancy(int id) {
    vacancies.removeWhere((Vacancy v) => v.id == id);
    applicants.removeWhere((ApplicantRecord a) => a.vacancyId == id);
  }

  void updateApplicantStatus(int id, String status) {
    final int idx = applicants.indexWhere((ApplicantRecord a) => a.id == id);
    if (idx != -1) {
      applicants[idx] = applicants[idx].copyWith(status: status);
    }
  }

  List<ApplicantRecord> applicantsForUser(String email) => applicants.where((ApplicantRecord a) => a.email == email).toList();
}
